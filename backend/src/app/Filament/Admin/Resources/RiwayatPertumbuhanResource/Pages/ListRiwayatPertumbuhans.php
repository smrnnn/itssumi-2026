<?php

namespace App\Filament\Admin\Resources\RiwayatPertumbuhanResource\Pages;

use App\Filament\Admin\Resources\RiwayatPertumbuhanResource;
use Filament\Resources\Pages\ListRecords;

class ListRiwayatPertumbuhans extends ListRecords
{
    protected static string $resource = RiwayatPertumbuhanResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }

    public function getSubheading(): ?string
    {
        return 'Data pengguna dari aplikasi ItsSumi. Data hanya dapat dibaca.';
    }
}
