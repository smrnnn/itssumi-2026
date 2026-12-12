<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\StandarAntropometriResource\Pages;
use App\Models\StandarAntropometri;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

class StandarAntropometriResource extends Resource
{
    protected static ?string $model = StandarAntropometri::class;

    protected static ?string $navigationIcon = 'heroicon-o-scale';
    protected static ?string $navigationLabel = 'Standar Antropometri';
    protected static ?string $modelLabel = 'Standar Antropometri';
    protected static ?string $pluralModelLabel = 'Standar Antropometri';
    protected static ?string $navigationGroup = 'Referensi Gizi';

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
        return $form->schema([
            Forms\Components\Section::make('Standar Antropometri Resmi')->description(
                'Referensi WHO Child Growth Standards. Acuan penilaian status gizi: Permenkes No. 2 Tahun 2020. Data hanya dapat dibaca.'
            )->schema([
                Forms\Components\Select::make('jenis_kelamin')->label('Jenis Kelamin')
                    ->options(['L' => 'Laki-laki', 'P' => 'Perempuan'])->disabled(),
                Forms\Components\TextInput::make('indeks')->label('Indeks')->disabled(),
                Forms\Components\TextInput::make('usia_bulan')->label('Usia (bulan)')->disabled(),
                Forms\Components\TextInput::make('ukuran_cm')->label('Ukuran (cm)')->disabled(),
                Forms\Components\TextInput::make('sd_min_3')->label('-3 SD')->disabled(),
                Forms\Components\TextInput::make('sd_min_2')->label('-2 SD')->disabled(),
                Forms\Components\TextInput::make('sd_min_1')->label('-1 SD')->disabled(),
                Forms\Components\TextInput::make('median')->label('Median')->disabled(),
                Forms\Components\TextInput::make('sd_plus_1')->label('+1 SD')->disabled(),
                Forms\Components\TextInput::make('sd_plus_2')->label('+2 SD')->disabled(),
                Forms\Components\TextInput::make('sd_plus_3')->label('+3 SD')->disabled(),
                Forms\Components\TextInput::make('sumber')->label('Sumber')->disabled()->columnSpanFull(),
            ])->columns(2),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('jenis_kelamin')->label('JK'),
                Tables\Columns\TextColumn::make('indeks')->label('Indeks')->searchable(),
                Tables\Columns\TextColumn::make('usia_bulan')->label('Usia (bulan)')->sortable(),
                Tables\Columns\TextColumn::make('ukuran_cm')->label('Ukuran (cm)')->sortable(),
                Tables\Columns\TextColumn::make('sd_min_3')->label('-3 SD'),
                Tables\Columns\TextColumn::make('sd_min_2')->label('-2 SD'),
                Tables\Columns\TextColumn::make('sd_min_1')->label('-1 SD')->toggleable(isToggledHiddenByDefault: true),
                Tables\Columns\TextColumn::make('median')->label('Median'),
                Tables\Columns\TextColumn::make('sd_plus_1')->label('+1 SD')->toggleable(isToggledHiddenByDefault: true),
                Tables\Columns\TextColumn::make('l')->label('L')->toggleable(isToggledHiddenByDefault: true),
                Tables\Columns\TextColumn::make('m')->label('M')->toggleable(isToggledHiddenByDefault: true),
                Tables\Columns\TextColumn::make('s')->label('S')->toggleable(isToggledHiddenByDefault: true),
                Tables\Columns\TextColumn::make('sd_plus_2')->label('+2 SD'),
                Tables\Columns\TextColumn::make('sd_plus_3')->label('+3 SD'),
                Tables\Columns\TextColumn::make('sumber')->label('Sumber')->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('jenis_kelamin')->label('Jenis Kelamin')->options(['L' => 'Laki-laki', 'P' => 'Perempuan']),
                Tables\Filters\SelectFilter::make('indeks')->label('Indeks')->options([
                    'BB_U' => 'BB/U', 'PB_U' => 'PB/U', 'TB_U' => 'TB/U',
                    'BB_PB' => 'BB/PB', 'BB_TB' => 'BB/TB', 'IMT_U' => 'IMT/U',
                ]),
            ])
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
            'index' => Pages\ListStandarAntropometris::route('/'),
        ];
    }
}
