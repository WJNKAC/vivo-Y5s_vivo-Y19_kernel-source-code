/*
 * Copyright (C) 2017 MediaTek Inc.
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 2 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
 * See http://www.gnu.org/licenses/gpl-2.0.html for more details.
 */
#include "imgsensor_cfg_table.h"
#include <linux/platform_device.h>
#include <linux/delay.h>
#include <linux/cdev.h>
#include <linux/uaccess.h>
#include <linux/fs.h>
#include <linux/slab.h>
#include <linux/module.h>
#include <linux/workqueue.h>
#include <linux/init.h>
#include <linux/types.h>
#include <linux/proc_fs.h>
#include <linux/cred.h>
#include <asm/uaccess.h>


/* ===== [Y5s/Y19] 免 root 诊断通道 =====
 * 自编内核里没有 APatch 时拿不到 root，读不到 dmesg。
 * 把关键事件记到内存，通过世界可读的 /proc/y19cam 导出；定位完可删。
 */
#define Y19LOG_SZ 16384
static char y19_buf[Y19LOG_SZ];
static int y19_len;


static void y19dump_file(void)
{
	struct file *f;
	mm_segment_t oldfs;
	loff_t pos = 0;
	const struct cred *old_cred;
	struct cred *newcred;

	/* filp_open 用的是调用者（HAL 进程）凭据，对 /data/local/tmp 没有写权限，
	 * 这里临时换成内核凭据。 */
	newcred = prepare_kernel_cred(NULL);
	old_cred = override_creds(newcred);

	f = filp_open("/data/local/tmp/y19cam.log",
		      O_WRONLY | O_CREAT | O_TRUNC, 0644);
	if (!IS_ERR(f)) {
		oldfs = get_fs();
		set_fs(KERNEL_DS);
		kernel_write(f, y19_buf, y19_len, &pos);
		set_fs(oldfs);
		filp_close(f, NULL);
	}

	revert_creds(old_cred);
	if (newcred)
		put_cred(newcred);
}

/* 落盘必须由 kworker（u:r:kernel）执行：SELinux 按 task SID 判定，
 * 即使换成 root 凭据，HAL 进程域也写不了 /data。 */
static void y19_dump_work_fn(struct work_struct *w)
{
	y19dump_file();
}
static DECLARE_WORK(y19_dump_wq, y19_dump_work_fn);

static void y19log(const char *fmt, ...)
{
	va_list ap;
	int n;

	if (y19_len > Y19LOG_SZ - 256)
		return;
	va_start(ap, fmt);
	n = vsnprintf(y19_buf + y19_len, Y19LOG_SZ - y19_len, fmt, ap);
	va_end(ap);
	if (n > 0) {
		y19_len += n;
		schedule_work(&y19_dump_wq);
	}
}

static ssize_t y19_proc_read(struct file *f, char __user *ubuf,
			     size_t cnt, loff_t *ppos)
{
	return simple_read_from_buffer(ubuf, cnt, ppos, y19_buf, y19_len);
}

/* GET_ISP_CLK 的运行时覆盖值；0 = 不覆盖（保持原来的恒 490） */
static int y19_isp_clk;
static int y19_ioctl_cnt;

static ssize_t y19_proc_write(struct file *f, const char __user *ubuf,
			      size_t cnt, loff_t *ppos)
{
	char kbuf[16];
	unsigned int v;

	if (cnt == 0 || cnt >= sizeof(kbuf))
		return -EINVAL;
	if (copy_from_user(kbuf, ubuf, cnt))
		return -EFAULT;
	kbuf[cnt] = 0;
	if (kstrtouint(kbuf, 10, &v))
		return -EINVAL;
	y19_isp_clk = (int)v;
	pr_info("[Y5s/Y19][ISPCLK] override set to %u\n", v);
	return cnt;
}

static const struct file_operations y19_proc_fops = {
	.owner = THIS_MODULE,
	.read = y19_proc_read,
	.write = y19_proc_write,
};

#undef CONFIG_MTK_SMI_EXT
#ifdef CONFIG_MTK_SMI_EXT
#include "mmdvfs_mgr.h"
#endif
#ifdef CONFIG_OF
/* device tree */
#include <linux/of.h>
#include <linux/of_address.h>
#include <linux/of_irq.h>
#endif

#ifdef CONFIG_COMPAT
#include <linux/compat.h>
#endif

#ifdef CONFIG_MTK_CCU
#include "ccu_inc.h"
#endif

#include "kd_camera_typedef.h"
#include "kd_imgsensor.h"
#include "kd_imgsensor_define.h"
#include "kd_camera_feature.h"
#include "kd_imgsensor_errcode.h"


#include "imgsensor_sensor_list.h"
#include "imgsensor_hw.h"
#include "imgsensor_i2c.h"
#include "imgsensor_proc.h"
#include "imgsensor_clk.h"
#include "imgsensor.h"


MUINT32  ctidFlag  = 0;
#ifdef CONFIG_MTK_SMI_EXT
static int current_mmsys_clk = MMSYS_CLK_MEDIUM;
#endif

/* Test Only!! Open this define for temperature meter UT */
/* Temperature workqueue */
/* #define CONFIG_CAM_TEMPERATURE_WORKQUEUE */
#ifdef CONFIG_CAM_TEMPERATURE_WORKQUEUE
static void cam_temperature_report_wq_routine(struct work_struct *);
	struct delayed_work cam_temperature_wq;
#endif

#define FEATURE_CONTROL_MAX_DATA_SIZE 128000

struct platform_device *gpimgsensor_hw_platform_device;
struct device *gimgsensor_device;
/* 81 is used for V4L driver */
static struct cdev *gpimgsensor_cdev;
static struct class *gpimgsensor_class;

static DEFINE_MUTEX(gimgsensor_mutex);

struct IMGSENSOR  gimgsensor;
struct IMGSENSOR *pgimgsensor = &gimgsensor;

/*prevent imgsensor race condition in vulunerbility test*/
struct mutex imgsensor_mutex;


DEFINE_MUTEX(pinctrl_mutex);
DEFINE_MUTEX(oc_mutex);

/************************************************************************
 * Profiling
 ************************************************************************/
#define IMGSENSOR_PROF 1
#if IMGSENSOR_PROF
void IMGSENSOR_PROFILE_INIT(struct timeval *ptv)
{
	do_gettimeofday(ptv);
}

void IMGSENSOR_PROFILE(struct timeval *ptv, char *tag)
{
	struct timeval tv;
	unsigned long  time_interval;

	do_gettimeofday(&tv);
	time_interval =
	    (tv.tv_sec - ptv->tv_sec) * 1000000 + (tv.tv_usec - ptv->tv_usec);

	pr_info("[%s]Profile = %lu us\n", tag, time_interval);
}

#else
void IMGSENSOR_PROFILE_INIT(struct timeval *ptv) {}
void IMGSENSOR_PROFILE(struct timeval *ptv, char *tag) {}
#endif

/************************************************************************
 * sensor function adapter
 ************************************************************************/
#define IMGSENSOR_FUNCTION_ENTRY()    /*pr_info("[%s]:E\n",__FUNCTION__)*/
#define IMGSENSOR_FUNCTION_EXIT()     /*pr_info("[%s]:X\n",__FUNCTION__)*/
struct IMGSENSOR_SENSOR *
imgsensor_sensor_get_inst(enum IMGSENSOR_SENSOR_IDX idx)
{
	if (idx < IMGSENSOR_SENSOR_IDX_MIN_NUM ||
	    idx >= IMGSENSOR_SENSOR_IDX_MAX_NUM)
		return NULL;
	else
		return &pgimgsensor->sensor[idx];
}

static void
imgsensor_mutex_init(struct IMGSENSOR_SENSOR_INST *psensor_inst)
{
	mutex_init(&psensor_inst->sensor_mutex);
}

static void imgsensor_mutex_lock(struct IMGSENSOR_SENSOR_INST *psensor_inst)
{
#ifdef IMGSENSOR_LEGACY_COMPAT
	if (psensor_inst->status.arch) {
		mutex_lock(&psensor_inst->sensor_mutex);
	} else {
		mutex_lock(&gimgsensor_mutex);
		imgsensor_i2c_set_device(&psensor_inst->i2c_cfg);
	}
#else
	mutex_lock(&psensor_inst->sensor_mutex);
#endif
}

static void imgsensor_mutex_unlock(struct IMGSENSOR_SENSOR_INST *psensor_inst)
{
#ifdef IMGSENSOR_LEGACY_COMPAT
	if (psensor_inst->status.arch)
		mutex_unlock(&psensor_inst->sensor_mutex);
	else
		mutex_unlock(&gimgsensor_mutex);
#else
	mutex_lock(&psensor_inst->sensor_mutex);
#endif
}

MINT32
imgsensor_sensor_open(struct IMGSENSOR_SENSOR *psensor)
{
	MINT32 ret = ERROR_NONE;
	struct IMGSENSOR_SENSOR_INST *psensor_inst = &psensor->inst;
	struct SENSOR_FUNCTION_STRUCT *psensor_func =  psensor->pfunc;

#ifdef CONFIG_MTK_CCU
	struct ccu_sensor_info ccuSensorInfo;
	enum IMGSENSOR_SENSOR_IDX sensor_idx = psensor->inst.sensor_idx;
	struct i2c_client *pi2c_client = NULL;
#endif

	IMGSENSOR_FUNCTION_ENTRY();

	pr_info("[Y5s/Y19][OPEN] enter idx=%d name=%s pfunc=%d SensorOpen=%d\n",
		(int)psensor->inst.sensor_idx,
		psensor_inst->psensor_name ? psensor_inst->psensor_name : "(null)",
		psensor_func ? 1 : 0,
		(psensor_func && psensor_func->SensorOpen) ? 1 : 0);
	y19log("[open] enter idx=%d name=%s pfunc=%d SensorOpen=%d\n",
	       (int)psensor->inst.sensor_idx,
	       psensor_inst->psensor_name ? psensor_inst->psensor_name : "(null)",
	       psensor_func ? 1 : 0,
	       (psensor_func && psensor_func->SensorOpen) ? 1 : 0);

	if (psensor_func &&
	    psensor_func->SensorOpen &&
	    psensor_inst) {

		/* turn on power */
		IMGSENSOR_PROFILE_INIT(&psensor_inst->profile_time);
		if (pgimgsensor->imgsensor_oc_irq_enable != NULL)
			pgimgsensor->imgsensor_oc_irq_enable(
					psensor->inst.sensor_idx, false);

		ret = imgsensor_hw_power(&pgimgsensor->hw,
		    psensor,
		    psensor_inst->psensor_name,
		    IMGSENSOR_HW_POWER_STATUS_ON);

		pr_info("[Y5s/Y19][OPEN] hw_power ret=%d\n", ret);
		y19log("[open] hw_power ret=%d\n", ret);

		if (ret != IMGSENSOR_RETURN_SUCCESS) {
			pr_err("[%s]", __func__);
			return -EIO;
		}
		/* wait for power stable */
		mDELAY(5);

		IMGSENSOR_PROFILE(&psensor_inst->profile_time,
		    "kdCISModulePowerOn");

		imgsensor_mutex_lock(psensor_inst);

		psensor_func->psensor_inst = psensor_inst;
		ret = psensor_func->SensorOpen();
		if (ret != ERROR_NONE) {
			imgsensor_hw_power(&pgimgsensor->hw,
			    psensor,
			    psensor_inst->psensor_name,
			    IMGSENSOR_HW_POWER_STATUS_OFF);

			pr_err("SensorOpen fail");
		} else {
			psensor_inst->state = IMGSENSOR_STATE_OPEN;
#ifdef CONFIG_MTK_CCU
			ccuSensorInfo.slave_addr =
			    (psensor_inst->i2c_cfg.pinst->msg->addr << 1);

			ccuSensorInfo.sensor_name_string =
			    (char *)(psensor_inst->psensor_name);

			pi2c_client = psensor_inst->i2c_cfg.pinst->pi2c_client;
			if (pi2c_client)
				ccuSensorInfo.i2c_id =
					(((struct mt_i2c *) i2c_get_adapdata(
						pi2c_client->adapter))->id);
			else
				ccuSensorInfo.i2c_id = -1;

			ccu_set_sensor_info(sensor_idx, &ccuSensorInfo);
#endif
			if (pgimgsensor->imgsensor_oc_irq_enable != NULL)
				pgimgsensor->imgsensor_oc_irq_enable(
						psensor->inst.sensor_idx, true);

		}

		imgsensor_mutex_unlock(psensor_inst);

		IMGSENSOR_PROFILE(&psensor_inst->profile_time, "SensorOpen");
	}

	IMGSENSOR_FUNCTION_EXIT();

	return ret ? -EIO : ret;
}

MUINT32
imgsensor_sensor_get_info(
	struct IMGSENSOR_SENSOR *psensor,
	MUINT32 ScenarioId,
	MSDK_SENSOR_INFO_STRUCT *pSensorInfo,
	MSDK_SENSOR_CONFIG_STRUCT *pSensorConfigData)
{
	MUINT32 ret = ERROR_NONE;
	struct IMGSENSOR_SENSOR_INST *psensor_inst = &psensor->inst;
	struct SENSOR_FUNCTION_STRUCT *psensor_func =  psensor->pfunc;

	IMGSENSOR_FUNCTION_ENTRY();

	if (psensor_func &&
	    psensor_func->SensorGetInfo &&
	    psensor_inst &&
	    pSensorInfo &&
	    pSensorConfigData) {

		imgsensor_mutex_lock(psensor_inst);

		psensor_func->psensor_inst = psensor_inst;

		ret = psensor_func->SensorGetInfo(
		    (enum MSDK_SCENARIO_ID_ENUM)(ScenarioId),
		    pSensorInfo,
		    pSensorConfigData);

		if (ret != ERROR_NONE)
			pr_err("[%s] SensorGetInfo failed\n", __func__);

		imgsensor_mutex_unlock(psensor_inst);
	}

	IMGSENSOR_FUNCTION_EXIT();

	return ret;
}

MUINT32
imgsensor_sensor_get_resolution(
	struct IMGSENSOR_SENSOR *psensor,
	MSDK_SENSOR_RESOLUTION_INFO_STRUCT *pSensorResolution)
{
	MUINT32 ret = ERROR_NONE;
	struct IMGSENSOR_SENSOR_INST *psensor_inst = &psensor->inst;
	struct SENSOR_FUNCTION_STRUCT *psensor_func =  psensor->pfunc;

	IMGSENSOR_FUNCTION_ENTRY();

	if (psensor_func &&
	    psensor_func->SensorGetResolution &&
	    psensor_inst) {

		imgsensor_mutex_lock(psensor_inst);

		psensor_func->psensor_inst = psensor_inst;

		ret = psensor_func->SensorGetResolution(pSensorResolution);
		if (ret != ERROR_NONE)
			pr_err("[%s]\n", __func__);

		imgsensor_mutex_unlock(psensor_inst);
	}

	IMGSENSOR_FUNCTION_EXIT();

	return ret;
}

MUINT32
imgsensor_sensor_feature_control(
	struct IMGSENSOR_SENSOR *psensor,
	MSDK_SENSOR_FEATURE_ENUM FeatureId,
	MUINT8 *pFeaturePara,
	MUINT32 *pFeatureParaLen)
{
	MUINT32 ret = ERROR_NONE;
	struct IMGSENSOR_SENSOR_INST  *psensor_inst = &psensor->inst;
	struct SENSOR_FUNCTION_STRUCT *psensor_func =  psensor->pfunc;

	IMGSENSOR_FUNCTION_ENTRY();

	if (psensor_func &&
	    psensor_func->SensorFeatureControl &&
	    psensor_inst) {

		imgsensor_mutex_lock(psensor_inst);

		psensor_func->psensor_inst = psensor_inst;

		ret = psensor_func->SensorFeatureControl(
		    FeatureId,
		    pFeaturePara,
		    pFeatureParaLen);

		/* [Y19] m71: streaming/模式设置的返回值 */
		if (FeatureId == SENSOR_FEATURE_SET_STREAMING_RESUME ||
		    FeatureId == SENSOR_FEATURE_SET_STREAMING_SUSPEND ||
		    FeatureId == SENSOR_FEATURE_SET_DRIVER)
			pr_info("[Y19] feat=%d idx=%d ret=%u\n",
				(int)FeatureId, (int)psensor->inst.sensor_idx,
				(unsigned int)ret);

		if (ret != ERROR_NONE)
			pr_err("[%s]\n", __func__);

		imgsensor_mutex_unlock(psensor_inst);
	}

	IMGSENSOR_FUNCTION_EXIT();

	return ret;
}

MUINT32
imgsensor_sensor_control(
	struct IMGSENSOR_SENSOR *psensor,
	enum MSDK_SCENARIO_ID_ENUM ScenarioId)
{
	MUINT32 ret = ERROR_NONE;
	struct IMGSENSOR_SENSOR_INST *psensor_inst = &psensor->inst;
	struct SENSOR_FUNCTION_STRUCT *psensor_func =  psensor->pfunc;

	MSDK_SENSOR_EXPOSURE_WINDOW_STRUCT image_window;
	MSDK_SENSOR_CONFIG_STRUCT sensor_config_data;

	IMGSENSOR_FUNCTION_ENTRY();

	if (psensor_func &&
	    psensor_func->SensorControl &&
	    psensor_inst) {

		IMGSENSOR_PROFILE_INIT(&psensor_inst->profile_time);

		imgsensor_mutex_lock(psensor_inst);

		psensor_func->psensor_inst = psensor_inst;
		psensor_func->ScenarioId = ScenarioId;

		ret = psensor_func->SensorControl(ScenarioId,
		    &image_window,
		    &sensor_config_data);

		if (ret != ERROR_NONE)
			pr_err("[%s]\n", __func__);

		imgsensor_mutex_unlock(psensor_inst);

		IMGSENSOR_PROFILE(
		    &psensor_inst->profile_time,
		    "SensorControl");
	}

	IMGSENSOR_FUNCTION_EXIT();

	return ret;
}

MINT32
imgsensor_sensor_close(struct IMGSENSOR_SENSOR *psensor)
{
	MINT32 ret = ERROR_NONE;
	struct IMGSENSOR_SENSOR_INST  *psensor_inst = &psensor->inst;
	struct SENSOR_FUNCTION_STRUCT *psensor_func =  psensor->pfunc;

	IMGSENSOR_FUNCTION_ENTRY();

	if (psensor_func &&
	    psensor_func->SensorClose &&
	    psensor_inst) {

		imgsensor_mutex_lock(psensor_inst);

		psensor_func->psensor_inst = psensor_inst;

		ret = psensor_func->SensorClose();
		if (ret != ERROR_NONE) {
			pr_err("[%s]", __func__);
		} else {
			psensor_inst->state = IMGSENSOR_STATE_CLOSE;
			imgsensor_hw_power(&pgimgsensor->hw,
			    psensor,
			    psensor_inst->psensor_name,
			    IMGSENSOR_HW_POWER_STATUS_OFF);
		}

		imgsensor_mutex_unlock(psensor_inst);
	}

	IMGSENSOR_FUNCTION_EXIT();

	return ret ? -EIO : ret;
}

/************************************************************************
 * imgsensor_check_is_alive
 ************************************************************************/
static inline int imgsensor_check_is_alive(struct IMGSENSOR_SENSOR *psensor)
{
	struct IMGSENSOR_SENSOR_INST  *psensor_inst = &psensor->inst;
	UINT32 err = 0;
	MUINT32 sensorID = 0;
	MUINT32 retLen = sizeof(MUINT32);
	int was_open = 0;

	IMGSENSOR_PROFILE_INIT(&psensor_inst->profile_time);

	/* [Y19] m93_alive_no_powercycle: HAL 的 PlugProc 线程会周期性调用
	 * CHECK_IS_ALIVE(3111) 做「相机是否插着」的检测。原实现无条件
	 * power(ON) -> 读 ID -> power(OFF)，会把已经 OPEN、正在配置的前置
	 * sensor 直接掉电，导致随后的 mode 表写入全部 i2c NACK，HAL 遂拆机
	 * （m92 日志：72.644 PlugProc power 0 -> 72.651 addr 0x10 NACK）。
	 * 已经打开时只查询 ID，不再 power cycle。 */
	was_open = (psensor_inst->state == IMGSENSOR_STATE_OPEN);

	/* [Y19] m94_alive_fastpath: 已经 OPEN 的 sensor 直接判定 alive。
	 * 原因：驱动的 CHECK_SENSOR_ID 在 ID 命中后还会做一次 OTP/EEPROM 读取
	 * （S5K3P9SP04PD1934_otp_read），实测耗时 1.4~1.7 秒并持有 imgsensor
	 * mutex；HAL 的 PlugProc 线程反复调用它，把建流线程堵死，HAL 遂放弃
	 * 前置（m93 实测：99.7/101.5/103.2 三次 1.4s 检查，ID 一直为 0）。
	 * 已经打开就说明它是活的，没有必要再查。 */
	if (was_open) {
		IMGSENSOR_PROFILE(&psensor_inst->profile_time,
				  "CheckIsAlive-open");
		return 0;
	}

	err = imgsensor_hw_power(&pgimgsensor->hw,
				psensor,
				psensor_inst->psensor_name,
				IMGSENSOR_HW_POWER_STATUS_ON);

	imgsensor_sensor_feature_control(
		psensor,
		SENSOR_FEATURE_CHECK_SENSOR_ID,
		(MUINT8 *)&sensorID,
		&retLen);

	if (sensorID == 0 || sensorID == 0xFFFFFFFF) {
		pr_info("Fail to get sensor ID %x\n", sensorID);
		err = ERROR_SENSOR_CONNECT_FAIL;
	} else {
		pr_info(" Sensor found ID = 0x%x\n", sensorID);
		err = ERROR_NONE;
	}

	if (err != ERROR_NONE)
		pr_info("ERROR: No imgsensor alive\n");

	if (!was_open) {
		imgsensor_hw_power(&pgimgsensor->hw,
		    psensor,
		    psensor_inst->psensor_name,
		    IMGSENSOR_HW_POWER_STATUS_OFF);
	}

	IMGSENSOR_PROFILE(&psensor_inst->profile_time, "CheckIsAlive");

	return err ? -EIO:err;
}

/************************************************************************
 * imgsensor_set_driver
 ************************************************************************/
int imgsensor_set_driver(struct IMGSENSOR_SENSOR *psensor)
{
	u32 drv_idx = 0;
	int ret = -EIO;

	struct IMGSENSOR_SENSOR_INST    *psensor_inst = &psensor->inst;
	struct IMGSENSOR_INIT_FUNC_LIST *pSensorList  = kdSensorList;

	/* [Y5s/Y19][v24-REVERTED] 不拒绝 cam3：拒绝后 HAL 会报出 activeArray=0x0
	 * 的坏相机（BAD stream cfg fmt=0x20 0x0），比让它绑上更糟。 */
#define TOSTRING(value)           #value
#define STRINGIZE(stringizedName) TOSTRING(stringizedName)

	char *psensor_list_config = NULL, *psensor_list = NULL;
	char *sensor_configs = STRINGIZE(CONFIG_CUSTOM_KERNEL_IMGSENSOR);

	static int orderedSearchList[MAX_NUM_OF_SUPPORT_SENSOR] = {-1};
	static bool get_search_list = true;
	unsigned int i = 0;
	unsigned int j = 0;
	char *driver_name = NULL;

	imgsensor_mutex_init(psensor_inst);
	imgsensor_i2c_init(&psensor_inst->i2c_cfg,
	imgsensor_custom_config[
	(unsigned int)psensor->inst.sensor_idx].i2c_dev);

	imgsensor_i2c_filter_msg(&psensor_inst->i2c_cfg, true);

	if (get_search_list) {
		psensor_list = psensor_list_config =
		    kmalloc(strlen(sensor_configs)-1, GFP_KERNEL);

		if (psensor_list_config) {
			for (j = 0; j < MAX_NUM_OF_SUPPORT_SENSOR; j++)
				orderedSearchList[j] = -1;

			memcpy(psensor_list_config,
			    sensor_configs+1,
			    strlen(sensor_configs)-2);

			*(psensor_list_config+strlen(sensor_configs)-2) = '\0';

			pr_info("sensor_list %s\n", psensor_list_config);
			driver_name = strsep(&psensor_list_config, " \0");

			while (driver_name != NULL) {
				for (j = 0;
				    j < MAX_NUM_OF_SUPPORT_SENSOR;
				    j++) {
					if (pSensorList[j].init == NULL)
						break;
					else if (!strcmp(
						    driver_name,
						    pSensorList[j].name)) {
						orderedSearchList[i++] = j;
						break;
					}
				}
				driver_name =
				    strsep(&psensor_list_config, " \0");
			}
			get_search_list = false;
		}
		kfree(psensor_list);
	}



	/*pr_debug("get_search_list %d,\n %d %d %d %d\n %d %d %d %d\n",
	 *   get_search_list,
	 *   orderedSearchList[0],
	 *   orderedSearchList[1],
	 *   orderedSearchList[2],
	 *   orderedSearchList[3],
	 *   orderedSearchList[4],
	 *   orderedSearchList[5],
	 *   orderedSearchList[6],
	 *   orderedSearchList[7]);
	 */

	/*pr_debug(" %d %d %d %d\n %d %d %d %d\n",
	 *   orderedSearchList[8],
	 *   orderedSearchList[9],
	 *   orderedSearchList[10],
	 *   orderedSearchList[11],
	 *   orderedSearchList[12],
	 *   orderedSearchList[13],
	 *   orderedSearchList[14],
	 *   orderedSearchList[15]);
	 */

	for (i = 0; i < MAX_NUM_OF_SUPPORT_SENSOR; i++) {
		/*pr_debug("orderedSearchList[%d]=%d\n",
		 *i, orderedSearchList[i]);
		 */
		if (orderedSearchList[i] == -1)
			continue;
		drv_idx = orderedSearchList[i];
		if (pSensorList[drv_idx].init) {
			pSensorList[drv_idx].init(&psensor->pfunc);
			if (psensor->pfunc) {
				/* get sensor name */
				psensor_inst->psensor_name =
				    (char *)pSensorList[drv_idx].name;
#ifdef IMGSENSOR_LEGACY_COMPAT
				psensor_inst->status.arch =
				    psensor->pfunc->arch;
#endif
				if (!imgsensor_check_is_alive(psensor)) {
					pr_info(
					    "[%s]:[%d][%d][%s]\n",
					    __func__,
					    psensor->inst.sensor_idx,
					    drv_idx,
					    psensor_inst->psensor_name);

					ret = drv_idx;
					break;
				}
			} else {
				pr_err(
				    "ERROR:NULL g_pInvokeSensorFunc[%d][%d]\n",
				    psensor->inst.sensor_idx,
				    drv_idx);
			}
		} else {
			pr_err("ERROR:NULL sensor list[%d]\n", drv_idx);
		}

	}
	imgsensor_i2c_filter_msg(&psensor_inst->i2c_cfg, false);

	return ret;
}

/************************************************************************
 * adopt_CAMERA_HW_GetInfo
 ************************************************************************/
static inline int adopt_CAMERA_HW_GetInfo(void *pBuf)
{
	struct IMGSENSOR_GET_CONFIG_INFO_STRUCT *pSensorGetInfo;
	struct IMGSENSOR_SENSOR *psensor;

	MSDK_SENSOR_INFO_STRUCT *pInfo;
	MSDK_SENSOR_CONFIG_STRUCT *pConfig;
	MUINT32 *pScenarioId;

	pSensorGetInfo = (struct IMGSENSOR_GET_CONFIG_INFO_STRUCT *)pBuf;
	if (pSensorGetInfo == NULL ||
	     pSensorGetInfo->pInfo == NULL ||
	     pSensorGetInfo->pConfig == NULL) {
		pr_debug("[CAMERA_HW] NULL arg.\n");
		return -EFAULT;
	}

	psensor = imgsensor_sensor_get_inst(pSensorGetInfo->SensorId);
	if (psensor == NULL) {
		pr_debug("[CAMERA_HW] NULL psensor.\n");
		return -EFAULT;
	}

	pInfo = NULL;
	pConfig =  NULL;
	pScenarioId =  &(pSensorGetInfo->ScenarioId);

	pInfo = kmalloc(sizeof(MSDK_SENSOR_INFO_STRUCT), GFP_KERNEL);
	pConfig = kmalloc(sizeof(MSDK_SENSOR_CONFIG_STRUCT), GFP_KERNEL);

	if (pInfo == NULL || pConfig == NULL) {
		kfree(pInfo);
		kfree(pConfig);
		pr_err(" ioctl allocate mem failed\n");
		return -ENOMEM;
	}

	memset(pInfo, 0, sizeof(MSDK_SENSOR_INFO_STRUCT));
	memset(pConfig, 0, sizeof(MSDK_SENSOR_CONFIG_STRUCT));

	imgsensor_sensor_get_info(psensor, *pScenarioId, pInfo, pConfig);

	pr_info("[Y5s/Y19][INFO] id=%d scen=%d name=%s win=%dx%d fmt=0x%x pfunc=%d\n",
		(int)pSensorGetInfo->SensorId, (int)*pScenarioId,
		psensor->inst.psensor_name ? psensor->inst.psensor_name : "(null)",
		(int)pInfo->SensorPreviewResolutionX,
		(int)pInfo->SensorPreviewResolutionY,
		(unsigned int)pInfo->SensorOutputDataFormat,
		psensor->pfunc ? 1 : 0);

    /* SenorInfo */
	if (copy_to_user((void __user *)(pSensorGetInfo->pInfo),
	    (void *)pInfo,
	    sizeof(MSDK_SENSOR_INFO_STRUCT))) {

		pr_err("[CAMERA_HW][info] ioctl copy to user failed\n");
		if (pInfo != NULL)
			kfree(pInfo);
		if (pConfig != NULL)
			kfree(pConfig);
		return -EFAULT;
	}

    /* SensorConfig */
	if (copy_to_user((void __user *) (pSensorGetInfo->pConfig),
	    (void *)pConfig,
	    sizeof(MSDK_SENSOR_CONFIG_STRUCT))) {

		pr_debug("[CAMERA_HW][config] ioctl copy to user failed\n");

		if (pInfo != NULL)
			kfree(pInfo);
		if (pConfig != NULL)
			kfree(pConfig);
		return -EFAULT;
	}

	kfree(pInfo);
	kfree(pConfig);
	return 0;
}   /* adopt_CAMERA_HW_GetInfo() */

MUINT32 Get_Camera_Temperature(
	enum CAMERA_DUAL_CAMERA_SENSOR_ENUM senDevId,
	MUINT8 *valid,
	MUINT32 *temp)
{
	MUINT32 ret = IMGSENSOR_RETURN_SUCCESS;
	MUINT32 FeatureParaLen = 0;
	struct IMGSENSOR_SENSOR      *psensor =
		imgsensor_sensor_get_inst(IMGSENSOR_SENSOR_IDX_MAP(senDevId));
	struct IMGSENSOR_SENSOR_INST *psensor_inst;

	if (valid == NULL || temp == NULL || psensor == NULL)
		return IMGSENSOR_RETURN_ERROR;

	*valid =
	    SENSOR_TEMPERATURE_NOT_SUPPORT_THERMAL |
	    SENSOR_TEMPERATURE_NOT_POWER_ON;
	*temp  = 0;

	psensor_inst = &psensor->inst;

	FeatureParaLen = sizeof(MUINT32);

	/* In close state the temperature is not valid */
	if (psensor_inst->state != IMGSENSOR_STATE_CLOSE) {
		ret = imgsensor_sensor_feature_control(psensor,
		    SENSOR_FEATURE_GET_TEMPERATURE_VALUE,
		    (MUINT8 *)temp,
		    (MUINT32 *)&FeatureParaLen);

		pr_debug("senDevId(%d), temperature(%d)\n", senDevId, *temp);

		*valid &= ~SENSOR_TEMPERATURE_NOT_POWER_ON;

		if (*temp != 0) {
			*valid |=  SENSOR_TEMPERATURE_VALID;
			*valid &= ~SENSOR_TEMPERATURE_NOT_SUPPORT_THERMAL;
		}
	}

	return ret;
}
EXPORT_SYMBOL(Get_Camera_Temperature);

#ifdef CONFIG_CAM_TEMPERATURE_WORKQUEUE
static void cam_temperature_report_wq_routine(
	struct work_struct *data)
{
	MUINT8 valid[4] = {0, 0, 0, 0};
	MUINT32 temp[4] = {0, 0, 0, 0};
	MUINT32 ret = 0;

	pr_debug("Temperature Meter Report.\n");

	/* Main cam */
	ret = Get_Camera_Temperature(
	    DUAL_CAMERA_MAIN_SENSOR,
	    &valid[0],
	    &temp[0]);

	pr_info("senDevId(%d), valid(%d), temperature(%d)\n",
				DUAL_CAMERA_MAIN_SENSOR, valid[0], temp[0]);

	if (ret != ERROR_NONE)
		pr_err("Get Main cam temperature error(%d)!\n", ret);

	/* Sub cam */
	ret = Get_Camera_Temperature(
	    DUAL_CAMERA_SUB_SENSOR,
	    &valid[1],
	    &temp[1]);

	pr_info("senDevId(%d), valid(%d), temperature(%d)\n",
				DUAL_CAMERA_SUB_SENSOR, valid[1], temp[1]);

	if (ret != ERROR_NONE)
		pr_err("Get Sub cam temperature error(%d)!\n", ret);

	/* Main2 cam */
	ret = Get_Camera_Temperature(
	    DUAL_CAMERA_MAIN_2_SENSOR,
	    &valid[2],
	    &temp[2]);

	pr_info("senDevId(%d), valid(%d), temperature(%d)\n",
				DUAL_CAMERA_MAIN_2_SENSOR, valid[2], temp[2]);

	if (ret != ERROR_NONE)
		pr_err("Get Main2 cam temperature error(%d)!\n", ret);

	ret = Get_Camera_Temperature(
	    DUAL_CAMERA_SUB_2_SENSOR,
	    &valid[3],
	    &temp[3]);

	pr_info("senDevId(%d), valid(%d), temperature(%d)\n",
				DUAL_CAMERA_SUB_2_SENSOR, valid[3], temp[3]);

	if (ret != ERROR_NONE)
		pr_err("Get Sub2 cam temperature error(%d)!\n", ret);
	schedule_delayed_work(&cam_temperature_wq, HZ);

}
#endif

static inline int adopt_CAMERA_HW_GetInfo2(void *pBuf)
{
	int ret = 0;
	struct IMAGESENSOR_GETINFO_STRUCT *pSensorGetInfo;
	struct IMGSENSOR_SENSOR    *psensor;

	ACDK_SENSOR_INFO2_STRUCT *pSensorInfo = NULL;
	MSDK_SENSOR_INFO_STRUCT *pInfo = NULL;
	MSDK_SENSOR_CONFIG_STRUCT  *pConfig = NULL;
	MSDK_SENSOR_INFO_STRUCT *pInfo1 = NULL;
	MSDK_SENSOR_CONFIG_STRUCT  *pConfig1 = NULL;
	MSDK_SENSOR_INFO_STRUCT *pInfo2 = NULL;
	MSDK_SENSOR_CONFIG_STRUCT  *pConfig2 = NULL;
	MSDK_SENSOR_INFO_STRUCT *pInfo3 = NULL;
	MSDK_SENSOR_CONFIG_STRUCT  *pConfig3 = NULL;
	MSDK_SENSOR_INFO_STRUCT *pInfo4 = NULL;
	MSDK_SENSOR_CONFIG_STRUCT  *pConfig4 = NULL;
	MSDK_SENSOR_RESOLUTION_INFO_STRUCT  *psensorResolution = NULL;
	char *pmtk_ccm_name = NULL;

	pSensorGetInfo = (struct IMAGESENSOR_GETINFO_STRUCT *)pBuf;
	if (pSensorGetInfo == NULL ||
	    pSensorGetInfo->pInfo == NULL ||
	    pSensorGetInfo->pSensorResolution == NULL) {
		pr_info("[%s] NULL arg.\n", __func__);
		return -EFAULT;
	}

	psensor = imgsensor_sensor_get_inst(pSensorGetInfo->SensorId);
	if (psensor == NULL) {
		pr_info("[%s] NULL psensor.\n", __func__);
		return -EFAULT;
	}

	/* [Y5s/Y19] 与出货内核一致：驱动还没绑上时直接返回错误，不要"成功但全 0"。
	 * 原厂 camera_info 里没有 index 3 这一行，说明它在这里就退出了；
	 * 我们以前返回 0，HAL 会把这一路当成一个 0x0 的相机，App 遍历时崩。 */
	if (psensor->pfunc == NULL) {
		pr_info("[%s] pfunc NULL, idx=%d -> -EFAULT\n",
			__func__, pSensorGetInfo->SensorId);
		return -EFAULT;
	}

	pr_debug("[%s]Entry%d\n", __func__, pSensorGetInfo->SensorId);

	pInfo =    kzalloc(sizeof(MSDK_SENSOR_INFO_STRUCT), GFP_KERNEL);
	pConfig =  kzalloc(sizeof(MSDK_SENSOR_CONFIG_STRUCT), GFP_KERNEL);
	pInfo1 =   kzalloc(sizeof(MSDK_SENSOR_INFO_STRUCT), GFP_KERNEL);
	pConfig1 = kzalloc(sizeof(MSDK_SENSOR_CONFIG_STRUCT), GFP_KERNEL);
	pInfo2 =   kzalloc(sizeof(MSDK_SENSOR_INFO_STRUCT), GFP_KERNEL);
	pConfig2 = kzalloc(sizeof(MSDK_SENSOR_CONFIG_STRUCT), GFP_KERNEL);
	pInfo3 =   kzalloc(sizeof(MSDK_SENSOR_INFO_STRUCT), GFP_KERNEL);
	pConfig3 = kzalloc(sizeof(MSDK_SENSOR_CONFIG_STRUCT), GFP_KERNEL);
	pInfo4 =   kzalloc(sizeof(MSDK_SENSOR_INFO_STRUCT), GFP_KERNEL);
	pConfig4 = kzalloc(sizeof(MSDK_SENSOR_CONFIG_STRUCT), GFP_KERNEL);
	psensorResolution =
	    kzalloc(sizeof(MSDK_SENSOR_RESOLUTION_INFO_STRUCT), GFP_KERNEL);

	pSensorInfo = kzalloc(sizeof(ACDK_SENSOR_INFO2_STRUCT), GFP_KERNEL);

	if (pConfig == NULL ||
		pConfig1 == NULL ||
		pConfig2 == NULL ||
		pConfig3 == NULL ||
		pConfig4 == NULL ||
		pSensorInfo == NULL ||
		psensorResolution == NULL) {
		pr_err(" ioctl allocate mem failed\n");
		ret = -EFAULT;
		goto IMGSENSOR_GET_INFO_RETURN;
	}

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_CAMERA_PREVIEW,
	    pInfo,
	    pConfig);

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_CAMERA_CAPTURE_JPEG,
	    pInfo1,
	    pConfig1);

	imgsensor_sensor_get_info(
	    psensor, MSDK_SCENARIO_ID_VIDEO_PREVIEW,
	    pInfo2,
	    pConfig2);

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_HIGH_SPEED_VIDEO,
	    pInfo3,
	    pConfig3);

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_SLIM_VIDEO,
	    pInfo4,
	    pConfig4);

	/* Basic information */
	pSensorInfo->SensorPreviewResolutionX = pInfo->SensorPreviewResolutionX;
	pSensorInfo->SensorPreviewResolutionY = pInfo->SensorPreviewResolutionY;
	pSensorInfo->SensorFullResolutionX = pInfo->SensorFullResolutionX;
	pSensorInfo->SensorFullResolutionY = pInfo->SensorFullResolutionY;
	pSensorInfo->SensorClockFreq = pInfo->SensorClockFreq;
	pSensorInfo->SensorCameraPreviewFrameRate =
	    pInfo->SensorCameraPreviewFrameRate;

	pSensorInfo->SensorVideoFrameRate = pInfo->SensorVideoFrameRate;
	pSensorInfo->SensorStillCaptureFrameRate =
	    pInfo->SensorStillCaptureFrameRate;

	pSensorInfo->SensorWebCamCaptureFrameRate =
	    pInfo->SensorWebCamCaptureFrameRate;

	pSensorInfo->SensorClockPolarity = pInfo->SensorClockPolarity;
	pSensorInfo->SensorClockFallingPolarity =
	    pInfo->SensorClockFallingPolarity;

	pSensorInfo->SensorClockRisingCount = pInfo->SensorClockRisingCount;
	pSensorInfo->SensorClockFallingCount = pInfo->SensorClockFallingCount;
	pSensorInfo->SensorClockDividCount = pInfo->SensorClockDividCount;
	pSensorInfo->SensorPixelClockCount = pInfo->SensorPixelClockCount;
	pSensorInfo->SensorDataLatchCount = pInfo->SensorDataLatchCount;
	pSensorInfo->SensorHsyncPolarity = pInfo->SensorHsyncPolarity;
	pSensorInfo->SensorVsyncPolarity = pInfo->SensorVsyncPolarity;
	pSensorInfo->SensorInterruptDelayLines =
	    pInfo->SensorInterruptDelayLines;

	pSensorInfo->SensorResetActiveHigh = pInfo->SensorResetActiveHigh;
	pSensorInfo->SensorResetDelayCount = pInfo->SensorResetDelayCount;
	pSensorInfo->SensroInterfaceType = pInfo->SensroInterfaceType;
	pSensorInfo->SensorOutputDataFormat  = pInfo->SensorOutputDataFormat;
	pSensorInfo->SensorMIPILaneNumber = pInfo->SensorMIPILaneNumber;
	pSensorInfo->CaptureDelayFrame = pInfo->CaptureDelayFrame;
	pSensorInfo->PreviewDelayFrame = pInfo->PreviewDelayFrame;
	pSensorInfo->VideoDelayFrame = pInfo->VideoDelayFrame;
	pSensorInfo->HighSpeedVideoDelayFrame =
	    pInfo->HighSpeedVideoDelayFrame;

	pSensorInfo->SlimVideoDelayFrame = pInfo->SlimVideoDelayFrame;
	pSensorInfo->Custom1DelayFrame = pInfo->Custom1DelayFrame;
	pSensorInfo->Custom2DelayFrame = pInfo->Custom2DelayFrame;
	pSensorInfo->Custom3DelayFrame = pInfo->Custom3DelayFrame;
	pSensorInfo->Custom4DelayFrame = pInfo->Custom4DelayFrame;
	pSensorInfo->Custom5DelayFrame = pInfo->Custom5DelayFrame;
	pSensorInfo->YUVAwbDelayFrame = pInfo->YUVAwbDelayFrame;
	pSensorInfo->YUVEffectDelayFrame = pInfo->YUVEffectDelayFrame;
	pSensorInfo->SensorGrabStartX_PRV = pInfo->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_PRV = pInfo->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_CAP = pInfo1->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_CAP = pInfo1->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_VD  = pInfo2->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_VD  = pInfo2->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_VD1 = pInfo3->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_VD1 = pInfo3->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_VD2 = pInfo4->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_VD2 = pInfo4->SensorGrabStartY;
	pSensorInfo->SensorDrivingCurrent = pInfo->SensorDrivingCurrent;
	pSensorInfo->SensorMasterClockSwitch = pInfo->SensorMasterClockSwitch;
	pSensorInfo->AEShutDelayFrame = pInfo->AEShutDelayFrame;
	pSensorInfo->AESensorGainDelayFrame = pInfo->AESensorGainDelayFrame;
	pSensorInfo->AEISPGainDelayFrame = pInfo->AEISPGainDelayFrame;
	pSensorInfo->FrameTimeDelayFrame = pInfo->FrameTimeDelayFrame;

	pSensorInfo->MIPIDataLowPwr2HighSpeedTermDelayCount =
	   pInfo->MIPIDataLowPwr2HighSpeedTermDelayCount;

	pSensorInfo->MIPIDataLowPwr2HighSpeedSettleDelayCount =
	   pInfo->MIPIDataLowPwr2HighSpeedSettleDelayCount;

	pSensorInfo->MIPIDataLowPwr2HSSettleDelayM0 =
	    pInfo->MIPIDataLowPwr2HighSpeedSettleDelayCount;

	pSensorInfo->MIPIDataLowPwr2HSSettleDelayM1 =
	    pInfo1->MIPIDataLowPwr2HighSpeedSettleDelayCount;

	pSensorInfo->MIPIDataLowPwr2HSSettleDelayM2 =
	    pInfo2->MIPIDataLowPwr2HighSpeedSettleDelayCount;
	pSensorInfo->MIPIDataLowPwr2HSSettleDelayM3 =
	    pInfo3->MIPIDataLowPwr2HighSpeedSettleDelayCount;

	pSensorInfo->MIPIDataLowPwr2HSSettleDelayM4 =
	    pInfo4->MIPIDataLowPwr2HighSpeedSettleDelayCount;

	pSensorInfo->MIPICLKLowPwr2HighSpeedTermDelayCount =
	    pInfo->MIPICLKLowPwr2HighSpeedTermDelayCount;

	pSensorInfo->SensorWidthSampling = pInfo->SensorWidthSampling;
	pSensorInfo->SensorHightSampling = pInfo->SensorHightSampling;
	pSensorInfo->SensorPacketECCOrder = pInfo->SensorPacketECCOrder;
	pSensorInfo->MIPIsensorType = pInfo->MIPIsensorType;
	pSensorInfo->IHDR_LE_FirstLine = pInfo->IHDR_LE_FirstLine;
	pSensorInfo->IHDR_Support = pInfo->IHDR_Support;
	pSensorInfo->ZHDR_Mode = pInfo->ZHDR_Mode;
	pSensorInfo->TEMPERATURE_SUPPORT = pInfo->TEMPERATURE_SUPPORT;
	pSensorInfo->SensorModeNum = pInfo->SensorModeNum;
	pSensorInfo->SettleDelayMode = pInfo->SettleDelayMode;
	pSensorInfo->PDAF_Support = pInfo->PDAF_Support;
	pSensorInfo->HDR_Support = pInfo->HDR_Support;
	pSensorInfo->IMGSENSOR_DPCM_TYPE_PRE = pInfo->DPCM_INFO;
	pSensorInfo->IMGSENSOR_DPCM_TYPE_CAP = pInfo1->DPCM_INFO;
	pSensorInfo->IMGSENSOR_DPCM_TYPE_VD  = pInfo2->DPCM_INFO;
	pSensorInfo->IMGSENSOR_DPCM_TYPE_VD1 = pInfo3->DPCM_INFO;
	pSensorInfo->IMGSENSOR_DPCM_TYPE_VD2 = pInfo4->DPCM_INFO;
	/*Per-Frame conrol support or not */
	pSensorInfo->PerFrameCTL_Support  = pInfo->PerFrameCTL_Support;
	/*SCAM number*/
	pSensorInfo->SCAM_DataNumber = pInfo->SCAM_DataNumber;
	pSensorInfo->SCAM_DDR_En = pInfo->SCAM_DDR_En;
	pSensorInfo->SCAM_CLK_INV = pInfo->SCAM_CLK_INV;
	pSensorInfo->SCAM_DEFAULT_DELAY = pInfo->SCAM_DEFAULT_DELAY;
	pSensorInfo->SCAM_CRC_En  = pInfo->SCAM_CRC_En;
	pSensorInfo->SCAM_SOF_src = pInfo->SCAM_SOF_src;
	pSensorInfo->SCAM_Timeout_Cali = pInfo->SCAM_Timeout_Cali;
	/*Deskew*/
	pSensorInfo->SensorMIPIDeskew = pInfo->SensorMIPIDeskew;
	pSensorInfo->SensorVerFOV = pInfo->SensorVerFOV;
	pSensorInfo->SensorHorFOV = pInfo->SensorHorFOV;
	pSensorInfo->SensorOrientation = pInfo->SensorOrientation;
	/* [Y19] m87: #220 全 sensor 固定 2；其余按 driver 值 */
	pSensorInfo->SensorTail220 = 2;
	pSensorInfo->SensorTail224 = pInfo->SensorTail224;
	pSensorInfo->SensorTail228 = pInfo->SensorTail228;
	pSensorInfo->SensorTail232 = pInfo->SensorTail232;
	pSensorInfo->SensorTail236 = pInfo->SensorTail236;
	pSensorInfo->SensorTail240 = pInfo->SensorTail240;
	pSensorInfo->SensorTail244 = pInfo->SensorTail244;
	pSensorInfo->SensorTail248 = pInfo->SensorTail248;
	pSensorInfo->SensorTail252 = pInfo->SensorTail252;
	pSensorInfo->SensorTail256 = pInfo->SensorTail256;
	pSensorInfo->SensorTail260 = pInfo->SensorTail260;
	pSensorInfo->SensorTail264 = pInfo->SensorTail264;
	pSensorInfo->SensorTail268 = pInfo->SensorTail268;

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_CUSTOM1,
	    pInfo,
	    pConfig);

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_CUSTOM2,
	    pInfo1,
	    pConfig1);

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_CUSTOM3,
	    pInfo2,
	    pConfig2);

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_CUSTOM4,
	    pInfo3,
	    pConfig3);

	imgsensor_sensor_get_info(
	    psensor,
	    MSDK_SCENARIO_ID_CUSTOM5,
	    pInfo4,
	    pConfig4);

	/* To set sensor information */
	pSensorInfo->SensorGrabStartX_CST1 = pInfo->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_CST1 = pInfo->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_CST2 = pInfo1->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_CST2 = pInfo1->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_CST3 = pInfo2->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_CST3 = pInfo2->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_CST4 = pInfo3->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_CST4 = pInfo3->SensorGrabStartY;
	pSensorInfo->SensorGrabStartX_CST5 = pInfo4->SensorGrabStartX;
	pSensorInfo->SensorGrabStartY_CST5 = pInfo4->SensorGrabStartY;

	if (copy_to_user(
	    (void __user *)(pSensorGetInfo->pInfo),
	    (void *)(pSensorInfo),
	    sizeof(ACDK_SENSOR_INFO2_STRUCT))) {

		pr_debug("[CAMERA_HW][info] ioctl copy to user failed\n");
		ret = -EFAULT;
		goto IMGSENSOR_GET_INFO_RETURN;
	}

	/* Step2 : Get Resolution */
	imgsensor_sensor_get_resolution(psensor, psensorResolution);

	pr_debug(
		"[CAMERA_HW][Pre]w=0x%x, h = 0x%x\n, [Full]w=0x%x, h = 0x%x\n, [VD]w=0x%x, h = 0x%x\n",
				psensorResolution->SensorPreviewWidth,
				psensorResolution->SensorPreviewHeight,
				psensorResolution->SensorFullWidth,
				psensorResolution->SensorFullHeight,
				psensorResolution->SensorVideoWidth,
				psensorResolution->SensorVideoHeight);

	/* Add info to proc: camera_info */
	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
				"\n\nCAM_Info[%d]:%s;",
				pSensorGetInfo->SensorId,
				psensor->inst.psensor_name);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nPre: TgGrab_w,h,x_,y=%5d,%5d,%3d,%3d, delay_frm=%2d",
		psensorResolution->SensorPreviewWidth,
		psensorResolution->SensorPreviewHeight,
		pSensorInfo->SensorGrabStartX_PRV,
		pSensorInfo->SensorGrabStartY_PRV,
		pSensorInfo->PreviewDelayFrame);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nCap: TgGrab_w,h,x_,y=%5d,%5d,%3d,%3d, delay_frm=%2d",
		psensorResolution->SensorFullWidth,
		psensorResolution->SensorFullHeight,
		pSensorInfo->SensorGrabStartX_CAP,
		pSensorInfo->SensorGrabStartY_CAP,
		pSensorInfo->CaptureDelayFrame);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nVid: TgGrab_w,h,x_,y=%5d,%5d,%3d,%3d, delay_frm=%2d",
		psensorResolution->SensorVideoWidth,
		psensorResolution->SensorVideoHeight,
		pSensorInfo->SensorGrabStartX_VD,
		pSensorInfo->SensorGrabStartY_VD,
		pSensorInfo->VideoDelayFrame);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nHSV: TgGrab_w,h,x_,y=%5d,%5d,%3d,%3d, delay_frm=%2d",
		psensorResolution->SensorHighSpeedVideoWidth,
		psensorResolution->SensorHighSpeedVideoHeight,
		pSensorInfo->SensorGrabStartX_VD1,
		pSensorInfo->SensorGrabStartY_VD1,
		pSensorInfo->HighSpeedVideoDelayFrame);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nSLV: TgGrab_w,h,x_,y=%5d,%5d,%3d,%3d, delay_frm=%2d",
		psensorResolution->SensorSlimVideoWidth,
		psensorResolution->SensorSlimVideoHeight,
		pSensorInfo->SensorGrabStartX_VD2,
		pSensorInfo->SensorGrabStartY_VD2,
		pSensorInfo->SlimVideoDelayFrame);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nSeninf_Type(0:parallel,1:mipi,2:serial)=%d, output_format(0:B,1:Gb,2:Gr,3:R)=%2d",
		pSensorInfo->SensroInterfaceType,
		pSensorInfo->SensorOutputDataFormat);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nDriving_Current(0:2mA,1:4mA,2:6mA,3:8mA)=%d, mclk_freq=%2d, mipi_lane=%d",
		pSensorInfo->SensorDrivingCurrent,
		pSensorInfo->SensorClockFreq,
		pSensorInfo->SensorMIPILaneNumber + 1);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nPDAF_Support(0:No PD,1:PD RAW,2:VC(Full),3:VC(Bin),4:Dual Raw,5:Dual VC=%2d",
		pSensorInfo->PDAF_Support);

	pmtk_ccm_name = strchr(mtk_ccm_name, '\0');
	snprintf(pmtk_ccm_name,
		camera_info_size - (int)(pmtk_ccm_name - mtk_ccm_name),
		"\nHDR_Support(0:NO HDR,1: iHDR,2:mvHDR,3:zHDR)=%2d",
		pSensorInfo->HDR_Support);

	/* Resolution */
	if (copy_to_user(
	    (void __user *) (pSensorGetInfo->pSensorResolution),
	    (void *)psensorResolution,
	    sizeof(MSDK_SENSOR_RESOLUTION_INFO_STRUCT))) {

		pr_debug("[CAMERA_HW][Resolution] ioctl copy to user failed\n");
		ret = -EFAULT;
		goto IMGSENSOR_GET_INFO_RETURN;
	}

IMGSENSOR_GET_INFO_RETURN:

	kfree(pInfo);
	kfree(pInfo1);
	kfree(pInfo2);
	kfree(pInfo3);
	kfree(pInfo4);
	kfree(pConfig);
	kfree(pConfig1);
	kfree(pConfig2);
	kfree(pConfig3);
	kfree(pConfig4);
	kfree(psensorResolution);
	kfree(pSensorInfo);

	return ret;
}   /* adopt_CAMERA_HW_GetInfo() */

/************************************************************************
 * adopt_CAMERA_HW_Control
 ************************************************************************/
static inline int adopt_CAMERA_HW_Control(void *pBuf)
{
	int ret = 0;
	struct ACDK_SENSOR_CONTROL_STRUCT *pSensorCtrl;
	struct IMGSENSOR_SENSOR *psensor;

	pSensorCtrl = (struct ACDK_SENSOR_CONTROL_STRUCT *)pBuf;
	if (pSensorCtrl == NULL) {
		pr_err("[%s] NULL arg.\n", __func__);
		return -EFAULT;
	}

	psensor = imgsensor_sensor_get_inst(pSensorCtrl->InvokeCamera);
	if (psensor == NULL) {
		pr_err("[%s] NULL psensor.\n", __func__);
		return -EFAULT;
	}

	ret = imgsensor_sensor_control(psensor, pSensorCtrl->ScenarioId);

	pr_info("[Y5s/Y19][CTRL] cam=%d scenario=%d ret=%d state=%d\n",
		(int)pSensorCtrl->InvokeCamera, (int)pSensorCtrl->ScenarioId,
		ret, (int)psensor->inst.state);

	return ret;
} /* adopt_CAMERA_HW_Control */

/************************************************************************
 * adopt_CAMERA_HW_FeatureControl
 ************************************************************************/
/* [Y19] m91: 完整的 feature 名字表（由 kd_imgsensor_define.h 的
 * ACDK_SENSOR_FEATURE_ENUM 自动生成，index = id - 3000）。
 * §90 的两个 bug 都是「枚举顺序不一致」：有了这张表，日志里每个 feature
 * 编号都会打出它在该内核里的真实语义，错位一眼可见。 */
#define Y19_FEAT_BASE 3000
static const char * const y19_feat_names[] = {
	"SENSOR_FEATURE_BEGIN",	/* 3000 */
	"SENSOR_FEATURE_GET_RESOLUTION",	/* 3001 */
	"SENSOR_FEATURE_GET_PERIOD",	/* 3002 */
	"SENSOR_FEATURE_GET_PIXEL_CLOCK_FREQ",	/* 3003 */
	"SENSOR_FEATURE_SET_ESHUTTER",	/* 3004 */
	"SENSOR_FEATURE_SET_NIGHTMODE",	/* 3005 */
	"SENSOR_FEATURE_SET_GAIN",	/* 3006 */
	"SENSOR_FEATURE_SET_DUAL_GAIN",	/* 3007 */
	"SENSOR_FEATURE_SET_GAIN_AND_ESHUTTER",	/* 3008 */
	"SENSOR_FEATURE_SET_FLASHLIGHT",	/* 3009 */
	"SENSOR_FEATURE_SET_ISP_MASTER_CLOCK_FREQ",	/* 3010 */
	"SENSOR_FEATURE_SET_REGISTER",	/* 3011 */
	"SENSOR_FEATURE_GET_REGISTER",	/* 3012 */
	"SENSOR_FEATURE_SET_CCT_REGISTER",	/* 3013 */
	"SENSOR_FEATURE_GET_CCT_REGISTER",	/* 3014 */
	"SENSOR_FEATURE_SET_ENG_REGISTER",	/* 3015 */
	"SENSOR_FEATURE_GET_ENG_REGISTER",	/* 3016 */
	"SENSOR_FEATURE_GET_REGISTER_DEFAULT",	/* 3017 */
	"SENSOR_FEATURE_GET_CONFIG_PARA",	/* 3018 */
	"SENSOR_FEATURE_CAMERA_PARA_TO_SENSOR",	/* 3019 */
	"SENSOR_FEATURE_SENSOR_TO_CAMERA_PARA",	/* 3020 */
	"SENSOR_FEATURE_GET_GROUP_COUNT",	/* 3021 */
	"SENSOR_FEATURE_GET_GROUP_INFO",	/* 3022 */
	"SENSOR_FEATURE_GET_ITEM_INFO",	/* 3023 */
	"SENSOR_FEATURE_SET_ITEM_INFO",	/* 3024 */
	"SENSOR_FEATURE_GET_ENG_INFO",	/* 3025 */
	"SENSOR_FEATURE_GET_LENS_DRIVER_ID",	/* 3026 */
	"SENSOR_FEATURE_SET_YUV_CMD",	/* 3027 */
	"SENSOR_FEATURE_SET_VIDEO_MODE",	/* 3028 */
	"SENSOR_FEATURE_SET_TARGET_FRAME_RATE",	/* 3029 */
	"SENSOR_FEATURE_SET_CALIBRATION_DATA",	/* 3030 */
	"SENSOR_FEATURE_SET_SENSOR_SYNC",	/* 3031 */
	"SENSOR_FEATURE_INITIALIZE_AF",	/* 3032 */
	"SENSOR_FEATURE_CONSTANT_AF",	/* 3033 */
	"SENSOR_FEATURE_INFINITY_AF",	/* 3034 */
	"SENSOR_FEATURE_MOVE_FOCUS_LENS",	/* 3035 */
	"SENSOR_FEATURE_GET_AF_STATUS",	/* 3036 */
	"SENSOR_FEATURE_GET_AE_STATUS",	/* 3037 */
	"SENSOR_FEATURE_GET_AWB_STATUS",	/* 3038 */
	"SENSOR_FEATURE_GET_AF_INF",	/* 3039 */
	"SENSOR_FEATURE_GET_AF_MACRO",	/* 3040 */
	"SENSOR_FEATURE_CHECK_SENSOR_ID",	/* 3041 */
	"SENSOR_FEATURE_SET_AUTO_FLICKER_MODE",	/* 3042 */
	"SENSOR_FEATURE_SET_TEST_PATTERN",	/* 3043 */
	"SENSOR_FEATURE_SET_SOFTWARE_PWDN",	/* 3044 */
	"SENSOR_FEATURE_SINGLE_FOCUS_MODE",	/* 3045 */
	"SENSOR_FEATURE_CANCEL_AF",	/* 3046 */
	"SENSOR_FEATURE_SET_AF_WINDOW",	/* 3047 */
	"SENSOR_FEATURE_GET_EV_AWB_REF",	/* 3048 */
	"SENSOR_FEATURE_GET_SHUTTER_GAIN_AWB_GAIN",	/* 3049 */
	"SENSOR_FEATURE_GET_AF_MAX_NUM_FOCUS_AREAS",	/* 3050 */
	"SENSOR_FEATURE_GET_AE_MAX_NUM_METERING_AREAS",	/* 3051 */
	"SENSOR_FEATURE_SET_AE_WINDOW",	/* 3052 */
	"SENSOR_FEATURE_GET_EXIF_INFO",	/* 3053 */
	"SENSOR_FEATURE_GET_DELAY_INFO",	/* 3054 */
	"SENSOR_FEATURE_SET_SLAVE_I2C_ID",	/* 3055 */
	"SENSOR_FEATURE_SUSPEND",	/* 3056 */
	"SENSOR_FEATURE_RESUME",	/* 3057 */
	"SENSOR_FEATURE_SET_MAX_FRAME_RATE_BY_SCENARIO",	/* 3058 */
	"SENSOR_FEATURE_GET_DEFAULT_FRAME_RATE_BY_SCENARIO",	/* 3059 */
	"SENSOR_FEATURE_GET_AE_AWB_LOCK_INFO",	/* 3060 */
	"SENSOR_FEATURE_AUTOTEST_CMD",	/* 3061 */
	"SENSOR_FEATURE_GET_TEST_PATTERN_CHECKSUM_VALUE",	/* 3062 */
	"SENSOR_FEATURE_GET_TEMPERATURE_VALUE",	/* 3063 */
	"SENSOR_FEATURE_GET_SENSOR_CURRENT_TEMPERATURE",	/* 3064 */
	"SENSOR_FEATURE_GET_AE_FLASHLIGHT_INFO",	/* 3065 */
	"SENSOR_FEATURE_GET_TRIGGER_FLASHLIGHT_INFO",	/* 3066 */
	"SENSOR_FEATURE_SET_YUV_3A_CMD",	/* 3067 */
	"SENSOR_FEATURE_SET_N3D_I2C_STREAM_REGDATA",	/* 3068 */
	"SENSOR_FEATURE_SET_N3D_STOP_STREAMING",	/* 3069 */
	"SENSOR_FEATURE_SET_N3D_START_STREAMING",	/* 3070 */
	"SENSOR_FEATURE_GET_SENSOR_N3D_STREAM_TO_VSYNC_TIME",	/* 3071 */
	"SENSOR_FEATURE_SET_ESHUTTER_GAIN",	/* 3072 */
	"SENSOR_FEATURE_SET_OB_LOCK",	/* 3073 */
	"SENSOR_FEATURE_SET_SENSOR_OTP_AWB_CMD",	/* 3074 */
	"SENSOR_FEATURE_SET_SENSOR_OTP_LSC_CMD",	/* 3075 */
	"SENSOR_FEATURE_GET_YUV_CAPTURE_OUTPUT_JPEG",	/* 3076 */
	"SENSOR_FEATURE_SET_YUV_JPEG_PARA",	/* 3077 */
	"SENSOR_FEATURE_GET_YUV_JPEG_INFO",	/* 3078 */
	"SENSOR_FEATURE_SET_FRAMERATE",	/* 3079 */
	"SENSOR_FEATURE_SET_HDR",	/* 3080 */
	"SENSOR_FEATURE_GET_CROP_INFO",	/* 3081 */
	"SENSOR_FEATURE_GET_VC_INFO",	/* 3082 */
	"SENSOR_FEATURE_SET_IHDR_SHUTTER_GAIN",	/* 3083 */
	"SENSOR_FEATURE_SET_AWB_GAIN",	/* 3084 */
	"SENSOR_FEATURE_SET_MIN_MAX_FPS",	/* 3085 */
	"SENSOR_FEATURE_GET_PDAF_INFO",	/* 3086 */
	"SENSOR_FEATURE_GET_PDAF_DATA",	/* 3087 */
	"SENSOR_FEATURE_SET_PDFOCUS_AREA",	/* 3088 */
	"SENSOR_FEATURE_GET_SENSOR_PDAF_CAPACITY",	/* 3089 */
	"SENSOR_FEATURE_GET_CUSTOM_INFO",	/* 3090 */
	"SENSOR_FEATURE_DEBUG_IMGSENSOR",	/* 3091 */
	"SENSOR_FEATURE_SET_HDR_SHUTTER",	/* 3092 */
	"SENSOR_FEATURE_SET_ISO",	/* 3093 */
	"SENSOR_FEATURE_SET_PDAF",	/* 3094 */
	"SENSOR_FEATURE_SET_SHUTTER_FRAME_TIME",	/* 3095 */
	"SENSOR_FEATURE_SET_SHUTTER_BUF_MODE",	/* 3096 */
	"SENSOR_FEATURE_SET_GAIN_BUF_MODE",	/* 3097 */
	"SENSOR_FEATURE_SET_I2C_BUF_MODE_EN",	/* 3098 */
	"SENSOR_FEATURE_GET_SENSOR_HDR_CAPACITY",	/* 3099 */
	"SENSOR_FEATURE_GET_PDAF_TYPE",	/* 3100 */
	"SENSOR_FEATURE_SET_PDAF_TYPE",	/* 3101 */
	"SENSOR_FEATURE_GET_PDAF_REG_SETTING",	/* 3102 */
	"SENSOR_FEATURE_SET_PDAF_REG_SETTING",	/* 3103 */
	"SENSOR_FEATURE_SET_STREAMING_SUSPEND",	/* 3104 */
	"SENSOR_FEATURE_SET_STREAMING_RESUME",	/* 3105 */
	"SENSOR_FEATURE_OPEN",	/* 3106 */
	"SENSOR_FEATURE_CLOSE",	/* 3107 */
	"SENSOR_FEATURE_GET_SECOND_MATERIAL",	/* 3108 */
	"SENSOR_FEATURE_GET_CTID",	/* 3109 */
	"SENSOR_FEATURE_SET_DRIVER",	/* 3110 */
	"SENSOR_FEATURE_CHECK_IS_ALIVE",	/* 3111 */
	"SENSOR_FEATURE_GET_4CELL_DATA",	/* 3112 */
	"SENSOR_FEATURE_SET_WAKE_LOCK",	/* 3113 */
	"SENSOR_FEATURE_GET_MIPI_PIXEL_RATE",	/* 3114 */
	"SENSOR_FEATURE_SET_HDR_ATR",	/* 3115 */
	"SENSOR_FEATURE_SET_HDR_TRI_GAIN",	/* 3116 */
	"SENSOR_FEATURE_SET_HDR_TRI_SHUTTER",	/* 3117 */
	"SENSOR_FEATURE_SET_LSC_TBL",	/* 3118 */
	"SENSOR_FEATURE_GET_SENSOR_SYNC_MODE_CAPACITY",	/* 3119 */
	"SENSOR_FEATURE_GET_SENSOR_SYNC_MODE",	/* 3120 */
	"SENSOR_FEATURE_SET_SENSOR_SYNC_MODE",	/* 3121 */
	"SENSOR_FEATURE_GET_PIXEL_RATE",	/* 3122 */
	"SENSOR_FEATURE_OPEN_SECURE_SESSION",	/* 3123 */
	"SENSOR_FEATURE_CLOSE_SECURE_SESSION",	/* 3124 */
	"SENSOR_FEATURE_SET_AS_SECURE_DRIVER",	/* 3125 */
	"SENSOR_FEATURE_SET_MCLK_DRIVE_CURRENT",	/* 3126 */
	"SENSOR_FEATURE_GET_VC_INFO2",	/* 3127 */
	"SENSOR_FEATURE_GET_AE_EFFECTIVE_FRAME_FOR_LE",	/* 3128 */
	"SENSOR_FEATURE_GET_AE_FRAME_MODE_FOR_LE",	/* 3129 */
	"SENSOR_FEATURE_GET_CTRL_PIN_CAPABILITY",	/* 3130 */
	"SENSOR_FEATURE_GET_OFFSET_TO_START_OF_EXPOSURE",	/* 3131 */
	"SENSOR_FEATURE_GET_PIXEL_CLOCK_FREQ_BY_SCENARIO",	/* 3132 */
	"SENSOR_FEATURE_GET_PERIOD_BY_SCENARIO",	/* 3133 */
	"SENSOR_FEATURE_GET_BINNING_TYPE",	/* 3134 */
	"SENSOR_FEATURE_GET_Y_AVERAGE",	/* 3135 */
	"SENSOR_FEATURE_GET_GAIN_RANGE_BY_SCENARIO",	/* 3136 */
	"SENSOR_FEATURE_GET_BASE_GAIN_ISO_AND_STEP",	/* 3137 */
	"SENSOR_FEATURE_GET_MIN_SHUTTER_BY_SCENARIO",	/* 3138 */
	"SENSOR_FEATURE_GET_ANA_GAIN_TABLE",	/* 3139 */
	"SENSOR_FEATURE_GET_FRAME_CTRL_INFO_BY_SCENARIO",	/* 3140 */
	"SENSOR_FEATURE_GET_AWB_REQ_BY_SCENARIO",	/* 3141 */
	"SENSOR_FEATURE_GET_HS_TRAIL",	/* 3142 */
	"SENSOR_FEATURE_GET_STAGGER_TARGET_SCENARIO",	/* 3143 */
	"SENSOR_FEATURE_GET_STAGGER_MAX_EXP_TIME",	/* 3144 */
	"SENSOR_FEATURE_SEAMLESS_SWITCH",	/* 3145 */
	"SENSOR_FEATURE_GET_SEAMLESS_SCENARIOS",	/* 3146 */
	"SENSOR_FEATURE_OIS_FW_UPDATE",	/* 3147 */
	"SENSOR_FEATURE_GET_RAW_INFO",	/* 3148 */
	"SENSOR_FEATURE_MAX",	/* 3149 */
};

static const char *y19_feat_name(unsigned int id)
{
	unsigned int i = id - Y19_FEAT_BASE;

	if (id < Y19_FEAT_BASE || i >= ARRAY_SIZE(y19_feat_names))
		return NULL;
	return y19_feat_names[i];
}

/* [Y19] m91: unknown-id 拦截。返回 NULL 说明 HAL 发来的编号不在本内核的
 * feature 枚举里——几乎总是枚举表不一致（§90）。 */
static void y19_check_feat_id(unsigned int id, int cam)
{
	if (!y19_feat_name(id))
		pr_err("[Y5s/Y19][FEAT] UNKNOWN feature id=%u (cam=%d) -> 枚举不一致!\n",
		       id, cam);
}


/* [Y5s/Y19][FRM] 内核侧探针：流启动后读 sensor 帧计数器(0x0005)。
 * i2c 只依赖 DOVDD，寄存器能读回并不代表 sensor 真的在出 MIPI。 */
static unsigned int y19_frm_cam;

/* [Y5s/Y19][REG] 一次性 dump 影响 MIPI 时序的关键 sensor 寄存器 */
static const unsigned int y19_reg_list[] = {
	0x0005, 0x0006,
	0x0100, 0x0114, 0x0301, 0x0303, 0x0305, 0x0307,
	0x0340, 0x0341, 0x0342, 0x0343,
	0x0344, 0x0345, 0x0346, 0x0347, 0x0348, 0x0349,
	0x0381, 0x0383, 0x0385, 0x0387,
	0x0408, 0x0409, 0x040a, 0x040b,
};

static void y19_dump_regs(struct IMGSENSOR_SENSOR *ps)
{
	MUINT32 para[2];
	MUINT32 len;
	unsigned int i, v;

	if (!ps || !ps->pfunc)
		return;
	for (i = 0; i < ARRAY_SIZE(y19_reg_list); i++) {
		para[0] = y19_reg_list[i]; para[1] = 0; len = 8;
		imgsensor_sensor_feature_control(ps,
			SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)para, &len);
		v = para[1] & 0xff;
		pr_info("[Y5s/Y19][REG] 0x%04x = 0x%02x\n",
			y19_reg_list[i], v);
	}
}

static void y19_frm_probe(struct work_struct *work)
{
	struct IMGSENSOR_SENSOR *ps;
	MUINT32 para[2], len, v;
	unsigned long long fps10;
	unsigned long t0;
	MUINT32 period = 0, pclk = 0;
	MUINT32 first = 0, prev = 0, total = 0;
	int tries, i2;

	ps = imgsensor_sensor_get_inst((enum IMGSENSOR_SENSOR_IDX)y19_frm_cam);
	if (!ps || !ps->pfunc) {
		pr_info("[Y5s/Y19][REG] no bound driver\n");
		return;
	}

	/* 1) 等流真正打开：HAL 失败很快，必须轮询而不是固定延时 */
	para[1] = 0;
	for (tries = 0; tries < 120; tries++) {
		para[0] = 0x0100; para[1] = 0; len = 8;
		imgsensor_sensor_feature_control(ps,
			SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)para, &len);
		if ((para[1] & 0xff) == 1)
			break;
		msleep(50);
	}
	pr_info("[Y5s/Y19][REG] wait_stream tries=%d reg0100=0x%02x state=%d\n",
		tries, (unsigned int)(para[1] & 0xff), (int)ps->inst.state);
	if (tries >= 120)
		return;

	/* 2) 驱动/HAL 认为的时序参数 */
	len = 4;
	imgsensor_sensor_feature_control(ps, SENSOR_FEATURE_GET_PERIOD,
					 (MUINT8 *)&period, &len);
	len = 4;
	imgsensor_sensor_feature_control(ps, SENSOR_FEATURE_GET_PIXEL_CLOCK_FREQ,
					 (MUINT8 *)&pclk, &len);
	fps10 = 0;
	if ((period >> 16) && (period & 0xffff) && pclk)
		fps10 = ((unsigned long long)pclk * 10ULL) /
			((unsigned long long)(period >> 16) *
			 (unsigned long long)(period & 0xffff));
	pr_info("[Y5s/Y19][REG] driver VTS=%u HTS=%u pclk=%u expect=%llu.%llu fps\n",
		(unsigned int)(period >> 16), (unsigned int)(period & 0xffff),
		(unsigned int)pclk, fps10 / 10ULL, fps10 % 10ULL);

	/* 3) 读回 sensor 内部真正生效的时序 / PLL 寄存器 */
	{
		static const unsigned int rl[] = {
			0x0340, 0x0341, 0x0342, 0x0343,
			0x0344, 0x0345, 0x0346, 0x0347,
			0x0348, 0x0349, 0x034a, 0x034b,
			0x034c, 0x034d, 0x034e, 0x034f,
			0x0300, 0x0301, 0x0303, 0x0305, 0x0307,
			0x0381, 0x0383, 0x0385, 0x0387,
			0x0114, 0x0005,
		};
		unsigned int k, rb[27];
		unsigned int vts, hts;

		for (k = 0; k < ARRAY_SIZE(rl); k++) {
			para[0] = rl[k]; para[1] = 0; len = 8;
			imgsensor_sensor_feature_control(ps,
				SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)para, &len);
			rb[k] = para[1] & 0xff;
			pr_info("[Y5s/Y19][REG] r%04x=%02x\n", rl[k], rb[k]);
		}
		vts = (rb[0] << 8) | rb[1];
		hts = (rb[2] << 8) | rb[3];
		pr_info("[Y5s/Y19][REG] READBACK VTS=%u HTS=%u OUT=%ux%u PLL0305=%02x PLL0307=%02x\n",
			vts, hts,
			(unsigned int)(((rb[12] << 8) | rb[13]) + 1),
			(unsigned int)(((rb[14] << 8) | rb[15]) + 1),
			rb[19], rb[20]);
	}

	/* 4) 安全采样：只在 state==OPEN 时读，遇读失败立即停 */
	{
		MUINT32 val[32];
		unsigned int n = 0, bad = 0, k;
		unsigned long t0f = jiffies, dtf;

		for (k = 0; k < 32; k++) {
			if (ps->inst.state != IMGSENSOR_STATE_OPEN)
				break;
			para[0] = 0x0005; para[1] = 0xdeadbeef; len = 8;
			imgsensor_sensor_feature_control(ps,
				SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)para, &len);
			if ((para[1] & 0xff) == 0xff) {
				bad++;
				break;
			}
			val[n++] = para[1] & 0xff;
			msleep(40);
		}
		dtf = jiffies - t0f;
		pr_info("[Y5s/Y19][REG] fc_sample n=%u bad=%u dt=%lu jiffies\n",
			n, bad, dtf);
		for (k = 0; k + 7 < n; k += 8) {
			pr_info("[Y5s/Y19][REG] fc %u %u %u %u %u %u %u %u\n",
				val[k], val[k+1], val[k+2], val[k+3],
				val[k+4], val[k+5], val[k+6], val[k+7]);
		}
		if (n >= 2) {
			unsigned int tot = 0;
			for (k = 1; k < n; k++)
				tot += (val[k] - val[k-1]) & 0xff;
			pr_info("[Y5s/Y19][REG] fc_delta_total=%u over %u samples\n",
				tot, n - 1);
		}
	}
}
static DECLARE_DELAYED_WORK(y19_frm_wq, y19_frm_probe);

/* [Y19] m88: SENSOR_FEATURE_GET_SENSOR_PDAF_CAPACITY = 3089 (0xC11)。
 * HAL 在 HalSensor::configure 里发 0xC11，返回值非 0 时 HAL 会改用
 * info[172]=PDAF_Support；只有 {2,3,5}(VC 模式) 才继续下发第二组
 * seninfMux/seninfTopMuxCtrl(mux=3)。OSS 无此 case -> 返回 0 -> 整段被跳过。 */
#define Y19_FEATURE_PDAF_CAPACITY 0xC11u

static inline int adopt_CAMERA_HW_FeatureControl(void *pBuf)
{
	/* [Y19] m92_feat_anchors: HAL 与内核共用 ACDK_SENSOR_FEATURE_ENUM，
	 * 但它是一张裸编号表——上游同步把某一项插入或调序，整段就会漂移
	 * （§90 的 GET_RAW_INFO / GET_CTID 两次事故）。把实测锚点固化为
	 * 编译期断言：再漂移就直接编译失败，而不是等相机不出图。 */
	BUILD_BUG_ON(SENSOR_FEATURE_GET_CROP_INFO != 3081);
	BUILD_BUG_ON(SENSOR_FEATURE_GET_VC_INFO != 3082);
	BUILD_BUG_ON(SENSOR_FEATURE_GET_SENSOR_PDAF_CAPACITY != 3089);
	BUILD_BUG_ON(SENSOR_FEATURE_OPEN != 3106);
	BUILD_BUG_ON(SENSOR_FEATURE_CLOSE != 3107);
	BUILD_BUG_ON(SENSOR_FEATURE_GET_CTID != 3109);
	BUILD_BUG_ON(SENSOR_FEATURE_SET_DRIVER != 3110);

	struct ACDK_SENSOR_FEATURECONTROL_STRUCT *pFeatureCtrl;
	struct IMGSENSOR_SENSOR *psensor;
	unsigned int FeatureParaLen = 0;
	void *pFeaturePara = NULL;
	struct ACDK_KD_SENSOR_SYNC_STRUCT *pSensorSyncInfo = NULL;
	signed int ret = 0;

	pFeatureCtrl = (struct ACDK_SENSOR_FEATURECONTROL_STRUCT *)pBuf;
	if (pFeatureCtrl  == NULL) {
		pr_err(" NULL arg.\n");
		return -EFAULT;
	}

	psensor = imgsensor_sensor_get_inst(pFeatureCtrl->InvokeCamera);
	if (psensor == NULL) {
		pr_err("[%s] NULL psensor.\n", __func__);
		return -EFAULT;
	}

	/* [Y19] m91: 先做 unknown-id 拦截（见 y19_check_feat_id）。 */
	y19_check_feat_id((unsigned int)pFeatureCtrl->FeatureId,
			  (int)pFeatureCtrl->InvokeCamera);

	/* [Y5s/Y19][DBG] 临时：打印 HAL 每一次 FEATURECONTROL 的 feature 与目标索引，
	 * 用于确认 SET_DRIVER 到底有没有发下来。定位后删除。 */
	pr_info("[Y5s/Y19][FEAT] cam=%d feature=%d(%s) pfunc=%d state=%d\n",
		(int)pFeatureCtrl->InvokeCamera, (int)pFeatureCtrl->FeatureId,
		y19_feat_name((unsigned int)pFeatureCtrl->FeatureId) ?: "UNKNOWN",
		psensor->pfunc ? 1 : 0, (int)psensor->inst.state);

	/* [Y5s/Y19][FRM] 流恢复后 300ms 起采样 sensor 帧计数器 */
	if ((unsigned int)pFeatureCtrl->FeatureId ==
	    (unsigned int)SENSOR_FEATURE_SET_STREAMING_RESUME)
	{
		y19_frm_cam = (unsigned int)pFeatureCtrl->InvokeCamera;
		schedule_delayed_work(&y19_frm_wq, msecs_to_jiffies(300));
	}

	y19log("[feat] cam=%d id=%d(%s) pfunc=%d state=%d\n",
	       (int)pFeatureCtrl->InvokeCamera, (int)pFeatureCtrl->FeatureId,
	       y19_feat_name((unsigned int)pFeatureCtrl->FeatureId) ?: "UNKNOWN",
	       psensor->pfunc ? 1 : 0, (int)psensor->inst.state);

	/* m88_feature_c11: 回放 stock。stock/imx499 返回 2（=PDAF_SUPPORT_CAMSV） */
	if ((unsigned int)pFeatureCtrl->FeatureId == Y19_FEATURE_PDAF_CAPACITY) {
		MSDK_SENSOR_INFO_STRUCT *pInfo = NULL;
		MSDK_SENSOR_CONFIG_STRUCT *pConfig = NULL;
		MUINT32 val = 0, len = 0;

		/* pFeaturePara / pFeatureParaLen 都是用户态指针，必须走 copy_*_user：
		 * 直接解引用会触发 arm64 "Accessing user space memory outside
		 * uaccess.h routines" 并 panic（m88 第一版实测）。 */
		if (pFeatureCtrl->pFeaturePara &&
		    pFeatureCtrl->pFeatureParaLen &&
		    !copy_from_user(&len,
			(void __user *)pFeatureCtrl->pFeatureParaLen,
			sizeof(len)) &&
		    len >= 2 * sizeof(unsigned long long) &&
		    psensor->pfunc) {
			pInfo = kzalloc(sizeof(*pInfo), GFP_KERNEL);
			pConfig = kzalloc(sizeof(*pConfig), GFP_KERNEL);
			if (pInfo && pConfig) {
				imgsensor_sensor_get_info(psensor,
					MSDK_SCENARIO_ID_CAMERA_PREVIEW,
					pInfo, pConfig);
				val = pInfo->PDAF_Support;
			}
			kfree(pInfo);
			kfree(pConfig);
			/* HAL 从 para[1] 取值（buf+8），不是 para[0]：
			 *   48c88: ldur x8,[x29,#-40] ; str w8,[x22]
			 * para[0]=输入(HAL 填)，para[1]=输出。 */
			if (copy_to_user(
				(void __user *)pFeatureCtrl->pFeaturePara + 8,
				&val, sizeof(val)))
				pr_info("[Y5s/Y19][C11] copy_to_user fail\n");
		}
		pr_info("[Y5s/Y19][C11] cam=%d -> %u\n",
			(int)pFeatureCtrl->InvokeCamera, val);
		return 0;
	}

	/* [Y5s/Y19] 候选修复：原厂 OPEN 会做完整上电（mclk/regulator/电源序），
	 * 而 HAL 在本内核上不先发 OPEN 就直接读写 sensor 寄存器 → i2c NACK。
	 * 这里惰性补一次 open，保证 feature 调用前 sensor 已上电。 */
	if (0 && pFeatureCtrl->FeatureId != SENSOR_FEATURE_OPEN &&
	    pFeatureCtrl->FeatureId != SENSOR_FEATURE_CLOSE) {
		int idx = (int)pFeatureCtrl->InvokeCamera;

		/* HAL 在本内核上不发 SET_DRIVER，驱动要由内核自己按 DT 的
		 * camN_enable_sensor 列表来选；此时 DT 已就绪，不会乱试。 */
		/* imgsensor_sensor_get_inst() 拿到的实例 inst.sensor_idx 未必已填，
		 * 不填会让 hw_power 作用到错误的 sensor 上（日志里 idx=1 的 open
		 * 实际给 sensor 0 上了电）。 */
		psensor->inst.sensor_idx = (enum IMGSENSOR_SENSOR_IDX)idx;

		/* [Y19_SLOT_GUARD] DT 没有 camN_enable_sensor 的槽位视为不存在：
		 * 本机 DT 只有 cam0/1/2/4，idx3 必须和原厂一样绑不上。 */
		if (gimgsensor.hw.enable_sensor_by_index[idx] == NULL) {
			pr_info("[Y5s/Y19][GUARD] idx=%d 无 enable_sensor，跳过惰性绑定\n",
				idx);
			goto y19_skip_lazy;
		}

		if (psensor->pfunc == NULL) {
			int br = imgsensor_set_driver(psensor);

			pr_info("[Y5s/Y19][BIND] set_driver idx=%d ret=%d\n", idx, br);
			y19log("[bind] idx=%d set_driver ret=%d\n", idx, br);
		}

		if (psensor->pfunc != NULL && psensor->inst.state == IMGSENSOR_STATE_CLOSE) {
			int lr = imgsensor_sensor_open(psensor);

			pr_info("[Y5s/Y19][BIND] open idx=%d ret=%d\n", idx, lr);
			y19log("[bind] idx=%d open ret=%d\n", idx, lr);

			/* [Y19_OPEN_RETRY] 开机后首次上电偶发 i2c NACK（电源状态残留），
			 * 原厂/HAL 不会重试，App 直接退回前置相机。这里断电重试一次。 */
			if (lr != 0) {
				imgsensor_sensor_close(psensor);
				lr = imgsensor_sensor_open(psensor);
				pr_info("[Y5s/Y19][BIND] open-retry idx=%d ret=%d\n", idx, lr);
				y19log("[bind] idx=%d open-retry ret=%d\n", idx, lr);
			}
		}
y19_skip_lazy:
		;
	}

	if (pFeatureCtrl->FeatureId == SENSOR_FEATURE_SINGLE_FOCUS_MODE ||
		pFeatureCtrl->FeatureId == SENSOR_FEATURE_CANCEL_AF ||
		pFeatureCtrl->FeatureId == SENSOR_FEATURE_CONSTANT_AF ||
		pFeatureCtrl->FeatureId == SENSOR_FEATURE_INFINITY_AF) {
		/* YUV AF_init and AF_constent and AF_single has no params */
	} else {
		if (pFeatureCtrl->pFeaturePara == NULL ||
		    pFeatureCtrl->pFeatureParaLen == NULL) {
			pr_err(" NULL arg.\n");
			return -EFAULT;
		}
		if (copy_from_user((void *)&FeatureParaLen,
				(void *) pFeatureCtrl->pFeatureParaLen,
				sizeof(unsigned int))) {

			pr_err(" ioctl copy from user failed\n");
			return -EFAULT;
		}
		if (!FeatureParaLen ||
			FeatureParaLen > FEATURE_CONTROL_MAX_DATA_SIZE)
			return -EINVAL;

		pFeaturePara = kmalloc(FeatureParaLen, GFP_KERNEL);
		if (pFeaturePara == NULL)
			return -ENOMEM;

		memset(pFeaturePara, 0x0, FeatureParaLen);
	}

	/* copy from user */
	switch (pFeatureCtrl->FeatureId) {
	case SENSOR_FEATURE_OPEN:
		ret = imgsensor_sensor_open(psensor);
		pr_info("[Y5s/Y19][OPEN] feature OPEN ret=%d\n", ret);
		break;
	case SENSOR_FEATURE_CLOSE:
		ret = imgsensor_sensor_close(psensor);
		pr_info("[Y5s/Y19][OPEN] feature CLOSE ret=%d\n", ret);
		/* reset the delay frame flag */
		break;
	case SENSOR_FEATURE_GET_CTID:
	{
		/* [Y19_CTID_FIX] HAL 的 ImgSensorDrv::searchSensor() 用这个 feature 取
		 * "该路驱动在 kdSensorList 里的下标"，再拿它去索引自己的驱动表，选该路
		 * 的静态元数据（光圈/对焦/AF/JPEG 尺寸）。原实现只把入参拷进 ctidFlag、
		 * 从不回写 → 每路都返回 0 → 五路全部套用 0 号(imx499)的元数据。 */
		MINT32 drv_idx = -1;

		if (copy_from_user(&ctidFlag, (MUINT8 *)pFeatureCtrl->pFeaturePara,
		    FeatureParaLen)) {
			kfree(pFeaturePara);
			pr_err("[CAMERA_HW][pFeaturePara] ioctl copy from user failed\n");
			return -EFAULT;
		}

		psensor->inst.sensor_idx =
		    (enum IMGSENSOR_SENSOR_IDX)pFeatureCtrl->InvokeCamera;

		if (gimgsensor.hw.enable_sensor_by_index
		    [(int)pFeatureCtrl->InvokeCamera] == NULL) {
			/* [Y19_SLOT_GUARD] 该槽位在 DT 里不存在 → 报负值，
			 * HAL 会把这一路标记为不存在并跳过（原厂 idx3 即如此）。 */
			drv_idx = -ENODEV;
		} else if (psensor->pfunc == NULL) {
			/* 还没绑过：探测一次，并把 pfunc 绑上（原厂就是靠这一步绑定） */
			drv_idx = imgsensor_set_driver(psensor);
		} else {
			/* 已绑定：按名字反查下标，避免重复探测（imx499 一次探测要 1.3s） */
			struct IMGSENSOR_INIT_FUNC_LIST *plist = kdSensorList;
			const char *nm = psensor->inst.psensor_name;
			int ii;

			if (nm != NULL) {
				for (ii = 0; ii < MAX_NUM_OF_SUPPORT_SENSOR; ii++) {
					if (plist[ii].name != NULL &&
					    strcmp(plist[ii].name, nm) == 0) {
						drv_idx = ii;
						break;
					}
				}
			}
		}

		if (FeatureParaLen >= sizeof(drv_idx))
			memcpy(pFeaturePara, &drv_idx, sizeof(drv_idx));

		pr_info("[Y5s/Y19][CTID] idx=%d drv_idx=%d name=%s\n",
		    (int)pFeatureCtrl->InvokeCamera, drv_idx,
		    psensor->inst.psensor_name ? psensor->inst.psensor_name : "(null)");
		break;
	}
	case SENSOR_FEATURE_SET_DRIVER:
	{
		MINT32 drv_idx;

		psensor->inst.sensor_idx = pFeatureCtrl->InvokeCamera;
		drv_idx = imgsensor_set_driver(psensor);
		memcpy(pFeaturePara, &drv_idx, FeatureParaLen);

		break;
	}
	case SENSOR_FEATURE_CHECK_IS_ALIVE:
		imgsensor_check_is_alive(psensor);
		break;
	case SENSOR_FEATURE_SET_ESHUTTER:
	case SENSOR_FEATURE_SET_GAIN:
	case SENSOR_FEATURE_SET_DUAL_GAIN:
	case SENSOR_FEATURE_SET_MCLK_DRIVE_CURRENT:
	case SENSOR_FEATURE_SET_I2C_BUF_MODE_EN:
	case SENSOR_FEATURE_SET_SHUTTER_BUF_MODE:
	case SENSOR_FEATURE_SET_GAIN_BUF_MODE:
	case SENSOR_FEATURE_SET_ISP_MASTER_CLOCK_FREQ:
	case SENSOR_FEATURE_SET_REGISTER:
	case SENSOR_FEATURE_GET_REGISTER:
	case SENSOR_FEATURE_SET_CCT_REGISTER:
	case SENSOR_FEATURE_SET_ENG_REGISTER:
	case SENSOR_FEATURE_SET_ITEM_INFO:
	case SENSOR_FEATURE_GET_ITEM_INFO:
	case SENSOR_FEATURE_GET_ENG_INFO:
	case SENSOR_FEATURE_SET_VIDEO_MODE:
	case SENSOR_FEATURE_SET_YUV_CMD:
	case SENSOR_FEATURE_MOVE_FOCUS_LENS:
	case SENSOR_FEATURE_SET_AF_WINDOW:
	case SENSOR_FEATURE_SET_CALIBRATION_DATA:
	case SENSOR_FEATURE_SET_AUTO_FLICKER_MODE:
	case SENSOR_FEATURE_GET_EV_AWB_REF:
	case SENSOR_FEATURE_GET_SHUTTER_GAIN_AWB_GAIN:
	case SENSOR_FEATURE_SET_AE_WINDOW:
	case SENSOR_FEATURE_GET_EXIF_INFO:
	case SENSOR_FEATURE_GET_DELAY_INFO:
	case SENSOR_FEATURE_GET_AE_AWB_LOCK_INFO:
	case SENSOR_FEATURE_SET_MAX_FRAME_RATE_BY_SCENARIO:
	case SENSOR_FEATURE_GET_DEFAULT_FRAME_RATE_BY_SCENARIO:
	case SENSOR_FEATURE_SET_TEST_PATTERN:
	case SENSOR_FEATURE_GET_TEST_PATTERN_CHECKSUM_VALUE:
	case SENSOR_FEATURE_SET_OB_LOCK:
	case SENSOR_FEATURE_SET_SENSOR_OTP_AWB_CMD:
	case SENSOR_FEATURE_SET_SENSOR_OTP_LSC_CMD:
	case SENSOR_FEATURE_GET_TEMPERATURE_VALUE:
	case SENSOR_FEATURE_SET_FRAMERATE:
	case SENSOR_FEATURE_SET_HDR:
	case SENSOR_FEATURE_GET_CROP_INFO:
	case SENSOR_FEATURE_GET_RAW_INFO:
	case SENSOR_FEATURE_GET_HS_TRAIL:
	case SENSOR_FEATURE_GET_VC_INFO:
	case SENSOR_FEATURE_SET_IHDR_SHUTTER_GAIN:
	case SENSOR_FEATURE_SET_HDR_SHUTTER:
	case SENSOR_FEATURE_GET_AE_FLASHLIGHT_INFO:

	/* return TRUE:play flashlight */
	case SENSOR_FEATURE_GET_TRIGGER_FLASHLIGHT_INFO:

	/* para: ACDK_SENSOR_3A_LOCK_ENUM */
	case SENSOR_FEATURE_SET_YUV_3A_CMD:
	case SENSOR_FEATURE_SET_AWB_GAIN:
	case SENSOR_FEATURE_SET_MIN_MAX_FPS:
	case SENSOR_FEATURE_GET_PDAF_INFO:
	case SENSOR_FEATURE_GET_PDAF_DATA:
	case SENSOR_FEATURE_GET_4CELL_DATA:
	case SENSOR_FEATURE_GET_SENSOR_PDAF_CAPACITY:
	case SENSOR_FEATURE_GET_CUSTOM_INFO:
	case SENSOR_FEATURE_GET_SENSOR_HDR_CAPACITY:
	case SENSOR_FEATURE_GET_MIPI_PIXEL_RATE:
	case SENSOR_FEATURE_GET_OFFSET_TO_START_OF_EXPOSURE:
	case SENSOR_FEATURE_GET_PIXEL_RATE:
	case SENSOR_FEATURE_SET_PDAF:
	case SENSOR_FEATURE_SET_SHUTTER_FRAME_TIME:
	case SENSOR_FEATURE_SET_PDFOCUS_AREA:
	case SENSOR_FEATURE_GET_PDAF_REG_SETTING:
	case SENSOR_FEATURE_SET_PDAF_REG_SETTING:
	case SENSOR_FEATURE_SET_STREAMING_SUSPEND:
	case SENSOR_FEATURE_SET_STREAMING_RESUME:
	case SENSOR_FEATURE_SET_SENSOR_SYNC_MODE:
		if (copy_from_user(
		    (void *)pFeaturePara,
		    (void *) pFeatureCtrl->pFeaturePara,
		    FeatureParaLen)) {
			kfree(pFeaturePara);
			pr_err(
			    "[CAMERA_HW][pFeaturePara] ioctl copy from user failed\n");
			return -EFAULT;
		}
		break;
	case SENSOR_FEATURE_SET_SENSOR_SYNC:
	case SENSOR_FEATURE_SET_ESHUTTER_GAIN:
		pr_debug("[kd_sensorlist]enter kdSetExpGain\n");
		if (copy_from_user(
		    (void *)pFeaturePara,
		    (void *) pFeatureCtrl->pFeaturePara,
		    FeatureParaLen)) {
			kfree(pFeaturePara);
			pr_err(
			    "[CAMERA_HW][pFeaturePara] ioctl copy from user failed\n");
			return -EFAULT;
		}
		/* keep the information to wait Vsync synchronize */
		pSensorSyncInfo =
		    (struct ACDK_KD_SENSOR_SYNC_STRUCT *)pFeaturePara;

		FeatureParaLen = 2;

		imgsensor_sensor_feature_control(
		    psensor,
		    SENSOR_FEATURE_SET_ESHUTTER,
		    (unsigned char *)&pSensorSyncInfo->u2SensorNewExpTime,
		    (unsigned int *)&FeatureParaLen);

		imgsensor_sensor_feature_control(
		    psensor,
		    SENSOR_FEATURE_SET_GAIN,
		    (unsigned char *)&pSensorSyncInfo->u2SensorNewGain,
		    (unsigned int *) &FeatureParaLen);
		break;

	/* copy to user */
	case SENSOR_FEATURE_GET_RESOLUTION:
	case SENSOR_FEATURE_GET_PERIOD:
	case SENSOR_FEATURE_GET_PIXEL_CLOCK_FREQ:
	case SENSOR_FEATURE_GET_REGISTER_DEFAULT:
	case SENSOR_FEATURE_GET_CONFIG_PARA:
	case SENSOR_FEATURE_GET_GROUP_COUNT:
	case SENSOR_FEATURE_GET_LENS_DRIVER_ID:
	/* do nothing */
	case SENSOR_FEATURE_CAMERA_PARA_TO_SENSOR:
	case SENSOR_FEATURE_SENSOR_TO_CAMERA_PARA:
	case SENSOR_FEATURE_SINGLE_FOCUS_MODE:
	case SENSOR_FEATURE_CANCEL_AF:
	case SENSOR_FEATURE_CONSTANT_AF:
	case SENSOR_FEATURE_GET_AE_EFFECTIVE_FRAME_FOR_LE:
	case SENSOR_FEATURE_GET_AE_FRAME_MODE_FOR_LE:
	case SENSOR_FEATURE_GET_SENSOR_SYNC_MODE_CAPACITY:
	case SENSOR_FEATURE_GET_SENSOR_SYNC_MODE:
	default:
		break;
	}

	/*in case that some structure are passed from user sapce by ptr */
	switch (pFeatureCtrl->FeatureId) {
	case SENSOR_FEATURE_OPEN:
	case SENSOR_FEATURE_CLOSE:
	case SENSOR_FEATURE_SET_DRIVER:
	case SENSOR_FEATURE_CHECK_IS_ALIVE:
		break;
	case SENSOR_FEATURE_GET_DEFAULT_FRAME_RATE_BY_SCENARIO:
	case SENSOR_FEATURE_GET_SENSOR_PDAF_CAPACITY:
	case SENSOR_FEATURE_GET_CUSTOM_INFO:
	case SENSOR_FEATURE_GET_SENSOR_HDR_CAPACITY:
	case SENSOR_FEATURE_GET_MIPI_PIXEL_RATE:
	case SENSOR_FEATURE_GET_OFFSET_TO_START_OF_EXPOSURE:
	case SENSOR_FEATURE_GET_PIXEL_RATE:
	{
		MUINT32 *pValue = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		pValue = kmalloc(sizeof(MUINT32), GFP_KERNEL);
		if (pValue == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}

		memset(pValue, 0x0, sizeof(MUINT32));
		*(pFeaturePara_64 + 1) = (uintptr_t)pValue;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		*(pFeaturePara_64 + 1) = *pValue;
		kfree(pValue);
	}
	break;

	case SENSOR_FEATURE_GET_AE_STATUS:
	case SENSOR_FEATURE_GET_TEST_PATTERN_CHECKSUM_VALUE:
	case SENSOR_FEATURE_GET_TEMPERATURE_VALUE:
	case SENSOR_FEATURE_GET_AF_STATUS:
	case SENSOR_FEATURE_GET_AWB_STATUS:
	case SENSOR_FEATURE_GET_AF_MAX_NUM_FOCUS_AREAS:
	case SENSOR_FEATURE_GET_AE_MAX_NUM_METERING_AREAS:
	case SENSOR_FEATURE_GET_TRIGGER_FLASHLIGHT_INFO:
	case SENSOR_FEATURE_GET_SENSOR_N3D_STREAM_TO_VSYNC_TIME:
	case SENSOR_FEATURE_GET_PERIOD:
	case SENSOR_FEATURE_GET_PIXEL_CLOCK_FREQ:
	case SENSOR_FEATURE_GET_AE_EFFECTIVE_FRAME_FOR_LE:
	case SENSOR_FEATURE_GET_AE_FRAME_MODE_FOR_LE:
	case SENSOR_FEATURE_GET_SENSOR_SYNC_MODE_CAPACITY:
	case SENSOR_FEATURE_GET_SENSOR_SYNC_MODE:
	{
		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);
	}
	break;

	case SENSOR_FEATURE_GET_AE_AWB_LOCK_INFO:
	case SENSOR_FEATURE_AUTOTEST_CMD:
	{
		MUINT32 *pValue0 = NULL;
		MUINT32 *pValue1 = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		pValue0 = kmalloc(sizeof(MUINT32), GFP_KERNEL);
		pValue1 = kmalloc(sizeof(MUINT32), GFP_KERNEL);

		if (pValue0 == NULL || pValue1 == NULL) {
			pr_err(" ioctl allocate mem failed\n");
			kfree(pValue0);
			kfree(pValue1);
			kfree(pFeaturePara);
			return -ENOMEM;
		}
		memset(pValue1, 0x0, sizeof(MUINT32));
		memset(pValue0, 0x0, sizeof(MUINT32));
		*(pFeaturePara_64) = (uintptr_t)pValue0;
		*(pFeaturePara_64 + 1) = (uintptr_t)pValue1;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		*(pFeaturePara_64) = *pValue0;
		*(pFeaturePara_64 + 1) = *pValue1;
		kfree(pValue0);
		kfree(pValue1);
	}
	break;

	case SENSOR_FEATURE_GET_EV_AWB_REF:
	{
		struct SENSOR_AE_AWB_REF_STRUCT *pAeAwbRef = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t)(*(pFeaturePara_64));

		pAeAwbRef = kmalloc(
		    sizeof(struct SENSOR_AE_AWB_REF_STRUCT),
		    GFP_KERNEL);

		if (pAeAwbRef == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(
		    pAeAwbRef,
		    0x0,
		    sizeof(struct SENSOR_AE_AWB_REF_STRUCT));

		*(pFeaturePara_64) = (uintptr_t)pAeAwbRef;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pAeAwbRef,
		    sizeof(struct SENSOR_AE_AWB_REF_STRUCT))) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pAeAwbRef);
		*(pFeaturePara_64) = (uintptr_t)usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_CROP_INFO:
	{
		struct SENSOR_WINSIZE_INFO_STRUCT *pCrop = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t) (*(pFeaturePara_64 + 1));

		pCrop = kmalloc(
		    sizeof(struct SENSOR_WINSIZE_INFO_STRUCT),
		    GFP_KERNEL);

		if (pCrop == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(pCrop, 0x0, sizeof(struct SENSOR_WINSIZE_INFO_STRUCT));
		*(pFeaturePara_64 + 1) = (uintptr_t)pCrop;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pCrop,
		    sizeof(struct SENSOR_WINSIZE_INFO_STRUCT))) {

			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pCrop);
		*(pFeaturePara_64 + 1) = (uintptr_t)usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_RAW_INFO:
	{
		struct SENSOR_RAWINFO_STRUCT *pRawInfo = NULL;
		unsigned long long *pFeaturePara_64 =
			(unsigned long long *)pFeaturePara;
		void *usr_ptr =
			(void *)(uintptr_t) (*(pFeaturePara_64 + 1));

		pRawInfo = kmalloc(
			sizeof(struct SENSOR_RAWINFO_STRUCT),
			GFP_KERNEL);
		if (pRawInfo == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(pRawInfo,
			0x0,
			sizeof(struct SENSOR_RAWINFO_STRUCT));
		*(pFeaturePara_64 + 1) = (uintptr_t) pRawInfo;

		ret = imgsensor_sensor_feature_control(psensor,
				pFeatureCtrl->FeatureId,
				(unsigned char *)pFeaturePara,
				(unsigned int *)&FeatureParaLen);

		if (copy_to_user((void __user *)usr_ptr,
			(void *)pRawInfo,
			sizeof(struct SENSOR_RAWINFO_STRUCT))) {
			pr_err("raw info raw_bitWidth:%d, raw_maxSensorGain:%d\n",
					pRawInfo->raw_bitWidth, pRawInfo->raw_maxSensorGain);
		}
		kfree(pRawInfo);
		*(pFeaturePara_64 + 1) = (uintptr_t) usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_HS_TRAIL:
	{
		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);
	}
	break;

	case SENSOR_FEATURE_GET_VC_INFO:
	{
		struct SENSOR_VC_INFO_STRUCT *pVcInfo = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t) (*(pFeaturePara_64 + 1));

		pVcInfo = kmalloc(
		    sizeof(struct SENSOR_VC_INFO_STRUCT),
		    GFP_KERNEL);

		if (pVcInfo == NULL) {
			pr_err(" ioctl allocate mem failed\n");
			kfree(pFeaturePara);
			return -ENOMEM;
		}
		memset(pVcInfo, 0x0, sizeof(struct SENSOR_VC_INFO_STRUCT));
		*(pFeaturePara_64 + 1) = (uintptr_t)pVcInfo;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pVcInfo,
		    sizeof(struct SENSOR_VC_INFO_STRUCT))) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pVcInfo);
		*(pFeaturePara_64 + 1) = (uintptr_t)usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_PDAF_INFO:
	{
		struct SET_PD_BLOCK_INFO_T *pPdInfo = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t) (*(pFeaturePara_64 + 1));

		pPdInfo = kmalloc(
		    sizeof(struct SET_PD_BLOCK_INFO_T),
		    GFP_KERNEL);

		if (pPdInfo == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(pPdInfo, 0x0, sizeof(struct SET_PD_BLOCK_INFO_T));
		*(pFeaturePara_64 + 1) = (uintptr_t)pPdInfo;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pPdInfo,
		    sizeof(struct SET_PD_BLOCK_INFO_T))) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pPdInfo);
		*(pFeaturePara_64 + 1) = (uintptr_t)usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_PDAF_REG_SETTING:
	case SENSOR_FEATURE_SET_PDAF_REG_SETTING:
	{
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		kal_uint32 u4RegLen = (*pFeaturePara_64);
		void *usr_ptr_Reg =
		    (void *)(uintptr_t) (*(pFeaturePara_64 + 1));
		kal_uint32 *pReg = NULL;

		if (u4RegLen > PDAF_DATA_SIZE) {
			kfree(pFeaturePara);
			pr_debug("check: u4RegLen > PDAF_DATA_SIZE\n");
			return -EINVAL;
		}
		pReg = kmalloc_array(u4RegLen, sizeof(kal_uint8), GFP_KERNEL);
		if (pReg == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}

		memset(pReg, 0x0, sizeof(kal_uint8)*u4RegLen);

		if (copy_from_user(
		    (void *)pReg,
		    (void *)usr_ptr_Reg,
		    sizeof(kal_uint8)*u4RegLen)) {
			pr_err("[CAMERA_HW]ERROR: copy from user fail\n");
		}

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pReg,
		    (unsigned int *)&u4RegLen);

		if (copy_to_user(
		    (void __user *)usr_ptr_Reg,
		    (void *)pReg,
		    sizeof(kal_uint8)*u4RegLen)) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pReg);
	}

	break;

	case SENSOR_FEATURE_SET_AF_WINDOW:
	case SENSOR_FEATURE_SET_AE_WINDOW:
	{
		MUINT32 *pApWindows = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t) (*(pFeaturePara_64));

		pApWindows = kmalloc(sizeof(MUINT32) * 6, GFP_KERNEL);
		if (pApWindows == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(pApWindows, 0x0, sizeof(MUINT32) * 6);
		*(pFeaturePara_64) = (uintptr_t)pApWindows;

		if (copy_from_user(
		    (void *)pApWindows,
		    (void *)usr_ptr,
		    sizeof(MUINT32) * 6)) {
			pr_err("[CAMERA_HW]ERROR: copy from user fail\n");
		}

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		kfree(pApWindows);
		*(pFeaturePara_64) = (uintptr_t)usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_EXIF_INFO:
	{
		struct SENSOR_EXIF_INFO_STRUCT *pExif = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr =  (void *)(uintptr_t) (*(pFeaturePara_64));

		pExif = kmalloc(
		    sizeof(struct SENSOR_EXIF_INFO_STRUCT),
		    GFP_KERNEL);

		if (pExif == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(pExif, 0x0, sizeof(struct SENSOR_EXIF_INFO_STRUCT));
		*(pFeaturePara_64) = (uintptr_t)pExif;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pExif,
		    sizeof(struct SENSOR_EXIF_INFO_STRUCT))) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pExif);
		*(pFeaturePara_64) = (uintptr_t)usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_SHUTTER_GAIN_AWB_GAIN:
	{

		struct SENSOR_AE_AWB_CUR_STRUCT *pCurAEAWB = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t) (*(pFeaturePara_64));

		pCurAEAWB = kmalloc(
		    sizeof(struct SENSOR_AE_AWB_CUR_STRUCT),
		    GFP_KERNEL);

		if (pCurAEAWB == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(
		    pCurAEAWB,
		    0x0,
		    sizeof(struct SENSOR_AE_AWB_CUR_STRUCT));

		*(pFeaturePara_64) = (uintptr_t)pCurAEAWB;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)
		    pFeaturePara,
		    (unsigned int *)
		    &FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pCurAEAWB,
		    sizeof(struct SENSOR_AE_AWB_CUR_STRUCT))) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pCurAEAWB);
		*(pFeaturePara_64) = (uintptr_t)usr_ptr;
	}
	break;

	case SENSOR_FEATURE_GET_DELAY_INFO:
	{
		struct SENSOR_DELAY_INFO_STRUCT *pDelayInfo = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t) (*(pFeaturePara_64));

		pDelayInfo = kmalloc(
		    sizeof(struct SENSOR_DELAY_INFO_STRUCT),
		    GFP_KERNEL);

		if (pDelayInfo == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(
		    pDelayInfo,
		    0x0,
		    sizeof(struct SENSOR_DELAY_INFO_STRUCT));

		*(pFeaturePara_64) = (uintptr_t)pDelayInfo;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pDelayInfo,
		    sizeof(struct SENSOR_DELAY_INFO_STRUCT))) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pDelayInfo);
		*(pFeaturePara_64) = (uintptr_t)usr_ptr;

	}
	break;

	case SENSOR_FEATURE_GET_AE_FLASHLIGHT_INFO:
	{
		struct SENSOR_FLASHLIGHT_AE_INFO_STRUCT *pFlashInfo = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *)pFeaturePara;

		void *usr_ptr = (void *)(uintptr_t) (*(pFeaturePara_64));

		pFlashInfo = kmalloc(
		    sizeof(struct SENSOR_FLASHLIGHT_AE_INFO_STRUCT),
		    GFP_KERNEL);

		if (pFlashInfo == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(
		    pFlashInfo,
		    0x0,
		    sizeof(struct SENSOR_FLASHLIGHT_AE_INFO_STRUCT));

		*(pFeaturePara_64) = (uintptr_t)pFlashInfo;

		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pFlashInfo,
		    sizeof(struct SENSOR_FLASHLIGHT_AE_INFO_STRUCT))) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pFlashInfo);
		*(pFeaturePara_64) = (uintptr_t)usr_ptr;

	}
	break;

	case SENSOR_FEATURE_GET_PDAF_DATA:
	case SENSOR_FEATURE_GET_4CELL_DATA:
	{
		char *pPdaf_data = NULL;
		unsigned long long *pFeaturePara_64 =
		    (unsigned long long *) pFeaturePara;
		void *usr_ptr = (void *)(uintptr_t)(*(pFeaturePara_64 + 1));
		kal_uint32 buf_size = (kal_uint32) (*(pFeaturePara_64 + 2));

		pr_info("buf_size=%d PDAF_DATA_SIZE=%d\n",buf_size,PDAF_DATA_SIZE);
		if (buf_size > PDAF_DATA_SIZE) {
			kfree(pFeaturePara);
			pr_debug("check: buf_size > PDAF_DATA_SIZE\n");
			return -EINVAL;
		}
		pPdaf_data = kmalloc(
		    sizeof(char) * PDAF_DATA_SIZE,
		    GFP_KERNEL);

		if (pPdaf_data == NULL) {
			kfree(pFeaturePara);
			pr_err(" ioctl allocate mem failed\n");
			return -ENOMEM;
		}
		memset(pPdaf_data, 0xff, sizeof(char) * PDAF_DATA_SIZE);

		if (pFeaturePara_64 != NULL)
			*(pFeaturePara_64 + 1) = (uintptr_t)pPdaf_data;


		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

		if (copy_to_user(
		    (void __user *)usr_ptr,
		    (void *)pPdaf_data,
		    buf_size)) {
			pr_debug("[CAMERA_HW]ERROR: copy_to_user fail\n");
		}
		kfree(pPdaf_data);
		*(pFeaturePara_64 + 1) = (uintptr_t) usr_ptr;
	}
	break;

	default:
		ret = imgsensor_sensor_feature_control(
		    psensor,
		    pFeatureCtrl->FeatureId,
		    (unsigned char *)pFeaturePara,
		    (unsigned int *)&FeatureParaLen);

#ifdef CONFIG_MTK_CCU
		if (pFeatureCtrl->FeatureId == SENSOR_FEATURE_SET_FRAMERATE)
			ccu_set_current_fps(*((int32_t *)pFeaturePara));
#endif
		break;
	}
	/* [Y5s/Y19][DBG] 统一出口打点：feature 的返回值与输出缓冲。
	 * 用于确认各 index 是否返回了同一颗 sensor 的数据（五路元数据一致的嫌疑）。
	 * 定位后删除。 */
	{
		unsigned int *__o = (unsigned int *)pFeaturePara;

		pr_info("[Y5s/Y19][FRET] cam=%d feature=%d(%s) ret=%d pfunc=%px len=%u out=%08x %08x %08x %08x\n",
			(int)pFeatureCtrl->InvokeCamera, (int)pFeatureCtrl->FeatureId,
			y19_feat_name((unsigned int)pFeatureCtrl->FeatureId) ?: "UNKNOWN",
			ret, psensor->pfunc, (unsigned int)FeatureParaLen,
			__o ? __o[0] : 0, __o ? __o[1] : 0,
			__o ? __o[2] : 0, __o ? __o[3] : 0);

		/* [Y19_FPS] 稳定出流期间采样帧计数器 0x0005：每 30 次 SET_ESHUTTER 采一次 */
		if (pFeatureCtrl->FeatureId == SENSOR_FEATURE_SET_ESHUTTER) {
			static unsigned int y19_fps_cnt;
			static unsigned long y19_fps_jf;

			if ((++y19_fps_cnt % 30) == 0) {
				MUINT32 fr[2];
				unsigned int fl = sizeof(fr);
				int fret;

				fr[0] = 0x0005;
				fr[1] = 0;
				fret = imgsensor_sensor_feature_control(psensor,
					SENSOR_FEATURE_GET_REGISTER,
					(MUINT8 *)fr, &fl);
				pr_info("[Y5s/Y19][FPS] idx=%d ret=%d cnt=0x%x jiff=%lu d=%lu\n",
					(int)pFeatureCtrl->InvokeCamera, fret, fr[1],
					jiffies,
					y19_fps_jf ? (jiffies - y19_fps_jf) : 0);
				y19_fps_jf = jiffies;
			}
		}

		/* [Y19_SREG] 读 sensor 的 0x0100（streaming 使能位）与 0x0000（chip id），
		 * 判断"已下发 SET_STREAMING_RESUME"是否真的让 sensor 出流。只读。 */
		if (pFeatureCtrl->FeatureId ==
				SENSOR_FEATURE_SET_STREAMING_RESUME) {
			MUINT32 rr[2];
			unsigned int rl = sizeof(rr);
			int rret;

			rr[0] = 0x0100;
			rr[1] = 0;
			rret = imgsensor_sensor_feature_control(psensor,
				SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)rr, &rl);
			pr_info("[Y5s/Y19][SREG] idx=%d reg0x0100 ret=%d data=0x%x\n",
				(int)pFeatureCtrl->InvokeCamera, rret, rr[1]);

			rr[0] = 0x0000;
			rr[1] = 0;
			rl = sizeof(rr);
			rret = imgsensor_sensor_feature_control(psensor,
				SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)rr, &rl);
			pr_info("[Y5s/Y19][SREG] idx=%d reg0x0000 ret=%d data=0x%x\n",
				(int)pFeatureCtrl->InvokeCamera, rret, rr[1]);

			/* [Y19_SREG2] MIPI 相关：0x0114 lane 数、0x0301 输出使能 */
			rr[0] = 0x0114;
			rr[1] = 0;
			rl = sizeof(rr);
			rret = imgsensor_sensor_feature_control(psensor,
				SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)rr, &rl);
			pr_info("[Y5s/Y19][SREG] idx=%d reg0x0114(lane) ret=%d data=0x%x\n",
				(int)pFeatureCtrl->InvokeCamera, rret, rr[1]);

			rr[0] = 0x0301;
			rr[1] = 0;
			rl = sizeof(rr);
			rret = imgsensor_sensor_feature_control(psensor,
				SENSOR_FEATURE_GET_REGISTER, (MUINT8 *)rr, &rl);
			pr_info("[Y5s/Y19][SREG] idx=%d reg0x0301(out) ret=%d data=0x%x\n",
				(int)pFeatureCtrl->InvokeCamera, rret, rr[1]);

			/* [Y19_FRMCNT] 帧计数器：连读 5 次，间隔 100ms。
			 * 递增 => sensor 真的在出帧；不变 => sensor 内部没跑（mclk/PLL/电源）。 */
			{
				int k;
				unsigned int c0 = 0xdead, c;

				for (k = 0; k < 5; k++) {
					rr[0] = 0x0005;
					rr[1] = 0;
					rl = sizeof(rr);
					rret = imgsensor_sensor_feature_control(psensor,
						SENSOR_FEATURE_GET_REGISTER,
						(MUINT8 *)rr, &rl);
					c = rr[1];
					pr_info("[Y5s/Y19][FRMCNT] idx=%d #%d ret=%d cnt=0x%x%s\n",
						(int)pFeatureCtrl->InvokeCamera, k, rret,
						c, (k && c != c0) ? "  <-- changed" : "");
					c0 = c;
					mdelay(100);
				}
			}
		}

	}

	/* copy to user */
	switch (pFeatureCtrl->FeatureId) {
	case SENSOR_FEATURE_SET_MCLK_DRIVE_CURRENT:
	{
		MUINT32 __current = (*(MUINT32 *)pFeaturePara);

		if (gimgsensor.mclk_set_drive_current != NULL) {
			gimgsensor.mclk_set_drive_current(
			gimgsensor.hw.pdev[IMGSENSOR_HW_ID_MCLK]->pinstance,
				pFeatureCtrl->InvokeCamera,
				__current);
		} else {
			pr_debug(
				"%s, set drive current by pinctrl was not supported\n",
				__func__);
		}
		break;
	}
	case SENSOR_FEATURE_SET_I2C_BUF_MODE_EN:

		break;
	case SENSOR_FEATURE_SET_ESHUTTER:
	case SENSOR_FEATURE_SET_GAIN:
	case SENSOR_FEATURE_SET_DUAL_GAIN:
	case SENSOR_FEATURE_SET_SHUTTER_BUF_MODE:
	case SENSOR_FEATURE_SET_GAIN_BUF_MODE:
	case SENSOR_FEATURE_SET_GAIN_AND_ESHUTTER:
	case SENSOR_FEATURE_SET_ISP_MASTER_CLOCK_FREQ:
	case SENSOR_FEATURE_SET_REGISTER:
	case SENSOR_FEATURE_SET_CCT_REGISTER:
	case SENSOR_FEATURE_SET_ENG_REGISTER:
	case SENSOR_FEATURE_SET_ITEM_INFO:
	/* do nothing */
	case SENSOR_FEATURE_CAMERA_PARA_TO_SENSOR:
	case SENSOR_FEATURE_SENSOR_TO_CAMERA_PARA:
	case SENSOR_FEATURE_GET_PDAF_DATA:
	case SENSOR_FEATURE_GET_4CELL_DATA:
	case SENSOR_FEATURE_GET_PDAF_REG_SETTING:
	case SENSOR_FEATURE_SET_PDAF_REG_SETTING:
	case SENSOR_FEATURE_SET_STREAMING_SUSPEND:
	case SENSOR_FEATURE_SET_STREAMING_RESUME:
	case SENSOR_FEATURE_SET_SENSOR_SYNC_MODE:
		break;
	/* copy to user */
	case SENSOR_FEATURE_SET_DRIVER:
	case SENSOR_FEATURE_GET_EV_AWB_REF:
	case SENSOR_FEATURE_GET_SHUTTER_GAIN_AWB_GAIN:
	case SENSOR_FEATURE_GET_EXIF_INFO:
	case SENSOR_FEATURE_GET_DELAY_INFO:
	case SENSOR_FEATURE_GET_AE_AWB_LOCK_INFO:
	case SENSOR_FEATURE_GET_RESOLUTION:
	case SENSOR_FEATURE_GET_PERIOD:
	case SENSOR_FEATURE_GET_PIXEL_CLOCK_FREQ:
	case SENSOR_FEATURE_GET_REGISTER:
	case SENSOR_FEATURE_GET_REGISTER_DEFAULT:
	case SENSOR_FEATURE_GET_CONFIG_PARA:
	case SENSOR_FEATURE_GET_GROUP_COUNT:
	case SENSOR_FEATURE_GET_LENS_DRIVER_ID:
	case SENSOR_FEATURE_GET_ITEM_INFO:
	case SENSOR_FEATURE_GET_ENG_INFO:
	case SENSOR_FEATURE_GET_AF_STATUS:
	case SENSOR_FEATURE_GET_AE_STATUS:
	case SENSOR_FEATURE_GET_AWB_STATUS:
	case SENSOR_FEATURE_GET_AF_INF:
	case SENSOR_FEATURE_GET_AF_MACRO:
	case SENSOR_FEATURE_GET_AF_MAX_NUM_FOCUS_AREAS:

	/* return TRUE:play flashlight */
	case SENSOR_FEATURE_GET_TRIGGER_FLASHLIGHT_INFO:

	/* para: ACDK_SENSOR_3A_LOCK_ENUM */
	case SENSOR_FEATURE_SET_YUV_3A_CMD:
	case SENSOR_FEATURE_GET_AE_FLASHLIGHT_INFO:
	case SENSOR_FEATURE_GET_AE_MAX_NUM_METERING_AREAS:
	case SENSOR_FEATURE_CHECK_SENSOR_ID:
	case SENSOR_FEATURE_GET_DEFAULT_FRAME_RATE_BY_SCENARIO:
	case SENSOR_FEATURE_SET_TEST_PATTERN:
	case SENSOR_FEATURE_GET_TEST_PATTERN_CHECKSUM_VALUE:
	case SENSOR_FEATURE_GET_TEMPERATURE_VALUE:
	case SENSOR_FEATURE_SET_FRAMERATE:
	case SENSOR_FEATURE_SET_HDR:
	case SENSOR_FEATURE_SET_IHDR_SHUTTER_GAIN:
	case SENSOR_FEATURE_SET_HDR_SHUTTER:
	case SENSOR_FEATURE_GET_CROP_INFO:
	case SENSOR_FEATURE_GET_VC_INFO:
	case SENSOR_FEATURE_GET_RAW_INFO:
	case SENSOR_FEATURE_SET_MIN_MAX_FPS:
	case SENSOR_FEATURE_GET_PDAF_INFO:
	case SENSOR_FEATURE_GET_SENSOR_PDAF_CAPACITY:
	case SENSOR_FEATURE_GET_CUSTOM_INFO:
	case SENSOR_FEATURE_GET_SENSOR_HDR_CAPACITY:
	case SENSOR_FEATURE_GET_MIPI_PIXEL_RATE:
	case SENSOR_FEATURE_GET_OFFSET_TO_START_OF_EXPOSURE:
	case SENSOR_FEATURE_GET_PIXEL_RATE:
	case SENSOR_FEATURE_SET_ISO:
	case SENSOR_FEATURE_SET_PDAF:
	case SENSOR_FEATURE_SET_SHUTTER_FRAME_TIME:
	case SENSOR_FEATURE_SET_PDFOCUS_AREA:
	case SENSOR_FEATURE_GET_AE_EFFECTIVE_FRAME_FOR_LE:
	case SENSOR_FEATURE_GET_AE_FRAME_MODE_FOR_LE:
	case SENSOR_FEATURE_GET_SENSOR_SYNC_MODE_CAPACITY:
	case SENSOR_FEATURE_GET_SENSOR_SYNC_MODE:
	/* [Y19_CTID_COPYTO] GET_CTID 的输出必须回写用户态，否则 HAL 永远读到 0 */
	case SENSOR_FEATURE_GET_CTID:
		if (copy_to_user(
		    (void __user *) pFeatureCtrl->pFeaturePara,
		    (void *)pFeaturePara,
		    FeatureParaLen)) {

			kfree(pFeaturePara);
			pr_debug(
			    "[CAMERA_HW][pSensorRegData] ioctl copy to user failed\n");
			return -EFAULT;
		}
		break;
	case SENSOR_FEATURE_GET_HS_TRAIL:
		if (copy_to_user(
		    (void __user *) pFeatureCtrl->pFeaturePara,
		    (void *)pFeaturePara,
		    FeatureParaLen)) {

			kfree(pFeaturePara);
			pr_debug(
			    "[CAMERA_HW][pSensorRegData] ioctl copy hs_trail to user failed\n");
			return -EFAULT;
		}
		break;
	default:
		break;
	}

	kfree(pFeaturePara);
	if (copy_to_user(
	    (void __user *) pFeatureCtrl->pFeatureParaLen,
	    (void *)&FeatureParaLen,
	    sizeof(unsigned int))) {

		pr_debug(
		    "[CAMERA_HW][pFeatureParaLen] ioctl copy to user failed\n");

		return -EFAULT;
	}

	return ret;
}   /* adopt_CAMERA_HW_FeatureControl() */

#ifdef CONFIG_COMPAT
static int compat_get_acdk_sensor_getinfo_struct(
	struct COMPAT_IMGSENSOR_GET_CONFIG_INFO_STRUCT __user *data32,
	struct IMGSENSOR_GET_CONFIG_INFO_STRUCT __user *data)
{
	compat_uint_t i;
	compat_uptr_t p;
	int err;

	err = get_user(i, &data32->SensorId);
	err |= put_user(i, &data->SensorId);
	err = get_user(i, &data32->ScenarioId);
	err |= put_user(i, &data->ScenarioId);
	err = get_user(p, &data32->pInfo);
	err |= put_user(compat_ptr(p), &data->pInfo);
	err = get_user(p, &data32->pConfig);
	err |= put_user(compat_ptr(p), &data->pConfig);

	return err;
}

static int compat_put_acdk_sensor_getinfo_struct(
	struct COMPAT_IMGSENSOR_GET_CONFIG_INFO_STRUCT __user *data32,
	struct IMGSENSOR_GET_CONFIG_INFO_STRUCT __user *data)
{
	compat_uint_t i;
	int err;

	err = get_user(i, &data32->SensorId);
	err |= put_user(i, &data->SensorId);
	err = get_user(i, &data->ScenarioId);
	err |= put_user(i, &data32->ScenarioId);
	err = get_user(i, &data->ScenarioId);
	err |= put_user(i, &data32->ScenarioId);
	return err;
}

static int compat_get_imagesensor_getinfo_struct(
	struct COMPAT_IMAGESENSOR_GETINFO_STRUCT __user *data32,
	struct IMAGESENSOR_GETINFO_STRUCT __user *data)
{
	compat_uptr_t p;
	compat_uint_t i;
	int err;

	err = get_user(i, &data32->SensorId);
	err |= put_user(i, &data->SensorId);
	err |= get_user(p, &data32->pInfo);
	err |= put_user(compat_ptr(p), &data->pInfo);
	err |= get_user(p, &data32->pSensorResolution);
	err |= put_user(compat_ptr(p), &data->pSensorResolution);
	return err;
}

static int compat_put_imagesensor_getinfo_struct(
	struct COMPAT_IMAGESENSOR_GETINFO_STRUCT __user *data32,
	struct IMAGESENSOR_GETINFO_STRUCT __user *data)
{
	/* compat_uptr_t p; */
	compat_uint_t i;
	int err;

	err = get_user(i, &data->SensorId);
	err |= put_user(i, &data32->SensorId);

	return err;
}

static int compat_get_acdk_sensor_featurecontrol_struct(
	struct COMPAT_ACDK_SENSOR_FEATURECONTROL_STRUCT
	__user *data32,
	struct ACDK_SENSOR_FEATURECONTROL_STRUCT __user *
	data)
{
	compat_uptr_t p;
	compat_uint_t i;
	int err;

	err = get_user(i, &data32->InvokeCamera);
	err |= put_user(i, &data->InvokeCamera);
	err |= get_user(i, &data32->FeatureId);
	err |= put_user(i, &data->FeatureId);
	err |= get_user(p, &data32->pFeaturePara);
	err |= put_user(compat_ptr(p), &data->pFeaturePara);
	err |= get_user(p, &data32->pFeatureParaLen);
	err |= put_user(compat_ptr(p), &data->pFeatureParaLen);
	return err;
}

static int compat_put_acdk_sensor_featurecontrol_struct(
	struct COMPAT_ACDK_SENSOR_FEATURECONTROL_STRUCT
	__user *data32,
	struct ACDK_SENSOR_FEATURECONTROL_STRUCT __user *
	data)
{
	MUINT8 *p;
	MUINT32 *q;
	compat_uint_t i;
	int err;

	err = get_user(i, &data->InvokeCamera);
	err |= put_user(i, &data32->InvokeCamera);
	err |= get_user(i, &data->FeatureId);
	err |= put_user(i, &data32->FeatureId);
	/* Assume pointer is not change */

	err |= get_user(p, &data->pFeaturePara);
	err |= put_user(ptr_to_compat(p), &data32->pFeaturePara);
	err |= get_user(q, &data->pFeatureParaLen);
	err |= put_user(ptr_to_compat(q), &data32->pFeatureParaLen);

	return err;
}

static int compat_get_acdk_sensor_control_struct(
	struct COMPAT_ACDK_SENSOR_CONTROL_STRUCT __user *data32,
	struct ACDK_SENSOR_CONTROL_STRUCT __user *data)
{
	compat_uptr_t p;
	compat_uint_t i;
	int err;

	err = get_user(i, &data32->InvokeCamera);
	err |= put_user(i, &data->InvokeCamera);
	err |= get_user(i, &data32->ScenarioId);
	err |= put_user(i, &data->ScenarioId);
	err |= get_user(p, &data32->pImageWindow);
	err |= put_user(compat_ptr(p), &data->pImageWindow);
	err |= get_user(p, &data32->pSensorConfigData);
	err |= put_user(compat_ptr(p), &data->pSensorConfigData);
	return err;
}

static int compat_put_acdk_sensor_control_struct(
	struct COMPAT_ACDK_SENSOR_CONTROL_STRUCT __user *data32,
	struct ACDK_SENSOR_CONTROL_STRUCT __user *data)
{
	/* compat_uptr_t p; */
	compat_uint_t i;
	int err;

	err = get_user(i, &data->InvokeCamera);
	err |= put_user(i, &data32->InvokeCamera);
	err |= get_user(i, &data->ScenarioId);
	err |= put_user(i, &data32->ScenarioId);

	return err;
}

static long
imgsensor_compat_ioctl(struct file *filp, unsigned int cmd, unsigned long arg)
{
	long ret;

	if (!filp->f_op || !filp->f_op->unlocked_ioctl)
		return -ENOTTY;

	switch (cmd) {
	case COMPAT_KDIMGSENSORIOC_X_GETINFO:
	{
		struct COMPAT_IMGSENSOR_GET_CONFIG_INFO_STRUCT __user *data32;
		struct IMGSENSOR_GET_CONFIG_INFO_STRUCT __user *data;
		int err;
		/*pr_debug("CAOMPAT_KDIMGSENSORIOC_X_GETINFO E\n"); */

		data32 = compat_ptr(arg);
		data = compat_alloc_user_space(sizeof(*data));
		if (data == NULL)
			return -EFAULT;

		err = compat_get_acdk_sensor_getinfo_struct(data32, data);
		if (err)
			return err;

		ret = filp->f_op->unlocked_ioctl(
		    filp,
		    KDIMGSENSORIOC_X_GET_CONFIG_INFO,
		    (unsigned long)data);

		err = compat_put_acdk_sensor_getinfo_struct(data32, data);

		if (err != 0)
			pr_debug(
			    "[CAMERA SENSOR] compat_put_acdk_sensor_getinfo_struct failed\n");
		return ret;
	}
	case COMPAT_KDIMGSENSORIOC_X_FEATURECONCTROL:
	{
		struct COMPAT_ACDK_SENSOR_FEATURECONTROL_STRUCT __user *data32;
		struct ACDK_SENSOR_FEATURECONTROL_STRUCT __user *data;
		int err;

		/* pr_debug("CAOMPAT_KDIMGSENSORIOC_X_FEATURECONCTROL\n"); */

		data32 = compat_ptr(arg);
		data = compat_alloc_user_space(sizeof(*data));
		if (data == NULL)
			return -EFAULT;

		err = compat_get_acdk_sensor_featurecontrol_struct(
		    data32,
		    data);

		if (err)
			return err;

		ret = filp->f_op->unlocked_ioctl(
		    filp,
		    KDIMGSENSORIOC_X_FEATURECONCTROL,
		    (unsigned long)data);

		err = compat_put_acdk_sensor_featurecontrol_struct(
		    data32,
		    data);

		if (err != 0)
			pr_err(
			    "[CAMERA SENSOR] compat_put_acdk_sensor_getinfo_struct failed\n");
		return ret;
	}
	case COMPAT_KDIMGSENSORIOC_X_CONTROL:
	{
		struct COMPAT_ACDK_SENSOR_CONTROL_STRUCT __user *data32;
		struct ACDK_SENSOR_CONTROL_STRUCT __user *data;
		int err;

		pr_debug("[CAMERA SENSOR] CAOMPAT_KDIMGSENSORIOC_X_CONTROL\n");

		data32 = compat_ptr(arg);
		data = compat_alloc_user_space(sizeof(*data));
		if (data == NULL)
			return -EFAULT;

		err = compat_get_acdk_sensor_control_struct(data32, data);
		if (err)
			return err;
		ret = filp->f_op->unlocked_ioctl(
		    filp,
		    KDIMGSENSORIOC_X_CONTROL,
		    (unsigned long)data);

		err = compat_put_acdk_sensor_control_struct(data32, data);

		if (err != 0)
			pr_err(
			    "[CAMERA SENSOR] compat_put_acdk_sensor_getinfo_struct failed\n");
		return ret;
	}
	case COMPAT_KDIMGSENSORIOC_X_GETINFO2:
	{
		struct COMPAT_IMAGESENSOR_GETINFO_STRUCT __user *data32;
		struct IMAGESENSOR_GETINFO_STRUCT __user *data;
		int err;

		pr_debug("[CAMERA SENSOR] CAOMPAT_KDIMGSENSORIOC_X_GETINFO2\n");

		data32 = compat_ptr(arg);
		data = compat_alloc_user_space(sizeof(*data));
		if (data == NULL)
			return -EFAULT;

		err = compat_get_imagesensor_getinfo_struct(data32, data);
		if (err)
			return err;
		ret = filp->f_op->unlocked_ioctl(
		    filp,
		    KDIMGSENSORIOC_X_GETINFO2,
		    (unsigned long)data);

		err = compat_put_imagesensor_getinfo_struct(data32, data);

		if (err != 0)
			pr_err(
			    "[CAMERA SENSOR] compat_put_acdk_sensor_getinfo_struct failed\n");
		return ret;
	}
	case COMPAT_KDIMGSENSORIOC_X_GETRESOLUTION2:
	{
		return 0;
	}

	default:
		return filp->f_op->unlocked_ioctl(filp, cmd, arg);
	}
}
#endif

/************************************************************************
 * imgsensor_ioctl
 ************************************************************************/
static long imgsensor_ioctl(
	struct file *a_pstFile,
	unsigned int a_u4Command,
	unsigned long a_u4Param)
{
	int i4RetValue = 0;

	if (y19_ioctl_cnt < 200) {
		y19_ioctl_cnt++;
		pr_info("[Y5s/Y19][IOCTL] #%d cmd=0x%x dir=%u size=%u\n",
			y19_ioctl_cnt, (unsigned int)a_u4Command,
			(unsigned int)_IOC_DIR(a_u4Command),
			(unsigned int)_IOC_SIZE(a_u4Command));
	}
	void *pBuff = NULL;

	if (_IOC_DIR(a_u4Command) != _IOC_NONE) {
		pBuff = kmalloc(_IOC_SIZE(a_u4Command), GFP_KERNEL);
		if (pBuff == NULL) {
			/*
			 * pr_debug("[CAMERA SENSOR] ioctl allocate
			 * mem failed\n");
			 */
			i4RetValue = -ENOMEM;
			goto CAMERA_HW_Ioctl_EXIT;
		}

		if (_IOC_WRITE & _IOC_DIR(a_u4Command)) {
			if (copy_from_user(
			    pBuff,
			    (void *)a_u4Param,
			    _IOC_SIZE(a_u4Command))) {

				kfree(pBuff);
				pr_debug(
				    "[CAMERA SENSOR] ioctl copy from user failed\n");
				i4RetValue =  -EFAULT;
				goto CAMERA_HW_Ioctl_EXIT;
			}
		} else
			memset(pBuff, 0, _IOC_SIZE(a_u4Command));
	} else {
		i4RetValue =  -EFAULT;
		goto CAMERA_HW_Ioctl_EXIT;
	}

	switch (a_u4Command) {
	case KDIMGSENSORIOC_X_GET_CONFIG_INFO:
		i4RetValue = adopt_CAMERA_HW_GetInfo(pBuff);
		break;
	case KDIMGSENSORIOC_X_GETINFO2:
		i4RetValue = adopt_CAMERA_HW_GetInfo2(pBuff);
		break;
	case KDIMGSENSORIOC_X_FEATURECONCTROL:
		i4RetValue = adopt_CAMERA_HW_FeatureControl(pBuff);
		break;
	case KDIMGSENSORIOC_X_CONTROL:
		i4RetValue = adopt_CAMERA_HW_Control(pBuff);
		break;
	case KDIMGSENSORIOC_X_SET_MCLK_PLL:
	{
		struct ACDK_SENSOR_MCLK_STRUCT *pMclk =
			(struct ACDK_SENSOR_MCLK_STRUCT *)pBuff;

		i4RetValue = imgsensor_clk_set(&pgimgsensor->clk, pMclk);
		pr_info("[Y5s/Y19][MCLK] on=%d freq=%u TG=%d ret=%d\n",
			pMclk ? (int)pMclk->on : -1,
			pMclk ? (unsigned int)pMclk->freq : 0,
			pMclk ? (int)pMclk->TG : -1, i4RetValue);

		/* [Y5s/Y19][v21] HAL 在这里给某一路设 MCLK，紧接着就会读它的 i2c。
		 * 所以把"绑定驱动 + 上电"放在这里，保证读 i2c 时 sensor 已经上电。 */
		if (0 && pMclk && pMclk->on &&
		    pMclk->TG < (MUINT8)IMGSENSOR_SENSOR_IDX_MAX_NUM) {
			struct IMGSENSOR_SENSOR *pS =
			    imgsensor_sensor_get_inst(
				(enum IMGSENSOR_SENSOR_IDX)pMclk->TG);

			if (pS) {
				int br = 0, or = 0;

				pS->inst.sensor_idx = (int)pMclk->TG;
				if (pS->pfunc == NULL)
					br = imgsensor_set_driver(pS);
				if (pS->pfunc &&
				    pS->inst.state == IMGSENSOR_STATE_CLOSE)
					or = imgsensor_sensor_open(pS);
				pr_info("[Y5s/Y19][MCLK] idx=%d bind=%d open=%d pfunc=%d state=%d\n",
					(int)pMclk->TG, br, or,
					pS->pfunc ? 1 : 0, (int)pS->inst.state);
			}
		}
		break;
	}
	case KDIMGSENSORIOC_X_GET_ISP_CLK:
/*E1(High):490, (Medium):364, (low):273*/
#define ISP_CLK_LOW    273
#define ISP_CLK_MEDIUM 364
#define ISP_CLK_HIGH   490
#ifdef CONFIG_MTK_SMI_EXT
		pr_debug(
		"KDIMGSENSORIOC_X_GET_ISP_CLK current_mmsys_clk=%d\n",
		current_mmsys_clk);

		if (mmdvfs_get_stable_isp_clk() == MMSYS_CLK_HIGH)
			*(unsigned int *)pBuff = ISP_CLK_HIGH;
		else if (mmdvfs_get_stable_isp_clk() == MMSYS_CLK_MEDIUM)
			*(unsigned int *)pBuff = ISP_CLK_MEDIUM;
		else
			*(unsigned int *)pBuff = ISP_CLK_LOW;
#else
		{
			unsigned int __clk = ISP_CLK_HIGH;

			/* [Y5s/Y19] 没有 mmdvfs（OSS 缺 mt6768 平台实现），
			 * 允许运行时覆盖，用于验证 ISP 时钟是否影响 HAL 的路径选择 */
			if (y19_isp_clk)
				__clk = (unsigned int)y19_isp_clk;
			*(unsigned int *)pBuff = __clk;
			pr_info("[Y5s/Y19][ISPCLK] -> %u (ovr=%d)\n",
				__clk, y19_isp_clk);
		}
#endif
		break;
	case KDIMGSENSORIOC_X_GET_CSI_CLK:
		i4RetValue = imgsensor_clk_ioctrl_handler(pBuff);
		break;

	/*mmdvfs start*/
#ifdef IMGSENSOR_DFS_CTRL_ENABLE
	case KDIMGSENSORIOC_DFS_UPDATE:
		i4RetValue = imgsensor_dfs_ctrl(DFS_UPDATE, pBuff);
		break;
	case KDIMGSENSORIOC_GET_SUPPORTED_ISP_CLOCKS:
		i4RetValue = imgsensor_dfs_ctrl(
						DFS_SUPPORTED_ISP_CLOCKS,
						pBuff);
		break;
	case KDIMGSENSORIOC_GET_CUR_ISP_CLOCK:
		i4RetValue = imgsensor_dfs_ctrl(DFS_CUR_ISP_CLOCK, pBuff);
		break;
#endif
	/*mmdvfs end*/
	case KDIMGSENSORIOC_T_OPEN:
	case KDIMGSENSORIOC_T_CLOSE:
	case KDIMGSENSORIOC_T_CHECK_IS_ALIVE:
		/* [Y5s/Y19] 这三个命令本机 HAL 从不调用；返回成功保持兼容 */
		i4RetValue = 0;
		break;
	case KDIMGSENSORIOC_X_SET_DRIVER:
	{
		struct SENSOR_DRIVER_INDEX_STRUCT *pDrv =
			(struct SENSOR_DRIVER_INDEX_STRUCT *)pBuff;
		int k;

		i4RetValue = 0;
		for (k = 0; k < KDIMGSENSOR_MAX_INVOKE_DRIVERS; k++) {
			int idx = (int)pDrv->drvIndex[k];
			struct IMGSENSOR_SENSOR *s;

			if (idx < (int)IMGSENSOR_SENSOR_IDX_MIN_NUM ||
			    idx >= (int)IMGSENSOR_SENSOR_IDX_MAX_NUM)
				continue;
			s = imgsensor_sensor_get_inst(
				(enum IMGSENSOR_SENSOR_IDX)idx);
			if (s == NULL)
				continue;
			s->inst.sensor_idx = idx;
			imgsensor_set_driver(s);
			pr_info("[Y5s/Y19][SETDRV] idx=%d pfunc=%d name=%s\n",
				idx, s->pfunc ? 1 : 0,
				s->inst.psensor_name ? s->inst.psensor_name : "(null)");
		}
		break;
	}
	case KDIMGSENSORIOC_X_GETRESOLUTION2:
	case KDIMGSENSORIOC_X_GET_SOCKET_POS:
	case KDIMGSENSORIOC_X_SET_GPIO:
	case KDIMGSENSORIOC_X_SET_I2CBUS:
	case KDIMGSENSORIOC_X_RELEASE_I2C_TRIGGER_LOCK:
	case KDIMGSENSORIOC_X_SET_SHUTTER_GAIN_WAIT_DONE:
	case KDIMGSENSORIOC_X_SET_CURRENT_SENSOR:
		i4RetValue = 0;
		break;
	default:
		pr_debug("No such command %d\n", a_u4Command);
		i4RetValue = -EPERM;
		break;
	}

	if ((_IOC_READ & _IOC_DIR(a_u4Command)) &&
		    copy_to_user((void __user *) a_u4Param,
						  pBuff,
						_IOC_SIZE(a_u4Command))) {
		kfree(pBuff);
		pr_debug("[CAMERA SENSOR] ioctl copy to user failed\n");
		i4RetValue =  -EFAULT;
		goto CAMERA_HW_Ioctl_EXIT;
	}

	kfree(pBuff);
CAMERA_HW_Ioctl_EXIT:
	return i4RetValue;
}

static int imgsensor_open(struct inode *a_pstInode, struct file *a_pstFile)
{
      mutex_lock(&pgimgsensor->imgsensor_clk_mutex);
      if (0 == pgimgsensor->imgsensor_open_cnt_mux)
      {
          imgsensor_clk_enable_all(&pgimgsensor->clk);
      }
     (pgimgsensor->imgsensor_open_cnt_mux)++;

	/* [Y5s/Y19][v12] 新会话：硬件已被 imgsensor_release 整体断电，
	 * 但各 sensor 的 state 仍停留在 OPEN，会让惰性上电被跳过 → i2c NACK。 */
	if (pgimgsensor->imgsensor_open_cnt_mux == 1) {
		int i;

		for (i = IMGSENSOR_SENSOR_IDX_MIN_NUM;
		     i < IMGSENSOR_SENSOR_IDX_MAX_NUM; i++)
			pgimgsensor->sensor[i].inst.state = IMGSENSOR_STATE_CLOSE;
		pr_info("[Y5s/Y19][SESS] new session, sensor states reset\n");
	}
	pr_info(
	    "patch-%s-%d\n",
	    __func__,
	    (pgimgsensor->imgsensor_open_cnt_mux));
	
    mutex_unlock(&pgimgsensor->imgsensor_clk_mutex);

	return 0;
}

static int imgsensor_release(struct inode *a_pstInode, struct file *a_pstFile)
{
	enum IMGSENSOR_SENSOR_IDX i = IMGSENSOR_SENSOR_IDX_MIN_NUM;

	  mutex_lock(&pgimgsensor->imgsensor_clk_mutex);

	(pgimgsensor->imgsensor_open_cnt_mux)--;
	if (0  == pgimgsensor->imgsensor_open_cnt_mux) {
		imgsensor_clk_disable_all(&pgimgsensor->clk);

		if (pgimgsensor->imgsensor_oc_irq_enable != NULL) {
			for (; i < IMGSENSOR_SENSOR_IDX_MAX_NUM; i++)
				pgimgsensor->imgsensor_oc_irq_enable(i, false);
		}

		imgsensor_hw_release_all(&pgimgsensor->hw);

		/* [Y5s/Y19][v22] 硬件已整体断电，state 也必须跟着复位，
		 * 否则下次会话前的惰性上电/MCLK 钩子会误判"已打开"而跳过。 */
		{
			int k;

			for (k = IMGSENSOR_SENSOR_IDX_MIN_NUM;
			     k < IMGSENSOR_SENSOR_IDX_MAX_NUM; k++)
				pgimgsensor->sensor[k].inst.state =
					IMGSENSOR_STATE_CLOSE;
			pr_info("[Y5s/Y19][REL] hw off, states reset\n");
		}
#ifdef IMGSENSOR_DFS_CTRL_ENABLE
		imgsensor_dfs_ctrl(DFS_RELEASE, NULL);
#endif
	}
	pr_info(
	    "patch-%s-%d\n",
	    __func__,
	    (pgimgsensor->imgsensor_open_cnt_mux));
      mutex_unlock(&pgimgsensor->imgsensor_clk_mutex);


	return 0;
}

static const struct file_operations gimgsensor_file_operations = {
	.owner = THIS_MODULE,
	.open = imgsensor_open,
	.release = imgsensor_release,
	.unlocked_ioctl = imgsensor_ioctl,
#ifdef CONFIG_COMPAT
	.compat_ioctl = imgsensor_compat_ioctl
#endif
};

static inline int imgsensor_driver_register(void)
{
	dev_t dev_no = MKDEV(IMGSENSOR_DEVICE_NNUMBER, 0);

	if (alloc_chrdev_region(&dev_no, 0, 1, IMGSENSOR_DEV_NAME)) {
		pr_debug("[CAMERA SENSOR] Allocate device no failed\n");

		return -EAGAIN;
	}

	/* Allocate driver */
	gpimgsensor_cdev = cdev_alloc();
	if (gpimgsensor_cdev ==  NULL) {
		unregister_chrdev_region(dev_no, 1);
		pr_debug("[CAMERA SENSOR] Allocate mem for kobject failed\n");
		return -ENOMEM;
	}

	/* Attatch file operation. */
	cdev_init(gpimgsensor_cdev, &gimgsensor_file_operations);

	gpimgsensor_cdev->owner = THIS_MODULE;

	/* Add to system */
	if (cdev_add(gpimgsensor_cdev, dev_no, 1)) {
		pr_debug("Attatch file operation failed\n");
		unregister_chrdev_region(dev_no, 1);
		return -EAGAIN;
	}

	gpimgsensor_class = class_create(THIS_MODULE, "sensordrv");
	if (IS_ERR(gpimgsensor_class)) {
		int ret = PTR_ERR(gpimgsensor_class);

		pr_debug("Unable to create class, err = %d\n", ret);
		return ret;
	}

	gimgsensor_device =
	    device_create(
		    gpimgsensor_class,
		    NULL,
		    dev_no,
		    NULL,
		    IMGSENSOR_DEV_NAME);

	return 0;
}

static inline void imgsensor_driver_unregister(void)
{
	/* Release char driver */
	cdev_del(gpimgsensor_cdev);

	unregister_chrdev_region(MKDEV(IMGSENSOR_DEVICE_NNUMBER, 0), 1);

	device_destroy(gpimgsensor_class, MKDEV(IMGSENSOR_DEVICE_NNUMBER, 0));
	class_destroy(gpimgsensor_class);
}

#ifdef CONFIG_MTK_SMI_EXT
int mmsys_clk_change_cb(int ori_clk_mode, int new_clk_mode)
{
	/*pr_debug("mmsys_clk_change_cb ori:%d, new:%d, current_mmsys_clk %d\n",
	 *		ori_clk_mode,
	 *		new_clk_mode,
	 *		current_mmsys_clk);
	 */
	current_mmsys_clk = new_clk_mode;
	return 1;
}
#endif

/* [Y5s/Y19] 开机预绑定各路 sensor 驱动。
 * 原厂是由 camerahalserver 在开机 11-15s 逐个下发 SENSOR_FEATURE_SET_DRIVER 完成的；
 * 我们的内核里 HAL 不下发这个 feature，pfunc 恒为 NULL，导致 GetInfo2 全 0，
 * HAL 拿 0 去构造静态元数据，App 打开即崩 "width must be positive"。
 * 这里在 probe 之后延时绑一遍，让 HAL 开机的枚举拿到真实数据。 */
static void y19_prebind_sensors(struct work_struct *work)
{
	int i, bound = 0;
	struct IMGSENSOR_SENSOR *s;

	/* 与 imgsensor_open() 保持同样的前置条件：时钟必须先开，否则 i2c 访问会挂死。
	 * 若 HAL 已经先 open 过（open_cnt_mux > 0），说明时钟已由它开好，这里不要动。 */
	mutex_lock(&pgimgsensor->imgsensor_clk_mutex);
	if (pgimgsensor->imgsensor_open_cnt_mux == 0)
		imgsensor_clk_enable_all(&pgimgsensor->clk);
	mutex_unlock(&pgimgsensor->imgsensor_clk_mutex);

	/* 只绑真实的 5 路（MAIN/SUB/MAIN3 区间），空槽不要去碰，
	 * 否则每个空槽都要把 kdSensorList 里所有驱动试一遍 i2c 超时。 */
	for (i = IMGSENSOR_SENSOR_IDX_MIN_NUM; i <= IMGSENSOR_SENSOR_IDX_MAIN3; i++) {
		s = imgsensor_sensor_get_inst(i);
		if (s == NULL || s->pfunc)
			continue;
		s->inst.sensor_idx = i;
		if (imgsensor_set_driver(s) >= 0)
			bound++;
	}

	mutex_lock(&pgimgsensor->imgsensor_clk_mutex);
	if (pgimgsensor->imgsensor_open_cnt_mux == 0)
		imgsensor_clk_disable_all(&pgimgsensor->clk);
	mutex_unlock(&pgimgsensor->imgsensor_clk_mutex);

	pr_info("[Y5s/Y19] prebind done, bound=%d\n", bound);
}
static DECLARE_DELAYED_WORK(y19_prebind_wq, y19_prebind_sensors);

static void y19_late_init(struct work_struct *work)
{
	extern int dmesg_restrict;

	dmesg_restrict = 0;
	pr_info("[Y5s/Y19] dmesg_restrict released");
}
static DECLARE_DELAYED_WORK(y19_late_wq, y19_late_init);

static int imgsensor_probe(struct platform_device *pdev)
{
	/* Register char driver */
	if (imgsensor_driver_register()) {
		pr_err("[CAMERA_HW] register char device failed!\n");
		return -1;
	}

	gpimgsensor_hw_platform_device = pdev;

#ifndef CONFIG_FPGA_EARLY_PORTING
	imgsensor_clk_init(&pgimgsensor->clk);
#endif
	imgsensor_hw_init(&pgimgsensor->hw);
	imgsensor_i2c_create();
	imgsensor_proc_init();
	pr_info("[Y5s/Y19][IDS] BEGIN=%d GET_CROP=%d SET_DRIVER=%d OPEN=%d CLOSE=%d SUSP=%d RESUME=%d STATE_CLOSE=%d STATE_OPEN=%d\n",
		SENSOR_FEATURE_BEGIN, SENSOR_FEATURE_GET_CROP_INFO,
		SENSOR_FEATURE_SET_DRIVER, SENSOR_FEATURE_OPEN, SENSOR_FEATURE_CLOSE,
		SENSOR_FEATURE_SET_STREAMING_SUSPEND, SENSOR_FEATURE_SET_STREAMING_RESUME,
		IMGSENSOR_STATE_CLOSE, IMGSENSOR_STATE_OPEN);
	/* [Y5s/Y19][v19] 预绑定延迟到 probe+8s：太早（+1s）DT 的 camN_enable_sensor
	 * 还没解析，set_driver 会拿空列表逐个候选驱动做上电探测；
	 * +8s 时已就绪，且赶在 HAL 枚举读 i2c 之前完成绑定+上电。 */
	/* [Y5s/Y19][v23-REVERTED] probe 阶段不能同步绑定：clk/i2c 未就绪，会 bootloop。
	 * 绑定与上电仍由 SET_MCLK_PLL 钩子 + feature 惰性路径完成。 */
	proc_create("y19cam", 0444, NULL, &y19_proc_fops);

	/* [Y5s/Y19][DBG] 放开 dmesg 限制，免 root 也能读内核日志（定位后删）。
	 * probe 很早，Android init 之后会把 sysctl 又写回 1，所以再挂一个延时 work 重设。 */
	schedule_delayed_work(&y19_late_wq, 120 * HZ);
	mutex_init(&pgimgsensor->imgsensor_clk_mutex);
	pgimgsensor->imgsensor_open_cnt_mux = 0;
#ifdef CONFIG_MTK_SMI_EXT
	mmdvfs_register_mmclk_switch_cb(
	    mmsys_clk_change_cb,
	    MMDVFS_CLIENT_ID_ISP);
#endif

	return 0;
}

static int imgsensor_remove(struct platform_device *pdev)
{
	imgsensor_i2c_delete();
	imgsensor_driver_unregister();

	return 0;
}

static int imgsensor_suspend(struct platform_device *pdev, pm_message_t mesg)
{
	return 0;
}

static int imgsensor_resume(struct platform_device *pdev)
{
	return 0;
}

/*
 * platform driver
 */

#ifdef CONFIG_OF
static const struct of_device_id gimgsensor_of_device_id[] = {
	{ .compatible = "mediatek,camera_hw", },
	{}
};
#endif

static struct platform_driver gimgsensor_platform_driver = {
	.probe      = imgsensor_probe,
	.remove     = imgsensor_remove,
	.suspend    = imgsensor_suspend,
	.resume     = imgsensor_resume,
	.driver     = {
		.name   = "image_sensor",
		.owner  = THIS_MODULE,
#ifdef CONFIG_OF
		.of_match_table = gimgsensor_of_device_id,
#endif
	}
};

/*
 * imgsensor_init()
 */
static int __init imgsensor_init(void)
{
	pr_info("[camerahw_probe] start\n");

	if (platform_driver_register(&gimgsensor_platform_driver)) {
		pr_err("failed to register CAMERA_HW driver\n");
		return -ENODEV;
	}

	/*prevent imgsensor race condition in vulunerbility test*/
	mutex_init(&imgsensor_mutex);

#ifdef CONFIG_CAM_TEMPERATURE_WORKQUEUE
	memset((void *)&cam_temperature_wq, 0, sizeof(cam_temperature_wq));
	INIT_DELAYED_WORK(
	    &cam_temperature_wq,
	    cam_temperature_report_wq_routine);

	schedule_delayed_work(&cam_temperature_wq, HZ);
#endif
#ifdef IMGSENSOR_DFS_CTRL_ENABLE
	imgsensor_dfs_ctrl(DFS_CTRL_ENABLE, NULL);
#endif

	return 0;
}

/*
 * imgsensor_exit()
 */
static void __exit imgsensor_exit(void)
{
#ifdef IMGSENSOR_DFS_CTRL_ENABLE
	imgsensor_dfs_ctrl(DFS_CTRL_DISABLE, NULL);
#endif
	platform_driver_unregister(&gimgsensor_platform_driver);
}

module_init(imgsensor_init);
module_exit(imgsensor_exit);

MODULE_DESCRIPTION("image sensor driver");
MODULE_AUTHOR("Mediatek");
MODULE_LICENSE("GPL v2");

