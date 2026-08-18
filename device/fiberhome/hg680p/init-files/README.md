# init-files

Kosong untuk build pertama.

`gx-common` sudah menyediakan `init.amlogic.rc`, `init.amlogic.board.rc`,
`init.amlogic.media.rc`, `init.amlogic.usb.rc`, dan `fstab.amlogic`.

Isi direktori ini hanya kalau HG680P butuh sesuatu yang khas, misalnya:

- `init.hg680p.rc` — pemuatan modul WiFi setelah driver siap (Fase 06)
- `fstab.sdcard.amlogic` — hasil backport boot dari SD (Fase 09), dengan
  `androidboot.boot_devices=d0072000.sd`

Daftarkan lewat `PRODUCT_COPY_FILES` di `device.mk`.
