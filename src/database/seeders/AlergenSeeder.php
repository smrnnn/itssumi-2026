<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AlergenSeeder extends Seeder
{
    public function run(): void
    {
        // Ini hanya daftar contoh jenis alergen untuk dikelola admin,
        // BUKAN daftar lengkap atau klaim alergi dari suatu resep.
        $daftar = ['Susu sapi', 'Telur', 'Kacang tanah', 'Kedelai', 'Gandum', 'Ikan', 'Udang / kerang', 'Kacang pohon'];
        foreach ($daftar as $nama) {
            DB::table('alergen')->updateOrInsert(['nama' => $nama], [
                'keterangan' => null,
                'updated_at' => now(),
                'created_at' => now(),
            ]);
        }
    }
}
