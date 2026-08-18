# Nilai terverifikasi dari upstream

Semua nilai di `PLAN.md` berasal dari sini. Tiap baris disertai cara memverifikasi
ulang, supaya tidak perlu percaya begitu saja — dan supaya mudah dicek lagi kalau
upstream berubah.

Diverifikasi: **18 Agustus 2026**.

---

## Branch

| Repo | Branch LineageOS 20 |
|---|---|
| `LineageOS/android` (manifest) | `lineage-20.0` |
| `LineageOS/android_vendor_lineage` | `lineage-20.0` |
| `LineageOS/android_device_amlogic_gx-common` | `lineage-20` |
| `LineageOS/android_device_amlogic_common` | `lineage-20` |
| `LineageOS/android_kernel_amlogic_linux-4.9-pie` | `lineage-20` |
| `LineageOS/android_hardware_amlogic_kernel-modules_*` | `lineage-20` |
| `TheMuppets/proprietary_vendor_amlogic_gx-common` | `lineage-20` |

```bash
curl -s "https://api.github.com/repos/LineageOS/android/branches?per_page=100" \
  | grep '"name"' | grep lineage-2
```

**Plafon GXL:** branch `gx-common` berhenti di `lineage-22.1`. Tidak ada `lineage-22.2`
maupun `lineage-23.x`.

---

## `device/amlogic/gx-common` — `BoardConfigCommon.mk`

| Variabel | Nilai |
|---|---|
| `TARGET_KERNEL_SOURCE` | `kernel/amlogic/linux-4.9-pie` |
| `TARGET_KERNEL_CONFIG` | `meson64_defconfig` |
| `TARGET_KERNEL_CLANG_COMPILE` | `false` |
| `TARGET_KERNEL_EXT_MODULE_ROOT` | `kernel/amlogic/kernel-modules` |
| `BOARD_SYSTEMIMAGE_PARTITION_SIZE` | `1342177280` |
| `BOARD_VENDORIMAGE_PARTITION_SIZE` | `268435456` |
| `BOARD_ODMIMAGE_PARTITION_SIZE` | `134217728` |
| `BOARD_BUILD_SYSTEM_ROOT_IMAGE` | `true` |
| `TARGET_USES_P_MODULES` | `true` |
| `SELINUX_IGNORE_NEVERALLOWS` | `true` |
| `VENDOR_SECURITY_PATCH` | `2019-04-05` |
| `SSI_PARTITIONS` | `system` |
| `TREBLE_PARTITIONS` | `odm vendor` |

Tidak ada `TARGET_BOOTDEVICE`, tidak ada `fstab.sdcard.amlogic` — itulah yang harus
di-backport dari `g12-common` (PLAN.md Fase 09).

```bash
curl -s https://raw.githubusercontent.com/LineageOS/android_device_amlogic_gx-common/lineage-20/BoardConfigCommon.mk
```

---

## `device/amlogic/common` — `BoardConfigAmlogic.mk`

| Variabel | Nilai |
|---|---|
| `BOARD_KERNEL_BASE` | `0x01078000` |
| `BOARD_KERNEL_IMAGE_NAME` | `Image.gz` |
| `BOARD_KERNEL_PAGESIZE` | `2048` |
| `BOARD_KERNEL_CMDLINE` (tambahan) | `androidboot.dtbo_idx=0 hdr_policy=1 otg_device=1` |
| `BOARD_BOOTIMAGE_PARTITION_SIZE` | `16777216` |
| `BOARD_RECOVERYIMAGE_PARTITION_SIZE` | `25165824` |
| `BOARD_DTBOIMG_PARTITION_SIZE` | `2097152` |
| `TARGET_NEEDS_DTBOIMAGE` | `true` |
| `TARGET_BOOTLOADER_IS_2ND` | `true` (kernel 4.9) |
| `TARGET_KERNEL_ARCH` | `arm64` |
| `BOARD_USES_METADATA_PARTITION` | `true` |
| `BOARD_AVB_ENABLE` | `true`, kunci `external/avb/test/data/testkey_rsa2048.pem` |
| `TARGET_RECOVERY_DENSITY` | `200dpi` |

---

## Pembuatan DTB

`device/amlogic/common/mkdtbimg.mk`:

- Mengambil `$(TARGET_DTB_NAME).dtb` dari
  `out/target/product/<device>/obj/KERNEL_OBJ/arch/arm64/boot/dts/amlogic/`
- Kalau `TARGET_DTB_NAME` berisi lebih dari satu nama, digabung jadi multi-DTB
  memakai `dtbToolAmlogic`
- Menambahkan footer AVB dengan nama partisi `dtb` (kernel 4.9) atau `dt` (5.4)
- DTB > 200 KB otomatis di-gzip

`device/amlogic/common/build/tasks/2ndbootloader.mk`: untuk SoC
`gxl gxm g12a g12b sm1 s4 t7 sc2`, **2nd bootloader di `boot.img` = image DTB**.
Itu sebabnya `TARGET_BOOTLOADER_IS_2ND := true`.

`mkdtboimg.mk`: `TARGET_DTBO_NAME ?= android_p_overlay_dt`.

---

## `gx.mk`

```
$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_p.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/non_ab_device.mk)
$(call inherit-product, device/amlogic/common/amlogic.mk)
$(call inherit-product, vendor/amlogic/gx-common/gx-common-vendor.mk)

TARGET_AMLOGIC_SOC ?= gxl
```

Sudah menyediakan paket audio, DRM, graphics (allocator/composer 2.x), power,
thermal, VNDK shim (`libaml_symbols`, `libutils-v32`), dan konfigurasi
`mesondisplay.cfg`.

---

## Cakupan `gx-common` (dari README-nya)

> A common tree for the following SoC's:
> - GXL — S805X/Y & S905X/L/D/W
> - GXM — S912
> - G12B — S922X/A311D (non-dynamic partition only)
>
> This tree utilizes a Amlogic-based Android 9 Linux 4.9 kernel.
> GXBB (S905) is unsupported.

**S905X termasuk GXL → HG680P didukung.**

---

## DTS tersedia di `linux-4.9-pie`

`arch/arm64/boot/dts/amlogic/`:

```
gxl_p212_1g.dts      gxl_p212_1g_hd.dts    gxl_p212_2g.dts
gxl_p230_2g.dts      gxl_p231_1g.dts       gxl_p231_2g.dts
```

**`gxl_p212_2g.dts` = basis HG680P.**

Alamat controller GXL (dari isi DTS):

| Node | Alamat |
|---|---|
| `sd_emmc_c: emmc@d0074000` | eMMC |
| `sd_emmc_b: sd@d0072000` | kartu SD |
| `sd_emmc_a: sdio@d0070000` | SDIO / WiFi |

---

## Modul WiFi yang ADA di upstream Amlogic

```
kernel-modules/rtl8822bs
kernel-modules/rtl8822cs
kernel-modules/dhd-driver     (Broadcom)
kernel-modules/rtk_btusb
```

**Tidak ada RTL8189FS maupun RTL8188FU** — dua chip yang dipakai HG680P. Ini yang
membuat Fase 06 jadi pekerjaan sendiri.

```bash
curl -s "https://api.github.com/search/repositories?q=org:LineageOS+kernel-modules+in:name&per_page=50" \
  | grep '"full_name"' | grep amlogic
```

---

## Pola makefile LineageOS 20

Dari `device/askey/deadpool` branch `lineage-20`:

```make
$(call inherit-product, device/google/atv/products/atv_base.mk)
$(call inherit-product, vendor/lineage/config/common_full_tv.mk)
$(call inherit-product, $(LOCAL_PATH)/device.mk)
```

`PRODUCT_IS_ATV := true` **hanya** muncul di branch 22.x — jangan dipakai di 20.

Target lunch LineageOS 20: `lineage_<codename>-userdebug`, tanpa sisipan release
config seperti `-bp1a-`.

---

## Yang belum diverifikasi langsung

Hal-hal berikut berasal dari komunitas dan **harus dicek di unit sendiri**:

| Klaim | Cara verifikasi |
|---|---|
| HG680P casing hitam = RTL8189FS, putih = RTL8188FU | buka casing, baca modul kaleng WiFi |
| HG680P tidak punya Bluetooth | cek modul dan `/proc/bus/input/devices` |
| Burn mode terbuka di semua unit | uji sendiri di Fase 00 |
| `aml_autoscript` dieksekusi u-boot stock | uji boot Armbian dari SD |
