# 0003: Null safety di Dart

*2026-12-03*

Semua error message di bawah sudah dicek dengan Dart 3.14.

## Apa bedanya null safety Dart dengan TypeScript?

Dart itu **sound**: variable bertipe `String` dijamin tidak pernah null, sampai runtime. TypeScript **unsound**: type-nya hilang setelah compile, dan bisa diakali dengan `as any`.

```ts
let name: string = "Budi";
name = null as any;              // lolos compile
console.log(name.toUpperCase()); // 💥 runtime error
```

```dart
String name = 'Budi';
name = null; // ❌ compile error
```

## Apa bedanya `String` dan `String?`?

`String` tidak boleh null. `String?` boleh null, dan default-nya null.

```dart
String? nickname;
print(nickname);        // null
print(nickname.length); // ❌ compile error: nickname bisa null

int age;
print(age);             // ❌ compile error: belum di-assign
```

## Apa saja null-aware operators?

```dart
String? findName() => null;

void main() {
  String? nickname = findName();
  print(nickname?.length);        // null, tidak crash
  print(nickname ?? 'Anonymous'); // Anonymous
  nickname ??= 'Budi';            // di-assign karena masih null
  print(nickname.length);         // 4, setelah ??= pasti tidak null

  List<String>? extra;
  print(['applied', ...?extra]);  // [applied]
}
```

Kalau `a` null, `a?.b.c` langsung menghasilkan null. Sisa chain tidak dijalankan (short-circuit).

## Apa yang terjadi kalau `!` dipakai pada null?

Throw `TypeError` tepat di baris itu: `Null check operator used on a null value`. Di TS, `!` tidak punya runtime check.

```dart
String? name = findName();    // null
print(name!.length);          // 💥 runtime error
print(name?.length ?? 0);     // cara aman
```

## Apa itu type promotion?

Setelah null check, compiler menganggap variable itu non-nullable. Mirip narrowing di TS.

```dart
String? name = findName();
if (name == null) return;
print(name.toUpperCase()); // ✅ name sudah jadi String
```

## Kenapa public field tidak di-promote?

Public field bisa di-override jadi getter, sehingga value-nya bisa berbeda setiap kali dibaca. Solusinya: copy ke local variable.

```dart
class User {
  String? name;
}

void main() {
  final user = User();
  if (user.name != null) {
    print(user.name.toUpperCase()); // ❌ 'name' refers to a public property so it couldn't be promoted
  }

  final name = user.name;
  if (name != null) print(name.toUpperCase()); // ✅
}
```

Field yang private dan `final` umumnya bisa di-promote sejak Dart 3.2.

## Kapan pakai `late`, dan apa risikonya?

1. **Diisi nanti**, misalnya di method setelah object dibuat.
2. **Lazy initialization**: initializer baru jalan saat pertama kali dibaca, dan hanya sekali.

```dart
String loadName() {
  print('loadName dipanggil');
  return 'Budi';
}

void main() {
  late String name = loadName();
  print('sebelum'); // sebelum
  print(name);      // loadName dipanggil, lalu Budi
  print(name);      // Budi
}
```

Risikonya: kalau dibaca sebelum di-assign, throw `LateInitializationError`. `late final` juga throw kalau di-assign dua kali. Top-level variable dan `static` field sudah lazy by default.

## Kapan named parameter butuh `required`?

Named parameter itu opsional by default. Pilih salah satu: `required`, default value, atau nullable.

```dart
void greet({required String name, String greeting = 'Hi', String? note}) {
  print('$greeting, $name');
}

greet(name: 'Budi'); // Hi, Budi
greet();             // ❌ compile error: name wajib diisi
```

## Kenapa muncul `Target of URI doesn't exist`?

File yang di-import tidak ada. `package:null_safety/x.dart` artinya `lib/x.dart`. Bagian `null_safety` diambil dari `name` di `pubspec.yaml`, **bukan** dari nama folder.

`dart run` tanpa argumen mencari `bin/<name>.dart`. Kalau nama file lain, tulis path-nya: `dart run bin/main.dart`.
