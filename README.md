# Meong

Meong adalah klien Android **tidak resmi**, open source (MIT), untuk
[catbox.moe](https://catbox.moe). Aplikasi berjalan langsung di perangkat:
tanpa server perantara, tanpa iklan, dan tanpa analytics.

Acuan visual: [`meong-mocup.html`](meong-mocup.html).

## Tentang aplikasi

Meong menyimpan riwayat upload secara lokal, menampilkan media dari URL asli,
dan mengelola akun catbox lewat userhash yang disimpan aman di perangkat.
Maskot aplikasi adalah kucing dalam kerdus yang muncul di ikon, splash, dan
sambutan pertama.

### Fitur

- Upload dari **Galeri** (foto + video lewat Android Photo Picker), **File**,
  atau **URL**, lengkap dengan progress upload.
- Halaman utama menampilkan **semua file milik akun catbox yang sedang
  login**, diambil dari halaman `user/view.php` akun tersebut.
- Riwayat upload lokal berbasis SQLite/drift, bisa diekspor dan diimpor JSON.
- Grid masonry bergaya Pinterest sesuai rasio asli foto/video, dengan cache
  gambar disk/memori, placeholder stabil, dan fade-in halus.
- Foto dan video tampil langsung dari URL; video/audio bisa diputar dengan
  durasi; audio memakai artwork bawaan; file lain menampilkan nama/ekstensi.
  Detail mendukung salin link, download, share, dan hapus.
- Tombol **Download** untuk semua jenis file di halaman detail.
- Detail file: salin link, bagikan, hapus remote/lokal.
- Album catbox yang tercatat di riwayat lokal, impor album dari URL
  `https://catbox.moe/c/...`, dan tampilan file di dalam album.
- Menerima share foto, video, file, dan URL dari aplikasi lain.
- Sambutan interaktif kucing dalam kerdus: mata mengikuti sentuhan, kucing
  keluar dari kerdus, isi userhash, seret file, konfeti, dan SFX. Sambutan
  tidak dapat dilewati.
- Wajib login akun catbox.moe sebelum memakai aplikasi; username ditampilkan,
  password tidak disimpan, dan lupa password bisa direset dari aplikasi.
- Tema terang/gelap, mute suara, putar ulang sambutan.
- Tab **Setting** terbagi menjadi kategori **Akun** (username + keluar),
  **Tampilan** (tema, suara, sambutan), **Cadangan** (ekspor/impor JSON), dan
  **Tentang aplikasi** (paket, versi, pengembang, repositori, Trakteer,
  Telegram, lisensi).
- Ikon peluncur, splash native, splash Flutter, dan sambutan memakai maskot
  kucing dalam kerdus yang sama.
- Animasi spring, transisi halaman fade + slide, dan splash kucing
  keluar-masuk kerdus yang halus.

### Batasan file

- Ukuran maksimum **200 MB**.
- Ditolak: `.exe`, `.scr`, `.cpl`, `.doc*`, `.jar`.
- EXIF foto dibuang sebelum upload (foto hingga 50 MB).
- `userhash` tidak pernah dicatat ke log.
- Login memakai akun catbox yang sudah terdaftar; userhash diambil otomatis
  dari halaman Manage Account catbox dan cookie sesi sementara disimpan di
  secure storage untuk membaca daftar file akun.
- Pendaftaran akun baru tersedia di dalam aplikasi: form username/email/password
  dengan widget reCAPTCHA catbox.moe saja; setelah captcha selesai, akun dibuat
  dan aplikasi otomatis login.
- Lupa password mengirim reset ke email akun melalui halaman resmi catbox.

## Keamanan dan privasi

- `userhash` disimpan di secure storage perangkat, bukan di database riwayat.
- Tidak ada analytics, tracking, iklan, atau server milik aplikasi.
- File hanya dikirim ke `catbox.moe` saat upload; preview dan unduhan memakai
  URL file catbox secara langsung.
- Keystore rilis tidak pernah disimpan di repositori.

## Arsitektur

```text
lib/
  app/            aplikasi, router, DI, splash
  core/           config, error, network, database, storage, audio, utils
  design_system/  tokens, theme, komponen UI
  features/
    auth/         login wajib + lupa password
    onboarding/   sambutan interaktif + SFX
    files/        riwayat, preview media, detail, download
    upload/       galeri/file/URL upload
    albums/       album catbox + riwayat lokal
    share/        penerima share Android
    settings/     akun, tampilan, cadangan, tentang aplikasi
  l10n/           app_en.arb, app_id.arb
```

Prinsip utama:

- Fitur tidak saling mengimpor; komponen bersama berada di `core/` atau
  `design_system/`.
- UI tidak mengakses jaringan, database, atau storage secara langsung;
  semuanya lewat provider Riverpod.
- Warna, jarak, radius, dan durasi hanya memakai token `design_system/tokens`.
- Semua teks tampil berasal dari l10n (`en` dan `id`).
- Akses API catbox terpusat di `core/network/catbox_client.dart`.
- File generated (`*.g.dart`, `lib/l10n/generated/`) tidak di-commit.

Detail arsitektur: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Stack

Flutter 3.50.4 / Dart 3.14.4, Material UI
(`package:material_ui/material_ui.dart`), Riverpod, Dio, drift,
flutter_secure_storage, file_picker, image_picker, share_plus,
receive_sharing_intent, video_player, audioplayers, cached_network_image,
flutter_staggered_grid_view, flutter_svg, image, intl, path_provider,
package_info_plus, url_launcher.

## API catbox.moe

Semua request dikirim sebagai `POST multipart` ke
`https://catbox.moe/user/api.php`:

- `fileupload`: `reqtype`, `fileToUpload`, `userhash` (opsional)
- `urlupload`: `reqtype`, `url`, `userhash` (opsional)
- `deletefiles`: `reqtype`, `userhash`, `files` (dipisah spasi)
- `createalbum`: `reqtype`, `userhash`, `title`, `desc`, `files`

Balasan berupa teks. Upload sukses mengembalikan URL `https`; selain itu
berupa pesan error. Respons error HTTP 412 catbox (`Not signed in!`,
`Userhash supplied doesn't have a user.`) dipetakan menjadi error userhash
yang jelas.

Dokumentasi internal: [`docs/API_CATBOX.md`](docs/API_CATBOX.md).

## Desain

- Terang: bg `#F6F1EA`, card `#FFFDF9`, teks `#2B1D14`, aksen `#0F6B70`,
  butter `#F4D58D`, coral `#E8806A`, lavender `#C9BFE8`.
- Gelap: bg `#17110D`, card `#241B15`, teks `#F6F1EA`, aksen `#63C5C0`.
- Sudut 16–24, teks ringkas, thumbnail menjadi fokus.
- Tidak memakai neobrutalism, gradasi ungu, glow, atau emoji sebagai ikon.

## Build dan rilis

`android/` dibuat oleh pipeline, dipatch dengan
`scripts/patch_android.py`, dan tidak di-commit. Pipeline juga mengaktifkan R8
(`isMinifyEnabled` + `isShrinkResources`) serta signing release.

Workflow:

- `.github/workflows/ci.yml` pada setiap push/PR: membuat proyek Android,
  patch manifest/resources/ikon, `pub get`, `build_runner`, `gen-l10n`,
  `analyze`, `test`, build APK release (`lib/main_prod.dart`), lalu mengunggah
  artifact `meong-apk`.
- `.github/workflows/release.yml` pada tag `v*`: membangun APK release dan
  menerbitkannya ke GitHub Releases.

Signing release memakai GitHub Secrets (`ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`).
Tidak ada fallback signing debug. Keystore dan `key.properties` tidak boleh
di-commit.

Menjalankan proyek secara lokal (opsional, Flutter 3.50.4):

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run -t lib/main_dev.dart
```

## Lisensi

MIT — lihat [`LICENSE`](LICENSE). Meong bukan produk resmi catbox.moe.
