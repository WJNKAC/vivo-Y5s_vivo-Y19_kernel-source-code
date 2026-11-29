# 电量与 USB 检测逻辑：原厂实现完整分析

> 基于 Ghidra 12.1 反编译原厂内核（`history/analysis/stock.elf`，56,836 个符号）。
> Ghidra 工程保存在 `~/ghidra-proj/y19stock`，后续反编译新函数只需
> `analyzeHeadless ... -process stock.elf -noanalysis -postScript <脚本>`，几秒完成。

---

# 一、电量（capacity）

## 1.1 原厂数据链

```
① PMIC_AUXADC_ADC_OUT_FGADC_PCHR   （枚举 1999，寄存器 0x7cf）
   fgauge_get_zcv():
       zcv = (reg & 0xffff) * 54000 / 32768
   —— 上电时 FG 采集的初始电荷量，作为伪 OCV

② RTC spare 寄存器（RTC_FGSOC，RTC_AL_HOU bit8~14）
   fgauge_get_rtc_ui_soc():
       ui_soc = get_rtc_spare_fg_value() & 0x7f
   set_rtc_spare_fg_value():
       regmap_update_bits(...) + rtc_write_trigger()
   —— 把 UI SOC 持久化在 RTC 里，重启后恢复

③ PMIC 寄存器 0x634 / 0x635
   fgauge_get_coulomb():
       sign = (reg635 >> 15) & 1
       coulomb = ((reg634 >> 11) & 0x1f) | ((reg635 & 0x7fff) << 5)
   —— 21 位有符号库仑计数

④ 硬件初始化 fgauge_initial()
   pmic_set_register_value(0x5ff, 0)
   pmic_set_register_value(0x69e, 0)
   pmic_set_register_value(0x69d, 2)
   pmic_set_register_value(0x90c, 10)
   pmic_set_register_value(0x651, 0x7c)
   __const_udelay(...)
   pmic_read_interface(0xd9a, ...)

⑤ battery_get_property(CAPACITY=0x2a)
   → power_supply_lite_ioctrl_property(drvdata + 0x10, 1, prop, val)
```

## 1.2 关键结论

- **原厂不用 DTS 电池 profile**。`battery_meter.c` / `battery_common.c`
  在原厂二进制里根本没有（无 `profile_t0_num` 字符串），那套表在
  `CONFIG_MTK_GAUGE_VERSION=30` 下也不参与编译。
- **初始 SOC 来自硬件采样的上电电荷量**，之后靠库仑计数跟踪。
- **SOC 持久化在 RTC spare 寄存器**，重启不丢。

## 1.3 我们的实现

| 项 | 文件 | 状态 |
|---|---|---|
| RTC SOC 持久化 | `mtk_battery.c` | ✅ 实测生效 |
| OCV 种子 + 库仑跟踪（mode 2）| `mtk_battery.c` | ✅ 已实现 |
| OCV 校准偏移 +72mV | `mtk_battery.c` | ✅ 已实现 |
| UI_SOC 限速（30s/1%）| `mtk_battery.c` | ✅ 已实现 |

调试开关：

```bash
cat /proc/y19_batt_mode        # 0=原始OCV 1=限速 2=库仑跟踪
echo 2 > /proc/y19_batt_mode
```

实测日志：

```
[y19_batt] restored 100% from RTC spare (mode 1)
[y19_batt] FG seed 100.0% from OCV, coulomb -4
[y19_batt] FG track 100.0% (coulomb -4, delta 0)
```

---

# 二、USB 检测

## 2.1 完整调用链

```
mtu3 硬件 VBUS
  ↓
mtu3_u2_common_isr()                        mtu3_core.c:750
  if (u2comm & SUSPEND_INTR) {
      mtu3_gadget_suspend(mtu);
      #ifdef CONFIG_USB_MTU3_PLAT_PHONE
      disconnect_check(mtu);                mtu3_core.c:1068
      #endif
  }
  ↓
disconnect_check()
  mdelay(50)
  vbus_exist = mtu3_hal_is_vbus_exist()     = upmu_is_chr_det()
  if (vbus_exist) return;
  → 通知 gadget 断开
  ↓
usb_cable_connected()                       mtu3_dr_v2.c:95
  if (cable_mode == FORCEON) { connected = true; }   ← 强制模式
  else {
      chg_type = mtu3_hal_get_charger_type();
      connected = (chg_type == STANDARD_HOST || CHARGING_HOST);
      vbus_exist = mtu3_hal_is_vbus_exist();
      if (!vbus_exist) connected = false;
  }
  ↓
issue_connection_work(dr)                   extcon_usb.c
  ↓
usb_extcon_detect_cable()                   状态机
  none→device   : extcon_set_state_sync(EXTCON_USB, true)
  device→none   : extcon_set_state_sync(EXTCON_USB, false)
  host→none     : extcon_set_state_sync(EXTCON_USB_HOST, false)
```

## 2.2 找到的 bug

```c
/* mtu3_core.c:1068 修复前 */
void disconnect_check(struct mtu3 *mtu)
{
	if (!(mtu3_cable_mode == CABLE_MODE_FORCEON))
		return;          /* ← NORMAL 模式下永不检查断开 */
	...
}
```

而 `mtu3_plat_v2.c` 在缺少 `CONFIG_VIVO_CHARGING_NEW_ARCH` 时会：

```c
#ifndef CONFIG_VIVO_CHARGING_NEW_ARCH
	mtu3_cable_mode = CABLE_MODE_FORCEON;
	dev_info(dev, "vivo charging not config, force set mtu3_cable_mode to CABLE_MODE_FORCEON\n");
#endif
```

但 `cmode_effect_on()` 随后又把它切回 `CABLE_MODE_NORMAL`（实测日志
`cable_mode=1`）。

**结果：拔线 → SUSPEND_INTR → disconnect_check() → 立即返回 →
gadget 保持 configured → 用户态一直显示"USB 已连接"。**

## 2.3 修复

去掉 FORCEON 限制，任何模式都检查 VBUS：

```c
/* mtu3_core.c:1068 修复后 */
void disconnect_check(struct mtu3 *mtu)
{
	bool vbus_exist = false;

	mdelay(50);
	vbus_exist = mtu3_hal_is_vbus_exist();
	pr_info("vbus_exist:<%d>\n", vbus_exist);
	if (vbus_exist)
		return;
	...
}
```

FORCEON 真正强制 VBUS 时 `mtu3_hal_is_vbus_exist()` 返回 true，
后面的 `return` 依然生效，行为不变。

## 2.4 诊断节点

```
/proc/y19_usb_state

chrdet       = 1     ← PMIC CHRDET
chg_type     = 3     ← 充电器类型
cable_conn   = 0     ← vivo 层判定
```

配合 `cat /sys/class/dual_role_usb/dual-role-usb20/mode` 和
`cat /sys/class/udc/*/state` 可以定位是哪一层没响应。

---

# 三、产物

| 提交 | 内容 |
|---|---|
| `9fc706a1e` | RTC spare 持久化电量 |
| `757835de6` | `/proc/y19_usb_state` 诊断节点 |
| `5c8dfba9c` | `disconnect_check` 去掉 FORCEON 限制 |

| 镜像 | 说明 |
|---|---|
| `m254_rtc_soc.img.xz` | RTC 电量持久化 |
| `m255_usb_dbg.img.xz` | USB 诊断节点 |
| `m256_usb_disconnect.img.xz` | USB 断开修复（当前 `#30`）|

| 反编译输出 | 内容 |
|---|---|
| `/tmp/dec2.txt` | 电量相关 8 个函数 |
| `/tmp/dec3.txt` | RTC/PSYL 6 个函数 |
| `/tmp/decusb.txt` | `issue_connection_work` |
| `/tmp/decusb2.txt` | `do_connection_work` |

---

# 四、最终修复（已实测验证）

## 真正的根因（第三层）

经过三次尝试，最终定位到 `usb20.c` 的 `do_connection_work()`：

```c
usb_connected = usb_cable_connected();     /* = 0，判定正确 */

if (musb_force_on)
	usb_on = true;                          /* ← 覆盖了正确结果 */
else if (work->ops == CONNECTION_OPS_CHECK)
	usb_on = usb_connected;
else
	usb_on = (work->ops == CONNECTION_OPS_CONN ? true : false);
```

而 `musb_force_on` 在 probe 时被设成 1：

```c
/* usb20.c:2194 */
#ifndef CONFIG_VIVO_CHARGING_NEW_ARCH
	musb_force_on = 1;
	DBG(0, "vivo charging not config, force set musb_force_on to 1\n");
#endif
```

`CONNECTION_OPS` 枚举：

```c
enum CONNECTION_OPS {
	CONNECTION_OPS_DISC = 0,     /* 拔线 */
	CONNECTION_OPS_CHECK,        /* 检查 */
	CONNECTION_OPS_CONN,         /* 插入 */
};
```

**因为 `musb_force_on = 1`，连 `CONNECTION_OPS_DISC`（ops=0）都被强制成
`usb_on = true`，于是走 `do nothing` 分支，`musb_stop()` 不执行。**

## 修复

让显式的断开操作优先：

```c
if (work->ops == CONNECTION_OPS_DISC)
	usb_on = usb_connected;      /* ← 断开时用真实检测结果 */
else if (musb_force_on)
	usb_on = true;
else if (work->ops == CONNECTION_OPS_CHECK)
	usb_on = usb_connected;
else
	usb_on = (work->ops == CONNECTION_OPS_CONN ? true : false);
```

## 实测验证

拔线瞬间的完整日志：

```
[111.170] [MUSB]mt_usb_disconnect 697: [MUSB] USB disconnect
[111.170] do_connection_work 580: is_host<0>, power<1>, ops<0>
[111.170] usb_cable_connected 547: connected=0 vbus_exist=0 type=0
[111.171] musb_stop 1565: HDRC disabled          ← USB 控制器真的关闭
[111.171] do_connection_work 642: unlock          ← 释放 wakelock
```

重新插入：

```
[119.235] do_connection_work 580: is_host<0>, power<0>, ops<2>
[119.235] usb_cable_connected 547: connected=0 vbus_exist=1 type=3
[119.235] do_connection_work 629: lock            ← 重新启用
```

**`musb_stop: HDRC disabled` 是修复前从未出现的日志。**

## 三次尝试的演进

| 版本 | 改动 | 结果 |
|---|---|---|
| `m256` | `mtu3_core.c` 的 `disconnect_check` FORCEON 限制 | ❌ 修错了驱动栈（实际跑 MUSB）|
| `m257` | `usb20.c` 的 `musb_hal_is_vbus_exist` BYPASS | ❌ 下层已正确，被上层覆盖 |
| **`m258`** | **`do_connection_work` 里 `usb_on` 赋值顺序** | ✅ **验证通过** |

关键教训：`usb_cable_connected()` 和 `musb_hal_is_vbus_exist()` 都是**正确的**，
问题在最后一步把正确结果覆盖掉了。逐层往下修的时候，要确认修的那一层
是否真的被执行到。
