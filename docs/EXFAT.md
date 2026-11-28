# exFAT 与 TF 卡支持

## 一、结论

- 内核 MMC/vfat 驱动一直是正常的
- TF 卡无法挂载是**卡的文件系统损坏**，不是内核问题
- exFAT 支持已通过集成开源驱动补齐

## 二、TF 卡问题定位（首次）

```
vold: /dev/block/vold/public:179,129: Dirty bit is set. Fs was not properly unmounted
vold: Both FATs appear to be corrupt. Giving up.
vold: Filesystem check failed (no filesystem)
```

但块设备与驱动完全正常：

| 层 | 状态 |
|---|---|
| msdc1 控制器 | ✅ 400KHz→50MHz 初始化成功 |
| 块设备 mmcblk1p1 | ✅ 32GB 可读 |
| vfat 驱动 | ✅ `/proc/filesystems` 有 vfat |

**结论：卡上两份 FAT 表都坏了，与内核无关。**

## 三、exFAT 支持

### 1. 背景

第一次在 PC 上格式化成 exFAT 后，vold 报：

```
vold: LABEL="TF_29.12GiB" TYPE="exfat"
vold: unsupported filesystem exfat
```

原因是内核没有 exFAT 驱动（原厂是私有驱动，源码未随厂商树提供）。
但 exFAT 并不需要厂商私有实现——Linux 主线自带：

- 4.14 主线：`drivers/staging/exfat/`（三星 sdFAT，GPL）
- 5.4+ 主线：`fs/exfat/`（官方实现，GPL）

### 2. 集成方案

使用开源项目 **exfat-nofuse**（dorimanx 维护的 sdFAT 分支）：

```
fs/exfat-nofuse/          ← 新增目录（10 个 .c + 头文件 + Kconfig/Makefile）
fs/Kconfig                ← source "fs/exfat-nofuse/Kconfig"
fs/Makefile               ← obj-$(CONFIG_EXFAT_FS) += exfat-nofuse/
CONFIG_EXFAT_FS=y
```

### 3. 符号冲突修复

首轮链接报错：

```
ld.lld: error: duplicate symbol: buf_lock
>>> defined at fs/exfat-nofuse/exfat_cache.c
>>> defined at drivers/misc/mediatek/connectivity/wmt_drv/.../stp_uart.c
```

exfat 的 `buf_lock()` 是跨文件函数（不能 static），与 MTK 连接性驱动的
同名全局符号冲突。解决方案：**改名**。

```
exfat_cache.c / exfat_core.c / exfat_cache.h
    buf_lock  →  exfat_buf_lock
```

### 4. 验证

```
/proc/filesystems:
	vfat
	exfat          ← 注册成功
```

FAT32 卡挂载读写正常（29G，`/storage/80B7-1803`），无回归。

## 四、TF 卡最终状态

| 项目 | 状态 |
|---|---|
| 卡文件系统 | 已重新格式化（FAT32，经手机 vold） |
| 挂载 | ✅ `/storage/80B7-1803` |
| 读写 | ✅ 测试文件写入/读取/删除均正常 |
| exFAT | ✅ 驱动已内置（未用 exFAT 卡实测挂载） |

## 五、经验

- 卡挂不上先分清**驱动层**（msdc/mmcblk/文件系统驱动）和**数据层**（FAT 表）
- `fsck.fat` 的 `Both FATs appear to be corrupt` 基本等于需要重新格式化
- Android 的 vold 不会自动加载未注册的文件系统，`/proc/filesystems` 里没有就直接拒绝
- 集成外部文件系统驱动时要检查**全局符号冲突**（本例的 `buf_lock`）
