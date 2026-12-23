# ItsSumi Tahap 19.24 — Foto resmi untuk draft menu

Tahap ini menghubungkan dua foto resmi Team Nutrition USDA dengan empat draft yang dibuat pada Tahap 19.22. Foto bukan hasil generatif dan bukan foto acak. Kedua foto mempunyai metadata public domain pada halaman sumber:
- Arroz Con Pollo, 20211103-FNS-UNC-0010 (USDA/FNS): https://commons.wikimedia.org/wiki/File:Child_Care_Recipes_(Team_Nutiriton)_(20211103-FNS-UNC-0010).jpg
- Mini Egg Salad Sandwiches, half sandwich, usia sumber 3–5 tahun, 20211231-FNS-UNC-0021 (USDA/FNS): https://www.flickr.com/photos/usdagov/51917047577/in/album-72157720123421098

Sumber akan dicatat juga di deskripsi tiap menu. Foto asli hanya sebagai ilustrasi resep sumber; bukan penetapan porsi individu atau bukti keamanan resep. Dua kelompok usia setiap resep memakai foto yang sama. Hoppin' John, panekuk pir, dan semua resep lokal belum diisi foto dalam paket ini karena kepastian pencocokan sumber foto dan hak guna belum selesai.

## 1. Ekstrak di PowerShell
```powershell
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\ItsSumi_Tahap_19_24_Foto_Menu_Resmi.zip" -DestinationPath "$env:USERPROFILE\Downloads\ItsSumi_19_24" -Force
```

## 2. Jalankan di WSL backend
Pastikan Docker sudah aktif. Jalankan:
```bash
cd /root/perkuliahan/itssumi-integrasi/backend
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_24/import_foto_resmi.py --apply
```
Skrip hanya mengunduh gambar dari URL HTTPS manifest yang diizinkan, menerapkan batas dua MB, memeriksa foto, mencocokkan nama + usia + sumber resep, membuat backup, menyimpan dua file foto ke storage Laravel, dan menautkannya dengan draft. Kredit dan URL ditambahkan ke deskripsi. File lama tidak ditimpa. Tidak mengubah nilai gizi, bahan, alergen, status terverifikasi atau publikasi.

Target: 4 draft terisi foto jika saat ini belum ada. Pengulangan melewati menu yang telah memiliki foto. Jika proses DB gagal, transaction DB dibatalkan. File yang sudah ditulis sebelum kegagalan mungkin masih ada (nama berbasis hash, dapat digunakan ulang); tidak menghapus foto lama.

Mode tanpa --apply hanya pratinjau dan tidak mengunduh foto.

## 3. Alternatif jika unduhan dari WSL gagal
Jangan memaksa verifikasi TLS atau mengganti foto dari pencarian yang tidak sesuai. Buka langsung halaman sumber di atas, unduh versi JPG 500–1280 px, pastikan file kurang dari 2 MB, dan simpan ke folder ekstraksi dengan nama:
- usda_arroz.jpg
- usda_sandwich.jpg

Pastikan isinya persis foto resmi yang sesuai (foto lokal tidak dapat dipastikan asal-usulnya hanya melalui pemeriksaan JPEG).
Kemudian jalankan:
```bash
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_24/import_foto_resmi.py --local-dir /mnt/c/Users/iis/Downloads/ItsSumi_19_24 --apply
```
Jika kredensial atau jaringan gagal, tidak ada alasan untuk mengubah status menu.

## 4. Langkah setelah impor
Lihat foto di Filament pada dua nama resep yang ditargetkan; foto tidak otomatis muncul di aplikasi mobile selama menu masih draft. Pengisian foto ini tidak mengesahkan bahan, ukuran porsi, alergi, atau nilai gizi. Sesudah peninjauan oleh tenaga gizi yang kompeten, gunakan tombol verifikasi dan publikasi yang sudah dibangun. Jangan langsung menerbitkan hanya karena foto dan kolom nutrisi tersedia. Data lokal yang kosong tetap kosong sampai bukti valid tersedia.

## Pengujian
Delapan pengujian Python berbasis fixture memeriksa manifest, domain, batas ukuran/signature, file lokal, pratinjau dan kegagalan unduhan. Sintaks PHP, validasi dimensi JPEG, jaringan unduhan asli, dan database akan diperiksa saat dijalankan di Docker pengguna. Lingkungan penyusunan tidak dapat mengunduh file dari host foto (pembatasan jaringan); gambar fisik tidak terdapat di ZIP.
