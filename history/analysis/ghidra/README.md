# Ghidra 反编译结果

原厂内核（`../stock.elf`）的反编译输出，由 Ghidra 12.1 生成。

## 复现

```bash
G=/home/laptop/ghidra-inst/ghidra_12.1.4_PUBLIC
$G/support/analyzeHeadless /home/laptop/ghidra-proj y19stock \
    -process stock.elf -noanalysis \
    -postScript DecBat.java -scriptPath /home/laptop/ghidra-scripts
```

工程 `~/ghidra-proj/y19stock` 已保存分析结果，后续只需 `-process`（秒级），
不需要重新 `-import`（30 分钟）。

## 脚本

| 脚本 | 反编译的函数 |
|---|---|
| `DecBat.java` | `fgauge_get_zcv`、`fgauge_get_coulomb`、`battery_get_property`、`battery_get_capacity`、`battery_get_vbat`、`fgauge_get_rtc_ui_soc`、`fgauge_initial`、`fgauge_enable_car_tune_value_calibration` |
| `DecBat2.java` | `power_supply_lite_ioctrl_property`、`power_supply_lite_set_property`、`get/set_rtc_spare_fg_value`、`fgauge_set_rtc_ui_soc`、`fgauge_get_coulomb` |
| `DecUsb.java` | `issue_connection_work`、`mt_usb_connect`、`mt_usb_disconnect` |
| `DecUsb2.java` | `do_connection_work` |

## 输出

| 文件 | 内容 |
|---|---|
| `dec2.txt` | 电量相关 8 个函数（403 行）|
| `dec3.txt` | RTC / PSYL 6 个函数（201 行）|
| `decusb.txt` | USB 连接工作队列（102 行）|
| `decusb2.txt` | USB 连接状态机（166 行）|

详见 [`../../../docs/POWER_USB_LOGIC.md`](../../../docs/POWER_USB_LOGIC.md)。
