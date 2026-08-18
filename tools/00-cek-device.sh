#!/bin/bash
# Fase 00 — kelayakan device HG680P.
# Jalankan dengan STB tersambung lewat adb (jaringan atau USB).
set -u

echo "=== Identitas board ==="
adb shell getprop ro.board.platform
adb shell getprop ro.product.device
adb shell getprop ro.product.model
adb shell getprop ro.build.version.release
adb shell getprop ro.treble.enabled

echo
echo "=== Yang diharapkan ==="
echo "ro.board.platform = gxl   (kalau bukan, unit ini bukan S905X)"

echo
echo "=== RAM & CPU ==="
adb shell cat /proc/meminfo | head -1
adb shell cat /proc/cpuinfo | grep -c processor
adb shell cat /proc/cpuinfo | tail -12

echo
echo "=== Layout partisi (SIMPAN OUTPUT INI — dipakai di Fase 05) ==="
adb shell ls -l /dev/block/by-name/ 2>/dev/null || adb shell cat /proc/partitions

echo
echo "=== Modul kernel & antarmuka jaringan ==="
adb shell lsmod 2>/dev/null
adb shell cat /proc/net/dev

echo
echo "=== Catat manual ==="
echo "- Warna casing (hitam = RTL8189FS SDIO, putih = RTL8188FU USB)"
echo "- Tulisan pada modul kaleng WiFi di PCB"
echo "- Foto PCB dua sisi"
