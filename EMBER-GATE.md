# Glowstead: Ember Gate (v1.9.0)

Proyek Godot 4.8. Buka `project.godot`, tunggu impor, lalu tekan F6 di main.tscn atau F5 dari proyek. Semua aset yang dibutuhkan sudah disertakan. Versi ini tidak memasang atau mengganti APK di ponsel.

- Pilih **Hunter** di menu **Pilih Karakter**. Tujuh karakter lama tetap ada. Model Hunter dari Dragon Hunter menggunakan rig aslinya; senjata dan kontrol milik Glowstead.
- Masuk **Dungeon → The Forgotten Depths**. Pada lantai 4, 8, 12, dan seterusnya, Fire Dragon menggantikan bos biasa. Setelah lantai 3 ditaklukkan, tombol **Sarang Naga** membuka rute langsung ke lantai 4.
- Jauhi lingkaran bara sebelum meledak. Radius membesar pada fase berikutnya. Bos tetap memakai mekanik damage, kesempatan menghindar, hadiah, dan checkpoint dari Glowstead.
- Musik **Ember Gate** memudar masuk begitu bertemu naga, tidak restart saat fase berganti, dan memudar keluar ketika bos kalah, lantai di-reset atau pemain pulang. Pengaturan Musik tetap berlaku.
- Rekaman bos di Dragon Hunter dikreditkan ke soundtrack Diablo II. Rekaman itu tidak disertakan. Untuk uji privat dengan berkas MP3 milik sendiri yang boleh dipakai, pilihan opsional: `assets/crossover/local_boss.mp3` (file diabaikan Git; impor ulang) atau `user://dragon_boss.mp3` (di direktori data aplikasi). Jika file tidak tersedia, musik bawaan tetap berfungsi.

## Android
ID aplikasi dan format save tidak diubah. Proyek menjaga kompatibilitas versi, tetapi **bukan APK ber-signature lama**. Untuk menginstal sebagai pembaruan tanpa menghapus Glowstead lama, ekspor dan verifikasi dengan kunci penandatanganan yang sama dengan Forgotten Depths, bukan kunci CI baru. Jangan hapus APK lama untuk mencoba paket bertanda tangan lain.

Kredit model dan lisensi ada di `assets/crossover/CREDITS.txt`. Jalankan `godot --headless --editor --import` lalu `godot --headless --script tests/crossover.gd` pada direktori data uji terpisah jika ada save utama di komputer tersebut.

## Pembaruan 1.9.1
- Panel tengah dan tombol memakai tema kaca hijau. Geser vertikal di dalam panel atau di menu samping. Tombol yang disentuh tidak terpicu bila gerakan adalah swipe.
- STATUS melipat informasi, bukan potret. Mode Foto tetap menyembunyikan seluruh HUD.
- Hunter · Dragon Hunter adalah pilihan pertama, dengan potret tersendiri dan rig 3D dari versi sebelumnya.
- Kode versi Android dinaikkan ke 11. Preset **Android** memperbarui paket Forgotten Depths; preset **Android Ember Gate Test** memperbarui paket uji terpisah. Untuk keduanya, pilih kunci yang sama dengan APK target. Jangan ekspor pembaruan dengan debug key bawaan yang baru. Source ZIP tidak berisi kunci atau APK.

## Pembaruan 1.9.2
Patch senjata dan menu pengguna digabungkan dengan versi 1.9.1: judul baru, font Fredoka, ikon, pengaturan volume musik/SFX, kredit/lisensi dan orientasi senjata. Scroll, HUD lipat dengan potret dan integrasi Hunter/Fire Dragon dipertahankan.
