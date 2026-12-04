<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class KategoriUsia extends Model
{
    protected $table = 'kategori_usia';

    protected $fillable = [
        'kode',
        'nama',
        'usia_min_bulan',
        'usia_max_bulan',
        'energi_kkal',
        'protein_g',
        'lemak_g',
        'karbohidrat_g',
        'serat_g',
        'air_ml',
        'sumber',
    ];


    public function menuMakanan(): HasMany { return $this->hasMany(MenuMakanan::class, 'kategori_usia_id'); }

}
