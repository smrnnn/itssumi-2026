<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\RiwayatPertumbuhanResource\Pages;
use App\Models\RiwayatPertumbuhan;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

class RiwayatPertumbuhanResource extends Resource
{
    protected static ?string $model = RiwayatPertumbuhan::class;

    protected static ?string $navigationIcon = 'heroicon-o-chart-bar';
    protected static ?string $navigationLabel = 'Riwayat Pertumbuhan';
    protected static ?string $modelLabel = 'Riwayat Pertumbuhan';
    protected static ?string $pluralModelLabel = 'Riwayat Pertumbuhan';
    protected static ?string $navigationGroup = 'Data Pengguna';

    protected static ?int $navigationSort = 3;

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
                Tables\Columns\TextColumn::make('tanggal_pengukuran')->label('Tanggal')->date('d M Y')->sortable(),
                Tables\Columns\TextColumn::make('berat_badan')->label('BB')->suffix(' kg'),
                Tables\Columns\TextColumn::make('tinggi_badan')->label('PB/TB')->suffix(' cm'),
                Tables\Columns\TextColumn::make('posisi_pengukuran')->label('Posisi'),
                Tables\Columns\TextColumn::make('catatan_bunda')->label('Catatan')->limit(50)->toggleable(isToggledHiddenByDefault: true),
            ])
            ->defaultSort('tanggal_pengukuran', 'desc')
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
            'index' => Pages\ListRiwayatPertumbuhans::route('/'),
        ];
    }
}
