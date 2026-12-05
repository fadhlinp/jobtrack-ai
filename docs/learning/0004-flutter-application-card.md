# 0004: Widget pertama di Flutter: `ApplicationCard`

*2026-12-03*

Ukuran dan warna di bawah sudah dicek dengan Flutter 3.50.1.

## Seperti apa kodenya?

```dart
import 'package:material_ui/material_ui.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.companyName,
    required this.jobTitle,
    this.location,
  });

  final String companyName;
  final String jobTitle;
  final String? location;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.work_outline, color: colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jobTitle,
                    style: textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(companyName, style: textTheme.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    location ?? 'Lokasi belum diisi',
                    style: textTheme.bodySmall?.copyWith(
                      color: location == null
                          ? colorScheme.onSurfaceVariant
                          : null,
                      fontStyle: location == null ? FontStyle.italic : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## Bagaimana susunan widget-nya?

```
Card
└─ Padding
   └─ Row
      ├─ Icon
      ├─ SizedBox (jarak 12)
      └─ Expanded
         └─ Column
            ├─ Text (jobTitle)
            ├─ SizedBox (jarak 4)
            ├─ Text (companyName)
            ├─ SizedBox (jarak 2)
            └─ Text (location)
```

Di Flutter, kartu, jarak, dan susunan semuanya widget.

## Kenapa import `material_ui`, bukan `flutter/material.dart`?

Di Flutter 3.50, `package:flutter/material.dart` sudah **deprecated**. Penggantinya `package:material_ui/material_ui.dart`.

**Jangan campur keduanya.** Keduanya punya class `Theme` sendiri. Saat app memakai `material_ui` dengan theme hijau, kartu dengan import lama malah memakai warna ungu default. Tidak ada error, jadi bug ini mudah terlewat.

## Kenapa `StatelessWidget`?

Kartu ini hanya menampilkan data dari parent. Tidak ada state yang disimpan di dalamnya.

## Apa arti constructor-nya?

| Kode | Arti |
|---|---|
| `const` | Widget bisa dibuat sebagai `const` |
| `super.key` | Meneruskan `key` ke parent class. `key` membantu Flutter mengenali widget |
| `required this.companyName` | Wajib diisi, lalu langsung disimpan ke field |
| `this.location` | Boleh tidak diisi, jadi nilainya null |

Field widget memakai `final`, karena widget immutable. Mirip props di React yang tidak boleh diubah.

## Apa itu `build` dan `BuildContext`?

`build` mengembalikan UI, mirip isi function component di React. `BuildContext` adalah posisi widget di tree.

`Theme.of(context)` mencari theme terdekat di atas posisi itu, mirip `useContext(ThemeContext)`. Kalau theme berubah, widget ini di-rebuild.

## Kenapa warna dan font diambil dari theme?

Supaya tampilannya konsisten dan mudah mendukung dark mode.

| Kode | Dipakai untuk |
|---|---|
| `colorScheme.primary` | Warna utama app |
| `colorScheme.onSurfaceVariant` | Teks yang kurang menonjol |
| `textTheme.titleMedium` | Judul |
| `textTheme.bodyMedium`, `bodySmall` | Teks biasa dan teks kecil |

## Apa arti `crossAxisAlignment: start`?

| Widget | Cross axis | Hasil `start` |
|---|---|---|
| `Row` | Vertikal | Icon dan teks mulai dari atas |
| `Column` | Horizontal | Teks rata kiri |

## Kenapa perlu `Expanded`?

Icon dan jarak mengambil tempat dulu. `Expanded` memberi **semua sisa lebar** ke teks, jadi teks tahu batasnya.

Tanpa `Expanded`, judul yang panjang bisa melewati tepi layar (RenderFlex overflowed).

## Apa arti `maxLines` dan `ellipsis`?

`maxLines: 1` membatasi judul jadi satu baris. `TextOverflow.ellipsis` menampilkan `...` kalau teks terpotong. Mirip `numberOfLines={1}` di React Native.

## Bagaimana `location` yang null ditangani?

```dart
location ?? 'Lokasi belum diisi'
```

Kalau `location` null, tampilkan teks pengganti. `''` tidak dianggap null, jadi hasilnya teks kosong.

```dart
textTheme.bodySmall?.copyWith(
  color: location == null ? colorScheme.onSurfaceVariant : null,
  fontStyle: location == null ? FontStyle.italic : null,
)
```

- `?.` dipakai karena type `bodySmall` adalah `TextStyle?`.
- `copyWith` membuat salinan dengan beberapa nilai diganti. Mirip `{ ...style, color }` di TS.
- Nilai `null` di `copyWith` berarti **pakai nilai lama**.

## Kenapa `location` tidak perlu di-copy ke local variable?

`location` memang public field, jadi tidak di-promote. Tapi kode ini tidak memanggil method pada `location`. `??` dan `== null` aman untuk nilai null.

## Kenapa ada yang `const` dan ada yang tidak?

`const SizedBox(width: 12)` sudah pasti saat compile time. `Icon` di sini memakai warna dari theme, yang baru diketahui saat runtime, jadi tidak bisa `const`.

Widget `const` yang sama memakai object yang sama, jadi Flutter bisa melewati rebuild yang tidak perlu.

## Kenapa kartu bisa memenuhi layar?

Default `Column` adalah `MainAxisSize.max`: pakai tinggi sebanyak mungkin. Hasil pengukuran di layar test 800 x 600:

| Letak kartu | Default (`max`) | `MainAxisSize.min` |
|---|---|---|
| Langsung di `body`, dengan `AppBar` | Tinggi 544 | Tinggi 106 |
| Di dalam `ListView` | Tinggi 106 | Tinggi 106 |

Solusinya, tambahkan ini di `Column`:

```dart
mainAxisSize: MainAxisSize.min,
```

## Apakah `context` berasal dari `colorScheme` di `MaterialApp`?

Tidak. `context` diberikan Flutter saat memanggil `build(context)`, dan menandai posisi widget di tree. Yang berasal dari `MaterialApp` adalah **theme**, termasuk `colorScheme`.

```
MaterialApp (theme: colorScheme)   ← theme disediakan di sini
└─ Homepage
   └─ ApplicationCard              ← context = posisi ini
```

`Theme.of(context)` mulai dari posisi itu, lalu mencari theme terdekat ke atas.

Karena mencarinya ke atas, `context` milik widget yang **membuat** `MaterialApp` tidak bisa menemukan theme tersebut: posisinya masih di atas `MaterialApp`.

## Kenapa ada ruang kosong di atas saat ada `AppBar`?

Area biru itu adalah `AppBar` sendiri, bukan jarak tambahan. `AppBar` mengisi area status bar (jam, baterai, Dynamic Island), ditambah satu baris toolbar setinggi 56. Tanpa `title`, toolbar itu kosong, jadi terlihat seperti ruang kosong.

## Kenapa tanpa `AppBar` kartu menabrak Dynamic Island?

`body` dari `Scaffold` mulai dari paling atas layar. Tanpa `AppBar`, tidak ada yang mengisi area status bar, jadi kartu digambar di bawah Dynamic Island.

Solusinya: bungkus isi layar dengan `SafeArea`. Mirip `SafeAreaView` di React Native.

```dart
Scaffold(
  body: SafeArea(
    child: ...,
  ),
)
```

`SafeArea` memberi jarak dari notch, Dynamic Island, dan garis home di bawah layar.

## Apa fungsi `mainAxisSize`?

Menentukan panjang `Row` atau `Column` di arah main axis-nya: `Column` ke bawah, `Row` ke samping.

| Nilai | Arti |
|---|---|
| `MainAxisSize.max` (default) | Pakai ruang sebanyak yang diberikan parent |
| `MainAxisSize.min` | Secukupnya, setinggi atau selebar isinya |

`max` hanya terasa kalau parent memberi batas. Di dalam `ListView`, tinggi tidak dibatasi, jadi `Column` tetap setinggi isinya.

## Untuk apa `scaffoldBackgroundColor`?

Warna latar setiap halaman (`Scaffold`), yaitu area di belakang kartu. Ditaruh di `ThemeData` supaya cukup ditulis sekali dan semua halaman ikut.

Tanpa ini, Material 3 memakai `colorScheme.surface`, yang hampir putih. Kartu putih jadi menyatu dengan latar. Dengan latar abu-abu muda `#F1F4F6`, kartu putih terlihat terpisah.

## Bagaimana menulis warna hex?

`Color(0xFFF1F4F6)`:

| Bagian | Arti |
|---|---|
| `0x` | Angka ditulis dalam hex |
| `FF` | Alpha (opacity): `FF` = tidak transparan, `00` = transparan penuh |
| `F1F4F6` | Warna RGB, sama dengan `#F1F4F6` di CSS |

Gotcha: `Color(0xF1F4F6)` (lupa `FF`) membuat alpha = 0, jadi warnanya tidak terlihat.

Cara lain untuk warna yang sama:

```dart
const a = Color(0xFFF1F4F6);
const b = Color.fromARGB(255, 241, 244, 246); // angka 0-255
const c = Color.fromRGBO(241, 244, 246, 1.0); // opacity 0.0-1.0
```

Dart tidak bisa langsung membaca string `'#F1F4F6'`. Kalau warnanya datang dari API, ubah dulu:

```dart
Color hexToColor(String hex) {
  return Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
}
```

Praktik yang baik: kumpulkan warna di satu file, jangan menulis hex berulang di banyak widget.

```dart
abstract final class AppColors {
  static const background = Color(0xFFF1F4F6);
  static const line = Color(0xFFD5DDE3);
  static const soft = Color(0xFFDDEFEC);
}
```

## Kenapa `SafeArea(minimum: EdgeInsets.all(8))` tidak menambah jarak di atas?

`minimum` artinya "padding paling sedikit", bukan "padding tambahan". Untuk setiap sisi, `SafeArea` memakai nilai yang lebih besar di antara system inset dan `minimum`.

| Sisi | System inset (iPhone 17, kira-kira) | `minimum` | Dipakai |
|---|---|---|---|
| Atas | ~62 (Dynamic Island) | 8 | 62 |
| Kiri/kanan | 0 | 8 | 8 |
| Bawah | ~34 (home indicator) | 8 | 34 |

Di atas, 62 lebih besar dari 8, jadi `minimum` tidak berpengaruh. Kartu tepat berada di bawah area Dynamic Island, tanpa jarak tambahan.

Supaya jaraknya ditambahkan, taruh `Padding` di dalam `SafeArea`:

```dart
SafeArea(
  child: Padding(
    padding: EdgeInsets.all(16), // ditambahkan setelah area aman
    child: ApplicationCard(...),
  ),
)
```

Kapan memakai `minimum`: untuk device tanpa notch, misalnya Android lama dengan inset 0, agar konten tidak menempel ke tepi layar.

## Apa beda `mainAxisAlignment` dan `crossAxisAlignment`?

Setiap `Row` dan `Column` punya dua arah:

- **Main axis**: arah susunan child. `Column` ke bawah, `Row` ke samping.
- **Cross axis**: arah yang tegak lurus. `Column` ke samping, `Row` ke atas-bawah.

| | `Column` | `Row` |
|---|---|---|
| `mainAxisAlignment` | posisi atas-bawah | posisi kiri-kanan |
| `crossAxisAlignment` | posisi kiri-kanan | posisi atas-bawah |

Sama seperti React Native: `justifyContent` = `mainAxisAlignment`, `alignItems` = `crossAxisAlignment`.

Di kartu, `Row` memakai `crossAxisAlignment: CrossAxisAlignment.start`, jadi icon sejajar dengan baris teks pertama. Dengan default `center`, icon turun ke tengah tinggi teks.

Nilai yang bisa dipakai:

- `mainAxisAlignment`: `start` (default), `center`, `end`, `spaceBetween`, `spaceAround`, `spaceEvenly`
- `crossAxisAlignment`: `center` (default), `start`, `end`, `stretch`

Gotcha: `mainAxisAlignment` tidak berpengaruh kalau tidak ada ruang sisa. `Column` dengan `mainAxisSize: MainAxisSize.min` setinggi isinya, jadi `center` tidak mengubah apa pun.

## Dari mana `textTheme` dan `colorScheme`?

Dari `theme:` di `MaterialApp`.

```dart
// main.dart
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B5D57)),
  ),
  home: const Homepage(),
)

// application_card.dart
final theme = Theme.of(context); // naik ke atas tree, ketemu ThemeData
final colorScheme = theme.colorScheme;
final textTheme = theme.textTheme;
```

Mirip `useContext(ThemeContext)` di React Native. `MaterialApp(theme: ...)` berperan sebagai provider-nya.

| Field | Isinya | Dari mana |
|---|---|---|
| `colorScheme` | `primary`, `surface`, `onSurfaceVariant`, dll. | Dibuat oleh `fromSeed` |
| `textTheme` | `titleMedium` (16), `bodyMedium` (14), `bodySmall` (12), dll. | Tidak diisi, jadi memakai default Material 3 |

## Apa yang dilakukan `ColorScheme.fromSeed`?

`ColorScheme` adalah class yang berisi sekitar 30 "peran" warna. Mirip type di TypeScript:

```ts
type ColorScheme = {
  primary: string;          // warna utama: tombol, icon
  onPrimary: string;        // teks di atas primary
  surface: string;          // latar kartu atau halaman
  onSurface: string;        // teks utama
  onSurfaceVariant: string; // teks samar
  error: string;
  // ...
};
```

`fromSeed` menerima satu warna (seed), lalu menghitung semua peran lain dengan rumus Material 3. Karena itu icon berwarna hijau (`colorScheme.primary`), walaupun `primary` tidak pernah ditulis.

`fromSeed` adalah **named constructor**: cara lain membuat object, mirip static method di TypeScript.

`.fromSeed(...)` (dengan titik di depan) adalah **dot shorthand** dari Dart 3.10. Artinya sama dengan `ColorScheme.fromSeed(...)`. Nama class boleh tidak ditulis karena tipe parameternya sudah pasti `ColorScheme`.

Satu peran bisa ditimpa, sisanya tetap dihitung otomatis:

```dart
ColorScheme.fromSeed(
  seedColor: const Color(0xFF0B5D57),
  surface: Colors.white,
)
```

## Bagaimana mengubah warna, ukuran, dan ketebalan teks dari `textTheme`?

Pakai `copyWith`:

```dart
Text(
  jobTitle,
  style: textTheme.titleMedium?.copyWith(
    color: colorScheme.primary,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  ),
)
```

- `TextStyle` immutable. `copyWith` membuat salinan baru: field yang ditulis diganti, sisanya tetap dari theme. Mirip `{ ...style, color: 'green' }` di TypeScript.
- `titleMedium` bertipe `TextStyle?`, jadi harus pakai `?.copyWith`.
- `fontWeight`: `w400` normal, `w500` medium, `w600` semi-bold, `w700` bold.

Kalau perubahannya untuk seluruh app, ubah `textTheme` di `ThemeData`, jangan di setiap widget.

## Kenapa `backgroundColor: colorScheme.surface` error di dalam `const Scaffold`?

`const` di Dart artinya semua nilai sudah diketahui saat **compile time**. `colorScheme` baru didapat saat app berjalan (`Theme.of(context)`), jadi muncul error "Invalid constant value".

```dart
final now = DateTime.now().toString(); // runtime
const a = 'Fadhli';                    // ✅
const b = now;                         // ❌ Invalid constant value
```

`const` di TypeScript sama dengan `final` di Dart. `const` di Dart lebih ketat.

Solusinya, hapus `const` dari `Scaffold`, lalu taruh `const` di bagian yang memang tetap:

```dart
final colorScheme = Theme.of(context).colorScheme;
return Scaffold(
  backgroundColor: colorScheme.surfaceContainerLow,
  body: const SafeArea(child: ...),
);
```

Kalau semua halaman memakai latar yang sama, lebih baik pakai `scaffoldBackgroundColor` di `ThemeData`.

## Kalau sudah `home: const Homepage()`, apakah `Scaffold` masih perlu `const`?

Masih perlu. `const Homepage()` hanya membuat object `Homepage` const. Isi `build()` tetap berjalan setiap kali dipanggil, misalnya saat HP diputar atau theme berubah. Tanpa `const`, `Scaffold(...)` dibuat ulang setiap kali. Dengan `const`, Flutter tahu bagian itu tidak berubah dan melewatinya.

## `const .all(0)` atau `EdgeInsets.zero`?

Sama saja. Keduanya const dan nilainya sama. `EdgeInsets.zero` adalah `static const`. Versi dot shorthand-nya `margin: .zero`. Ini hanya soal gaya.
