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
        'sd_min_3',
        'sd_min_2',
        'sd_min_1',
        'median',
        'sd_plus_1',
        'sd_plus_2',
        'sd_plus_3',
        'sumber',
    ];


}
