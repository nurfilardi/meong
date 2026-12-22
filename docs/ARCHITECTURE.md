# Arsitektur Meong

Meong memakai **feature-first + clean architecture** ringan.

```
lib/
  app/            app, router, di (provider global)
  core/           config, error, network, database, storage, audio, utils
  design_system/  tokens, theme, components
  features/<n>/
    data/         datasources, models, repositories (implementasi)
    domain/       entities, repositories (kontrak)
    presentation/ pages, controllers, states, widgets
  l10n/           ARB + hasil generate
```

## Aturan dependensi

- `domain` tidak boleh mengimpor `data` atau `presentation`.
- Fitur tidak saling mengimpor. Kode bersama pindah ke `core/` atau
  `design_system/`.
- UI tidak memanggil Dio, database, storage, atau clipboard langsung.
  Semua lewat provider Riverpod -> repository.
- Warna, jarak, radius, durasi hanya dari `design_system/tokens`.
- Semua teks tampil dari `AppLocalizations` (ARB `en` + `id`).
- `core/network/catbox_client.dart` adalah satu-satunya tempat panggilan API
  catbox.moe.

## Alur data

1. Widget membaca state dari controller Riverpod.
2. Controller memanggil repository (domain).
3. Implementasi repository memakai datasource lokal (drift) atau remote
   (`CatboxClient`).
4. Error dipetakan ke `Failure` (`core/error/failure.dart`) lalu ditampilkan
   lewat l10n.

## Database

SQLite via drift. File database dibuat dengan `drift_flutter` di direktori
application support. Tabel riwayat file dan album tersimpan lokal; tidak ada
sinkronisasi ke server selain catbox.moe.

## Build

Android project dibuat ulang di CI dengan `flutter create --platforms=android`
lalu dipatch `scripts/patch_android.py` (izin INTERNET, intent share, nama
aplikasi Meong, signing release). `android/` tidak di-commit.
