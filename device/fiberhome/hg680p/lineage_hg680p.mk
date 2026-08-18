#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Pola LineageOS 20 — mengikuti device/askey/deadpool branch lineage-20.
# Catatan: PRODUCT_IS_ATV baru dipakai di LineageOS 22.x, jangan ditambahkan di sini.
#

# Inherit some common AOSP stuff
$(call inherit-product, device/google/atv/products/atv_base.mk)

# Inherit some common Lineage stuff
$(call inherit-product, vendor/lineage/config/common_full_tv.mk)

# Inherit device configuration
$(call inherit-product, $(LOCAL_PATH)/device.mk)

## Device identifier. This must come after all inclusions
PRODUCT_BRAND        := Fiberhome
PRODUCT_DEVICE       := hg680p
PRODUCT_MANUFACTURER := fiberhome
PRODUCT_MODEL        := HG680P
PRODUCT_NAME         := lineage_hg680p
