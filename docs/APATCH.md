# APatch / KernelPatch 集成记录

## 一、内核前提

| 要求 | 我们的配置 | 结论 |
|---|---|---|
| `CONFIG_KALLSYMS=y` | ✅ | 满足 |
| `CONFIG_KALLSYMS_ALL=y` | ✅ | 完整支持 |
| `CONFIG_MODULE_SIG` 关闭 | ✅（02-设置配置.sh 已关） | 对模块加载友好 |

## 二、结论：必须用 APatch app 内修补

**实测对比：**

| 修补方式 | 结果 |
|---|---|
| **APatch app 内修补** | ✅ 被识别，KernelPatch 正常加载，root 可用 |
| kptools 手动修补（自编 kpimg） | ❌ 不可识别，甚至启动失败（卡 preloader） |

原因：
1. kpimg 版本必须与 app（本例 0.13.9）严格匹配，自编的版本（0xd09）协议对不上
2. boot 的封装格式是 app 私有的，手动 `unpack → cp kernel → repack` 时补丁没真正进镜像
3. 手动的 kpimg 还要注意 `ANDROID=1`（否则 `config=linux,release`，Android 内核不兼容 → 启动失败）

## 三、正确流程（app 内修补）

1. 手机上安装 APatch 管理器
2. 管理器内选择 boot 镜像（设备当前使用的）进行修补
3. 产出：`/storage/emulated/0/Download/apatch_patched_<id>_<ver>_<tag>.img`
4. 刷入：
   ```bash
   fastboot flash boot /path/to/apatch_patched_*.img
   fastboot erase misc
   fastboot reboot
   ```
5. 验证：`dmesg | grep KP` 应出现 KernelPatch 的 banner：
   ```
   KP  _  __  ...  _
   KP Kernel pa: 40080000
   KP Kernel va: ffffff88f6a80000
   KP Kernel Version: 40eba
   ```

## 四、手动修补（不推荐，仅作技术记录）

自编工具链的过程与坑（供研究用）：

```bash
# 1) kptools（需补 preset.h 与 include 路径）
cd KernelPatch/tools
cp ../kernel/include/preset.h .
cmake -B build && cmake --build build -j8

# 2) kpimg（必须 ANDROID=1；需 -fno-pie；需清旧 .o）
cd ../kernel
find . -name "*.o" -delete
make ANDROID=1 TARGET_COMPILE=aarch64-linux-gnu- -j8

# 3) 修补
kptools -p -i Image -o Image.patched -k kpimg
```

修过的编译问题：
- `preset.h` 找不到 → 从 `kernel/include/` 复制到 `tools/`
- `is_trusted_manager_uid` 隐式声明 → 声明移出 `#ifdef ANDROID`
- `Unexpected GOT detected` → Makefile 加 `-fno-pie -fno-pic`，并手动删除旧 `.o`
- 不加 `ANDROID=1` 时 `config=linux,release`，刷入后卡在 preloader

## 五、当前设备状态

| 项 | 值 |
|---|---|
| 内核 | `#260`（我们编译的 m223）+ APatch 运行时补丁 |
| APatch | ✅ 生效（KP banner 出现、`/data/adb/ap` 完整） |
| root | ✅ `su` 可用 |
| 其他修复 | ✅ 音频/KVM/exFAT/RSSI 全部保留 |

## 六、注意

- `kptools -l -i <app生成的boot.img>` 查不到 `KP1158` 是**正常的**——app 的封装方式与 kptools 不同
- 判断 APatch 是否生效要看 **`dmesg | grep KP`**，不要看镜像字符串
- 已安装 Magisk 时两者可以共存（`/data/adb/magisk` 与 `/data/adb/ap` 并存），但 root 通道会由实际生效的内核补丁决定
