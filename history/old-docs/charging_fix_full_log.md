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

---

# 附录：关机充电动画不显示的排查（2026-11-29）

## 现象

- 原厂 boot：警告画面 → 充电动画 → 正常熄屏
- 我们的 boot：警告 → 黑屏 → 警告 → 黑屏 → 无限循环

## 充电动画的实现

`/system/etc/init/kpoc_charger.rc`：

```
on charger
    start kpoc_charger

service kpoc_charger /system/bin/kpoc_charger
    class charger
    group system wakelock
    capabilities BLOCK_SUSPEND SYS_ADMIN SYS_BOOT
```

动画由 `/system/bin/kpoc_charger`（33KB，vivo 自带）直接画到 framebuffer。它读取这些节点：

| 节点 | 我们的内核 |
|---|---|
| `/sys/class/power_supply/ac/online` | ✅ 存在（充电时 =1） |
| `/sys/class/power_supply/battery/current_now` | ✅ 存在 |
| `/sys/class/power_supply/battery/resistance` | ❌ 不存在（**但原厂内核同样不存在**，已排除） |
| `/sys/class/BOOT/BOOT/boot/boot_mode` | ✅ 存在 |
| `/dev/graphics/fb0` | ✅ 存在（system graphics） |
| `/sys/class/leds/lcd-backlight/max_brightness` | ✅ 存在（2047） |

## 循环的直接原因（已修复）

`drivers/power/supply/mediatek/charger/mtk_charger.c`：

```c
static void kpoc_power_off_check(struct charger_manager *info)
{
	if (boot_mode == KERNEL_POWER_OFF_CHARGING_BOOT || ...) {
		if (atomic_read(&info->enable_kpoc_shdn)) {
			vbus = battery_get_vbus();
			if (vbus >= 0 && vbus < 2500 && !mt_charger_plugin()) {
				kernel_power_off();      /* ← 主动关机 */
			}
		}
	}
}
```

两个条件在我们的配置下同时成立：

1. `mt_charger_plugin()` 返回 `cti->plugin`，该值只由 **TCPC 插拔通知**更新。
   而 `CONFIG_MTK_USB_TYPEC` / `CONFIG_TYPEC_TCPM` 都关闭，`cti->plugin` 恒为 0
   → `!mt_charger_plugin()` 恒为 true。
2. 充电线程首次轮询时电池驱动可能未就绪，`battery_get_vbus()` 返回 0
   → `vbus >= 0 && vbus < 2500` 成立。

结果：进充电模式后第一次轮询就 `kernel_power_off()`，LK 又检测到充电器再启动，形成
「警告 → 黑屏 → 警告」的死循环。

**处理**：注释掉 `kpoc_power_off_check(info);` 调用（编译器确认 `unused function` 警告）。
副作用：关机充电模式下拔掉充电器不会自动关机（正常使用影响很小）。

## 与真原厂的差异

真原厂内核（`magisk_patch_ref.img`，`#1 SMP PREEMPT Tue Aug 31 12:39:23 CST 2021`）
的配置里**完全没有** `CONFIG_MTK_KERNEL_POWER_OFF_CHARGING` 这个符号——vivo 用自己的
充电框架（`VIVO_CHARGING_NEW_ARCH=y`、`VIVO_*_CHARGING` 系列）接管关机充电，
不走 MTK 这段 KPOC 代码。我们的树没有这些 vivo 符号，只能沿用 MTK 实现。

## 待验证

刷入取消 KPOC 关机检查的内核后，需要实测：

1. 关机 + 插充电器 → 是否还循环？
2. 如果不循环，充电动画是否出现？
3. 如果仍无动画，重点查 `battery/resistance` 缺失是否让 `kpoc_charger` 提前退出。

## 排除项：battery/resistance

`/system/bin/kpoc_charger` 的字符串里引用了 `battery/resistance`，一开始怀疑是该节点缺失
导致动画程序提前退出。但对比内核二进制后排除：

```
"resistance" 作为独立 power_supply 属性名：原厂内核 = 0 处，我们的内核 = 0 处
（出现的 resistance-ratio / meter_io_resistance / fg_dump_table 均无关）
```

即原厂内核同样没有这个属性，其充电动画仍正常 → `kpoc_charger` 能容忍该节点缺失。

## 充电模式的判定链路（完整）

内核在 `mtk_chg_type_det.c` 里判定是否处于关机充电模式：

```c
ret = get_boot_mode();
if (ret == KERNEL_POWER_OFF_CHARGING_BOOT || ret == LOW_POWER_OFF_CHARGING_BOOT)
	cti->tcpc_kpoc = true;
pr_info("%s KPOC(%d)\n", __func__, cti->tcpc_kpoc);
```

- `boot_mode` 来自 LK 写入的 boot tag，内核通过
  `/sys/class/BOOT/BOOT/boot/boot_mode` 暴露给用户空间
- 正常启动：`boot_mode = 0`，日志 `mt_charger_probe KPOC(0)`
- 关机充电：`boot_mode = 8`（`KERNEL_POWER_OFF_CHARGING_BOOT`），应为 `KPOC(1)`

两处会导致 `kernel_power_off()` 的路径：

1. **`kpoc_power_off_check()`**（`mtk_charger.c`）——已注释禁用
   条件：`vbus >= 0 && vbus < 2500 && !mt_charger_plugin()`
2. **TCPC 拔插通知里的 KPOC 分支**（`mtk_chg_type_det.c:392`）
   ```c
   if (cti->tcpc_kpoc) {
       vbus = battery_get_vbus();
       queue_work(pwr_off_wq, &cti->pwr_off_work);
   }
   ```
   需要有 TCPC 驱动发出 `TCP_NOTIFY_TYPEC_STATE`；本内核未开
   `CONFIG_MTK_USB_TYPEC`，该路径不会触发。

## 当前验证状态

设备运行的 `#4` 内核已禁用路径 1。当前正常启动下：

```
/sys/class/power_supply/   → ac battery bq25890-charger charger usb
/sys/class/BOOT/BOOT/boot/boot_mode → 0
dmesg: mt_charger_probe KPOC(0)
```

`kpoc_charger` 的 18 个依赖库全部存在于 `/system/lib`，`/dev/graphics/fb0`、
背光节点也都在——动画程序的运行条件齐备。

剩下只需要实测充电模式是否还会循环。

## 第二处（也是真正生效的）关机路径 —— 2026-11-29 第二次实测后

第一次只注释了 `kpoc_power_off_check()`，实测**仍然循环**，且 `/proc/last_kmsg` 是 0 字节
（说明不是 panic，而是有序关机）。继续排查发现另一处：

`drivers/power/supply/mediatek/charger/mtk_chg_type_det.c`

```c
static int mt_charger_online(struct mt_charger *mtk_chg)
{
	if (!mtk_chg->chg_online) {
		boot_mode = get_boot_mode();
		if (boot_mode == KERNEL_POWER_OFF_CHARGING_BOOT || ...) {
			pr_notice("%s: Unplug Charger/USB\n", __func__);
			if (system_state != SYSTEM_POWER_OFF)
				kernel_power_off();       /* ← 第二条 */
		}
	}
}
```

`chg_online` 的唯一赋值点：

```c
case POWER_SUPPLY_PROP_ONLINE:
	mtk_chg->chg_online = val->intval;   /* 由外部驱动 set_property */
	mt_charger_online(mtk_chg);
```

而 `chg_online` 初值是 `false`（probe 时 `mt_chg->chg_online = false;`），本树上没有任何驱动
调用 `power_supply_set_property(usb_psy, ONLINE, ...)`，所以它**永远是 false**。

同时 `usb/online` 的取值逻辑也印证了这一点：

```c
case POWER_SUPPLY_PROP_ONLINE:
	val->intval = 0;
	/* Force to 1 in all charger type */
	if (mtk_chg->chg_type != CHARGER_UNKNOWN)
		val->intval = 1;
```

我们实测 `usb/online = 0`，而真原厂是 `1`（`ac type=USB_PD`）——说明本树的充电类型检测
没有把 `chg_type` 置成有效值，`chg_online` 也就起不来。

→ KPOC 模式下 `mt_charger_online()` 判定"充电器已拔出"，直接关机 → 循环。

已在 `#5` 内核中注释该 `kernel_power_off()`。

## 其余 kernel_power_off 路径核查结果

| 位置 | 触发条件 | 是否相关 |
|---|---|---|
| `mtk_chg_type_det.c:350` `tcpc_power_off_work_handler` | TCPC 拔插通知 | ❌ 未开 TCPC |
| `mtk_battery_core.c:1692/2211/2229` | 电池被拔出 | ❌ 电池在位 |
| `battery_meter_fg_20.c:4422` | FG 守护进程下发 SET_POWEROFF | ⚠️ 需该守护进程存在，本机未见 |
| `mtk_power_misc.c:194` | 过温 | ❌ 未过温 |
| `mt6362-chg.c:650` | MT6362 充电 IC | ❌ 未使用该 IC |
