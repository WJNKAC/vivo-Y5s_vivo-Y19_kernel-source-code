# SPDX-License-Identifier: GPL-2.0

obj-$(CONFIG_MTK_TEE_SANITY) += tee_sanity.o

# timesync to get boot time
ccflags-y += -I$(srctree)/drivers/misc/mediatek/timer/timesync

# sched for cpu prefer
ccflags-y += -I$(srctree)/drivers/misc/mediatek/sched/

# [Y5s/Y19] trace_tee.h 用 TRACE_INCLUDE_PATH . 拼出 "./trace_tee.h"，
# define_trace.h 在 include/trace/ 下，需要本目录进 -I 才能解析
ccflags-y += -I$(srctree)/drivers/misc/mediatek/tee_sanity
