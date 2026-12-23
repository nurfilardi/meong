# Keputusan Teknis Meong

Catatan keputusan kecil yang diambil selama pengerjaan.

| Tanggal | Keputusan | Alasan |
| --- | --- | --- |
| 2026-12-22 | Flutter 3.50.4 / Dart 3.14.4 dipin di CI | Versi stable terbaru saat mulai. |
| 2026-12-22 | Material UI diimpor dari `package:material_ui/material_ui.dart` | Template Flutter 3.50 memakai paket ini; `flutter/material.dart` deprecated. |
| 2026-12-22 | `android/` dibuat di CI dan tidak di-commit | Prompt mewajibkan `flutter create` + patch di CI; menghindari drift config. |
| 2026-12-22 | Application ID `id.nurfilardi.meong` | Org `id.nurfilardi`, nama proyek `meong`. |
| 2026-12-22 | Provider Riverpod manual (tanpa riverpod_generator) | Mengurangi codegen; build_runner hanya untuk drift. |
| 2026-12-22 | Tema mengikuti sistem; locale mengikuti perangkat (fallback en) | `supportedLocales` id + en, template `app_en.arb`. |
| 2026-12-22 | Lint gaya (prefer_const, sort_child, dll.) dimatikan | Tidak ada analyze lokal; fokus pada error/warning nyata. |
| 2026-12-22 | `deprecated_member_use` diabaikan sementara | Flutter 3.50 lebih baru dari pengetahuan awal; hindari gagal CI karena info. |
| 2026-12-22 | Release signing wajib keystore release, tanpa fallback debug; R8 + shrink resources aktif | APK rilis harus bisa di-update dan teroptimasi; secret keystore disiapkan di GitHub Secrets. |
| 2026-12-22 | `compileSdk` dipaksa minimal 37 | Plugin `receive_sharing_intent` 1.9.0 butuh compileSdk 37. |
| 2026-12-22 | Riwayat file dan repo ada di `core/database` | Dipakai lintas fitur (file, upload, album, pengaturan), jadi tidak boleh saling impor antar fitur. |
| 2026-12-22 | Tabel album dibuat sejak schema 1 | Menghindari migrasi tambahan saat tahap 6; tabel belum dipakai UI. |
| 2026-12-22 | EXIF hanya diproses untuk foto ≤ 50 MB | Menghindari OOM saat decode; file lebih besar tetap diupload tanpa rewrite. |
| 2026-12-22 | Upload URL menyimpan ukuran 0 dan ditampilkan “—” | API catbox tidak mengembalikan ukuran file hasil `urlupload`. |
| 2026-12-22 | Detail file memakai bottom sheet dengan preview, URL, metadata, salin, bagikan, dan hapus | Mengikuti mockup; aksi utama dekat ibu jari. |
| 2026-12-22 | Hapus remote butuh userhash; tanpa userhash hanya riwayat lokal yang dihapus | API deletefiles wajib userhash; dialog menjelaskan konsekuensinya. |
| 2026-12-22 | Jika hapus remote gagal, riwayat lokal tidak dihapus | Mencegah riwayat hilang padahal file masih ada di catbox. |
| 2026-12-22 | `FilePreview` dan `MConfirmDialog` diekstrak ke design system | Dipakai grid, detail, dan nanti album/pengaturan. |
| 2026-12-22 | Preferensi (sambutan, nama, mute, tema) disimpan lewat `AppPreferences` di secure storage | Kunci sudah disiapkan di konstanta; tidak menambah dependency baru. |
| 2026-12-22 | Onboarding pertama diputuskan di bootstrap sebelum `runApp`; `MeongApp(showOnboarding:)` untuk test | Menghindari layar loading dan menjaga test halaman file tetap fokus. |
| 2026-12-22 | SFX dibuat sintetis orisinal (MP3, CC0) di `assets/sfx` | Format sesuai prompt, tanpa mengunduh aset pihak ketiga; SfxPlayer tetap diam jika aset/plugin gagal. |
| 2026-12-22 | `SfxPlayer` memakai satu AudioPlayer per jenis suara | Suara open/pop/swipe/success bisa tumpang tindih tanpa saling memotong. |
| 2026-12-22 | Album disimpan lokal di tabel drift `Albums`; pembuatan lewat catbox butuh userhash | Belum ada API daftar/hapus album di catbox; hapus album hanya menghapus catatan lokal dan dialog menjelaskannya. |
| 2026-12-22 | Model album domain bernama `Album`; data class drift diberi `@DataClassName('AlbumRow')` | Menghindari bentrok nama antara model fitur dan hasil generate drift. |
| 2026-12-22 | Tema dan mute dibaca di bootstrap lalu di-override ke provider | Menghindari kedipan tema/suara saat mulai; perubahan di Setting langsung disimpan ke preferensi. |
| 2026-12-22 | Share Android memakai `receive_sharing_intent`; file diunggah berurutan dan teks URL lewat `urlupload` | File dari share langsung masuk riwayat; `ShareIntentListener` hanya diaktifkan di bootstrap agar widget test tidak memanggil plugin. |
| 2026-12-22 | Ekspor/impor JSON di Setting memakai `FilePicker.saveFile`/`pickFile` dan repository riwayat file | Format cadangan tetap kompatibel; file album belum termasuk cadangan. |
| 2026-12-22 | Grid file memakai masonry dengan rasio asli foto/video; foto dan frame video diambil dari URL asli | Layout ala Pinterest; video memakai frame pertama dan durasi, audio memakai artwork bawaan + durasi. |
| 2026-12-22 | Tombol unduh di detail memakai Dio + `FilePicker.saveFile` | Bisa menyimpan semua jenis file ke penyimpanan perangkat lewat pemilih Android; dibatasi memori perangkat untuk file besar. |
| 2026-12-22 | Galeri memakai `image_picker.pickMedia()` + Android Photo Picker; File memakai `file_picker` | FileType.media membuka file manager, bukan galeri; image_picker menampilkan pemilih galeri foto+video. |
| 2026-12-22 | Input sambutan diubah menjadi userhash catbox (opsional) | Userhash langsung tersimpan di secure storage dan dipakai untuk hapus/album; nama tidak lagi diminta. |
| 2026-12-22 | Ikon, splash native, splash Flutter, dan onboarding memakai maskot kucing dalam kerdus yang sama | Menghilangkan perbedaan visual splash; launcher tetap statis karena batasan Android. |
| 2026-12-22 | Error HTTP catbox dipetakan dari body respons sebelum fallback server | Pesan "catbox sedang bermasalah" tidak muncul untuk error userhash/album yang sebenarnya. |
| 2026-12-22 | Catbox 412 "Not signed in!" / "Userhash supplied doesn't have a user." dipetakan ke unauthorized | Userhash tersimpan tidak valid tidak lagi disamarkan sebagai error server/upload umum. |
| 2026-12-22 | Input userhash sambutan terlihat, tanpa batas 64 karakter, punya tombol Lanjut, dan memuat hash tersimpan | Mencegah hash terpotong/salah ketik; sambutan tetap tidak bisa dilewati. |
| 2026-12-22 | Gambar memakai `CachedNetworkImageProvider` + cache rasio + placeholder statis | Mengurangi loading berulang, menjaga layout masonry stabil, dan tidak ada spinner berkedip. |
| 2026-12-22 | Tab Akun diganti Setting; Tentang aplikasi memakai `package_info_plus` + `url_launcher` | Menampilkan paket, versi, developer Nurfil Ardi, repo GitHub, Trakteer, dan Telegram @filzdev. |
| 2026-12-22 | Dead code dihapus: `AppException`, `Result`, nama pengguna lama, cat_box lama, `filesBaseUrl` | Menjaga struktur sesuai AGENTS dan mengurangi kode tak terpakai. |
| 2026-12-22 | Animasi memakai `SprungCurve` (SpringSimulation), `CatBoxLoop`, SplashGate, dan transisi halaman fade+slide | Referensi pola spring dari repo GitHub `lukepighetti/sprung` dan `mirarr-app/mirarr`; gerakan lebih halus. |
| 2026-12-22 | Login catbox wajib sebelum aplikasi dipakai; userhash diambil dari halaman `user/manage.php` setelah login | Catbox tidak punya API akun; login memakai cookie sesi sementara (`PHPSESSID`), password tidak pernah disimpan. |
| 2026-12-22 | Hanya username yang disimpan untuk tampilan; userhash tetap di secure storage | Permintaan privasi: halaman Setting menampilkan username dan tombol keluar, bukan userhash. |
| 2026-12-22 | Lupa password memakai `POST user/reset_password.php` dengan email | Catatan: respons "No account..." dipetakan ke email tidak ditemukan; password sementara dikirim catbox ke email. |
| 2026-12-22 | Pendaftaran baru membuka halaman resmi `user/register.php` di browser | Form register memakai Google reCAPTCHA; tidak ada API resmi dan tidak dilakukan bypass captcha/WebView. |
| 2026-12-22 | Langkah userhash di sambutan dihapus; login menjadi gerbang awal | Userhash sudah didapat dari login; sambutan fokus pada animasi kucing, isi file, dan konfeti. |
| 2026-12-22 | Setting dipecah menjadi halaman kategori: Akun, Tampilan, Cadangan, Tentang aplikasi | Menghindari satu halaman panjang; semua subhalaman memakai token dan latar tema yang sama. |
| 2026-12-22 | Ikon telapak kaki di Tentang aplikasi dihapus; hanya teks | Tampilan Tentang lebih bersih dan konsisten. |
| 2026-12-22 | Lupa password memakai `followRedirects: false` dan menerima 302/303/200 | Catbox merespons sukses dengan redirect; sebelumnya 302 dipetakan ke error login. |
| 2026-12-22 | Bypass reCAPTCHA pendaftaran tidak ditanam di aplikasi | Repo publik yang ditemukan (mis. GoogleRecaptchaBypass) membutuhkan Chromium + Python + ffmpeg; tidak portabel ke Flutter Android tanpa WebView/backend, dan pendaftaran resmi tetap lewat browser. |
| 2026-12-22 | Halaman File hanya menampilkan video milik akun catbox yang login dari `user/view.php` | Opsi 3 dipilih: cookie sesi disimpan di secure storage, HTML diparsi per halaman, entri non-video diabaikan. |
| 2026-12-22 | Filter Semua/Foto/Video/Lain dan `filesHistoryProvider` dihapus | Halaman utama khusus video akun; riwayat lokal tetap dipakai untuk album dan cadangan. |
| 2026-12-22 | Halaman File menampilkan semua file akun catbox yang login dari `user/view.php`, bukan hanya video | Entri dipetakan ke kategori lewat ekstensi; file yang diblokir aplikasi diabaikan. |
| 2026-12-22 | Pendaftaran memakai form native + CaptchaBox WebView yang hanya menampilkan widget reCAPTCHA | Halaman register catbox dimuat lalu CSS menyembunyikan semua selain `.g-recaptcha`; token dikirim ke doregister.php, lalu login otomatis. |
| 2026-12-22 | CaptchaBox memindahkan `.g-recaptcha` ke body flex center dan menyembunyikan semua elemen lain | Tombol captcha tepat di tengah; hanya UI reCAPTCHA yang terlihat tanpa elemen halaman lain. |
| 2026-12-22 | Impor album dari URL publik `/c/<id>` memakai parser HTML halaman album | Mengambil judul, deskripsi, tanggal, dan URL file; file yang diblokir aplikasi diabaikan; album disimpan lokal. |
| 2026-12-22 | Fetch daftar file akun dibatasi 20 halaman dengan jeda 150 ms antar halaman | Catbox tidak punya API daftar file dan tidak mendokumentasikan rate limit; jeda mengurangi risiko dibatasi saat akun punya banyak file. |
| 2026-12-22 | Judul dan satu baris penjelasan singkat per mode di layar auth | Halaman login/daftar/lupa password tetap ringkas; teks panjang di dalam form dihapus. |
| 2026-12-22 | CaptchaBox tidak memindahkan `.g-recaptcha`; memakai CSS fixed center + viewport scale 1 | Memindahkan elemen merusak render reCAPTCHA; CSS visibility tetap menyembunyikan halaman lain sambil menampilkan captcha. |
| 2026-12-22 | CaptchaBox memakai User-Agent Chrome Android asli dan menjaga ancestor `.g-recaptcha` tetap visible | WebView default (`; wv`) sering ditolak/blank oleh Google; setup berurutan mencegah race sebelum load. |
| 2026-12-22 | CaptchaBox kembali ke pendekatan awal (WebView cascade + CSS visibility, tanpa memindahkan DOM/UA) | Pendekatan awal terbukti menampilkan reCAPTCHA; perbaikan fokus pada posisi tengah tanpa scale. |
| 2026-12-22 | CaptchaBox memakai HTML minimal reCAPTCHA via loadHtmlString(baseUrl catbox.moe) | Menghilangkan kebutuhan CSS hack/scrape halaman register; hanya widget captcha yang dirender dan layout terkontrol. |
| 2026-12-22 | Nama aset APK menyertakan build number (`Meong-v1.1.0-b<N>.apk`) | Menghindari unduhan lama/cache dengan URL yang sama sehingga update benar-benar terpasang. |
| 2026-12-22 | Splash dan maskot auth memakai Lottie; maskot menutup mata saat password difokuskan | Animasi penuh memakai aset Lottie lokal; fokus password mengganti animasi ke pose menutup mata. |
| 2026-12-22 | Tinggi CaptchaBox hanya membesar jika iframe challenge reCAPTCHA terlihat | Mencegah card putih panjang ketika iframe tersembunyi terdeteksi. |
| 2026-12-22 | `AnimatedContainer` CaptchaBox tanpa `clipBehavior` | `clipBehavior` tanpa `decoration` memicu assert/crash sehingga WebView captcha tidak pernah tampil. |
| 2026-12-22 | Popup challenge reCAPTCHA ditampilkan lewat inline visibility + z-index | `body *{visibility:hidden}` ikut menyembunyikan bframe; sekarang container challenge dibuka saat Google menampilkannya. |
| 2026-12-22 | Animasi Lottie diperbaiki (easing, urutan shapes, posisi flap) dan `Reveal` dipakai di grid, setting, auth | Mata kucing terlihat; tampilan tidak hanya maskot yang dianimasikan. |
| 2026-12-22 | Captcha memakai tombol verifikasi + popup WebView reCAPTCHA | Menghindari WebView inline yang menyebabkan crash/tinggi card; popup menampilkan reCAPTCHA dan challenge dengan ruang cukup. |
| 2026-12-22 | Maskot auth memakai `MeongMascot` custom painter dengan paw penutup mata; splash memakai `CatBoxLoop` | Satu gambar maskot konsisten; mata selalu terlihat dan paw beranimasi menutup saat password difokuskan. |
| 2026-12-22 | Semua maskot memakai `MeongMascot`; paws menutup mata hanya saat password fokus dan berisi teks | Konsisten di splash, login, dan onboarding; tangan belum menutup sebelum huruf pertama diketik. |
| 2026-12-22 | Onboarding selalu muncul dan alur beri makan membuka sheet pemilih file nyata | File yang dipilih dianimasikan masuk ke maskot, konfeti, lalu aplikasi terbuka; status sambutan tidak lagi disimpan untuk melewati onboarding. |
| 2026-12-22 | Ikon aplikasi dirender ulang dari SVG dengan `rsvg-convert` | Hasil mipmap lebih tajam dan konsisten dengan maskot kucing dalam kerdus. |
| 2026-12-22 | Onboarding kembali sekali tampil dan memakai `UploadSheet` yang sama untuk beri makan | File yang dipilih benar-benar diupload ke akun lewat `UploadRepository`, lalu hasilnya dianimasikan dimakan maskot. |
| 2026-12-22 | Bahasa aplikasi (ID/EN) disimpan di preferensi dan bisa dipilih di onboarding + Setting | `localeProvider` mengatur `MaterialApp.locale`; bootstrap membaca preferensi bahasa. |
| 2026-12-22 | Dialog input URL dipakai bersama oleh upload URL dan impor album | Menghindari dua sistem input URL yang berbeda. |
| 2026-12-22 | Form buat album membaca `accountFilesProvider` milik akun login | `albumFilesProvider` lokal berisi riwayat semua akun; dihapus agar file antar akun tidak tercampur. |
| 2026-12-22 | Impor album dari URL langsung memilih tab File (beranda) setelah berhasil | Tab aktif dikelola `homeTabProvider` sehingga navigasi antar fitur konsisten. |
| 2026-12-22 | Tahap beri makan/upload file di onboarding punya tombol Lewati | Animasi sambutan tetap interaktif, tetapi pengguna tidak wajib mengupload file saat onboarding. |
| 2026-12-22 | Album disimpan per pemilik (username catbox) dengan migrasi schema v2 | Album dari akun lama tidak tercampur; album lama tanpa owner tidak ditampilkan dan bisa diimpor ulang. |
| 2026-12-22 | Hapus album memanggil `deletealbum` catbox lalu menghapus record lokal | `short` diambil dari URL `/c/<short>`; tanpa userhash atau short valid, penghapusan ditolak. |
| 2026-12-22 | Fitur impor album dihapus beserta client/domain/UI/terjemahannya | Menghilangkan kode yang tidak dipakai dan menyederhanakan alur album berbasis API. |
| 2026-12-22 | Status onboarding disimpan per username akun (`settings_onboarding_seen_<username>`) | Setiap akun catbox memiliki status sambutan sendiri. |
| 2026-12-22 | Foreground adaptive icon dirender pada 108/162/216/324/432 px | Ukuran sesuai standar densitas Android agar ikon tidak buram. |
| 2026-12-22 | Hapus file menerima respons `Files successfully deleted.` / `ok`; hapus album menerima 200 kosong | Menyesuaikan respons API catbox yang sebenarnya; sebelumnya sukses dianggap gagal. |
| 2026-12-22 | Dialog hapus file dan album disamakan (`MConfirmDialog`, judul/body pola sama) | Konsistensi UX penghapusan. |
| 2026-12-22 | Fitur backup JSON dihapus seluruhnya | Data riwayat memang hanya lokal; menghindari fitur yang menyesatkan. |
