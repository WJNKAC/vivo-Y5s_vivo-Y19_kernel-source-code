# 传感器数据通路修复（Y19 / MT6768）

## 症状
- HAL 枚举 23 个传感器、`dumpsys sensorservice` 显示 23 running
- 但 SensorService "Recent Sensor events" 为空，应用测试显示"无传感器数据"
- 内核侧正常：`sensor_input_event` 持续入队（113 次/6s），HAL 也读（72 次/6s）

## 根因
`sizeof(struct sensor_event)` 不匹配：
- 原厂内核（反汇编 `sensor_input_event`）：`mov w14, #48` → **48 字节**
- 我们的树：8 + 4 + 44(`word[11]`) = **56 字节**
- HAL 读缓冲 1536 = 32×48，内核每次返回 56 → HAL 按 48 切分错位 → 全部丢弃

## 修复
1. `drivers/misc/mediatek/sensors-1.0/hwmon/include/sensor_event.h`
   `int32_t word[11]` → `int32_t word[9]`  （8+4+36 = 48）
2. `drivers/misc/mediatek/sensors-1.0/alsps/alsps.c`
   删除 `event.word[9] = alsdata.motion;`（越界，原厂布局无此字段）

## 验证
- 加速规 X:0.1 Y:0.0 Z:9.9
- 光感 0.0 lx，框架亮度随之变化（mBrightnessState 0.0078）
- 陀螺仪 x:-0.00 y:0.00 z:0.04
- `dumpsys sensorservice` → Recent Sensor events: PROXIMITY last 5 events

## 家族
这是 BTIF 家族第三个成员：结构体大小/ABI 不匹配（前两个：BTIF access_ok 偏移、音频寄存器初始化）。
