# AGENTS.md — Aturan Kerja Meong

## Lingkungan (wajib)
- Kerja di lingkungan pengembangan (Android). lingkungan HANYA untuk menulis kode, git, dan gh.
- JANGAN jalankan `flutter`, `dart`, `gradle`, atau `build_runner` secara lokal.
- JANGAN pakai `/tmp`.
- Build, codegen, l10n, analyze, test: semua di GitHub Actions.
- File hasil generate (`*.g.dart`, `lib/l10n/generated/`) tidak ditulis manual dan tidak di-commit.
- Alur: tulis kode > commit > push > `gh run watch` > kalau gagal `gh run view --log-failed` > perbaiki > ulangi.
- Jangan bilang selesai sebelum CI hijau.

## Alur kerja otonom
- Setelah CI tiap tahap hijau: commit, push, lalu LANGSUNG lanjut ke tahap berikutnya sampai tahap 6 tanpa minta izin.
- Beri laporan singkat tiap tahap. Jangan berhenti menunggu balasan.
- Keputusan kecil (nama file, versi paket, detail UI) diputuskan sendiri dan dicatat di `docs/DECISIONS.md`.
- Update `docs/PROGRESS.md` setiap tahap selesai.
- Kalau sesi terputus: baca `PROMPT.md`, `docs/PROGRESS.md`, `docs/DECISIONS.md`, lalu lanjutkan dari tahap terakhir yang belum hijau.

## Kapan bertanya ke user
Bertanya HANYA jika:
- ada dua pilihan yang benar-benar membingungkan dan sulit diubah
- butuh akun, token, secret, atau keystore dari user
- akan menghapus data atau force push
- CI gagal 3 kali berturut-turut dengan error yang sama

## Aturan modular (wajib)
- Apa pun yang dipakai 2 kali atau lebih HARUS punya file sendiri.
- Cek dulu apakah sudah ada sebelum membuat yang baru.
- Satu file satu tanggung jawab, maksimal sekitar 200 baris.
- UI tidak boleh memanggil dio, database, atau storage langsung.
- Dependensi lewat riverpod, bukan membuat instance di widget.
- Fitur tidak saling impor. Yang dipakai bersama pindah ke `core/` atau `design_system/`.
- Warna, jarak, radius, durasi: hanya dari `design_system/tokens`.
- Teks tampil: hanya dari l10n.

## File khusus yang wajib ada
- `core/network/catbox_client.dart` : semua panggilan API
- `core/audio/sfx_player.dart` : semua suara + mute
- `core/utils/file_validator.dart` : ukuran dan tipe file
- `core/utils/exif_stripper.dart` : buang metadata
- `core/utils/formatters.dart` : ukuran, tanggal
- `core/utils/clipboard_share.dart` : salin dan bagikan
- `core/storage/secure_storage.dart` : userhash
- `core/error/failure.dart` : semua pesan error
- `design_system/components/` : tombol, sheet, chip, nav, tile

## Struktur
```
lib/
  app/            app, router, di
  core/           config, error, network, database, storage, audio, utils
  design_system/  tokens, theme, components
  features/<nama>/{data,domain,presentation}
  l10n/
```
Fitur: onboarding, files, upload, albums, share, settings.
Domain tidak boleh impor data atau presentation.
Jangan buat file kosong yang tidak dipakai.

## API catbox.moe
POST multipart `https://catbox.moe/user/api.php`
- `fileupload`: `reqtype`, `fileToUpload`, `userhash` (opsional)
- `urlupload`: `reqtype`, `url`, `userhash` (opsional)
- `deletefiles`: `reqtype`, `userhash`, `files` (dipisah spasi)
- `createalbum`: `reqtype`, `userhash`, `title`, `desc`, `files`

Balasan teks. Upload sukses = URL `https`. Selain itu error.

## Aturan file
- Maks 200 MB. Tolak `.exe`, `.scr`, `.cpl`, `.doc*`, `.jar`.
- Buang EXIF foto sebelum upload.
- `userhash` tidak boleh di-log.
- Riwayat lokal (drift), bisa ekspor/impor JSON.

## Stack
riverpod, dio, drift, file_picker, flutter_secure_storage, share_plus,
receive_sharing_intent, flutter_svg, audioplayers, image, intl, path_provider.
Flutter 3.50.4 / Dart 3.14.4. Material UI diimpor dari `package:material_ui/material_ui.dart`.
Pakai versi stabil terbaru yang saling cocok (lihat `pubspec.yaml`).

## Desain
Terang: bg `#F6F1EA`, card `#FFFDF9`, teks `#2B1D14`, aksen `#0F6B70`,
butter `#F4D58D`, coral `#E8806A`, lavender `#C9BFE8`.
Gelap: bg `#17110D`, card `#241B15`, teks `#F6F1EA`, aksen `#63C5C0`.
Sudut 16–24, teks sedikit, thumbnail jadi fokus.
DILARANG: neobrutalism, gradasi ungu, glow, emoji sebagai ikon.
Acuan desain: `meong-mocup.html`.

## GitHub Actions
- `ci.yml` tiap push: flutter create android (jika belum ada), patch android, pub get, build_runner, gen-l10n, analyze, test, build apk release (`lib/main_prod.dart`), upload artifact.
- `release.yml` tag `v*`: APK ke GitHub Releases.
- Signing: keystore dari GitHub Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) supaya APK bisa di-update. Jangan commit keystore.

## Keamanan
- Jangan jalankan command berbahaya tanpa alasan.
- Jangan hapus database/project/file massal.
- Jangan `git reset --hard` tanpa izin eksplisit.
- Jangan ekspos/log API key, token, password, cookie, secret, atau userhash.
- Jangan ubah `.env` (proyek ini tidak memakai `.env`).
- Sebelum operasi destructive, minta persetujuan user.

## Urutan kerja
1. Kerangka + CI sampai hijau
2. Design system
3. Upload + riwayat
4. Detail + hapus
5. Sambutan + SFX
6. Album + share + akun

Tulis file lengkap, bukan potongan.
