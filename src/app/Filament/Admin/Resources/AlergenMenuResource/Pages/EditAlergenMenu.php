<?php

namespace App\Filament\Admin\Resources\AlergenMenuResource\Pages;

use App\Filament\Admin\Resources\AlergenMenuResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditAlergenMenu extends EditRecord
{
    protected static string $resource = AlergenMenuResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\DeleteAction::make(),
        ];
    }
}
