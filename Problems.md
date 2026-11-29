# 已知问题清单（Problems）

> 更新于 2026-11-28。本文件只列**尚未解决**的问题；已修复项见 `docs/STATE.md`。

## 已修复（不再跟踪）

连接性内置、传感器事件结构、外放 AW87339 功放、WiFi RSSI/速率、exFAT、KVM（含两个 4.14 补丁）、TF 卡挂载、APatch 支持、**WebView/zygote 崩溃（CONFIG_DEBUG_FS，见 docs/DEBUGFS_FIX.md）**。

---

## P1 — 影响日常使用

### 1. fpsgo 的 WARNING 刷屏

```
WARNING: CPU: 4 PID: 1515 at drivers/misc/mediatek/performance/fpsgo_v3/fbt/src/xgf.c:1441
fpsgo_comp2xgf_qudeq_notify+0x930/0x964
```

- **现象**：dmesg 被该告警持续刷屏（每帧一次），严重干扰日志阅读与其他问题排查
- **影响**：仅日志噪音，不影响功能
- **方向**：fpsgo 是 MTK 的游戏性能框架；可考虑关闭 `CONFIG_MTK_FPSGO`，或修 xgf.c 的边界判断
- **代价**：关闭会失去游戏性能调优（fpsgo 的帧率稳定功能）

### 2. 相机画质与功能未验证

- **现象**：`dumpsys media.camera` 能看到 5 个 camera device，HAL 层正常，但实际拍照/录像未系统验证
- **历史背景**：早期调试残留过 P2 / DCP / 115→97 等画质相关问题（当时未收口）
- **方向**：需要实拍样张对比原厂才能定位是否仍有问题
- **备注**：设备上保留了大量当时的调试工具（`cqs*`/`isr*`/`mipidump` 等）

---

## P2 — 功能扩展

### 3. 通话/听筒的 profile 自动切换

- **现状**：功放 hook 只处理 music/off
  - 外放音乐 → `aw87xxx_pid_39_music.bin`
  - 停止 → `off.bin`
- **缺失**：通话免提应切 `voice.bin`、听筒（走 codec RCV，不经功放）无需处理
- **方向**：从 HAL 的 `vivo_ext_spk_mode`（Spk/Headphone/Receiver）或音频模式判断
- **影响**：仅音色微调，非功能缺陷

### 4. MISSING_LIST 中的 vivo 私有框架

原厂有、本树缺失的 1775 个非音频符号，主要是：

| 前缀 | 数量 | 说明 |
|---|---|---|
| `mt_` | 213 | MTK 平台私有 |
| `vts_` | 164 | 触摸屏自检（触摸实际可用） |
| `exfat_` | 72 | **已由 exfat-nofuse 替代** |
| `rsc_` | 61 | vivo 内存/性能框架 |
| `net_` | 56 | 网络私有接口 |
| `cms_` | 38 | vivo 私有 |
| `charge_` | 37 | 充电（充电实际正常） |
| `goodix_` | 29 | 指纹扩展（指纹实际可用） |
| `pem_` | 28 | vivo 电源管理 |
| `svp_` | 27 | 安全视频路径（DRM 视频） |
| `fuelsummary_` | 24 | 电池统计 |

- **影响**：核心功能（触摸/指纹/充电/相机 HAL）不依赖它们
- **风险点**：`svp_` 缺失可能影响 DRM 视频播放（未测）；`rsc_`/`pem_` 缺失可能影响某些省电策略（未测）

### 5. exFAT 实卡未验证

- **现状**：exfat 驱动已内置（`/proc/filesystems` 可见），但 TF 卡目前是 FAT32
- **方向**：用 exFAT 格式化的卡实测挂载

### 6. KVM 的 guest 未验证

- **现状**：Hyp mode 初始化成功、`/dev/kvm` 可用
- **方向**：用 QEMU/limbo 启动一个 guest 验证完整链路（含 `kernel-irqchip=on` 补丁效果）

---

## P3 — 实验与欠账

### 7. B 轨开机结果

- **内容**：自编 `wmt_drv.ko` 以模块方式加载到我们内核的验证
- **背景**：内置路线已成功，B 轨是模块路线的对照实验
- **状态**：多轮未执行

### 7.5 关机充电动画（已修复主体，残留小问题）

- **现象**：关机插充电器 → bootloader 警告 → 黑屏 → 警告 → 循环，充电动画不显示
- **已确认**：expdb 显示 `boot_reason(3)`=BR_WDT、`wdt_status 0x2` 累计 **69 次**，
  `[RGU] rst from: kernel` → 内核在充电模式挂死，被看门狗复位（不是主动关机）
- **原厂为何正常**：原厂内核**没有** `CONFIG_MTK_CHARGER`，走 vivo 自有充电框架
  （`VIVO_CHARGING_NEW_ARCH` 等），这些代码在我们的源码树里完全不存在
- **已尝试且无效**：注释/删除全部 KPOC 关机代码、关闭 `CONFIG_MTK_KERNEL_POWER_OFF_CHARGING`
- **后续**：需接串口或改用 pmsg 心跳定位挂死点
- **状态**：✅ 主体已修复。充电模式下跳过 `mtk_charger` 初始化（照抄 vivo `vts_core.c` 模式） + `ac/online` 退回读 PMIC CHRDET，动画已能显示（`m242_clean.img` / `#15`）
- **残留**：动画时长比原厂短、按键无法唤醒重显
- **详见**：`docs/CHARGER_MODE_HANG.md`

### 8. APatch 手动修补不可用

- **现状**：app 内修补正常，kptools 手动修补产物不被识别
- **记录**：见 `docs/APATCH.md`
- **结论**：属工具链协议差异，不是内核缺陷，无需修复

### 9. 构建环境依赖外部路径

- **现状**：`src/build/01-env.sh` 默认指向
  `/data/用户/项目/Kernel/Android-GKI/android12-5.10/.../clang-r383902`
- **影响**：换机器需改 `CLANG_DIR` 或 `apt install gcc-aarch64-linux-gnu`
- **备注**：connectivity 源码在 `src/vendor/` 与 `src/vivo_y19/.../connectivity/` 为真实目录复制（非符号链接），改源码时注意两处同步

---

## 排查优先级建议

1. **fpsgo 刷屏**（P1-1）—— 成本最低，收益是日志可读性
2. **exFAT 实卡**（P2-5）—— 一张卡即可验证
3. **KVM guest**（P2-6）—— 验证补丁价值
4. **相机实拍**（P1-2）—— 需要样张对比，成本较高
5. **通话 profile**（P2-3）—— 纯音质优化，可最后做

## 相关文档

- `docs/STATE.md` — 当前实现状态总览
- `docs/MISSING_LIST.md` — 缺失符号完整清单
- `docs/AUDIO_FIX.md` — 外放修复全过程
- `docs/KVM.md` — KVM 可行性与启用
- `docs/WIFI_RSSI.md` / `docs/EXFAT.md` / `docs/APATCH.md`
