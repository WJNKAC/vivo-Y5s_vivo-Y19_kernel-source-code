# 关机充电动画不显示的排查记录

> 2026-11-29。症状：关机后插充电器，出现 bootloader 解锁警告 → 黑屏 → 警告 → 黑屏，无限循环，
> 充电动画始终不出现。真原厂 boot 能正常显示动画。

## 一、现象与判据

| 观察 | 结果 |
|---|---|
| 原厂 boot（`magisk_patch_ref.img`） | ✅ 警告 → 充电动画 → 正常熄屏 |
| 我们的 boot | ❌ 警告 → 黑屏 → 警告 → 循环 |
| `/proc/last_kmsg` | **0 字节** |
| `/sys/fs/pstore`（崩溃前） | **空** |
| `boot_reason` | `3`（`BR_WDT`） |

`last_kmsg` 为空、pstore 无记录 → **不是内核 panic**。

## 二、决定性证据：expdb 分区

MTK 会把 LK 的日志写进 `expdb` 分区（20 MB）。dump 出来（`/dev/block/by-name/expdb`）后发现：

```
[RGU] rst from: kernel                         ← 复位来自内核
[RGU] MODE:               0x5
[RGU] STA:                0x40000000

RAM_CONSOLE wdt_status 0x2, fiq_step 0x0, exp_type 0x0
kedump: boot_reason(3)
[PLFM] WDT reboot bypass power key!
```

统计全部记录：

```
wdt_status 0x2   →  69 次        ← 看门狗复位
boot_reason(3)   →  11 次        （BR_WDT）
boot_reason(4)   →   6 次        （BR_WDT_BY_PASS_PWK）
```

**结论：循环是看门狗复位，累计 69 次。**

同时发现 LK 自己也在驱动充电 IC：

```
[700] LK bq25890h_hw_init[7]:
PL bq25890h_hw_init:
PL [bq25890h]:[0x0]=0x8,[0x1]=0x1,[0x2]=0x51,...
```

## 三、原版逻辑（回答"原版是什么"）

```
1. 关机插电
2. Preloader 初始化
3. LK 启动 → 自己初始化 bq25890h 充电 IC
4. LK 判定进入 charger 模式 → 改写 DTB chosen/atag,boot（bootmode=8）
   同时显示 bootloader 解锁警告
5. 内核启动，从 DTB 读出 boot_mode=8
   （drivers/misc/mediatek/boot/mtk_boot_common.c: of_get_flat_dt_prop(node, "atag,boot")）
6. init 只启动 charger class 服务 → /system/bin/kpoc_charger
7. kpoc_charger + libshowlogo.so 往 /dev/graphics/fb0 画电量动画
```

### 原厂与其他厂商方案的关键差异

| 配置 | 原厂 | 我们 |
|---|---|---|
| `CONFIG_MTK_CHARGER` | **关闭** | **开启**（必须） |
| `CONFIG_VIVO_CHARGING_NEW_ARCH` | 开启 | **符号不存在** |
| `CONFIG_VIVO_*_CHARGING` | 多个 | **符号不存在** |
| `CONFIG_FUEL_SUMMARY` | 开启 | **符号不存在** |
| KPOC 关机代码（`Unplug Charger/USB` 等字符串） | **二进制里 0 处** | 已全部移除 |

原厂内核里根本没有 MTK 的充电框架，充电由 vivo 自有实现接管，所以它不
会走到 MTK 那段会在充电模式下出问题的代码。

## 四、已尝试的修复与结果

| # | 改动 | 结果 |
|---|---|---|
| 1 | 注释 `mtk_charger.c` 的 `kpoc_power_off_check()` 调用 | ❌ 仍循环 |
| 2 | 注释 `mtk_chg_type_det.c` 的 `mt_charger_online()` / `tcpc_power_off_work_handler()` | ❌ 仍循环 |
| 3 | 关闭 `CONFIG_MTK_KERNEL_POWER_OFF_CHARGING` | ❌ 仍循环 |
| 4 | 整段删除两个文件里的全部 KPOC 逻辑（对齐原厂的 0 处字符串） | ❌ 仍循环 |

第 4 版后内核里的 KPOC 关机字符串从 4 处降到 2 处（仅剩函数名/队列名），
但循环依旧 —— **说明问题不是"主动关机"**。

## 五、排查中误判过三次

| 误判 | 纠正 |
|---|---|
| 以为是 `kernel_power_off()` | expdb 显示是 WDT 复位，不是有序关机 |
| 以为是看门狗没人喂 | `wdk` 每 CPU 一个内核线程喂狗，只要内核活着就会喂 |
| 以为是 `battery/resistance` 缺失 | 原厂内核同样没有该属性，动画照样正常 |

## 六、一次失败的自诊断尝试（记录教训）

为抓挂死现场，做了这样的内核：

```
CONFIG_DETECT_HUNG_TASK=y
CONFIG_DEFAULT_HUNG_TASK_TIMEOUT=10     （后改为 5）
CONFIG_BOOTPARAM_HUNG_TASK_PANIC=y
CONFIG_BOOTPARAM_SOFTLOCKUP_PANIC=y
CONFIG_PSTORE_CONSOLE=y
```

改 `kernel/hung_task.c`：

```c
#define VIVO_CONFIG_DEFAULT_HUNG_TASK_TIMEOUT (150)   /* vivo 改大的 */
```

**5 秒阈值在正常启动时就把这些任务判成挂起**：

```
battery_thread:298      （10 秒一轮的电池轮询）
ccci_poll1:219
power_misc_thre:299
qos_recv:334
wdtk-0:323 ~ wdtk-7:333  （8 个喂狗线程，定时唤醒）
```

结果 `hung_task_panic` 在正常使用中触发 → 设备进入重启循环，比原问题更糟。

**教训**：诊断用的阈值不能低于系统正常任务的阻塞周期。要做类似诊断，应该
用"只警告不 panic"或把心跳写进 pstore 的 pmsg，而不是低阈值 panic。

## 七、当前结论与后续方向

**结论：内核在充电模式下挂死，被硬件看门狗复位。挂死点尚未定位。**

设备已恢复到 `#7`（`history/images/m235_nokpoc3.img`），正常使用完全没问题：

| 项 | 状态 |
|---|---|
| 开机/关机 | ✅ |
| 充电（系统内） | ✅ bq25890 + bq25601 |
| WebView | ✅ DEBUG_FS 已关 |
| KVM / exFAT / WiFi RSSI / 音频 | ✅ |
| root | ✅ `/debug_ramdisk/su` |
| 关机充电动画 | ❌ 循环 |

### 后续可选方向

| 优先级 | 方案 | 说明 |
|---|---|---|
| 1 | **接串口** | MTK UART 在测试点上，能直接看到内核挂在哪一行，最有效 |
| 2 | **pmsg 心跳** | 内核每 100ms 往 `/dev/pmsg0` 写标记，重启后看最后一个标记对应哪个初始化阶段 |
| 3 | **驱动二分** | 逐个关闭 `get_boot_mode()` 分支的驱动（触摸、键盘、电池、PMIC） |
| 4 | **搁置** | 该功能不影响正常使用，性价比最低但最省事 |

## 八、相关产物

| 文件 | 说明 |
|---|---|
| `history/images/magisk_patch_ref.img` | 真原厂（动画正常，A/B 对照用） |
| `history/images/m235_nokpoc3.img` | 当前稳定版 `#7` |
| `history/images/m238_hangdetect5s.img` | 失败的诊断版（5 秒阈值，勿用） |
| `history/images/m236_diag_normalboot.img` | 强制正常启动诊断版（未测试） |
| `/tmp/expdb.bin` | 从设备 dump 的 expdb（含 LK 日志与复位记录） |
| `/tmp/console-ramoops.txt` | 诊断版留下的 pstore 日志（误报记录） |

---

## 附录：为什么拿不到死锁现场（2026-11-29 静态分析结论）

expdb 里已经出现了 FIQ 触发的痕迹：

```
RAM_CONSOLE wdt_status 0x2, fiq_step 0x21, exp_type 0x2
```

（正常启动时是 `fiq_step 0x0, exp_type 0x0`）

这说明看门狗的 FIQ 处理器被触发过——**CPU 卡死（硬死锁）导致没人喂狗**。
这也解释了 softlockup 检测器为什么没报告：硬死锁时所有 CPU 都卡住，
连 `watchdog/N` 内核线程都没机会运行。

### 那为什么没有寄存器/调用栈？

转储路径：

```c
/* drivers/watchdog/mtk_wdt.c */
#ifdef CONFIG_FIQ_GLUE
static void wdt_fiq(void *arg, void *regs, void *svc_sp)
{
	aee_wdt_fiq_info(arg, regs, svc_sp);   /* 保存现场 */
}
#endif
```

两个断点：

1. **`CONFIG_MTK_AEE_FEATURE` 未开启**
   ```
   # CONFIG_MTK_AEE_FEATURE is not set
   # CONFIG_MTK_AEE_AED is not set
   CONFIG_MTK_AEE_IPANIC=y
   ```
   而 `aee_wdt_fiq_info()` 在 `drivers/misc/mediatek/aee/common/dummy.c` 里是
   **`__weak` 空实现**，全树没有真实的强符号实现。

2. **`select FIQ_GLUE` 的条件不满足**
   ```
   config MTK_AEE_FEATURE
       select FIQ_GLUE if !TRUSTONIC_TEE_SUPPORT && !ARM_PSCI && !TRUSTY
   ```
   本内核 `CONFIG_TRUSTONIC_TEE_VERSION=500`，TEE 存在时 FIQ 由安全世界接管，
   正常世界拿不到。

### 结论

**软件侧已无可用取证手段**：不是找不到方法，而是：

- 死锁 → 不是 panic → pstore 不记录
- 死锁 → watchdog 线程跑不起来 → softlockup 检测器失效
- FIQ dump → AEE 功能未编译 + TEE 接管 → 无寄存器转储
- expdb → 只有 LK 日志和复位记录，没有内核现场

要继续只能接串口（MTK UART 测试点），或者引入 pmsg 心跳类的阶段标记方案
（只能定位到"卡在哪个初始化阶段"，拿不到调用栈）。

---

# ✅ 最终修复（2026-11-29）

## 根因确认

死锁源是 **MTK 充电框架 `mtk_charger`**：它在关机充电模式下仍然完整 probe，
创建 `charger_thread`、`chgdet_thread`、PE4.0/PDC 等线程并占用多把互斥锁，
在只有 `charger` class 服务的极简环境下进入硬死锁。

复现后的现场（pstore 抓到）：

```
[316.38] INFO: task power_misc_thre:299 blocked for more than 150 seconds.
[316.38] INFO: task qos_recv:332 blocked for more than 150 seconds.
[316.38] khungtaskd → wdt_arch_reset: disable pwrap before wdt reset
```

## 修复一：充电模式下跳过 mtk_charger 初始化

照抄 vivo 在 `drivers/input/touchscreen/drivers/vts_core.c:1707` 的模式：

```c
if (boot_mode == VTS_BOOT_MODE_POWER_OFF_CHARGING) {
	VTI("power of charging mode! don't load driver\n");
	return false;
}
```

在 `mtk_charger.c` 的 `mtk_charger_probe()` 开头加入：

```c
if (get_boot_mode() == KERNEL_POWER_OFF_CHARGING_BOOT ||
    get_boot_mode() == LOW_POWER_OFF_CHARGING_BOOT) {
	chr_err("%s: power-off charging mode, skip mtk_charger init\n", __func__);
	return -ENODEV;
}
```

**效果：充电动画从"完全不显示"变成"能显示"。**

## 修复二：ac/online 的 PMIC CHRDET 兜底

跳过 `mtk_charger` 后 `do_charger_detect()` 不再运行，`chg_type` 恒为
`CHARGER_UNKNOWN`，导致 `ac/online` 返回 0。而 `kpoc_charger` 靠它判断
"有没有充电源"，读不到就打印
`charging source not available at KPOC starup` 并提前 `stop_backlight`。

在 `mtk_chg_type_det.c` 的 `mt_ac_get_property()` 里加硬件兜底：

```c
case POWER_SUPPLY_PROP_ONLINE:
	val->intval = 0;
	if (mtk_chg->chg_type != CHARGER_UNKNOWN)
		val->intval = 1;
	if ((mtk_chg->chg_type == STANDARD_HOST) ||
	    (mtk_chg->chg_type == CHARGING_HOST))
		val->intval = 0;
	/* Y19: chg_type 未检测时退回读 PMIC CHRDET */
	if (val->intval == 0 &&
	    mtk_chg->chg_type == CHARGER_UNKNOWN &&
	    pmic_get_register_value(PMIC_RGS_CHRDET))
		val->intval = 1;
	break;
```

## ⚠️ 重要教训：不要在生产内核开 DETECT_HUNG_TASK

排查过程中开启过 `CONFIG_DETECT_HUNG_TASK`，结果：

- `mtk_power_misc.c` 的 `power_misc_thre` 用 `wait_event` 无限等待，是**合法**的
- 但被 hung_task 判成"阻塞超过 150 秒"
- MTK 的 `khungtaskd` 检测到后会**直接执行 `wdt_arch_reset`**
- 结果：设备每 150 秒复位一次（比原问题更严重）

即使 `CONFIG_BOOTPARAM_HUNG_TASK_PANIC=n` 也一样，因为复位逻辑在 MTK 的
`khungtaskd` 里，不受该配置控制。

**结论：`CONFIG_DETECT_HUNG_TASK` / `CONFIG_SOFTLOCKUP_DETECTOR` /
`CONFIG_LOCKUP_DETECTOR` 都不能在 MTK 平台的生产内核里开启。**

## 最终配置

```
# CONFIG_DETECT_HUNG_TASK is not set
# CONFIG_SOFTLOCKUP_DETECTOR is not set
# CONFIG_LOCKUP_DETECTOR is not set
# CONFIG_MTK_KERNEL_POWER_OFF_CHARGING is not set
```

代码层：`mtk_charger` 充电模式跳过 + `ac/online` CHRDET 兜底。

产物：`history/images/m242_clean.img`（内核 `#15`）。

## 仍存在的小问题

| 问题 | 说明 |
|---|---|
| 动画时长比原厂短 | 可能与 `kpoc_charger` 的纯用户态超时逻辑有关，待测 |
| 按键无法唤醒重显 | `kpoc_charger` 通过 uevent 监听 `pwrkeys`，需内核发对应 uevent |

## 稳定性验证（#15，2026-11-29）

移除 `DETECT_HUNG_TASK` 等诊断配置后，设备运行 `#15`：

| 检查项 | 结果 |
|---|---|
| `/sys/fs/pstore` | **空**（无崩溃） |
| expdb 新的 WDT 复位 | **无新增**（旧记录已滚动覆盖） |
| 内核 | `#15 SMP PREEMPT Sun Nov 29 16:28:34 CST 2026` |

对比排查期间（开着 `DETECT_HUNG_TASK`）的 `#11`/`#14`：每 150 秒就被
`khungtaskd` 的 `wdt_arch_reset` 复位一次。

## 完整时间线

| 阶段 | 结论 |
|---|---|
| 1. 怀疑 WebView | 排除（是独立问题，已由 DEBUG_FS 修复） |
| 2. 怀疑 KPOC 关机逻辑 | 排除（删光所有 `kernel_power_off()` 仍循环） |
| 3. expdb 分析 | 确认是 WDT 复位（`boot_reason(3)`=BR_WDT，`rst from: kernel`） |
| 4. `vmlinux-to-elf` 恢复原厂符号 | 确认原厂**没有** `mtk_charger`（0 符号） |
| 5. 发现 vivo 的"充电模式不加载驱动"模式 | `vts_core.c:1707` |
| 6. 实施：`mtk_charger` 充电模式跳过 | ✅ **动画能显示了** |
| 7. 实施：`ac/online` CHRDET 兜底 | 待测（目标：修动画时长） |
| 8. 移除诊断配置 | ✅ 设备恢复稳定 |

---

# 关机充电动画时长：逆向 kpoc_charger 找到根因（2026-11-29）

## 逆向环境

没有 Ghidra/radare2，用 objdump + 自写脚本完成：

```bash
arm-linux-gnueabihf-objdump -d --disassembler-options=force-thumb \
    /tmp/kpoc_charger > /tmp/kc.asm      # 5,179 行
```

`kpoc_charger` 是 **Thumb-2 编码的 32 位 ARM ELF**，11,440 字节，
部分动态符号保留。

### 关键技术点：PIC 字符串取址

```asm
ldr r1, [pc, #28]  @ (4528)    ; 从字面量池取偏移
add r1, pc                      ; 加上 PC 得到字符串地址
```

- `.text` 段的 VA 与文件偏移差 **0x1000**（VA 0x44fc = file 0x34fc）
- `.rodata` 段 VA == 文件偏移
- Thumb 模式下 `add rX, pc` 的 PC = `(指令地址 + 4) & ~3`

## 充电源判断函数（0x58e8）

```asm
58f0: bl 4538    ; get_int_value("/sys/class/power_supply/ac/online")        → r4
58fa: bl 4538    ; get_int_value(...)                                        → r5
5904: bl 4538    ; get_int_value(...)                                        → r6
590e: bl 4538    ; get_int_value("/sys/devices/platform/battery/charger_voltage") → r7

5928: movw r0, #2499        ; 阈值 2499 mV
592e: cmp  r7, r0
5930: it hi / movhi r1, #1  ; r1 = (charger_voltage > 2499)

5934: subs r0, r4, #1       ; 以下用 clz 判断各值是否为 0
5938: clz  r0, r0
5940: lsrs r0, r0, #5       ; r0 = (r4 == 0)
...
5950: orrs r0, r1           ; 返回值 = 四项的或
```

## 根因：属性名不一致

| | 原厂内核 | 我们的内核 |
|---|---|---|
| 属性名 | **`charger_voltage`** | `ADC_Charger_Voltage` |
| 挂载设备 | `/sys/devices/platform/battery/` | `/sys/devices/platform/charger/` |
| 二进制中该字符串 | 1 处 | **0 处** |

`kpoc_charger` 读不到 `charger_voltage` → 得到 0 mV → `0 < 2499` →
判定"没有充电源" → 打印 `charging source not available at KPOC starup`
→ 很快 `stop_backlight` → 动画一闪而过。

## 修复

在 `mtk_battery.c` 里给 **battery 设备**补上原厂属性名：

```c
static ssize_t show_charger_voltage(struct device *dev,
				    struct device_attribute *attr, char *buf)
{
	int vbus = battery_get_vbus();

	if (vbus < 0 || vbus > 20000)
		vbus = 5000;	/* unknown -> assume a valid VBUS */
	bm_err("[Y19] charger_voltage=%d mV\n", vbus);
	return sprintf(buf, "%d\n", vbus);
}
static DEVICE_ATTR(charger_voltage, 0444, show_charger_voltage, NULL);
```

probe 里注册到 `&(dev->dev)`（即 `/sys/devices/platform/battery/`）。

## 验证

刷入 `#17` 后实测：

```
/sys/devices/platform/battery/charger_voltage  = 5033     ✅ > 2499
/sys/class/power_supply/ac/online              = 1        ✅
/sys/class/power_supply/battery/current_now    = 10600    ✅ 正值
```

`kpoc_charger` 检查的三个量全部符合"正在充电"。

产物：`history/images/m244_charger_voltage.img`

## 累计的四个修复

| # | 修复 | 解决的问题 |
|---|---|---|
| 1 | `mtk_charger` 充电模式跳过 | 硬死锁（动画完全不显示） |
| 2 | `ac/online` CHRDET 兜底 | kpoc_charger 的充电源判断 |
| 3 | `current_now` CHRDET 兜底 | 电流符号（负值被当成放电） |
| 4 | **`charger_voltage` 属性（改名 + 换设备）** | **动画时长的直接原因** |

---

# 关机充电动画：时长与按键的最终分析（2026-11-29 深夜）

## 关键结论：动画时长 8 秒，与原厂相同

`/system/bin/kpoc_charger` 位于 **system 分区**，我们只刷 boot 分区，
所以**我们和原厂跑的是同一个程序**。

通过伪造 `boot_mode=8` 在正常系统里运行它并轮询背光，实测：

```
t=1s   brightness=2047      ← 背光开
t=10s  brightness=0         ← 背光关
```

日志：

```
346.837  charger: draw_with_interval start key_trigger_suspend=0
347.085  charger: draw_with_interval startbacklight key_trigger_suspend=0
355.325  vts_lcm_state_process:46:early_suspend
355.375  lcm_suspend
355.633  primary_display_suspend
```

**8.24 秒**后主动关屏。

反汇编里找到对应常量：

```asm
5daa:  f44f 52fa   mov.w r2, #8000  @ 0x1f40      ; 8000 ms
5db2:  bl 4658                                     ; "是否已超时"判断
5db6:  cmp r0, #0
5db8:  bne  5e7a                                   ; 超时 → 关屏分支
```

`0x4658` 就是超时判断函数（内部调用 `gettimeofday`，计算
`elapsed > timeout_ms * 1000`）。

**结论：8 秒是原厂行为，不是我们的 bug。** 用户感觉"原厂更长"，
实际差异在于**原厂 8 秒关屏后按键能立刻重新显示**。

## 按键在完整系统中的行为（已验证）

模拟环境下，8 秒关屏后注入电源键事件（`sendevent /dev/input/event2 1 116 1`）：

```
12s后 brightness=0
按键后 brightness=24        ← 屏幕被唤醒

423.403  vts_lcm_state_process:39:early_resume
423.595  vts_lcm_state_process:34:resume
423.605  VTS_STA_TDDI_LCD:1:1, change mode from VTS_ST_SLEEP to VTS_ST_NORMAL
```

**按键路径是通的**，但唤醒显示的调用者是用户态服务：

```
(1)[651:HwBinder:537_2]  vts_lcm_state_process:39:early_resume
(3)[555:bbkts@1.0-servi] vts_suspend_resume:232
```

## 按键在充电模式下失效的原因（假设）

`kprof_charger` 打开的是 `/dev/input/event2`：

```
charger: scan_dir(), open_device /dev/input/event2
charger: pwrkeys[0]:116
charger: pwrkeys[1]:107
```

而 `event2` = **`gf-keys`**，来自指纹驱动：

```c
/* drivers/input/fingerprint/gf9518/gf_spi_tee.c:80 */
#define GF_INPUT_NAME "gf-keys"
```

`gf_spi_tee` 依赖 **TEE/TA 通信**。关机充电模式下只有 `class charger`
服务运行，指纹 TA 和触摸 HAL 都不工作，因此：

1. `gf-keys` 可能没有完成注册 → `kpoc_charger` 拿不到按键
2. 即使拿到按键，唤醒显示需要的 `bbkts@1.0-service` 也不在

## 设备信息对照（正常启动下，两边一致）

| 设备 | 原厂 | 我们 |
|---|---|---|
| ACCDET | event0 | event0 |
| mtk-kpd | event1 | event1 |
| gf-keys | event2 | event2 |
| vivo_ts | event3 | event3 |
| vivo_ts_fp | event4 | **缺失** |

## 累计修复（均已提交）

| # | 修复 | 解决的问题 |
|---|---|---|
| 1 | `mtk_charger` 充电模式跳过 | 硬死锁（动画完全不显示） |
| 2 | `ac/online` CHRDET 兜底 | 充电源判断 |
| 3 | `current_now` CHRDET 兜底 | 电流符号 |
| 4 | `charger_voltage` 属性 | 充电源判断（关键） |

产物：`history/images/m244_charger_voltage.img`（内核 `#17`）

## 剩余工作量

按键唤醒的排查需要**在充电模式内部获取状态**，而该场景下
adb、pstore、expdb 都不可用。可选手段：

1. 编一个"充电模式自检版"，把输入设备列表和按键事件写进 pstore，
   重启后读取
2. 接串口
