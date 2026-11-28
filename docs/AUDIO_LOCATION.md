# 音频无声 —— 问题定位报告（Y19 / MT6768 / MT6358）

## 症状
- 音乐播放时 HAL 正常（PCM RUNNING、hw_params、dl_pga），但扬声器无声
- 采集（tinycap / 录音）同样无数据，且曾触发内核崩溃

## 已排除的层（每项均有实测证据）

| 层 | 证据 | 结论 |
|---|---|---|
| 混音器配置 | 原厂 vs 我们，播放中各抓 204 项 | **0 差异** |
| HAL → AFE | PCM RUNNING、hw_ptr 前进、hw_params DL1 48k | ✓ |
| AFE 数字源 | `DL_SRC2_CON0=0x83001803`、`SDM_FIFO_MON=0xe7cf0`、`SDM_OUT_MON=0xfefe` | ✓ 有数据 |
| MTKAIF 发送 | `MTKAIF_MON0=0x3000`、`MON1=0xfefe`、`TX_CFG1=0x63` | ✓ 有数据 |
| MTKAIF 协议 | 反汇编原厂 `mt6768_mt6358_init`：`mov w1, wzr` → PROTOCOL_1（与我们相同） | ✓ 相同 |
| `mtkaif_calibration_ok=0` | 源码：校准只对 PROTOCOL_2_CLK_P2 执行 | 预期行为，非故障 |
| codec 数字 | `AFUNC_AUD_CON0=0xcba1`、`CON2=0x000b`、时钟全开 | ✓ |
| codec 模拟供电 | `CON14=0x1055`、`CON15=0x0001`、`vaud28=enabled` | ✓ |
| DAPM | `LINEOUT L=On`、`Ext_Speaker_Amp=On`、`LOL Mux=Playback` | ✓ |
| 音频 pad pinmux | DTB 状态齐全（`aud_dat_mosi/miso_off/on`） | ✓ |
| 原厂 ADDA 播放分支 | 反汇编：`PREDIS_CON0/1=0` + 按采样率配置，与我们源码一致 | ✓ 相同 |

## 定位结论

**无声发生在 codec 模拟输出级之后（codec → 扬声器）**，所有软件可验证的上游环节均正常且与原厂一致。

关键观察：播放时 `AUDDEC_ANA_CON0 = 0x0009`，而主线 `mtk_hp_enable` 的最终值为 `0x30f9`/`0x35f9`（含 bit4-7 输出驱动核心）。
该序列只在 **HP 路径**（HPL/HPR Mux）上电时执行；本机外放走 **LINEOUT 路径**（`LOL Mux=Playback`、`HPL Mux=Open`），因此 CON0 的驱动核心位未置位。
但原厂播放时 `HPL Mux` 同样为 Open（混音器 0 差异），所以**纯软件状态无法解释差异**——差异应在模拟级（codec 内部未文档化的使能位、或扬声器功放的硬件使能）。

## 附带修复（已合入 m212 / #248）

`mtk_afe_pcm_pointer()` 直接用 `afe->memif[rtd->cpu_dai->id]`，id 越界时 `memif->data` 为 NULL → 页错误 → WDT 复位。
修复：加入 id 边界与空指针检查（pointer + ack 两处）。验证：tinycap 不再触发重启。

## 建议的下一步（需硬件手段）

1. 用示波器/万用表测扬声器端子，在同一首歌下对比原厂与本内核是否有波形；
2. 或导出原厂 PMIC 全部寄存器（需 PMIC 调试工具），与本内核的 codec 寄存器逐一对比，找出模拟使能差异；
3. 或插耳机测试：若耳机有声而外放无声，则差异确定在扬声器功放使能。
