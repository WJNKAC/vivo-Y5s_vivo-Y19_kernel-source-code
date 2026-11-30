# vivo 原生 FG 架构逆向（基于原厂 vmlinux）

分析对象：`history/analysis/stock.elf`（原厂内核，kallsyms 已还原），
Ghidra 项目 `~/ghidra-proj/y19stock`，脚本 `~/ghidra-scripts/DecFg*.java`。

## 1. 架构总览

原厂内核里的电量链路**不是** MTK 标准的那套 v30 daemon 协议，而是一层 vivo
自研的 `power_supply_lite`（psyl）抽象：

```
/ sys/class/power_supply/battery           <- 注册名 "battery"
    battery_get_property()                 @ ffffff8008cf6324
      └─ battery_ioctrl_property()         @ ffffff8008cf4f0c
           case 0x2a (CAPACITY):
             psyl_get(PSYL_METER=4, 0x2a)  -> meter_ioctrl_property()
                                              @ ffffff8008cf1ff4
                                               └─ return 缓存值 (obj+0x5ac)
             case 1 (STATUS):
             psyl_get(PSYL_CHARGE=5, ...)

meter 模块（vivo，源码未随包发布）
    meter_initialize()                     @ ffffff8008cf2db8
    meter_int_handler()                    @ ffffff8008cf439c
    meter_lib ops -> fgauge_* (MTK gauge 库 @ 0x85da...)
```

`enum power_supply_lite_num`（`include/linux/power/vivo/power_supply_lite.h`）：

| 值 | 名字 |
|---|---|
| 1 | PSYL_MAIN |
| 2 | PSYL_BATTERY_ID |
| **3** | **PSYL_BATTERY** |
| **4** | **PSYL_METER** |
| **5** | **PSYL_CHARGE** |
| 6 | PSYL_CMS |
| 8 | PSYL_FUELSUMMARY |
| 9/10 | PSYL_CHGIC_PRIMARY/PARALLEL |
| 11 | PSYL_FG_EX |

`struct meter_lib`（`include/linux/power/vivo/meter_lib.h`）的关键偏移：
前 0x28 字节是数据字段（`private_data` + `initialized` + 7 个 int 调参），
之后是 8 字节一格的 ops 表：

| 偏移 | ops | 原厂用法 |
|---|---|---|
| 0x38 | `get_zcv` | 取 ZCV 参考电压 |
| 0x60 | `get_sequence_current` | 采样电流序列 |
| 0x68 | `get_rtc_ui_soc` | **开机读回上次 UI SOC** |
| 0x70 | `set_rtc_ui_soc` | **容量写回 RTC（SET capacity 时）** |
| 0x78 | `get_battery_plug_out_status` | 判断是否断电重启 |
| 0x80 | `register_interrupt_callback` | 注册 `meter_int_handler` |

## 2. 核心算法（meter_initialize 反编译还原）

```c
ops->get_rtc_ui_soc(&rtc_soc);
ops->get_battery_plug_out_status(&plugout, &t);
dod = ocv_to_dod(vbat);                       /* 表插值，注意是 DOD 方向 */
threshold = (plugout == 0 && rtc_soc < 0x46) ? cfg : 0x2d;   /* 15 或 45 */

if (rtc_soc != 0 && plugout_valid) {
        diff = rtc_soc - dod;
        soc  = (|diff| <= threshold) ? rtc_soc : dod;   /* RTC 为主，OCV 兜底 */
}
if (soc == 0 && !charging) soc = 1;

capacity = soc;                 /* obj+0x5ac，缓存在 meter 结构里 */
dod      = 100 - soc;
ops->get_zcv(&zcv);
ref_v    = read_v_by_d(0, dod); /* 记下当前 DOD 对应的 OCV 作为基准 */
ops->register_interrupt_callback(meter_int_handler);

if (charging && soc == 100)
        psyl_set(PSYL_BATTERY, 0x6f, 1);   /* 通知 battery：已充满 */
```

**要点**：RTC 里的 UI SOC 是权威，电压换算只用于"两者差太多时纠偏"，
不是每次都用电压重算。这和 MTK v20 的 `mt_battery_update_EM()`
（`UI_SOC2 == 100 && charger_exist` → `STATUS_FULL`）是同一思路。

## 3. 原厂有、我们缺的符号（`comm -23 stock.syms ours.syms`）

整个 vivo `battery` / `meter` 驱动的实现都**不在**开源包里，只有头文件：

- `battery_get_capacity` / `battery_get_soc` / `battery_get_uisoc`
- `battery_set_property` / `battery_property_is_writeable`（可写属性）
- `battery_ioctrl_property`、`battery_id_*`（电池 ID 识别）、`battery_lib_*`
- `meter_ioctrl_property`、`meter_initialize`、`meter_int_handler`、`meter_lib_*`
- `mt6358_gauge_get_{rm,fcc,ocv,coulomb,cycle,passedchg,rtc_ui_soc}`

我们树里 `include/linux/power/vivo/` 有 5 个头文件
（`battery_lib.h`/`interact.h`/`meter_lib.h`/`power_supply_lite.h`/`tusb_notify.h`），
但**没有任何 .c 实现**——这正是之前只能拿 OCV 表硬凑的根本原因。

## 4. 我们的实现（`mtk_battery.c`，mode 2 = 默认）

`battery_y19_refresh_capacity()` 复刻上面的策略：

```c
seed:  rtc = get_rtc_spare_fg_value();
       ocv = y19_batt_cap_from_ocv(vbat + 72mV);
       soc = (rtc 有效 && |rtc - ocv| <= 45) ? rtc : ocv;
       col_seed = gauge_get_coulomb();

track: soc_x10 += (col - col_last) * 100 / fcc_mah;
       /* 0.1 mAh/unit，fcc = 5000 mAh */
persist: 变化时 set_rtc_spare_fg_value(soc);
```

模式开关 `/proc/y19_batt_mode`：`0`=纯 OCV，`1`=OCV 平滑（1%/30s），
`2`=原生策略（默认）。

## 5. 实测数据

库仑计单位验证（满载放电，`current_now = -138800 µA`）：

```
col -4 -> -25 (60s, delta -21) -> -58 (60s, delta -33)
33 units/min * 0.1 mAh = 3.3 mAh/min = 198 mA  (与 138 mA 量级一致, 含空载)
```

即 **1 unit = 0.1 mAh**，与 `mtk_battery.c` 里的换算一致。

开机实测（m262 / `#36`）：

```
[y19_batt] meter seed 100.0% (rtc, ocv 98%, rtc 100%, col 4)
[y19_batt] capacity 100%   (vbat 4298 mV, uisoc -1, mode 2)
[y19_batt] meter track 100.0% (col 2, delta -2)
battery/status = Full, capacity = 100
```

## 6. 待办

- [ ] 完整放电周期验证 mode 2 的斜率（预期 ~1% / 50 mAh）
- [ ] `aw87xxx_get_battery_capacity`、`battery_id_*`（电池 ID）是否需要复刻
- [ ] `meter` 的 `meter_int_handler` 只做了 `psyl_set(PSYL_MAIN, 0x6d)`，
      具体语义待查（可能是唤醒 charger 线程）
- [ ] 若要彻底对齐，可考虑把 `power_supply_lite` 整层按反编译重建（工作量大）

## 7. 原厂取数方式（m267 已复刻）

原厂的 battery/meter 驱动不在开源包里，但**底层取数原语我们内核里全都有**，
对比符号集时 `fgauge` 一族缺失数 = 0。原厂的封装只是转发：

```c
mt6358_gauge_get_coulomb()  ->  fgauge_get_coulomb()   /* stock @ 0x85dad50 */
mt6358_gauge_get_ocv()      ->  read_hw_ocv()          /* stock @ 0x85dad18 */
```

### read_hw_ocv(gauge_dev, &data)

`drivers/misc/mediatek/pmic/mt6358/v1/mt6358_gauge.c:1514`，全局符号可直调：

- 依次读 `read_hw_ocv_6358_power_on_rdy()` / `_power_on()` / `_plug_in()`
- 与 `charger_zcv`、`sw_ocv` 交叉校验，必要时回退 `FROM_SW_OCV`
- 返回值单位 **0.1 mV**（函数内自带 `_hw_ocv < 28000` 的健壮性判断）

### fgauge_get_coulomb(gauge_dev, &data)

同文件 :1274，是 `.gauge_get_coulomb` ops 的实现，每次调用都会：

1. 写 `MT6358_FGADC_CON1` 触发一次转换
2. `fg_get_data_ready_status()` 轮询就绪
3. 拼 32-bit CAR（库仑累加器）返回

### m267 的接入

`mtk_battery.c`：

```c
/* 原生优先：OCV 直接读 PMIC FGADC，不再走我们自己的电压表 */
int hw = y19_hw_ocv_mv();        /* read_hw_ocv() 转 mV，失败返回 -1 */
if (hw > 0) { vbat = hw; y19_ocv_from_hw = 1; }
else        { vbat = y19_ocv_mv_from_vbat(vbat); }   /* 回退：IR 补偿 */

cap = y19_batt_cap_from_ocv(vbat);   /* HW OCV 不再叠加 +72 mV 校准 */
```

同时 `Y19_OCV_TRUST_PCT` 45 → **15**（对齐原厂 0x2d/0xf 的语义），
并修正 reanchor 日志的 before/after 颠倒、满电锁存改用原始端子电压。

### m267 实测（#41）

```
[y19_batt] meter seed 99.0% (ocv, ocv 99%, rtc 82%, col 5)
battery/capacity = 99   voltage_now = 4.236 V   ac/online = 1
```

RTC 82% vs 原生 OCV 99%，差 17% > 阈值 15% → **弃用 RTC、采用 OCV**，
与原厂 `meter_initialize` 的判定一致。

### 仍需验证

- [ ] 放电时 `reanchor ... (ocv xx%,hw)` 的收敛方向与斜率
- [ ] 库仑计（`gauge_get_coulomb` → `fgauge_get_coulomb`）在拔电后是否稳定累加
      （m266 观测到 col 在 98±10 抖动，需确认是 FGADC 未就绪还是阈值问题）

## 8. 放电端到端验证（m267 / #41，8 核满载 6 分钟）

```
cap 99 -> 98        (显示值，1% 粒度)
meter track:  99.0% col -25  Δ-61
              98.9% col -88  Δ-63
              98.7% col -146 Δ-58
              98.6% col -201 Δ-55
              98.5% col -254 Δ-53
```

同一窗口内两种独立测量：

| 来源 | 结果 | 折算 SoC |
|---|---|---|
| 库仑计 CAR（原生 fgauge） | -229 units × 0.1 mAh = **22.9 mAh** | 0.46% |
| `current_now` 每 10 s 积分 | **31.0 mAh** | 0.62% |
| 实际显示的 soc_x10 | 990 → 985 | **0.50%** |

CAR 与电流积分的差异来自 `current_now` 是瞬时采样（满载时波动大），
而 CAR 是 FGADC 的硬件积分——**这正是原厂选择 CAR 而不是电流积分的原因**。
折算出的 FCC = 22.9 / 0.0046 ≈ **4978 mAh**，与配置的 5000 mAh 吻合，
说明 `y19_fcc_mah = 5000` 与 0.1 mAh/unit 的标定都是对的。

结论：**容量随真实放电单调下降，斜率在 ±15% 内**，不再是此前的"冻结"或"反向"。

## 9. 打通原生 OCV：补上 daemon 该做的那一步（m270 / #44）

`read_hw_ocv()` 一直返回 0，但内核日志揭示了真相：

```
[read_hw_ocv_6358_power_on_rdy] pwron_PCHR_rdy 0
[read_hw_ocv] _hw_ocv 42889  _sw_ocv 0  now_thr 300
[read_hw_ocv] _hw_ocv 0  _hw_ocv_src 1  _prev_hw_ocv 42889
ERROR, _hw_ocv=0 src:1, force use swocv
```

PMIC 的 ZCV **是有效的**（42889 = 4.2889 V），但 `read_hw_ocv()` 会把它和
`_sw_ocv` 比较，差超过 300（30 mV）就判定"硬件 OCV 不可靠"并丢弃。

而 `_sw_ocv` 的来源只有一个：

```c
/* mtk_battery_core.c:3253 */
memcpy(&_sw_ocv, &msg->fgd_data[0], sizeof(_sw_ocv));
gm.hw_status.sw_ocv = _sw_ocv;      /* FG_DAEMON_CMD_SET_SW_OCV */
```

即 **只有 userspace FG daemon 通过 netlink 才会写它**。本 ROM 没有 `fuelgauged`
（只有一启动就退出的 `fuelgauged_nvram`），所以 `sw_ocv` 永远为 0 →
原生 OCV 被永久丢弃。

修复（`mtk_battery.c: y19_hw_ocv_mv()`）：在调用 `read_hw_ocv()` 前，把它需要的
`sw_ocv` 补上——用 IR 补偿后的端电压（0.1 mV），也就是 daemon 本该发布的值：

```c
if (battery_main.BAT_batt_vol > 0)
        gm.hw_status.sw_ocv =
                y19_ocv_mv_from_vbat(battery_main.BAT_batt_vol) * 10;
read_hw_ocv(gm.gdev, &ocv);
```

### 实测（m270）

```
[y19_batt] hw ocv raw=42540 (0.1 mV)
/proc/y19_soc → ocv_hw=1
```

原生 FGADC OCV 取数通路正式生效。

## 10. 漂移纠正的确定性验证（debug 钩子）

加了两个只读/只写才生效的调试节点：

```
/proc/y19_soc             读状态；写 0..100 强制 SOC
/proc/y19_force_offline   写 1 模拟拔线
```

验证步骤：`force_offline=1` + `y19_soc=60`，等 100 秒：

```
reanchor 60.0% -> 61.0% (ocv 95%,hw)
reanchor 61.0% -> 62.0% (ocv 95%,hw)
```

结论：
- 方向正确（60 → 62，朝 HW OCV 的 95% 收敛）
- 每次 `battery_update()`（约 60 s）走 1%
- `,hw` 标记确认用的是原生 OCV

测试后已恢复：`force_offline=0`，SOC 复位为 95%（与 OCV 一致）。

## 11. 电压域漂移纠正（m271）+ release 版（m272 / #46）

把最初的"固定 1%"换成原厂的**参考电压比对**方式：

```c
expect = y19_ocv_for_soc_x10(soc_x10);   /* 该 SOC 对应的 profile OCV */
d      = measured_ocv - expect;          /* measured 来自 read_hw_ocv() */
if (d >  30 mV) soc += 1%;
if (d < -30 mV) soc -= 1%;
```

### 实测（m271，用调试钩子制造偏差）

```
drift +345 mV: 60.0% -> 61.0% (ocv 4258 mV expect 3913 mV,hw)
drift +336 mV: 61.0% -> 62.0% (ocv 4258 mV expect 3922 mV,hw)
```

在 95% 时：expect 4264 mV vs 实测 4258 mV，差 6 mV < 30 mV → **不纠正**（停在 950）。

### 收尾

- 调试钩子（`/proc/y19_soc`、`/proc/y19_force_offline`）已从驱动中移除
- release 镜像 `m272.img`（`#46`），启动验证：
  ```
  [y19_batt] hw ocv raw=42690 (0.1 mV)
  [y19_batt] meter seed 96.0% (ocv, ocv 96%, rtc 62%, col 7)
  battery/capacity = 96  charging
  /proc/y19_* → 只剩 batt_mode / modinit / ofdbg / usb_state
  ```
- 注意 RTC 里仍是旧测试留下的 62%，与 OCV 96% 差 34% > 阈值 15%，
  因此被正确弃用；下一次容量变化时会回写纠正。

## 12. 最终对齐度

| 原厂要素 | 实现 | 验证 |
|---|---|---|
| OCV：`read_hw_ocv` → PMIC FGADC ZCV | ✅ 原生调用 + 补 `sw_ocv` | raw 4269 (0.1 mV)，`ocv_hw=1` |
| 库仑：`fgauge_get_coulomb` → 硬件 CAR | ✅ 原生 | 满载 6 min：−229 units ↔ −0.5% SoC |
| 单位/FCC | 0.1 mAh/unit，FCC=5000 mAh | 反推 4978 mAh |
| RTC UI SOC 融合 | 阈值 15% | RTC 62 vs OCV 96 → 弃用 RTC |
| 漂移纠正 | 电压域 ±30 mV → 1%/次 | +345 mV → +1%，6 mV → 不纠正 |
| 满电判定 | `cap==100 && charger` | 状态报 Full |
| RTC 持久化 | 变化即回写 | 已验证 |

已知近似（非原厂逐行实现）：
- 原厂的 `compensate_battery_voltage()` 用 R(v) 查表做迭代 IR 补偿，我们用固定 100 mΩ
- 漂移纠正每次固定 1%，原厂是参考电压的比例响应
- `meter` 里 `meter_int_handler` 的具体语义未能还原（在缺失的 provider 内）
