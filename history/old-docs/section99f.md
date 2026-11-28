
### 99.12 主机侧三连（不碰设备）：DTB 出局、config 出局、QUERY_BURSTQNUM 是空壳

**(a) DTB 出局，且是机制级出局。** 从 `w2-stock.img` 与 `m98.img` 各解出内嵌 DTB：

```
w2-stock.img  dtb=96,883 B  md5 5b0870092b1a4fb7d01663cf784d2143
m98.img       dtb=96,883 B  md5 5b0870092b1a4fb7d01663cf784d2143   ← 逐字节相同
```

而且 repack 只换 kernel、**保留原 dtb 段**——运行时 DTB 就是 stock 的 DTB，
内核内置 dtb 根本没被 bootloader 使用。DT 差异 = 0。

**(b) config 已由 §81 排除**：146 项差异，零项落在 camera/ISP/SENINF/clk/iommu/devapc/cmdq。

**(c) `ISP_QUERY_BURSTQNUM` / `ISP_UPDATE_BURSTQNUM` 是空壳：**

```c
case ISP_QUERY_BURSTQNUM:
#if 0 /* QQ, remove later */
    ... copy_to_user((void *)Param, &burstQNum, sizeof(unsigned int)) ...
#endif
    break;
```

不 `copy_to_user`、不改返回值 ⇒ HAL 的用户缓冲原样（大概率 0）。
若 HAL 真调过它，拿到的就是 0——与"stock 6 槽轮转、我们第 3 槽后停"同形。
**待裁决**：HAL 是否调用（tracefs 无 kprobe_events；下一步在 case 里加一行 printk，
或用 Ghidra 查 `_IOR('k',13,int)=0x80046b0d` 的引用）。

### 99.13 基线判定（决定策略）

- `k68-src` = **vivo Y33s 的 4.14.186 vendor drop**（`CONFIG_ARCH_MTK_PROJECT="k68v1_64"`，
  板级 `k68v1_64_PD1934F_EX.dts`，98,417 项），移植到 Y19（m92 的 `cam*_vcamX-supply`
  就是移植痕）。**没有 Y19 原厂源码树** ⇒ 不存在"与 stock 同源"的源 diff。
- 前置在**任何一版自制内核上都没出过帧**（m91 i2c NACK → m92–94 供电/ALIVE →
  m97/98 SENINF 满帧但 TG 无数据）⇒ **不是 bisect 中点，是 bring-up 缺陷**。
- 因此增量的主项是"**Y33s 源码 + Y19 stock DTB/二进制的行为差**"，
  下一刀应打在"代码读取、但 Y19 DTB 没有/不同"的 DT 属性上（DT-property 依赖审计），
  而不是继续逐函数 Ghidra。
