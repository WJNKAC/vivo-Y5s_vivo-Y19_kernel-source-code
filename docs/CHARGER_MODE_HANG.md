# 关机充电动画不显示 —— 结论与修复

> 2026-11-29 定位并完成。**原始排查日志见 `history/old-docs/charger_mode_hang_full_log.md`**（含全部尝试与误判过程）。

## 一、症状

关机插充电器：bootloader 解锁警告 → 黑屏 → 警告 → 黑屏，无限循环，充电动画始终不出现。
真原厂 boot 能正常显示动画。

## 二、决定性证据：expdb 分区

```
boot_reason(3) = BR_WDT        # 不是 LK 显示问题，是 WDT 复位
rst from: kernel
```

即设备在**内核里被看门狗复位**，所以永远走不到画图那一步。

## 三、根因（三处，逐一修复）

### 1. `mtk_charger` 在关机充电模式下仍然完整 probe

它创建 `charger_thread` / `chgdet_thread` / PE4.0 / PDC 等线程并占用多把互斥锁，
在只有 `charger` class 服务的极简环境下硬死锁。pstore 现场：

```
INFO: task power_misc_thre:299 blocked for more than 150 seconds.
INFO: task qos_recv:332 blocked for more than 150 seconds.
khungtaskd → wdt_arch_reset: disable pwrap before wdt reset
```

### 2. 跳过 `mtk_charger` 后 `ac/online` 恒为 0

`do_charger_detect()` 不再运行 → `chg_type` 恒为 `CHARGER_UNKNOWN` →
`ac/online = 0` → `kpoc_charger` 打印 `charging source not available at KPOC starup`
并提前 `stop_backlight` 退出。

### 3. 缺 `charger_voltage` 属性节点

原厂属性名是 `charger_voltage`（设备节点 `/sys/devices/platform/battery/charger_voltage`），
我们的实现原先叫 `ADC_Charger_Voltage` 且挂在了错误的 device 上，`kpoc_charger` 取不到电压。

## 四、修复

| # | 位置 | 改动 |
|---|---|---|
| 1 | `mtk_charger.c: mtk_charger_probe()` | 开机模式为 `KERNEL_POWER_OFF_CHARGING_BOOT` / `LOW_POWER_OFF_CHARGING_BOOT` 时返回 `-ENODEV`（照抄 vivo `vts_core.c:1707` 的模式） |
| 2 | `mtk_chg_type_det.c: mt_ac_get_property()` | `ONLINE` 在 `chg_type == CHARGER_UNKNOWN` 时回退读 `PMIC_RGS_CHRDET` |
| 3 | 电池属性节点 | 补上原厂属性名 `charger_voltage` |

## 五、⚠️ 重要教训：不要在生产内核开 HUNG_TASK 检测

`CONFIG_DETECT_HUNG_TASK` 开启后：

- `mtk_power_misc.c` 的 `power_misc_thre` 用 `wait_event` **无限等待是合法设计**
- 但被 hung_task 判成"阻塞超过 150 秒"
- MTK 的 `khungtaskd` 检测到后**直接执行 `wdt_arch_reset`**
- 结果：设备每 150 秒复位一次，比原问题更严重

即使 `CONFIG_BOOTPARAM_HUNG_TASK_PANIC=n` 也无效，因为复位逻辑在 MTK 的
`khungtaskd` 里。**`DETECT_HUNG_TASK` / `SOFTLOCKUP_DETECTOR` / `LOCKUP_DETECTOR`
都不能在 MTK 平台的生产内核里开启。**

## 六、验证

| 检查项 | 结果 |
|---|---|
| `/sys/fs/pstore` | 空（无崩溃） |
| expdb 新增 WDT 复位 | 无 |
| 开机充电动画 | 正常显示 |

## 七、动画时长是 8 秒，本来就对

逆向 `kpoc_charger` 得到 `mov.w r2, #8000`（8000 ms）。之前"闪一下就没了"
是因为它在 `charging source not available` 处提前退出，不是时长配错。

## 八、仍未实现

- 按键唤醒重显：`kpoc_charger` 通过 uevent 监听 `pwrkeys`，内核侧尚未发对应事件。

## 相关文档

- 充电链路本身（插 USB 不识别）见 `docs/CHARGING_FIX.md`
- 按键 → 显示链路反汇编见 `docs/KPOC_KEY_LOGIC.md`
