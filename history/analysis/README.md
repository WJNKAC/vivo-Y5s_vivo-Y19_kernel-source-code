# 逆向分析产物

这个目录存放静态分析用的二进制和反汇编，方便复现和追溯。

| 文件 | 大小 | 说明 | 是否入库 |
|---|---|---|---|
| `kpoc_charger` | 11 KB | 原厂 `/system/bin/kpoc_charger`（关机充电动画的用户态程序） | ✅ |
| `kc.asm` | 244 KB | 上面那个程序的 Thumb-2 反汇编 | ✅ |
| `stock.dtb` | 95 KB | 原厂 boot 镜像里提取的设备树 | ✅ |
| `console-ramoops.txt` | 256 KB | 排查期间抓到的 pstore 崩溃日志 | ✅ |
| `stock.elf` | 35 MB | 原厂内核（用 vmlinux-to-elf 恢复符号后的 ELF） | ❌ 太大，本地保留 |

## 重新生成

### kc.asm（反汇编 kpoc_charger）

```bash
arm-linux-gnueabihf-objdump -d --disassembler-options=force-thumb \
    kpoc_charger > kc.asm
```

注意：
- `kpoc_charger` 是 **Thumb-2 编码**，不加 `force-thumb` 会得到一堆 `UNDEFINED instruction`
- `.text` 段的 VA 与文件偏移差 **0x1000**（VA 0x44fc = 文件 0x34fc）
- `.rodata` 段 VA == 文件偏移
- Thumb 下 `add rX, pc` 的 PC = `(指令地址 + 4) & ~3`

### stock.elf（恢复原厂符号）

```bash
./src/apatch/KernelPatch/tools/build/kptools unpack ../history/images/magisk_patch_ref.img
# 内核在解包出来的 kernel 文件里
vmlinux-to-elf kernel stock.elf
```

会输出类似：

```
Found kallsyms_names ... 56836 symbols
Applied 190879 relocations
kernel base = 0xffffff8008080000
```

## 已知的关键地址（kpoc_charger）

| 地址 | 内容 |
|---|---|
| `0x4504` | 入口（调用 `__libc_init(main, ...)`） |
| `0x4538` | `get_int_value()` —— 读 sysfs 文件取整数 |
| `0x4658` | 超时判断函数（内部调 `gettimeofday`） |
| `0x58e8` | `is_charging_source_available()` 的判断函数 |
| `0x5daa` | `mov.w r2, #8000` —— 动画时长 8000ms |
| `0x5db2` | 调用超时判断 |
| `0x5db8` | 超时后跳转到关屏分支 |
| `0x72c0` / `0x72d0` | PLT 里的 sleep 类函数 |
| `0x9e2c` | 全局标志（控制是否重新检测充电源） |

## 已提取的关键字符串地址

| 字符串 | VA |
|---|---|
| `/sys/class/power_supply/ac/online` | `0x28b0` |
| `/sys/devices/platform/battery/charger_voltage` | `0x2f7b` |
| `/sys/class/power_supply/battery/current_now` | `0x2a71` |
| `charging source not available` | `0x2d65` |
| `draw_with_interval` | `0x27a0` |
| `stop_backlight` | `0x2f23` |
| `pwrkeys` | `0x281c` |

## 相关文档

- [`../../docs/CHARGER_MODE_HANG.md`](../../docs/CHARGER_MODE_HANG.md) —— 关机充电动画的完整排查记录
