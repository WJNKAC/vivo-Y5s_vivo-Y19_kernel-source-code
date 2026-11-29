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
