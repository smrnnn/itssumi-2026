# ItsSumi — Tahap 19.21: Pelengkapan draft menu

Paket pembaruan terhadap 74 draft hasil tahap 19.20, bukan seeder baru.
Tidak mengubah kode backend/mobile, skema, akun, data anak, status aktif/verifikasi, atau menghapus data. 
Pembaruan hanya terhadap baris yang tepat sama dengan hasil tahap sebelumnya; edit manual dilewati. Pratinjau tanpa tulis, backup sebelum --apply, transaksi dan verifikasi nilai akhir. Jangan melakukan edit menu secara bersamaan selama impor.

## Hasil maksimum (jika 74 draft masih sesuai kondisi awal)
- 23 baris menu berubah, total tetap 74.
- 20 label waktu makan dari jadwal Dapur Cinta (contoh jadwal sumber; bukan anjuran wajib). Jika pilihan form Filament menggunakan label berbeda, samakan saat peninjauan.
- 2 ringkasan metode dan bahan: Labu Jeruk Lumat, Puding Roti Tawar.
- 3 baris dengan energi/protein/lemak per porsi: Nasi Tim Ikan Telur Sayuran; Nasi Sup Tabas Udang Sayur pada dua rentang usia.
- 27 baris bahan tambahan, 2 relasi alergen pendahuluan (telur dan dugaan gandum pada roti tawar).
- Estimasi setelah update: 32 menu tanpa metode; 41 tanpa energi/protein/lemak. Seluruh berat porsi matang, karbohidrat, serat, foto tetap tidak diisi. Nilai gizi sumber bukan hasil pengukuran independen dan belum diverifikasi ahli.
- Tidak ada menu yang dipublikasikan. Jangan menggunakan draft untuk pemberian makan atau verifikasi massal.

## Sumber
1. Ayo Sehat Kemenkes: https://ayosehat.kemkes.go.id/1000-hari-pertama-kehidupan/bayi — judul Nasi Tim Ikan Telur Sayuran dan Nasi Sup Tabas Udang Sayur. Versi HTML mencantumkan masing-masing 3 porsi serta nilai per porsi. Angka protein Bubur Sup Daging Kacang Merah pada versi HTML tidak konsisten dengan energinya; tidak disalin.
2. Dinkes/PPKB Trenggalek — Dapur Cinta. PDF halaman 24, 32, 40 memuat jadwal; halaman 28 dan 33 memuat dua resep. https://dinkes-ppkb.trenggalekkab.go.id/unduh/unduhan/Q0uESwVrrStvUbTsZSnwv6k3LRH7bToyWRqNjRAp.pdf
   - Pada puding, satuan rumah tangga santan bertentangan dengan kolom gram; takaran tabel dicatat sebagai draft. Periksa gula tambahan, kesesuaian usia, dan label roti. Pada bubur salju, bahan dan cara pengolahan tidak konsisten; tidak dilengkapi otomatis.
   - Basis nilai gizi tidak jelas; satuan serat sumber juga perlu dipastikan. Jangan menganggap angka total sebagai per porsi.
3. Audit CSV memuat sumber awal dan tambahan untuk seluruh baris, bukan hasil inspeksi database langsung. Nilai kosong berarti data belum tersedia, bukan nol. Kandidat varian Martabak Tahu Telur pada modul PAUD hanya bahan peninjauan, tidak dicampurkan ke resep lain.
4. Sumber PMT perlu peninjauan untuk penggunaan umum; tidak menjadi aturan klinis.

## PowerShell (Windows)
Unduh ZIP ke Downloads. Ekstrak:
```powershell
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\ItsSumi_Tahap_19_21_Pelengkapan_Menu.zip" -DestinationPath "$env:USERPROFILE\Downloads\ItsSumi_19_21" -Force
```

## WSL (backend Docker sudah aktif)
```bash
cd /root/perkuliahan/itssumi-integrasi/backend
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_21/lengkapi_menu_resmi.py
```
Periksa ringkasannya. Bila cocok:
```bash
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_21/lengkapi_menu_resmi.py --apply
```
Jika STOP, jangan ulangi dulu; kirim hasil terminal. Bila diulang setelah berhasil, script seharusnya melaporkan SUDAH untuk baris tadi. Tidak perlu build Docker lagi; file backend tidak berubah. PHP lint dijalankan oleh wrapper di PHP container. Integrasi MariaDB tidak dapat dijalankan di lingkungan pembuat paket; hasil nyata perlu konfirmasi dari terminal pengguna.

## Langkah berikut
Prioritaskan katalog kecil yang lengkap dan dapat ditinjau daripada menerbitkan 74 menu yang tidak lengkap. Untuk kelengkapan, diperlukan sumber yang jelas mengenai hasil matang per porsi, semua komponen gizi, bumbu, komposisi bahan dan merek/alergen, serta kesesuaian usia. Tidak boleh memakai berat total bahan mentah sebagai porsi matang. Foto diproses setelah resep cocok dengan gambar dan izin penggunaan jelas. 
