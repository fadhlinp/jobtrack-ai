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

**Apa beda `ListView` biasa dan `ListView.builder`?**
`ListView(children: [...])` membuat semua child sekaligus di awal. `ListView.builder` itu lazy: `itemBuilder` hanya dipanggil untuk item yang akan terlihat di layar, dan item yang sudah keluar layar dibuang. Untuk list pendek, keduanya sama saja. Untuk list panjang atau data dari API, pakai `builder`. Mirip `ScrollView` + `.map()` vs `FlatList` di React Native.

**Apa fungsi `itemCount` dan `itemBuilder`?**
`itemCount` memberi tahu jumlah item. `itemBuilder: (context, index)` dipanggil dengan `index` 0, 1, 2, ... dan mengembalikan satu widget untuk posisi itu. Tanpa `itemCount`, `ListView.builder` menganggap list-nya tak terbatas, jadi `index` terus naik sampai terjadi `RangeError`.

**Bagaimana memberi jarak atau garis di antara item?**
Pakai `ListView.separated` dengan `separatorBuilder`, misalnya `const SizedBox(height: 8)` atau `Divider()`. Separator hanya muncul di antara item, tidak di atas item pertama dan tidak di bawah item terakhir. Di `separated`, `itemCount` wajib diisi (`required`), jadi lupa mengisinya langsung jadi compile error. Mirip `ItemSeparatorComponent` di FlatList.

**Kenapa `ListView` di dalam `Column` bisa error?**
`Column` memberi child-nya tinggi yang tidak terbatas (unbounded), sedangkan `ListView` ingin setinggi mungkin. Hasilnya error "Vertical viewport was given unbounded height". Solusinya: bungkus `ListView` dengan `Expanded`, supaya tingginya sama dengan sisa ruang di `Column`. Ini contoh aturan "constraints go down" dari langkah 0.

**Kenapa padding diberikan ke `ListView`, bukan ke parent-nya?**
Kalau padding ada di parent (misalnya `SafeArea(minimum: ...)`), item yang di-scroll akan terpotong di batas padding itu, jadi terlihat seperti ada bingkai kosong. Kalau pakai `ListView(padding: ...)`, padding ikut ter-scroll dan item bisa bergerak sampai ke tepi layar.

**Kenapa `const SizedBox(height: 8)` boleh `const`, tapi `ApplicationCard(jobApplication: applications[index])` tidak?**
`const` butuh nilai yang sudah diketahui saat compile time, sebelum app jalan. Angka `8` memenuhi syarat itu. Nilai `applications[index]` baru diketahui saat runtime, karena `index` baru ada ketika `itemBuilder` dipanggil.

**Kapan item di list butuh `Key`?**
Saat item yang punya state bisa berpindah urutan, ditambah, atau dihapus (misalnya sort, filter, swipe to delete). Pakai id yang stabil, misalnya `ValueKey(application.id)`. Jangan pakai `index` sebagai key, karena `index` berubah saat urutan berubah. List kita sekarang belum butuh key karena item-nya stateless dan urutannya tetap.

**Bagaimana kalau list-nya sangat panjang atau datanya per halaman (pagination)?**
`ListView.builder` sudah lazy, jadi ribuan item tetap ringan. Untuk pagination, ambil halaman berikutnya saat user hampir sampai di bawah (lewat `ScrollController`, atau cek `index` mendekati `itemCount` di `itemBuilder`). Kalau semua item tingginya sama, `itemExtent` membuat scroll lebih efisien karena Flutter tidak perlu mengukur tiap item.

## Langkah 3: State management (Riverpod)

Ditambahkan saat langkah ini dikerjakan.

## Langkah 4: Navigasi (go_router)

Ditambahkan saat langkah ini dikerjakan.
