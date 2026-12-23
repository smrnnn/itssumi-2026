# ItsSumi — Tahap 19.25: Pengujian akhir katalog, rekomendasi, dan foto

Tidak perlu publikasi resep untuk menjalankan tes ini. Empat foto USDA dari tahap 19.24 diperiksa pada mount FastAPI dengan pembacaan database utama saja. Katalog, rekomendasi, dan endpoint foto diuji menggunakan database sementara yang dibuat dan dibersihkan oleh skrip pengujian proyek yang sudah ada. Foto untuk pengujian HTTP adalah fixture PNG lokal sementara; foto resmi di database utama tidak dipakai sebagai menu terpublikasi.

## 1. Backend (WSL)

Pastikan Docker Desktop hidup dan container itssumi_fastapi serta itssumi_db sudah berjalan. Ekstrak ZIP ke Downloads/ItsSumi_19_25.

```bash
cd /root/perkuliahan/itssumi-integrasi/backend
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_25/test_menu_final.py
```

Wrapper memakai salinan sementara skrip tes dan test_auth.py, menjalankan unit test rekomendasi/foto dan menjalankan regresi API yang sudah ada tepat satu kali. File sumber proyek tidak ditimpa. Tidak ada perintah publikasi pada database utama. Jangan edit menu selama tes berlangsung agar snapshot dapat dibandingkan.

Jika berhenti karena struktur harness berbeda, kirim pesan STOP serta output `grep -n test_auth.py scripts/test-fastapi-auth.sh`. Jangan hapus pengamanan database.

## 2. Flutter (PowerShell)

```powershell
cd C:\ItsSumi\mobile
flutter test test/menu_item_test.dart test/recommendation_result_test.dart
flutter analyze
```

Target: semua unit test lulus, No issues found. Pengujian ini bukan pengujian UI pada emulator atau validasi klinis.

## 3. Hasil yang diharapkan

- Foto USDA empat entri dapat dibaca dari mount.
- Unit test rekomendasi dan foto lulus.
- Regresi API selesai tanpa kesalahan dan database pengujian dibersihkan.
- Foto tanpa JWT ditolak, draft tidak tersedia, fixture foto publik dapat diproses, file yang tidak tersedia menghasilkan 404.
- Skrining rekomendasi menahan kandidat saat ada keluhan kesehatan.
- Snapshot daftar menu, status publikasi dan path foto sama sebelum/sesudah.

82 resep draft tidak harus dipublikasikan dan tidak dianggap sudah terverifikasi ahli. Pengujian foto menggunakan pengalihan ke fixture sementara; penilaian foto dan resep asli sebagai menu aktif memerlukan peninjauan yang sah, kemudian smoke test nyata jika tersedia.
