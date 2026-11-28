# 内置 connectivity 驱动编译配方（Y19 / MT6768）

目标：让 wmt_drv / wlan 驱动以内核内置方式编译，使用我们内核的 ABI 偏移。

## 1. 源码链接（Makefile 期望的路径）
mkdir -p ~/k68/vendor/mediatek/kernel_modules/connectivity/wlan/core
ln -sfn ~/k68/samsung-conn/drivers/misc/mediatek/connectivity/wmt_drv          ~/k68/vendor/mediatek/kernel_modules/connectivity/common
ln -sfn ~/k68/samsung-conn/drivers/misc/mediatek/connectivity/wmt_chrdev_wifi  ~/k68/vendor/mediatek/kernel_modules/connectivity/wlan/adaptor
ln -sfn ~/k68/samsung-conn/drivers/misc/mediatek/connectivity/wlan_drv_gen4m   ~/k68/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
ln -sfn /home/desktop/k68/vendor ~/k68/src/drivers/misc/mediatek/vendor

## 2. 源码补丁
- wlan_drv_gen4m/Makefile 第 374 行插入：
  ccflags-y += -include $(src)/os/version.h
  （否则 NIC_DRIVER_MAJOR_VERSION 未定义）

## 3. 编译命令（两个变量必须走环境变量，不是 .config）
cd ~/k68
env CONFIG_WLAN_DRV_BUILD_IN=y CONFIG_MTK_TC10_FEATURE=y bash mk.sh -j8 Image

## 4. 验证点
- System.map 含 WMT_read / mtk_wcn_stp_send_data / wlanProbe
- Image 体积约 38.4 MB（原 35.9 MB）
- 开机 dmesg: CONSYS-HW-PWR-ON finish(0)、hwcode 0x6768、[Rom Patch] 三件
- /proc/modules 无 wmt_drv（内置接管）
- logcat "POLLIN(4) but read fail" 计数 = 0
- svc wifi enable 后 /sys/class/net/wlan0 出现，HIF 有收发

## 5. 未完成
- BT：bt_drv 仍是厂商模块，报 "CONFIG_MTK_COMBO_BT is not defined"；
  需要把 BT 驱动也内置（Makefile 第 133 行 obj-y += bt/ 被注释）

## 6. BT 内置（已完成）
- .config: CONFIG_MTK_COMBO_BT=y
- connectivity/Makefile 在 `# For BT built-in mode start @{` 之前加入：
        PATH_TO_BT_DRV      = vendor/mediatek/kernel_modules/connectivity/bt
        ABS_PATH_TO_BT_DRV  = $(srctree)/../$(PATH_TO_BT_DRV)
        $(shell unlink $(srctree)/$(src)/bt)
        $(shell ln -s $(ABS_PATH_TO_BT_DRV)      $(srctree)/$(src)/bt)
        obj-y += bt/
- 符号链接：~/k68/vendor/mediatek/kernel_modules/connectivity/bt -> samsung-conn/.../bt
- 验证：System.map 含 mtk_wcn_stp_btm_* / stp_btm_*；/dev/stpbt (192,0) 出现；
  dmesg 有 [connlog] bt_fw emi ring；BT HAL 服务在跑
- 待办：框架层启用蓝牙（shell 无 BLUETOOTH_ADMIN 权限，需 UI 打开）
