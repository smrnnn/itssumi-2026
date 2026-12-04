<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BahanMenu extends Model
{
    protected $table = 'bahan_menu';

    protected $fillable = [
        'menu_makanan_id',
        'nama_bahan',
        'jumlah',
        'satuan',
        'urutan',
    ];


    public function menuMakanan(): BelongsTo { return $this->belongsTo(MenuMakanan::class, 'menu_makanan_id'); }

}
