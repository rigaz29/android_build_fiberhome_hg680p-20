#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

## Keylayout — remote IR Fiberhome (TODO Fase 12: petakan kode NEC sebenarnya)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/Vendor_0001_Product_0001.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/Vendor_0001_Product_0001.kl

## Init-Files — tambahkan di sini kalau butuh init.*.rc khas device
#PRODUCT_COPY_FILES += \
#    $(LOCAL_PATH)/init-files/init.hg680p.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.hg680p.rc

## GMS opsional — RAM cuma 2 GB, sediakan varian tanpa GApps
ifeq ($(WITH_GMS),true)
GMS_MAKEFILE = gms_minimal.mk
endif

## Inherit from the common tree product makefile
# gx.mk sudah membawa: product_launched_with_p.mk, non_ab_device.mk,
# device/amlogic/common/amlogic.mk, vendor/amlogic/gx-common/gx-common-vendor.mk,
# dan TARGET_AMLOGIC_SOC := gxl
$(call inherit-product, device/amlogic/gx-common/gx.mk)
