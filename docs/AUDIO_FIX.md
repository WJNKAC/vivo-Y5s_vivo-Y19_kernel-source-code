# 外放无声修复记录（AW87339 智能功放驱动整族缺失）

## 一、根因

外放链路：`HAL → AFE DMA → MTKAIF → codec DAC → LOL MUX → LINEOUT → AW87339 功放 → 扬声器`。

链条前 5 段（HAL/DMA/MTKAIF/DAC/LOL）全部正常且与原厂一致：
- 514 项 PMIC 寄存器、76 项 AFE 寄存器、204 项混音器逐项对比一致
- AFE DMA 缓冲内有真实音乐数据
- MTKAIF 监视寄存器持续变化
- 原厂屏蔽实验证明 DAC 使能 + LOL→DAC 是外放必经之路

**断点在最后一段**：AW87339 外置功放驱动整族缺失。
- 源码树 `sound/soc/codecs/aw87339/` 只剩一个 Makefile，无 .c
- 原厂独有符号 1903 个，其中 `aw87xxx_*`(~30) + `aw87339_*`(~28) 为功放驱动
- 驱动缺失 → GPIO31(reset) 从不拉高 → 芯片停在复位/off profile → 功放不工作

## 二、关键硬件事实（实测）

| 项 | 值 |
|---|---|
| 芯片 | AW87339，PID 0x39 |
| 总线 | i2c5，地址 0x58 |
| DT 节点 | dtbo fragment@75：`compatible = "awinic,aw87339_pa"`、`reset-gpio = <&pio 31 0>` |
| 复位时序 | GPIO31 低 → msleep(2) → 高 → msleep(2)（反汇编 aw87339_hw_on） |
| 芯片 ID | GPIO31 拉高后 `i2cget 0x58 0x00` → 0x39 |
| 外放寄存器表 | `/vendor/firmware/aw87xxx_pid_39_music.bin`（28 字节 = 14 组 reg/val） |
| 听筒/通话表 | `aw87xxx_pid_39_rcv.bin` / `voice.bin` / `off.bin` / `fm.bin` |

music profile 关键值：reg01=06, reg02=a3, reg06=09, reg07=1a, reg0a=97, 最后 reg01=0e（上电触发）。

## 三、修复内容

1. **驱动移植**：Rockchip 开源树 `aw87xxx` 驱动（22 文件）→ `sound/soc/codecs/aw87xxx/`
2. **compatible**：补 `"awinic,aw87339_pa"`（原驱动只有 `"awinic,aw87xxx_pa"`）
3. **厂商 profile 兼容**：新增 `aw87xxx_vendor_profile_load()`，直接解析 28 字节格式的 per-profile bin
4. **导出接口**：`aw87xxx_ext_spk_enable(int)`（EXPORT_SYMBOL）
5. **接线**：`mt6768_mt6358_spk_amp_event`
   - POST_PMU → `aw87xxx_ext_spk_enable(1)` → 加载 music profile
   - PRE_PMD → `aw87xxx_ext_spk_enable(0)` → off
6. **配置**：`CONFIG_SND_SOC_AW87XXX=y`（内置，开机即 probe）

## 四、验证

```
aw87xxx_pa 5-0058: aw87xxx_i2c_probe                    ← 开机 probe
aw87xxx_dtsi_parse: reset gpio[356] parse succeed        ← GPIO31 = pin31
mt6768_mt6358_spk_amp_event(), event 2                   ← 播放触发
aw87xxx_vendor_profile_load: ...music.bin loaded (28 bytes)
Y19AMP spk on ret=0                                      ← 功放使能
Y19AMP spk off ret=0                                     ← 停止播放关闭
```
结果：**外放出声**。

## 五、听筒通路

听筒**不经过 AW87339**：`codec DAC → RCV MUX → codec 内部听筒放大器 → 听筒`。
- 混音器 `RCV Mux`（Open/Mute/Voice Playback/Test Mode）
- 通话时 HAL 切到 Voice Playback，触发 `mt_rcv_event()`
- 应用（音量君）实测听筒正常 → 此前未受功放驱动缺失影响

## 六、方法论教训（第三次同类误读）

pinctrl debugfs 的 `UNCLAIMED` 是"谁申请了"，不是"谁存在"。驱动整族缺席时申请表自然是空的，
而我们把"申请表空"读成了"硬件不存在"。
**规则：读申请层证据时，缺席的申请人本身就是嫌疑人。**

此前两次同类误读：die 未消费→其实是相位差；stock 沉默→其实是无观测点。

## 七、待办（本修复之外）

- 通话/听筒模式的自动 profile 切换（当前 hook 只处理 music/off）
- `vivo_soc_codec_*` / `vivo_audio_ktv_*` 等其他缺失音频符号（见 MISSING_LIST.md）
- B 轨开机结果（模块路线验证）
