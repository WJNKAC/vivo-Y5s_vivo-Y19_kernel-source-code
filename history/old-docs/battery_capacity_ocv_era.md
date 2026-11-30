# 电量（capacity）显示逻辑

## 一、原厂架构

### 调用链

```
battery_get_capacity()                        ffffff8008cf0564
  └→ power_supply_lite_get_property(3, 42)    PSYL 框架
       └→ 底层 power supply 的 get_property
            └→ battery_common.c 的软件 fuel gauge
```

### PSYL 只是转发

```asm
ffffff8008cedbd8 <power_supply_lite_get_property>:
cedbfc: bl   get_power_supply_lite(ps_type)    ; 取实例
cedc1c: lsr  x8, x8, x21                       ; 查 ready 位图
cedc20: tbz  w8, #0, ...                       ; 未就绪 → 报错
cedc30: ldr  x8, [x0, #32]                     ; 实例的 get_property
cedc40: blr  x8                                ; 直接转发
```

**PSYL 是"注册表 + 直通"，不做任何平滑或计算。**

### 平滑算法在 `battery_common.c`

```c
/* 充电时：每 cust_sync_time / BAT_TASK_PERIOD 个周期才 +1% */
if (timer_counter >= (cust_sync_time / BAT_TASK_PERIOD)) {
	timer_counter = 1;
	BMT_status.UI_SOC++;
} else {
	timer_counter++;
	return resetBatteryMeter;
}

/* 放电时：每 npercent_tracking_time / BAT_TASK_PERIOD 个周期才 -1% */
if (timer_counter ==
    (batt_cust_data.npercent_tracking_time / BAT_TASK_PERIOD)) {
	BMT_status.UI_SOC--;
	timer_counter = 1;
} else {
	timer_counter++;
	return resetBatteryMeter;
}
```

**两条核心规则：**
1. 每次最多变化 **1%**
2. 有**最小时间间隔**

### 原始 SOC 来自 MT6358 硬件 fuel gauge

```c
#if defined(SOC_BY_HW_FG)
	...直接使用硬件 FG 输出的 SOC...
#endif
```

**不依赖 DTS 里的电池 profile。**

## 二、我们的情况

### 为什么不能用硬件 FG

```
DTS 缺电池 profile（vivo_battery0_profile_t0_num 等）
        ↓
FG 初始化失败（"Get vivo_battery0_profile_t0_num failed"）
        ↓
battery_main.BAT_CAPACITY = -1
        ↓
只能走 OCV 查表兜底
```

确认过原厂 DTB 里也没有这些属性：

```bash
$ dtc -I dtb -O dts -o stock.dts history/analysis/stock.dtb
$ grep -ciE "profile_t|ocv" stock.dts
0
```

所以原厂走的是硬件 FG，我们只能走 OCV。

### OCV 兜底的问题

`pmic_get_battery_voltage()` 读的是**瞬时电压**，启动时负载波动大：

```
[ 4.327] 95%  (vbat 4259)
[ 6.344] 91%  (vbat 4213)
[ 8.369] 85%  (vbat 4153)   ← 掉了 10%
[10.385] 93%  (vbat 4240)
[11.169] 96%  (vbat 4269)
[12.395] 98%  (vbat 4294)
```

8 秒内电量从 95 跳到 85 再跳到 98——这就是用户看到的"电量不停变"。

## 三、实现

### 平滑逻辑（`mtk_battery.c`）

```c
static int y19_batt_mode = 1;              /* 0=原始 OCV, 1=平滑(默认) */
#define Y19_SOC_STEP_MS 30000              /* 30 秒最多一步 */
static unsigned long y19_batt_last_step;

void battery_y19_refresh_capacity(void)
{
	if (battery_main.BAT_CAPACITY >= 0)
		return;

	vbat = pmic_get_battery_voltage();
	cap = y19_batt_cap_from_ocv(vbat);
	if (cap < 0)
		return;

	if (y19_batt_mode == 1 && y19_batt_cap_cache >= 0 &&
	    cap != y19_batt_cap_cache) {
		unsigned long now = jiffies;

		if (time_before(now, y19_batt_last_step +
				msecs_to_jiffies(Y19_SOC_STEP_MS)))
			return;
		/* 只朝目标值挪 1% */
		if (cap > y19_batt_cap_cache)
			cap = y19_batt_cap_cache + 1;
		else
			cap = y19_batt_cap_cache - 1;
		y19_batt_last_step = now;
	}

	if (cap == y19_batt_cap_cache)
		return;

	bm_err("[y19_batt] capacity fallback %d%% (vbat %d mV, uisoc %d, mode %d)\n",
		cap, vbat, gm.ui_soc, y19_batt_mode);
	y19_batt_cap_cache = cap;
}
```

### 调试开关 `/proc/y19_batt_mode`

```bash
cat /proc/y19_batt_mode        # 0 = 原始 OCV, 1 = 平滑（默认）
echo 0 > /proc/y19_batt_mode   # 切回原始，便于 A/B 对比
echo 1 > /proc/y19_batt_mode   # 切回平滑
```

## 四、实测验证（内核 `#19`）

```
/proc/y19_batt_mode = 1

[    4.327] capacity fallback 95% (vbat 4255 mV, uisoc -1, mode 1)
[    6.346] capacity fallback 94% (vbat 4194 mV, uisoc -1, mode 1)
[   36.588] capacity fallback 95% (vbat 4325 mV, uisoc -1, mode 1)
[   66.856] capacity fallback 96% (vbat 4289 mV, uisoc -1, mode 1)
```

- 电压从 4255 掉到 4194 mV 时，电量只降 **1%**（之前会掉 4%）
- 之后每 **30 秒**才升 1%
- 完全平滑，不再跳变

## 五、能力边界

| 项 | 原厂 | 我们 |
|---|---|---|
| 原始 SOC 来源 | MT6358 硬件 FG | OCV 查表 |
| 平滑算法 | `battery_common.c` | 已复刻（30s / 1%） |
| 电池 profile | 不需要 | **缺失**（原厂 DTB 里也没有） |
| 完全精度 | 硬件 FG 级别 | OCV 近似 |

**能复刻的是"限速"这一层——而这恰好就是用户能感知的"电量乱跳"的直接原因。**

## 六、产物

| 文件 | 说明 |
|---|---|
| `history/images/m245_batt_smooth.img.xz` | 内核 `#19`，含平滑逻辑 + 调试开关 |
| 提交 `659d89e80` | 实现代码 |
