#!/bin/bash
# 实际编译
#
# !! 先进入 build 目录 !!
#   cd "/data/用户/项目/Kernel/Android-noGKI/vivo_y19_source/src/build"
#   bash 03-manual-build.sh [目标]
#
# 用法: bash 03-manual-build.sh [目标]     默认目标 Image
#   bash 03-manual-build.sh Image
#   bash 03-manual-build.sh modules
#   bash 03-manual-build.sh dtbs
#
# 说明:
#   本树采用就地构建（不分离 O=out），因为 MTK 若干 Makefile 依赖源码树内
#   的生成文件。
set -uo pipefail

BUILD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=01-env.sh
source "$BUILD_DIR/01-env.sh" || exit 1

cd "$PROJ" || exit 1

TARGET="${1:-Image}"
JOBS="$(nproc --all 2>/dev/null || echo 8)"

MAKE_ARGS=(
	ARCH=arm64
	CROSS_COMPILE=aarch64-linux-gnu-
	CLANG_TRIPLE=aarch64-linux-gnu-
	CC="$CLANG_DIR/bin/clang-11"
	LD="$CLANG_DIR/bin/ld.lld"
	AR="$CLANG_DIR/bin/llvm-ar"
	NM="$CLANG_DIR/bin/llvm-nm"
	OBJCOPY="$CLANG_DIR/bin/llvm-objcopy"
	OBJDUMP="$CLANG_DIR/bin/llvm-objdump"
	STRIP="$CLANG_DIR/bin/llvm-strip"
)

# 1) .config 不存在时先生成
if [ ! -f .config ]; then
	echo ">>> 生成 .config: $DEFCONFIG"
	make "${MAKE_ARGS[@]}" "$DEFCONFIG" || exit 1
fi

# 2) 合并配置（Kconfig 有新增符号、或 .config 比 auto.conf 新时必须）
NEED_OLDCONFIG=0
[ ! -f include/config/auto.conf ] && NEED_OLDCONFIG=1
[ -f include/config/auto.conf ] && [ .config -nt include/config/auto.conf ] && NEED_OLDCONFIG=1
if [ "$NEED_OLDCONFIG" = "1" ]; then
	echo ">>> 合并配置 (oldconfig)"
	yes "" | make "${MAKE_ARGS[@]}" oldconfig || exit 1
fi

# 3) 编译
echo ">>> 编译目标: $TARGET   (jobs=$JOBS)"
make -j"$JOBS" "${MAKE_ARGS[@]}" "$TARGET" || {
	cat <<'EOF'

编译失败。常见原因见 00-说明.txt：
  - 中断过构建:   make clean 后重来
  - 配置未同步:   bash 02-设置配置.sh  然后重跑本脚本
  - 缺 aarch64-linux-gnu-gcc: sudo apt install gcc-aarch64-linux-gnu
EOF
	exit 1
}

echo
echo ">>> 完成"
case "$TARGET" in
	Image) ls -lh "$PROJ/arch/arm64/boot/Image" 2>/dev/null ;;
	*)     echo "产物位于 $PROJ" ;;
esac
