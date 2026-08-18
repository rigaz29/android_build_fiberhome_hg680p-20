#!/bin/bash
# Fase 05 — ambil DTB stock dari HG680P dan bongkar jadi DTS.
set -e

OUT="${1:-./dtb-stock}"
mkdir -p "$OUT"
cd "$OUT"

echo "=== Menarik partisi dtb ==="
adb shell su -c 'dd if=/dev/block/dtb of=/sdcard/dtb.img'
adb pull /sdcard/dtb.img .

echo
echo "=== Header ==="
xxd dtb.img | head -4
echo
echo "Kalau 4 byte pertama 'AML_DT' -> ini container multi-DTB berisi beberapa"
echo "varian RAM. Pisahkan dulu, baru decompile DTB yang cocok dengan unit kamu."
echo "Kalau 0xd00dfeed -> ini DTB tunggal, langsung bisa:"
echo
echo "    dtc -I dtb -O dts -o stock.dts dtb.img"
echo
echo "Setelah punya stock.dts, diff dengan DTS referensi:"
echo "    kernel/amlogic/linux-4.9-pie/arch/arm64/boot/dts/amlogic/gxl_p212_2g.dts"
echo
echo "Blok yang wajib diperiksa (urut prioritas): partitions, DDR, ethernet PHY,"
echo "sdio\@d0070000 (WiFi), IR/LED/GPIO, audio."
