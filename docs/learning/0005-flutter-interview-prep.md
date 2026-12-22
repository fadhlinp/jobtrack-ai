# Persiapan interview Flutter

Pertanyaan yang sering muncul, dikelompokkan per langkah membangun JobTrack.
Jawaban dibuat singkat, cukup untuk diucapkan dalam 30 detik.

## Langkah 0: Widget dan layout (`ApplicationCard`)

**Apa beda `StatelessWidget` dan `StatefulWidget`?**
`StatelessWidget` tidak punya data yang berubah: tampilannya hanya bergantung pada constructor parameter. `StatefulWidget` punya `State` object yang bisa berubah, dan `setState` memicu `build` ulang. Kartu kita stateless karena hanya menampilkan data.

**Seperti apa contoh `StatefulWidget` yang paling sederhana?**
Counter: tap tombol, angkanya naik.
```dart
class Counter extends StatefulWidget {
  const Counter({super.key});

  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => setState(() => _count++),
      child: Text('Count: $_count'),
    );
  }
}
```
- **Dua class:** widget-nya hanya konfigurasi, sedangkan `State` menyimpan data yang berubah. Flutter sering membuat ulang widget, tapi object `State` tetap hidup, jadi `_count` tidak hilang.
- **`setState`:** tanpa `setState`, angkanya berubah di memori tapi layar tidak ter-update.

Padanannya di React: `useState(0)` ≈ field `_count`, dan `setCount(...)` ≈ `setState(...)`.

**Apa itu `initState` dan `dispose`?**
- **`initState`:** dipanggil sekali saat widget pertama kali muncul. Mirip `useEffect(() => {...}, [])`.
- **`dispose`:** dipanggil saat widget dibuang. Tempat menutup controller, timer, dan stream, mirip fungsi cleanup di `useEffect`.

Pakai `StatefulWidget` untuk state **lokal** satu widget, misalnya isi `TextField`, tab yang aktif, atau animasi. Pakai Riverpod untuk data yang dipakai banyak widget atau berasal dari API.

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

## Langkah 3: Status badge (`switch` expression)

**Apa itu `switch` expression di Dart 3?**
`switch` yang menghasilkan nilai, jadi bisa langsung disimpan ke variabel: `final color = switch (status) { ApplicationStatus.offer => ..., ... };`. Bentuknya lebih ringkas daripada `switch` statement lama yang butuh `case`, `return`, atau `break`. Mirip lookup `Record<Status, Color>` di TypeScript, tapi dicek oleh compiler.

**Kenapa pakai `switch`, bukan `if/else` atau `Map`?**
Karena ada exhaustiveness check. Kalau ada satu nilai enum yang belum ditangani, kode tidak bisa di-compile. Jadi kalau nanti ada status baru, compiler menunjuk semua tempat yang harus diubah. Dengan `Map`, key yang terlewat baru ketahuan saat runtime, sebagai `null`. Sudah dicoba di `StatusBadge`: kalau satu case di-comment, analyzer langsung memberi error `non_exhaustive_switch_expression` ("The type 'ApplicationStatus' is not exhaustively matched by the switch cases ...").

**Kenapa tidak pakai `_ =>` (default case)?**
`_` menangkap semua nilai yang tersisa, jadi exhaustiveness check jadi tidak berguna: status baru diam-diam ikut ke default dan tidak ada yang memperingatkan. Kalau beberapa nilai memang hasilnya sama, gabungkan dengan `||`, misalnya `ApplicationStatus.wishlist || ApplicationStatus.ghosted => abu-abu`.

**Kenapa warna status tidak ditaruh sebagai field di enum?**
Enum ada di layer `domain`, yang sebaiknya Dart murni dan tidak bergantung pada Flutter. `Color` itu urusan UI, jadi tempatnya di `presentation` (widget `StatusBadge`). Hasilnya, domain bisa di-test tanpa Flutter, dan tampilan bisa diganti (misalnya dark mode) tanpa menyentuh model.

**Bagaimana membuat bentuk pill (bulat penuh)?**
`Container` dengan `BoxDecoration(color: ..., borderRadius: BorderRadius.all(Radius.circular(999)))` dan `padding`. Radius yang sangat besar membuat kedua ujungnya selalu setengah lingkaran, berapa pun lebar teksnya. Sama dengan `borderRadius: 999` di React Native.

**Kenapa `BoxDecoration` di badge tidak bisa `const`, padahal `BorderRadius`-nya bisa?**
`const` hanya bisa dipakai kalau semua isinya sudah diketahui saat compile time. Warna badge bergantung pada `status`, yang baru diketahui saat runtime, jadi `BoxDecoration`-nya tidak bisa `const`. Bagian yang nilainya tetap (`BorderRadius`, `EdgeInsets`, `Color(...)` di tiap case) tetap bisa `const`.

**Bagaimana judul panjang terpotong tanpa menabrak badge?**
Judul dibungkus `Expanded` di dalam `Row`, lalu diberi `SizedBox(width: 8)`, lalu badge. Badge mengambil lebar yang dia butuhkan lebih dulu, lalu `Expanded` mengambil sisanya, dan `TextOverflow.ellipsis` memotong teks yang tidak muat. `mainAxisAlignment: spaceBetween` tidak berpengaruh di sini, karena `Expanded` sudah menghabiskan semua sisa ruang.

## Langkah 4: State management (Riverpod)

Yang dibangun: `ApplicationRepository` (interface) dan `FakeApplicationRepository` (mock, delay 2 detik). Lalu `applicationRepositoryProvider` (`Provider`) dan `applicationsProvider` (`FutureProvider`). Terakhir, `Homepage` jadi `ConsumerWidget` yang menampilkan loading, error, atau data lewat `.when`.

Alurnya: `FakeApplicationRepository` → `applicationRepositoryProvider` → `applicationsProvider` → `Homepage`.

**Apa itu repository pattern, dan kenapa dipakai?**
Repository adalah satu class yang tugasnya hanya mengambil data. UI tidak tahu data itu datang dari mana: mock, API, atau database lokal. Ada tiga manfaatnya:
1. Sumber data bisa ditukar (fake → API) tanpa mengubah UI.
2. Mudah di-test, karena repository bisa diganti dengan versi palsu.
3. Kode UI dan kode data terpisah dengan jelas.

**Kenapa interface-nya di `domain/`, tapi implementasinya di `data/`?**
Interface adalah kontrak: "app butuh fungsi `fetchApplications()`". Kontrak ini tidak peduli sumber datanya, jadi tempatnya di `domain`. Implementasi adalah detail cara mengambil data (mock, HTTP), jadi tempatnya di `data`.

**Bagaimana membuat interface di Dart? Kenapa pakai `implements`, bukan `extends`?**
Dart tidak punya keyword `interface` seperti TypeScript. Yang dipakai adalah `abstract class` dengan method tanpa isi, lalu class lain memakai `implements`.
- `implements` artinya "ikut kontraknya saja". Semua method wajib ditulis ulang dengan `@override`.
- `extends` artinya "mewarisi isinya juga", jadi method dari parent ikut terbawa.

Untuk repository, yang kita mau hanya kontraknya, jadi pakai `implements`.

**Kenapa repository fake memakai `Future.delayed`?**
Supaya terasa seperti request jaringan sungguhan. Tanpa delay, data langsung ada dan state loading tidak pernah terlihat. Di app ini delay-nya 2 detik.

**Kenapa pakai Riverpod? Apa bedanya dengan `provider` dan BLoC?**
Riverpod dipakai untuk dua hal: state management dan dependency injection.
- **Dibandingkan `provider`** (package lama, buatan author yang sama): Riverpod tidak butuh `BuildContext` untuk membaca provider. Error "provider tidak ditemukan" juga tidak bisa terjadi untuk provider yang belum dideklarasikan, karena provider adalah variabel global yang dicek oleh compiler.
- **Dibandingkan BLoC:** boilerplate jauh lebih sedikit, karena tidak perlu class Event dan State terpisah. Untuk data async, `AsyncValue` sudah langsung menangani loading, error, dan data.

**Apa itu `ProviderScope`, dan kenapa dipasang di `main()`?**
`ProviderScope` adalah tempat Riverpod menyimpan nilai semua provider. Provider-nya sendiri hanya "resep". Nilainya baru dibuat dan disimpan di scope saat pertama kali dibaca.

Scope dipasang paling atas, `runApp(const ProviderScope(child: MyApp()))`, karena dua alasan:
1. Hanya widget **di bawah** scope yang bisa membaca provider.
2. Kalau scope dipasang di dalam satu halaman, state-nya ikut hilang saat halaman itu ditutup.

Mirip `QueryClientProvider` di root app React.

**Apa beda `Provider` dan `FutureProvider`?**
- `Provider<T>` memberi satu nilai biasa (sinkron). Cocok untuk object service seperti repository. Inilah bagian dependency injection-nya.
- `FutureProvider<T>` menjalankan fungsi async, lalu membungkus hasilnya menjadi `AsyncValue<T>`. Mirip `useQuery` di TanStack Query.

**Kenapa tipe provider-nya `Provider<ApplicationRepository>`, bukan `Provider<FakeApplicationRepository>`?**
Supaya kode yang memakainya hanya tahu interface-nya, bukan class fake-nya. Ada dua manfaat:
1. Saat Go API sudah jadi, cukup ganti satu baris `return FakeApplicationRepository()` menjadi `ApiApplicationRepository()`.
2. Di test, provider bisa diganti dengan `ProviderScope(overrides: [applicationRepositoryProvider.overrideWithValue(RepoYangError())])`. Override ini butuh tipe provider yang berupa interface.

**Apa beda `ref.watch` dan `ref.read`?**
- `ref.watch` artinya "pantau provider ini". Kalau nilainya berubah, provider atau widget yang memantau ikut dihitung ulang. Pakai ini di dalam provider dan di dalam `build()`.
- `ref.read` artinya "ambil nilainya sekali saja, tanpa memantau". Pakai ini hanya di event seperti `onPressed`.

Mirip dependency array di `useMemo` atau `useEffect`, tapi dicatat otomatis.

**Kalau repository tidak pernah berubah, kenapa tetap pakai `ref.watch`?**
Sekarang memang tidak berubah, jadi hasil `watch` dan `read` sama. Tapi nanti repository akan butuh token JWT, misalnya `ref.watch(authTokenProvider)`.

Saat user logout lalu login dengan akun lain, token berubah. Karena semuanya memakai `watch`, ini yang terjadi:
1. Repository dibuat ulang dengan token baru.
2. `applicationsProvider` ikut fetch ulang.
3. List milik user baru yang tampil.

Kalau memakai `read`, app tetap memakai repository lama dengan token lama. Akibatnya bisa tampil data user sebelumnya, atau request gagal.

**Perlu `await` sebelum `return repository.fetchApplications()` di dalam `FutureProvider`?**
Tidak perlu. `fetchApplications()` sudah mengembalikan `Future`, dan `Future` itu bisa langsung di-return. `async`/`await` baru dibutuhkan kalau kita perlu mengolah hasilnya dulu, misalnya mengurutkan list sebelum di-return.

**Apa itu `ConsumerWidget`?**
Versi `StatelessWidget` yang bisa membaca provider. Ada dua perubahan:
- `extends StatelessWidget` → `extends ConsumerWidget`
- `build(BuildContext context)` → `build(BuildContext context, WidgetRef ref)`

Lewat `ref` itulah widget bisa memanggil `ref.watch(...)`. Kalau widget butuh state lokal sendiri (misalnya `initState`), pakai `ConsumerStatefulWidget`.

**Apa itu `AsyncValue`, dan kenapa `.when` lebih aman daripada mengecek `isLoading`?**
`AsyncValue` adalah "kotak" yang isinya selalu salah satu dari tiga: loading, error, atau data.

`.when(loading:, error:, data:)` **mewajibkan** ketiganya ditangani. Kalau satu saja lupa, kode tidak bisa di-compile. Dengan pola `if (isLoading)` di TypeScript, lupa mengecek `error` tidak memunculkan peringatan apa pun.

Hasil `.when` adalah sebuah widget, jadi ditaruh langsung di `child:`. Variabel list hanya tersedia di dalam callback `data: (applications) => ...`, karena hanya di situ data dijamin sudah ada.

(`AsyncValue` juga sebuah sealed class, jadi bisa juga pakai `switch` dengan pattern `AsyncData(:final value)`.)

**Bagaimana kalau fetch gagal?**
Kalau repository melempar exception, `FutureProvider` berubah ke kondisi error, lalu `.when` menampilkan bagian `error:`. Di Riverpod 3, provider yang gagal otomatis di-retry dengan jeda yang makin lama (backoff). Untuk tombol "Coba lagi" manual, pakai `ref.invalidate(applicationsProvider)`, yang membuat provider fetch ulang.

**Kenapa muncul "Bad state: No ProviderScope found", padahal `ProviderScope` sudah ada di `main()`?**
Karena yang dipakai hot reload (`r`). Hot reload memuat kode baru dan menjalankan ulang `build()`, tapi **tidak** menjalankan ulang `main()`. Akibatnya, widget di root masih versi lama tanpa `ProviderScope`.

Solusinya hot restart (`R`). Hot restart menjalankan app dari awal, termasuk `main()`.

Pakai hot restart setiap kali mengubah:
- `main()`
- variabel global atau `static`
- `initState()`
- enum

## Langkah 5: Navigasi (go_router)

Yang dibangun:
- `lib/router.dart` berisi `GoRouter` dengan rute `/` (list) dan rute anak `applications/:id` (detail).
- `MaterialApp.router(routerConfig: router)`.
- `ApplicationPage` (dulu `Homepage`) dipindah ke `presentation/applications_page.dart`.
- `ApplicationDetailPage`, yang untuk sekarang hanya menampilkan id.
- `ApplicationCard` menerima `onTap`, dengan `InkWell` di dalam `Card`.

Tap card memanggil `context.push('/applications/${application.id}')`. Detail yang menampilkan data asli belum dibuat.

**Kenapa pakai go_router, bukan `Navigator.push` bawaan?**
`Navigator.push(context, MaterialPageRoute(...))` jalan, tapi ada dua kekurangan:
- Halamannya tidak punya alamat, jadi deep link (misalnya dari notifikasi: `jobtrack://applications/1`) sulit dibuat.
- Rute tersebar di setiap tombol.

go_router memberi setiap halaman sebuah path (seperti URL) dan menyimpan semua rute di satu tempat. Package ini juga mendukung deep link dan redirect (misalnya "belum login → `/login`"), dan dikelola oleh tim Flutter.

Perbandingan dengan yang sudah dikenal:
- React Navigation: `navigation.navigate('Detail', { id })` ≈ `context.push('/applications/1')`.
- Next.js: `app/applications/[id]` ≈ `GoRoute(path: 'applications/:id')`.

**Bagaimana setup-nya?**
1. Buat satu variabel global `final router = GoRouter(routes: [...])`.
2. Ganti `MaterialApp(home: ...)` menjadi `MaterialApp.router(routerConfig: router)`.

Dengan `MaterialApp.router`, router yang menentukan halaman mana yang tampil.

**Kenapa `GoRouter` dibuat di luar `build()`?**
Kalau dibuat di dalam `build()`, router baru dibuat setiap kali widget rebuild. Akibatnya posisi navigasi ter-reset, dan user terlempar kembali ke halaman awal.

Konsekuensinya: karena router adalah variabel global yang dibuat sekali saat app mulai, perubahan pada router butuh **hot restart** (`R`), bukan hot reload.

**Bagaimana mengambil parameter dari path?**
Tulis path dengan `:nama`, misalnya `applications/:id`. Lalu di `builder`, ambil nilainya dengan `state.pathParameters['id']!`.

Tanda `!` aman di sini, karena rute ini hanya cocok kalau `id` ada. Nilainya selalu `String`. Kalau butuh angka, `parse` sendiri.

**Kenapa yang dikirim lewat URL hanya `id`, bukan seluruh object `JobApplication`?**
URL harus cukup untuk membuka halaman dari nol. Saat app dibuka lewat deep link, tidak ada object yang bisa dioper, yang ada hanya teks `"1"`. Jadi halaman detail sendiri yang mengambil datanya berdasarkan `id`, misalnya lewat provider.

go_router punya `extra:` untuk mengoper object, tapi isinya hilang saat dibuka lewat deep link. Jadi `extra:` sebaiknya tidak dipakai untuk data utama.

**Apa beda `context.push` dan `context.go`? Apa yang terjadi saat back ditekan?**
- **`push`:** menaruh halaman baru di atas tumpukan. Back kembali ke halaman **sebelumnya**.
- **`go`:** membuang tumpukan lama dan menyusun tumpukan baru dari pohon rute. Back kembali ke **parent rute**, bukan ke halaman yang terakhir dilihat. Kalau rutenya top-level, tumpukannya hanya satu halaman: tidak ada tombol back, dan back Android menutup app.

Contoh: dari `/settings`, `go('/applications/1')` menghasilkan tumpukan list → detail. Jadi back ke list, bukan ke settings. Kalau pakai `push`, tumpukannya settings → detail, dan back kembali ke settings.

Kapan pakai yang mana:
- **`go`:** setelah login (supaya back tidak kembali ke halaman login), pindah tab, deep link.
- **`push`:** alur "masuk lalu kembali", misalnya list → detail.

**Rute anak (bertingkat) vs rute sejajar: apa bedanya?**
Rute anak ditulis di dalam `routes:` milik rute induknya, tanpa `/` di depan. Path-nya disambung ke induk: `/` + `applications/:id` = `/applications/:id`. Rute paling luar wajib diawali `/`.

Kesalahan yang pernah terjadi: `'applications/:id'` (tanpa `/`) ditaruh sejajar dengan `/`. Hasilnya error "GoException: no routes for location: /applications/1", karena rute itu tidak punya induk untuk disambung.

Rute detail juga bisa dibuat sejajar, dengan path `'/applications/:id'`. Untuk `push`, hasilnya sama saja. Tapi untuk `go` dan deep link, rute sejajar tidak punya tombol back. Karena itu, detail sebaiknya ditulis sebagai anak dari list.

**Bagaimana tombol back muncul di halaman detail?**
`AppBar` otomatis menampilkan tombol back kalau ada halaman di bawahnya dalam tumpukan. Halaman list adalah halaman paling bawah, jadi di sana tidak ada tombol back.

**Kenapa `ApplicationCard` menerima `onTap`, bukan langsung memanggil `context.push`?**
Supaya card tidak tahu apa-apa soal rute dan bisa dipakai ulang dengan aksi yang berbeda. Halaman yang memakainya yang menentukan apa yang terjadi saat di-tap. Sama dengan prop `onPress` di React Native.

Tipenya `VoidCallback?`, yaitu fungsi tanpa parameter dan tanpa nilai kembali (seperti `() => void` di TS). Karena nullable, card tidak bisa di-tap kalau `onTap` tidak diisi.

**Kenapa `Card` tidak punya `onTap`? Apa beda `InkWell` dan `GestureDetector`?**
Flutter memakai *composition*: setiap widget punya satu tugas. `Card` hanya mengurus tampilan, jadi untuk tap perlu dibungkus widget lain:
- **`InkWell`:** mendeteksi tap dan menampilkan efek ripple Material. Harus berada di dalam widget Material, misalnya `Card`.
- **`GestureDetector`:** hanya mendeteksi gesture, tanpa efek visual.

Ini sama seperti `View` di React Native yang tidak punya `onPress`, sehingga perlu dibungkus `Pressable`.

Beberapa widget sudah punya tap bawaan: `ListTile` (`onTap`) dan tombol (`onPressed`). Supaya ripple ikut membulat sesuai sudut card, beri `Card` properti `clipBehavior: Clip.antiAlias`.

**Kenapa `context.push` error "isn't defined"?**
`push` dan `go` adalah *extension method* yang ditambahkan go_router ke `BuildContext`. File yang memakainya harus import `package:go_router/go_router.dart`.
