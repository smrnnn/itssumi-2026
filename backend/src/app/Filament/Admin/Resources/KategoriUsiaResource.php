<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\KategoriUsiaResource\Pages;
use App\Models\KategoriUsia;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

class KategoriUsiaResource extends Resource
{
    protected static ?string $model = KategoriUsia::class;

    protected static ?string $navigationIcon = 'heroicon-o-calendar-days';
    protected static ?string $navigationLabel = 'Kategori Usia';
    protected static ?string $modelLabel = 'Kategori Usia';
    protected static ?string $pluralModelLabel = 'Kategori Usia';
    protected static ?string $navigationGroup = 'Referensi Gizi';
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

                Tables\Columns\TextColumn::make('kode')
                    ->label('Kode')
                    ->searchable()
                    ->toggleable(isToggledHiddenByDefault: true),

                Tables\Columns\TextColumn::make('nama')
                    ->label('Kategori Usia')
                    ->searchable()
                    ->sortable(),

                Tables\Columns\TextColumn::make('usia_min_bulan')
                    ->label('Usia Min.')
                    ->suffix(' bulan')
                    ->sortable(),

                Tables\Columns\TextColumn::make('usia_max_bulan')
                    ->label('Usia Maks.')
                    ->suffix(' bulan')
                    ->sortable(),

                Tables\Columns\TextColumn::make('energi_kkal')
                    ->label('Energi')
                    ->suffix(' kkal'),

                Tables\Columns\TextColumn::make('protein_g')
                    ->label('Protein')
                    ->suffix(' g'),

                Tables\Columns\TextColumn::make('lemak_g')
                    ->label('Lemak')
                    ->suffix(' g'),

                Tables\Columns\TextColumn::make('karbohidrat_g')
                    ->label('Karbohidrat')
                    ->suffix(' g'),

                Tables\Columns\TextColumn::make('serat_g')
                    ->label('Serat')
                    ->suffix(' g'),

                Tables\Columns\TextColumn::make('air_ml')
                    ->label('Air')
                    ->suffix(' ml'),

                Tables\Columns\TextColumn::make('sumber')
                    ->label('Sumber Referensi')
                    ->wrap()
                    ->toggleable(isToggledHiddenByDefault: true),

            ])
            ->defaultSort('usia_min_bulan', 'asc')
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
            'index' => Pages\ListKategoriUsias::route('/'),
        ];
    }
}
