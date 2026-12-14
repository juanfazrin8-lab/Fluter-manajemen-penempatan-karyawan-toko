# AturToko — Aplikasi Manajemen Penempatan Karyawan Toko

Aplikasi Flutter lengkap untuk mengelola data karyawan, data toko/cabang, serta penempatan karyawan pada toko menggunakan REST API **MockAPI**.

## Konfigurasi Endpoint
Base URL dikonfigurasi pada `lib/config/api_config.dart`:
```dart
static const String baseUrl = 'https://6b1166a41d9340df4e96d47c.mockapi.io';
```

## Struktur Lengkap Folder Project
- `android/` — Konfigurasi build & manifest Android (termasuk izin `INTERNET`)
- `ios/` — Konfigurasi build & Info.plist iOS
- `web/` — Konfigurasi index.html & manifest.json Web
- `lib/` — Seluruh source code aplikasi Flutter (`config`, `models`, `services`, `screens`, `widgets`, `main.dart`)
- `test/` — Widget test aplikasi

## Cara Menjalankan
1. Ekstrak folder `atur_toko` dari file ZIP.
2. Buka terminal di dalam folder `atur_toko`.
3. Jalankan `flutter pub get`.
4. (Opsional jika ingin regenerasi platform tertentu) jalankan `flutter create .`
5. Jalankan `flutter run`.
