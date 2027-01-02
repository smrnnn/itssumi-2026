
# ItsSumi

**Aplikasi Rekomendasi Menu Gizi dan Pencatatan Pertumbuhan Anak**

ItsSumi merupakan aplikasi yang membantu orang tua dalam
memantau pertumbuhan anak, mengetahui Angka Kecukupan Gizi
(AKG), serta memperoleh rekomendasi menu makanan berdasarkan
usia dan informasi alergi anak.

Aplikasi dikembangkan dengan mengintegrasikan Flutter,
FastAPI, Laravel, dan MariaDB dalam satu sistem.

## Fitur Utama

### Mobile Application

- Registrasi dan login pengguna.
- Pengelolaan profil orang tua dan anak.
- Pencatatan berat badan dan tinggi badan.
- Grafik dan riwayat pertumbuhan anak.
- Informasi Angka Kecukupan Gizi (AKG).
- Katalog makanan utama dan makanan selingan.
- Rekomendasi menu berdasarkan usia dan alergi.
- Informasi bahan, cara memasak, dan kandungan gizi.

### Website Orang Tua

- Dashboard informasi anak.
- Pengelolaan profil dan informasi alergi.
- Pencatatan dan riwayat pertumbuhan.
- Katalog dan rekomendasi menu makanan.
- Sinkronisasi data dengan aplikasi mobile.

### Admin Panel

- Pengelolaan data pengguna.
- Pengelolaan data menu dan bahan makanan.
- Pengelolaan kategori usia dan alergen.
- Pengelolaan referensi gizi.
- Verifikasi dan publikasi menu makanan.

## Teknologi

| Teknologi | Kegunaan |
| --- | --- |
| Flutter & Dart | Mobile application |
| GetX | State management |
| FastAPI & Python | REST API |
| Laravel & PHP | Web application |
| Filament | Admin panel |
| MariaDB | Database |
| Docker Compose | Backend environment |
| Nginx | Web server |
| JWT | Mobile authentication |
| Git & GitHub | Version control |
| Figma | UI/UX design |

## Arsitektur Sistem

```mermaid
flowchart TD
    A[Flutter Mobile] -->|REST API + JWT| B[FastAPI]
    C[Website Orang Tua] --> D[Laravel]
    E[Filament Admin Panel] --> D
    B --> F[(MariaDB)]
    D --> F
```

Seluruh layanan backend dijalankan menggunakan Docker Compose
dan menggunakan database MariaDB yang terintegrasi.

## Struktur Project

```text
itssumi-2026/
├── backend/
│   ├── fastapi/
│   │   ├── app/
│   │   └── tests/
│   ├── src/
│   ├── scripts/
│   ├── docker-compose.yml
│   └── docker-compose.fastapi.yml
├── mobile/
│   ├── android/
│   ├── assets/
│   ├── lib/
│   ├── test/
│   ├── pubspec.yaml
│   └── README.md
├── PANDUAN_ITSSUMI_INTEGRASI.md
└── README.md
```

## Instalasi

### Clone Repository

```bash
git clone --branch integrasi/backend https://github.com/smrnnn/itssumi-2026.git
cd itssumi-2026
```

### Menjalankan Backend

Pastikan konfigurasi environment, database, dan dependensi
backend telah disiapkan.

```bash
cd backend
docker compose -f docker-compose.yml -f docker-compose.fastapi.yml up -d --wait
```

### Menjalankan Mobile

Gunakan emulator Android dengan backend lokal yang aktif.

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

## Akses Layanan Lokal

| Layanan | URL |
| --- | --- |
| Website Orang Tua | https://itssumi.test/web |
| Admin Panel | https://itssumi.test/admin |
| FastAPI | http://localhost:8000 |
| Swagger API | http://localhost:8000/docs |
| API Health | http://localhost:8000/health |
| Database Health | http://localhost:8000/health/db |

Alamat website memerlukan konfigurasi domain lokal dan
sertifikat HTTPS pada komputer pengembang.

## Pengujian Sistem

| Pengujian | Hasil Terakhir |
| --- | --- |
| Flutter Analyze | No issues found |
| Flutter Unit Test | 26 tests passed |
| FastAPI Regression | 135 pemeriksaan PASS |
| Integrasi Mobile dan Website | 22 pemeriksaan PASS |
| Koneksi Database | Berhasil |

Hasil tersebut merupakan hasil pengujian pada lingkungan
development, bukan sertifikasi kesiapan produksi.

## Keamanan

- Autentikasi mobile menggunakan JWT.
- Password disimpan menggunakan bcrypt.
- Pembatasan akses berdasarkan kepemilikan data.
- Pembatasan hak akses akun database.
- Port database dibatasi pada localhost.
- Konfigurasi rahasia menggunakan environment variable.
- Verifikasi menu sebelum publikasi.

## Referensi Data

- Peraturan Menteri Kesehatan RI Nomor 28 Tahun 2019
  tentang Angka Kecukupan Gizi.
- Standar antropometri anak dan referensi pertumbuhan WHO.
- Tabel Komposisi Pangan Indonesia (TKPI).
- Buku Resep Makanan Lokal Bayi, Balita dan Ibu Hamil,
  Kementerian Kesehatan RI, 2023.
- USDA FoodData Central.

Sebagian data resep masih dalam proses audit dan validasi.

## Status Pengembangan

- [x] Pengembangan aplikasi mobile
- [x] Pengembangan REST API
- [x] Pengembangan admin panel
- [x] Pengembangan website orang tua
- [x] Integrasi mobile dan backend
- [x] Integrasi website dan backend
- [x] Pengujian utama sistem
- [ ] Finalisasi validasi data gizi
- [ ] Finalisasi dokumentasi
- [ ] Deployment production
- [ ] Build APK release

## Dokumentasi

- [Panduan Integrasi dan Instalasi](PANDUAN_ITSSUMI_INTEGRASI.md)
- [Dokumentasi Mobile](mobile/README.md)
- [Dokumentasi Data](backend/src/database/data/README.md)
- [Panduan Referensi Menu](backend/scripts/menu-reference/)

## Disclaimer

ItsSumi dikembangkan sebagai aplikasi pendukung informasi
gizi dan pencatatan pertumbuhan anak usia 0–59 bulan,
dengan rekomendasi makanan untuk usia 6–59 bulan.

Aplikasi tidak menggantikan diagnosis, konsultasi dokter,
maupun pemeriksaan tenaga kesehatan. Rekomendasi makanan
bukan jaminan bebas alergen.

Validasi konten gizi dan kesiapan produksi masih diperlukan
sebelum aplikasi digunakan secara publik.

---

**ItsSumi — Pendamping Tumbuh Kembang Anak**
