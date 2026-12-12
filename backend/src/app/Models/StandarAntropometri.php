<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class StandarAntropometri extends Model
{
    protected $table = 'standar_antropometri';

    protected $fillable = [
        'jenis_kelamin',
        'indeks',
        'usia_bulan',
        'ukuran_cm',
        'l',
        'm',
        's',
        'sd_min_3',
        'sd_min_2',
        'sd_min_1',
        'median',
        'sd_plus_1',
        'sd_plus_2',
        'sd_plus_3',
        'sumber',
    ];

    protected function casts(): array
    {
        return [
            'usia_bulan' => 'integer',
            'ukuran_cm' => 'decimal:1',
            'l' => 'decimal:8',
            'm' => 'decimal:8',
            's' => 'decimal:8',
            'sd_min_3' => 'decimal:3',
            'sd_min_2' => 'decimal:3',
            'sd_min_1' => 'decimal:3',
            'median' => 'decimal:3',
            'sd_plus_1' => 'decimal:3',
            'sd_plus_2' => 'decimal:3',
            'sd_plus_3' => 'decimal:3',
        ];
    }
}
