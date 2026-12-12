<?php

namespace App\Filament\Admin\Resources\KategoriUsiaResource\Pages;

use App\Filament\Admin\Resources\KategoriUsiaResource;
use Filament\Resources\Pages\ListRecords;

class ListKategoriUsias extends ListRecords
{
    protected static string $resource = KategoriUsiaResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }

    public function getSubheading(): ?string
    {
        return 'Referensi kebutuhan gizi harian berdasarkan Permenkes Nomor 28 Tahun 2019. Data hanya dapat dibaca.';
    }
}
