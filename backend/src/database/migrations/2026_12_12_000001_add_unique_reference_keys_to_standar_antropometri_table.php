<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement("
            ALTER TABLE standar_antropometri
            ADD UNIQUE INDEX antropometri_usia_unique
                (jenis_kelamin, indeks, usia_bulan),
            ADD UNIQUE INDEX antropometri_ukuran_unique
                (jenis_kelamin, indeks, ukuran_cm),
            ADD CONSTRAINT antropometri_dimensi_check
            CHECK (
                (
                    indeks IN ('BB_U', 'PB_U', 'TB_U', 'IMT_U')
                    AND usia_bulan IS NOT NULL
                    AND ukuran_cm IS NULL
                )
                OR
                (
                    indeks IN ('BB_PB', 'BB_TB')
                    AND ukuran_cm IS NOT NULL
                    AND usia_bulan IS NULL
                )
            )
        ");
    }

    public function down(): void
    {
        DB::statement("
            ALTER TABLE standar_antropometri
            DROP CONSTRAINT antropometri_dimensi_check,
            DROP INDEX antropometri_usia_unique,
            DROP INDEX antropometri_ukuran_unique
        ");
    }
};
