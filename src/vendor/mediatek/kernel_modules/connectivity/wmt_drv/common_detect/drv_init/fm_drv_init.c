/*
* Copyright (C) 2011-2014 MediaTek Inc.
*
* This program is free software: you can redistribute it and/or modify it under the terms of the
* GNU General Public License version 2 as published by the Free Software Foundation.
*
* This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
* without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
* See the GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License along with this program.
* If not, see <http://www.gnu.org/licenses/>.
*/

#ifdef DFT_TAG
#undef DFT_TAG
#endif
#define DFT_TAG         "[FM-MOD-INIT]"

#include "wmt_detect.h"
#include <linux/workqueue.h>
#include <linux/jiffies.h>
#include "fm_drv_init.h"

#ifdef CONFIG_MTK_FMRADIO
int __attribute__((weak)) mtk_wcn_fm_init()
{
	WMT_DETECT_PR_INFO("no impl. mtk_wcn_fm_init\n");
	return 0;
}
#endif

extern int mtk_wcn_fm_init(void);

static struct delayed_work fm_init_work;
static int fm_init_retry;

static void fm_init_work_fn(struct work_struct *work)
{
	int ret;

	WMT_DETECT_PR_INFO("deferred fm init (try %d)\n", fm_init_retry + 1);
	ret = mtk_wcn_fm_init();
	if (ret && fm_init_retry++ < 5) {
		schedule_delayed_work(&fm_init_work, msecs_to_jiffies(2000));
	} else {
		WMT_DETECT_PR_INFO("deferred fm init done, ret=%d\n", ret);
	}
}

int do_fm_drv_init(int chip_id)
{
	WMT_DETECT_PR_INFO("start to do fm module init\n");

#ifdef CONFIG_MTK_FMRADIO
	/*
	 * Built-in mode: this runs before CONSYS pwr_on, so the A-die id
	 * is not readable yet (adie=0). Defer until the chip is powered.
	 */
	INIT_DELAYED_WORK(&fm_init_work, fm_init_work_fn);
	schedule_delayed_work(&fm_init_work, msecs_to_jiffies(6000));
	WMT_DETECT_PR_INFO("built-in fm init deferred by 6s (chip_id=%d)\n", chip_id);
#endif

	WMT_DETECT_PR_INFO("finish fm module init\n");
	return 0;
}
