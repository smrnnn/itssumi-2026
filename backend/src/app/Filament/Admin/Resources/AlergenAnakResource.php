<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\AlergenAnakResource\Pages;
use App\Models\AlergenAnak;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

class AlergenAnakResource extends Resource
{
    protected static ?string $model = AlergenAnak::class;

    protected static ?string $navigationIcon = 'heroicon-o-shield-exclamation';
    protected static ?string $navigationLabel = 'Alergi Anak';
    protected static ?string $modelLabel = 'Alergi Anak';
    protected static ?string $pluralModelLabel = 'Alergi Anak';
    protected static ?string $navigationGroup = 'Data Pengguna';

    protected static ?int $navigationSort = 2;

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(Model $record): bool
    {
        return false;
    }

    public static function canDelete(Model $record): bool
    {
        return false;
    }

    public static function canDeleteAny(): bool
    {
        return false;
    }

    public static function form(Form $form): Form
    {
        return $form->schema([]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('child.nama')->label('Anak')->searchable(),
                Tables\Columns\TextColumn::make('alergen.nama')->label('Alergen')->searchable(),
            ])
            ->filters([])
            ->actions([])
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
        ];
    }
}
