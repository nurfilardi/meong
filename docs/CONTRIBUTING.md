# Contributing

Terima kasih sudah mau membantu Meong.

## Sebelum mulai

1. Baca `PROMPT.md`, `AGENTS.md`, dan `docs/ARCHITECTURE.md`.
2. Ikuti aturan modular: satu file satu tanggung jawab, kode bersama ke
   `core/` atau `design_system/`, teks tampil dari l10n, token desain dari
   `design_system/tokens`.

## Build & test

Semua build, codegen, analyze, dan test berjalan di GitHub Actions
(`.github/workflows/ci.yml`). Jangan commit `android/`, `*.g.dart`, atau
`lib/l10n/generated/`.

## Pull request

- Jelaskan perubahan dan alasan singkatnya.
- Pastikan CI hijau.
- Jangan sertakan keystore, userhash, token, atau data pribadi.
- Update `docs/DECISIONS.md` untuk keputusan desain/teknis yang perlu dicatat.
