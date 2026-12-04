<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('kategori_usia', function (Blueprint $table) {
            $table->id();
            $table->string('kode', 25)->unique();
            $table->string('nama', 80);
            $table->unsignedSmallInteger('usia_min_bulan');
            $table->unsignedSmallInteger('usia_max_bulan');
            $table->unsignedSmallInteger('energi_kkal');
            $table->decimal('protein_g', 7, 2);
            $table->decimal('lemak_g', 7, 2);
            $table->decimal('karbohidrat_g', 7, 2);
            $table->decimal('serat_g', 7, 2);
            $table->unsignedSmallInteger('air_ml');
            $table->string('sumber', 160)->default('Permenkes No. 28 Tahun 2019, Lampiran I');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kategori_usia');
    }
};
