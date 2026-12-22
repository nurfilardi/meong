# Meong

Klien Android **tidak resmi**, open source (MIT), untuk [catbox.moe](https://catbox.moe).
Tanpa server sendiri, tanpa iklan, tanpa analytics.

Acuan desain: [`meong-mocup.html`](meong-mocup.html).

## Fitur

- Upload file (galeri, file, URL) dengan progress dan salin link
- Riwayat upload lokal (SQLite/drift), ekspor & impor JSON
- Grid file + filter Semua / Foto / Video / Lain
- Detail file: preview, salin link, bagikan, hapus
- Album
- Sambutan sekali tampil (nama, kotak kucing, konfeti) + SFX
- Terima share dari aplikasi lain langsung ke Meong
- Mode gelap, mute, userhash catbox, putar ulang sambutan

## Batasan file

- Maksimum **200 MB**
- Ditolak: `.exe`, `.scr`, `.cpl`, `.doc*`, `.jar`
- EXIF foto dibuang sebelum upload
- `userhash` tidak pernah di-log

## Stack

Flutter 3.50.4 / Dart 3.14.4, Riverpod, Dio, drift, file_picker,
flutter_secure_storage, share_plus, receive_sharing_intent, flutter_svg,
audioplayers, image, intl, path_provider.

Material UI diimpor dari `package:material_ui/material_ui.dart`.

## Alur kerja (CI)

Repo ini dikembangkan di lingkungan pengembangan: **tidak ada build lokal**. Semua codegen,
l10n, analyze, test, dan build APK berjalan di GitHub Actions.

```bash
git add -A
git commit -m "..."
git push
gh run watch
# jika gagal:
gh run view --log-failed
```

`ci.yml` menjalankan: `flutter create --platforms=android`, patch Android,
`pub get`, `build_runner`, `gen-l10n`, `analyze`, `test`, build APK release
(`lib/main_prod.dart`), lalu upload artifact `meong-apk`.

`android/` dan file generate (`*.g.dart`, `lib/l10n/generated/`) tidak di-commit.

## Menjalankan lokal (opsional, butuh Flutter 3.50.4)

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run -t lib/main_dev.dart
```

## Signing APK (agar bisa update)

Buat keystore sekali saja (simpan aman, jangan commit):

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias meong
base64 -w0 upload-keystore.jks > keystore.b64
```

Tambahkan ke GitHub Secrets repo:

```bash
gh secret set ANDROID_KEYSTORE_BASE64 < keystore.b64
gh secret set ANDROID_KEYSTORE_PASSWORD
gh secret set ANDROID_KEY_ALIAS
gh secret set ANDROID_KEY_PASSWORD
```

CI mendekode keystore ke `android/app/upload-keystore.jks` dan menulis
`android/key.properties`. Build release wajib memakai signing release (tidak
ada fallback debug) dan R8 (`isMinifyEnabled` + `isShrinkResources`) aktif
dengan aturan di `android/app/proguard-rules.pro`.

## Rilis

```bash
git tag v1.0.0
git push origin v1.0.0
```

`release.yml` membangun APK dan mengunggahnya ke GitHub Releases.

## Struktur

```
lib/
  app/            app, router, di
  core/           config, error, network, database, storage, audio, utils
  design_system/  tokens, theme, components
  features/       onboarding, files, upload, albums, share, settings
  l10n/           app_en.arb, app_id.arb
```

Detail: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Lisensi

MIT — lihat [`LICENSE`](LICENSE). Meong bukan produk resmi catbox.moe.
