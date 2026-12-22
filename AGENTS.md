# AGENTS.md — Panduan Kode Meong

Dokumen ini menjelaskan arsitektur, standar kode, dan alur verifikasi proyek
Meong.

## Prinsip aplikasi
- Aplikasi Android Flutter tidak resmi (MIT) untuk catbox.moe.
- Tanpa server aplikasi, iklan, analytics, atau tracking.
- Data riwayat disimpan lokal dengan drift; userhash disimpan di secure
  storage.
- Semua tampilan mengikuti design system Meong dan teks berasal dari l10n.

## Verifikasi perubahan
- `*.g.dart` dan `lib/l10n/generated/` adalah file generated dan tidak
  ditulis manual atau di-commit.
- Codegen, l10n, analyze, test, dan build APK diverifikasi melalui GitHub
  Actions (`ci.yml`).
- Perubahan dianggap selesai setelah CI hijau.
- Jika CI gagal, periksa log job yang gagal, perbaiki akar masalah, lalu
  ulangi.
- Keputusan teknis kecil dicatat di `docs/DECISIONS.md`; status pekerjaan
  dicatat di `docs/PROGRESS.md`.

## Aturan modular
- Sesuatu yang dipakai dua kali atau lebih harus memiliki file sendiri.
- Cek komponen yang sudah ada sebelum membuat yang baru.
- Satu file satu tanggung jawab, sekitar 200 baris.
- UI tidak boleh memanggil Dio, database, atau storage secara langsung.
- Dependensi diakses lewat Riverpod; widget tidak membuat instance layanan
  sendiri.
- Fitur tidak saling mengimpor. Bagian bersama berada di `core/` atau
  `design_system/`.
- Warna, jarak, radius, dan durasi hanya dari `design_system/tokens`.
- Teks tampil hanya dari l10n.
- Jangan membuat file kosong atau file yang tidak digunakan.

## Struktur
```text
lib/
  app/            app, router, DI, splash
  core/           config, error, network, database, storage, audio, utils
  design_system/  tokens, theme, components
  features/<nama>/{data,domain,presentation}
  l10n/
```

Fitur: `auth`, `onboarding`, `files`, `upload`, `albums`, `share`, `settings`.
Login catbox wajib sebelum aplikasi dipakai; userhash diambil dari halaman
Manage Account catbox dan disimpan di secure storage. Password tidak disimpan.

Domain tidak boleh mengimpor data atau presentation.

## File inti
- `core/network/catbox_client.dart` — semua panggilan API catbox.
- `core/network/file_downloader.dart` — unduhan file ke perangkat.
- `core/audio/sfx_player.dart` — suara aplikasi dan mute.
- `core/utils/file_validator.dart` — validasi ukuran, tipe, kategori.
- `core/utils/exif_stripper.dart` — pembuangan metadata foto.
- `core/utils/formatters.dart` — format ukuran, tanggal, durasi.
- `core/utils/clipboard_share.dart` — salin dan bagikan.
- `core/network/catbox_auth_client.dart` — login dan reset password catbox.
- `core/auth/auth_repository.dart` — sesi login, userhash, username, logout.
- `core/storage/secure_storage.dart` — userhash dan preferensi aman.
- `core/storage/app_preferences.dart` — preferensi sambutan, username, mute, tema.
- `core/error/failure.dart` — seluruh kode dan pesan error.
- `design_system/components/` — tombol, sheet, chip, navigasi, tile media.

## API catbox.moe

Dokumentasi resmi: `https://catbox.moe/tools.php`.

`POST multipart` ke `https://catbox.moe/user/api.php`:

- `fileupload`: `reqtype`, `fileToUpload`, `userhash` (opsional)
- `urlupload`: `reqtype`, `url`, `userhash` (opsional)
- `deletefiles`: `reqtype`, `userhash`, `files` (dipisah spasi)
- `createalbum`: `reqtype`, `userhash`, `title`, `desc`, `files`

Balasan berupa teks. Upload sukses berupa URL `https`; selain itu pesan
error. HTTP 412 `Not signed in!` atau `Userhash supplied doesn't have a user.`
berarti userhash tidak valid dan dipetakan ke `FailureCode.unauthorized`.
Userhash tidak boleh dicatat ke log.

Alur akun (tanpa API resmi):
- Login: `POST user/dologin.php` (`username`, `password`), simpan cookie sesi
  sementara, buka `user/manage.php`, ambil userhash dari teks
  `Your userhash is:`, lalu simpan userhash + cookie sesi di secure storage
  dan username saja untuk tampilan. Password tidak pernah disimpan.
- Daftar file akun: `GET user/view.php` dengan cookie sesi; semua entri file
  diparsi (maks 20 halaman, jeda 150 ms) dan ditampilkan di halaman File.
- Album publik: `GET https://catbox.moe/c/<id>` tanpa login; parser mengambil
  judul, deskripsi, tanggal, dan URL file untuk fitur impor album.
- Lupa password: `POST user/reset_password.php` dengan `email`.
- Pendaftaran baru: form username/email/password di aplikasi + `CaptchaBox`
  WebView yang hanya menampilkan widget reCAPTCHA dari halaman resmi
  `user/register.php`; token dikirim ke `user/doregister.php`, lalu aplikasi
  login otomatis.

## Aturan file
- Maksimum 200 MB; tolak `.exe`, `.scr`, `.cpl`, `.doc*`, `.jar`.
- EXIF foto dibuang sebelum upload.
- Riwayat lokal memakai drift dan mendukung ekspor/impor JSON.
- Galeri memakai `image_picker` (Android Photo Picker); File memakai
  `file_picker`.
- Halaman File menampilkan semua file dari akun catbox yang login, diambil dari `user/view.php` dengan cookie sesi tersimpan; media memakai URL asli, cache, dan durasi.

## Stack
Riverpod, Dio, drift, file_picker, image_picker, flutter_secure_storage,
share_plus, receive_sharing_intent, video_player, audioplayers,
cached_network_image, flutter_staggered_grid_view, flutter_svg, image, intl,
path_provider, package_info_plus, url_launcher.

Flutter 3.50.4 / Dart 3.14.4. Material UI diimpor dari
`package:material_ui/material_ui.dart`. Gunakan versi stabil yang saling
cocok (lihat `pubspec.yaml`).

## Desain
- Terang: bg `#F6F1EA`, card `#FFFDF9`, teks `#2B1D14`, aksen `#0F6B70`,
  butter `#F4D58D`, coral `#E8806A`, lavender `#C9BFE8`.
- Gelap: bg `#17110D`, card `#241B15`, teks `#F6F1EA`, aksen `#63C5C0`.
- Sudut 16–24, teks ringkas, thumbnail menjadi fokus.
- Dilarang: neobrutalism, gradasi ungu, glow, emoji sebagai ikon.
- Acuan visual: `meong-mocup.html`.
- Maskot kucing dalam kerdus dipakai konsisten di ikon, splash, dan sambutan.

## GitHub Actions
- `ci.yml` pada push/PR: membuat Android platform, patch Android, `pub get`,
  `build_runner`, `gen-l10n`, `analyze`, `test`, build APK release
  (`lib/main_prod.dart`), upload artifact.
- `release.yml` pada tag `v*`: build APK release dan publikasi GitHub
  Releases.
- Signing release memakai GitHub Secrets (`ANDROID_KEYSTORE_BASE64`,
  `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`).
  Tidak ada fallback signing debug. Keystore tidak boleh di-commit.
- R8 (`isMinifyEnabled` + `isShrinkResources`) aktif untuk release.

## Keamanan
- Jangan mengekspos atau mencatat API key, token, password, cookie, secret,
  atau userhash.
- Jangan mengubah `.env` (proyek tidak memakai `.env`).
- Jangan melakukan operasi destruktif (hapus data massal, `git reset --hard`,
  force push, rewrite history) tanpa persetujuan eksplisit.
- Jangan meng-commit keystore atau file konfigurasi signing.
