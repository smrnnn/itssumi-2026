<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class MenuMakanan extends Model
{
    protected $table = 'menu_makanan';

    protected $fillable = [
        'kategori_usia_id',
        'nama',
        'jenis_menu',
        'deskripsi',
        'cara_membuat',
        'foto_path',
        'tekstur',
        'durasi_menit',
        'waktu_makan',
        'usia_min_bulan',
        'usia_max_bulan',
        'porsi_gram',
        'sumber_gizi',
        'energi_kkal',
        'protein_g',
        'lemak_g',
        'karbohidrat_g',
        'serat_g',
        'aktif',
    ];

    protected function casts(): array
    {
        return [
            'aktif' => 'boolean',
            'terverifikasi' => 'boolean',
            'diverifikasi_pada' => 'datetime',
            'durasi_menit' => 'integer',
            'usia_min_bulan' => 'integer',
            'usia_max_bulan' => 'integer',
            'porsi_gram' => 'decimal:2',
            'energi_kkal' => 'decimal:2',
            'protein_g' => 'decimal:2',
            'lemak_g' => 'decimal:2',
            'karbohidrat_g' => 'decimal:2',
            'serat_g' => 'decimal:2',
        ];
    }

    public function kategoriUsia(): BelongsTo
    {
        return $this->belongsTo(
            KategoriUsia::class,
            'kategori_usia_id'
        );
    }

    public function bahanMenu(): HasMany
    {
        return $this->hasMany(
            BahanMenu::class,
            'menu_makanan_id'
        )->orderBy('urutan');
    }

    public function alergen(): BelongsToMany
    {
        return $this->belongsToMany(
            Alergen::class,
            'alergen_menu',
            'menu_makanan_id',
            'alergen_id'
        )->withTimestamps();
    }
}
