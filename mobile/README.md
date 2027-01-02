
# ItsSumi Mobile

Aplikasi mobile rekomendasi menu gizi dan pencatatan
pertumbuhan anak berbasis Flutter yang terintegrasi
dengan FastAPI dan MariaDB.

## Fitur Aplikasi

- Registrasi dan login.
- Pengelolaan profil orang tua.
- Pengelolaan profil anak dan informasi alergi.
- Dashboard informasi anak.
- Pencatatan berat badan dan tinggi badan.
- Grafik dan riwayat pertumbuhan.
- Informasi Angka Kecukupan Gizi (AKG).
- Katalog makanan utama dan makanan selingan.
- Rekomendasi menu berdasarkan usia dan alergi.
- Detail resep, bahan, cara memasak, dan kandungan gizi.
- Sinkronisasi data dengan website orang tua.

## Teknologi

- Flutter
- Dart
- GetX
- FastAPI
- REST API
- JWT Authentication
- Flutter Secure Storage
- MariaDB

## Struktur Project

```text
mobile/
├── android/
├── assets/
├── lib/
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Prasyarat

- Flutter SDK
- Dart SDK
- Android Studio dan Android SDK
- Android Emulator
- Git
- Backend ItsSumi yang sudah dikonfigurasi dan aktif

## Menjalankan Aplikasi

Pastikan layanan backend sudah berjalan.

```bash
flutter pub get
flutter devices
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Alamat 10.0.2.2 digunakan oleh emulator Android untuk
mengakses backend lokal pada komputer pengembang.

## Pengujian

```bash
flutter analyze
flutter test
```

Hasil pengujian terakhir pada tahap 28:

- Flutter Analyze: No issues found.
- Flutter Test: 26 tests passed.

## Build APK Debug

```bash
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Lokasi hasil build:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

APK debug ditujukan untuk pengujian lokal pada emulator.
Backend harus tetap berjalan agar aplikasi dapat digunakan.

## Build APK Release

Build release dilakukan setelah server production dan
endpoint HTTPS tersedia, konfigurasi signing disiapkan,
serta pengujian keamanan dan validasi konten selesai.

## Integrasi Sistem

Aplikasi mobile menggunakan FastAPI sebagai REST API.
Data disimpan dalam MariaDB yang juga digunakan oleh
website orang tua dan admin panel Laravel.

Autentikasi menggunakan JWT dengan validasi sesi
dan pembatasan akses berdasarkan kepemilikan data.

## Status Pengembangan

- [x] Implementasi UI/UX
- [x] Autentikasi pengguna
- [x] Integrasi REST API
- [x] Integrasi database
- [x] Sinkronisasi dengan website
- [x] Pengujian utama aplikasi
- [ ] Finalisasi validasi data gizi
- [ ] Deployment production
- [ ] Build APK release

## Dokumentasi

- [ItsSumi Project](../README.md)
- [Panduan Integrasi](../PANDUAN_ITSSUMI_INTEGRASI.md)
- [Flutter Documentation](https://docs.flutter.dev/)

## Disclaimer

ItsSumi merupakan aplikasi pendukung informasi gizi
dan pencatatan pertumbuhan anak, bukan pengganti
diagnosis atau konsultasi tenaga kesehatan.

---

ItsSumi — Pendamping Tumbuh Kembang Anak
