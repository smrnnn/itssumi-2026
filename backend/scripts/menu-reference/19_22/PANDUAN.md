# ItsSumi 19.22 — Tambahan referensi resep USDA (DRAFT)
Paket ini menambah kandidat referensi untuk melengkapi data proyek, bukan menyediakan resep yang telah disetujui untuk anak tertentu. 74 resep lokal dan statusnya tidak diubah. Tidak ada perubahan skema, backend API, atau mobile.

## Isi
- 4 resep unik USDA Food and Nutrition Service / CACFP untuk anak 3–5 tahun: 2 usulan utama dan 2 usulan selingan. Dalam batasan proyek, masing-masing dipecah ke 36–47 dan 48–59 bulan, menjadi maksimum 8 baris. Tidak digunakan untuk usia lebih muda. Kategori basis data 4–6 tahun tetap dibatasi sampai 59 bulan.
- Nilai energi, protein, lemak, karbohidrat dan serat sesuai tabel gizi per porsi sumber; bukan per 100 g. Nol yang tercatat dalam tabel sumber berbeda dari data yang belum tersedia.
- Porsi gram dihitung dari berat hasil matang yang dilaporkan sumber dikalikan 28,349523125 gram/oz, dibagi 25 porsi. Berat ini merupakan rata-rata perkiraan hasil resep, bukan pengukuran langsung atau rekomendasi jumlah makan untuk anak.
- Bahan dan ringkasan langkah dalam bahasa Indonesia menggunakan batch sumber 25 porsi (makanan institusi); jangan menganggap takaran bahan satu porsi. Ringkasan bukan pengganti dokumen prosedur asli. Satuan sdt AS = sendok teh US; 1 fluid ounce US = 29,5735295625 ml. Bahan alternatif tidak otomatis disubsitusikan.
- Tautan resep dan natrium sumber disimpan di CSV; catatan peninjauan di deskripsi setiap draft. Kategori jenis menu, waktu makan, dan tekstur adalah usulan pemetaan proyek, bukan keputusan klinis.
- Alergen yang diketahui dicatat; master tidak mencakup semua alergen (misalnya mustard dan seledri). Label bahan kemasan, risiko kontaminasi silang, dan intoleransi lain belum ditinjau. Relasi kosong tidak berarti bebas alergen.
- Foto masih NULL. Jangan menggunakan foto dari sumber tanpa memeriksa hak pakai dan ketepatan gambar.
- Daftar 10 prioritas menu lokal di CSV adalah daftar kerja (bukan impor), dua per rentang usia 6–8, 9–11, 12–23, 24–47, 48–59 bulan. Berat matang, karbohidrat dan serat masih harus dilengkapi dengan dokumen atau pengukuran/perhitungan yang sah. Data asli tidak diperkirakan dengan rumus energi sisa.

## Instalasi
Ekstrak ZIP ke C:\Users\iis\Downloads\ItsSumi_19_22 di PowerShell:
```powershell
Expand-Archive -LiteralPath "$env:USERPROFILE\Downloads\ItsSumi_Tahap_19_22_Menu_Referensi_Lengkap.zip" -DestinationPath "$env:USERPROFILE\Downloads\ItsSumi_19_22" -Force
```

Pada terminal WSL backend, Docker aktif:
```bash
cd /root/perkuliahan/itssumi-integrasi/backend
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_22/import_menu_referensi.py
```
Ini pratinjau tanpa perubahan; jika cocok, jalankan:
```bash
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_22/import_menu_referensi.py --apply
```
Skrip melakukan pemeriksaan sintaks PHP di container, pemeriksaan database/skema/kategori, pratinjau, backup, dan satu transaksi insert. Nama yang sudah ada dan rentang usia bertumpang tindih dilewati. Tidak menimpa data lama dan tidak mengaktifkan/verifikasi menu. Bila backup/validasi gagal, hentikan.

## Target hasil pada database pengguna
Bila sebelumnya ada 74 menu draft dan belum ada nama baru yang sama, target: 8 baris baru, total 82. Kategori 6–11 bulan: 26; 1–3 tahun: 35; 4–6 tahun (dibatasi 48–59): 21. Semua 82 draft dan tidak aktif **jika tidak ada publikasi lain**. Pengulangan akan melewati delapan baris yang sudah ada.

Daftar lengkap bahan dan nilai sumber di draft_usda.json; referensi_usda.csv memuat URL, angka, basis porsi, dan catatan. prioritas_menu_lokal.csv tidak diimpor.

## Sebelum publikasi untuk pengguna nyata
Periksa resep asli, hitungan berat batch dan porsi aktual, natrium/gula, tekstur, alergi termasuk alergen di luar master, nilai gizi, dan kecocokan konteks Indonesia dengan tenaga gizi yang kompeten. Uji tampilan yang menjelaskan takaran untuk 25 porsi dengan gizi per porsi, bukan mencampur keduanya. Jangan terbitkan kandidat karena kolom numerik terisi saja atau sekadar untuk mengisi katalog. Aktifkan hanya setelah melalui mekanisme verifikasi yang sudah dibangun. Tidak ada pengubahan gate verifikasi.

## Cakupan pengujian
Dataset dan konsistensi konversi diperiksa secara lokal, Python dikompilasi, ZIP diperiksa. Laravel, MariaDB dan trigger di komputer pengguna belum dijalankan dari lingkungan pembuatan; pemeriksaan runtime dilakukan oleh skrip pada instalasi.
