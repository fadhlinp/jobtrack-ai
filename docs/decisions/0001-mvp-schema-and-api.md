# 0001: Skema database dan kontrak API untuk MVP

- **Status:** Diterima
- **Tanggal:** 2026-11-18

## Konteks

JobTrack AI butuh fondasi data dan kontrak API sebelum kode Go, Next.js, dan Flutter mulai ditulis. `openapi.yaml` menjadi *single source of truth* untuk ketiga app itu.

Batasan proyek:
- Proyek belajar, dikerjakan satu developer.
- **Harus gratis.** Hanya boleh pakai layanan yang punya free tier.
- Nanti ada fitur AI (CV-to-job matching dengan pgvector), jadi desain sekarang tidak boleh menghalangi fitur itu.

Keputusan yang sudah dipilih:
- Status lamaran berupa **daftar tetap**.
- CV disimpan di **S3-compatible storage** dengan **presigned upload**.
- Auth memakai **access token + refresh token**.
- Satu user boleh punya **banyak CV**, dan CV **tidak** dihubungkan ke lamaran.

---

## Bagian A: Database

### A1. Kenapa PostgreSQL
Data kita bersifat relasional (user → lamaran → riwayat status), jadi kita butuh:
- **Foreign key**, supaya database sendiri menolak data yang rusak.
- **Join**, untuk mengambil data dari beberapa tabel dalam satu query.
- **Transaction**, supaya perubahan status dan riwayatnya selalu tersimpan bersamaan.

Selain itu:
- **pgvector** membuat fitur AI tidak butuh vector database terpisah.
- **sqlc** dan **goose** bekerja paling baik dengan Postgres.
- Free tier tersedia di Neon dan Supabase.

| Alternatif | Kenapa tidak dipilih |
|---|---|
| MySQL | Bagus, tapi dukungan pgvector, sqlc, dan fitur tipe datanya lebih lemah. |
| SQLite | Berupa satu file di satu mesin, jadi kurang cocok untuk API di Docker. |
| MongoDB | Tidak ada foreign key, sehingga relasi harus dijaga manual di kode Go. |
| Firebase | *Vendor lock-in*, dan kamu jadi tidak belajar backend. |

### A2. Primary key: `uuid` dengan `uuidv7()`

| Opsi | Kelebihan | Kekurangan |
|---|---|---|
| `bigserial` (1, 2, 3, …) | Kecil dan cepat | Membocorkan jumlah data (`/applications/1042`) dan mudah ditebak |
| UUIDv4 (acak penuh) | Tidak bisa ditebak | Nilainya tersebar acak di index, sehingga insert makin lambat saat data membesar |
| **UUIDv7** ✅ | Tidak bisa ditebak **dan** berurutan menurut waktu, jadi ramah index | 16 byte (vs 8 byte untuk bigint) |

`uuidv7()` tersedia bawaan di PostgreSQL 18. Kalau hosting gratisnya baru PG 17, generate ID di Go dengan `uuid.NewV7()` (`github.com/google/uuid`).

### A3. Waktu: selalu `timestamptz`
`timestamp` biasa tidak menyimpan timezone, dan ini sumber bug klasik saat user ada di zona waktu berbeda. `timestamptz` disimpan dalam UTC; client yang mengubahnya ke waktu lokal.

Untuk `applied_at` kita pakai `date`, karena yang penting hanya tanggal melamar, bukan jamnya.

### A4. `updated_at` diisi di query, bukan lewat trigger
- **Trigger**: tidak mungkin lupa, tapi bekerja "diam-diam" sehingga sulit dipahami saat belajar.
- **Eksplisit di query sqlc** (`SET ..., updated_at = now()`) ✅: terlihat jelas di setiap query. Konsekuensinya, kita harus disiplin.

### A5. Soft delete (kolom `deleted_at`) + purge setelah 30 hari

| Opsi | Kelebihan | Kekurangan |
|---|---|---|
| Hard delete (`DELETE FROM`) | Sederhana; data benar-benar hilang | Salah hapus tidak bisa dibatalkan |
| **Soft delete** ✅ | Salah hapus bisa dipulihkan; data lama masih bisa dipakai untuk analitik dan riwayat | *Setiap* query wajib `WHERE deleted_at IS NULL`; lupa sekali saja berarti bug, karena data yang "terhapus" muncul lagi |
| Tabel arsip (pindahkan ke `deleted_job_applications`) | Tabel utama tetap bersih | Dua tabel dengan struktur sama harus selalu disinkronkan |

Cara kerjanya:
- `job_applications` dan `cvs` punya kolom `deleted_at timestamptz` (NULL berarti aktif).
- `DELETE` di API menjadi `UPDATE ... SET deleted_at = now()`.
- Index dibuat sebagai **partial index** (`WHERE deleted_at IS NULL`). Karena semua query normal hanya mencari baris aktif, baris yang terhapus tidak membuat index membengkak.
- Untuk CV, file di storage **tidak** dihapus saat soft delete, supaya CV masih bisa dipulihkan.

**Kenapa tetap perlu purge (hard delete berkala)?** Kalau data yang dihapus disimpan selamanya, tabel dan storage terus membengkak, padahal kita hanya punya free tier. Ini juga masalah privasi: user mengira datanya sudah hilang. Jadi ada purge job berkala yang menghard-delete baris dengan `deleted_at` lebih dari 30 hari. Untuk CV, object di storage dihapus lebih dulu.

**Cara mencegah lupa `deleted_at IS NULL`:**
- Semua query ada di file `.sql` untuk sqlc, jadi mudah diperiksa saat review.
- Tulis test yang memastikan data yang sudah dihapus tidak muncul di list atau get.
- Alternatifnya, buat *view* `active_job_applications` yang sudah memfilter `deleted_at IS NULL`, lalu query ke view itu. Ini lebih aman, tapi menambah satu lapisan. Untuk MVP kita pakai filter eksplisit dulu.

Yang **tidak** memakai soft delete:
- `users`: belum ada endpoint hapus akun.
- `refresh_tokens`: sudah punya `revoked_at`.
- `application_status_history`: ikut status induknya. Kalau application di-soft-delete, history-nya ikut tersembunyi; kalau application di-purge, history-nya terhapus lewat cascade.

### A6. Kepemilikan data (mencegah IDOR)
IDOR (*Insecure Direct Object Reference*) terjadi saat user A bisa membaca data user B hanya dengan mengganti ID di URL. Pencegahannya:
- Setiap tabel milik user punya `user_id`.
- **Setiap query** memfilter `WHERE user_id = $current_user AND deleted_at IS NULL`.
- Kalau data tidak ditemukan, *sudah dihapus*, *atau milik orang lain*, API selalu menjawab **404**. Kalau dijawab 403, API justru mengonfirmasi bahwa ID itu ada.

Alternatif lanjutan: *Row-Level Security* (RLS) Postgres. Lebih kuat, tapi lebih rumit, jadi nanti saja.

### A7. Email: `citext`
`citext` adalah tipe text yang *case-insensitive*, sehingga `Dev@example.com` dan `dev@example.com` dianggap sama oleh constraint `UNIQUE`.

Alternatifnya, index unik pada `lower(email)`. Kekurangannya, kita harus ingat memanggil `lower()` di setiap query.

### A8. Password: argon2id
Password di-hash dengan **argon2id** (rekomendasi OWASP saat ini) memakai `golang.org/x/crypto/argon2`. bcrypt juga masih bisa diterima.

Jangan pernah memakai hash cepat seperti SHA-256 untuk password. Hash yang cepat membuat *brute force* juga cepat.

### A9. Refresh token disimpan sebagai hash SHA-256
- Client menerima token acak 32 byte. Database hanya menyimpan `sha256(token)`, jadi kalau database bocor, isinya tidak bisa dipakai untuk login.
- Kenapa di sini SHA-256 boleh, padahal untuk password tidak? Token acak 32 byte mustahil ditebak, jadi tidak perlu hash yang sengaja dibuat lambat.

**Rotation:**
- Setiap refresh memberi token baru dan me-revoke token lama, dengan relasi dicatat di `replaced_by`.
- Kalau token lama dipakai lagi, kemungkinan besar token itu dicuri. Responsnya: revoke semua sesi user tersebut.

### A10. Status: Postgres `ENUM`

| Opsi | Kelebihan | Kekurangan |
|---|---|---|
| **`ENUM`** ✅ | sqlc menghasilkan tipe Go yang typed; menambah nilai cukup `ALTER TYPE ... ADD VALUE` | Menghapus nilai sulit |
| `text` + `CHECK` | Mudah diubah | sqlc hanya menghasilkan `string` biasa |
| Tabel lookup `statuses` | Fleksibel | Hanya berguna untuk status buatan user, yang sudah kamu tolak |

Nilainya: `wishlist, applied, screening, interviewing, offer, accepted, rejected, withdrawn, ghosted`. Untuk MVP, belum ada aturan transisi: status apa pun boleh pindah ke status lain.

### A11. Status disimpan dua kali (denormalisasi)
`job_applications.status` adalah salinan status terbaru dari `application_status_history`.

- **Tanpa salinan**: status dihitung dari baris history terbaru. Datanya selalu benar, tapi setiap query list butuh subquery atau `DISTINCT ON`, jadi lebih lambat dan lebih rumit.
- **Dengan salinan** ✅: query list cepat dan sederhana. Risikonya, keduanya bisa tidak sinkron. Risiko itu dihilangkan dengan aturan: status **hanya** diubah lewat satu endpoint, dalam **satu transaction** (`SELECT ... FOR UPDATE` → `UPDATE` → `INSERT` history).

`FOR UPDATE` mengunci baris application selama transaction, supaya dua request yang mengubah status di saat bersamaan tidak saling menimpa.

### A12. `company_name` berupa text, bukan tabel `companies`
Tabel terpisah bisa menghindari duplikat seperti "Google" vs "google", tapi itu belum diperlukan untuk MVP (*premature normalization*). Kalau nanti dibutuhkan, migration-nya mudah.

### A13. CV: metadata di Postgres, file di object storage
- Postgres menyimpan *fakta tentang file*: nama asli, ukuran, tipe, pemilik, dan `storage_key`.
- File (byte-nya) disimpan di S3-compatible storage:
  - **MinIO** di Docker untuk development
  - **Cloudflare R2** atau **Supabase Storage** untuk deploy, keduanya gratis

  Kode Go hanya bicara "S3 API", jadi ganti provider cukup dengan mengubah `.env`.
- `storage_key = users/{user_id}/cvs/{cv_id}`. Nama file dari user **tidak pernah** dipakai sebagai key, untuk menghindari *path traversal*, karakter aneh, dan bentrok nama file.

Kenapa tidak `bytea` di Postgres? Database jadi membengkak, backup lambat, dan file harus selalu lewat server Go.

Kolom AI (`extracted_text`, `embedding`) **belum** dibuat. Kolom itu ditambahkan lewat migration saat fitur AI mulai dikerjakan. Jangan mendesain untuk kebutuhan yang belum jelas.

---

## Bagian B: Kontrak API

### B1. Versi lewat URL: `/v1`
Jelas terlihat dan mudah di-debug dengan curl.

Alternatifnya, versi lewat header (`Accept: application/vnd.jobtrack.v1+json`). Secara teori lebih "murni", tapi lebih merepotkan.

### B2. JSON `snake_case`
Sama dengan nama kolom database. Go (struct tag) dan Flutter (`json_serializable`) mudah menanganinya. camelCase juga sah; yang terpenting adalah **konsisten**.

Waktu memakai format RFC 3339 UTC (`2026-11-18T09:00:00Z`), dan ID berupa string UUID.

### B3. Format error: RFC 9457 (`application/problem+json`)
Satu bentuk standar untuk semua error, sehingga web dan mobile bisa memakai satu fungsi parser:

```json
{
  "type": "https://jobtrack.ai/problems/validation",
  "title": "Validation failed",
  "status": 422,
  "detail": "One or more fields are invalid.",
  "errors": [{ "field": "email", "message": "must be a valid email" }]
}
```

### B4. Auth: access token + refresh token

| | Access token | Refresh token |
|---|---|---|
| Bentuk | JWT (HS256) | String acak 32 byte |
| Umur | 15 menit | 30 hari |
| Disimpan di DB? | Tidak (*stateless*) | Ya, sebagai hash |
| Dipakai untuk | Setiap request (`Authorization: Bearer ...`) | Hanya `/auth/refresh` dan `/auth/logout` |

**Kenapa dua token?** JWT tidak bisa "ditarik kembali" sebelum kedaluwarsa. Dengan umur 15 menit, kerusakan akibat token bocor jadi terbatas. Refresh token yang disimpan di DB memungkinkan **logout** dan **revoke** sesi.

Alternatif yang ditolak: satu JWT berumur panjang. Lebih sederhana, tapi tidak ada logout yang sesungguhnya.

**Penyimpanan di client:**
- **Mobile**: `flutter_secure_storage`.
- **Web**: simpan refresh token di cookie `httpOnly` lewat route handler Next.js (pola BFF, *Backend for Frontend*). **Jangan** simpan di `localStorage`, karena bisa dicuri lewat XSS.

**Login gagal** selalu dijawab 401 "invalid credentials", tanpa menyebut apakah email atau password yang salah, supaya attacker tidak bisa mengecek email mana yang terdaftar.

Saat register, email yang sudah ada dijawab 409. Ini memang membocorkan bahwa email itu terdaftar, tapi trade-off ini umum diterima demi UX.

### B5. Pagination: cursor (keyset)
- **Offset** (`?page=3`): sederhana, tapi lambat di halaman yang jauh. Data juga bisa terlewat atau muncul dua kali kalau ada data baru di tengah-tengah.
- **Cursor** ✅ (`?limit=20&cursor=...` → `{items, next_cursor}`): stabil dan cepat, cocok untuk infinite scroll di mobile.

Cursor adalah string *opaque* (client tidak boleh mengartikan isinya). Isinya `created_at` + `id` item terakhir, di-encode base64url. Query-nya: `WHERE (created_at, id) < ($1, $2) ORDER BY created_at DESC, id DESC`, yang didukung oleh index `(user_id, created_at DESC, id DESC)`.

### B6. `PATCH` untuk update sebagian
`PUT` berarti mengganti seluruh resource, jadi client harus mengirim semua field. `PATCH` cukup mengirim field yang berubah.

Field yang dikirim `null` berarti "kosongkan", sedangkan field yang tidak dikirim berarti "jangan diubah". Di Go, perbedaan ini perlu ditangani dengan hati-hati (nanti dibahas saat implementasi).

### B7. Perubahan status punya endpoint sendiri
`POST /v1/applications/{id}/status-changes`, bukan lewat `PATCH`.

Kalau `status` bisa diubah lewat PATCH, ada jalan untuk mengubah status **tanpa** mencatat history. Dengan menjadikan perubahan status sebagai resource sendiri (sebuah "event"), history tidak mungkin terlewati. Mengubah ke status yang sama dijawab 422.

### B8. Upload CV dengan presigned URL
Alurnya tiga langkah:

```mermaid
sequenceDiagram
    participant C as Client
    participant A as API (Go)
    participant S as Storage (R2/MinIO)
    C->>A: POST /v1/cvs {label, filename, content_type, size_bytes}
    A->>A: validate type & size, insert row (pending)
    A-->>C: 201 {cv, upload: {url, method: PUT, headers}}
    C->>S: PUT url (file bytes)
    S-->>C: 200
    C->>A: POST /v1/cvs/{id}/complete
    A->>S: HEAD object + read first bytes
    A->>A: check size & magic bytes, set ready
    A-->>C: 200 {cv (ready)}
```

- **Kenapa ada langkah `complete`?** Server tidak melihat file saat di-upload, sementara R2 tidak bisa membatasi ukuran file pada presigned PUT. Jadi server harus memeriksa setelahnya:
  - ukuran file sesuai dan maksimal 5 MB
  - *magic bytes* sesuai tipe: `%PDF` untuk PDF, `PK` untuk DOCX

  Kalau pemeriksaan gagal, object dihapus dan API menjawab 422.
- **Download** memakai presigned GET (berlaku 5 menit) lewat `GET /v1/cvs/{id}/download-url`. Responsnya JSON `{url, expires_at}`, bukan redirect 302, karena lebih mudah ditangani Flutter dan `fetch`.
- `GET /v1/cvs` hanya menampilkan CV yang sudah `ready`.

**Catatan untuk nanti (di luar scope dokumen ini):**
- **CORS bucket** harus diatur supaya browser boleh upload langsung ke R2/MinIO.
- **Host MinIO**: signature presigned URL terikat ke host-nya. URL yang ditandatangani untuk `localhost:9000` tidak bisa dipakai dari HP atau emulator Android, jadi endpoint publik MinIO perlu dikonfigurasi.
- **Baris `pending` yatim**: perlu job pembersih untuk baris `pending` yang berumur lebih dari 24 jam, ditambah *lifecycle rule* di bucket.

---

## Konsekuensi
- Kode Go harus disiplin: filter `user_id` dan `deleted_at IS NULL` di setiap query, `updated_at` diisi eksplisit, dan perubahan status selalu lewat transaction.
- Soft delete butuh purge job berkala (task terpisah) supaya data dan file yang dihapus tidak menumpuk selamanya.
- Presigned upload menambah langkah `complete` dan butuh konfigurasi CORS, tapi file tidak membebani server API.
- Semua komponen bisa berjalan gratis: Postgres + MinIO di Docker untuk lokal; Neon/Supabase + R2 untuk deploy.
