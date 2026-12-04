<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('bahan_menu', function (Blueprint $table) {
            $table->id();
            $table->foreignId('menu_makanan_id')->constrained('menu_makanan')->cascadeOnDelete();
            $table->string('nama_bahan', 150);
            $table->decimal('jumlah', 9, 2)->nullable();
            $table->string('satuan', 30)->nullable();
            $table->unsignedSmallInteger('urutan')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('bahan_menu');
    }
};
