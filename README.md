# android_build_fiberhome_hg680p-20

Rencana build **LineageOS 20 (Android 13, SDK 33)** varian **Android TV** untuk
**Fiberhome HG680P** — Amlogic S905X, keluarga GXL, board referensi p212,
2 GB RAM / 8 GB eMMC, Mali-450 (Utgard).

> ## Status: **rencana, belum dieksekusi**
>
> Belum ada `repo sync`, belum ada build, belum ada unit yang dites.
> Semua nilai konfigurasi sudah diverifikasi langsung dari tree LineageOS upstream —
> lihat [`ref/upstream-facts.md`](ref/upstream-facts.md).
>
> | | |
> |---|---|
> | Basis | `LineageOS/android` **`lineage-20.0`** |
> | Tree Amlogic | `device/amlogic/gx-common` **`lineage-20`** |
> | Kernel | `kernel/amlogic/linux-4.9-pie` **`lineage-20`** |
> | Blob | `TheMuppets/proprietary_vendor_amlogic_gx-common` **`lineage-20`** |
> | DTS basis | `gxl_p212_2g.dts` (sudah ada di kernel) |
> | Device tree | kerangka di [`device/fiberhome/hg680p/`](device/fiberhome/hg680p/) |

## Isi repo

| Path | Isi |
|---|---|
| [`PLAN.md`](PLAN.md) | Rencana 13 fase — dari cek kelayakan sampai rilis |
| [`HG680P-20.xml`](HG680P-20.xml) | Local manifest, siap disalin ke `.repo/local_manifests/` |
| [`device/fiberhome/hg680p/`](device/fiberhome/hg680p/) | Kerangka device tree |
| [`tools/`](tools/) | Skrip per fase: cek device, setup env, sync, build, dump DTB |
| [`ref/upstream-facts.md`](ref/upstream-facts.md) | Nilai upstream + cara verifikasi ulang |

## Mulai dari mana

```bash
# 1. Cek kelayakan unit (STB tersambung adb)
./tools/00-cek-device.sh

# 2. Siapkan mesin build
./tools/02-setup-env.sh

# 3. Sync source
./tools/03-sync.sh ~/hg680p

# 4. Salin kerangka device tree
cp -r device/fiberhome/hg680p ~/hg680p/device/fiberhome/hg680p

# 5. Build (baru berhasil setelah DTS di Fase 05 selesai)
./tools/04-build.sh ~/hg680p
```

## Tiga hal yang menentukan proyek ini

**1. Bootloader — gerbang di Fase 00.**
Sebelum menulis satu baris kode: pastikan burn mode terdeteksi dan Armbian dari SD
mau boot. Kalau eFuse secure boot aktif, semua kerja sesudahnya percuma.

**2. DTS — pekerjaan terberat, Fase 05.**
`gxl_p212_2g.dts` adalah basisnya, tapi board HG680P bukan board referensi Amlogic.
Yang harus di-diff: tabel partisi, timing DDR, ethernet PHY, node SDIO WiFi, IR/LED/GPIO,
audio.

**3. WiFi — tidak ada di upstream, Fase 06.**
LineageOS hanya menyediakan modul `rtl8822bs`, `rtl8822cs`, `dhd-driver`, dan
`rtk_btusb`. HG680P memakai RTL8189FS (casing hitam) atau RTL8188FU (casing putih) —
driver-nya harus di-port sendiri ke kernel 4.9.

## Urutan fase yang disarankan

```
00 → 01 → 02 → 03 → 04 → 05 → 07 → 08 → 09 → 11 → 06 → 10 → 12
```

WiFi (06) sengaja **setelah** bring-up (11): boot dulu pakai ethernet, jangan menebak
dua variabel sekaligus.

| Fase | Isi | Waktu wajar |
|---|---|---|
| 00 | Kelayakan device | 1 hari |
| 01 | Backup & jaring pengaman | 1 hari |
| 02 | Build environment | ½ hari |
| 03 | Sync sumber | ½ hari |
| 04 | Device tree | 2–3 hari |
| 05 | DTS kernel | **3 hari – 2 minggu** |
| 06 | WiFi & Bluetooth | 2 hari – 1 minggu |
| 07 | Blob proprietary | ½ hari |
| 08 | Build | ½ – 2 hari |
| 09 | Instalasi SD/USB (bring-up) | 2–3 hari |
| 10 | Instalasi permanen eMMC | 1–2 hari |
| 11 | Bring-up & debugging | **1–3 minggu** |
| 12 | Finishing & rilis | 3–7 hari |

**Total realistis: 4–8 minggu.**

## Batasan yang sudah diketahui

| Hal | Keterangan |
|---|---|
| Widevine | turun ke **L3** — Netflix & Disney+ hanya SD, permanen |
| Vulkan | tidak ada — Mali-450 Utgard |
| RAM | 2 GB — sediakan varian tanpa GApps |
| Ethernet | 100 Mbps, bukan gigabit |
| Plafon versi | `gx-common` berhenti di `lineage-22.1`, tidak ada jalur ke 23.x |

## Proyek terkait

- [`android_build_amlogic_stb`](https://github.com/rigaz29/android_build_amlogic_stb) —
  runbook umum porting LineageOS ke STB Amlogic, mencakup HG680P dan ZTE B860H V5
