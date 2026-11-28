#
# Copyright (C) 2015 MediaTek Inc.
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License version 2 as
# published by the Free Software Foundation.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#

# separate mt6833 from family mt6853
ifeq (y, $(filter y, $(CONFIG_MACH_MT6833)))
	MTK_PLATFORM := mt6833
endif

obj-y += layering_rule_base.o

ccflags-y += \
                                -I$(srctree)/drivers/misc/mediatek/video/include     \
                                -I$(srctree)/drivers/misc/mediatek/video/common/IPv1     \
                                -I$(srctree)/drivers/misc/mediatek/video/$(MTK_PLATFORM)/dispsys \
                                -I$(srctree)/drivers/misc/mediatek/video/$(MTK_PLATFORM)/videox \
                                -I$(srctree)/drivers/misc/mediatek/sync/      \
                                -I$(srctree)/drivers/misc/mediatek/lcm/inc/ \

ifeq (y, $(filter y, $(CONFIG_MACH_MT6833)))
ccflags-y += \
                 -I$(srctree)/drivers/misc/mediatek/video/$(MTK_PLATFORM)/cmdq/v3/ \
                 -I$(srctree)/drivers/misc/mediatek/video/$(MTK_PLATFORM)/cmdq/v3/$(MTK_PLATFORM)/
else
ccflags-y += \
                                -I$(srctree)/drivers/misc/mediatek/cmdq/v3/ \
                                -I$(srctree)/drivers/misc/mediatek/cmdq/v3/$(MTK_PLATFORM)/
endif

# [Y5s/Y19] 树里有 v1/v1.1/v1.2 三份 layering_rule_base.h，强制先加载同目录这份
ccflags-y += -include $(srctree)/drivers/misc/mediatek/video/common/layering_rule_base/v1.1/layering_rule_base.h
# [Y5s/Y19] 本目录 .c 反向引用 videox 的头，再回来找自己的 layering_rule_base.h，需显式下发
V := $(srctree)/drivers/misc/mediatek/video
ccflags-y += -I$(V)/common/layering_rule_base/v1.1
ccflags-y += -I$(V)/$(MTK_PLATFORM)/videox
ccflags-y += -I$(V)/$(MTK_PLATFORM)/dispsys
ccflags-y += -I$(V)/include
ccflags-y += -I$(V)/common
