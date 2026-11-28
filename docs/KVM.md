# MTK KVM 可行性验证与启用（Y19 / MT6768）

## 一、结论

**本机可以运行 KVM**，并且已实测通过：

```
kvm [1]: 16-bit VMID
kvm [1]: GICv3: no GICV resource entry
kvm [1]: disabling GICv2 emulation
kvm [1]: GIC system register CPU interface enabled
kvm [1]: vgic interrupt IRQ1
kvm [1]: Hyp mode initialized successfully      ← EL2 可用
```

`/proc/misc` 中出现 `232 kvm`，`/dev/kvm`（字符设备 10:232）可创建。

## 二、原理与前提

ARM64 上 KVM 需要一个 EL2（Hypervisor）级别的运行环境。手机能否跑 KVM，
取决于**启动时 EL2 有没有被固件占用**：

```
preloader (EL3) → LK → ATF/BL31 (EL3) → [GenieZone ?] → Linux Kernel (EL1)
```

- 若 preloader/ATF 加载了 **GenieZone（GZ）**，它就占据 EL2，KVM 无法安装 hyp
- 若没加载，CPU 从 EL2 进入内核，KVM 可用

MTK 从 **Android 12 时代**开始普遍加载 GZ，因此：
- **Android 11 及更早的 preloader**：大概率不加载 GZ → EL2 空闲 → KVM 可用
- **Android 12 及以后**：加载 GZ → EL2 被占 → KVM 不可用

## 三、本机判定过程（证据）

### 1. 分区与启动链

```
gz1/gz2 : 88 16 88 58 ... "gz"    各 16MB   ← GZ 镜像（存在于设备上）
lk      : 88 16 88 58 ... "lk"    5MB
tee1/2  : 88 16 88 58 ... "atf"   5MB      ← ATF（EL3）
```

### 2. ATF 里的 GZ 支持

`tee1` 中可检出：

```
(GZ CONFIGS = 0x%x
(GZ RESERVE MEM SIZE = 0x%x
(GZ EXEC START OFFSET = 0x%llx
(Booting from EL2!
plat/mediatek/common/mtk_smc_2_el2.c
mediatek_plat_sip_handler_hypervisor
(ICC_SRE_EL2:0x%lx
```

ATF 具备 GZ 能力，但**是否启动 GZ 由 preloader 传入的配置决定**。

### 3. preloader 对比（决定性证据）

| | 本机 preloader | 固件里的 Android 12 preloader |
|---|---|---|
| 来源 | eMMC boot0 | `VIVO_Y19_..._A_8.71.20...rar` |
| 源码路径 | `ap_11.0_pdpb` | `ap_IN_systemtest_12.0` |
| `geniezone/gz_init.c` | **不存在** | ✅ 存在 |
| `GZINIT` 字符串 | 无 | ✅ 有 |
| `%s] invalid 'gz' part length` | 无 | ✅ 有 |
| 结论 | **EL2 空闲** | EL2 被占 |

本机 preloader 里 EL2/EL3/hypervisor/GZ 相关字符串总数为 **0**
（唯一匹配 `level2_err` 的是 L2 cache，与 EL2 无关）。

> **重要：不要升级 preloader。** 升级到 Android 12 版本会加载 GZ，KVM 立即失效。

## 四、启用步骤

### 1. 内核配置

```
CONFIG_VIRTUALIZATION=y
CONFIG_KVM=y
CONFIG_KVM_ARM_HOST=y      (自动 select)
CONFIG_KVM_ARM_PMU=y       (自动 select)
CONFIG_VHOST_NET=y
CONFIG_VHOST_VSOCK=y
```

KVM 源码（`arch/arm64/kvm/` + `virt/kvm/`）在树里完整存在，与 OPPO MT6853
参考分支（同为 4.14.186）逐文件 md5 一致，无需移植。

### 2. 两个必要补丁

**(a) Windows 可用 kernel-irqchip=on —— 外层缓存属性**

`virt/kvm/arm/vgic/vgic-mmio-v3.c` → `vgic_sanitise_outer_cacheability()`：

```c
	default:
-		return GIC_BASER_CACHE_nC;
+		return GIC_BASER_CACHE_SameAsInner;
```

原因：PENDBASER/PROPBASER 定义的 LPI 表外层缓存模式，Windows on ARM 只接受
SameAsInner 或 RaWaWb；主线在 5.9 才修复（Alexander Graf 的补丁）。
不打这个补丁，Windows 只能用 `kernel-irqchip=off` 启动，性能差很多。

**(b) 防止虚拟机不定时崩溃 —— stage-2 读权限检查**

`virt/kvm/arm/mmu.c` → `user_mem_abort()`：

```c
-	if (fault_status == FSC_PERM && !write_fault) {
-		kvm_err("Unexpected L2 read permission error\n");
-		return -EFAULT;
-	}
```

原因：L1 把只写映射升级为读写但未刷 TLB 时，stage-2 会产生真实的读故障，
原检查把它当成致命错误，导致虚拟机崩溃。

### 3. 可选（无实际影响）

ITS 的 `full reset is not supported` 警告需要补 `KVM_DEV_ARM_ITS_CTRL_RESET`，
但只是警告，不影响功能。

## 五、使用建议（来自社区实践）

- **启动绑核**：异构 CPU 先 `taskset -c <大核>` 启动 QEMU，起来后再放开全核
- **防后台杀**：
  ```bash
  dumpsys deviceidle disable
  echo yes > /sys/power/wake_lock
  ```
- **性能**：配合补丁 (a) 使用 `kernel-irqchip=on`
- **GPU**：KVM 无 GPU 加速，只能上上网看视频；virtio-gpu 可用但压力大

## 六、验证清单

| 检查 | 命令 | 预期 |
|---|---|---|
| KVM 初始化 | `dmesg \| grep kvm` | `Hyp mode initialized successfully` |
| 设备节点 | `ls -l /dev/kvm` | `crw------- 10, 232` |
| 杂项设备 | `grep kvm /proc/misc` | `232 kvm` |
| 虚拟机测试 | qemu-system-aarch64 / limbo | 能启动 guest |
