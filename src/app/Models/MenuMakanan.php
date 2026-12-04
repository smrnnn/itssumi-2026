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
        'energi_kkal',
        'protein_g',
        'lemak_g',
        'karbohidrat_g',
        'serat_g',
        'aktif',
    ];

    protected function casts(): array { return ['aktif' => 'boolean']; }


    public function kategoriUsia(): BelongsTo { return $this->belongsTo(KategoriUsia::class, 'kategori_usia_id'); }
    public function bahanMenu(): HasMany { return $this->hasMany(BahanMenu::class, 'menu_makanan_id')->orderBy('urutan'); }
    public function alergen(): BelongsToMany { return $this->belongsToMany(Alergen::class, 'alergen_menu', 'menu_makanan_id', 'alergen_id')->withTimestamps(); }

}
