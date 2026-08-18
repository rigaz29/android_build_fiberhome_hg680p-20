# LineageOS 20 untuk Fiberhome HG680P — Rencana Lengkap

**Device:** Fiberhome HG680P · Amlogic **S905X** · keluarga **GXL** · board referensi **p212** · 2 GB RAM / 8 GB eMMC · Mali-450 (Utgard)
**Target:** LineageOS 20 (Android 13, SDK 33), varian **Android TV**
**Kernel:** Amlogic Linux **4.9-pie**, defconfig `meson64_defconfig`

Semua nilai konfigurasi di dokumen ini diambil langsung dari tree LineageOS upstream.
Lihat [`ref/upstream-facts.md`](ref/upstream-facts.md) untuk daftar nilai dan cara
memverifikasi ulang.

---

## Ringkasan keputusan

| Keputusan | Nilai | Alasan |
|---|---|---|
| Versi | LineageOS 20 | `gx-common` berhenti di `lineage-22.1`; 20 paling banyak dipakai di keluarga GXL |
| Branch manifest | `lineage-20.0` | penamaan repo `LineageOS/android` |
| Branch tree Amlogic | `lineage-20` | **tanpa** `.0` — penamaan berbeda, sering bikin `repo sync` gagal |
| Varian | Android TV | `atv_base.mk` + `common_full_tv.mk` |
| Common tree | `device/amlogic/gx-common` | resmi mendukung GXL S905X |
| Blob | `TheMuppets/proprietary_vendor_amlogic_gx-common` | generic Amlogic era Pie, tidak perlu extract dari stock |
| Partisi | legacy, non-A/B | GXL tidak pakai dynamic partitions |
| Instalasi awal | boot dari SD/USB | non-destruktif, eMMC stock utuh |
| Instalasi final | USB Burning Tool | permanen |

### Yang sudah tersedia upstream

| Komponen | Repo | Branch |
|---|---|---|
| Common tree | `LineageOS/android_device_amlogic_gx-common` | `lineage-20` |
| Common Amlogic | `LineageOS/android_device_amlogic_common` | `lineage-20` |
| Kernel | `LineageOS/android_kernel_amlogic_linux-4.9-pie` | `lineage-20` |
| GPU | `..._kernel-modules_mali-driver` (`utgard`) | `lineage-20` |
| Media | `..._kernel-modules_media-pie` | `lineage-20` |
| TEE | `..._kernel-modules_optee-pie` | `lineage-20` |
| Blob | `TheMuppets/proprietary_vendor_amlogic_gx-common` | `lineage-20` |
| DTS board | `arch/arm64/boot/dts/amlogic/gxl_p212_2g.dts` | di kernel |

### Yang harus dikerjakan sendiri

| Pekerjaan | Bobot | Fase |
|---|---|---|
| DTS board HG680P | **berat** | 05 |
| Driver WiFi internal | **berat** | 06 |
| Device tree | ringan (menyalin pola) | 04 |
| Keylayout remote | ringan | 12 |
| Paket burn Amlogic | sedang | 10 |
| Backport boot SD/USB ke `gx-common` | sedang | 10 |

---

## Fase 00 — Kelayakan device

**Tujuan:** membuktikan STB mau menjalankan image yang bukan dari operator.

HG680P termasuk yang paling ramah: burn mode umumnya terbuka dan scene Armbian sudah
matang. Tetap harus diverifikasi di unit kamu sendiri.

### 1. Identifikasi unit

```bash
adb shell getprop | grep -E "ro.board.platform|ro.product.device|ro.product.model|ro.build.version.release"
adb shell ls -l /dev/block/by-name/
adb shell cat /proc/meminfo | head -1
adb shell cat /proc/cpuinfo | tail -20
```

Yang diharapkan:

| Properti | Nilai |
|---|---|
| `ro.board.platform` | `gxl` |
| RAM | ± 2 GB (`MemTotal` ± 2000000 kB) |
| CPU | 4 × Cortex-A53 |

Kalau `ro.board.platform` bukan `gxl`, unit kamu bukan S905X — dokumen ini tidak berlaku.

### 2. Catat varian casing dan chip WiFi

Ini menentukan Fase 06 dan **tidak bisa ditebak dari software**:

| Varian | Chip WiFi | Antarmuka |
|---|---|---|
| Casing **hitam** | RTL8189FS | SDIO |
| Casing **putih** | RTL8188FU | USB |

Buka casing dan baca tulisan di modul kaleng WiFi. Konfirmasi silang dengan:

```bash
adb shell lsmod
adb shell cat /proc/net/dev
adb shell ls /vendor/lib/modules /system/lib/modules 2>/dev/null
```

### 3. Uji burn mode

Kabel **USB A-to-A male**, colok ke port USB STB (coba keduanya). Tekan tombol reset
di lubang pinhole dengan tusuk gigi sambil menyalakan daya. Di Windows, USB Burning
Tool harus menampilkan **Connect success**.

### 4. Uji boot dari luar eMMC — gerbang sebenarnya

```
Tulis Armbian ke microSD → colok → nyalakan
```

Kalau Armbian boot, artinya u-boot menjalankan `s905_autoscript` dari kartu dan tidak
memaksa signature. Ini bukti paling murah bahwa device layak diporting.

> **Kalau Armbian tidak mau boot sama sekali dan burn mode juga tidak terdeteksi,
> hentikan proyek di unit ini.** Kemungkinan besar eFuse secure boot aktif.

**Checkpoint:** `ro.board.platform=gxl`, varian casing tercatat, burn mode terdeteksi,
Armbian dari SD boot.

---

## Fase 01 — Backup & jaring pengaman

**Tujuan:** apa pun yang rusak nanti, bisa dikembalikan ke kondisi pabrik.

> **Ini satu-satunya asuransi yang benar-benar bekerja.** Bukan SD boot, bukan
> "hati-hati". Tanpa dump eMMC, satu kesalahan flash bootloader = STB mati permanen.

### Dump lewat Armbian

```bash
# di Armbian yang sudah boot dari SD
lsblk
# eMMC biasanya mmcblk0 atau mmcblk1 — pastikan ukurannya ±8 GB dan BUKAN kartu SD

dd if=/dev/mmcblk1 of=/mnt/usb/hg680p-stock-full.img bs=8M status=progress
sync
sha256sum /mnt/usb/hg680p-stock-full.img | tee /mnt/usb/hg680p-stock-full.sha256

# area bootloader terpisah
dd if=/dev/mmcblk1boot0 of=/mnt/usb/hg680p-boot0.img
dd if=/dev/mmcblk1boot1 of=/mnt/usb/hg680p-boot1.img

# catatan layout
cat /proc/partitions > /mnt/usb/partitions.txt
ls -l /dev/block/by-name/ > /mnt/usb/by-name.txt 2>/dev/null
```

### Artefak lain yang wajib disimpan

| Artefak | Dipakai di |
|---|---|
| `dtb.img` dari partisi `dtb` | Fase 05 — bahan baku DTS |
| Foto PCB dua sisi resolusi tinggi | Fase 06 (chip WiFi), Fase 11 (pad UART) |
| Catatan chip WiFi dan ethernet PHY | Fase 05, 06 |
| Firmware stock `aml_upgrade_package.img` bila ada | Fase 10 — kerangka paket burn |

### Peralatan yang disiapkan sekarang, bukan nanti

- Kabel USB A-to-A male
- Tusuk gigi + pinset (short pad eMMC bila burn mode rewel)
- USB Burning Tool + driver WorldCup terpasang di Windows
- **Adaptor USB-TTL 3.3V** (CH340 / CP2102) — ini yang menentukan Fase 11

**Checkpoint:** dump penuh tersimpan di dua lokasi dengan checksum, dan **sudah pernah
sekali berhasil di-restore** lewat USB Burning Tool. Restore yang belum pernah diuji
bukan backup.

---

## Fase 02 — Build environment

| Sumber daya | Minimum | Nyaman |
|---|---|---|
| Disk | 300 GB | 500 GB SSD NVMe |
| RAM | 16 GB + 16 GB swap | 32 GB |
| CPU | 4 core | 12 core+ |
| OS | Ubuntu 22.04 | Ubuntu 24.04 |
| Build pertama | ± 6 jam | ± 1,5 jam |
| Build inkremental | 15 – 40 menit | |

```bash
sudo apt update && sudo apt install -y \
  bc bison build-essential ccache curl flex g++-multilib gcc-multilib \
  git git-lfs gnupg gperf imagemagick lib32readline-dev lib32z1-dev \
  libelf-dev liblz4-tool libsdl1.2-dev libssl-dev libxml2 libxml2-utils \
  lzop pngcrush rsync schedtool squashfs-tools xsltproc zip zlib1g-dev \
  python3 python-is-python3 device-tree-compiler android-sdk-libsparse-utils

mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo
echo 'export PATH=~/bin:$PATH'                >> ~/.bashrc
echo 'export USE_CCACHE=1'                    >> ~/.bashrc
echo 'export CCACHE_EXEC=/usr/bin/ccache'     >> ~/.bashrc
echo 'export CCACHE_DIR=~/.ccache'            >> ~/.bashrc
source ~/.bashrc

ccache -M 100G
ccache -o compression=true
```

Skrip siap pakai: [`tools/02-setup-env.sh`](tools/02-setup-env.sh)

**Checkpoint:** `repo --version` jalan, `ccache -s` menampilkan cache 100 GB.

---

## Fase 03 — Sync sumber

> **Perbedaan penamaan branch — penyebab kegagalan paling umum di fase ini.**
> Manifest `LineageOS/android` memakai **`lineage-20.0`**.
> Tree `device/amlogic/*`, `kernel/amlogic/*`, `hardware/amlogic/*`, dan blob
> TheMuppets memakai **`lineage-20`** tanpa `.0`.

```bash
mkdir -p ~/hg680p && cd ~/hg680p
repo init --git-lfs -u https://github.com/LineageOS/android.git -b lineage-20.0
```

Salin [`HG680P-20.xml`](HG680P-20.xml) ke `.repo/local_manifests/`:

```bash
mkdir -p .repo/local_manifests
cp /path/ke/HG680P-20.xml .repo/local_manifests/
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags
```

### Rantai dependensi yang ditarik otomatis

`gx-common/lineage.dependencies` menarik:

```
device/amlogic/common
kernel/amlogic/kernel-modules/mali-driver
kernel/amlogic/kernel-modules/media-pie
kernel/amlogic/kernel-modules/optee-pie
kernel/amlogic/linux-4.9-pie
```

Yang **tidak** otomatis dan harus ada di manifest lokal:

- device tree buatanmu (`device/fiberhome/hg680p`)
- blob (`vendor/amlogic/gx-common`)
- driver WiFi (Fase 06)

**Checkpoint:** `repo sync` bersih; `ls device/amlogic kernel/amlogic vendor/amlogic`
menampilkan semua tree.

---

## Fase 04 — Device tree

**Tujuan:** `breakfast hg680p` berhasil.

Kerangka lengkap sudah disiapkan di [`device/fiberhome/hg680p/`](device/fiberhome/hg680p/)
di repo ini — salin ke `device/fiberhome/hg680p` di pohon source, atau daftarkan
sebagai repo terpisah lewat manifest lokal.

### Struktur

```
device/fiberhome/hg680p/
├── AndroidProducts.mk        # menunjuk lineage_hg680p.mk
├── BoardConfig.mk            # DTB, partisi, WiFi, modul kernel
├── lineage_hg680p.mk         # identitas produk + inherit ATV
├── device.mk                 # paket tambahan + inherit gx.mk
├── extract-files.sh          # penarik blob khas device
├── setup-makefiles.sh
├── proprietary-files.txt
├── init-files/               # init.*.rc tambahan
├── keylayout/                # pemetaan remote IR
├── rro_overlays/             # overlay resolusi & overscan
└── sepolicy/vendor/
```

### Yang menentukan varian Android TV

Pola LineageOS 20 (mengikuti `device/askey/deadpool` di branch `lineage-20`):

```make
$(call inherit-product, device/google/atv/products/atv_base.mk)
$(call inherit-product, vendor/lineage/config/common_full_tv.mk)
$(call inherit-product, $(LOCAL_PATH)/device.mk)
```

Tanpa dua baris pertama kamu dapat UI tablet, bukan UI TV.
Catatan: `PRODUCT_IS_ATV := true` baru dipakai di LineageOS 22.x — **jangan** ditambahkan
di LineageOS 20.

### Yang diwarisi otomatis dari `gx-common`

Tidak perlu ditulis ulang di device tree kamu:

| Dari `BoardConfigCommon.mk` | Nilai |
|---|---|
| `TARGET_KERNEL_SOURCE` | `kernel/amlogic/linux-4.9-pie` |
| `TARGET_KERNEL_CONFIG` | `meson64_defconfig` |
| `TARGET_KERNEL_CLANG_COMPILE` | `false` |
| `BOARD_SYSTEMIMAGE_PARTITION_SIZE` | `1342177280` (1,28 GB) |
| `BOARD_VENDORIMAGE_PARTITION_SIZE` | `268435456` (256 MB) |
| `BOARD_ODMIMAGE_PARTITION_SIZE` | `134217728` (128 MB) |
| `BOARD_BUILD_SYSTEM_ROOT_IMAGE` | `true` |
| `TARGET_USES_P_MODULES` | `true` |
| `SELINUX_IGNORE_NEVERALLOWS` | `true` |
| `VENDOR_SECURITY_PATCH` | `2019-04-05` |

| Dari `common/BoardConfigAmlogic.mk` | Nilai |
|---|---|
| `BOARD_KERNEL_BASE` | `0x01078000` |
| `BOARD_KERNEL_IMAGE_NAME` | `Image.gz` |
| `BOARD_KERNEL_PAGESIZE` | `2048` |
| `BOARD_BOOTIMAGE_PARTITION_SIZE` | `16777216` (16 MB) |
| `BOARD_RECOVERYIMAGE_PARTITION_SIZE` | `25165824` (24 MB) |
| `BOARD_DTBOIMG_PARTITION_SIZE` | `2097152` (2 MB) |
| `TARGET_NEEDS_DTBOIMAGE` | `true` |
| `TARGET_BOOTLOADER_IS_2ND` | `true` (kernel 4.9) |
| cmdline tambahan | `androidboot.dtbo_idx=0 hdr_policy=1 otg_device=1` |
| AVB | aktif, **memakai testkey `external/avb`** |

| Dari `gx.mk` | Nilai |
|---|---|
| `TARGET_AMLOGIC_SOC` | `gxl` |
| basis produk | `product_launched_with_p.mk` + `non_ab_device.mk` |
| inherit lanjutan | `device/amlogic/common/amlogic.mk`, `vendor/amlogic/gx-common/gx-common-vendor.mk` |

> **Catatan AVB.** Common tree memakai kunci uji `external/avb/test/data/testkey_rsa2048.pem`.
> Untuk build eksperimen ini justru memudahkan. Ganti sebelum rilis publik (Fase 12).

**Checkpoint:** `source build/envsetup.sh && breakfast hg680p` selesai tanpa error.

---

## Fase 05 — DTS kernel

**Tujuan:** satu file DTS yang menggambarkan board HG680P, bukan board referensi Amlogic.

Fase paling menentukan dan paling memakan waktu. Kabar baiknya, board HG680P adalah
turunan **p212**, dan DTS-nya sudah ada di kernel LineageOS.

### DTS yang tersedia di `linux-4.9-pie`

```
arch/arm64/boot/dts/amlogic/
├── gxl_p212_1g.dts
├── gxl_p212_1g_hd.dts
├── gxl_p212_2g.dts          ← basis untuk HG680P (2 GB)
├── gxl_p230_2g.dts
├── gxl_p231_1g.dts
└── gxl_p231_2g.dts
```

### Ambil dan bongkar DTB stock

```bash
adb shell su -c 'dd if=/dev/block/dtb of=/sdcard/dtb.img'
adb pull /sdcard/dtb.img

xxd dtb.img | head -2      # cek magic: 'AML_DT' = container multi-DTB
```

Partisi `dtb` Amlogic biasanya **container multi-DTB** berisi beberapa DTB untuk
varian RAM berbeda. Pisahkan dulu, lalu:

```bash
dtc -I dtb -O dts -o stock.dts single.dtb
```

Skrip pembantu: [`tools/05-dump-dtb.sh`](tools/05-dump-dtb.sh)

### Yang harus di-diff

Urut dari yang paling sering bikin gagal boot:

| # | Blok | Akibat kalau salah |
|---|---|---|
| 1 | node `partitions` | Android tidak menemukan satu partisi pun |
| 2 | timing & kapasitas DDR | panic sangat awal, atau layar mati total |
| 3 | ethernet PHY (alamat MDIO, reset GPIO) | ethernet mati |
| 4 | `sd_emmc_a` / `sdio@d0070000` + GPIO power WiFi | WiFi tidak pernah muncul |
| 5 | IR receiver, LED, tombol reset | remote & indikator mati |
| 6 | node audio (I2S, SPDIF, HDMI) | tidak ada suara |

### Alamat controller GXL — hafalkan

| Node | Alamat | `androidboot.boot_devices` |
|---|---|---|
| eMMC | `emmc@d0074000` | `d0074000.emmc` |
| Kartu SD | `sd@d0072000` | `d0072000.sd` |
| SDIO (WiFi) | `sdio@d0070000` | — |

Nilai G12A (`ffe07000.emmc`, `ffe05000.sd2`) **tidak berlaku** di sini.

### Daftarkan DTS

1. Simpan sebagai `gxl_p212_2g_hg680p.dts` di direktori yang sama
2. Tambahkan ke `Makefile` kernel di direktori tersebut
3. Set di `BoardConfig.mk`:

```make
TARGET_DTB_NAME := gxl_p212_2g_hg680p
```

`device/amlogic/common/mkdtbimg.mk` akan menyalin `<nama>.dtb` hasil build kernel jadi
`dtb.img`, menambahkan footer AVB, dan — karena `TARGET_BOOTLOADER_IS_2ND := true` —
DTB itu juga dipasang sebagai **2nd bootloader di dalam `boot.img`**.

**Checkpoint:** DTS terkompilasi bersih, dan daftar partisi di dalamnya cocok persis
dengan `by-name` yang dicatat di Fase 00.

---

## Fase 06 — WiFi & Bluetooth

**Tujuan:** `wlan0` muncul dan bisa scan.

### Kenapa ini pekerjaan sendiri

Modul WiFi yang tersedia di upstream LineageOS untuk Amlogic hanya:

```
kernel-modules/rtl8822bs
kernel-modules/rtl8822cs
kernel-modules/dhd-driver      (Broadcom)
kernel-modules/rtk_btusb
```

HG680P tidak memakai satu pun dari itu.

### Langkah

1. **Pastikan chipnya** dari Fase 00 (buka casing, baca modul kaleng)
2. Ambil driver out-of-tree Realtek yang sesuai:
   - RTL8189FS (casing hitam, SDIO)
   - RTL8188FU (casing putih, USB)
3. Port ke kernel 4.9 — umumnya hanya perlu penyesuaian API `proc_ops`/`timer` ringan
4. Taruh di `kernel/amlogic/kernel-modules/<nama>/` dengan `kbuild` sendiri, mengikuti
   pola `rtl8822cs`
5. Daftarkan:

```make
TARGET_KERNEL_EXT_MODULES := \
    rtl8189fs:kbuild
```

6. Sisi HAL di `BoardConfig.mk`:

```make
BOARD_WLAN_DEVICE := realtek
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_rtl
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_rtl
WIFI_DRIVER_SOCKET_IFACE := wlan0
```

7. Firmware WiFi diletakkan sesuai `init.amlogic.wifi.rc` milik common tree

### Bluetooth

HG680P umumnya **tidak punya** Bluetooth. Kalau memang tidak ada:

```make
BOARD_HAVE_BLUETOOTH := false
```

Ini mencegah manifest dan HAL BT ikut dibangun dan gagal saat runtime.

> **Strategi build pertama: lewati fase ini dulu.**
> Build pertama tanpa WiFi sama sekali, andalkan ethernet 100 Mbps. Debugging driver
> WiFi di atas sistem yang belum pernah boot berarti menebak dua variabel sekaligus.

**Checkpoint:** `.ko` terbentuk, `lsmod` di device menampilkannya, `wlan0` muncul di
`ip link`.

---

## Fase 07 — Blob proprietary

**Tujuan:** HAL display, media, audio, dan TEE tersedia dalam versi yang cocok.

### Jalur utama — blob generic TheMuppets

```xml
<project name="TheMuppets/proprietary_vendor_amlogic_gx-common"
         path="vendor/amlogic/gx-common"
         remote="github" revision="lineage-20" />
```

Ini keuntungan terbesar HG680P dibanding STB lain: `gx-common` berisi blob **generic
Amlogic era Pie**, sudah dipakai oleh device GXL/GXM lain. Kamu **tidak perlu**
mengekstrak apa pun dari firmware Android 6 bawaan Fiberhome — yang memang tidak akan
cocok dengan kernel 4.9.

`gx.mk` sudah otomatis inherit `vendor/amlogic/gx-common/gx-common-vendor.mk`, dan
`BoardConfigCommon.mk` sudah include `BoardConfigVendor.mk`-nya. Tidak ada yang perlu
ditulis.

### Jalur tambahan — blob khas unit

Hanya untuk yang benar-benar khas HG680P:

- firmware & kalibrasi WiFi
- kunci HDCP (kalau ada dan mau dipertahankan)

```bash
cd device/fiberhome/hg680p
./extract-files.sh /path/ke/dump/stock
```

> **Kalau muncul crash berulang di `hwcomposer` atau `media.amlogic`,** penyebabnya
> hampir selalu campuran blob dari dua era berbeda — bukan device tree kamu.

**Checkpoint:** `vendor/amlogic/gx-common` terisi, `breakfast` tidak mengeluh soal
`BoardConfigVendor.mk`.

---

## Fase 08 — Build

```bash
cd ~/hg680p
source build/envsetup.sh
breakfast hg680p
lunch lineage_hg680p-userdebug

mka bacon -j$(nproc --all)      # paket zip lengkap
mka recoveryimage               # recovery untuk bring-up
```

LineageOS 20 memakai penamaan target `lineage_<codename>-userdebug` — **tanpa** sisipan
release config seperti `-bp1a-` yang baru dipakai di 22.x.

Skrip: [`tools/04-build.sh`](tools/04-build.sh)

### Keluaran yang diharapkan

```
out/target/product/hg680p/
├── boot.img          (≤ 16 MB, DTB ikut sebagai 2nd bootloader)
├── recovery.img      (≤ 24 MB)
├── dtb.img
├── dtbo.img          (≤ 2 MB)
├── system.img        (≤ 1,28 GB)
├── vendor.img        (≤ 256 MB)
├── odm.img           (≤ 128 MB)
└── lineage-20.0-*-UNOFFICIAL-hg680p.zip
```

### Error yang biasa muncul pertama kali

| Gejala | Penyebab | Perbaikan |
|---|---|---|
| Device tidak muncul di `lunch` | `AndroidProducts.mk` tidak menunjuk product makefile, atau `PRODUCT_NAME` ≠ nama file | samakan `lineage_hg680p.mk` dan `PRODUCT_NAME := lineage_hg680p` |
| `neverallow` SELinux | sepolicy vendor belum lengkap | `SELINUX_IGNORE_NEVERALLOWS := true` sudah aktif dari common; kalau tetap gagal, lengkapi `sepolicy/vendor` |
| DTB tidak ditemukan | `TARGET_DTB_NAME` tidak cocok nama file DTS, atau DTS belum di `Makefile` kernel | cek `out/target/product/hg680p/obj/KERNEL_OBJ/arch/arm64/boot/dts/amlogic/` |
| `system.img` melebihi partisi | terlalu banyak paket | kurangi di `device.mk`, atau naikkan `BOARD_SYSTEMIMAGE_PARTITION_SIZE` (ingat total eMMC 8 GB) |
| Kehabisan RAM saat linking | paralelisme terlalu tinggi | `mka bacon -j4` + tambah swap |
| Modul kernel eksternal gagal | `kbuild` salah path | cek `TARGET_KERNEL_EXT_MODULE_ROOT := kernel/amlogic/kernel-modules` |

**Checkpoint:** zip terbentuk, dan semua image di bawah batas partisi masing-masing.

---

## Fase 09 — Instalasi: boot dari SD atau USB (bring-up)

**Tujuan:** menjalankan hasil build tanpa menyentuh eMMC.

Ini jalur yang benar untuk percobaan pertama. eMMC stock tetap utuh, dan setiap
kegagalan cukup dibalas cabut kartu.

### Masalahnya: `gx-common` belum punya jalur ini

`device/amlogic/g12-common` menyediakan `fstab.sdcard.amlogic`, `fstab.usb.amlogic`,
dan varian `fstab_no_avb.*`, lengkap dengan blok pemilih di `BoardConfigCommon.mk`.
`gx-common` **hanya** punya `fstab.amlogic` dan `fstab_no_avb.amlogic`.

### Backport-nya

1. Salin pola blok pemilih dari `g12-common/BoardConfigCommon.mk`:

```make
ifeq ($(TARGET_BOOTDEVICE),usb)
  BOARD_KERNEL_CMDLINE += androidboot.boot_devices=ff500000.dwc3
else ifeq ($(TARGET_BOOTDEVICE),sdcard)
  BOARD_KERNEL_CMDLINE += androidboot.boot_devices=d0072000.sd
else
  BOARD_KERNEL_CMDLINE += androidboot.boot_devices=d0074000.emmc
endif
```

Perhatikan alamatnya sudah diganti ke nilai GXL (lihat Fase 05).

2. Buat `init-files/fstab.sdcard.amlogic` meniru punya `g12-common`: `/data` dan
   `/metadata` diarahkan ke partisi GPT di kartu (`mmcblk*p5`, `mmcblk*p2`), sisanya
   tetap node `by-name` Amlogic.

3. Arahkan `TARGET_RECOVERY_FSTAB` ke varian yang sesuai.

4. Untuk membuat u-boot membaca kartu **tanpa menulis eMMC**, taruh `aml_autoscript`
   di partisi FAT kartu — mekanisme yang sama persis dipakai multiboot Armbian.

> **Yang harus kamu verifikasi sendiri.** Di mode sdcard, entri `/boot`, `/dtbo`,
> `/misc`, `/recovery` masih memakai node `by-name` Amlogic. Cek ke mana node itu
> benar-benar resolve di unitmu sebelum menyimpulkan eMMC sama sekali tidak tersentuh.

> **Realita performa.** Android jauh lebih rakus random I/O daripada Armbian. Pakai
> kartu **A2**, jangan yang murah. Ini mode pengembangan, bukan mode pemakaian harian.

**Checkpoint:** device menyala dari kartu, dan ada output di serial console.

---

## Fase 10 — Instalasi: permanen ke eMMC

**Tujuan:** pemakaian sehari-hari dengan performa penuh.

### Jalur A — USB Burning Tool (instalasi pertama)

Perlu `aml_upgrade_package.img` berisi bootloader, DTB, dan semua image.

1. Ambil paket firmware stock sebagai **kerangka**
2. Bongkar dengan `imagepacker` di `hardware/amlogic/tools/imagepacker`
3. Ganti isinya dengan hasil build: `boot.img`, `recovery.img`, `dtb.img`,
   `system.img`, `vendor.img`, `odm.img`
4. Repack, flash lewat USB Burning Tool dengan **Erase flash** aktif supaya tabel
   partisi ikut diganti

> Sintaks `imagepacker` berbeda antar versi — baca langsung dari source-nya di
> `hardware/amlogic/tools/imagepacker`, jangan menyalin perintah dari forum.

### Jalur B — recovery sideload (semua update berikutnya)

```bash
adb reboot recovery
adb sideload out/target/product/hg680p/lineage-20.0-*-hg680p.zip
```

Baru bisa dipakai setelah LineageOS Recovery terpasang lewat Jalur A. Ini jalur normal
setelah instalasi pertama berhasil.

**Checkpoint:** device boot dari eMMC, `adb` jalan lewat ethernet.

---

## Fase 11 — Bring-up & debugging

**Tujuan:** dari layar gelap ke launcher Android TV.

### Serial console dulu — bukan opsional

Cari tiga atau empat pad bertanda **RX / TX / GND** di PCB. Pakai adaptor USB-TTL
**3.3V** (jangan 5V), buka pada **115200 8N1**.

```make
# BoardConfig.mk
WITH_CONSOLE := true
# menambahkan: console=ttyS0,115200 no_console_suspend ignore_loglevel
```

Tanpa serial kamu buta terhadap semua kegagalan sebelum `adbd` hidup — dan di situlah
mayoritas masalah bring-up terjadi. Dengan serial, sebagian besar masalah di tabel
bawah bisa didiagnosis dalam hitungan menit.

### Tabel gejala

| Gejala | Kemungkinan penyebab | Langkah |
|---|---|---|
| Layar gelap, serial diam total | DTB salah, atau timing DDR tidak cocok | kembali ke `gxl_p212_2g.dts` murni, ubah satu blok per percobaan |
| Serial jalan, panic saat mount | node `partitions` DTS ≠ layout eMMC, atau `boot_devices` salah | cocokkan dengan `by-name.txt` dari Fase 01 |
| Bootloop di logo | SELinux atau blob tidak cocok | `adb logcat` dari recovery; cari `avc: denied` dan crash HAL |
| UI muncul lalu berkedip | `hwcomposer` versi tidak cocok | samakan blob display dengan versi `gx-common` |
| Ethernet mati | alamat PHY atau reset GPIO di DTS | diff blok ethernet dengan `stock.dts` |
| Video patah-patah | modul `media-pie` tidak termuat | `lsmod`, cek urutan pemuatan modul |
| Tidak ada audio HDMI | node audio DTS tidak lengkap | salin blok audio dari `stock.dts`, bukan dari board referensi |
| UI berat / sering ANR | Mali-450 tanpa Vulkan + RAM 2 GB | matikan animasi, kurangi paket, pertimbangkan build tanpa GApps |

**Checkpoint:** launcher Android TV muncul di HDMI, `adb` jalan, `logcat` bersih dari
crash berulang.

---

## Fase 12 — Finishing & rilis

### Remote IR

Remote bawaan Fiberhome memakai kode NEC yang tidak dikenal Android. Buat keylayout
mengikuti pola `keylayout/Vendor_0001_Product_0001.kl`. Petakan minimal: empat arah,
OK, Back, Home, Menu, volume, power.

Kerangka: [`device/fiberhome/hg680p/keylayout/`](device/fiberhome/hg680p/keylayout/)

### Tampilan

- Overlay resolusi default, DPI, dan kompensasi overscan lewat `rro_overlays/`
- Set mode HDMI default **1080p60** — jangan 4K, supaya tidak ada unit yang boot ke
  layar kosong di TV lama

### Signing

```bash
./development/tools/make_key ~/.android-certs/releasekey '/CN=Lineage/'
# ulangi untuk platform, shared, media, networkstack
```

Common tree memakai testkey AVB dari `external/avb` — **ganti sebelum rilis publik.**

### Yang harus dijelaskan ke pemakai

| Hal | Keterangan |
|---|---|
| **Widevine L3** | kunci HDCP pabrik tidak ikut; Netflix & Disney+ hanya SD. Permanen, bukan bug |
| **Tanpa Vulkan** | Mali-450 Utgard; aplikasi yang mensyaratkan Vulkan tidak jalan |
| **RAM 2 GB** | sediakan varian tanpa GApps; GApps ATV menambah beban berat |
| **Sertifikasi hilang** | device tidak lagi Google-certified; sebagian aplikasi TV menolak jalan |
| **Plafon versi** | `gx-common` berhenti di `lineage-22.1`; tidak ada jalur ke 23.x |

**Checkpoint:** semua tombol remote berfungsi, resolusi benar sejak boot pertama, build
ditandatangani kunci sendiri, dan ada dokumentasi flash untuk orang lain.

---

## Estimasi waktu & risiko

| Fase | Waktu wajar | Risiko |
|---|---|---|
| 00–01 Kelayakan & backup | 1–2 hari | rendah untuk HG680P |
| 02–03 Environment & sync | 1 hari | bandwidth, source 200 GB+ |
| 04 Device tree | 2–3 hari | rendah — sebagian besar menyalin pola |
| 05 DTS | 3 hari – 2 minggu | **tertinggi** — di sini proyek biasanya mandek |
| 06 WiFi | 2 hari – 1 minggu | tinggi — tidak ada modul upstream |
| 07 Blob | ½ hari | rendah — blob generic tersedia |
| 08 Build | ½ – 2 hari | sedang |
| 09–10 Instalasi | 2–5 hari | sedang — backport SD boot |
| 11 Bring-up | 1–3 minggu | tinggi tanpa UART |
| 12 Finishing | 3–7 hari | rendah |

**Total realistis: 4 – 8 minggu** untuk satu orang yang sudah terbiasa build LineageOS.

### Urutan yang disarankan

```
00 → 01 → 02 → 03 → 04 → 05 → 07 → 08 → 09 → 11 → 06 → 10 → 12
```

Perhatikan **06 (WiFi) sengaja ditaruh setelah 11 (bring-up)**. Boot dulu pakai
ethernet; jangan menebak dua variabel sekaligus.
