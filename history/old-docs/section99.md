
---

## §99 m98：CQ 程序读取闭环（2026-11-19 深夜，iova 翻译落地）

内核 `4.14.186-gad7f38939-dirty #130`（23:28:50 CST），镜像 `/data/kbuild-y19/m98.img`
（md5 5b5d0e81e13e3d719f502e4572929f7b）；`kptools unpack` 当前 boot → 换 `Image` →
`repack` → `fastboot flash boot`（ramdisk/AVB 原样保留，Magisk 不变）。

### 99.1 工具：`/proc/y19cqd iova <hex> [len]`

`camera_isp.c` 新增：`iova <iova_hex> [len_hex]`，走 M4U
`m4u_mva_to_pa(NULL, 0, mva)`（mt6768 单域，`m4u_get_domain_by_port()` 恒返回 `gM4uDomain`），
逐页翻译后按原 `[CQD8]` 格式 dump；未映射打印 `UNMAPPED`。

实测：camtest 前摄 `0x4aa00000 → pa=0x95b4a000`；App 前摄 `0x4de00000 → pa=0x81506000`。
**ION 映射有建立延迟**：刚 open 时首次翻译可能 UNMAPPED，1 s 后重试即 MAPPED
（同一地址 0x4de00000 两次结果不同，勿据此下"未映射"结论）。

### 99.2 ★ 前摄 vs 后摄：CQ 程序逐指令相同（否定）

采样条件必须是 **vivo 相机 App**：camtest 打不开前摄，CQ 只剩全 NOP 模板
（200×{0x04004ffc, base−1MB} + terminator）——§47/§49 当年看到的"NOP 模板"正是这种失败会话。

| | 前摄（P1_SOF/DON=0） | 后摄（正常） |
|---|---|---|
| `0x168` | 0x4e000000 | 0x4e400000 |
| 描述符数 | 204 | 204 |
| 指令字（第 1/3/5… 字） | **0 处不同** | — |
| 数据字（第 2/4/6… 字） | 202 处不同，但恒等于 `(base−0x100000) \| (指令低 16 位)`，是自引用指针 | — |

⇒ **CQ 程序内容不是前后摄差异的原因**。STATUS 的"与后摄同槽逐字节对比"以**否定**收口；
§98.7"dump 第 2 条描述符看它等什么"在内容层没有信息。
描述符全部指向 `base−0x100000` ⇒ GCE 程序操作的是那块**影子缓冲**，不是 ISP 寄存器。

### 99.3 新线索：CQ_base−0x100000 的影子缓冲

- 前摄会话 0x4dd00000（=base−1MB）有 2 KB 非零：`0x008=0x82d4017d`、
  `0x168=0x4e000000`、`0x110/0x118/0x128=0x18000`… 形状像 CAM_A 寄存器镜像/TPIPE 影子；
- 后摄同位置 0x4e300000 全零；
- 随会话/回退变化，未定性（可能是回退后重用）。下一步在前摄停摆窗口内连抓两次。

### 99.4 危险：非会话窗口 `mmio` 读 CAM_A → DEVAPC panic（已复现）

后摄 camtest（**实际没开流**）窗口执行 `mmio 1a004160` → 设备重启；
`/sys/fs/pstore/dmesg-ramoops-0`：`devapc_violation_irq`，Vio Addr **0x1a004160**。
⇒ `mmio` 命令只能用于**正在出流**的会话；取 0x168 请走 `camdump`（HAL mmap）。
禁令应从"0x1A0 以上"扩展为"**非活动会话禁止读 CAM_A 0x160 以上**"。

### 99.5 现象补充

- 前摄 CQ base 在 App 会话内会换槽（0x4de00000/0x4e000000，步长 0x200000），
  不是永远冻结；冻结的是 PHY cqcnt/执行进度。
- App 前摄失败约 10 s 后**自动回退后摄**（`0x530` 变 0x00f2fffe）；采样必须在回退前。

### 99.6 下一步

1. 前摄停摆窗口抓 `CQ_base−0x100000` 影子 ×2（间隔 200 ms）+ `0x530/0x53c/0x0a4`：
   影子冻结 ⇒ 断点在 HAL 每帧提交/内核写影子；影子在动而引擎不执行 ⇒ 断点在 CQ 触发/GCE。
2. 全程用 `camdump` + `/proc/y19cqd iova`，禁止 `mmio` 直读。
3. 产物：`experiments/2026-11-19/m98/`（logs/notes/scripts）。
