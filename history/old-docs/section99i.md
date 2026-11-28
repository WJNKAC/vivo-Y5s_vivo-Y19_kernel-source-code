
## §99.16 三处判读修正（2026-11-20 下午，代码 + 存档 census）

### (1) RAWCNT bit30=0 与 P1_DON 不矛盾——bit30 根本不在计数掩码里

`RAWCNT` 的计数点是：

```c
ErrStatus  = IrqStatus & IspInfo.IrqInfo.ErrMask[module][SIGNAL_INT];
WarnStatus = IrqStatus & IspInfo.IrqInfo.WarnMask[module][SIGNAL_INT];
for (b = 0; b < 32; b++) { if (ErrStatus & (1u<<b)) ...; if (WarnStatus & (1u<<b)) ... }
```

而 `SW_PASS1_DON_ST = (1L<<30)`，`INT_ST_MASK_CAM_ERR` 与 `INT_ST_MASK_CAM_WARN`
**都不含 bit30**（它们是 TG/CQ/AMX/RMX/BMX/BNR/LSC/DMA 的 err/warn 位）。
⇒ **RAWCNT bit30 恒 0 是构造使然，无信息量**；"bit30=0 vs P1_DON=19"的硬矛盾消解。
上一轮预注册的第一分支命中：计数点只在 err/warn 分支。

### (2) 五数口径纠正：272/19/685 是"累计"，不是 2.5 s 窗口

用出生影片（cqs3）的前摄段对齐 dmesg（`008==0x02d40175` 的 241 行，4.9 s）重算：

| 量 | 旧（错） | 新（窗口对齐） |
|---|---|---|
| 窗口 | 2.5 s（后续又累计） | 4.901 s（t0=1536573 ms, t1=1541474 ms） |
| `P1_SOF` | 272（109/s，超物理上限） | **147（30.0/s）** |
| `P1_DON` | 19 | **1**（就是 +4.9 s 那一次重试帧） |
| `int_err` | 685 | **395（≈80/s，每帧 2 条）** |
| `cam2` 线 | +374 / 2.5 s | 同一窗口重采：见 §99.14（线级健康） |

⇒ 109/s 的"超上限"是分母错；前摄真实是 **30 SOF/s、1 DON、每帧 2 条 err**。

### (3) ★ 0x090/0x094 不是"CTL 影子"，是 DCM 时钟门控**状态**寄存器

寄存器表（`camera_isp.c` 1235–1275）：

```
0x0080 CTL_RAW_DCM_DIS      0x0084 CTL_DMA_DCM_DIS      0x0088 CTL_TOP_DCM_DIS
0x0090 CTL_RAW_DCM_STATUS   0x0094 CTL_DMA_DCM_STATUS   0x0098 CTL_TOP_DCM_STATUS
```

⇒ `0x090`/`0x094` 是 **只读的 DCM（动态时钟门控）状态**，不是可写的影子，更不是 HAL 写的。
因此：

- §98 的"CTL 影子写入后不被消费"必须改写成"**DCM 状态显示流水线从未被解开时钟门控**"；
- stock 的"装载↔清"（0x01b82a02 ↔ 0x00200000）是**逐帧解开/恢复门控**；
  我们恒 0x00380200 = 只有少数模块被放行；
- 五位差异（`0x01b82a02 ^ 0x00380200 = 0x01802802`，bit 1/11/13/23/24；
  `0x094`：`0x02d00175 ^ 0x00d00175 = 0x02000000`，bit25）是**哪些 ISP 子模块没被 ungate**，
  不是"HAL 使能位写错"。谁决定 ungate（CQ 程序/驱动）需在 m99 打点里验。

### (4) census 判决：HAL **从不**调用 QUERY/UPDATE_BURSTQNUM

存档 ISPIO 日志（`cmd=0x... size=... ret=...`，共 8,000+ 条 SET_VIR_CQCNT）：

| ioctl | 数值 | 命中次数 |
|---|---|---|
| `ISP_QUERY_BURSTQNUM` | `0x80046b0d` | **0** |
| `ISP_UPDATE_BURSTQNUM` | `0x40046b0c` | **0** |
| `ISP_SET_VIR_CQCNT` | `0xc0046b2c` | **8,592** |

⇒ **`#if 0` 是死代码，burstqnum 假说出局**（后摄免疫问题也随之消失）。
焦点整体转到 `SET_VIR_CQCNT` 的语义与 payload。

### (5) SET_VIR_CQCNT payload 的首批观察（待 m99 打点确认）

存档日志里同一个 handler 打印的 `hw_module / count`：

```
hw_module:0  count = 108, 109, 110, 111, 112 …      ← 递增，像累计提交数
hw_module:1  count = 0xB4000000+108, +109, …        ← 带高位 tag，像"无效/另一字段"
```

两种可能，m99 打点必须区分：
(a) 结构体布局与我们假设的 `{u32 module; u32 count}` 不同（可能是 in/out 或 3 字段）；
(b) HAL 对 module 1 传的是带 tag 的值（如 0xB4000000 = 哨兵），module 0 才是真计数。

预注册：前置会话 vs 后摄会话各取 20 次 `SET_VIR_CQCNT` 的
`(module, count, 调用者线程, 时间)`，看"前置是否只走 module 1 / count 形态是否不同"。
若是，则"槽数/环几何由应答决定"假说重新上桌——但那不再是 burstqnum。
