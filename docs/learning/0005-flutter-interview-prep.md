# Persiapan interview Flutter

Pertanyaan yang sering muncul, dikelompokkan per langkah membangun JobTrack.
Jawaban dibuat singkat, cukup untuk diucapkan dalam 30 detik.

## Langkah 0: Widget dan layout (`ApplicationCard`)

**Apa beda `StatelessWidget` dan `StatefulWidget`?**
`StatelessWidget` tidak punya data yang berubah: tampilannya hanya bergantung pada constructor parameter. `StatefulWidget` punya `State` object yang bisa berubah, dan `setState` memicu `build` ulang. Kartu kita stateless karena hanya menampilkan data.

**Apa itu `BuildContext`?**
Posisi widget di dalam widget tree. Dipakai untuk mencari sesuatu di atasnya, misalnya `Theme.of(context)` mencari `Theme` terdekat ke atas.

**Apa itu Widget tree, Element tree, dan RenderObject tree?**
Widget = konfigurasi (ringan, immutable, sering dibuat ulang). Element = instance widget yang hidup di tree dan menyimpan state. RenderObject = yang benar-benar mengatur layout dan menggambar. Saat `build` dipanggil ulang, Flutter membandingkan widget baru dengan yang lama dan hanya meng-update yang berubah.

**Kenapa memakai `const` pada widget?**
Widget `const` dibuat sekali saat compile time dan dipakai ulang. Saat parent rebuild, Flutter melihat widget-nya identik dan melewati rebuild bagian itu. Hasilnya lebih hemat CPU dan memory.

**Jelaskan aturan layout Flutter.**
"Constraints go down, sizes go up, parent sets position." Parent memberi batas ukuran ke child, child memilih ukurannya di dalam batas itu, lalu parent menentukan posisinya.

**Apa beda `Expanded` dan `Flexible`?**
Keduanya membagi sisa ruang di `Row`/`Column`. `Expanded` memaksa child mengisi seluruh bagiannya. `Flexible` membolehkan child lebih kecil. `Expanded` = `Flexible(fit: FlexFit.tight)`.

**Kenapa error "RenderFlex overflowed" muncul?**
Isi `Row`/`Column` lebih besar dari ruang yang tersedia. Solusi: bungkus bagian yang panjang dengan `Expanded`/`Flexible`, pakai `maxLines` + `overflow: TextOverflow.ellipsis`, atau buat bisa di-scroll.

**Apa itu `Key` dan kapan perlu?**
Penanda identitas widget. Perlu saat widget yang punya state di dalam list bisa berpindah urutan, ditambah, atau dihapus. Tanpa key, Flutter bisa memasangkan state ke item yang salah. Contoh: `ValueKey(application.id)`.

**Apa beda hot reload dan hot restart?**
Hot reload memasukkan kode baru dan menjalankan `build` ulang, tetapi state tetap. Hot restart menjalankan app dari awal (`main`), jadi state hilang. Perubahan di `initState` atau variabel global butuh hot restart.

**Bagaimana mengatur warna dan font di seluruh app?**
Lewat `ThemeData` di `MaterialApp`. Widget membacanya dengan `Theme.of(context)`. Dengan begitu, mengganti warna cukup di satu tempat, dan dark mode juga lebih mudah.

## Langkah 1: Model data (`JobApplication`)

Ditambahkan saat langkah ini dikerjakan.

## Langkah 2: List (`ListView.builder`)

Ditambahkan saat langkah ini dikerjakan.

## Langkah 3: State management (Riverpod)

Ditambahkan saat langkah ini dikerjakan.

## Langkah 4: Navigasi (go_router)

Ditambahkan saat langkah ini dikerjakan.
