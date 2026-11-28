# [Y5s/Y19] disabled: clang19 比厂商 clang11 严格，无害警告会变致命
# subdir-ccflags-y += -Werror
ccflags-y += -I$(srctree)/drivers/misc/mediatek/include/mt-plat/
ccflags-y += -I$(srctree)/drivers/input/touchscreen/mediatek
ccflags-y += -I$(srctree)/drivers/misc/mediatek/include/mt-plat/$(MTK_PLATFORM)/include

# gslX680 need project separate
obj-y   +=  $(MTK_PLATFORM)/
