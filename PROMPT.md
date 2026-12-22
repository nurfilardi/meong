# Meong
Aplikasi Android (Flutter): klien TIDAK RESMI, open source (MIT),
untuk catbox.moe. Tanpa server sendiri, iklan, atau analytics.
Acuan desain dan alur: meong-mockup.html.

## ATURAN LINGKUNGAN (wajib)
Kamu bekerja di lingkungan pengembangan (Android). lingkungan HANYA untuk menulis kode,
git, dan gh.
- JANGAN jalankan flutter, dart, gradle, atau build_runner di lokal.
- JANGAN pakai /tmp.
- Build, codegen, l10n, analyze, test: semua di GitHub Actions.
- File hasil generate (*.g.dart) tidak ditulis manual.
Alur: tulis kode > commit > push > `gh run watch` >
kalau gagal `gh run view --log-failed` > perbaiki > ulangi.
Jangan bilang selesai sebelum CI hijau.

## ATURAN MODULAR (wajib)
- Apa pun yang dipakai 2 kali atau lebih HARUS punya file sendiri.
- Cek dulu apakah sudah ada sebelum membuat yang baru.
- Satu file satu tanggung jawab, maksimal sekitar 200 baris.
- UI tidak boleh memanggil dio, database, atau storage langsung.
- Dependensi lewat riverpod, bukan membuat instance di widget.
- Fitur tidak saling impor. Yang dipakai bersama pindah ke core/
  atau design_system/.
- Warna, jarak, radius, durasi: hanya dari design_system/tokens.
- Teks tampil: hanya dari l10n.

File khusus yang wajib ada:
- core/network/catbox_client.dart : semua panggilan API
- core/audio/sfx_player.dart : semua suara + mute
- core/utils/file_validator.dart : ukuran dan tipe file
- core/utils/exif_stripper.dart : buang metadata
- core/utils/formatters.dart : ukuran, tanggal
- core/utils/clipboard_share.dart : salin dan bagikan
- core/storage/secure_storage.dart : userhash
- core/error/failure.dart : semua pesan error
- design_system/components/ : tombol, sheet, chip, nav, tile

## Struktur
lib/
  app/            app, router, di
  core/           config, error, network, database, storage,
                  audio, utils
  design_system/  tokens, theme, components
  features/<nama>/{data,domain,presentation}
  l10n/
Fitur: onboarding, files, upload, albums, share, settings.
Domain tidak boleh impor data atau presentation.
Jangan buat file kosong yang tidak dipakai.

## API
POST multipart https://catbox.moe/user/api.php
- fileupload: reqtype, fileToUpload, userhash (opsional)
- urlupload: reqtype, url, userhash (opsional)
- deletefiles: reqtype, userhash, files (dipisah spasi)
- createalbum: reqtype, userhash, title, desc, files
Balasan teks. Upload sukses = URL https, selain itu error.

## Aturan file
- Maks 200 MB. Tolak .exe .scr .cpl .doc* .jar.
- Buang EXIF foto sebelum upload.
- userhash tidak boleh di-log.
- Riwayat lokal (drift), bisa ekspor/impor JSON.

## Stack
riverpod, dio, drift, file_picker, flutter_secure_storage,
share_plus, receive_sharing_intent, flutter_svg, audioplayers.
Pakai versi stabil terbaru yang saling cocok.

## Desain
Terang: bg #F6F1EA, card #FFFDF9, teks #2B1D14, aksen #0F6B70,
butter #F4D58D, coral #E8806A, lavender #C9BFE8.
Gelap: bg #17110D, card #241B15, teks #F6F1EA, aksen #63C5C0.
Sudut 16-24, teks sedikit, thumbnail jadi fokus.
DILARANG: neobrutalism, gradasi ungu, glow, emoji sebagai ikon.

## Layar
1. Sambutan (sekali): sapaan sesuai jam, ketuk kotak, kucing
   muncul (mata ikut jari), isi nama, seret file, konfeti, Lewati.
2. File: grid + filter Semua/Foto/Video/Lain.
3. Upload (bottom sheet): Galeri/File/URL, persen, salin link.
4. Detail: preview, salin, bagikan, hapus.
5. Album.
6. Akun: userhash, mode gelap, mute, putar ulang sambutan.
Plus: menu Share Android langsung ke Meong.

## SFX (assets/sfx, CC0 sfxmint.com)
open (kotak dibuka, 0 dtk), pop (kucing, +0.3), swipe (nama
dikirim), success (file ditelan, +0.35). Format mp3.
Kalau file belum ada, diam saja, jangan crash.

## GitHub Actions
ci.yml (tiap push): 
1. flutter create --platforms=android . (kalau android/ belum ada)
2. python scripts/patch_android.py (izin INTERNET, intent share,
   nama app, signing)
3. pub get, build_runner, gen-l10n
4. analyze, test
5. build apk --release -t lib/main_prod.dart, upload artifact
release.yml (tag v*): APK ke GitHub Releases.
Signing: keystore dari GitHub Secrets supaya APK bisa di-update.
Jangan commit keystore. Tulis cara membuatnya di README.

## Urutan kerja
1. Kerangka + CI sampai hijau
2. Design system
3. Upload + riwayat
4. Detail + hapus
5. Sambutan + SFX
6. Album + share
Tulis file lengkap, bukan potongan.
