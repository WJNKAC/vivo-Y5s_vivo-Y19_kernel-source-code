# vivo Y19（PD1934F / MT6768 / k68v1_64）自建内核工作区

本目录是 Y19 自建 4.14.186 内核的全部资料：源码快照、构建脚本、修复文档、历史归档。

## 目录结构

```
vivo_y19_source/
├── README.md          ← 本文件（唯一的根级文件）
├── docs/              ← 当前有效文档
│   ├── STATE.md                 当前实现状态总览
│   ├── AUDIO_FIX.md             外放修复全过程（AW87339 驱动缺失）
│   ├── AUDIO_LOCATION.md        音频定位过程记录
│   ├── CONNECTIVITY_BUILD_IN.md 连接性内置方案
│   ├── SENSOR_FIX.md            传感器事件结构修复
│   ├── MISSING_LIST.md          原厂有、本树缺失的符号清单
│   ├── KVM.md                   KVM 可行性验证与启用（EL2/preloader/GZ）
│   ├── WIFI_RSSI.md             RSSI/速率异常修复（station_info 缺字段）
│   ├── EXFAT.md                 exFAT 与 TF 卡支持
│   └── analysis/                原厂 vs 自建 对比数据（寄存器/混音器/配置）
├── src/
│   ├── vivo_y19/      ← 内核源码快照（1.3GB，含全部修复）
│   └── build/         ← 构建脚本
│       ├── 00-介绍.txt        项目介绍 + 修复清单
│       ├── 00-说明.txt        构建坑与注意事项（先读）
│       ├── 01-env.sh          环境变量
│       ├── 02-设置配置.sh     关键内核选项
│       └── 03-manual-build.sh 实际编译
└── history/           ← 历史归档
    ├── old-docs/      早期状态文档（section99*、STATUS-*、电池报告等 20 份）
    ├── images/        重要镜像（m223 当前版、原厂 magisk、boot_base、boot_vivo）
    ├── dumps/         preloader / ATF / LK / GZ 转储（含 Android 12 对照）
    ├── tools/         kptools（解包/重打包）
    └── archive/       原有归档
```

## 快速开始

```bash
cd src/build
source 01-env.sh
bash 03-manual-build.sh          # 默认目标 Image
```

产物：`src/vivo_y19/arch/arm64/boot/Image`

打包刷机：

```bash
kptools unpack boot_base.img
cp Image kernel
kptools repack boot_base.img     # -> new-boot.img
fastboot flash boot new-boot.img
```

## 当前状态（摘要）

| 功能 | 状态 |
|---|---|
| 外放 | ✅ 已修复（AW87XXX 功放驱动整族缺失 → 已移植） |
| 听筒 / 耳机 | ✅ 正常 |
| WiFi / BT / GPS / FM | ✅ 内置生效 |
| WiFi RSSI / 速率 | ✅ 已修复（get_station 补字段） |
| 传感器 | ✅ 已修复（word[9] 结构对齐） |
| exFAT / TF 卡 | ✅ 已修复（exfat-nofuse 内置） |
| **KVM** | ✅ **可用**（EL2 空闲，preloader 为 Android 11 版不加载 GZ） |

详细说明见 `docs/STATE.md`。

## 重要背景（KVM）

- 本机 preloader 是 **Android 11** 时代（`ap_11.0_pdpb`），**不含 geniezone/gz_init.c**，EL2 空闲 → KVM 可用
- 固件 **Android 12** preloader（`ap_IN_systemtest_12.0`）已含 GZ，EL2 被占 → 不可用
- 结论：**不要升级 preloader**，否则 KVM 失效

对比证据在 `history/dumps/`（`preloader.img` vs `a12_preloader_k68v1_64.bin`）。

## 方法论记录

> pinctrl 的 `UNCLAIMED` 表示"没有驱动申请"，不等于"硬件不存在"。
> 读申请层证据时，缺席的申请人本身就是嫌疑人。

外放案就是范例：驱动整族缺失 → 申请表全空 → 曾被误判为"无外置 PA"，实际是
i2c5/0x58 的 AW87339 一直活着（芯片 ID 0x39 应答），只是在等一个内核里不存在的驱动。
