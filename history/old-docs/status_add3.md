
---

## 八、2026-11-20 白天：基线判定 + 出生影片 + 主机侧三连

**基线（决定策略）**：`k68-src` 是 **vivo Y33s 的 vendor drop**（k68v1_64 / PD1934F_EX），
移植到 Y19；没有 Y19 原厂源码。前置**从未**在任何自制内核上出帧
⇒ 不是 bisect 中点，是 **bring-up/移植缺陷**。

**主机侧三连**：
1. DTB 出局：`w2-stock.img` 与 `m98.img` 的内嵌 DTB 逐字节相同
   （96,883 B，md5 `5b087009…`），且 repack 保留了 stock 的 dtb 段 ⇒ 运行时 DTB 就是 stock 的；
2. config 出局（§81：146 项差异，零项 camera/ISP/SENINF/clk/iommu/devapc/cmdq）；
3. `ISP_QUERY_BURSTQNUM` / `UPDATE_BURSTQNUM` 是 `#if 0` **空壳**（不 copy_to_user）——
   若 HAL 调用，它拿到的是 0。待裁决"HAL 是否调用"（加 printk 或 Ghidra 查 `0x80046b0d`）。

**出生影片（cqs3，20 ms）**：
- 前置上电后 **168 与 090/094 同时冻结在第一次提交**（168 只走 504→506 两槽）；
- 4.2 s 内影子停在"已装载、未消费"；+4233 ms 清一次（疑似 teardown），+4903 ms 重装，
  **+4923 ms 一帧完整落地**（`530=0x003dbcfe`、`53c=0x01010103`、168→第三槽）；
- ⇒ 通路是通的，**首帧提交/触发丢失**，HAL 等 DON 超时后 4.9 s 重试成功一次，
  再进 1–3 s 重试循环；DON 侧从未跟上。

**下一步**：DT-property 依赖审计（代码 `of_property_read_*` ↔ Y19 stock DTB），
优先命中"代码要、DTB 没有"的属性；再验 HAL 是否调 QUERY_BURSTQNUM。
