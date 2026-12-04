<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class KategoriUsiaSeeder extends Seeder
{
    public function run(): void
    {
        $now = now();
        $data = [
            ['kode' => '0_5_BULAN', 'nama' => '0–5 bulan', 'usia_min_bulan' => 0, 'usia_max_bulan' => 5, 'energi_kkal' => 550, 'protein_g' => 9, 'lemak_g' => 31, 'karbohidrat_g' => 59, 'serat_g' => 0, 'air_ml' => 700],
            ['kode' => '6_11_BULAN', 'nama' => '6–11 bulan', 'usia_min_bulan' => 6, 'usia_max_bulan' => 11, 'energi_kkal' => 800, 'protein_g' => 15, 'lemak_g' => 35, 'karbohidrat_g' => 105, 'serat_g' => 11, 'air_ml' => 900],
            ['kode' => '1_3_TAHUN', 'nama' => '1–3 tahun', 'usia_min_bulan' => 12, 'usia_max_bulan' => 47, 'energi_kkal' => 1350, 'protein_g' => 20, 'lemak_g' => 45, 'karbohidrat_g' => 215, 'serat_g' => 19, 'air_ml' => 1150],
            ['kode' => '4_6_TAHUN', 'nama' => '4–6 tahun', 'usia_min_bulan' => 48, 'usia_max_bulan' => 83, 'energi_kkal' => 1400, 'protein_g' => 25, 'lemak_g' => 50, 'karbohidrat_g' => 220, 'serat_g' => 20, 'air_ml' => 1450],
        ];

        foreach ($data as $item) {
            DB::table('kategori_usia')->updateOrInsert(['kode' => $item['kode']], array_merge($item, [
                'sumber' => 'Permenkes No. 28 Tahun 2019, Lampiran I',
                'updated_at' => $now,
                // created_at akan diset pada insert; updateOrInsert pada MariaDB mengizinkan kolom existing dibuat ulang
                'created_at' => $now,
            ]));
        }
    }
}
