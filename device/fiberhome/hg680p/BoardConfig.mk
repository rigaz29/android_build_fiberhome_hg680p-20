#
# BoardConfig — Fiberhome HG680P (Amlogic S905X / GXL / board p212)
# SPDX-License-Identifier: Apache-2.0
#
# Nilai yang TIDAK perlu ditulis di sini karena sudah diwarisi dari
# device/amlogic/gx-common/BoardConfigCommon.mk:
#   TARGET_KERNEL_SOURCE          kernel/amlogic/linux-4.9-pie
#   TARGET_KERNEL_CONFIG          meson64_defconfig
#   TARGET_KERNEL_CLANG_COMPILE   false
#   BOARD_SYSTEMIMAGE_PARTITION_SIZE   1342177280
#   BOARD_VENDORIMAGE_PARTITION_SIZE    268435456
#   BOARD_ODMIMAGE_PARTITION_SIZE       134217728
#   BOARD_BUILD_SYSTEM_ROOT_IMAGE  true
#   SELINUX_IGNORE_NEVERALLOWS     true
# dan dari device/amlogic/common/BoardConfigAmlogic.mk:
#   BOARD_KERNEL_BASE 0x01078000, Image.gz, pagesize 2048,
#   boot 16 MB, recovery 24 MB, dtbo 2 MB, TARGET_BOOTLOADER_IS_2ND true
#

DEVICE_PATH := device/fiberhome/hg680p

## Bootloader
TARGET_BOOTLOADER_BOARD_NAME := hg680p

## DTB
# Nama file DTS (tanpa .dts) di
# kernel/amlogic/linux-4.9-pie/arch/arm64/boot/dts/amlogic/
# Basis: gxl_p212_2g.dts — lihat PLAN.md Fase 05.
TARGET_DTB_NAME := gxl_p212_2g_hg680p

## Kernel modules
# TODO Fase 06 — driver WiFi belum ada di upstream.
#   casing hitam : RTL8189FS (SDIO)
#   casing putih : RTL8188FU (USB)
# Biarkan kosong untuk build pertama; pakai ethernet dulu.
#TARGET_KERNEL_EXT_MODULES := \
#    rtl8189fs:kbuild

## Boot device
# Kosongkan (default eMMC) untuk instalasi permanen.
# Isi "sdcard" atau "usb" untuk bring-up non-destruktif — TAPI blok pemilihnya
# belum ada di gx-common, harus di-backport dulu. Lihat PLAN.md Fase 09.
#TARGET_BOOTDEVICE := sdcard

## Bluetooth
# HG680P umumnya tidak punya Bluetooth. Set false supaya HAL BT tidak dibangun.
BOARD_HAVE_BLUETOOTH := false

## Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

## SELinux
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

## Serial console — WAJIB aktif selama bring-up (PLAN.md Fase 11)
WITH_CONSOLE := true

## Wi-Fi — aktifkan bersamaan dengan TARGET_KERNEL_EXT_MODULES di Fase 06
#BOARD_WLAN_DEVICE := realtek
#BOARD_WPA_SUPPLICANT_DRIVER := NL80211
#WPA_SUPPLICANT_VERSION := VER_0_8_X
#BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_rtl
#BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_rtl
#WIFI_DRIVER_SOCKET_IFACE := wlan0

## Include the common tree BoardConfig makefile
include device/amlogic/gx-common/BoardConfigCommon.mk
