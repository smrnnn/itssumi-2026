# ItsSumi — Tahap 19.20: Impor katalog rujukan resep resmi (draft)

Paket ini berisi **57 referensi menu unik**: 24 calon menu utama dan 33 calon selingan. Dari jumlah tersebut, 30 mempunyai daftar bahan bertakaran dan ringkasan pengolahan parsial; 27 lainnya hanya contoh nama menu dari jadwal resmi, **bukan resep lengkap**. 22 referensi memiliki angka energi, protein dan lemak yang secara eksplisit dinyatakan per porsi pada sumber. Semua baris pasti tetap draft, bukan data yang sudah layak konsumsi/publikasi. Jumlah baris MariaDB dapat lebih besar karena rentang usia sumber yang melintasi kelompok usia database dipisah dengan nama berakhiran rentang masing-masing kategori.

## Daftar sumber (dokumen resmi)

- Kementerian Kesehatan RI, **Buku Resep MPASI**, 2023: [halaman pengantar](https://ayosehat.kemkes.go.id/media-download/buku-resep-makanan-lokal), [buku PDF](https://ayosehat.kemkes.go.id/download/dp/d8a32723535961f3f2a6e44f0f8ba915.pdf). Rincian halaman 11–15, 19–23, 27–31, 35–40. Banyak contoh dalam buku ini memiliki konteks makanan tambahan.
- Kementerian Kesehatan RI, **Buku Resep Makanan Lokal Balita dan Ibu Hamil**, 2022: [PDF resmi](https://kesprimkom.kemkes.go.id/assets/uploads/contents/others/Buku_Resep_Makanan_Lokal_Balita_dan_Ibu_Hamil.pdf). Kolom halaman dalam CSV adalah nomor tercetak; tautan `#page` adalah nomor halaman PDF. Daftar resep berasal dari bagian PMT balita, bukan bagian ibu hamil.
- Pemkab Trenggalek / situs Dinas Kesehatan dan PPKB, panduan **Dapur Cinta**: [PDF](https://dinkes-ppkb.trenggalekkab.go.id/unduh/unduhan/Q0uESwVrrStvUbTsZSnwv6k3LRH7bToyWRqNjRAp.pdf). Contoh selingan dari jadwal kelompok 6–8, 9–11 dan 12–24 bulan; untuk kelompok terakhir dibatasi sampai 23 bulan pada batch ini. Tidak semua menu dalam jadwal mempunyai rincian resep.
- Kemenkes RI, **Petunjuk teknis PMT berbahan pangan lokal, 2025**, [PDF resmi](https://kesprimkom.kemkes.go.id/assets/uploads/contents/others/2025Kepdirjenkesprimkom576.pdf), lampiran contoh siklus menu balita halaman tercetak 98. Menu contoh untuk usia lebih dari 12 bulan diindeks sejak 13 bulan hingga maksimal 59 bulan (batas aplikasi). Jenis selingan untuk entri ini merupakan usulan untuk ditinjau, bukan klasifikasi klinis resmi.

Sumber diambil melalui dokumen resmi, bukan angka buatan. Beberapa entri perlu pemeriksaan terhadap PDF karena hasil ekstraksi sumber mempunyai pengulangan bahan, satuan tidak jelas, atau angka yang tidak konsisten. Informasi yang tidak jelas ditahan, bukan diperkirakan. Bahan yang disalin adalah fakta takaran terpilih, bukan transkripsi lengkap buku; ringkasan pengolahan ditulis ulang. Foto asli tidak diambil. Nama adalah judul menu yang ditampilkan oleh sumber dengan penyesuaian ejaan singkat.

## Langkah 1: ekstrak di Windows (PowerShell)

```powershell
$zip = "$env:USERPROFILE\Downloads\ItsSumi_Tahap_19_20_Impor_Menu_Resmi.zip"
$dest = "$env:USERPROFILE\Downloads\ItsSumi_19_20"
Expand-Archive -LiteralPath $zip -DestinationPath $dest -Force
```

## Langkah 2: pratinjau di WSL, bukan PowerShell

Pastikan container ItsSumi dari project yang benar berjalan. Jalankan:

```bash
cd /root/perkuliahan/itssumi-integrasi/backend
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_20/import_menu_resmi.py
```

Tidak mengubah database. Memeriksa sintaks PHP, nama database, struktur tabel, kelompok umur, enum, nama alergen, dan daftar menu yang telah ada. Jika struktur berbeda, berhenti dan kirim hasil terminal. Jangan mengubah skema untuk mengakali pemeriksaan.

## Langkah 3: masukkan draft setelah pratinjau sesuai

```bash
python3 /mnt/c/Users/iis/Downloads/ItsSumi_19_20/import_menu_resmi.py --apply
```

Script mengulang pratinjau, membuat dump cadangan database di `~/itssumi-backups/` dengan izin file terbatas, menggunakan Laravel dalam container untuk memasukkan draft dalam satu transaksi, dan memastikan status publikasi menu lama tidak berubah. Backup berisi data sensitif; simpan lokal dan jangan push ke GitHub. Script tidak mengubah kode aplikasi, skema, trigger, atau user database. Tidak menghapus dan tidak menimpa menu lama. Menu dengan nama sama dan rentang usia bertumpang tindih dilewati; nama yang sudah diubah secara manual mungkin tidak dikenal sebagai duplikat. Jangan melakukan impor bersamaan dengan aktivitas admin lain.

## Langkah 4: cek di panel admin

Buka Laravel/Filament seperti biasa, lalu Menu Makanan. Seluruh menu yang diimpor berstatus nonaktif dan belum terverifikasi. Menu-menu baru **belum muncul pada Flutter**, karena FastAPI membatasi katalog pada menu aktif dan terverifikasi. Ini perilaku yang diharapkan.

## Langkah 5: tinjauan resep (wajib sebelum publikasi)

Gunakan `daftar_referensi_menu.csv` sebagai daftar kerja. Untuk setiap menu:

1. Buka PDF asli, cocokkan nama, usia, kategori dan jenis menu. Jangan memakai PMT untuk kebutuhan umum tanpa tinjauan tenaga gizi.
2. Lengkapi seluruh bahan, bumbu, pelengkap, hasil berat matang per porsi, waktu makan, dan metode pengolahan. Angka bahan pada menu yang berisi data adalah untuk satu resep sumber, bukan satu porsi anak. Kolom porsi dalam CSV menyatakan jumlah porsi dari sumber jika tersedia. Sesuaikan penyajian dan keamanan tekstur dengan keahlian tenaga kesehatan/gizi.
3. Periksa label kemasan, seluruh alergen termasuk bahan campuran dan kemungkinan kontaminasi silang. Relasi alergen yang terisi di database hanyalah identifikasi awal berdasarkan bahan yang eksplisit; relasi kosong **bukan** berarti bebas alergen. Delapan referensi alergen aplikasi juga tidak mencakup semua kemungkinan alergi.
4. Verifikasi gizi dengan data resmi dan satuan yang benar. Berat porsi, karbohidrat dan serat belum diisi; semua kolom tidak diketahui tetap NULL. Angka dari PMT bukan target asupan individual. Data per resep tidak dimasukkan sebagai data per porsi. Foto tetap NULL sampai foto sah tersedia.
5. Hanya setelah resep lengkap dan dinilai layak untuk cakupan aplikasi, lakukan tindakan verifikasi/publikasi yang sudah ada. Jangan mengaktifkan langsung lewat SQL atau melewati pemeriksaan. Tanda super_admin bukan pengganti kompetensi tenaga gizi.

## Pengujian yang tersedia dan keterbatasan

- Validasi struktur dan jumlah dataset dijalankan di lingkungan penyusunan.
- Python `py_compile` dan simulasi alur script telah diperiksa.
- PHP diperiksa dengan `php -l` di container pengguna saat setiap eksekusi. Integrasi dengan MariaDB pengguna **belum dijalankan dari lingkungan penyusunan**, sehingga pratinjau wajib.
- Tidak ada resep 0–5 bulan dalam dataset. Sumber Kemenkes memulai MPASI sejak usia 6 bulan. Kategori AKG 0–5 bulan tetap ada dan tidak diubah.
