# NNNN: <Nama fitur>

- **Status:** Draft | Direview | Disetujui | Selesai
- **Penulis:** <nama>
- **Tanggal:** YYYY-MM-DD
- **App yang tersentuh:** mobile / api / web
- **PR terkait:** (diisi saat mulai coding)

<!--
Cara pakai: salin file ini menjadi NNNN-nama-fitur.md (nomor berikutnya).
Tulis singkat: poin-poin dan tabel lebih baik daripada paragraf panjang.
Hapus komentar petunjuk seperti ini setelah bagiannya diisi.
-->

## 1. Latar belakang dan masalah

<!-- Masalah apa yang diselesaikan? Untuk siapa? Kenapa sekarang?
Satu paragraf pendek. Belum membahas solusi. -->

## 2. Tujuan

<!-- Apa yang harus benar setelah fitur ini selesai? Tulis yang bisa dicek.
Contoh: "User bisa login di app mobile dan tetap login setelah app ditutup." -->

-

## 3. Bukan tujuan (non-goals)

<!-- Apa yang sengaja TIDAK dikerjakan sekarang? Ini menjaga scope tetap kecil.
Contoh: "Login dengan Google belum dibuat." -->

-

## 4. Usulan solusi

<!-- Gambaran besar dulu: komponen apa saja dan bagaimana mereka berhubungan.
Diagram alur sederhana (teks atau Mermaid) sangat membantu. -->

```mermaid
sequenceDiagram
    participant App as Mobile app
    participant API as Go API
    participant DB as PostgreSQL
    App->>API: ...
    API->>DB: ...
```

## 5. Detail

### 5.1 Perubahan API (`openapi.yaml`)

<!-- Endpoint baru/berubah, request dan response, kode error.
Ingat: openapi.yaml diubah dulu, baru kode. -->

| Method | Path | Keterangan |
|---|---|---|
| | | |

### 5.2 Data dan skema database

<!-- Tabel/kolom baru, index, migration. Tulis "tidak ada" kalau memang tidak ada. -->

### 5.3 Per app

<!-- Apa yang berubah di tiap app: struktur folder, provider, handler, dsb.
Hanya app yang tersentuh. -->

- **api:**
- **mobile:**

## 6. Alternatif yang dipertimbangkan

<!-- Minimal satu alternatif. Kenapa usulan di atas lebih baik untuk proyek ini
(belajar, satu developer, free tier)? -->

| Alternatif | Kelebihan | Kenapa tidak dipilih |
|---|---|---|
| | | |

## 7. Risiko dan pertanyaan terbuka

<!-- Apa yang bisa salah? Apa yang belum kamu tahu? Pertanyaan yang belum terjawab
ditulis di sini, jangan disembunyikan. -->

| Risiko / pertanyaan | Dampak | Rencana |
|---|---|---|
| | | |

## 8. Rencana kerja

<!-- Pecah menjadi task kecil: satu task = satu PR yang bisa di-review dalam sekali duduk.
Urutkan berdasarkan ketergantungan. Estimasi dalam jam. Kolom "Aktual" diisi setelah selesai. -->

| # | Task (satu PR) | App | Estimasi | Aktual |
|---|---|---|---|---|
| 1 | | | | |

## 9. Test plan

<!-- Bagaimana membuktikan fitur ini benar? Unit test, widget test, test handler Go,
dan langkah cek manual. -->

-

## 10. Selesai: evaluasi

<!-- Diisi setelah fitur selesai. Estimasi vs aktual: meleset di mana dan kenapa?
Apa yang akan dilakukan berbeda lain kali? -->
