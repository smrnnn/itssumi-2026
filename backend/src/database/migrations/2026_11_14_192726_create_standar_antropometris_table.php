<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('standar_antropometri', function (Blueprint $table) {
            $table->id();
            $table->enum('jenis_kelamin', ['L', 'P']);
            $table->enum('indeks', ['BB_U', 'PB_U', 'TB_U', 'BB_PB', 'BB_TB', 'IMT_U']);
            $table->unsignedSmallInteger('usia_bulan')->nullable(); // untuk indeks menurut usia
            $table->decimal('ukuran_cm', 6, 1)->nullable(); // untuk indeks BB/PB atau BB/TB
            $table->decimal('sd_min_3', 9, 3);
            $table->decimal('sd_min_2', 9, 3);
            $table->decimal('sd_min_1', 9, 3);
            $table->decimal('median', 9, 3);
            $table->decimal('sd_plus_1', 9, 3);
            $table->decimal('sd_plus_2', 9, 3);
            $table->decimal('sd_plus_3', 9, 3);
            $table->string('sumber', 160)->default('Permenkes No. 2 Tahun 2020');
            $table->timestamps();
            $table->index(['jenis_kelamin', 'indeks', 'usia_bulan']);
            $table->index(['jenis_kelamin', 'indeks', 'ukuran_cm']);
            // Validasi unik (termasuk kolom nullable) dilakukan di importer, bukan hanya UNIQUE SQL.
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('standar_antropometri');
    }
};
