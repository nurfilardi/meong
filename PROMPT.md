# Meong — Ringkasan Produk

Aplikasi Android Flutter tidak resmi (MIT) untuk catbox.moe. Berjalan langsung
di perangkat tanpa server aplikasi, iklan, analytics, atau tracking.

## Tujuan
- Upload file ke catbox.moe dengan cepat dan aman.
- Menyimpan riwayat upload secara lokal.
- Menampilkan foto, video, audio, dan file lain dengan pengalaman yang rapi.
- Mengelola userhash catbox untuk hapus file dan album.

## Layar utama
1. **Login wajib** — akun catbox.moe: username + password, lupa password via
   email, dan pendaftaran di dalam aplikasi dengan form username/email/password
   + widget reCAPTCHA saja. Setelah daftar, aplikasi otomatis login; userhash
   diambil dari Manage Account; password tidak disimpan; username ditampilkan
   di Setting.
2. **Splash dan sambutan** — maskot kucing dalam kerdus beranimasi konsisten;
   sambutan interaktif: ketuk kerdus, kucing muncul dan mata mengikuti
   sentuhan, seret file ke kerdus, konfeti, dan SFX. Sambutan tidak dapat
   dilewati.
3. **File** — menampilkan semua file milik akun catbox yang sedang login
   (dari `user/view.php`), grid masonry sesuai rasio media, durasi, nama file,
   dan tombol download di detail.
4. **Upload** — sumber Galeri (foto + video melalui Android Photo Picker),
   File, atau URL; progress upload; salin link. Video yang diupload muncul di
   daftar video akun setelah refresh.
5. **Detail file** — preview media, pemutar video/audio, metadata, durasi,
   download, salin link, bagikan, hapus remote/lokal.
6. **Album** — daftar album lokal, buat album dari file terpilih, impor album
dari URL publik `/c/<id>`, lihat grid file album di detail, dan hapus catatan lokal.
7. **Setting** — terbagi menjadi kategori Akun (username + keluar), Tampilan
   (tema, mute, putar ulang sambutan), Cadangan (ekspor/impor JSON), dan
   Tentang aplikasi (paket, versi, developer, repositori, Trakteer, Telegram,
   lisensi; hanya teks tanpa ikon).
8. **Share Android** — menerima foto, video, file, dan URL dari aplikasi lain
   untuk diunggah ke Meong.

## Batasan file
- Maksimum 200 MB.
- Ekstensi ditolak: `.exe`, `.scr`, `.cpl`, `.doc*`, `.jar`.
- EXIF foto dibuang sebelum upload (hingga 50 MB).
- Userhash tidak pernah dicatat ke log.
- Upload tanpa userhash bersifat anonim; hapus remote dan album membutuhkan
  userhash valid.

## API catbox.moe
`POST multipart` ke `https://catbox.moe/user/api.php`:

- `fileupload`: `reqtype`, `fileToUpload`, `userhash` (opsional)
- `urlupload`: `reqtype`, `url`, `userhash` (opsional)
- `deletefiles`: `reqtype`, `userhash`, `files` (dipisah spasi)
- `createalbum`: `reqtype`, `userhash`, `title`, `desc`, `files`

Balasan berupa teks; upload sukses mengembalikan URL `https`. Respons error
HTTP 412 catbox dipetakan ke `FailureCode.unauthorized`.

## Desain
- Terang: bg `#F6F1EA`, card `#FFFDF9`, teks `#2B1D14`, aksen `#0F6B70`,
  butter `#F4D58D`, coral `#E8806A`, lavender `#C9BFE8`.
- Gelap: bg `#17110D`, card `#241B15`, teks `#F6F1EA`, aksen `#63C5C0`.
- Sudut 16–24, teks ringkas, thumbnail menjadi fokus.
- Dilarang: neobrutalism, gradasi ungu, glow, emoji sebagai ikon.
- Acuan visual: `meong-mocup.html`.

## Stack
Flutter 3.50.4 / Dart 3.14.4, Riverpod, Dio, drift, file_picker, image_picker,
flutter_secure_storage, share_plus, receive_sharing_intent, video_player,
audioplayers, cached_network_image, flutter_staggered_grid_view, flutter_svg,
image, intl, path_provider, package_info_plus, url_launcher.

## Arsitektur dan kualitas
- Feature-first: `features/<nama>/{data,domain,presentation}`.
- Komponen bersama di `core/` dan `design_system/`.
- UI hanya lewat provider; jaringan terpusat di `core/network/`.
- Token desain untuk warna, jarak, radius, durasi; teks dari l10n.
- File generated (`*.g.dart`, `lib/l10n/generated/`) tidak di-commit.
- Verifikasi perubahan melalui pipeline GitHub Actions (analyze, test, build
  APK release dengan R8 dan signing release).
