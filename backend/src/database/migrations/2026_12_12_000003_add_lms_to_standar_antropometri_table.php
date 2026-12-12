<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('standar_antropometri', function (Blueprint $table) {
            $table->decimal('l', 12, 8)->nullable();
            $table->decimal('m', 12, 8)->nullable();
            $table->decimal('s', 12, 8)->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('standar_antropometri', function (Blueprint $table) {
            $table->dropColumn(['l', 'm', 's']);
        });
    }
};
