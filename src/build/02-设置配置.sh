#!/bin/bash
# 设置关键内核选项（可复现，避免手动 menuconfig 遗漏）
#
# 用法: bash 02-设置配置.sh
# 前提: 源码树已存在 .config（首次可从 defconfig 复制，见脚本末尾提示）
set -uo pipefail

BUILD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ="$(cd "$BUILD_DIR/../vivo_y19" 2>/dev/null && pwd)"
if [ -z "${PROJ:-}" ] || [ ! -f "$PROJ/Makefile" ]; then
	echo "错误: 找不到内核源码 $BUILD_DIR/../vivo_y19" >&2
	exit 1
fi
cd "$PROJ" || exit 1

CFG=.config
if [ ! -f "$CFG" ]; then
	echo "提示: $CFG 不存在，先从 defconfig 生成："
	echo "  make ARCH=arm64 k68v1_64_debug_defconfig"
	exit 1
fi

SCF=./scripts/config
[ -x "$SCF" ] || { echo "错误: 找不到 scripts/config" >&2; exit 1; }

echo "=== KVM（前提: preloader 不加载 GenieZone，EL2 空闲）"
$SCF --file $CFG --enable VIRTUALIZATION
$SCF --file $CFG --enable KVM
$SCF --file $CFG --enable VHOST_NET
$SCF --file $CFG --enable VHOST_VSOCK

echo "=== exFAT（开源 exfat-nofuse，已在 fs/exfat-nofuse/）"
$SCF --file $CFG --enable EXFAT_FS
$SCF --file $CFG --enable EXFAT_DISCARD

echo "=== AW87339 智能功放（外放必需）"
$SCF --file $CFG --enable SND_SOC_AW87XXX

echo "=== 调试符号（模块/调试用）"
$SCF --file $CFG --enable KALLSYMS
$SCF --file $CFG --enable KALLSYMS_ALL

echo "=== 关闭驱动签名（与厂商内核一致）"
$SCF --file $CFG --disable MODULE_SIG
$SCF --file $CFG --disable MODULE_SIG_ALL

echo
echo "配置已更新。下一步："
echo "  bash 03-manual-build.sh"
