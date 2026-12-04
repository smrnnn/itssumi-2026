<?php

namespace App\Filament\Admin\Resources\AlergenMenuResource\Pages;

use App\Filament\Admin\Resources\AlergenMenuResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListAlergenMenus extends ListRecords
{
    protected static string $resource = AlergenMenuResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
