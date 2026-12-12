<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Alergen extends Model
{
    protected $table = 'alergen';

    protected $fillable = [
        'nama',
        'keterangan',
    ];


    public function children(): BelongsToMany { return $this->belongsToMany(Children::class, 'alergen_anak', 'alergen_id', 'child_id')->withTimestamps(); }
    public function menuMakanan(): BelongsToMany { return $this->belongsToMany(MenuMakanan::class, 'alergen_menu', 'alergen_id', 'menu_makanan_id')->withTimestamps(); }

}
