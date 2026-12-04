<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AlergenMenu extends Model
{
    protected $table = 'alergen_menu';

    protected $fillable = [
        'menu_makanan_id',
        'alergen_id',
    ];


    public function menuMakanan(): BelongsTo { return $this->belongsTo(MenuMakanan::class, 'menu_makanan_id'); }
    public function alergen(): BelongsTo { return $this->belongsTo(Alergen::class, 'alergen_id'); }

}
