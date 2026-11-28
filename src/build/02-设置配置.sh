#!/bin/bash
# 设置关键内核选项（可复现，避免手动 menuconfig 遗漏）
# 用法: bash 02-设置配置.sh
set -uo pipefail

PROJ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJ" || exit 1

CFG=.config
[ -f "$CFG" ] || { echo "错误: $CFG 不存在，请先复制 defconfig" >&2; exit 1; }

SCF=./scripts/config
[ -x "$SCF" ] || { echo "错误: 找不到 scripts/config" >&2; exit 1; }

echo "=== KVM（EL2 前提: preloader 不加载 GenieZone）"
$SCF --file $CFG --enable VIRTUALIZATION
$SCF --file $CFG --enable KVM
$SCF --file $CFG --enable VHOST_NET
$SCF --file $CFG --enable VHOST_VSOCK

echo "=== exFAT（开源 exfat-nofuse）"
$SCF --file $CFG --enable EXFAT_FS
$SCF --file $CFG --enable EXFAT_DISCARD

echo "=== AW87339 外放功放"
$SCF --file $CFG --enable SND_SOC_AW87XXX

echo "=== 传感器/调试"
$SCF --file $CFG --enable KALLSYMS
$SCF --file $CFG --enable KALLSYMS_ALL

echo "=== 关闭驱动签名（与厂商内核一致，模块装入需要）"
$SCF --file $CFG --disable MODULE_SIG
$SCF --file $CFG --disable MODULE_SIG_ALL

echo "配置已更新，下一步执行:"
echo "  yes \"\" | make ARCH=arm64 ... oldconfig"
echo "  bash 03-manual-build.sh"
