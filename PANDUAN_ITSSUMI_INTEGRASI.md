# ItsSumi — Panduan integrasi, demo lokal, dan pengujian

**Branch integrasi:** `integrasi/backend`  
**Repository:** https://github.com/smrnnn/itssumi-2026  
**Status terakhir yang dikonfirmasi:** backend dan Flutter sudah digabung pada commit `4e32cf8`; regresi backend tahap 19.25 lulus. Script referensi tahap 19.20–19.25 disiapkan untuk disimpan pada tahap 19.27. Pastikan commit tersebut sudah di-push sebelum mengikuti perintah impor dari repository. Panduan ini menggunakan lingkungan proyek yang sudah disiapkan; konfigurasi dari mesin kosong dan rilis publik belum diuji.

## 1. Tujuan dan batasan

ItsSumi merupakan aplikasi pencatatan pertumbuhan serta penyaringan kandidat menu makanan berdasarkan informasi usia, alergi, dan kelengkapan resep. Orang tua menggunakan aplikasi Android, sementara admin mengelola data referensi dan resep melalui panel web.

Ruang lingkup pencatatan anak dan penilaian gizi adalah usia 0–59 bulan. Katalog makanan pendamping memiliki batas usia dan tekstur yang diterapkan oleh server. Aplikasi tidak menggantikan diagnosis, pemeriksaan tenaga kesehatan, atau terapi. Rekomendasi mempertimbangkan informasi yang tersedia dan bukan jaminan bebas alergen. Hasil penilaian berbasis referensi bulanan merupakan estimasi; edema belum dicakup.

## 2. Arsitektur dan teknologi

```text
Flutter / Android
       |
   HTTP(S) + JWT
       |
    FastAPI --------> MariaDB
                         ^
                         |
               Laravel + Filament
                 (panel admin)

Docker Compose: menjalankan layanan backend.
Foto menu: penyimpanan Laravel, mount baca-saja di FastAPI.
```

- **Flutter / Dart:** tampilan dan interaksi orang tua.
- **FastAPI / Python:** REST API mobile, autentikasi, validasi, kontrol akses, perhitungan usia/AKG, estimasi antropometri, katalog dan rekomendasi.
- **Laravel / PHP / Filament:** panel admin, pengelolaan resep dan referensi, migration database, alur verifikasi dan publikasi.
- **MariaDB:** data akun, sesi, anak, alergi, pertumbuhan, kategori usia, resep, bahan, dan standar antropometri.
- **Docker Compose, Git, GitHub:** pengelolaan lingkungan runtime dan versi source code.
- **JWT, bcrypt, secure storage:** sesi mobile, penyimpanan hash kata sandi, dan penyimpanan token pada perangkat.

## 3. Struktur repository

```text
itssumi-2026/
  backend/
    docker-compose.yml
    docker-compose.fastapi.yml
    fastapi/app/
    fastapi/tests/
    scripts/
      menu-reference/      # tahap 19.27
    src/                   # Laravel + Filament
  mobile/
    lib/
    test/
    android/
    pubspec.yaml
```

## 4. Lingkungan yang sudah disiapkan (komputer pengembang)

Prasyarat: Docker Desktop aktif, WSL, Git, Python 3, Flutter SDK/Android SDK, dan emulator Android. Pada perangkat pengembang, backend di WSL dan mobile di Windows adalah dua checkout repository yang berbeda dari branch yang sama.

### WSL — mulai backend

```bash
cd /root/perkuliahan/itssumi-integrasi/backend
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml up -d --wait
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml ps
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:8000/health/db
```

Target: health mengembalikan status ok; health database berhasil. Setelah perubahan source FastAPI yang memerlukan rebuild, jalankan:

```bash
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml up -d --build --no-deps --wait fastapi
```

Swagger/OpenAPI tersedia pada http://localhost:8000/docs jika diaktifkan oleh konfigurasi server; spesifikasi tersedia pada /openapi.json sesuai pengujian sebelumnya. Periksa port web admin dari output Compose `ps`. Jangan memublikasikan port database atau panel admin tanpa pengamanan.

### Windows PowerShell — jalankan Flutter pada emulator

```powershell
cd C:\ItsSumi\mobile
git fetch origin
git merge --ff-only origin/integrasi/backend
flutter pub get
Invoke-RestMethod -Uri "http://localhost:8000/health"
flutter devices
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Pilih emulator Android jika ada lebih dari satu perangkat. `10.0.2.2` digunakan emulator Android untuk mengakses host. Pada kode ApiClient yang diperiksa, HTTP hanya diizinkan dalam mode debug untuk alamat tersebut dan port 8000. Jangan menonaktifkan aturan HTTPS demi menjalankan aplikasi di ponsel fisik.

### Perangkat baru (prasyarat konfigurasi)

Clone repository pada komputer anggota yang memiliki akses:

```bash
git clone --branch integrasi/backend https://github.com/smrnnn/itssumi-2026.git
cd itssumi-2026/backend
ls -la
ls -la fastapi
ls -la src
```

Sebelum menjalankan layanan pada mesin baru, siapkan konfigurasi lokal dari template dan petunjuk repository, volume MariaDB, Laravel APP_KEY, kredensial DB, secret JWT, migration, data referensi usia/alergi/antropometri, role dan permission, akun admin, serta grants minimum user database FastAPI sesuai setup pengembang. Secret harus dibuat masing-masing lingkungan; jangan menggunakan backup database pengguna atau menyimpan password di Git. Rincian bootstrap lingkungan kosong dan grants perlu diverifikasi dari template/migration repository; panduan ini tidak mengasumsikan nama variabel, default password, atau seeder yang belum diperiksa.

Jalankan import referensi resep hanya setelah skema dan referensi database tersedia. Akun pengujian atau admin khusus tiap mesin harus dibuat melalui mekanisme resmi proyek; tidak ada kredensial default dalam panduan ini.

## 5. Referensi menu dan foto

Dari folder `backend`, setelah script tahap 19.27 tersedia:

| Urutan | Script | Keterangan |
| --- | --- | --- |
| 19.20 | `scripts/menu-reference/19_20/import_menu_resmi.py` | 74 baris draft rujukan |
| 19.21 | `scripts/menu-reference/19_21/lengkapi_menu_resmi.py` | Pelengkapan data sebagian |
| 19.22 | `scripts/menu-reference/19_22/import_menu_referensi.py` | 8 baris draft tambahan dari 4 referensi USDA |
| 19.23 | `scripts/menu-reference/19_23/audit_menu.py` | Audit baca-saja |
| 19.24 | `scripts/menu-reference/19_24/import_foto_resmi.py` | Foto referensi untuk 4 entri |

Pada lingkungan baru yang sesuai, jalankan setiap script dalam urutan di atas tanpa opsi terlebih dahulu (pratinjau). Setelah memeriksa hasilnya dan mendapat persetujuan pengelola DB lokal, gunakan `--apply` untuk script impor 19.20, 19.21, 19.22, dan 19.24. Audit 19.23 tidak memerlukan `--apply`. Jangan mengimpor ulang database pengembang yang sudah berisi data jika tidak diperlukan. Periksa panduan per tahap dan referensi sumber (CSV/JSON) yang disertakan.

Dilarang menyetel status aktif/terverifikasi melalui SQL untuk sekadar membuat katalog berisi data. Admin harus meninjau kelengkapan resep, sumber informasi, kesesuaian usia/tekstur, bahan dan alergen, data gizi per porsi, dan memastikan verifikasi oleh pihak kompeten sebelum publikasi.

**Snapshot hasil 19.25 pada mesin pengembang:** 82 menu draft, 0 aktif, 0 terverifikasi; empat entri memiliki foto yang dapat dibaca FastAPI. Katalog kosong tanpa menu aktif adalah perilaku yang sesuai. Foto referensi bukan bukti keamanan atau kelayakan klinis resep. Data foto dari sumber rujukan dapat diunduh ulang melalui script; gunakan atribusi yang tercantum dalam JSON. Backup dump yang dihasilkan oleh script mengandung data sensitif dan tidak boleh dipush.

## 6. Pengujian

WSL (backend yang sudah berjalan):

```bash
python3 scripts/menu-reference/19_25/test_menu_final.py
```

Script memeriksa empat foto di database utama secara baca-saja, menjalankan 12 unit test rekomendasi dan 7 unit test foto, kemudian regresi API pada database sementara. Script tambahan memakai foto fixture untuk menguji endpoint serta memastikan daftar menu/status/path foto database utama tidak berubah. Backend tahap 19.25 telah menunjukkan hasil lulus.

PowerShell (mobile):

```powershell
flutter analyze
flutter test test/menu_item_test.dart test/recommendation_result_test.dart
```

Target: `No issues found!` dan `All tests passed!`. Lakukan smoke test emulator setelah commit akhir: login akun uji, tampilkan data anak, tambah pengukuran, lihat AKG dan hasil estimasi, buka katalog, cek kondisi rekomendasi tanpa kandidat. Pengujian tampilan katalog berisi resep terverifikasi dan foto resmi melalui aplikasi masih perlu dilakukan jika menu benar-benar telah dinilai dan dipublikasikan.

## 7. Build APK demo lokal

Jalankan di PowerShell pada folder `mobile`, setelah backend sehat dan pengujian Flutter lulus:

```powershell
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000
Get-Item build\app\outputs\flutter-apk\app-debug.apk
```

File: `mobile/build/app/outputs/flutter-apk/app-debug.apk`.

APK debug ini untuk demo pada emulator di perangkat pengembang. Tidak menyertakan server maupun MariaDB. Backend harus tetap berjalan, dan alamat emulator tidak dapat digunakan sebagai alamat server untuk ponsel fisik melalui internet. Build ini belum dinyatakan sukses sampai perintah selesai pada mesin pengembang.

Untuk rilis nyata, siapkan endpoint HTTPS yang dapat dijangkau perangkat, sertifikat valid, pengamanan server/database dan akses admin, izin/konfigurasi release, penandatanganan APK dengan keystore yang dikelola secara aman, tinjauan keamanan dan privasi, serta peninjauan konten gizi. Setelah domain sebenarnya tersedia, gunakan `--dart-define=API_BASE_URL=https://<domain-api-yang-sebenarnya>` saat build release. Jangan menggunakan URL contoh sebagai domain nyata atau mengunggah keystore/token/kunci rahasia.

## 8. Matikan layanan setelah demo

Di terminal Flutter tekan Ctrl+C jika `flutter run` masih berjalan; kemudian di WSL:

```bash
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml stop
```

Stop tidak menghapus container/volume. Hindari `docker compose down -v` karena dapat menghapus volume database.

## 9. Status kesiapan

- Backend: regresi autentikasi, profil, anak/alergi, pertumbuhan, AKG, indeks antropometri, menu, rekomendasi, foto, dan pembatasan akses lulus pada pengujian tahap 19.25.
- Integrasi Git: kode backend dan Flutter telah digabung pada branch integrasi.
- Flutter: unit test menu/rekomendasi sebelumnya lulus secara terpisah; pengujian ulang sesudah sinkronisasi akhir dan build perlu dikonfirmasi.
- Rilis publik: belum tersedia domain HTTPS/server produksi, hasil uji instalasi bersih, atau validasi klinis menyeluruh; APK release dan deployment tidak diklaim selesai.
