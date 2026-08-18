# sepolicy/vendor

Kosong sampai bring-up dimulai.

`SELINUX_IGNORE_NEVERALLOWS := true` sudah aktif dari `gx-common`, jadi build
tidak akan gagal karena neverallow. Yang tetap perlu ditangani adalah `avc: denied`
saat runtime.

Cara kerja:

1. Boot device, kumpulkan denial:

   ```bash
   adb shell dmesg | grep 'avc: denied' > denials.txt
   adb logcat -b all | grep 'avc: denied'
   ```

2. Terjemahkan jadi aturan dengan `audit2allow`, lalu rapikan manual —
   jangan tempel mentah-mentah.

3. Simpan per domain di direktori ini (`file_contexts`, `hal_*.te`, dsb).
