# 当前实现状态（2026-11-28）

## 一、内核基线
- 源码：`~/k68/src`（4.14.186-gad7f38939-dirty）
- 最新镜像：`m218.img` = 内置 AW87XXX 功放驱动 + 机器驱动挂钩
- 构建：`env CONFIG_WLAN_DRV_BUILD_IN=y CONFIG_MTK_TC10_FEATURE=y bash mk.sh -j8 Image`
- 打包：`~/k68/kptools unpack/repack`，基底 `~/k68/labs/Y19/images/boot_base.img`

## 二、已验证可用的功能

| 功能 | 状态 | 验证方式 |
|---|---|---|
| **外放** | ✅ 已修复 | dmesg: spk on/off ret=0；实听出声 |
| **听筒** | ✅ 正常 | 音量君应用实测 |
| **耳机** | ✅ 正常 | 实听 |
| **WiFi/BT/GPS/FM** | ✅ 内置生效 | p2p0 节点、console 日志、wifi 可开关 |
| **传感器** | ⚠️ 代码已修，待实机复核 | 需用户确认应用能否读到数据 |

## 三、已应用的源码修改

| 文件 | 修改 | 目的 |
|---|---|---|
| `sound/soc/codecs/aw87xxx/`（7 个 .c + 头文件） | 新增整套驱动 | 补回被裁掉的功放驱动 |
| `sound/soc/codecs/aw87xxx/aw87xxx.c` | 补 compatible `awinic,aw87339_pa` | 匹配本机 DT 节点 |
| 同上 | 新增 `aw87xxx_vendor_profile_load()` + `aw87xxx_ext_spk_enable()` | 兼容厂商 28 字节 profile bin |
| `sound/soc/mediatek/mt6768/mt6768-mt6358.c` | `spk_amp_event` 挂钩 | 播放自动开关功放 |
| `sound/soc/codecs/Kconfig` + `Makefile` | 接入 `CONFIG_SND_SOC_AW87XXX` | 构建集成 |
| `drivers/misc/mediatek/sensors-1.0/hwmon/include/sensor_event.h` | `word[11]` → `word[9]` | 事件结构与原厂对齐（48 字节） |
| `drivers/misc/mediatek/sensors-1.0/alsps/alsps.c` | 移除越界写 | 防踩内存 |
| `sound/soc/mediatek/common/mtk-afe-platform-driver.c` | memif 边界保护 | 修 tinycap 内核崩溃 |
| `kernel/module.c` | vendor 模块 blocklist + init 门控 | 屏蔽厂商模块冲突 |
| 连接性（BT/WiFi/GPS/FM） | 内置编译 | 修复 wmt_drv 地址空间不匹配 |

## 四、其他功能状态（非音频）

### 已验证可用
| 功能 | 证据 |
|---|---|
| 电池/充电 | AC powered，level 99，temp 22°C，status=charging |
| 触摸 | input: vivo_ts（event3） |
| 指纹 | HAL service `gf3658` 运行中，IRQ `irq/31-goodix_f` 在线 |
| 按键 | input: mtk-kpd |
| 耳机检测 | input: ACCDET |
| 相机 HAL | `dumpsys media.camera`：5 个 camera device |
| WiFi/BT/GPS/FM | 内置驱动生效；RSSI/速率已修复（-57 / 390Mbps） |
| TF 卡 | FAT32 挂载成功、读写正常（29G）；exFAT 驱动已内置 |

### 未实现 / 未验证
| # | 项 | 现状 | 优先级 |
|---|---|---|---|
| 1 | ~~WiFi RSSI/速率异常~~ | ✅ **已修复 2026-11-28**：补 TX_RETRIES/RX_BITRATE/CONNECTED_TIME 字段 | 完成 |
| 2 | **传感器应用层识别** | 代码已按原厂结构修正（word[9]），尚未实机复核 | 待复核 |
| 3 | **相机实际拍照/录像** | HAL 检测到 5 个设备，但 P2/DCP/115→97 等画质项未验证 | 背景 |
| 4 | ~~exFAT / TF 卡~~ | ✅ **已修复 2026-11-28**：移植开源 exfat-nofuse 内置，exfat 已注册；TF 卡读写正常 | 完成 |
| 5 | **SVP / DRM 视频** | svp 符号缺失，未测 | 低 |
| 6 | **fpsgo WARNING 刷屏** | xgf.c:1441 每帧告警，影响日志阅读 | 低（cosmetic） |
| 7 | **vivo 私有框架** | rsc_/pem_/fuelsummary_ 等 1775 个符号缺失，核心功能不依赖 | 低 |
| 8 | **B 轨开机结果** | 自编模块路线验证，三轮未报 | 欠账 |

### 说明
MISSING_LIST 的 1775 个非音频缺失符号中，绝大多数是 vivo 私有性能/电源框架
（rsc/pem/fuelsummary/svp）与厂商扩展接口（goodix/vts 的调试节点），
核心功能（触摸/指纹/充电/相机 HAL）不依赖它们。
