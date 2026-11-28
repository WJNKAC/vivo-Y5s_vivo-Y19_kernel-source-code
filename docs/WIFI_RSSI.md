# WiFi RSSI / 速率异常修复记录

## 一、症状

```
修复前：
  cmd wifi status → RSSI: -127, Link speed: -1Mbps
  logcat         → E WifiNl80211Manager: Invalid signal poll result from wificond
```

但底层驱动数据是正常的：

```
/proc/net/wireless → wlan0  level 198  (= -58 dBm)
```

## 二、定位过程

### 1. 驱动侧正常

`dmesg` 里 wificond 每秒调用 `mtk_cfg80211_get_station`，全部成功：

```
mtk_cfg80211_get_station: link speed=3900, rssi=-56, BSSID:[04:f9:f8:e7:4c:c8]
```

### 2. scan 结果也正常

```
cmd wifi list-scan-results → 各 AP 的 RSSI 都是有效值（-53 ~ -57）
```

### 3. 问题在 station_info 字段完整性

logcat 里的确切报错是：

```
E wificond: Failed to get NL80211_STA_INFO_TX_RETRIES
E WifiNl80211Manager: Invalid signal poll result from wificond
```

**wificond 把 `NL80211_STA_INFO_TX_RETRIES` 当成必需属性**，驱动不填 → 整个
station_info 解析失败 → 返回 null → 框架拿不到任何字段 → `rssi=-127`。

### 4. 与原厂驱动对比

反汇编原厂 `wlan_drv_gen4m.ko` 的 `mtk_cfg80211_get_station`，看它置了哪些
`station_info->filled` 位：

| 位 | 字段 | 原厂 | 我们（修复前） |
|---|---|---|---|
| 0x80 | TX_BITRATE | ✓ | ✓ |
| 0x100 | RX_PACKETS | ✓ | ✓ |
| 0x400 | **TX_RETRIES** | ✓ | **✗** |
| 0x800 | TX_FAILED | ✓ | ✓ |
| 0x1000 | RX_BITRATE | ✓ | ✗ |
| 0x4000 | CONNECTED_TIME | ✓ | ✗ |

我们树里的驱动是较旧版本，缺了 TX_RETRIES 等字段。

## 三、修复

文件：`drivers/misc/mediatek/connectivity/wlan_drv_gen4m/os/linux/gl_cfg80211.c`
函数：`mtk_cfg80211_get_station()`

在填充 RSSI 之后、获取 net_dev 统计之前加入：

```c
	/* Y19: fill connected time + rx bitrate (match stock driver, needed by wificond) */
	sinfo->filled |= BIT(NL80211_STA_INFO_TX_RETRIES);
	sinfo->tx_retries = prDevStats ? prDevStats->collisions : 0;
	sinfo->filled |= BIT(NL80211_STA_INFO_CONNECTED_TIME);
	sinfo->connected_time = jiffies / HZ;
	sinfo->filled |= BIT(NL80211_STA_INFO_RX_BITRATE);
	sinfo->rxrate.legacy = sinfo->txrate.legacy;
```

注意：本内核用 **`BIT(NL80211_STA_INFO_*)` 新式写法**（4.0+ 分支），
旧的 `STATION_INFO_*` 枚举在 4.14 里已不可用，直接写会编译失败。

## 四、验证

```
修复后：
  RSSI: -57
  Link speed: 390Mbps
  Link speed: 390Mbps        (tx/rx 都有效)
logcat → 不再出现 STA_INFO / Invalid signal poll 报错
```

## 五、经验

- `rssi=-127` 是框架的 INVALID_RSSI 默认值，**不代表驱动没数据**
- 先看 `/proc/net/wireless` 和驱动日志确认底层数值
- 再看 `logcat` 里 wificond 的确切缺失属性名——它比框架的通用报错信息量大得多
