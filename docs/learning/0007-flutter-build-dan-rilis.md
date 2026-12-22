# Build dan rilis app Flutter (Android dan iOS)

Pertanyaan yang muncul saat membahas cara membawa app dari `flutter run` ke HP user.

## Build

**Apa beda `flutter run` dan `flutter build`?**
`flutter run` menjalankan app di emulator atau HP untuk development: ada hot reload, dan defaultnya mode debug (lambat, banyak pengecekan). `flutter build` membuat file app versi release (cepat, kecil), siap dibagikan atau diupload ke store.

**Bagaimana build Android?**
- **APK, untuk dicoba atau dibagikan langsung:** `flutter build apk --release`. Hasilnya di `build/app/outputs/flutter-apk/app-release.apk`. Kirim ke HP lalu install, atau pakai `flutter install` kalau HP tersambung kabel.
- **APK lebih kecil, satu per jenis prosesor:** `flutter build apk --release --split-per-abi`. Hampir semua HP sekarang memakai file `arm64-v8a`.
- **AAB, untuk Play Store:** `flutter build appbundle --release`. Play Store meminta format AAB, lalu Google membuat APK yang pas untuk setiap jenis HP.

**Apa itu signing di Android?**
Setiap app Android harus "ditandatangani" dengan sebuah kunci (*keystore*). Project baru memakai kunci debug. Itu cukup untuk APK yang dicoba sendiri, tapi ditolak oleh Play Store.

Untuk Play Store, buat kunci sendiri (`keytool`), lalu atur di `android/app/build.gradle.kts` lewat file `key.properties`. Keystore dan `key.properties` itu **rahasia**: jangan di-commit, dan jangan sampai hilang. Tanpa kunci yang sama, update app di Play Store tidak bisa lagi ditandatangani.

**Bagaimana build iOS?**
Wajib di Mac dengan Xcode.

| Tujuan | Cara | Akun Apple berbayar? |
|---|---|---|
| Simulator | `flutter run` | tidak |
| iPhone sendiri | sambungkan iPhone, lalu `flutter run --release`. Sekali saja, pilih **Team** di Xcode (Runner → Signing & Capabilities). | tidak, cukup Apple ID gratis. Tapi app berhenti jalan setelah 7 hari. |
| TestFlight / App Store | `flutter build ipa --release`, lalu upload dengan app Transporter atau Xcode | ya, $99 per tahun |

**Berapa biaya upload ke store?**
- **Google Play:** $25, sekali bayar.
- **Apple Developer Program:** $99 per tahun. Ini satu-satunya cara membagikan app iOS ke orang lain.
- **APK langsung dan iPhone sendiri:** gratis.

**Bagaimana mengatur nomor versi?**
Di `pubspec.yaml`: `version: 1.0.0+1`.
- `1.0.0` adalah versi yang dilihat user.
- `+1` adalah nomor build. Nomor ini **wajib naik** setiap kali upload ke store.

Bisa juga diatur saat build: `flutter build appbundle --build-name=1.0.1 --build-number=2`.

**Kenapa app bisa jalan di debug, tapi tidak bisa akses internet di release Android?**
Izin `INTERNET` di project ini hanya ada di `android/app/src/debug/AndroidManifest.xml`. Flutter butuh izin itu saat debug untuk hot reload. Build release memakai `android/app/src/main/AndroidManifest.xml`, yang belum punya izin itu. Tambahkan baris ini di manifest `main` sebelum app memanggil API:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```
iOS tidak butuh izin seperti ini.

## Konfigurasi per environment (dev / prod)

**Bagaimana app tahu alamat API production?**
Lewat `--dart-define`, yang mengirim nilai saat build:
```
flutter build appbundle --dart-define=API_BASE_URL=https://api.contoh.com/v1
```
Di kode, nilainya dibaca dengan `const apiBaseUrl = String.fromEnvironment('API_BASE_URL');`. Nilai ini dikunci ke dalam app saat build. App yang sudah ter-install tidak membaca file apa pun saat berjalan.

**Perlu file `.env`?**
Tidak wajib. Kalau tidak mau mengetik panjang, taruh nilainya di file JSON lalu pakai `--dart-define-from-file`:
```
env/dev.json   {"API_BASE_URL": "http://localhost:8080/v1"}
env/prod.json  {"API_BASE_URL": "https://api.contoh.com/v1"}

flutter run --dart-define-from-file=env/dev.json
flutter build appbundle --dart-define-from-file=env/prod.json
```
Opsi yang sama bisa dimasukkan ke `launch.json` di VS Code (bagian `"args"`), supaya cukup menekan F5.

**Apa beda `.env` di backend dan konfigurasi di mobile?**

| | `.env` di Go API | `env/*.json` di mobile |
|---|---|---|
| Isinya | rahasia: password DB, secret JWT, API key LLM | alamat API, nama environment |
| Di-commit ke git? | jangan | boleh, karena tidak rahasia |
| Dibaca kapan | saat server berjalan | saat app di-build |

**Aturan penting:** apa pun yang ada di dalam app mobile **bukan rahasia**, karena file app bisa dibongkar oleh siapa saja. API key untuk fitur AI harus tetap di Go API. App memanggil Go API, lalu Go API yang memanggil LLM.

Package `flutter_dotenv` membaca `.env` saat app berjalan, tapi file itu ikut dimasukkan ke dalam app, jadi tetap tidak rahasia.

**Apa risikonya kalau ada nilai default?**
Kalau kode memakai data fake saat `API_BASE_URL` kosong, build production yang lupa diberi `--dart-define` akan diam-diam menampilkan data fake, tanpa error apa pun. Pengamannya: di build release (`kReleaseMode`), app langsung berhenti dengan pesan error kalau nilainya kosong.
