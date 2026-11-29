# 充电失效故障定位与修复

> 2026-11-29。症状：插 USB 后系统不识别充电，`battery status=Discharging`，充电图标不显示。

## 一、现象

```
ac:      online=0
usb:     online=0
charger: online=0   type=Unknown
battery: status=Discharging  capacity=98
```

而原厂内核同一台设备、同一个固件：

```
ac:      online=0   type=USB_PD
usb:     online=1          ← USB 在线
battery: status=Full  capacity=100
```

## 二、排除过程（都是相同项）

| 检查项 | 结论 |
|---|---|
| USB 相关配置（29 项） | 与原厂**完全一致** |
| CHARGER 相关配置 | 与原厂**完全一致**（注：起初用错了对照基准） |
| DTB（设备树） | sha1 完全相同（`1c3040f0...`，96,883 字节） |
| PMIC 配置（MT6358） | 一致 |

## 三、真正的差异

从**真正的原厂内核**（`magisk_patch_ref.img`，`#1 SMP PREEMPT Tue Aug 31 2021`）提取配置对比：

| 配置 | 原厂 | 我们 |
|---|---|---|
| **`CONFIG_MTK_CHARGER`** | **not set** | **y** |
| `CONFIG_FUEL_SUMMARY` | y | 不存在 |
| `CONFIG_VIVO_BATTERY` / `VIVO_CHG_PARAM_*` | 符号存在 | 符号不存在 |
| `CONFIG_BQ25601D_CHARGER` / `BQ25890H_CHARGER` | 符号存在 | 符号不存在 |

## 四、根因

**原厂内核里根本不包含 MTK 的 `mtk_charger` 框架**，它有 vivo 自己的六层充电栈：

| 模块 | 作用 |
|---|---|
| PSYL | power supply lite |
| CHARGE | `charge_check`、`chg_type` |
| BATTERY | `battery_update`、`ctype` |
| CMS | `cms_check_fastchg_current` |
| VOTER | 充电投票仲裁 |

**我们的源码树（Y33s 开源版）没有这套 vivo 专有代码**——内核二进制里 `charge_check|PSYL|cms_check_fastchg` 关键字：原厂 33 处，我们 **0 处**。

所以我们的充电只能依赖 **TI 的 bq25890h / bq25601d** 这两颗充电 IC 驱动（DTS 里确实有节点，i2c7 上 `7-006a` / `7-006b`）：

```
arch/arm64/boot/dts/mediatek/cust_vivo_PD1934F_EX.dtsi
  bq25890h@6a { compatible = "ti,bq25890h";  reg = <0x6a>; }
  bq25601d@6b { compatible = "ti,bq25601d";  reg = <0x6b>; }
```

驱动 compatible 也匹配：
- `bq25890_charger.c`: `.compatible = "ti,bq25890h"`
- `bq25601.c`: `.compatible = "ti,bq25601d"`

**而我在修关机充电流氓循环时，把这两个驱动都关了**（`# CONFIG_CHARGER_BQ25890 is not set`、`# CONFIG_CHARGER_BQ25601 is not set`）：

```
驱动关闭
  → i2c7 上有设备节点但无驱动绑定
  → charger_dev 没有注册 "primary_chg"
  → mtk_charger 报 "*** Error : can't find primary charger ***"
  → USB/充电状态全部失效
```

## 五、修复

恢复两个驱动：

```
CONFIG_CHARGER_BQ25890=y
CONFIG_CHARGER_BQ25601=y
```

## 六、验证结果

| 检查项 | 修复后 |
|---|---|
| `can't find primary charger` | **0 次** ✅ |
| `ac/online` | **1** ✅ |
| `charger/online` | **1** ✅ |
| `battery/status` | **Charging** ✅ |
| `7-006a` 驱动绑定 | `bq25890-charger` ✅ |
| `7-006b` 驱动绑定 | `bq25601` ✅ |
| 充电类型 | `CT:3:3` ✅ |
| 充电电流 | `Ibat=209`（正，在充）✅ |

驱动 probe 日志：

```
bq25890-charger 7-006a: no DT props (-22), using safe defaults
bq25890-charger 7-006a: Could not probe irq pin.
bq25890-charger 7-006a: no irq resource, running without status interrupts
[bq25601_init] init start with i2c DTS
[bq25601_driver_probe] ...
```

注：`no DT props` 是因为我们的驱动按 MTK 通用属性解析，而 vivo 的 DTS 用的是自定义属性名（`vivo,int-gpio` 等），所以退回安全默认值运行——能充电，但缺少中断驱动的状态上报。

## 七、遗留问题

| 问题 | 说明 |
|---|---|
| **`Soc=-1`** | 电量计（fuel gauge）的 SOC 未知。原因：缺 vivo 的 `fuel summary` 框架 + 厂商 fuel-gauge 守护进程。目前用 `mtk_battery.c` 里我们加的 OCV 查表兜底 |
| **`usb online=0`** | USB PHY 不上报在线状态，但 `ac/charger` 正常，不影响充电 |
| **`ac type=Mains`** vs 原厂 `USB_PD` | 没有 PD 快充协商，只能普通充电 |
| **关机充电流氓循环** | 本次修复恢复充电后，该问题会重新出现（因为当初关 bq 驱动就是为了它），需另找根因 |

## 八、关键教训

1. **对照基准必须是真正的原厂**——这次一开始拿 `boot_base.img`（我们自己早期编译的 #129）当"原厂"，导致配置对比全部无效，绕了很久。
2. **判断"原厂"的方法**：看内核版本串的时间戳，真正的原厂是 `Tue Aug 31 12:39:23 CST 2021`。
3. **关掉一个驱动前要确认没有别人顶替**——bq 驱动是我们唯一的充电通路。
4. **源码树缺 vivo 专有代码是根本限制**，很多功能只能靠通用 MTK/上游实现顶替，行为会有差异。
