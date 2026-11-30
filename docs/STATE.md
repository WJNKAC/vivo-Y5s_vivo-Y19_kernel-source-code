# 当前实现状态

> 更新于 2026-11-30。只列结论与证据，排查过程见各专题文档。

## 一、内核基线

| 项 | 值 |
|---|---|
| 源码树 | `src/vivo_y19/`（4.14.186-gad7f38939-dirty） |
| 构建 | `env CONFIG_WLAN_DRV_BUILD_IN=y CONFIG_MTK_TC10_FEATURE=y make -j12 Image` |
| 打包 | `kptools unpack/repack`，基底 `boot_base.img` |
| 当前发布镜像 | `history/images/m272_release.img.xz`，内核 `#46` |
| 上一个回滚点 | `/data/local/tmp/boot_prev_m258.img`（m258，内核 `#32`） |

**必须导出** `CONFIG_WLAN_DRV_BUILD_IN` 与 `CONFIG_MTK_TC10_FEATURE`，否则
connectivity 驱动被静默丢弃（镜像小 2.8 MB，WiFi/BT 全失效）。

## 二、功能状态

| 功能 | 状态 | 关键证据 |
|---|---|---|
| 外放 / 听筒 / 耳机 | ✅ | AW87339 驱动整族移植，实听出声 |
| WiFi / BT / GPS / FM | ✅ | 内置编译，`wlan0` UP，`wmt` 日志正常 |
| WiFi RSSI / 速率 | ✅ | `get_station` 补字段 |
| 传感器 | ✅ | 事件结构 `word[9]` 对齐，HAL 可读 |
| exFAT / TF 卡 | ✅ | exfat-nofuse 内置 |
| WebView / zygote | ✅ | `CONFIG_DEBUG_FS` 相关崩溃已修 |
| KVM | ✅ | `/dev/kvm` 可用；**不要升级 preloader** |
| 关机充电动画 | ✅ | 见 `docs/CHARGER_MODE_HANG.md` |
| USB 拔线检测 | ✅ | `CONNECTION_OPS_DISC` 优先于 `musb_force_on`，拔线后 `musb_stop` |
| 电量 / 满电提示 | ✅ | 复刻原厂 FG 逻辑，见 `docs/VIVO_FG_REVERSE.md` |
| eMMC CQ 超时 | ⚠️ | 偶发开机卡动画，未出规避补丁（见 `Problems.md`） |

## 三、已应用的关键源码修改

| 文件 | 修改 | 目的 |
|---|---|---|
| `sound/soc/codecs/aw87xxx/` | 新增整套驱动 + `aw87xxx_vendor_profile_load()` | 补回被裁掉的功放族 |
| `sound/soc/mediatek/mt6768/mt6768-mt6358.c` | `spk_amp_event` 挂钩 | 播放自动开关功放 |
| `drivers/misc/mediatek/sensors-1.0/hwmon/include/sensor_event.h` | `word[11]` → `word[9]` | 事件结构对齐原厂 48 字节 |
| `drivers/misc/mediatek/sensors-1.0/alsps/alsps.c` | 移除越界写 | 防踩内存 |
| `drivers/misc/mediatek/usb20/mt6768/usb20.c` | `CONNECTION_OPS_DISC` 优先；`musb_hal_is_vbus_exist()` 读 CHRDET | 修拔线后仍显示已连接 |
| `drivers/power/supply/mediatek/charger/mtk_charger.c` | 充电模式下 probe 返回 `-ENODEV` | 修关机充电动画死锁 |
| `drivers/power/supply/mediatek/charger/mtk_chg_type_det.c` | `ac/online` CHRDET 兜底；新增 `/proc/y19_usb_state` | 修 KPOC 判据 |
| `drivers/power/supply/mediatek/battery/mtk_battery.c` | 原生 FG 逻辑（`read_hw_ocv` / `fgauge_get_coulomb` / RTC 融合 / 电压域纠正） | 复刻原厂电量逻辑 |
| `kernel/module.c` | vendor 模块 blocklist + init 门控 | 屏蔽厂商模块冲突 |

## 四、已知限制

- 原厂的 vivo 专有框架（`power_supply_lite` / `meter` / `battery` / `charge` 六层栈）
  在开源包里**只有头文件**，只能按原厂 vmlinux 逆向后等价实现。
- 部分实现是等价近似而非逐行复刻，具体差异在对应文档末尾列出。
