#!/bin/bash
# Fase 08 — build LineageOS 20 untuk HG680P.
set -e

SRCDIR="${1:-$HOME/hg680p}"
cd "$SRCDIR"

export USE_CCACHE=1
export CCACHE_EXEC=/usr/bin/ccache
export CCACHE_DIR="${CCACHE_DIR:-$HOME/.ccache}"

source build/envsetup.sh
breakfast hg680p
lunch lineage_hg680p-userdebug

# LineageOS 20 memakai lineage_<codename>-userdebug.
# Sisipan release config (-bp1a-) baru dipakai di 22.x.

mka bacon -j"$(nproc --all)"
mka recoveryimage

echo
echo "=== Keluaran ==="
ls -lh out/target/product/hg680p/*.img out/target/product/hg680p/lineage-*.zip 2>/dev/null

echo
echo "=== Cek batas partisi ==="
echo "boot.img     <= 16 MB"
echo "recovery.img <= 24 MB"
echo "dtbo.img     <=  2 MB"
echo "system.img   <= 1,28 GB"
echo "vendor.img   <= 256 MB"
echo "odm.img      <= 128 MB"
