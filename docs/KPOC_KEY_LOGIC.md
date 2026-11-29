# 关机充电模式：按键 → 显示 的完整逻辑分析

> 基于原厂内核符号表（`history/analysis/stock.elf`，56,836 个符号）和
> `history/analysis/kpoc_charger` 的 Thumb-2 反汇编。

## 一、链路总览

```
① 按键硬件中断
   ↓
② kpd_pmic_pwrkey_hal              ffffff8008b419d8
     input_event(dev, EV_KEY(1), KEY_POWER(116), 1)
     input_event(dev, EV_SYN(0), 0, 0)
   ↓
③ 内核 input 子系统 → /dev/input/event2  (gf-keys)
   ↓
④ kpoc_charger 的 uevent/input 监听读到按键
   ↓
⑤ kpoc_charger 调 ioctl(fb0, FBIOBLANK, FB_BLANK_UNBLANK)
   ↓
⑥ mtkfb_blank → primary_display_resume      ffffff8008984178
   ↓
⑦ 显示点亮 → 重新绘制充电动画
```

## 二、各环节的原厂实现

### 1. 电源键处理：`kpd_pmic_pwrkey_hal`

```asm
ffffff8008b419d8 <kpd_pmic_pwrkey_hal>:
b419fc: cmp   w19, #0x0
b41a00: cset  w3, ne            ; value = (down != 0)
b41a04: mov   w1, #0x1          ; EV_KEY
b41a08: mov   x0, x8            ; input_dev
b41a0c: bl    input_event       ; input_event(dev, EV_KEY, keycode, value)
b41a10: ldr   x0, [x20, #152]
b41a14: mov   w1, wzr           ; EV_SYN
b41a20: bl    input_event       ; 同步事件
```

**标准 `input_event` 调用，没有任何针对充电模式的分支。**

### 2. 按键的 suspend/resume：整段被编译掉

```c
static int kpd_pdrv_suspend(struct platform_device *pdev, pm_message_t state)
{
	kpd_suspend = true;
#ifdef MTK_KP_WAKESOURCE          /* ← 整个树里都没有定义这个宏 */
	if (call_status == 2) {
		kpd_print("kpd_early_suspend wake up source enable!!\n");
	} else {
		kpd_wakeup_src_setting(0);
	}
#endif
	return 0;
}
```

原厂反汇编印证了这一点：

```asm
ffffff8008b41168 <kpd_pdrv_suspend>:
b41174: ldr  w8, [x8, #144]        ; 只有调试开关判断
b41188: mov  w0, #0
b41190: ret                        ; 直接返回，什么都不做
```

**结论：原厂和我们的内核在这里完全一致——suspend 时不会关闭按键。**

### 3. `ConditionEnterSuspend` 是弱符号死代码

```c
bool __attribute__ ((weak)) ConditionEnterSuspend(void)
{
	return true;
}
```

```asm
ffffff8008b41748 <ConditionEnterSuspend>:
b41748: mov  w0, #0x1
b4174c: ret
```

因为它被 `#ifdef MTK_KP_WAKESOURCE` 包着，而该宏未定义，所以 `kpd_wakeup_src_setting()` 不会被调用。

### 4. 显示点亮：唯一的入口是 `FBIOBLANK`

反汇编显示驱动范围（`0xffffff8008800000` - `0xffffff8008b00000`）后统计
`primary_display_resume` 的调用者：

```
2 × mtkfb_aod_mode_switch
3 × mtkfb_blank              ← FBIOBLANK ioctl
1 × oled_hlpmmode_store
1 × process_dbg_opt
```

**`mtkfb_blank` 是唯一由用户态触发的入口**——`ioctl(fb0, FBIOBLANK, FB_BLANK_UNBLANK)`。

### 5. 触摸 HAL 不是责任方

```
/vendor/etc/init/vendor.vivo.hardware.bbkts@1.0-service.rc:

service vivo-bbkts-hal-1-0 /vendor/bin/hw/vendor.vivo.hardware.bbkts@1.0-service
	class hal
```

`class hal` 只在正常启动时拉起，**关机充电模式下不会运行**。

## 三、对比结论

| 环节 | 原厂 | 我们 | 差异 |
|---|---|---|---|
| 电源键处理 | `input_event` | `input_event` | **无** |
| `kpd_pdrv_suspend/resume` | `MTK_KP_WAKESOURCE` 未定义 → 编译掉 | 同 | **无** |
| `ConditionEnterSuspend` | 弱符号返回 true（死代码） | 同 | **无** |
| 显示点亮 | `FBIOBLANK` → `mtkfb_blank` | 同 | **无** |
| 触摸 HAL | `class hal`，充电模式不跑 | 同 | **无** |

**内核侧的按键和显示逻辑两边完全一致。**

## 四、剩余疑点：注册/扫描时序

`gf-keys` 来自指纹驱动：

```c
/* drivers/input/fingerprint/gf9518/gf_spi_tee.c:80 */
#define GF_INPUT_NAME "gf-keys"

/* gf_probe() 第 217 行 */
if (input_register_device(gf_dev->input)) { ... }
```

`gf_probe` 中间有 8 个 `goto err_*` 失败出口，但都是内核态资源
（regulator、class_create、device_create、sysfs、cdev），**不依赖用户态服务**。

而 `kpoc_charger` 启动很早（`class charger`），它**只扫描一次** `/dev/input/`：

```
charger: scan_dir(), open_device /dev/input/event2
charger: pwrkeys[0]:116
charger: pwrkeys[1]:107
```

**推测：如果 `gf-keys` 的 probe 晚于 `kpoc_charger` 的 `scan_dir()`，
`kpoc_charger` 就找不到设备，之后再也不会重试。**

内核链接顺序 / 驱动初始化顺序 / async probe 都会影响这个时机。

## 五、如何验证

需要知道充电模式下、`kpoc_charger` 扫描时 `event2` 是否已存在。

| 手段 | 可行性 |
|---|---|
| adb | ❌ 充电模式只有 `class charger` 服务 |
| pstore | ❌ 只在 panic 时刷写 |
| MTK RAM console | ❌ `/proc/consoles` 只有 `ttyS0` 和 `pstore-1`，ram_console 未注册 |
| expdb | ❌ 只有 LK 日志 |
| 串口 | ✅ 但需要拆机接线 |

## 六、可选的修复方向（未验证）

如果确认是时序问题，可以：

1. 在 `gf_probe` 里把 `input_register_device` 提前（在 sysfs/cdev 之前）
2. 把指纹驱动的初始化优先级提到 `subsys_initcall`
3. 在 `kpoc_charger` 侧加重试（需要改用户态程序）

## 七、相关产物

| 文件 | 说明 |
|---|---|
| `history/analysis/kpoc_charger` | 原厂用户态程序（33KB） |
| `history/analysis/kc.asm` | 它的 Thumb-2 反汇编（5,179 行） |
| `history/analysis/stock.elf` | 原厂内核 + 56,836 个恢复的符号（35MB，gitignore） |
| `history/analysis/README.md` | 复现方法与关键地址索引 |
| `docs/CHARGER_MODE_HANG.md` | 充电动画本身的完整排查记录 |
