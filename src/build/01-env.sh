#!/bin/bash
# Y19 (PD1934F / MT6768 / k68v1_64) 内核构建环境
# 用法: source 01-env.sh

set -uo pipefail

export ARCH=arm64
export SUBARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export CLANG_TRIPLE=aarch64-linux-gnu-

# 工具链位置（构建机上的实际路径，按需修改）
CLANG_DIR="${CLANG_DIR:-$HOME/k68/toolchain/clang-r383902}"
if [ ! -x "$CLANG_DIR/bin/clang" ]; then
	echo "错误: 找不到 $CLANG_DIR/bin/clang" >&2
	echo "请设置 CLANG_DIR 指向正确的 clang 工具链" >&2
	return 1 2>/dev/null || exit 1
fi
export CLANG_DIR
# 注意: PATH 里只能有 /usr/bin 这一套 binutils，否则 clang 会推出错误的
# --gcc-toolchain（构建机曾因拷入 Debian binutils 缺 libsframe.so.1 失败）
export PATH="$CLANG_DIR/bin:/usr/local/bin:/usr/bin:/bin"

export CC=clang
export LD=ld.lld
export AR=llvm-ar
export NM=llvm-nm
export OBJCOPY=llvm-objcopy
export OBJDUMP=llvm-objdump
export STRIP=llvm-strip

# 源树: 本脚本位于 <src>/build/
PROJ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PROJ

# 默认 defconfig（PD1934F_EX 的板级配置基于此）
DEFCONFIG="${DEFCONFIG:-k68v1_64_debug_defconfig}"
export DEFCONFIG

# ------------------------------------------------------------------
# 连接性内置开关（必须用环境变量，不能写进 .config）
# ------------------------------------------------------------------
export CONFIG_WLAN_DRV_BUILD_IN=y
export CONFIG_MTK_TC10_FEATURE=y

echo "环境就绪:"
echo "  PROJ      = $PROJ"
echo "  CLANG_DIR = $CLANG_DIR"
echo "  DEFCONFIG = $DEFCONFIG"
echo "  WLAN_BUILD_IN = $CONFIG_WLAN_DRV_BUILD_IN"
