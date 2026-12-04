<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AlergenAnak extends Model
{
    protected $table = 'alergen_anak';

    protected $fillable = [
        'child_id',
        'alergen_id',
    ];


    public function child(): BelongsTo { return $this->belongsTo(Children::class, 'child_id'); }
    public function alergen(): BelongsTo { return $this->belongsTo(Alergen::class, 'alergen_id'); }

}
