# DEBUG_FS 导致的 WebView / zygote 崩溃修复

> 2026-11-28。症状：酷安登录页无限转圈、Via 浏览器无法加载网页，所有 WebView 页面失效。

## 一、症状

| 现象 | 说明 |
|---|---|
| 酷安首页推荐正常显示 | 原生渲染，不依赖 WebView 新特性 |
| 酷安登录页无限转圈 | WebView 页面加载不出来 |
| Via 浏览器无法加载 | 同样是 WebView 内核 |
| 换 WebView 版本无效 | 83 → 131 → 106 都试过 |

## 二、排查过程（走过的弯路）

| 假设 | 验证 | 结论 |
|---|---|---|
| WebView 版本太旧（83） | 升级到 131 | ❌ 仍崩 |
| 32/64 位不匹配 | 换 106（arm64+armv7 双架构） | ❌ 仍崩 |
| 签名不匹配（AOSP vs Google） | 换 `com.google.android.webview` | ✅ 装上但 ❌ 仍崩 |
| SELinux 策略 | `setenforce 0` | ❌ 仍崩 |
| 缺 Trichrome 库 | 从 OPPO 提取安装 | ✅ 装上了但 ❌ 仍崩 |

## 三、真正的线索

logcat 里反复出现：

```
F DEBUG : pid: 18398, name: webview_zygote  >>> webview_zygote <<<
F DEBUG : Abort message: 'JNI FatalError called: (zygote) Failed open(
          /sys/kernel/debug/tracing/trace_marker, 1): Permission denied'
```

`webview_zygote` 是 WebView 进程孵化器，它启动时尝试打开 `trace_marker`（用于 atrace 性能追踪），失败后直接 abort。

## 四、根因

**我们的内核开启了 `CONFIG_DEBUG_FS=y`，原厂是关闭的。**

```
原厂内核：CONFIG_DEBUG_FS 关闭
        → 没有 /sys/kernel/debug
        → 没有 trace_marker
        → zygote 的 atrace 静默降级
        → 不崩溃 ✅

我们的内核：CONFIG_DEBUG_FS=y
        → /sys/kernel/debug/tracing/trace_marker 存在（0222 root:root）
        → zygote 尝试 open(O_WRONLY)
        → 失败（SELinux 上下文 debugfs_trace_marker 不允许 zygote 访问）
        → JNI FatalError → abort → WebView 全部不可用 ❌
```

## 五、三方对照证据

| 内核 | DEBUG_FS | zygote 崩溃 | 说明 |
|---|---|---|---|
| 原厂 + Magisk（`magisk_patched-31100_3totA.img`） | 关闭 | 0 | 对照 |
| #129（我们早期，`boot_base.img`） | 关闭 | 0 | 对照 |
| #260（`m223.img`，稳定版） | **开启** | **2** | 问题版 |
| #263（修复版） | 关闭 | **0** | 修复后 |

## 六、修复方法

### 1. 关闭 CONFIG_DEBUG_FS

```bash
sed -i 's/^CONFIG_DEBUG_FS=y/# CONFIG_DEBUG_FS is not set/' .config
make ARCH=arm64 oldconfig < /dev/null
```

### 2. 给自定义 debugfs 调用加保护

`sound/soc/codecs/mt6358.c` 里我们自己加的 PMIC 调试接口：

```c
y19_reg_priv = priv;
#ifdef CONFIG_DEBUG_FS
	debugfs_create_file("y19_reg", 0200, NULL, NULL, &y19_reg_fops);
#endif
```

不加保护的话链接会报：

```
ld.lld: error: undefined symbol: debugfs_create_file
>>> referenced by mt6358.c:7824
```

## 七、验证结果

刷入 #263（由 APatch app 修补，`apatch_patched_11282_0.13.9_*.img`）后：

```
uname -v:   #263 SMP PREEMPT Sat Nov 28 22:17:42 CST 2026   ✅
dmesg | grep -c "KP ":  251                                  ✅ APatch 生效
ls /sys/kernel/debug:  No such file or directory             ✅ DEBUG_FS 已关
zygote 崩溃计数:  0                                           ✅ 不再崩溃
```

## 八、关键教训

1. **内核配置要向原厂看齐**，尤其是 `CONFIG_DEBUG_FS` 这种"看起来无害"的调试选项——它会改变系统可见的文件树，进而影响上层行为。
2. **WebView/zygote 崩溃不一定是 WebView 本身的问题**，先看 logcat 里的 `Abort message`。
3. **排查时先做原厂对照**——这次绕了很多弯，原因是把"我们的旧版"当成了"原厂"。
4. `debugfs_create_file()` 这类调用必须用 `#ifdef CONFIG_DEBUG_FS` 包住，否则关配置时链接失败。

## 九、相关文件

- `.config` — `# CONFIG_DEBUG_FS is not set`
- `sound/soc/codecs/mt6358.c` — 加了 `#ifdef CONFIG_DEBUG_FS` 保护
- 参考镜像：`history/images/magisk_patched-31100_3totA.img`（原厂对照）
