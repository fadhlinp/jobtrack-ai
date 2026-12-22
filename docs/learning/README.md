# Catatan Belajar

Kumpulan pembelajaran dari pertanyaan yang muncul selama membangun JobTrack AI.
Format: tanya-jawab, satu file per topik. Istilah teknis dan kode tetap dalam bahasa Inggris.

Keputusan desain yang resmi ada di [`../decisions/`](../decisions/). Folder ini untuk
*pemahaman*: kenapa sesuatu bekerja seperti itu, apa alternatifnya, dan gotcha yang ditemui.

| # | Topik | Isi singkat |
|---|---|---|
| 0001 | [PostgreSQL & penyimpanan file](0001-postgres-dan-file-storage.md) | Kenapa Postgres, S3 API vs AWS S3, opsi gratis, presigned URL, soft delete |
| 0002 | [Docker & Colima di macOS](0002-docker-dan-colima.md) | Kenapa butuh VM, `docker.sock`, konfigurasi tersimpan, dampak performa |
| 0003 | [Null safety di Dart](0003-dart-null-safety.md) | Sound vs unsound, `?`, `!`, type promotion, `late`, `required`, error import `package:` |
| 0004 | [Widget pertama di Flutter](0004-flutter-application-card.md) | `ApplicationCard`: constructor, `build`, theme, `Row`/`Column`/`Expanded`, `copyWith`, `const`, `MainAxisSize`, main/cross axis, `fromSeed`, `textTheme` + `copyWith`, `const` vs runtime, warna hex, `SafeArea` |
| 0005 | [Persiapan interview Flutter](0005-flutter-interview-prep.md) | Pertanyaan dan jawaban interview per langkah membangun app |
| 0006 | [Git: squash merge, rebase, dan merge dari main](0006-git-squash-merge.md) | Kenapa `-d` ditolak, branch dari branch yang di-squash, merge vs rebase, `--force-with-lease` |
| 0007 | [Build dan rilis app Flutter](0007-flutter-build-dan-rilis.md) | APK vs AAB, signing, build iOS, biaya store, nomor versi, izin `INTERNET`, `--dart-define` vs `.env`, konfigurasi mobile tidak rahasia |
