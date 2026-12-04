<?php

namespace App\Filament\Admin\Resources\AlergenAnakResource\Pages;

use App\Filament\Admin\Resources\AlergenAnakResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditAlergenAnak extends EditRecord
{
    protected static string $resource = AlergenAnakResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\DeleteAction::make(),
        ];
    }
}
