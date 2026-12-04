<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('riwayat_pertumbuhan', function (Blueprint $table) {
            $table->id();
            $table->foreignId('child_id')->constrained('children')->cascadeOnDelete();
            $table->date('tanggal_pengukuran');
            $table->decimal('berat_badan', 6, 2); // kilogram
            $table->decimal('tinggi_badan', 6, 2); // sentimeter; panjang/tinggi diukur sesuai usia
            $table->enum('posisi_pengukuran', ['terlentang', 'berdiri'])->nullable();
            $table->json('kondisi_anak')->nullable();
            $table->text('catatan_bunda')->nullable();
            $table->string('tempat_pengukuran', 150)->nullable();
            $table->timestamps();
            $table->index(['child_id', 'tanggal_pengukuran']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('riwayat_pertumbuhan');
    }
};
