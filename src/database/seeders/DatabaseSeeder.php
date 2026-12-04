<?php

namespace Database\Seeders;

use App\Models\User;
// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call([
            RoleSeeder::class,
            UserSeeder::class,
            ChildrenSeeder::class,
            AlergenSeeder::class,
            MenuMakananSeeder::class,
            BahanMenuSeeder::class,
            AlergenMenuSeeder::class,
            KategoriUsiaSeeder::class,
            AlergenAnakSeeder::class,
            AlergenMenuSeeder::class,
            RiwayatPertumbuhanSeeder::class,
            StandarAntropometriSeeder::class,
        ]);
    }
}
