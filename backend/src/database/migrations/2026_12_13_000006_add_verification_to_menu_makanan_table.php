<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('menu_makanan', function (Blueprint $table) {

            $table->boolean('terverifikasi')
                ->default(false);

            $table->timestamp('diverifikasi_pada')
                ->nullable();

            $table->foreignId('diverifikasi_oleh')
                ->nullable()
                ->constrained('users')
                ->nullOnDelete();

            $table->text('catatan_verifikasi')
                ->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('menu_makanan', function (Blueprint $table) {

            $table->dropConstrainedForeignId('diverifikasi_oleh');

            $table->dropColumn([
                'terverifikasi',
                'diverifikasi_pada',
                'catatan_verifikasi',
            ]);
        });
    }
};
