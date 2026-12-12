<?php

namespace App\Filament\Admin\Resources\ChildrenResource\Pages;

use App\Filament\Admin\Resources\ChildrenResource;
use Filament\Resources\Pages\ListRecords;

class ListChildrens extends ListRecords
{
    protected static string $resource = ChildrenResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }

    public function getSubheading(): ?string
    {
        return 'Data pengguna dari aplikasi ItsSumi. Data hanya dapat dibaca.';
    }
}
