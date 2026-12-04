<?php

namespace App\Filament\Admin\Resources\RiwayatPertumbuhanResource\Pages;

use App\Filament\Admin\Resources\RiwayatPertumbuhanResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListRiwayatPertumbuhans extends ListRecords
{
    protected static string $resource = RiwayatPertumbuhanResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
