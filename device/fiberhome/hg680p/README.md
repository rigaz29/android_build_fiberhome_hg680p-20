# device/fiberhome/hg680p

Kerangka device tree LineageOS 20 untuk Fiberhome HG680P (Amlogic S905X / GXL / p212).

**Ini kerangka, bukan device tree yang sudah jalan.** Tiga hal harus diisi sebelum
bisa boot — lihat `PLAN.md` di root repo.

## Yang masih TODO

| Berkas | Yang kurang | Fase |
|---|---|---|
| `BoardConfig.mk` → `TARGET_DTB_NAME` | DTS `gxl_p212_2g_hg680p.dts` belum dibuat | 05 |
| `BoardConfig.mk` → `TARGET_KERNEL_EXT_MODULES` | driver WiFi belum ada di upstream | 06 |
| `keylayout/*.kl` | scancode masih kerangka, belum kode NEC asli | 12 |
| `proprietary-files.txt` | kosong — isi hanya blob khas unit | 07 |
| `sepolicy/vendor/` | kosong sampai ada denial nyata | 11 |
| `rro_overlays/` | resolusi & overscan | 12 |

## Cara pakai

```bash
# di dalam pohon source LineageOS 20
cp -r device/fiberhome/hg680p <SOURCE>/device/fiberhome/hg680p

source build/envsetup.sh
breakfast hg680p
lunch lineage_hg680p-userdebug
mka bacon
```

## Yang sengaja tidak ditulis di sini

Semua nilai yang sudah diwarisi dari `device/amlogic/gx-common/BoardConfigCommon.mk`
dan `device/amlogic/common/BoardConfigAmlogic.mk` — kernel source, defconfig, ukuran
partisi, parameter boot image, AVB. Menulis ulang nilai-nilai itu hanya menciptakan
tempat baru untuk salah.
