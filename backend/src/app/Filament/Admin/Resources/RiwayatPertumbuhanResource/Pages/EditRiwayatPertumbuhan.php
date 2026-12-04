<?php

namespace App\Filament\Admin\Resources\RiwayatPertumbuhanResource\Pages;

use App\Filament\Admin\Resources\RiwayatPertumbuhanResource;
use Filament\Actions;
use Filament\Resources\Pages\EditRecord;

class EditRiwayatPertumbuhan extends EditRecord
{
    protected static string $resource = RiwayatPertumbuhanResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\DeleteAction::make(),
        ];
    }
}
