<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RiwayatPertumbuhan extends Model
{
    protected $table = 'riwayat_pertumbuhan';

    protected $fillable = [
        'child_id',
        'tanggal_pengukuran',
        'berat_badan',
        'tinggi_badan',
        'posisi_pengukuran',
        'kondisi_anak',
        'catatan_bunda',
        'tempat_pengukuran',
    ];

    protected function casts(): array { return ['tanggal_pengukuran' => 'date', 'kondisi_anak' => 'array', 'berat_badan' => 'decimal:2', 'tinggi_badan' => 'decimal:2']; }


    public function child(): BelongsTo { return $this->belongsTo(Children::class, 'child_id'); }

}
