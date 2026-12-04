<?php

namespace App\Filament\Admin\Resources\BahanMenuResource\Pages;

use App\Filament\Admin\Resources\BahanMenuResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListBahanMenus extends ListRecords
{
    protected static string $resource = BahanMenuResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
