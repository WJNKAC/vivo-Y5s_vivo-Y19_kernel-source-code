# Y19 (PD1934 / MT6768) 电池电量修复报告 — m134 → m136

日期：2026-11-25 00:12–00:21
镜像：`m134.img`（首版）→ `m135.img`（NTC）→ `m136.img`（OCV 内置表，**最终版**）
刷写方式：仅 `fastboot flash boot`，dtbo / 其余分区未动（每次 dtb_size 保持 96947）

---

## 1. 结论（m136，内核 #169）

| 属性 | 修复前 | 修复后 | 数据来源 |
|---|---|---|---|
| `capacity` | **-1** | **87** | Y19 OCV 曲线 + PMIC vbat |
| `capacity_level` | (critical) | **High** | 同上 |
| `temp` | **-121**（-12.1 ℃） | **211**（21.1 ℃） | 100 kΩ NTC 表 |
| `charge_counter` | -29460 | **2563020** | 87 % × q_max |
| `voltage_now` | 4296000 | 4284000 | 未变 |
| Android `dumpsys battery` | level -1 | `level: 87, temperature: 212` | BatteryService |

启动日志（每次开机一行，可在 dmesg 复核）：

```
(289:battery_thread)[y19_batt] probe vbat=4176 mV uisoc=-1 batid=0
(289:battery_thread)[y19_batt] capacity fallback 87% (vbat 4176 mV, uisoc -1)
```

刷新频率：`fg_drv_update_hw_status()` 每 60 s 调用一次
`battery_y19_refresh_capacity()`，因此电量会随电压变化（不是冻结值）。

---

## 2. 根因（三条，互相独立）

### 2.1 为什么电量是 -1：内核收不到 UI SOC
链路：`gauge rtc_ui_soc=69` → `gm.ui_soc=-1` → `battery_main.BAT_CAPACITY=-1`
→ `POWER_SUPPLY_CAPACITY=-1`。

`BAT_CAPACITY` 只有一个写入点：`mtk_battery_core.c` 的
`FG_DAEMON_CMD_SET_KERNEL_UISOC` 分支（本树 3977/3979/3989/3991 行）。
它由 NETLINK_FGD 对端（vendor `fuelgauged`）驱动；本机 vendor 只有
`fuelgauged_nvram`（只回 NVRAM，不报 SOC），且 `[init.svc.fuelgauged_nvram]: [stopped]`。
→ 该分支永不执行 → 容量恒 -1。

m133 曾在该分支加 rtc 回退，无效，正是因为它根本没被调用。

### 2.2 为什么 profile 表编进内核也没用（m132 失败的原因）
m136 加的探针打印揭示了真相：

```
[y19_batt] probe bid=0 size=100 ntbl=5 qmax=2946 v0=43270 v1=0 v12=0
```

`fg_table_cust_data.fg_profile[0]` 只有第 0 项是 Y19 的值（43270），
第 1 项起全为 0 —— 运行期该表被 DT 驱动路径（`fg_custom_part_*`）覆盖，
而 Y19 的 DT 里没有 `battery_profile_*` / `RBAT_TYPE` 属性：

```
[1.071432] Get RBAT_TYPE failed
[1.071442] Fail to get ntc type from dts.Keep default value
[1.071444] RBAT_TYPE=10, RBAT_PULL_UP_R=24000
```

所以 m132「把 stock 的 101 点表编译进内核」注定无效——表被清空了。
**最终改为在代码里内置一张 21 点 OCV 表**，不依赖运行期 profile。

### 2.3 为什么温度是 -12 ℃：NTC 型号选错
- 本板 NTC 是 **100 kΩ@25 ℃**，PMIC 上拉 **61.9 kΩ**；
- 原内核用 MTK 默认 `BAT_NTC_10`（10 kΩ NTC + 24 kΩ 上拉）；
- 同一 NTC 电压（1756 mV）算出 40 kΩ → 查 10 k 表 → **-8.6 ℃**；
- stock 内核同一电压算出 **100.8 kΩ → 24.8 ℃**（`battery_lib_get_tbat: tbat=248,res=[100791,...]`）。

从 stock 内核镜像（`stock_kernel.bin`）中直接扫出 vivo 的 NTC 表
（字节 20025920，`(temp, R)` 步长 8 的配对），R25 = 100000 精确命中：

```
-40:4397119 -35:3088599 -30:2197225 -25:1581881 -20:1151037 -15:846579
-10:628988  -5:471632   0:357012   5:272500   10:209710  15:162651
20:127080   25:100000   30:79222   35:63167   40:50677   45:40904
50:33195    55:27091    60:22224
```

改用该表 + `RBAT_PULL_UP_R=61900` 后温度读数 21.1 ℃（室温，与电压自洽）。

---

## 3. 代码改动（三处，均在 boot 分区内核里）

### a) `mtk_battery_table.h`（mt6768）
```c
#define BAT_NTC_10 0
#define BAT_NTC_47 0
#define BAT_NTC_100 1          /* 新增 */
#if (BAT_NTC_100 == 1)
#define RBAT_PULL_UP_R 61900
#endif
#if (BAT_NTC_100 == 1)         /* 21 点 100k NTC 表，见上 */
struct FUELGAUGE_TEMPERATURE Fg_Temperature_Table[21] = { ... };
#endif
```

### b) `mtk_battery.c`
新增（`battery_update_psd()` 之后）：

```c
static int y19_batt_cap_cache = -1;
static int y19_batt_probe_done;

static const unsigned short y19_ocv_mv[21] = {          /* mV，每 5% 一点 */
    4327, 4264, 4209, 4157, 4106, 4064, 3996, 3956, 3913, 3870, 3841,
    3819, 3803, 3789, 3782, 3774, 3758, 3730, 3700, 3681, 3498
};

static int y19_batt_cap_from_ocv(int vbat_mv);
void battery_y19_refresh_capacity(void);   /* 进程上下文，读 PMIC ADC */
static int y19_batt_capacity(const struct battery_data *d);
```

- `y19_batt_capacity()`：`BAT_CAPACITY >= 0` 时用真值（将来 daemon 起来自动让位），否则用缓存；
- `battery_get_property()`：`CAPACITY` / `CAPACITY_LEVEL` / `CHARGE_COUNTER` 三项改走它；
- `battery_update()` 里加一次 `battery_y19_refresh_capacity()`。

### c) `mtk_battery_core.c`
`fg_drv_update_hw_status()` 在 `bat_vol = pmic_get_battery_voltage();` 之后
调用 `battery_y19_refresh_capacity();` —— 这就是 60 s 周期刷新点。

---

## 4. 已知局限（诚实记录）

1. **没有库仑计**：数值是 OCV 估算（静置时准，充放电瞬态会滞后/偏差）。真修需要
   vendor 的 FG daemon（NETLINK_FGD 对端），本机 vendor 镜像里没有该二进制。
2. **q_max 仍是 MTK 默认 2946 mAh**（Y19 实际 5000 mAh）。它来自 `g_Q_MAX[][]`，
   没被 DT 清空，但我没改它 —— 影响 `charge_full` 与按 mAh 显示，不影响百分比。
   要改就改 `mtk_battery_table.h` 的 `g_Q_MAX[0][0]`。
3. **温度 21 ℃ vs stock 24.8 ℃**：上拉电阻由 PMIC 按 `RBAT_PULL_UP_R` 配置，
   换成 61.9 k 后 ADC 值从 1756 mV 变为 1852 mV，故绝对值与 stock 差 ~3 ℃。
   若要完全对齐可微调表或用 stock 的 res 反算，属可选打磨。
4. `rtc_ui_soc` 仍是 69（gauge 记录值），与本估算 87 % 不一致；本实现优先取电压。

## 4b. 动态验证（说明不是冻结值）

装好相机、屏幕亮着、无外接供电（`dumpsys battery` → `USB powered: false`）时连续读数：

| 时刻 | capacity | temp | 说明 |
|---|---|---|---|
| 开机后 | 87 | 211 | vbat 4176 mV |
| 相机运行 ~2 min | 81 | 213 | 负载拉低 vbat |
| 再 ~1 min | 84 | — | 负载撤去后回升 |

数值随电压上下浮动，且只在跨过 5 % 档位时打日志 —— 60 s 周期刷新生效。

## 4c. 后续追查：充电链路（A1）— **结论：软件栈缺失，非配置问题**

用 m137/m138 两个实验镜像做的定位（都已回滚，现设备在 m136 / #169）：

### 证据链

| 观察 | 日志/读数 |
|---|---|
| VBUS 存在 | `ADC_Charger_Voltage = 5071` mV，周期日志 `vbus:4948…5147` |
| 但框架认为无充电器 | `usb online=0`、`ac online=0`、`charger online=0` |
| 电流没被设置 | `input_current = -1`、`chg1_current = -1`、`chg2_current = -1` |
| MTK 充电框架找不到 IC | `mtk_charger_probe: *** Error : can't find primary charger ***` |
| DT 指定的 primary_chg 不应答 | `mt6370_pmu: probe of 5-0034 failed with error -121` (-EREMOTEIO) |
| 候选外部充电 IC 都不在 | `rt9467 7-005b: rt9467_probe: no rt9467 exists`；bq25601 只到 `user_space_probe`；rt9465 无匹配 |

### 关键发现：stock 根本没用 MTK 的充电框架

`arch/arm64/configs/k68v1_64_defconfig_PD1934F_EX`（这是 Y19 自己的 defconfig）：

```
#CONFIG_MTK_CHARGER is not set
#CONFIG_MT6370_PMU_CHARGER is not set
CONFIG_VIVO_CHARGING_NEW_ARCH=y
CONFIG_VIVO_CHARGING_FOR_PD1934=y
CONFIG_FUEL_SUMMARY=y
```

即库存机是 **vivo 私有充电 + 计量栈**（对应 DT 里那些 `vivo,charge` / `vivo,charger-monitor-v2` /
`vivo,power_supply_lite` / `vivo,meter` 节点）。这套源码不在本树里：
`VIVO_CHARGING_FOR_PD1934` 只出现在一个头文件、两个 defconfig 和若干 `.dtsi` 中，没有任何 `.c`。

### 硬件其实能小电流充

开机瞬间 PMIC 按硬件默认给过 **+530 mA**（`Vbat=4270,Ibat=530`），随后掉成 `-396 mA`。
说明充电硬件通路是通的，只是：没有软件限流/抬压，PC 的 500 mA 端口带不动"系统 + 充电"。

### 后果（当前的充电状态）

- Android 认为没有充电器 → 状态栏不显示充电、Doze/充电优化不生效；
- 无输入电流/充电电流控制、无 JEITA 温控、无充满终止判断；
- `CONFIG_MTK_KERNEL_POWER_OFF_CHARGING` 未开 → **关机充电没有**（stock 有）；
- 接墙充（1–2 A）时大概率能靠硬件默认慢慢充，但系统层面仍然是"未充电"。

### 想真正修，可选路线

1. **移植 vivo 私有充电栈** —— 缺源码，要从同代 vivo vendor 镜像的 `.ko`/vmlinux 反向或换树；
2. **给 MT6358 PMIC 充电块写一个 `charger_class` 驱动**（`set_ichg/set_aicr/enable` 映射到
   CHR_CON 寄存器）→ 让 `mtk_charger` 有 `primary_chg` 可用，工作量中等但边界清楚；
3. 先做"最小可用"：只把 `usb online` 按 VBUS 电压上报，让系统 UI 正确（不改充电能力）。

## 5. 回归验证

- 开机正常（`sys.boot_completed=1`），pstore 空（无崩溃）；
- 相机回归：`dumpsys media.camera` → `Device 0 is open`，`ISP_Irq_CAM_A`
  持续出帧（dof0 递增），cam_sel 修复未受影响；
- dmesg 中无 panic/BUG（grep 命中的都是 sdcardfs/TEE 的 "DEBUG:" 字样）。

## 6. 回滚

```sh
fastboot flash boot m133.img     # 回到电量 -1 的版本
fastboot flash boot m130.img     # 回到相机基线
```
源码备份：远程 `~/k68/src/.../mtk_battery.c.y19bak{,2}`、
`mtk_battery_core.c.y19bak`、`mtk_battery_internal.h.y19bak`、
`mt6768/.../mtk_battery_table.h.y19bak`。

---

# 附录 A：P5a 三方 config 对照（2026-11-25 01:0x，host 零成本）

## A.1 前置修正：PD1934 defconfig 从第一天起就无法被 make 使用

`arch/arm64/configs/k68v1_64_defconfig_PD1934F_EX` 后缀不是 `_defconfig`，kbuild 的
`%config` 规则不匹配 → `make k68v1_64_defconfig_PD1934F_EX` 直接
`No rule to make target`。改名成 `k68v1_64_pd1934_defconfig` 后 `DEF_RC=0`。

## A.2 三方对照结果

| 对照 | 一致率 |
|---|---|
| PD1934 清理后配置 ↔ stock ikconfig | **1551/1599 = 97.0%** |
| 我们现行 m136 配置 ↔ stock ikconfig | **1546/1599 = 96.7%** |
| PD1934 清理后配置 ↔ 我们现行配置 | **只差 11 个符号** |

PD1934 ↔ 现行的 11 项差异全部是我们自己的调试选择或与相机无关的 MTK 诊断项：

`KALLSYMS_ALL`、`LOCALVERSION`、`MODULE_FORCE_LOAD`、`SUSPEND_SKIP_SYNC`、
`MTK_AEE_AED/FEATURE/HANG_DETECT/IPANIC`、`MTK_RAM_CONSOLE`、`PAGE_POISONING`、`MTK_CHARGER`

## A.3 stock 比本树多出的 48 项 —— 全部是 vivo 私有子系统

`RSC_*`（35 项，内存/调度/IO 优化族）、`SLA_STAIC_COLLECT` / `VIVO_SLA_COLLECT(_PROC)`、
`VIVO_CHARGING_NEW_ARCH` / `VIVO_CHARGING_FOR_PD1934`、`FUEL_SUMMARY`、
`VIVO_BINDER_SPACE`、`FUSE_STATISTICS`、`RMS_ION_STAT`、`CONFIG_PEM_DRIVERS`、
`SUSPEND_SKIP_SYNC`。**没有一个涉及 imgsensor / ISP / camera。**

## A.4 裁决

- **config 不是相机 228.5 MHz 的答案**：换 PD1934 配置只动 11 个符号，其中没有相机项
  → P5b 的“相机根因 = per-project 条件编译”假设**否证**；P2（Ghidra 两向表 diff）复归主位。
- **config 也不是 CRC 的答案**：97% 同源，改 config 不改变结构体布局
  → CRC 收敛只能来自编译器/源码差异。
- **真正缺席的是 48 个 vivo 私有子系统的源码**（本树没有 `vivo,charge`/`RSC`/`SLA` 的实现），
  这正好解释了充电与计量为什么做不到“像 stock 那样”。

---

# 附录 B：充电 IC 的真身（A1.2 查证三件套）

| 查证 | 结果 |
|---|---|
| ① stock dmesg `mt6370` | `mt6370_pmu: probe of 5-0034 failed with error -121` —— **stock 上 MT6370 同样是 -121，硬件没有它** |
| ① stock dmesg 真正的充电 IC | `BQ25890H: ic_exist=1, pn=0x03` → `CHARGE: PRIMARY=bq25890h`；`BQ25601D: ic_exist=1, pn=0x02` → `CHARGE: PARALLEL=bq25601d` |
| ② i2c 现场 | 设备**没有 `/dev/i2c-*`**（`CONFIG_I2C_CHARDEV` 未开），自带的 `i2cdetect` 无法用 → 记入待办：开 `CONFIG_I2C_CHARDEV` 便于后续诊断 |
| ② 改由 live DT 确认 | `7-006a = ti,bq25890h`、`7-006b = ti,bq25601d`、`7-004b = mediatek,slave_charger`、`7-005b = richtek,rt9467`、`5-0034 = mediatek,subpmic_pmu` |
| ③ CHR_CON | 无 PMIC debugfs/proc 接口；但 stock 与我们的 `Vbat=4266,Ibat=717` 数值一致 ⇒ 开机那 +717 mA 来自 BQ25890H 的自主充电（IC 硬件默认），不是 MT6358 |

**路线 2 的目标因此改写**：不是自写 MT6358 charger，而是让现成的 MTK
`bq25601.c`（charger_class）接上 `ti,bq25601d`。

## B.1 m139 进展（当前设备镜像，#172）

```
[bq25601_driver_probe] bq25601_parse_dt: no charger name
[bq25601_hw_component_detect] exist=1, Reg[0x0B]=0x11     ← 芯片真实在
Found primary charger [bq25601]                            ← mtk_charger 拿到 primary_chg
```

配置：`CONFIG_CHARGER_BQ25601=y` + `CONFIG_MTK_SWCHR_SUPPORT=y`；
`bq25601.c` 增加 `ti,bq25601d` 的 of_match 与 i2c_device_id（各一行）。

## B.2 仍然差的一环（已精确定位）

`mt_get_charger_type()`（`mtk_chg_type_det.c:704`）返回的是 `charger` psy 的 `chg_type`，
该值本应由“外部充电类型检测 IC”通过 power_supply notifier 写入（`mtk_chg_type_det.c:245`）。
本树 `charger_class.h` **没有 `get_charger_type` op**，`bq25601.c` 也没有 BC1.2 上报，
所以 `CT:0`（CHARGER_UNKNOWN）恒成立 → 算法不下发电流（`input_current/chg1_current = -1`）
→ `usb online=0`，且在 ~11 s 时把 IC 的自主充电关掉（`Ibat: +717 → -553`）。

要收尾，需要给 bq25601d 补 BC1.2 类型上报（读 REG08 VBUS_STAT 7:5）并接入
`mtk_chg_type_det` 的 notifier —— 约 50–80 行，边界清楚，是**假阳性风险最低**的做法
（类型来自 IC 的真实 BC1.2 结果，不是伪造 online）。

## B.3 当前 m139 状态验收

- 电池：capacity 89、temp 19.4 ℃（m136 成果保持）
- 相机：`Device 0 is open`，正常
- 充电：框架已绑定真实充电 IC，但仍未真正充电（见 B.2）

---

# 附录 C：充电路线 2 交付（m140 → m144）

## C.1 前置双查的两个修正

1. **树里的 `bq25890_charger.c` 是 mainline 风格**（`power_supply_register`，不是
   `charger_class`），所以“25890h 两行 match 接入 chg1”做不到 —— 这条路实际只能
   二选一：把主充改写成 charger_class（数百行），或**显式关闭主充**。
2. **BC1.2 不是 BQ25890H 片上做的**。stock 日志里
   `[MUSB]musb_hal_get_charger_type 467: force on` 是 `BYPASS_PMIC_LINKAGE`
   分支的 `DBG(0,"force on")`，而本树 `musb_hal_get_charger_type()` 反过来调用
   `mt_get_charger_type()` —— 循环。所以类型源必须由充电 IC 自己的 BC1.2 结果喂进去。

## C.2 做法（全部落在 bq25601.c，不碰 DT）

- 每 2 s 的 delayed work 读 BQ25601D REG08 `VBUS_STAT`，映射成 `enum charger_type`，
  经 `power_supply_set_property()` 写入 `charger` psy 的 `ONLINE` / `CHARGE_TYPE`
  —— 走的是 `mtk_chg_type_det.c:245` 那条既有通道，`mt_get_charger_type()` 立刻可见。
  **类型来自硅片的真实 BC1.2 结果，框架“UNKNOWN → 关闭”的保护保持不动。**
- 同文件注册一个只负责关闭主充的小 i2c 驱动（of_match `ti,bq25890h`），
  probe 时：先清 `REG07` WDT[5:4] 关看门狗，再清 `REG03` CHG_CONFIG。

## C.3 两次踩坑（记录在案）

| 坑 | 现象 | 修正 |
|---|---|---|
| 映射过激 | `VBUS_STAT=5` 我映射成 `STANDARD_CHARGER`，框架按 AC 充电器下发 **3.2 A** 输入限（REG00 变 0x1E），违反“PC 口 ≤500 mA”验收线 | 0x4/0x5/0x6/0x7 一律 `NONSTANDARD_CHARGER`(500 mA 档)；REG00 回到 0x04 |
| 看门狗回写 | `REG03` 写入 0x0a 成功(`ret=0`)，几十秒后实读又是 0x1a | 先关 REG07 WDT 再写 REG03；实测 `REG07 0x95→0x85`、`REG03 0x1a→0x0a` 且**稳定保持** |

## C.4 验收（m144 / #177）

```
[bq25601] peer BQ25890H REG07=0x95 → 0x85 (watchdog off)
[bq25601] peer BQ25890H REG03 0x1a → 0x0a (charging off)
[bq25601] bc12: vbus_stat=5 type=3 online=1        ← NONSTANDARD_CHARGER
battery status=Charging   ac online=1   charger online=1
REG 0x6b: REG00=0x04(≈500mA 输入限) REG01=0x9B(CHG_CONFIG=1) REG02=0x88(≈480mA) REG08=0xA4
```

**趋势判定（防假阳性）**：90 s 内 `voltage_now 4187000 → 4190000`、`capacity 88 → 89`
⇒ 电池确实在充，不是只把状态改了。

## C.5 未做/待办

- **墙充（DCP）未测**：需要物理插墙充。现在两颗 IC 的终态都已明确
  （一颗受管在充、一颗显式关闭且看门狗已停），符合“不做一片受管一片裸奔”的前置条件，
  可以安全上墙充。
- `usb` psy 的 `online` 仍为 0（`ac`/`charger` 为 1，Android 状态已正确），属外观项。
- KPOC（关机充电）已编入 `CONFIG_MTK_KERNEL_POWER_OFF_CHARGING=y`，未实测图标。
- 充满判断、JEITA 未做长时间验证。

---

# 附录 C：充电路线 2 交付（m140 → m144）

## C.1 前置双查的两个修正

1. **树里的 `bq25890_charger.c` 是 mainline 风格**（`power_supply_register`，不是
   `charger_class`），所以「25890h 两行 match 接入 chg1」做不到 —— 这条路实际只能
   二选一：把主充改写成 charger_class（数百行），或**显式关闭主充**。
2. **BC1.2 不是 BQ25890H 片上做的**。stock 日志里
   `[MUSB]musb_hal_get_charger_type 467: force on` 是 `BYPASS_PMIC_LINKAGE`
   分支的 `DBG(0,"force on")`，而本树 `musb_hal_get_charger_type()` 反过来调用
   `mt_get_charger_type()` —— 循环。所以类型源必须由充电 IC 自己的 BC1.2 结果喂进去。

## C.2 做法（全部落在 bq25601.c，不碰 DT）

- 每 2 s 的 delayed work 读 BQ25601D REG08 `VBUS_STAT`，映射成 `enum charger_type`，
  经 `power_supply_set_property()` 写入 `charger` psy 的 `ONLINE` / `CHARGE_TYPE`
  —— 走的是 `mtk_chg_type_det.c:245` 那条既有通道，`mt_get_charger_type()` 立刻可见。
  **类型来自硅片的真实 BC1.2 结果，框架「UNKNOWN → 关闭」的保护保持不动。**
- 同文件注册一个只负责关闭主充的小 i2c 驱动（of_match `ti,bq25890h`），
  probe 时：先清 `REG07` WDT[5:4] 关看门狗，再清 `REG03` CHG_CONFIG。

## C.3 两次踩坑（记录在案）

| 坑 | 现象 | 修正 |
|---|---|---|
| 映射过激 | `VBUS_STAT=5` 被映射成 `STANDARD_CHARGER`，框架按 AC 充电器下发 **3.2 A** 输入限（REG00 变 0x1E），违反「PC 口 ≤500 mA」验收线 | 0x4/0x5/0x6/0x7 一律 `NONSTANDARD_CHARGER`（500 mA 档）；REG00 回到 0x04 |
| 看门狗回写 | `REG03` 写入 0x0a 成功（`ret=0`），几十秒后实读又是 0x1a | 先关 REG07 WDT 再写 REG03；实测 `REG07 0x95→0x85`、`REG03 0x1a→0x0a` 且**稳定保持** |

## C.4 验收（m144 / #177）

```
[bq25601] peer BQ25890H REG07=0x95 -> 0x85 (watchdog off)
[bq25601] peer BQ25890H REG03 0x1a -> 0x0a (charging off)
[bq25601] bc12: vbus_stat=5 type=3 online=1        <- NONSTANDARD_CHARGER
battery status=Charging   ac online=1   charger online=1
REG 0x6b: REG00=0x04(~500mA 输入限) REG01=0x9B(CHG_CONFIG=1) REG02=0x88(~480mA) REG08=0xA4
```

**趋势判定（防假阳性）**：90 s 内 `voltage_now 4187000 → 4190000`、`capacity 88 → 89`
=> 电池确实在充，不是只把状态改了。

## C.5 未做 / 待办

- **墙充（DCP）未测**：需要物理插墙充。现在两颗 IC 的终态都已明确
  （一颗受管在充、一颗显式关闭且看门狗已停），符合「不做一片受管一片裸奔」的前置条件，
  可以安全上墙充。
- `usb` psy 的 `online` 仍为 0（`ac`/`charger` 为 1，Android 状态已正确），属外观项。
- KPOC（关机充电）已编入 `CONFIG_MTK_KERNEL_POWER_OFF_CHARGING=y`，图标未实测。
- 充满判断、JEITA 未做长时间验证。
- `q_max` 已按 Y19 改为 5000 mAh（`g_Q_MAX[*][0]`），`charge_full` 待复核。

---

# 附录 D：m145–m147 遥测落地与主充归位

## D.1 m145：遥测（你点名的三条 + 两条扩展）

| 遥测 | 结果 |
|---|---|
| op 到达打印 | `set_mivr/set_aicr/set_ichg/enable/is_charging_done` 都在跑；**`kick_wdt` 一次都没出现** |
| 全寄存器 dump ×2 | `probe` 与 `stable` 两份 diff 直接给出每个 op 的落盘结果 |
| CV 意图 vs 落盘 | `req=4350000uV level=4336000 reg=15 landed=0x78 (4336mV)` —— 一致，无错位 |
| CHRG_STAT/FAULT 每 2 s | `chrg_stat=0 fault=0x00 chg_en=1 wdt=0` |
| JEITA 表 dump | （m146 修正位置后）`cv: t2_t3=4.34V ...`，`sw_jeita=0` |

**三条假设的裁决：**
1. **CV 错位（×2）/未调用** → 否证。`VBAT_CV_VTH` 3.856 V+32 mV/格、字段 `[7:3]`，`0x78>>3=15`=4336 mV，正是期望值。
2. **fault latch** → 否证。`REG09=0x00` 全清。
3. **看门狗** → **成立但不充分**。全树 `kick_wdt` 只有定义、无调用点；驱动却武装 WDT。m145 里 `set_watchdog(0)` 后 `REG05` 由 0x9F→0x87（`wdt=0`）稳定保持——问题确实存在且已修，但**关掉它并没有让电流出现**。

## D.2 m146/m147：主充归位（计划 §4 的预置分支）

`m139–m145` 期间 BQ25890H 被我按“显式关闭”处理（`REG03 0x0a`）。m145 的数据说明**真正干活的是它**：关掉它之后净电流≈0，而 m140–m142 开着它时有 +110~167 mA。

于是按计划 §4 的“全部正常但仍不进电 → 把 25890H 受管化”执行：

- `bq25890_charger.c` 增加 `ti,bq25890h` 的 of_match / i2c id；
- DT 无 `ti,*` 属性时不再 `-EINVAL`，改用保守默认：**ICHG 1024 mA、VREG 4208 mV、ITERM 256 mA、IPRECHG 256 mA、SYSVMIN 3.5 V、TREG 60 ℃**；
- IRQ 改为可选（该板主充没有接到 AP 的中断）。

落盘验证：
```
REG00=0x08(IINLIM 500mA) REG03=0x1a(CHG_CONFIG=1) REG04=0x10(1024mA)
REG05=0x11(256mA/256mA)  REG06=0x5e(4208mV)       REG07=0x8d(WDT 关)
REG0c=0x00(无 fault)     power_supply: bq25890-charger status=Charging
```
→ **主充从“暗的、无人管理”变成“驱动持有、参数确定、看门狗关闭”**，台账第 1 项由“侥幸”改写为“确认”。

## D.3 仍然没解决的那一格：净电流≈0

| 条件 | 状态 |
|---|---|
| 充电器在场 | VChr 4920–5128 mV，`CT:3:3` |
| 两颗 IC | 都 CHG_CONFIG=1、**无 fault**、CV 均在 VBAT 之上 |
| 输入限 | 各 500 mA（VBUS_STAT=5 “未知适配器” → 按 500 mA 档，防 PC 口过载） |
| 实测 | `Ibat` 在 −19…+22 mA 之间摆，90 s 内 `Vbat +2 mV`、容量不动 |
| 熄屏 | 仍然 ≈0（排除“系统负载吃光输入预算”） |

**下一个假设（未验证）**：MT6358 侧 **BATFET / 电池通路**未打开——我们内核没有 vivo 的充电栈，而库存机由它管这条通路。若 BATFET 断开，两颗充电 IC 会愉快地“充电”到一个没接电池的节点：`Vbat` 漂浮在 ~4.19 V（看似满电）、`Ibat≈0`、无 fault —— 与观测完全吻合。

验证方法（下一班车，零风险只读）：读 MT6358 的 `CHR_CON`/BATFET 相关寄存器（`pmic_get_register_value` 路径），确认 BATFET 是否使能；若断开，则需在 PMIC 侧使能（这才是 vivo 栈缺席的第二个落点）。

## D.4 本轮验收（诚实版）

- ✅ type 路径：在场/识别/图标（`CT:3:3`、`ac online=1`、`status=Charging`）
- ✅ 主充归位：驱动持有 + 参数确定 + 看门狗关（台账第 1 项闭合）
- ✅ 遥测齐备：op 到达、寄存器双 dump、CV 意图/落盘、JEITA 表
- ❌ **charge-loop 仍未闭合**：净电流≈0，原因收窄到 MT6358 BATFET/电池通路
- 台账第 2 项（温度 17 ℃ vs 上轮 21 ℃）与第 3 项（level 为 OCV 估算，不作充放电证据）保持不变

---

# 附录 E：charge-loop 闭合（m148）—— 根因是我自己设的 CV

## E.1 决定性证据链

m147 之后所有"配置类"嫌疑已被排除（无 fault、CV 落盘正确、看门狗已关、JEITA 关闭），
净电流仍≈0。转折点是读主充 BQ25890H 的 `REG0B`：

```
REG0B = 0x3E  →  CHRG_STAT = (0x3E>>3)&3 = 0b11 = Charge Termination Done
```

**主充认为电池已经充满**。而它的充电目标电压 `REG06=0x5E` 解出来是 **4208 mV** ——
那是我在 m146 给 mainline 驱动写的"保守默认值"。电池当时正好停在 4190 mV，
比 4208 只低 18 mV，于是 IC 正确终止，两颗 IC 都显示"无故障、使能、无电流"。

## E.2 一次寄存器写入的判决性实验

```
i2cset -y -f 7 0x6a 0x06 0x7c b      # REG06: 4208 mV -> 4336 mV
```
（toybox 的 `i2cset` 把 MODE 放在**最后一个参数**，先前 "mode too long" 就是这个原因。）

53 秒后：

| 量 | 改前 | 改后 |
|---|---|---|
| `REG0B` | 0x3E（Termination Done） | **0x36（Fast Charge）** |
| `Vbat` | 4.190 V | **4.328–4.333 V** |
| `Ibat` | ≈0 mA | **+1190 / +1411 / +1174 mA** |

**根因确认：主充 CV 默认值设低了 128 mV。** stock 的 `battery_cv = 0x426030 = 4.35 V`，
MTK 框架给副充下发的也是 4.35 V（最近档 4.336 V），只有我给主充写成了 4.208 V。

## E.3 代码修正（m148）

```c
/* drivers/power/supply/bq25890_charger.c */
bq->init_data.vreg = 31;   /* 4336 mV, stock battery_cv is 4.35 V */
```
（原为 23 = 4208 mV）

## E.4 验收（m148 / #182，重启后复验）

```
REG06=0x7E (4336 mV, VRECHG=0.2V)   REG0B=0x36 (Fast Charge)
10:47:49  4.171 V   89%
10:48:59  4.331 V  100%
10:50:09  4.331 V  100%     (CV 段保持，CHRG_STAT 仍为快充)
```

| 项 | 结果 |
|---|---|
| 充电电流为真 | `Ibat +1296 mA`，且容量 89→100% |
| 充满判定 | 到达 4.331 V（≈profile 的 4327 mV 满电点），CV 段保持 |
| 回归 | `pstore=0`、`dmesg` 无 panic/Unable to handle、`temp=17.3 ℃`、`charge_full=5000000`、相机 `Device 0 is open` |

## E.5 被证伪的假设（记录以免重犯）

- **"MT6358 BATFET / 电池通路未打开"** —— 否证。不需要任何 PMIC 侧补丁；幸好先做了
  寄存器实验再动内核。
- **"看门狗导致通断循环"** —— 成立但不充分（已修，见附录 D），不是净电流为零的原因。
- **"JEITA 在 17 ℃ 选了低温低 CV 档"** —— 否证，`sw_jeita=0`（DT 未使能）。

## E.6 台账更新

1. **25890H**：由"暗的、无人管理"→"驱动持有 + CV 修正 + 看门狗关"，并且是实际承担充电的那颗。
   **台账第 1 项闭合。**
2. **温度 17.3 ℃**：与上轮 21.2 ℃ 的差异仍按"环境变化或 NTC 单点标定"挂账，JEITA 未使能故不影响充电。
3. **level / capacity**：现在与电压自洽（4.331 V ↔ 100%，与我们 OCV 表的满点 4327 mV 一致）。

## E.7 剩余（诚实清单）

- `VBUS_STAT=5`（未知适配器）→ 框架按 500 mA 档下发；**墙充仍只跑到 ~500 mA 输入档**，
  未做 DCP 识别与更高档位。当前实测充电电流 1.2–1.4 A 已含两颗 IC 合计。
- 副充 BQ25601D 的 `CHRG_STAT` 长期为 0（主充独扛），未单独验证其并联能力。
- 充满后的长时间保持、静置自放电回充（VRECHG）未做长时观察。
- KPOC 关机充电图标未实测。

---

# 附录 F：模块线 R3 阶段结论（m149）

## F.1 已解决：模块不再需要手工 insmod

`init.wmt_drv.rc` 本来就有 `on boot: insmod /vendor/lib/modules/wmt_drv.ko`，
失败原因是 `__versions` CRC 不匹配。m149 在 `kernel/module.c` 的 `bad_version`
分支加：`if (IS_ENABLED(CONFIG_MODULE_FORCE_LOAD)) { warn; return 1; }`。

效果（#183，重启后自动生效，**不改 /vendor、不用 Magisk**）：

```
init: Command 'insmod /vendor/lib/modules/wmt_drv.ko' took 114ms and succeeded
lsmod: wmt_drv 1241088  (并由 init 继续加载 fpsgo/udc_lib/kheaders)
手动: wmt_chrdev_wifi.ko rc=0, wlan_drv_gen4m.ko rc=0
```

## F.2 未解决：WMT/STP 没有起来

| 检查 | 结果 |
|---|---|
| `/dev/stpwmt`、`/dev/wmtWifi` | **不存在** |
| `/proc/devices` 里的 wmt/stp 主设备号 | **没有** → 模块 init 未注册字符设备 |
| `18002000.consys` 平台设备 | 存在（DT status=okay），**无驱动绑定** |
| `vendor.connsys.driver.ready` | `no` → `bt_drv/gps_drv/fmradio_drv` 的 property 触发 insmod 永不执行 |
| 模块 253 个未定义符号 vs `System.map` | **全部存在**，无缺失 → 不是缺源码/缺符号 |
| 模块参数 / debugfs | 都没有，无遥测可看 |
| 时序 | `wmt_loader` 4.44 s 启动，`insmod wmt_drv` 5.81 s，loader 早 1.4 s 且 oneshot |

## F.3 参照基线缺失（新发现）

`labs/images/boot_base.img` 实为**我们自己的 m97 构建**（`uname -v` = `#129 SMP ... Nov 19`），
不是原厂 stock 内核。刷上去实测：`lsmod` 空、`ready=no`，与 m97 预期一致，无法作为参照。
**原厂 stock boot 镜像目前没有归档** —— 想要 stock 的 WMT 正常初始化日志，需要重新取得。

## F.4 下一步（择一）

- **(a) 取 stock boot**（OFP/全量备份）→ 抓一份 WMT 正常 bring-up 的 dmesg 作参照；
- **(b) Ghidra 逆 `wmt_drv.ko` 的 init**，找出它静默提前返回的那个判断条件；
- **(c) 对比树内 `wmt_build_in_adapter.c`（Y33s 变体）与 stock 二进制**的握手差异。

## F.5 传感器与 NFC 清点（同轮）

- 23 个硬件传感器全部 running（ACCEL/MAG/LIGHT/PROXIMITY/GRAVITY/STEP/…），
  当前活跃：LIGHT(1)、PROXIMITY(4)、WINDOW_ORIENTATION、AMBIENT_LIGHT_SCENE；
  CHRE 正在出数（`<ALS/PS> als_data: ...`）。陀螺仪为 `pseudo-gyro`（无硬件）。
- NFC：硬件不存在（用户确认），从坏项清单移除。

---

# 附录 G：原厂内核参照（WMT/WiFi 基线）

## G.1 参照资产

原厂 boot（Magisk 已 patch）取得于 union 机：
`/data/media/local/HDD_450.76GiB/data/用户/应用/操作系统/专用操作系统/vivo Y5s/hardware/Y19/patches/magisk_patched-31100_3totA.img`
→ 归档 `labs/images/stock_magisk.img`（67,108,864 B），其 kernel 解压后 33,335,296 B，
与原 `stock_kernel.bin` 完全同尺寸。

刷入实测：`#1 SMP PREEMPT Tue Aug 31 12:39:23 CST 2021`（原厂 stock 内核）。

## G.2 原厂 WMT 基线（这就是目标状态）

```
lsmod: wlan_drv_gen4m  wmt_chrdev_wifi  gps_drv  fmradio_drv  bt_drv  wmt_drv  fpsgo
/dev : fw_log_wmt  stpbt  stpgps  stpwmt  wmtWifi  wmtdetect
/proc/devices: 190 mtk_stp_wmt  191 mtk_stp_GPS_chrdev  192 mtk_stp_bt_chrdev
               489 mtk_wmt_wifi_chrdev  493 fw_log_wmt
平台: 18002000.consys ← 驱动 mtk_wmt（已绑定）
net : wlan0 + p2p0      vendor.connsys.driver.ready = yes
日志: [HIF-SDIO] / [STP-PSM] 链路在跑，WCN 工作正常
```

## G.3 我们的内核（m149）差在哪

| 检查 | 原厂 | 我们 |
|---|---|---|
| 模块加载 | 6 个全上（init 自己加载） | wmt_drv 上了（m149 修好后），其余靠 ready 属性触发 → 永远不触发 |
| `/dev/stpwmt` 等 6 个节点 | 全有 | **全无** |
| `/proc/devices` WMT 主设备号 | 5 个 | **0 个** |
| 平台驱动 `mtk_wmt` | 已注册并绑定 consys | **不存在** |
| WMT 内建粘合字符串 | `mtk_wcn_cmb_stub` 3、`consys` 5、`connectivity-combo` 1 | **完全相同**（3/5/1） |
| 模块未定义符号 | — | **253 个全部在内核中存在** |

结论：**不是缺源码、不是缺符号、不是缺配置**。模块能加载、init 返回 0，但在创建任何设备之前就静默退出了。

## G.4 剩余唯一嫌疑：ABI（115 个 CRC 不一致）

模块二进制相同、内核侧字符串相同，唯一已知的差异是那 115 个符号 CRC 不匹配
（同名前缀但结构体签名/布局不同）。若模块在其早期 init 里调用到其中之一，
就会得到错误语义的返回值（而不是链接错误），表现恰好是"加载成功、什么都没建"。

**因此 WiFi/BT 的剩余工作 ≡ P0'/P1（让内核与 stock 的 ABI 对齐）**，
不再是 config、不再是 loader 时序、不再是打包形态。这一条把模块线正式并入 ABI 线。

## G.5 下一步选项

- **(a) ABI 差分攻击**：拿 115 项不匹配清单，逐项判断哪些会在 wmt_drv init 路径上被调用
  （可从模块导入表 + 调用频率/上下文筛），定点对齐结构体。
- **(b) 整体 ABI 对齐**：用 stock 的编译条件（config/gcc/源码快照）重建，一次性收敛 CRC。
- **(c) 暂时搁置**：WiFi/BT 记为"受 ABI 阻塞"，设备其余功能（相机/电池/充电/传感器/触摸）已交付。
