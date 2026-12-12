<?php

namespace App\Filament\Admin\Resources\AlergenAnakResource\Pages;

use App\Filament\Admin\Resources\AlergenAnakResource;
use Filament\Resources\Pages\ListRecords;

class ListAlergenAnaks extends ListRecords
{
    protected static string $resource = AlergenAnakResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }

    public function getSubheading(): ?string
    {
        return 'Data pengguna dari aplikasi ItsSumi. Data hanya dapat dibaca.';
    }
}
