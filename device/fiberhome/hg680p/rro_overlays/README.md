# rro_overlays

Overlay runtime untuk hal yang khas HG680P. Diisi di Fase 12.

Yang biasanya perlu:

- **Resolusi & mode HDMI default** — set 1080p60, jangan 4K. TV lama akan boot
  ke layar kosong kalau default-nya terlalu tinggi.
- **Kompensasi overscan** — banyak TV memotong tepi gambar.
- **DPI** — sesuaikan supaya UI TV tidak terlalu kecil di 1080p.

Struktur satu overlay:

```
rro_overlays/HG680PFrameworkOverlay/
├── Android.bp
├── AndroidManifest.xml
└── res/values/config.xml
```
