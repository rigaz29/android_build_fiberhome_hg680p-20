#!/bin/bash
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Penarik blob khas HG680P. Blob umum GXL diambil dari
# vendor/amlogic/gx-common (TheMuppets), bukan dari sini.
#
# Pemakaian:
#   ./extract-files.sh adb                 # dari device yang menyala & di-root
#   ./extract-files.sh /path/ke/dump       # dari dump partisi (Fase 01)
#
set -e

DEVICE=hg680p
VENDOR=fiberhome

# lokasi root pohon source
MY_DIR="${BASH_SOURCE%/*}"
[[ ! -d "${MY_DIR}" ]] && MY_DIR="${PWD}"

ANDROID_ROOT="${MY_DIR}/../../.."
HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "extract_utils.sh tidak ditemukan — jalankan dari dalam pohon source LineageOS." >&2
    exit 1
fi
source "${HELPER}"

setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}"

SRC="${1}"
if [ -z "${SRC}" ]; then
    SRC="adb"
fi

extract "${MY_DIR}/proprietary-files.txt" "${SRC}"

"${MY_DIR}/setup-makefiles.sh"
