# 已知问题清单

> 更新于 2026-11-30。本文件只列**尚未解决**的问题；已修复项见 `docs/STATE.md`。

## 已修复（不再跟踪）

连接性内置、传感器事件结构、外放 AW87339、WiFi RSSI/速率、exFAT、
KVM、WebView/zygote 崩溃、插 USB 不识别充电、关机充电动画、
USB 拔线后仍显示已连接、电量/满电提示。

---

## P1 — 影响日常使用

### 1. eMMC CQ 超时（偶发开机卡在动画）

- **现象**：偶发开机卡在 bootanimation，`sys.boot_completed` 永不置位；
  此时 `/data` 写回卡死，`system_server` 卡在 `SettingsProvider`（D 状态）
- **证据**（内核日志，m267 `#41` 那次开机）：

  ```
  mmc0: Timeout error detected with device status 0x00000b00
  mmc0: mmc_blk_cmdq_err err = -110, data error, err tag = 6
  mmc0: mmc_blk_cmdq_reset_all: active_reqs = 0xe19ff
  mmc0: cmdq_reset
  [AUTOK]eMMC HS400 Tune
  ```

  单次开机出现 16 次（`t=11.7s~42.4s`，开机写盘高峰），正常情况下
  `cmdq_reset` + HS400 重训练能自愈；失败的那次请求悬空 → 全部 I/O 挂死。
- **硬件**：`mmc0:0001 hDEaP3 116 GiB`（三星 eMMC，HS400 + CQE）
- **判定**：非本项目改动引入——`msdc0` 节点与引脚驱动强度均与原厂 `stock.dtb` 一致
- **规避方案**：关闭 CQE（`drivers/mmc/host/mediatek/ComboA/sd.c` 的
  `check_enable_cqe()` 直接 `return 0`），走传统 MMC block 路径。
  **尚未出补丁验证**，代价是顺序吞吐略降
- **影响**：概率性开不了机，需要硬重启；这是目前最值得处理的一项

### 2. fpsgo 的 WARNING 刷屏

```
WARNING: CPU: 4 PID: 1515 at drivers/misc/mediatek/performance/fpsgo_v3/fbt/src/xgf.c:1441
fpsgo_comp2xgf_qudeq_notify+0x930/0x964
```

- 每帧刷一次 dmesg，仅日志噪音，不影响功能
- 方向：关闭 `CONFIG_MTK_FPSGO`，或修 `xgf.c` 的边界判断（代价：失去游戏帧率稳定）

### 3. 相机画质与功能未系统验证

- `dumpsys media.camera` 能看到 5 个 device，HAL 正常，但拍照/录像未与样张对比验证
- 早期调试残留过 P2 / DCP / 115→97 等画质问题，当时未收口
- 设备上保留了大量当时的调试工具（`cqs*` / `isr*` / `mipidump` 等）

---

## P2 — 功能扩展与近似项

### 4. 通话/免提的功放 profile 自动切换

- 现状：hook 只处理 music / off（`aw87xxx_pid_39_music.bin` / `off.bin`）
- 缺失：通话免提应切 `voice.bin`；听筒走 codec RCV 不经功放，无需处理
- 影响：仅音色，非功能缺陷

### 5. 电量逻辑中的近似实现

原厂逐行实现所需的输入在开源包里不存在，以下为等价近似（详见 `docs/VIVO_FG_REVERSE.md` §12）：

| 项 | 原厂 | 我们 |
|---|---|---|
| IR 补偿 | `compensate_battery_voltage()` 按电压查 R 表迭代 | 固定 100 mΩ |
| 漂移纠正 | 参考电压的比例响应 | 每次固定 1% |
| `meter_int_handler` | 未还原（在缺失的 provider 内） | 未实现 |

### 6. USB / PD 相关

- `usb/online` 恒为 0（`ac`/`charger` 正常，不影响充电）
- `ac type=Mains`，原厂是 `USB_PD`：无 PD 快速充电协商，只能普通充电

### 7. MISSING_LIST 中的 vivo 私有框架

原厂有、本树缺失的非音频符号（详见 `docs/MISSING_LIST.md`），主要前缀：

| 前缀 | 数量 | 说明 |
|---|---|---|
| `mt_` | 213 | MTK 平台私有 |
| `vts_` | 164 | 触摸屏自检（触摸实际可用） |
| `exfat_` | 72 | 已由 exfat-nofuse 替代 |
| `rsc_` | 61 | vivo 内存/性能框架 |
| `net_` | 56 | 网络私有接口 |
| `cms_` | 38 | vivo 私有 |
| `charge_` | 37 | 充电（充电实际正常） |
| `goodix_` | 29 | 指纹扩展（指纹实际可用） |
| `pem_` | 28 | vivo 电源管理 |
| `svp_` | 27 | 安全视频路径（DRM 视频） |
