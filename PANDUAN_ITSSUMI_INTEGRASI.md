
# ItsSumi — Panduan Integrasi, Instalasi, dan Pengujian

Repository: https://github.com/smrnnn/itssumi-2026

Branch: `integrasi/backend`

Pembaruan: 2 Januari 2027

## 1. Gambaran Umum

ItsSumi merupakan aplikasi rekomendasi menu gizi dan
pencatatan pertumbuhan anak yang terdiri dari tiga
komponen utama:

- Aplikasi mobile untuk orang tua.
- Website untuk orang tua.
- Admin panel untuk pengelolaan data.

Ketiga komponen menggunakan database MariaDB yang sama.

## 2. Arsitektur Sistem

```mermaid
flowchart TD
    A[Flutter Mobile] -->|REST API + JWT| B[FastAPI]
    C[Website Orang Tua] --> D[Laravel]
    E[Filament Admin Panel] --> D
    B --> F[(MariaDB)]
    D --> F
```

Laravel bertanggung jawab terhadap migration database
dan pengelolaan data melalui admin panel.

FastAPI menyediakan REST API untuk aplikasi mobile,
termasuk autentikasi, profil, pertumbuhan, AKG,
katalog makanan, dan rekomendasi menu.

## 3. Prasyarat

- Git
- Windows dan WSL
- Docker Desktop
- Python 3
- Flutter SDK
- Android Studio
- Android SDK
- Android Emulator
- Visual Studio Code

## 4. Clone Repository

```bash
git clone --branch integrasi/backend https://github.com/smrnnn/itssumi-2026.git
cd itssumi-2026
```

Pada lingkungan pengembang, backend dijalankan melalui
WSL dan Flutter dijalankan melalui Windows.

Keduanya menggunakan checkout repository yang berbeda
dengan branch integrasi yang sama.

## 5. Konfigurasi Environment

Sebelum menjalankan backend pada perangkat baru,
siapkan konfigurasi berikut:

| File | Fungsi |
| --- | --- |
| backend/.env | Konfigurasi Docker Compose |
| backend/src/.env | Konfigurasi Laravel |
| backend/fastapi/.env | Konfigurasi FastAPI |

Gunakan template environment yang tersedia sebagai
referensi konfigurasi.

Konfigurasi yang perlu disiapkan meliputi:

- Password root MariaDB.
- Database dan akun database aplikasi.
- Laravel APP_KEY.
- JWT secret key.
- Konfigurasi domain lokal.
- Sertifikat HTTPS lokal.
- Role dan permission pengguna.
- Data referensi usia, alergi, dan antropometri.

Password root MariaDB menggunakan variabel
MYSQL_ROOT_PASSWORD pada environment Docker Compose.

Jangan mengunggah file .env, password, token,
private key, atau backup database ke GitHub.

Instalasi dari lingkungan kosong masih memerlukan
verifikasi terhadap template, migration, seeder,
dependensi, dan hak akses database yang tersedia.

## 6. Menjalankan Backend

### WSL

Pada komputer pengembang:

```bash
cd /root/perkuliahan/itssumi-integrasi/backend
```

Pastikan Docker Desktop sudah aktif.

```bash
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml up -d --no-build --wait
```

Opsi --no-build digunakan jika image Docker
sudah tersedia.

Untuk membangun image yang diperlukan:

```bash
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml up -d --build --wait
```

### Pemeriksaan Container

```bash
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml ps
```

Layanan yang digunakan:

| Container | Fungsi |
| --- | --- |
| itssumi_db | MariaDB |
| itssumi_php | Laravel dan Filament |
| itssumi_nginx | Web server |
| itssumi_fastapi | REST API |

### Pemeriksaan Backend

```bash
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:8000/health/db
```

Pastikan API berjalan dan koneksi database berhasil.

## 7. Akses Layanan

| Layanan | Alamat Lokal |
| --- | --- |
| Website orang tua | https://itssumi.test/web |
| Admin panel | https://itssumi.test/admin |
| FastAPI | http://localhost:8000 |
| Swagger | http://localhost:8000/docs |
| OpenAPI | http://localhost:8000/openapi.json |

Domain itssumi.test memerlukan konfigurasi hosts
dan sertifikat HTTPS lokal.

## 8. Koneksi Database

Database menggunakan MariaDB dengan konfigurasi
port lokal sebagai berikut:

| Parameter | Nilai |
| --- | --- |
| Host lokal | 127.0.0.1 |
| Port lokal | 13306 |
| Port internal Docker | 3306 |
| Database | itssumi |

Aplikasi pengelola database seperti Navicat dapat
digunakan setelah koneksi host dan kredensial
dikonfigurasi dengan benar.

Akun database dibedakan berdasarkan kebutuhan:

- root: pemeliharaan database.
- itssumi_admin: operasional Laravel.
- itssumi_mobile: operasional FastAPI.

Gunakan akun pemeliharaan yang berwenang untuk
migration dan perubahan skema database.

## 9. Menjalankan Flutter

### Windows PowerShell

```powershell
cd C:\ItsSumi\mobile
flutter pub get
flutter devices
```

Pastikan emulator Android sudah aktif.

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Alamat 10.0.2.2 merupakan alamat khusus emulator
Android untuk mengakses host komputer pengembang.

Alamat tersebut tidak digunakan sebagai endpoint
production pada perangkat Android fisik.

## 10. Pengujian Backend

Jalankan melalui WSL dari folder backend.

### Pemeriksaan API

```bash
curl -fsS http://127.0.0.1:8000/health
curl -fsS http://127.0.0.1:8000/health/db
```

### Pengujian Regresi FastAPI

```bash
bash scripts/test-fastapi-auth.sh
```

Script menggunakan database pengujian sementara
untuk mengurangi risiko perubahan database utama.

### Pengujian Referensi Menu

```bash
python3 scripts/menu-reference/19_25/test_menu_final.py
```

Pengujian referensi menu merupakan pengujian dari
tahap sebelumnya. Periksa prasyarat dan kesesuaian
fixture dengan kondisi database terbaru.

## 11. Pengujian Flutter

Jalankan melalui PowerShell dari folder mobile.

```powershell
flutter analyze
flutter test
```

### Hasil Pengujian Terakhir

| Pengujian | Hasil |
| --- | --- |
| Flutter Analyze | No issues found |
| Flutter Unit Test | 26 tests passed |
| FastAPI Regression | 135 pemeriksaan PASS |
| Integrasi Mobile dan Website | 22 pemeriksaan PASS |

Hasil tersebut berasal dari pengujian development
yang telah dilakukan sebelumnya.

Pengujian instalasi bersih, smoke test akhir,
dan pengujian production masih perlu dilakukan.

## 12. Referensi Data Menu

Data referensi menu dikelola melalui folder:

```text
backend/scripts/menu-reference/
```

| Tahap | Script |
| --- | --- |
| 19.20 | import_menu_resmi.py |
| 19.21 | lengkapi_menu_resmi.py |
| 19.22 | import_menu_referensi.py |
| 19.23 | audit_menu.py |
| 19.24 | import_foto_resmi.py |
| 19.25 | test_menu_final.py |

Baca PANDUAN.md pada setiap folder sebelum
menjalankan script.

Jalankan script impor dalam mode pratinjau terlebih
dahulu sebelum menggunakan opsi --apply.

Jangan melakukan impor ulang pada database yang
sudah berisi data tanpa pemeriksaan dan backup.

### Sumber Referensi

- Permenkes RI Nomor 28 Tahun 2019.
- Referensi standar antropometri anak dan WHO.
- Tabel Komposisi Pangan Indonesia (TKPI).
- Buku Resep Makanan Lokal Bayi, Balita dan Ibu Hamil,
  Kementerian Kesehatan RI, 2023.
- USDA FoodData Central.

### Status Validasi Data

Finalisasi data gizi tahap 27 masih berlangsung.

Menu yang belum memenuhi persyaratan verifikasi
tidak boleh dipublikasikan.

Validasi mencakup:

- Kesesuaian usia dan tekstur.
- Komposisi bahan makanan.
- Informasi alergen.
- Kandungan gizi per porsi.
- Berat dan ukuran porsi.
- Sumber referensi.
- Kelayakan penggunaan foto.

Jangan mengaktifkan menu secara langsung melalui SQL
untuk melewati proses verifikasi admin.

Verifikasi aplikasi tidak menggantikan peninjauan
konten oleh tenaga yang kompeten di bidang gizi.

## 13. Keamanan Sistem

Pengamanan yang telah diterapkan pada development:

- Autentikasi mobile menggunakan JWT.
- Hash password menggunakan bcrypt.
- Validasi sesi pengguna.
- Pembatasan akses berdasarkan kepemilikan data.
- Pembatasan hak akses database.
- Port database dan FastAPI dibatasi pada localhost.
- Kredensial menggunakan environment variable.
- Secure dan HttpOnly session cookie Laravel.
- SameSite session cookie menggunakan Lax.

Konfirmasi login setelah perubahan session cookie
masih perlu dilakukan.

Sebelum production, lakukan pemeriksaan tambahan
terhadap keamanan server, konfigurasi HTTPS,
rate limiting, pengelolaan sesi, privasi pengguna,
backup, dan riwayat kredensial pada repository.

## 14. Build APK Debug

Pastikan backend aktif dan emulator tersedia.

```powershell
cd C:\ItsSumi\mobile
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Lokasi hasil build:

```text
mobile/build/app/outputs/flutter-apk/app-debug.apk
```

APK debug ditujukan untuk pengujian lokal.
APK tidak menyertakan server maupun database.

## 15. Build APK Release

Build release dilakukan setelah tersedia:

- Server production.
- Domain API dengan HTTPS yang valid.
- Konfigurasi keamanan production.
- Konfigurasi signing APK.
- Pengujian akhir aplikasi.
- Validasi konten gizi.
- Kebijakan privasi pengguna.

Endpoint production harus menggunakan domain API
yang benar-benar tersedia.

Jangan menggunakan alamat emulator untuk APK
yang akan didistribusikan kepada pengguna.

## 16. Sinkronisasi GitHub

Gunakan branch:

```text
integrasi/backend
```

Periksa perubahan lokal sebelum sinkronisasi.

```bash
git status -sb
git fetch origin
git rev-list --left-right --count HEAD...origin/integrasi/backend
```

Jika tidak ada commit lokal yang belum di-push
dan pembaruan dapat dilakukan secara fast-forward:

```bash
git pull --ff-only origin integrasi/backend
```

Masukkan hanya file yang diperlukan ketika commit.

Hindari force push dan jangan mengunggah file
konfigurasi rahasia maupun file sementara.

## 17. Menghentikan Aplikasi

Hentikan Flutter dengan Ctrl+C pada terminal.

Kemudian jalankan melalui WSL:

```bash
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml stop
```

Perintah stop tidak menghapus database.

Hindari perintah docker compose down -v,
migrate:fresh, atau reset database tanpa
backup dan persetujuan pengelola.

## 18. Status Kesiapan

| Komponen | Status |
| --- | --- |
| Flutter Mobile | Terintegrasi |
| FastAPI | Terintegrasi |
| Laravel dan Filament | Terintegrasi |
| Website Orang Tua | Terintegrasi |
| MariaDB | Terintegrasi |
| Pengujian Utama | Lulus pada development |
| Keamanan Development | Pemeriksaan akhir diperlukan |
| Validasi Data Gizi | Belum selesai |
| Deployment Production | Belum selesai |
| APK Release | Belum selesai |

## 19. Disclaimer

ItsSumi merupakan aplikasi pendukung informasi
gizi dan pencatatan pertumbuhan anak usia 0–59 bulan.

Rekomendasi makanan ditujukan untuk usia 6–59 bulan
sesuai informasi usia dan alergi yang tersedia.

Aplikasi tidak menggantikan diagnosis, konsultasi,
maupun pemeriksaan tenaga kesehatan.

Rekomendasi bukan jaminan bebas alergen.

---

ItsSumi — Pendamping Tumbuh Kembang Anak
