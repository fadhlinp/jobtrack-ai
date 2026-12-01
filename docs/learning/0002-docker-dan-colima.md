# 0002: Docker & Colima di macOS

*2026-11-18*

## Kenapa butuh Colima? Kenapa Docker tidak langsung jalan di Mac?

Container Docker memakai fitur **kernel Linux**, sedangkan macOS bukan Linux. Jadi di Mac selalu dibutuhkan **VM Linux kecil**, tempat container sebenarnya berjalan.

- **Colima** membuat dan mengelola VM itu. Gratis, open source, dan lebih ringan daripada Docker Desktop.
- CLI **`docker`** di Mac hanya "remote control" yang mengirim perintah ke Docker daemon di dalam VM.

```bash
brew install docker colima       # install CLI + VM manager
colima start --cpus 2 --memory 2 # first run: create the VM (2 CPU, 2 GB RAM)
docker info --format '{{.ServerVersion}}'  # check the CLI can reach the daemon
colima stop                      # stop the VM (frees RAM/CPU)
```

## Kenapa `colima start` pertama kali lama?

Colima **mengunduh disk image VM** (`downloading disk image ...`). Ukurannya beberapa ratus MB, dan ini hanya terjadi sekali. Start berikutnya hanya beberapa detik.

## Apa arti error `dial unix /var/run/docker.sock: connect: no such file or directory`?

`docker.sock` adalah **socket**, semacam "pintu" yang dipakai CLI `docker` untuk bicara dengan daemon. Error ini muncul kalau daemon **belum menyala**, biasanya karena VM Colima belum selesai start, sehingga pintunya belum ada.

**Solusi:** tunggu sampai `colima start` mencetak `msg=done`, lalu coba lagi.

## Saat lanjut, kenapa tidak perlu `--cpus 2 --memory 2` lagi?

Colima **menyimpan konfigurasi saat VM pertama kali dibuat** di `~/.colima/default/colima.yaml`. `colima stop` hanya *mematikan* VM, tidak menghapusnya, jadi `colima start` berikutnya memakai pengaturan yang sama.

> Analogi: spesifikasi laptop dipilih sekali saat membeli. Setelah itu cukup tekan tombol power.

Flag hanya perlu ditulis lagi kalau mau **mengubah** spesifikasi:
```bash
colima stop
colima start --cpus 4 --memory 4
colima list   # check the CPUS and MEMORY columns
```
Pengecualian: ukuran **disk** (`--disk`) hanya bisa diperbesar, tidak bisa diperkecil, tanpa `colima delete`.

## Apakah Colima berdampak ke performa laptop?

**Hanya saat menyala**, dan dampaknya kecil.

| Resource | Saat menyala | Saat mati |
|---|---|---|
| RAM | Sampai 2 GB (sesuai batas) | 0 |
| CPU | Idle mendekati 0%; maksimal 2 core saat sibuk | 0 |
| Baterai | Sedikit lebih boros | Tidak ada |
| Disk | Disk image + image Docker (beberapa GB) | Tetap terpakai |

**Tips:**
- Jalankan `colima stop` saat tidak dipakai.
- Cek pemakaian di **Activity Monitor**, pada proses `com.apple.Virtualization.VirtualMachine`, atau dengan `docker stats` (tekan `Ctrl+C` untuk keluar).
- Kalau disk mulai penuh:
  ```bash
  docker system df     # show disk usage by Docker
  docker image prune   # remove images not used by any container
  ```

Untuk skala belajar, Postgres dan MinIO hanya butuh beberapa ratus MB, jadi 2 CPU dan 2 GB sudah cukup.
