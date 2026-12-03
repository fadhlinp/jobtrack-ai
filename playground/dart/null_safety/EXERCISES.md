# Exercises: null safety

Materi: [`docs/learning/0003-dart-null-safety.md`](../../../docs/learning/0003-dart-null-safety.md)

Aturan:
- Satu file per exercise di `lib/`, test-nya di `test/`.
- Tanpa `!` (kecuali Exercise 5) dan tanpa `dynamic`.
- Hapus `calculate()`, test-nya, dan pemakaiannya di `bin/main.dart`.
- Selesai kalau `dart analyze` bersih dan `dart test` hijau.

## 1. `displayName` (selesai)

```dart
String displayName(String? fullName, String? nickname)
```

- `nickname` ada isinya → `nickname`
- Kalau tidak, `fullName` ada isinya → `fullName`
- Selain itu → `'Anonymous'`
- Minimal 4 test, termasuk `nickname = ''`
- Pikirkan: kenapa `nickname ?? fullName ?? 'Anonymous'` belum cukup?

## 2. `salaryLabel` (selesai)

```dart
String salaryLabel({required String currency, int? min, int? max})
```

| min | max | output (currency `IDR`) |
|---|---|---|
| 10000000 | 15000000 | `IDR 10000000-15000000` |
| 10000000 | null | `IDR >= 10000000` |
| null | 15000000 | `IDR <= 15000000` |
| null | null | `Salary not specified` |

## 3. `JobApplication` (selesai)

```dart
class JobApplication {
  JobApplication({required this.company, this.interviewDate});

  final String company;
  String? interviewDate; // sengaja public dan tidak final

  String interviewSummary() {
    // TODO
  }
}
```

- `interviewDate` null → `'Acme: no interview scheduled'`
- `interviewDate` `'2026-12-10'` → `'Acme: interview on 2026-12-10'`
- Amati promotion: tulis `if (interviewDate != null) print(interviewDate.length);`, lihat error-nya, lalu hapus.
- Copy field ke local variable sebelum null check.
- Test juga saat `interviewDate` di-set setelah object dibuat.

## 4. `ApplicationReport` (selesai)

```dart
class ApplicationReport {
  int buildCount = 0;
  late final String startedAt;
  late final String summary = _buildSummary();

  String _buildSummary() {
    // TODO: tambah buildCount, return 'Report ready'
  }

  void start(String time) {
    // TODO: assign startedAt
  }
}
```

- Sebelum `summary` dibaca → `buildCount` 0
- `summary` dibaca 2x → `buildCount` 1
- Setelah `start('09:00')` → `startedAt` `'09:00'`
- Baca `startedAt` sebelum `start()` → throw (`throwsA(isA<Error>())`)
- `start()` 2x → throw. Kenapa?

## 5. `!` dan `...?` (selesai)

```dart
int unsafeLength(String? s); // pakai s!
int safeLength(String? s);   // null → 0, tanpa !
List<String> withDefaultTags(List<String>? extra); // pakai ...?
```

- `unsafeLength(null)` → throw `TypeError`
- `safeLength(null)` → `0`
- `withDefaultTags(null)` → `['applied']`
- `withDefaultTags(['remote'])` → `['applied', 'remote']`
