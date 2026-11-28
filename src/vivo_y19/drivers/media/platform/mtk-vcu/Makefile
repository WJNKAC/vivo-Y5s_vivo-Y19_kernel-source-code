# [Y5s/Y19] disabled: clang19 比厂商 clang11 严格，无害警告会变致命
# subdir-ccflags-y += -Werror
ccflags-y += -I$(srctree)/drivers/misc/mediatek/smi
ccflags-y += -I$(srctree)/drivers/misc/mediatek/cmdq
mtk-vcu-y += mtk_vcu.o \
	mtk_vcodec_mem.o \

# [Y5s/Y19] mtk-vcu-y 已把 mtk_vcodec_mem.o 组合进 mtk-vcu.o，不能再单独加一次（会重复符号）
obj-$(CONFIG_VIDEO_MEDIATEK_VCU) += mtk-vcu.o
ccflags-y += -I$(srctree)/arch/arm
ccflags-y += -I$(srctree)/drivers/misc/mediatek/include/mt-plat
