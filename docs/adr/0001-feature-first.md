# 0001 — Feature-first + clean architecture ringan

## Status

Diterima.

## Konteks

Aplikasi punya enam area (onboarding, files, upload, albums, share, settings)
dengan kebutuhan modular ketat: fitur tidak saling impor, UI lewat Riverpod,
domain tidak bergantung data/presentation.

## Keputusan

- Struktur `features/<nama>/{data,domain,presentation}`.
- `core/` untuk layanan lintas fitur (network, database, storage, audio, utils).
- `design_system/` untuk token, tema, dan komponen bersama.
- State management Riverpod dengan provider manual (tanpa codegen riverpod)
  agar build_runner hanya untuk drift.

## Konsekuensi

- Lebih banyak file kecil, tetapi batas tanggung jawab jelas.
- Semua akses jaringan lewat `core/network/catbox_client.dart`.
