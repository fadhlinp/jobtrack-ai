# Git: squash merge, rebase, dan merge dari main

## Apa yang terjadi saat PR di-squash merge?

GitHub menggabungkan semua commit di branch menjadi **satu commit baru** di `main`. Isinya sama, tetapi commit-nya berbeda. Commit lama di branch tidak ikut masuk ke `main`.

## Kenapa `git branch -d` ditolak setelah squash merge?

`-d` hanya menghapus branch yang commit-nya sudah ada di `main`. Setelah squash, commit lama tidak ada di `main`, jadi git mengira branch belum di-merge. Pakai `-D` untuk tetap menghapusnya.

## Branch B dibuat dari branch A, lalu A di-squash merge. Bagaimana sekarang?

Branch B masih membawa commit lama dari A. Kalau PR dari B langsung dibuat, file dari A muncul lagi di "Files changed".

Ada dua cara memperbaikinya:

| | Pull (merge) `main` ke branch | Rebase ke atas `main` |
|---|---|---|
| Perintah | `git pull --no-rebase origin main` lalu `git push` | `git rebase --onto main <commit-terakhir-A>` lalu `git push --force-with-lease` |
| "Files changed" di PR | Hanya perubahan B ✅ | Hanya perubahan B ✅ |
| Daftar commit di PR | Commit lama ikut terlihat, plus satu merge commit | Hanya commit milik B |
| Force push? | Tidak | Ya |
| Risiko | Rendah | Lebih tinggi |

Kenapa merge berhasil: GitHub membandingkan branch dengan titik terakhir branch itu bertemu `main`. Setelah merge, titik temunya adalah `main` terbaru, yang sudah berisi file A. Isi file A sama persis, jadi tidak ada conflict dan file itu tidak lagi terlihat sebagai perubahan.

Kapan memilih yang mana: kalau PR di-squash merge (seperti di repo ini), merge sudah cukup, karena daftar commit yang berantakan tidak akan masuk ke `main`. Rebase berguna kalau tim memakai merge biasa dan ingin riwayat `main` rapi.

## Kenapa `--force-with-lease`, bukan `--force`?

Keduanya mengganti isi branch di GitHub. `--force-with-lease` menolak push kalau ternyata ada orang lain yang menambahkan commit ke branch itu sejak terakhir kamu fetch. Jadi pekerjaan orang lain tidak hilang tanpa sengaja.
