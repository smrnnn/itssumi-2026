# ItsSumi Tahap 19.23 — Audit dan pelengkapan batch

Tidak menambah resep. Tidak mengubah source code aplikasi, database schema, trigger, atau mekanisme publikasi. Tahap ini mengaudit semua menu yang benar-benar ada pada database dan menyiapkan formulir pengisian massal untuk sepuluh draft lokal prioritas (utama dan selingan untuk setiap rentang usia proyek).

## 1. Jalankan audit (aman, hanya baca)
Ekstrak ZIP di PowerShell Windows:
```powershell
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\ItsSumi_Tahap_19_23_Audit_Final_Menu.zip" -DestinationPath "$env:USERPROFILE\Downloads\ItsSumi_19_23" -Force
```
Pada WSL, dengan container ItsSumi aktif:
```bash
cd /root/perkuliahan/itssumi-integrasi/backend
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_23/audit_menu.py
```
PHP diperiksa dengan php -l di container. Skrip memeriksa database tujuan itssumi dan mengeksekusi SELECT dengan transaksi read-only. File laporan disimpan di subfolder ItsSumi_Audit_19_23_* yang ditampilkan di terminal, di dalam folder ekstraksi.

Berdasarkan hasil impor sebelumnya, total yang diharapkan adalah 82 jika tidak ada perubahan lain. Jangan menyimpulkan jumlah resep terverifikasi dari kelengkapan angka saja.

## 2. File laporan
- ringkasan.json: jumlah kategori, status, foto, dan kekurangan per kolom.
- audit_semua_menu.csv: data publik resep, kekurangan teknis, sumber asli, metode, alergen tercatat.
- prioritas_10_menu.csv: subset sepuluh menu yang diidentifikasi berdasarkan nama dan rentang usia, dari daftar prioritas tahap sebelumnya.
- bahan_semua_menu.csv: bahan dan takaran yang tercatat.
- formulir_pelengkapan.csv: draft prioritas yang masih memiliki kolom gizi NULL. Kolom lama_* hanya referensi, kolom isi_* untuk tambahan. Identitas dan snapshot tidak boleh diubah.

CSV menggunakan UTF-8 BOM dan pemisah titik koma. Jangan membagikan database dump atau konfigurasi rahasia. Laporan ini hanya berisi data resep, bukan pengguna, anak, atau kredensial.

## 3. Pengisian nanti, setelah tersedia bukti
Audit teknis hanya meniru pemeriksaan data dasar MenuVerificationService yang diberikan sebelumnya, ditambah pemeriksaan serat <= karbohidrat dan keberadaan file foto. Bukan validasi klinis, keamanan resep, kelengkapan alergen, hak pakai foto, atau jaminan hasil publikasi.
- Jangan menebak berat matang dari berat mentah, atau menghitung karbohidrat dengan sisa energi. Nol hanya jika sumber yang sesuai memang menyatakan nol.
- Gunakan nilai dari sumber yang sama/resep yang benar-benar identik, dalam basis porsi yang sama. Bila tidak ada berat sajian, tinjau pengukuran hasil matang dan jumlah porsi bersama tenaga gizi. Jika sumber lain dipakai, catat perhitungan, versi bahan/takaran dan bukti hubungan dengan resep. Jangan isikan nilai resep lain.
- Lengkapi hanya kolom isi_* yang memang kosong. Masukkan sumber lengkap (judul, halaman/URL atau identitas dokumentasi pengukuran/perhitungan) di bukti_sumber serta basis satuan/porsi di basis_porsi. Isian ditinjau oleh tenaga gizi yang kompeten sebelum memberi tanda DATA_DITINJAU di konfirmasi. Tanda ini bukan tanda verifikasi resmi aplikasi.
- Simpan CSV pemisah titik koma. Jika Excel mengubah format, ekspor CSV UTF-8 dengan pemisah titik koma. Angka menerima titik/koma desimal dengan maksimal 2 angka di belakang desimal.
- Kolom foto, waktu makan, bahan, dan metode tidak diubah oleh pengisi batch ini; lengkapi melalui proses terpisah.

Setelah bukti diperoleh, gunakan --review PATH_CSV untuk pratinjau (tanpa perubahan). Contoh:
```bash
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_23/audit_menu.py --review "/mnt/c/Users/iis/Downloads/ItsSumi_19_23/NAMA_FOLDER_AUDIT/formulir_pelengkapan.csv"
```
Tambahkan --apply hanya setelah meninjau pratinjau dan memastikan data benar. Backup dibuat otomatis, lalu transaksi mengisi hanya kolom gizi yang NULL di draft bersih. Hash snapshot mencegah isian lama diterapkan pada resep yang telah berubah, dan impor kedua atas snapshot lama ditolak. Tidak ada pengisian massal aktif/terverifikasi. Data sumber awal dipertahankan dan keterangan pengisian ditambahkan ke deskripsi. Jika salah satu baris gagal, transaksi pengisian seluruh batch dibatalkan. Tidak ada query untuk mengubah data anak atau user.

## 4. Yang perlu dilakukan sekarang
Cukup jalankan audit langkah 1, kirimkan hasil terminal atau file ringkasan.json. Tidak perlu menjalankan --review atau --apply dulu. Tidak perlu rebuild container maupun flutter analyze, karena aplikasi tidak berubah.

## Uji paket
9 pengujian Python berbasis fixture lulus (ekspor, pembacaan CSV, validasi input, pencegahan formula CSV, dan routing CLI mode read-only). Lingkungan pembuatan tidak memiliki PHP/Laravel, Docker dan database pengguna; sintaks PHP serta query diuji saat skrip dijalankan di container pengguna. Tidak ada klaim kelengkapan data klinis atau bahwa draft telah dipublikasikan.
