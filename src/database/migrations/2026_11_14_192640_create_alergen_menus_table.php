<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('alergen_menu', function (Blueprint $table) {
            $table->id();
            $table->foreignId('menu_makanan_id')->constrained('menu_makanan')->cascadeOnDelete();
            $table->foreignId('alergen_id')->constrained('alergen')->cascadeOnDelete();
            $table->timestamps();
            $table->unique(['menu_makanan_id', 'alergen_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('alergen_menu');
    }
};
