<?php

namespace App\Filament\Admin\Resources\StandarAntropometriResource\Pages;

use App\Filament\Admin\Resources\StandarAntropometriResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListStandarAntropometris extends ListRecords
{
    protected static string $resource = StandarAntropometriResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
