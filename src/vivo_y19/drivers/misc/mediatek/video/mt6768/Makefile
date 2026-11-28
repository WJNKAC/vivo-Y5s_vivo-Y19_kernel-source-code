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

################################################################################
# Platform Dependent
#
#
################################################################################

obj-$(CONFIG_MTK_FB) += dispsys/
obj-$(CONFIG_MTK_FB) += videox/
# [Y5s/Y19] video/mt6768 下 dispsys 与 videox 互相包含对方的头，统一在本层下发
P := $(srctree)/drivers/misc/mediatek/video
subdir-ccflags-y += -I$(P)/include
subdir-ccflags-y += -I$(P)/common
subdir-ccflags-y += -I$(P)/common/rdma20
subdir-ccflags-y += -I$(P)/common/wdma20
subdir-ccflags-y += -I$(P)/common/layering_rule_base/v1.1
subdir-ccflags-y += -I$(P)/$(MTK_PLATFORM)/dispsys
subdir-ccflags-y += -I$(P)/$(MTK_PLATFORM)/videox
