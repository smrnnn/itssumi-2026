<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Children extends Model
{
    protected $table = 'children';

    protected $fillable = [
        'user_id',
        'nama',
        'tanggal_lahir',
        'jenis_kelamin',
    ];

    protected function casts(): array { return ['tanggal_lahir' => 'date']; }


    public function user(): BelongsTo { return $this->belongsTo(User::class); }
    public function riwayatPertumbuhan(): HasMany { return $this->hasMany(RiwayatPertumbuhan::class, 'child_id'); }
    public function alergen(): BelongsToMany { return $this->belongsToMany(Alergen::class, 'alergen_anak', 'child_id', 'alergen_id')->withTimestamps(); }

}