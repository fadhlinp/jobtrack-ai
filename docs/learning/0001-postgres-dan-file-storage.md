# 0001: PostgreSQL & penyimpanan file

*2026-11-18*

## Kenapa memakai PostgreSQL?

Data JobTrack AI **relasional**: user → lamaran → riwayat status, dan user → CV. Database relasional dibuat untuk itu:

- **Foreign key**: database sendiri menolak data rusak, misalnya lamaran dengan `user_id` yang tidak ada.
- **Join**: menggabungkan data dari beberapa tabel dalam satu query.
- **Transaction**: beberapa perubahan dijalankan sebagai satu kesatuan (semua berhasil atau semua batal). Contohnya, ubah status + catat history.

Kelebihan Postgres untuk proyek ini:
- **pgvector**: embedding untuk fitur AI disimpan di kolom biasa dan dicari dengan SQL (`ORDER BY embedding <=> $1`). Tidak perlu vector database terpisah seperti Pinecone atau Qdrant.
- **Tooling Go**: sqlc (generate kode Go yang type-safe dari SQL), goose (migration), dan pgx (driver).
- **Fitur bawaan**: `ENUM`, `CHECK`, `timestamptz`, `jsonb`, full-text search.
- **Gratis dan portabel**: jalan di Docker, punya free tier di Neon dan Supabase, dan dipakai di banyak perusahaan.

| Alternatif | Kenapa tidak dipilih |
|---|---|
| MySQL | Bagus, tapi dukungan pgvector dan sqlc lebih lemah |
| SQLite | Berupa satu file di satu mesin, kurang cocok untuk API di Docker |
| MongoDB | Tidak ada foreign key, jadi relasi harus dijaga manual di kode |
| Firebase | *Vendor lock-in*, dan tidak belajar backend |

> **Aturan umum:** mulai dengan Postgres, kecuali ada alasan spesifik untuk tidak memakainya.

## Kenapa file CV tidak disimpan di Postgres?

Bisa, dengan kolom `bytea`, tapi biasanya dihindari:
- Setiap backup, restore, dan replika ikut menyalin megabyte file PDF.
- File harus selalu lewat server API; tidak bisa memberi link download langsung.
- Storage database lebih mahal daripada object storage.

**Pola standar:** Postgres menyimpan *fakta tentang file* (nama, ukuran, tipe, pemilik, `storage_key`), sedangkan object storage menyimpan *byte-nya*.

## "S3" itu harus bayar?

**Tidak harus.** Yang dimaksud adalah **S3 API**, yaitu "bahasa" standar untuk object storage yang ditiru banyak provider, bukan hanya Amazon. Kode Go cukup memakai library S3 client, dan provider ditentukan lewat `.env` (endpoint, key, bucket). Pindah provider tidak perlu mengubah kode.

| Provider | Biaya | Catatan |
|---|---|---|
| **MinIO** (Docker lokal) | Gratis selamanya | Untuk development |
| **Cloudflare R2** | Free tier (±10 GB, tanpa biaya download) | Cocok untuk deploy; mungkin perlu kartu untuk aktivasi |
| **Backblaze B2** | Free tier (±10 GB) | Mirip R2 |
| **Supabase Storage** | Free tier (±1 GB) | Praktis kalau Postgres juga di Supabase |
| **AWS S3** | Free tier terbatas / berjangka | Paling mudah kebablasan biaya; hindari untuk proyek belajar |

Batas free tier bisa berubah, jadi cek lagi saat deploy. Sebagai gambaran, ratusan CV berukuran ±200 KB hanya sekitar 0,1 GB.

**Local disk** juga gratis, tapi file hilang saat container API di-redeploy, dan kodenya harus ditulis ulang saat pindah ke cloud.

## Apa itu presigned URL, dan bisa dipakai dengan S3 API gratis?

**Bisa.** Presigned URL adalah bagian dari S3 API, dan didukung MinIO, R2, B2, maupun endpoint S3 Supabase.

**Presigned URL** adalah link sementara yang ditandatangani API dengan secret key, dan memberi izin **satu aksi** untuk **satu file** selama beberapa menit. Contohnya: "boleh PUT `cvs/123.pdf` selama 5 menit". Client bicara langsung ke storage; byte file tidak lewat server Go, dan client tidak pernah melihat kredensial storage.

**Download (presigned GET):** sederhana. API mengecek kepemilikan, lalu mengembalikan URL yang berlaku 5 menit.

**Upload (presigned PUT):** tiga langkah:
1. `POST /v1/cvs`: API memvalidasi tipe dan ukuran, membuat baris `pending`, dan mengembalikan URL.
2. Client melakukan PUT file langsung ke storage.
3. `POST /v1/cvs/{id}/complete`: API mengecek file (ukuran dan *magic bytes*), lalu menandainya `ready`.

**Gotcha presigned upload:**
- **Batas ukuran sulit dipaksakan.** R2 tidak mendukung "POST policy", jadi ukuran dicek *setelah* upload, di langkah 3.
- **CORS:** browser memblokir upload ke host lain kecuali bucket dikonfigurasi CORS.
- **Host terikat ke signature:** URL yang ditandatangani untuk `localhost:9000` tidak bisa dipakai dari HP atau emulator Android, dan URL tidak bisa diedit karena signature-nya jadi rusak.
- **Data yatim:** kalau client tidak pernah memanggil `complete`, tersisa baris `pending` dan file sampah yang perlu dibersihkan.

## Hard delete atau soft delete?

Dipilih **soft delete**: kolom `deleted_at`, di mana `DELETE` di API menjadi `UPDATE ... SET deleted_at = now()`.

- ✅ Salah hapus bisa dipulihkan.
- ⚠️ **Setiap** query wajib `WHERE deleted_at IS NULL`. Lupa sekali saja, data "terhapus" muncul lagi. Penangkalnya: test khusus, review file `.sql` sqlc, atau *view* `active_...`.
- **Partial index** (`... WHERE deleted_at IS NULL`) membuat index hanya berisi baris aktif, jadi lebih kecil dan cepat.
- Tetap butuh **purge job** yang menghard-delete data berumur lebih dari 30 hari, supaya storage free tier tidak penuh dan data user benar-benar bisa hilang.

Detail lengkap ada di [`../decisions/0001-mvp-schema-and-api.md`](../decisions/0001-mvp-schema-and-api.md) bagian A5.
