# 电量（capacity）显示逻辑

> **本文已合并进 [`VIVO_FG_REVERSE.md`](VIVO_FG_REVERSE.md)**，请直接看那一篇。
> 这里只保留一条历史指针，避免两处内容同时过时。
>
> 原始版本（OCV 查表兜底时期的分析）存档于
> `history/old-docs/battery_capacity_ocv_era.md`。

## 现状（2026-11-30）

电量数据链按原厂实现复刻完成：

```
/sys/class/power_supply/battery
  └─ battery_get_property()          <- 我们：mtk_battery.c
       └─ capacity 来自 meter 逻辑
            ├─ OCV      : read_hw_ocv()           （PMIC FGADC ZCV）
            ├─ 库仑      : fgauge_get_coulomb()    （硬件 CAR，0.1 mAh/unit）
            ├─ RTC 融合  : 阈值 15% 才弃用持久值
            └─ 漂移纠正  : 电压域 ±30 mV → ±1%
```

验证数据、原厂架构图、结构体偏移、已知近似项，全部见
[`VIVO_FG_REVERSE.md`](VIVO_FG_REVERSE.md)。
