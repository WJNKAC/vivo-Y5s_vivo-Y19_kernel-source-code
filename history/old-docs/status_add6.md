
---

## 十一、2026-11-20 下午：三处判读修正 + census 判决

1. **RAWCNT bit30=0 不矛盾**：`SW_PASS1_DON_ST=(1<<30)` 不在 `INT_ST_MASK_CAM_ERR/WARN`
   里，RAWCNT 只数 err/warn 掩码位 ⇒ bit30 恒 0 是构造使然，无信息量。
2. **五数口径纠正**：用出生影片对齐 dmesg（前摄 4.901 s）重算
   → `SOF=147(30.0/s) / DON=1 / ERR=395(~80/s)`；旧 "272/19/685" 是累计值，
   "109/s 超物理上限"是分母错。
3. **0x090/0x094 重新定性**：它们是 `CTL_RAW_DCM_STATUS` / `CTL_DMA_DCM_STATUS`
   （DCM 时钟门控**状态**，只读），不是"CTL 影子"、不是 HAL 写的。
   ⇒ §98 的"影子写入不被消费"改写为"**流水线从未被解开时钟门控**"；
   五位差异（bit1/11/13/23/24、bit25）是"哪些 ISP 子模块没被 ungate"。
4. **census 判决**：存档 ISPIO 日志里 `QUERY_BURSTQNUM(0x80046b0d)=0 次`、
   `UPDATE_BURSTQNUM(0x40046b0c)=0 次`、`SET_VIR_CQCNT(0xc0046b2c)=8,592 次`
   ⇒ **burstqnum 假说出局**（HAL 从不问）。
5. **SET_VIR_CQCNT payload 首批观察**：`hw_module:0` 的 count 递增（108,109,…），
   `hw_module:1` 的值为 `0xB4000000+n`。需 m99 打点区分"结构体布局不同"还是
   "module 1 是哨兵/另一字段"。

ISP 驱动是 **obj-y 内建**（`cameraisp/Makefile`），没有"内核换 stock 模块"的二分路径。
