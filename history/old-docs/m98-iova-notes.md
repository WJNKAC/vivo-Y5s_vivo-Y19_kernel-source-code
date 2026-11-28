# m98（2026-11-19 深夜）：CQ 程序读取闭环

状态：**已完成构建+刷机+第一次有效采样**；结论为否定（CQ 内容不是前摄失败原因）。

- 内核：`4.14.186-gad7f38939-dirty #130`，2026-11-19 23:28:50 CST
- 镜像：`/data/kbuild-y19/m98.img`（64MB，md5 5b5d0e81e13e3d719f502e4572929f7b）
- 构建日志：杨天 `/tmp/m98_iova_build.log`（DONE_RC=0）

## 1. 内核改动

`drivers/misc/mediatek/cameraisp/src/mt6768/camera_isp.c`：

- `/proc/y19cqd` 新增命令 `iova <iova_hex> [len_hex]`；
- 翻译走 M4U：`m4u_mva_to_pa(NULL, 0, mva)`（mt6768 单域，`m4u_get_domain_by_port` 恒返回 `gM4uDomain`）；
- 逐页翻译，未映射打印 `UNMAPPED`；命中则按原 `[CQD8]` 格式 dump。

刷机链：`kptools unpack boot_m97.img` → `cp Image kernel` → `kptools repack` →
`fastboot flash boot`（ramdisk/AVB 原样保留，Magisk 不变）。

## 2. 工具验证

| 会话 | IOVA | 结果 |
|---|---|---|
| camtest 前摄 | 0x4aa00000 | → pa=0x95b4a000 MAPPED，dump 正常 |
| App 前摄 | 0x4de00000 | 首次 UNMAPPED，1 s 后 → pa=0x81506000 MAPPED |
| App 前摄 | 0x4de01000 | UNMAPPED（CQ 只映射 1 页，0x650 够用） |

**注意**：ION 映射建立有延迟，刚 open 时首次翻译可能 UNMAPPED，重试即可。

## 3. ★ 前摄 vs 后摄：CQ 程序逐指令相同

采样条件：vivo 相机 App（**不是 camtest**，camtest 打不开前摄，CQ 停在全 NOP 模板）。

| | 前摄（P1_SOF/DON=0） | 后摄（正常出帧） |
|---|---|---|
| CQ base (0x168) | 0x4e000000 | 0x4e400000 |
| 字数 | 408 | 408 |
| 指令字（偶数字） | **204 条，0 处不同** | 同左 |
| 数据字（奇数字） | 202 处不同，但 = `(base−0x100000) \| (指令低16位)`，自引用指针 | 同左 |

⇒ **CQ 程序内容不是前后摄差异的原因**。STATUS 第 2 步（"与后摄同槽逐字节对比"）
以**否定**收口；§98.7 的"dump 第 2 条描述符看它等什么"也就没有内容层面的信息。

旁证：camtest 会话的 CQ 是 200×`{0x04004ffc, base−1MB}` + terminator 的全 NOP 模板
（open 失败、HAL 没写程序）；App 会话才有真程序。此前 §47/§49 观察到的"NOP 模板"
正是 **camtest/失败会话** 的形态，不是所有会话的常态。

## 4. 新线索：CQ_base−0x100000 的影子缓冲

- 前摄会话在 0x4dd00000（=base−1MB）dump 到 2 KB 非零：
  `0x008=0x82d4017d`、`0x168=0x4e000000`、`0x110/0x118/0x128=0x18000` …
  形状像 CAM_A 寄存器镜像 / TPIPE 影子。
- 后摄同位置 0x4e300000 全零。
- 未定性：该缓冲随会话/回退变化，可能是残余或回退后重用。
- 这解释了描述符为何都指向 base−1MB：**GCE 程序操作的是影子缓冲，不是 ISP 寄存器**。

## 5. 危险：非会话窗口 mmio 读 CAM_A 会 DEVAPC panic

- 用 `mmio 1a004160` 在后摄 camtest（**实际没开流**）窗口读寄存器 → 设备重启；
  `/sys/fs/pstore/dmesg-ramoops-0` 里 `devapc_violation_irq`，Vio Addr 0x1a004160。
- 结论：`/proc/y19cqd` 的 `mmio` 命令只可用于**正在出流**的会话；
  取 0x168 请走 `camdump`（HAL mmap）解析，不要在非会话窗口 ioremap CAM_A。
- 报告里已有 `0x1a004168` 的 DEVAPC 记录（行 2853）⇒ 禁令应从
  "0x1A0 以上" 扩展到 "**非活动会话禁止读 CAM_A 0x160 以上**"。

## 6. 现象补充

- 前摄 CQ base 在 App 会话内会换槽（0x4de00000 / 0x4e000000，步长 0x200000），
  不是永远冻结；冻结的是 PHY cqcnt / 执行进度。
- App 前摄失败约 10 s 后**自动回退到后摄**（0x530 变 0x00f2fffe）；
  所有前摄采样必须在回退前完成。

## 7. 下一步

1. 前摄停摆窗口内抓 `CQ_base−0x100000` 影子缓冲 ×2（间隔 200 ms）+ CAM_A
   `0x530/0x53c/0x0a4`，判定"影子是否每帧更新"。
2. 若影子冻结 ⇒ 断点在 HAL 每帧提交 / 内核写影子；
   若影子更新而引擎不执行 ⇒ 断点在 CQ 触发（0x160/0x164）或 GCE。
3. 全程避免 `mmio` 直读；用 `camdump` + `/proc/y19cqd iova` 组合。

## 8. 产物

- `logs/m98_cq_front.log` / `m98_cq_rear.log`：App 前摄/后摄 CQ 全量 dump
- `logs/m98_comp_front.log` / `m98_comp_rear.log`：base−1MB 影子缓冲 dump
- `logs/m98_camtest_front.log`：camtest 前摄（全 NOP 模板）对照
- `scripts/m98_probe_iova.sh` / `m98_probe_cq.sh` / `m98_cq_dump_app.sh`：设备端脚本
