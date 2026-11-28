#!/bin/bash
# 实际编译（参考 OPPO 03-manual-build.sh 的写法）
# 用法: bash 03-manual-build.sh [目标]   默认目标 Image
#
# 说明:
#   本树与 OPPO 的 O=out 外置输出不同，采用就地构建（与 mk.sh 一致），
#   因为 MTK 的若干 Makefile 依赖源码树内的生成文件。
set -uo pipefail

BUILD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=01-env.sh
source "$BUILD_DIR/01-env.sh" >/dev/null

cd "$PROJ" || exit 1

TARGET="${1:-Image}"
JOBS="$(nproc --all 2>/dev/null || echo 8)"

MAKE_ARGS=(
	ARCH=arm64
	CROSS_COMPILE=aarch64-linux-gnu-
	CLANG_TRIPLE=aarch64-linux-gnu-
	CC="$CLANG_DIR/bin/clang"
	LD="$CLANG_DIR/bin/ld.lld"
	AR="$CLANG_DIR/bin/llvm-ar"
	NM="$CLANG_DIR/bin/llvm-nm"
	OBJCOPY="$CLANG_DIR/bin/llvm-objcopy"
	OBJDUMP="$CLANG_DIR/bin/llvm-objdump"
	STRIP="$CLANG_DIR/bin/llvm-strip"
)

# 1) 旧配置合并（Kconfig 有新增符号时必须）
if [ ! -f include/config/auto.conf ] || \
   [ "$(find . -maxdepth 1 -name .config -newer include/config/auto.conf 2>/dev/null)" ]; then
	echo ">>> 合并配置 (oldconfig)"
	yes "" | make "${MAKE_ARGS[@]}" oldconfig
fi

# 2) 编译
echo ">>> 编译目标: $TARGET  (jobs=$JOBS)"
make -j"$JOBS" "${MAKE_ARGS[@]}" "$TARGET" || {
	echo
	echo "编译失败。常见原因见 00-说明.txt："
	echo "  - 中断过构建: 先 make clean 再重来"
	echo "  - defconfig 未同步: bash 02-设置配置.sh && yes '' | make ... oldconfig"
	exit 1
}

echo
echo ">>> 完成: $PROJ/arch/arm64/boot/$TARGET"
ls -lh "arch/arm64/boot/$TARGET" 2>/dev/null
