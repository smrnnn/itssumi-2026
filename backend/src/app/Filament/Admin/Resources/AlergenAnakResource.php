<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\AlergenAnakResource\Pages;
use App\Models\AlergenAnak;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class AlergenAnakResource extends Resource
{
    protected static ?string $model = AlergenAnak::class;

    protected static ?string $navigationIcon = 'heroicon-o-shield-exclamation';
    protected static ?string $navigationLabel = 'Alergi Anak';
    protected static ?string $modelLabel = 'Alergi Anak';
    protected static ?string $pluralModelLabel = 'Alergi Anak';
    protected static ?string $navigationGroup = 'Data Pengguna';

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Section::make('Alergi Anak')->schema([
                Forms\Components\Select::make('child_id')->label('Anak')
                    ->options(fn () => \App\Models\Children::query()->orderBy('nama')->pluck('nama', 'id')->all())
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
                Tables\Columns\TextColumn::make('child.nama')->label('Anak')->searchable(),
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
            'index' => Pages\ListAlergenAnaks::route('/'),
            'create' => Pages\CreateAlergenAnak::route('/create'),
            'edit' => Pages\EditAlergenAnak::route('/{record}/edit'),
        ];
    }
}
