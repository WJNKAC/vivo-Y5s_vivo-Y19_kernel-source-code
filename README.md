# vivo Y19（PD1934F / MT6768 / k68v1_64）自建内核工作区

本目录存放 Y19 自建 4.14.186 内核的全部资料：源码快照、构建脚本、修复文档、逆向分析与镜像归档。

**本 README 只做总览**，具体技术内容全部在下列文档里，请按需查阅。

---

## 一、文档索引

### 1.1 状态与清单（先读这两个）

| 文档 | 内容 |
|---|---|
| [docs/STATE.md](docs/STATE.md) | **当前实现状态总览**：内核基线、已验证功能、已应用的源码修改表 |
| [Problems.md](Problems.md) | **尚未解决的问题清单**（已修复项不在其中） |
| [docs/MISSING_LIST.md](docs/MISSING_LIST.md) | 原厂有、本树缺失的符号清单（按驱动分组，标注是否已补齐） |

### 1.2 电量与充电

| 文档 | 内容 |
|---|---|
| [docs/VIVO_FG_REVERSE.md](docs/VIVO_FG_REVERSE.md) | **原厂 FG 架构逆向与复刻**：`power_supply_lite` / `meter` 分层、`meter_lib` 结构体偏移、原生 OCV 与库仑取数、电压域漂移纠正、全部实测数据 |
| [docs/BATTERY_CAPACITY.md](docs/BATTERY_CAPACITY.md) | 电量显示逻辑 —— **已合并进 VIVO_FG_REVERSE，仅留指针** |
| [docs/POWER_USB_LOGIC.md](docs/POWER_USB_LOGIC.md) | 电量与 USB 检测的原厂实现分析（基于 Ghidra 反编译） |
| [docs/CHARGING_FIX.md](docs/CHARGING_FIX.md) | 插 USB 不识别充电：根因与修复（原始日志在 `history/old-docs/`） |
| [docs/CHARGER_MODE_HANG.md](docs/CHARGER_MODE_HANG.md) | 关机充电动画不显示：根因与修复（原始日志在 `history/old-docs/`） |
| [docs/KPOC_KEY_LOGIC.md](docs/KPOC_KEY_LOGIC.md) | 关机充电：按键 → 显示的完整逻辑（`kpoc_charger` Thumb-2 反汇编） |

### 1.3 音频

| 文档 | 内容 |
|---|---|
| [docs/AUDIO_FIX.md](docs/AUDIO_FIX.md) | 外放无声修复：AW87339 智能功放驱动整族缺失 → 整族移植 |
| [docs/AUDIO_LOCATION.md](docs/AUDIO_LOCATION.md) | 音频无声的定位报告（逐层排除，每项附实测证据） |

### 1.4 连接性、传感器与存储

| 文档 | 内容 |
|---|---|
| [docs/CONNECTIVITY_BUILD_IN.md](docs/CONNECTIVITY_BUILD_IN.md) | WiFi/BT 驱动以内核内置方式编译的配方（解决 ABI 偏移不匹配） |
| [docs/SENSOR_FIX.md](docs/SENSOR_FIX.md) | 传感器数据通路修复（事件结构 `word[11]→word[9]` 对齐） |
| [docs/WIFI_RSSI.md](docs/WIFI_RSSI.md) | WiFi RSSI / 速率异常修复（`get_station` 缺字段） |
| [docs/EXFAT.md](docs/EXFAT.md) | exFAT 与 TF 卡支持 |

### 1.5 系统与虚拟化

| 文档 | 内容 |
|---|---|
| [docs/KVM.md](docs/KVM.md) | KVM 可行性验证与启用（EL2、preloader 版本、GZ 的关系） |
| [docs/DEBUGFS_FIX.md](docs/DEBUGFS_FIX.md) | DEBUG_FS 导致的 WebView / zygote 崩溃修复 |
| [docs/APATCH.md](docs/APATCH.md) | APatch / KernelPatch 集成记录（含"必须用 app 内修补"的结论） |

### 1.6 逆向分析与归档

| 文档 | 内容 |
|---|---|
| [history/analysis/README.md](history/analysis/README.md) | 逆向分析产物说明（`stock.elf`、`stock.dtb`、反汇编、console log）及重新生成方法 |
| [history/analysis/ghidra/README.md](history/analysis/ghidra/README.md) | Ghidra 反编译输出说明与复现命令 |
| [history/images/README.md](history/images/README.md) | boot 镜像归档说明（为何只存 `.xz`、如何解压、如何刷入） |
| `history/old-docs/` | 早期状态文档与**原始排查日志**归档（不维护，仅追溯用） |
| [show.md](show.md) | 项目过程记录与展示 |

---

## 二、目录结构

```
vivo_y19_source/
├── README.md          ← 本文件（总览 + 文档索引）
├── docs/              ← 当前有效文档（见上表）
│   └── analysis/      原厂 vs 自建 对比数据（寄存器/混音器/配置）
├── src/
│   ├── vivo_y19/      内核源码快照（含全部修复）
│   └── build/         构建脚本
│       ├── 00-介绍.txt        项目介绍 + 修复清单
│       ├── 00-说明.txt        构建坑与注意事项（先读）
│       ├── 01-env.sh          环境变量
│       ├── 02-设置配置.sh     关键内核选项
│       └── 03-manual-build.sh 实际编译
└── history/           ← 历史归档
    ├── analysis/      逆向分析产物（stock.elf / stock.dtb / 反汇编 / Ghidra）
    ├── images/        镜像归档（只存 .xz，见其 README）
    ├── dumps/         preloader / ATF / LK 等固件转储
    ├── tools/         kptools（解包/重打包）
    └── old-docs/      早期状态文档
```

---

## 三、当前状态（摘要）

| 功能 | 状态 |
|---|---|
| 外放 / 听筒 / 耳机 | ✅ 已修复（AW87XXX 功放驱动整族移植） |
| WiFi / BT / GPS / FM | ✅ 内置生效 |
| WiFi RSSI / 速率 | ✅ 已修复 |
| 传感器 | ✅ 已修复 |
| exFAT / TF 卡 | ✅ 已修复 |
| 关机充电动画 | ✅ 已修复（`charger_voltage` 节点缺失是主因） |
| USB 拔线检测 | ✅ 已修复（`CONNECTION_OPS_DISC` 优先于 `musb_force_on`） |
| 电量 / 满电提示 | ✅ 已复刻原厂逻辑（原生 OCV + 库仑积分 + RTC 融合，详见 `docs/VIVO_FG_REVERSE.md`） |
| KVM | ✅ 可用（**不要升级 preloader**，否则 EL2 被 GZ 占用） |
| eMMC CQ 超时 | ⚠️ 未处理（偶发开机卡在动画，关闭 CQE 可规避，尚未出补丁） |

详细状态以 `docs/STATE.md` 为准。

---

## 四、快速开始

构建：

```bash
cd src/build
source 01-env.sh
bash 03-manual-build.sh          # 默认目标 Image

# 关键：必须导出这两个变量，否则 connectivity 驱动会被静默丢弃
env CONFIG_WLAN_DRV_BUILD_IN=y CONFIG_MTK_TC10_FEATURE=y ...
```

产物：`src/vivo_y19/arch/arm64/boot/Image`

打包与刷机：

```bash
kptools unpack boot_base.img
cp Image kernel
kptools repack boot_base.img     # -> new-boot.img
fastboot flash boot new-boot.img
```

当前发布镜像：`history/images/m272_release.img.xz`（内核 `#46`）。

---

## 五、重要背景

- **preloader 版本决定 KVM 可用性**：本机是 Android 11 时代（`ap_11.0_pdpb`），不含 geniezone，
  EL2 空闲 → KVM 可用；刷 Android 12 的 preloader 会占用 EL2 → KVM 失效。
  对照证据在 `history/dumps/`。
- **镜像入库只存 `.xz`**：原始 `.img` 为 64 MB，压缩后约 14 MB。历史里旧的完整 `.img`
  已于 2026-11-30 从 git 历史中剔除。

---

## 六、方法论记录

> pinctrl 的 `UNCLAIMED` 表示"没有驱动申请"，不等于"硬件不存在"。
> 读申请层证据时，缺席的申请人本身就是嫌疑人。

外放案就是范例：驱动整族缺失 → 申请表全空 → 曾被误判为"无外置 PA"，实际是
i2c5/0x58 的 AW87339 一直活着（芯片 ID 0x39 应答），只是在等一个内核里不存在的驱动。

同样的思路贯穿本次电量逻辑复刻：原厂的 `power_supply_lite` / `meter` / `battery`
三层驱动在开源包里只有头文件，于是回到原厂 vmlinux 做静态分析，把取数与判定逐条还原。
