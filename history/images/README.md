# boot 镜像归档

原始 `.img` 有 64MB（boot 分区大小），压缩后约 12MB，所以仓库里只存 `.xz`。

## 使用前先解压

```bash
xz -dk m244_charger_voltage.img.xz          # 得到 .img，保留原 .xz
xz -dk *.img.xz                              # 批量解压
```

## 文件说明

| 文件 | 说明 |
|---|---|
| `m244_charger_voltage.img.xz` | **最终验证版**（内核 `#17`）。包含四处关机充电修复，实测动画和按键均正常 |
| `magisk_patch_ref.img.xz` | **真原厂 boot**（`#1 SMP PREEMPT Tue Aug 31 12:39:23 CST 2021`），用于 A/B 对照 |
| `boot_base.img.xz` | 打包用的基础镜像（解包 → 换 kernel → repack） |

## 刷入

```bash
xz -dk m244_charger_voltage.img.xz
fastboot flash boot m244_charger_voltage.img
fastboot reboot
```

## m244 包含的四处修复

| # | 修复 | 文件 |
|---|---|---|
| 1 | 充电模式下跳过 `mtk_charger` 初始化 | `mtk_charger.c` |
| 2 | `ac/online` 的 PMIC CHRDET 兜底 | `mtk_chg_type_det.c` |
| 3 | `current_now` 的 PMIC CHRDET 兜底 | `mtk_battery.c` |
| 4 | 补上原厂属性名 `charger_voltage` | `mtk_battery.c` |

详见 [`../../docs/CHARGER_MODE_HANG.md`](../../docs/CHARGER_MODE_HANG.md)
和 [`../../docs/KPOC_KEY_LOGIC.md`](../../docs/KPOC_KEY_LOGIC.md)。
