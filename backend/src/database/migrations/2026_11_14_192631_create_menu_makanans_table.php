<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('menu_makanan', function (Blueprint $table) {
            $table->id();
            $table->foreignId('kategori_usia_id')->constrained('kategori_usia')->restrictOnDelete();
            $table->string('nama', 180);
            $table->enum('jenis_menu', ['utama', 'selingan']);
            $table->text('deskripsi')->nullable();
            $table->longText('cara_membuat')->nullable();
            $table->string('foto_path')->nullable();
            $table->decimal('energi_kkal', 8, 2)->nullable();
            $table->decimal('protein_g', 8, 2)->nullable();
            $table->decimal('lemak_g', 8, 2)->nullable();
            $table->decimal('karbohidrat_g', 8, 2)->nullable();
            $table->decimal('serat_g', 8, 2)->nullable();
            $table->boolean('aktif')->default(false); // aktifkan setelah data resep/gizi diverifikasi
            $table->timestamps();
            $table->index(['kategori_usia_id', 'jenis_menu', 'aktif']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('menu_makanan');
    }
};
