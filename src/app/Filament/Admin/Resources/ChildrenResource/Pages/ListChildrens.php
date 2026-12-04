<?php

namespace App\Filament\Admin\Resources\ChildrenResource\Pages;

use App\Filament\Admin\Resources\ChildrenResource;
use Filament\Actions;
use Filament\Resources\Pages\ListRecords;

class ListChildrens extends ListRecords
{
    protected static string $resource = ChildrenResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Actions\CreateAction::make(),
        ];
    }
}
