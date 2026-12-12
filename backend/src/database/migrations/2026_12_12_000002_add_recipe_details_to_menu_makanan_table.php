<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('menu_makanan', function (Blueprint $table) {
            $table->string('tekstur', 255)->nullable();
            $table->unsignedSmallInteger('durasi_menit')->nullable();
            $table->string('waktu_makan', 50)->nullable();
            $table->unsignedSmallInteger('usia_min_bulan')->nullable();
            $table->unsignedSmallInteger('usia_max_bulan')->nullable();
            $table->decimal('porsi_gram', 8, 2)->nullable();
            $table->string('sumber_gizi', 255)->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('menu_makanan', function (Blueprint $table) {
            $table->dropColumn([
                'tekstur',
                'durasi_menit',
                'waktu_makan',
                'usia_min_bulan',
                'usia_max_bulan',
                'porsi_gram',
                'sumber_gizi',
            ]);
        });
    }
};
