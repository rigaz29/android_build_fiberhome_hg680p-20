#!/bin/bash
# Fase 03 — inisialisasi dan sync source LineageOS 20.
#
# PENTING soal branch:
#   manifest LineageOS/android  -> lineage-20.0  (pakai .0)
#   tree device/kernel Amlogic  -> lineage-20    (tanpa .0)
set -e

SRCDIR="${1:-$HOME/hg680p}"
MANIFEST="$(cd "$(dirname "$0")/.." && pwd)/HG680P-20.xml"

mkdir -p "$SRCDIR"
cd "$SRCDIR"

repo init --git-lfs -u https://github.com/LineageOS/android.git -b lineage-20.0

mkdir -p .repo/local_manifests
cp "$MANIFEST" .repo/local_manifests/

repo sync -c -j"$(nproc --all)" --force-sync --no-clone-bundle --no-tags

echo
echo "=== Verifikasi ==="
for d in device/amlogic/gx-common device/amlogic/common \
         kernel/amlogic/linux-4.9-pie vendor/amlogic/gx-common; do
  [ -d "$d" ] && echo "  ada    $d" || echo "  HILANG $d"
done
