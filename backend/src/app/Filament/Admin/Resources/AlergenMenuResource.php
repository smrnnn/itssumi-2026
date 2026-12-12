<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\AlergenMenuResource\Pages;
use App\Models\AlergenMenu;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class AlergenMenuResource extends Resource
{
    protected static ?string $model = AlergenMenu::class;

    protected static ?string $navigationIcon = 'heroicon-o-exclamation-triangle';
    protected static ?string $navigationLabel = 'Alergen Menu';
    protected static ?string $modelLabel = 'Alergen Menu';
    protected static ?string $pluralModelLabel = 'Alergen Menu';
    protected static ?string $navigationGroup = 'Manajemen Menu';
    protected static ?int $navigationSort = 3;

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Section::make('Alergen pada Menu')->schema([
                Forms\Components\Select::make('menu_makanan_id')->label('Menu Makanan')
                    ->options(fn () => \App\Models\MenuMakanan::query()->orderBy('nama')->pluck('nama', 'id')->all())
                    ->searchable()->required(),
                Forms\Components\Select::make('alergen_id')->label('Alergen')
                    ->options(fn () => \App\Models\Alergen::query()->orderBy('nama')->pluck('nama', 'id')->all())
                    ->searchable()->required(),
            ])->columns(2),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('menuMakanan.nama')->label('Menu')->searchable(),
                Tables\Columns\TextColumn::make('alergen.nama')->label('Alergen')->searchable(),
            ])
            ->filters([])
            ->actions([Tables\Actions\EditAction::make()])
            ->bulkActions([]);
    }

    public static function getRelations(): array
    {
        return [];
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListAlergenMenus::route('/'),
            'create' => Pages\CreateAlergenMenu::route('/create'),
            'edit' => Pages\EditAlergenMenu::route('/{record}/edit'),
        ];
    }
}
