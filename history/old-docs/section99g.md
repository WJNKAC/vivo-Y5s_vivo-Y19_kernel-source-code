
### 99.14 设备侧零成本三件（前摄窗口，2.5 s）

窗口：App 后摄 → 关对话框 → 打 IRQ 快照 → 切前摄 → 2.5 s → 再快照。

**(a) IRQ 增量（8 核合计）**

```
camera-fdvt  +11
cam2         +374     ← CAM_A 的 SOF 线（30fps × 2.5s）
cam3         +18
camsv2       +36
```

⇒ **中断线级完全健康**：前摄窗口内 CAM_A 的线在稳定被服务。

**(b) 位级：SOF 多、DON 少、错误持续**

同窗口 dmesg（清空后）：`P1_SOF=272`、`P1_DON=19`、`int_err=685`，
错误全是 CAM_A 的 `0x0_0x20000000` / `0x0_0x20000010`。

**(c) RAWCNT（累积计数）**

```
bit04 err=575  warn=0     ← 0x10  (TG_ERR)
bit29 err=1140 warn=0     ← 0x20000000 (DMA_ERR)
bit30 未打印（=0）        ← DON/SW_PASS1 位从未计数
```

⇒ 与"(b) 线通、位缺"一致：**硬件从未报 done**，也不报 don 相关的错误。
按 §四预注册表，这落在"`DON 从未 tick 而 530 曾填满` → 硬件从未报 done → DMA 完成缺失"
一行（530 在出生影片里确实填满过一次）。

**(d) M4U / IOMMU / fault**

`dmesg | grep -icE "m4u|iommu|smmu|fault"` = **0**。

⇒ "DMA 完成缺失"这一假说在 SMMU/M4U 侧**没有故障证据**；结合 §98.3 的
"MM bus NOT hang"，可以认为翻译/总线不是断点，断点在 ISP 内部的 done 产生。
