# 未实现列表（原厂有、我们树缺失）

数据来源：原厂 kallsyms（59812 唯一符号） vs 我们 System.map（125622 唯一符号）
- 原厂独有：1903
- 其中音频域：128

## 一、音频域缺口（按驱动分组）

### 1. aw87xxx —— AWINIC 智能功放主框架（约 30 个符号）  【已修复 2026-11-28】
aw87xxx_i2c_probe / aw87xxx_hw_on / aw87xxx_pa_init / aw87xxx_pa_enable /
aw87xxx_set_mode / aw87xxx_get_mode / aw87xxx_set_reg / aw87xxx_get_reg /
aw87xxx_i2c_read / aw87xxx_i2c_write / aw87xxx_set_hwen / aw87xxx_get_hwen /
aw87xxx_scene_cfg_loaded / aw87xxx_scene_update / aw87xxx_audio_scenne_load /
aw87xxx_vmax_cfg_loaded / aw87xxx_get_vmax / aw87xxx_get_battery_capacity /
aw87xxx_cfg_work_routine / aw87xxx_parse_mnt_dt / aw87xxx_mnt_init /
aw87xxx_mnt_start / aw87xxx_mnt_stop / aw87xxx_reg_show / aw87xxx_reg_store /
aw87xxx_show_current_mode / aw87xxx_update_cfg_name ...

作用：功放的配置表加载、场景切换（音乐/通话/免提）、增益与电池电压补偿、寄存器调试接口。

### 2. aw87339 —— AW87339 芯片驱动（约 28 个符号）  【已修复 2026-11-28】
aw87339_i2c_probe / aw87339_hw_on / aw87339_hw_off / aw87339_hw_reset /
aw87339_read_chipid / aw87339_pa_init /
aw87339_audio_kspk（扬声器模式） / aw87339_audio_rcvspk（受话器/扬声器） /
aw87339_audio_drcv / aw87339_audio_abrcv / aw87339_audio_off /
aw87339_kspk_reg_val / aw87339_rcvspk_reg_val / aw87339_drcv_reg_val /
aw87339_abrcv_reg_val / aw87339_set_mode / aw87339_get_mode /
aw87339_set_update / aw87339_read_chipid ...

关键事实（已实测）：
- 芯片位于 i2c5 地址 0x58，DT 节点由 dtbo 的 fragment@75 提供：
  compatible = "awinic,aw87339_pa"，reset-gpio = <&pio 31 0>，status = "okay"
- GPIO31 拉高后芯片 ID 应答 0x39
- aw87339_hw_on 时序：GPIO 低 → msleep(2) → 高 → msleep(2)
- aw87339_audio_kspk：向寄存器 1~11 逐个写 cfg 表值（11 次 i2c_write_reg）
- 我们的树里 source 被裁掉：sound/soc/codecs/aw87339/ 目录只有 Makefile，无 .c

### 3. aw87319 —— 同族备选芯片驱动（约 16 个符号）
（本机实际使用 aw87339，此项为兼容保留）

### 4. vivo_soc_codec（约 10 个符号）
vivo_soc_codec_probe/remove/startup/shutdown/hw_params/prepare/digital_mute/set_dai_fmt
vivo_codec_spk_enable_get/set（SpkAmp Enable Switch）
vivo_codec_ext_spk_switch_get/set（vivo_ext_spk_mode）
—— 反汇编确认为空桩（只存取状态），非硬件控制；我们已用同名空控制替代。

### 5. vivo_audio_ktv（约 18 个符号）
卡拉OK（KTV）音频通路，与本机外放无关。

### 6. rsc_vaudit / vaudit（约 8 个符号）
音频审计与权限控制，与外放无关。

## 二、非音频域缺口（1903 - 128 = 1775）
主要是 vivo 的性能/电源框架（RSC_*、PEM drivers、FUEL_SUMMARY 等），
以及相机、充电等模块的厂商私有实现。

## 三、结论
外放无声的直接原因：**AW87xxx / AW87339 智能功放驱动整体缺失**。
DT 节点、I2C 地址、复位 GPIO、芯片应答均已验证正常，
只差把驱动（含 kspk 模式的寄存器序列）实现并挂到音频通路上。
