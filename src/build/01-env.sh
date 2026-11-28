#!/bin/bash
# Y19 (PD1934F / MT6768 / k68v1_64) 内核构建环境
#
# 目录约定（labs 结构）:
#   labs/src/build/      本脚本
#   labs/src/vivo_y19/   内核源码（../vivo_y19）
#
# !! 先进入 build 目录 !!
#   cd "/data/用户/项目/Kernel/Android-noGKI/vivo_y19_source/src/build"
#   source 01-env.sh
#
# 用法: source 01-env.sh   （不要直接 bash 执行）

# ------------------------------------------------------------------
# 只接受 source / . 调用（直接执行时 export 不会留在父 shell）
# ------------------------------------------------------------------
if [ "${BASH_SOURCE[0]:-}" = "$0" ]; then
	echo "错误: 本脚本必须用 source 或 . 引入，不能直接执行" >&2
	echo "请先进入 build 目录，再 source:" >&2
	echo "  cd \"/data/用户/项目/Kernel/Android-noGKI/vivo_y19_source/src/build\"" >&2
	echo "  source 01-env.sh" >&2
	exit 1
fi


set -uo pipefail

export ARCH=arm64
export SUBARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export CLANG_TRIPLE=aarch64-linux-gnu-

# ------------------------------------------------------------------
# 编译工具链（clang-r383902，与当初验证通过的版本一致）
# ------------------------------------------------------------------
CLANG_DIR="${CLANG_DIR:-/data/用户/项目/Kernel/Android-GKI/android12-5.10/prebuilts-master/clang/host/linux-x86/clang-r383902}"

if [ ! -x "$CLANG_DIR/bin/clang-11" ]; then
	echo "错误: 找不到 $CLANG_DIR/bin/clang" >&2
	echo "请设置 CLANG_DIR 指向正确的 clang 工具链" >&2
	return 1 2>/dev/null || exit 1
fi
export CLANG_DIR

# 交叉编译用的 GNU binutils 来自系统 /usr/bin（aarch64-linux-gnu-gcc）
if ! command -v aarch64-linux-gnu-gcc >/dev/null 2>&1; then
	echo "错误: 缺少 aarch64-linux-gnu-gcc" >&2
	echo "Debian/Ubuntu: sudo apt install gcc-aarch64-linux-gnu" >&2
	return 1 2>/dev/null || exit 1
fi

# 注意: PATH 里不要混入其他 binutils 套件，否则 clang 会推出错误的
# --gcc-toolchain（构建机曾因拷入 Debian binutils 缺 libsframe.so.1 失败）
export PATH="$CLANG_DIR/bin:/usr/local/bin:/usr/bin:/bin"

export CC="$CLANG_DIR/bin/clang-11"
export LD="$CLANG_DIR/bin/ld.lld"
export AR="$CLANG_DIR/bin/llvm-ar"
export NM="$CLANG_DIR/bin/llvm-nm"
export OBJCOPY="$CLANG_DIR/bin/llvm-objcopy"
export OBJDUMP="$CLANG_DIR/bin/llvm-objdump"
export STRIP="$CLANG_DIR/bin/llvm-strip"

# ------------------------------------------------------------------
# 源码树: 本脚本位于 <labs>/src/build/，源码在 <labs>/src/vivo_y19/
# ------------------------------------------------------------------
BUILD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ="$(cd "$BUILD_DIR/../vivo_y19" 2>/dev/null && pwd)"
if [ -z "${PROJ:-}" ] || [ ! -f "$PROJ/Makefile" ]; then
	echo "错误: 找不到内核源码 $BUILD_DIR/../vivo_y19" >&2
	return 1 2>/dev/null || exit 1
fi
export PROJ
export BUILD_DIR

# 默认 defconfig（PD1934F_EX 的板级配置基于此）
DEFCONFIG="${DEFCONFIG:-k68v1_64_debug_defconfig}"
export DEFCONFIG

# ------------------------------------------------------------------
# 连接性内置开关（必须用环境变量，写进 .config 无效）
# ------------------------------------------------------------------
export CONFIG_WLAN_DRV_BUILD_IN=y
export CONFIG_MTK_TC10_FEATURE=y

echo "环境就绪:"
echo "  PROJ          = $PROJ"
echo "  CLANG_DIR     = $CLANG_DIR"
echo "  DEFCONFIG     = $DEFCONFIG"
echo "  WLAN_BUILD_IN = $CONFIG_WLAN_DRV_BUILD_IN"
