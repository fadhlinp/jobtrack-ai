# Design docs

Setiap **fitur besar** diawali dengan dokumen desain, sebelum ada kode. Tujuannya ada dua:
merencanakan fitur dengan baik, dan berlatih cara kerja tech lead (desain solusi,
memecah pekerjaan, estimasi, mengelola risiko).

## Kapan perlu design doc?

Perlu kalau fitur itu memenuhi salah satu dari:
- butuh lebih dari satu PR
- mengubah `openapi.yaml` atau skema database
- menyentuh lebih dari satu app (mobile, api, web)
- menambah dependency atau bagian arsitektur baru

Perbaikan kecil atau satu widget tidak perlu design doc.

## Design doc vs ADR

| | Design doc (`docs/design/`) | ADR (`docs/decisions/`) |
|---|---|---|
| Isinya | rencana membangun **satu fitur** | catatan **satu keputusan** |
| Kapan ditulis | sebelum coding | saat keputusan dibuat |
| Umurnya | selesai saat fitur selesai (dievaluasi di akhir) | tetap berlaku sampai diganti ADR baru |
| Contoh | "Login di mobile dan API" | "Pakai Riverpod untuk state management" |

Satu design doc bisa menghasilkan beberapa ADR.

## Alur

1. Salin `0000-template.md` menjadi `NNNN-nama-fitur.md`. Status: **Draft**.
2. Tulis draft sendiri.
3. Review bersama Claude (pertanyaan, risiko, alternatif, estimasi). Status: **Direview**.
4. Revisi sampai jelas. Status: **Disetujui**.
5. Kerjakan task di bagian "Rencana kerja", satu PR per task.
6. Setelah selesai, isi bagian "Evaluasi" (estimasi vs aktual). Status: **Selesai**.

## Daftar

| No | Fitur | Status |
|---|---|---|
| | | |
