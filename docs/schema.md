# Skema Database (MVP)

PostgreSQL 18. Alasan di balik setiap keputusan dan alternatifnya ada di
[`decisions/0001-mvp-schema-and-api.md`](decisions/0001-mvp-schema-and-api.md).

## ER diagram

```mermaid
erDiagram
    users ||--o{ refresh_tokens : "has sessions"
    users ||--o{ job_applications : owns
    users ||--o{ cvs : uploads
    job_applications ||--o{ application_status_history : "status log"
    refresh_tokens |o--o| refresh_tokens : "replaced_by"

    users {
        uuid id PK
        citext email UK
        text password_hash
        text name
        timestamptz created_at
        timestamptz updated_at
    }
    refresh_tokens {
        uuid id PK
        uuid user_id FK
        bytea token_hash UK
        timestamptz expires_at
        timestamptz revoked_at "nullable"
        uuid replaced_by FK "nullable"
        text user_agent "nullable"
        timestamptz created_at
    }
    job_applications {
        uuid id PK
        uuid user_id FK
        text company_name
        text job_title
        text job_url "nullable"
        text location "nullable"
        text job_description "nullable"
        text notes "nullable"
        application_status status
        date applied_at "nullable"
        timestamptz created_at
        timestamptz updated_at
        timestamptz deleted_at "nullable"
    }
    application_status_history {
        uuid id PK
        uuid application_id FK
        application_status from_status "nullable"
        application_status to_status
        text note "nullable"
        timestamptz changed_at
    }
    cvs {
        uuid id PK
        uuid user_id FK
        text label
        text original_filename
        text content_type
        bigint size_bytes
        text storage_key UK
        cv_upload_status upload_status
        timestamptz created_at
        timestamptz uploaded_at "nullable"
        timestamptz deleted_at "nullable"
    }
```

## DDL

DDL ini nanti dipindahkan menjadi `apps/api/migrations/00001_init.sql` (migration goose) di task berikutnya.

```sql
-- Requires PostgreSQL 18 for uuidv7(). On PG 17, drop the DEFAULTs on id
-- and generate UUIDv7 values in Go with uuid.NewV7().
CREATE EXTENSION IF NOT EXISTS citext;

CREATE TYPE application_status AS ENUM (
    'wishlist',
    'applied',
    'screening',
    'interviewing',
    'offer',
    'accepted',
    'rejected',
    'withdrawn',
    'ghosted'
);

CREATE TYPE cv_upload_status AS ENUM ('pending', 'ready');

CREATE TABLE users (
    id            uuid        PRIMARY KEY DEFAULT uuidv7(),
    email         citext      NOT NULL UNIQUE,
    password_hash text        NOT NULL,
    name          text        NOT NULL CHECK (length(name) BETWEEN 1 AND 100),
    created_at    timestamptz NOT NULL DEFAULT now(),
    updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE refresh_tokens (
    id          uuid        PRIMARY KEY DEFAULT uuidv7(),
    user_id     uuid        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash  bytea       NOT NULL UNIQUE,          -- sha256(raw token)
    expires_at  timestamptz NOT NULL,
    revoked_at  timestamptz,
    replaced_by uuid        REFERENCES refresh_tokens (id) ON DELETE SET NULL,
    user_agent  text,
    created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX refresh_tokens_user_id_idx ON refresh_tokens (user_id);

CREATE TABLE job_applications (
    id              uuid               PRIMARY KEY DEFAULT uuidv7(),
    user_id         uuid               NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    company_name    text               NOT NULL CHECK (length(company_name) BETWEEN 1 AND 200),
    job_title       text               NOT NULL CHECK (length(job_title) BETWEEN 1 AND 200),
    job_url         text,
    location        text,
    job_description text,
    notes           text,
    status          application_status NOT NULL DEFAULT 'wishlist',
    applied_at      date,
    created_at      timestamptz        NOT NULL DEFAULT now(),
    updated_at      timestamptz        NOT NULL DEFAULT now(),
    deleted_at      timestamptz                            -- soft delete; NULL = active
);
-- Partial indexes: only active rows, because every normal query filters
-- deleted_at IS NULL. Deleted rows don't bloat these indexes.
-- Serves "my applications, newest first" plus cursor pagination.
CREATE INDEX job_applications_user_created_idx
    ON job_applications (user_id, created_at DESC, id DESC)
    WHERE deleted_at IS NULL;
-- Serves "my applications with status = X".
CREATE INDEX job_applications_user_status_idx
    ON job_applications (user_id, status)
    WHERE deleted_at IS NULL;
-- Serves the purge job that hard-deletes rows soft-deleted > 30 days ago.
CREATE INDEX job_applications_deleted_at_idx
    ON job_applications (deleted_at)
    WHERE deleted_at IS NOT NULL;

CREATE TABLE application_status_history (
    id             uuid               PRIMARY KEY DEFAULT uuidv7(),
    application_id uuid               NOT NULL REFERENCES job_applications (id) ON DELETE CASCADE,
    from_status    application_status,                 -- NULL for the initial row
    to_status      application_status NOT NULL,
    note           text,
    changed_at     timestamptz        NOT NULL DEFAULT now(),
    CHECK (from_status IS DISTINCT FROM to_status)
);
CREATE INDEX application_status_history_app_idx
    ON application_status_history (application_id, changed_at);

CREATE TABLE cvs (
    id                uuid             PRIMARY KEY DEFAULT uuidv7(),
    user_id           uuid             NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    label             text             NOT NULL CHECK (length(label) BETWEEN 1 AND 100),
    original_filename text             NOT NULL CHECK (length(original_filename) BETWEEN 1 AND 255),
    content_type      text             NOT NULL CHECK (content_type IN (
                          'application/pdf',
                          'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
                      )),
    size_bytes        bigint           NOT NULL CHECK (size_bytes BETWEEN 1 AND 5242880), -- 5 MiB
    storage_key       text             NOT NULL UNIQUE,  -- users/{user_id}/cvs/{cv_id}
    upload_status     cv_upload_status NOT NULL DEFAULT 'pending',
    created_at        timestamptz      NOT NULL DEFAULT now(),
    uploaded_at       timestamptz,
    deleted_at        timestamptz,                       -- soft delete; NULL = active
    CHECK ((upload_status = 'ready') = (uploaded_at IS NOT NULL))
);
CREATE INDEX cvs_user_created_idx
    ON cvs (user_id, created_at DESC, id DESC)
    WHERE deleted_at IS NULL;
CREATE INDEX cvs_deleted_at_idx
    ON cvs (deleted_at)
    WHERE deleted_at IS NOT NULL;
```

## Catatan per tabel

**users**
- `email` bertipe `citext`, jadi pengecekan unik tidak membedakan huruf besar/kecil.
- `password_hash` berisi hash argon2id dalam format PHC string (`$argon2id$v=19$m=...`). Salt dan parameternya sudah termasuk di dalam string itu, jadi tidak perlu kolom terpisah.

**refresh_tokens**
- Satu baris = satu sesi login.
- Token mentah (32 byte acak, di-encode base64url) hanya dikirim ke client satu kali dan tidak pernah disimpan. Tabel hanya menyimpan `sha256(token)`.
- Saat refresh, baris lama diisi `revoked_at` dan `replaced_by`, lalu baris baru dibuat.
- Kalau token yang sudah di-revoke dipakai lagi, anggap token itu dicuri dan revoke semua token aktif milik user tersebut.

**job_applications**
- `status` adalah salinan dari `to_status` di baris history terbaru. Salinan ini disimpan supaya query list cepat.
- `status` **hanya** boleh diubah lewat endpoint status-change, dalam transaction yang sama dengan insert history.
- **Soft delete**: `DELETE /v1/applications/{id}` hanya mengisi `deleted_at = now()`. Baris history tidak disentuh; history ikut "tersembunyi" karena induknya sudah terhapus.

**application_status_history**
- *Append-only*: jangan pernah `UPDATE` atau `DELETE` baris secara langsung. Baris hanya ikut terhapus lewat cascade saat application induknya di-*purge* (hard delete oleh purge job).
- Baris pertama setiap application punya `from_status = NULL`.
- CHECK constraint menolak "perubahan" ke status yang sama.

**cvs**
- Dibuat dengan status `pending` saat client meminta upload URL.
- Berubah menjadi `ready` (dan `uploaded_at` terisi) setelah `POST /v1/cvs/{id}/complete` memeriksa file yang tersimpan.
- CHECK constraint terakhir menjaga `upload_status` dan `uploaded_at` tetap konsisten.
- **Soft delete**: `DELETE /v1/cvs/{id}` hanya mengisi `deleted_at`. File di storage **belum** dihapus; file baru dihapus oleh purge job, supaya CV masih bisa dipulihkan selama 30 hari.

## Soft delete dan purge
- Tabel yang memakai soft delete: `job_applications` dan `cvs`. Hanya dua tabel ini yang bisa dihapus lewat API.
- `users` belum punya soft delete karena belum ada endpoint hapus akun. `refresh_tokens` sudah punya `revoked_at`, dan `application_status_history` ikut induknya.
- **Purge job** (task terpisah, dijalankan berkala): hard delete baris dengan `deleted_at < now() - interval '30 days'`. Untuk `cvs`, object di storage dihapus dulu, baru barisnya. Saat baris `job_applications` dihapus, `ON DELETE CASCADE` ikut menghapus history-nya.
- Endpoint restore belum ada di MVP. Kolom `deleted_at` sudah cukup untuk menambahkannya nanti tanpa migration.
- Kolom untuk fitur AI (`extracted_text`, `embedding vector(...)`) ditambahkan lewat migration terpisah nanti.

## Aturan query untuk kode Go
- **Setiap** query ke tabel milik user wajib punya `WHERE user_id = $current_user AND deleted_at IS NULL`. Untuk baris history, cek kepemilikan dengan join ke `job_applications`, dan pastikan application-nya juga belum terhapus. Kalau datanya tidak ditemukan, sudah terhapus, atau milik orang lain, kembalikan 404, bukan 403.
- "Delete" = `UPDATE ... SET deleted_at = now() WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`. Kalau 0 baris yang terpengaruh, kembalikan 404.
- Hanya purge job yang boleh memakai `DELETE FROM`.
- Setiap `UPDATE` harus mengisi `updated_at = now()` secara eksplisit.
- Perubahan status dijalankan dalam satu transaction:
  1. `SELECT ... FOR UPDATE` pada baris application
  2. `UPDATE job_applications SET status = ...`
  3. `INSERT INTO application_status_history ...`
