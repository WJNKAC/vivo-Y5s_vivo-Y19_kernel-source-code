
---

## 九、2026-11-20 下午：设备侧三件（前摄 2.5 s 窗口）

- **IRQ 线级健康**：`cam2`（CAM_A SOF 线）+374 / 2.5 s，`camera-fdvt` +11、`cam3` +18、`camsv2` +36；
- **位级缺 DON**：同窗 `P1_SOF=272`、`P1_DON=19`、`int_err=685`（CAM_A `0x20000000/0x20000010`）；
  RAWCNT：bit04=575、bit29=1140、**bit30=0**（DON 位从未计数）；
- **M4U/IOMMU/fault grep = 0** ⇒ DMA 缺失假说在 SMMU 侧无故障证据。

⇒ 断点在 ISP 内部「done 的产生」，不在中断线、不在总线翻译。
