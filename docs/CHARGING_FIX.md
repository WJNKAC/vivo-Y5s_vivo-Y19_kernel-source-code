# 插 USB 不识别充电 —— 结论与修复

> 2026-11-29 定位并完成。**原始日志见 `history/old-docs/charging_fix_full_log.md`**（含被合并进来的关机充电动画排查附录）。

## 一、现象

```
ac:      online=0
usb:     online=0
charger: online=0   type=Unknown
battery: status=Discharging
```

同一台设备、同一固件跑原厂内核时：`usb/online=1`、`battery/status=Full`。

## 二、排除过程（全部与原厂一致）

| 检查项 | 结论 |
|---|---|
| USB 相关配置（29 项） | 一致 |
| CHARGER 相关配置 | 一致 |
| DTB | sha1 相同（96,883 字节） |
| PMIC 配置（MT6358） | 一致 |

## 三、真正的差异

对照**真原厂内核**（`magisk_patch_ref.img`，`#1 SMP PREEMPT Tue Aug 31 12:39:23 CST 2021`）：

| 配置 | 原厂 | 我们 |
|---|---|---|
| `CONFIG_MTK_CHARGER` | **not set** | **y** |
| `CONFIG_FUEL_SUMMARY` | y | 不存在 |
| `CONFIG_VIVO_BATTERY` / `VIVO_CHG_PARAM_*` | 存在 | 不存在 |
| `CONFIG_BQ25601D_CHARGER` / `BQ25890H_CHARGER` | 存在 | 不存在 |

## 四、根因

原厂内核**不包含 MTK 的 `mtk_charger` 框架**，而是 vivo 自己的六层充电栈
（PSYL / CHARGE / BATTERY / CMS / VOTER …）。这套代码不在开源包里：
内核二进制关键字 `charge_check|PSYL|cms_check_fastchg` 原厂 33 处，我们 **0 处**。

因此我们的充电只能依赖 TI 的两颗充电 IC 驱动（DTS 里 `i2c7` 上的 `7-006a` / `7-006b`）：

```
bq25890h@6a { compatible = "ti,bq25890h"; }
bq25601d@6b { compatible = "ti,bq25601d"; }
```

**而我在修关机充电死锁时把这两个驱动都关了**（`# CONFIG_CHARGER_BQ25890 is not set` 等）：

```
驱动关闭 → i2c 上有节点但无驱动绑定 → 没有注册 primary_chg
        → mtk_charger 报 can't find primary charger → 充电状态全失效
```

## 五、修复

```
CONFIG_CHARGER_BQ25890=y
CONFIG_CHARGER_BQ25601=y
```

## 六、验证

| 检查项 | 修复后 |
|---|---|
| `can't find primary charger` | 0 次 |
| `ac/online` / `charger/online` | 1 / 1 |
| `battery/status` | Charging |
| `7-006a` / `7-006b` 绑定 | `bq25890-charger` / `bq25601` |
| 充电电流 | 正向（在充） |

注：`bq25890-charger 7-006a: no DT props (-22), using safe defaults` 是正常的——
我们的驱动按 MTK 通用属性名解析，vivo 的 DTS 用自定义属性名，退回安全默认值仍可充电，
但缺少中断驱动的状态上报。

## 七、遗留状态（2026-11-30 更新）

| 问题 | 状态 |
|---|---|
| `Soc=-1`（电量未知） | ✅ **已解决**：按原厂 vmlinux 复刻原生 FG，见 `docs/VIVO_FG_REVERSE.md` |
| 关机充电动画循环 | ✅ **已解决**：见 `docs/CHARGER_MODE_HANG.md` |
| `usb/online=0` | ⚠️ 仍在，但 `ac`/`charger` 正常，不影响充电 |
| `ac type=Mains` vs 原厂 `USB_PD` | ⚠️ 无 PD 快充协商，只能普通充电 |

## 八、关键教训

1. **对照基准必须是真原厂**：一开始拿 `boot_base.img`（我们自己早期编译的 `#129`）当"原厂"，
   配置对比全部无效，绕了很久。判断方法：看内核版本串时间戳。
2. **关掉一个驱动前要确认没有别人顶替**：bq 驱动是我们唯一的充电通路。
3. **源码树缺 vivo 专有代码是根本限制**：很多功能只能靠通用 MTK/上游实现顶替，行为会有差异。
