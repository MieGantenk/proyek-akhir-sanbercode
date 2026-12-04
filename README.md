# GameRadar

GameRadar adalah aplikasi Flutter untuk menjelajahi katalog game free-to-play.
Aplikasi menggunakan GetX untuk navigasi dan pengelolaan state, serta Firebase
untuk autentikasi dan penyimpanan watchlist.

## Struktur Proyek

- `lib/app/core`: middleware autentikasi, jaringan, layanan, dan tema bersama.
- `lib/app/data`: model game, cache Hive, sumber data API/Firestore, dan
  repository.
- `lib/app/modules`: fitur login, register, home, detail, tersimpan, dan tema;
  setiap fitur memakai binding, controller, dan view GetX.
- `lib/app/routes`: pendaftaran rute dan middleware.
- `docs/wireframe`: dokumen wireframe aplikasi.

## Konfigurasi Firebase

Buat konfigurasi lokal untuk Android dan iOS dengan perintah:

```sh
flutterfire configure --platforms android,ios
```

File hasil konfigurasi berikut dikecualikan dari Git karena khusus untuk proyek
Firebase Anda:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

Di Firebase Console, aktifkan **Authentication → Sign-in method →
Email/Password** sebelum mencoba login atau registrasi. Konfigurasi Web belum
disertakan.

Buat database Cloud Firestore, lalu deploy aturan watchlist:

```sh
firebase deploy --only firestore:rules --project projek-akhir-sanbercode
```

Jika proyek Firebase sudah memiliki aturan untuk koleksi lain, gabungkan aturan
`users/{userId}/watchlist/{gameId}` dari `firestore.rules`; jangan menimpa
aturan yang sudah ada.

## Katalog Game dan Watchlist

Katalog FreeToGame dimuat melalui Dio. Chip kategori meminta filter dari API,
sedangkan kolom pencarian menyaring hasil saat pengguna mengetik. Game dan
catatan pribadi disimpan di watchlist Firestore pengguna yang sedang login.
Daftar tersimpan diperbarui secara real-time, dibatasi berdasarkan UID, dan
dapat dihapus dari halaman Tersimpan.

## Tema dan Ikon

Tombol tema pada halaman Home, Detail, dan Tersimpan mengganti tampilan terang
atau gelap. Pilihan disimpan di `shared_preferences`; instalasi baru memakai
tema gelap secara default.

Ikon launcher Android GameRadar berada di `assets/branding`. Setelah mengubah
desain ikon, buat ulang resource launcher dengan:

```sh
dart run flutter_launcher_icons
```

## Build APK Android

Buat APK rilis terpisah untuk setiap ABI:

```sh
flutter build apk --split-per-abi
```

APK arm64 tersedia di
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Konfigurasi Gradle
saat ini menggunakan debug signing untuk pengujian lokal. Sebelum publikasi ke
Play Store, atur release keystore pribadi.

## Cache Offline

Katalog Home disimpan secara lokal menggunakan Hive CE agar tetap tersedia
ketika perangkat offline. Jika cache kategori belum ada, aplikasi dapat
menggunakan cache katalog penuh. Adapter Hive untuk `Game` dibuat dengan:

```sh
dart run build_runner build
```
