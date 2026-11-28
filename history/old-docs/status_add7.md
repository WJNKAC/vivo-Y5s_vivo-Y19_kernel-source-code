
---

## 十二、m99：SET_VIR_CQCNT 现场（前后摄对照）

内核 m99（`#131`）在 `SET_VIR_CQCNT` 打印 `pid/comm/mod/cnt/dcmR(0x90)/dcmD(0x94)`：

- **后摄**：每帧两次（`mod=1 cnt=0xB40000NN` + `mod=0 cnt=0xNN`），计数逐帧递增；
- **前置**：计数归 1 后只来两次——`HwBinder cnt=1`、`IspEnqThd_TG1 cnt=2`，
  **此后彻底静默**；`cnt=2` 时 `dcmR=00380200 / dcmD=00d00175`。

⇒ HAL 的提交序列在前置上 **1→2 就停**，与 `PHY:1 != VIR:2` 严丝合缝；
前置只用 `mod=0`（CAM_A 单 ISP），后摄用 `mod=0/1`（双 ISP）。
下一步焦点：**为什么第 1 条 CQ 执行、第 2 条不执行，且 DCM 只解开一半**。

镜像：`/data/kbuild-y19/m99.img`；日志：`experiments/2026-11-20/m98/logs/m99_vcq.log`。
