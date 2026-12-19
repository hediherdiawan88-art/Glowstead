# Glowstead: Penjaga Arus Bulan

**Versi 1.9.8 · Godot 4.8 · Android (ARM64) dan desktop**

Berkebun, memancing, dan beristirahat di tepi sungai. Saat ingin tantangan, bawa sahabat menjelajah atau lindungi kebun dari penyusup.

## Cuplikan dalam game

![Rumah Arus Bulan dan sungai di kebun utama](docs/images/glowstead-farm.jpg)

![Gelombang pertama Mode Bencana dengan pilar penjaga dan penyusup AI](docs/images/glowstead-riverguard.jpg)

*Diambil langsung dari Glowstead 1.9.5 di Godot desktop.*

## Perbaikan 1.9.8 — Weapon Polish

- Sembunyikan surface pedang bawaan Hunter (Blade steel, Brass, Grip leather) serta perlengkapan bawaan Hunter/Bramble sebelum senjata aktif dipasang. Mesh kosong ditangani dengan aman.
- Tes 144 pergantian senjata mencakup material bawaan, selain node senjata lama yang harus dilepas.

## Perbaikan 1.9.7 — Weapon Fix

- Senjata lama dilepas dari attachment secara langsung sebelum penggantian karakter atau senjata, agar tidak bertumpuk.
- Regresi mencakup delapan karakter dan 144 pergantian senjata; fullscreen, Riverguard, Dragon Hunter, HUD, dan migrasi save tetap diuji.

## Perbaikan 1.9.6

- Area permainan mengikuti rasio layar Android (termasuk ultrawide 20:9), tanpa letterbox 16:9. Tombol, sidebar, footer, dan panel tempur mengikuti tepi viewport.
- Tes viewport 16:9, 20:9 dan 4:3, termasuk transisi layar judul, lipat HUD, dan panel tempur.
- [Unduh APK terbaru](https://github.com/hediherdiawan88-art/Glowstead/releases/latest/download/Glowstead.apk).

## Yang baru di 1.9.5

- **Mode Bencana.** Pilih **Aktivitas Kebun → Mode Bencana · Penjaga Arus**. Hadapi tiga gelombang penyusup AI yang mengincar tiga pilar. Pilar yang retak atau padam hanya memengaruhi sesi itu; tanaman dan bangunan tidak dihapus.
- **Pindah dekorasi langsung.** Pilih **Aktivitas Kebun → Geser Dekorasi**. Tahan dan geser benda di Creative Garden. Penanda hijau berarti lokasi sah, merah berarti benda tetap di tempat.
- **Kebun tepi sungai.** Rumah utama 3D, pilar batu, kincir berputar, dan air terjun beranimasi. Dermaga, memancing, serta sahabat Mini Dragon, Silk Weaver, dan Wispy tetap tersedia.
- **Lintasan cahaya.** Proyektil Mode Bencana memakai inti terang dan jejak neon terinspirasi dari Raiden 3D Glow. Statistik dan perlengkapan senjata lama tidak diubah.

Sarang Laba-laba dan Fire Dragon tetap ada di dungeon.

## Mulai bermain dari source

1. Pilih branch `release/1.9.5-penjaga-arus` saat mengunduh atau meng-clone repo.
2. Buka `project.godot` dengan Godot 4.8 dan tunggu impor aset.
3. Tekan **F5**. Aset untuk menjalankan proyek sudah disertakan.

Untuk menjalankan pengujian setelah impor:

```sh
godot --headless --path . --script res://tests/riverguard.gd
godot --headless --path . --script res://tests/river_companion.gd
godot --headless --path . --script res://tests/crossover.gd
```

## Pembaruan Android

ID aplikasi `id.hedi.glowstead.zoom`, versionCode `18`. APK pembaruan harus ditandatangani dengan **keystore rilis yang sama seperti 1.9.4 Riverbound Companions**. APK unsigned dan build CI dengan kunci debug berbeda tidak bisa menimpa instalasi rilis. Jangan uninstall versi lama untuk mencoba pembaruan. Kunci privat dan sandi tidak termasuk dalam repo.

## Kredit aset

- Rumah dan kincir: **Quaternius**. Pilar: **Kay Lousberg (KayKit)**. Air terjun: **Pixor / Frakassets**. Lihat [kredit aset kebun](assets/riverguard/CREDITS.txt).
- Monster: [sumber, lisensi, dan modifikasi](assets/bestiary/CREDITS.txt). Hunter dan Fire Dragon: [kredit crossover](assets/crossover/CREDITS.txt).
