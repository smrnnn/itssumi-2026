<?php

namespace App\Filament\Admin\Resources\StandarAntropometriResource\Pages;

use App\Filament\Admin\Resources\StandarAntropometriResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditStandarAntropometri extends EditRecord
{
    protected static string $resource = StandarAntropometriResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\DeleteAction::make(),
        ];
    }
}
