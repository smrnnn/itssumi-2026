<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\KategoriUsiaResource\Pages;
use App\Models\KategoriUsia;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class KategoriUsiaResource extends Resource
{
    protected static ?string $model = KategoriUsia::class;

    protected static ?string $navigationIcon = 'heroicon-o-calendar-days';

    protected static ?string $navigationLabel = 'Kategori Usia';

    protected static ?string $modelLabel = 'Kategori Usia';

    protected static ?string $pluralModelLabel = 'Kategori Usia';

    protected static ?string $navigationGroup = 'Referensi Gizi';

    public static function form(Form $form): Form
    {
        return $form
            ->schema([
                Forms\Components\Section::make('Informasi Kategori Usia')
                    ->schema([
                        Forms\Components\TextInput::make('kode')
                            ->label('Kode Kategori')
                            ->required()
                            ->maxLength(50)
                            ->unique(ignoreRecord: true),

                        Forms\Components\TextInput::make('nama')
                            ->label('Nama Kategori')
                            ->required()
                            ->maxLength(100),

                        Forms\Components\TextInput::make('usia_min_bulan')
                            ->label('Usia Minimum (Bulan)')
                            ->numeric()
                            ->integer()
                            ->minValue(0)
                            ->required(),

                        Forms\Components\TextInput::make('usia_max_bulan')
                            ->label('Usia Maksimum (Bulan)')
                            ->numeric()
                            ->integer()
                            ->minValue(0)
                            ->required(),
                    ])
                    ->columns(2),

                Forms\Components\Section::make('Angka Kecukupan Gizi')
                    ->description('Acuan AKG berdasarkan Permenkes Nomor 28 Tahun 2019.')
                    ->schema([
                        Forms\Components\TextInput::make('energi_kkal')
                            ->label('Energi (kkal)')
                            ->numeric()
                            ->required(),

                        Forms\Components\TextInput::make('protein_g')
                            ->label('Protein (g)')
                            ->numeric()
                            ->required(),

                        Forms\Components\TextInput::make('lemak_g')
                            ->label('Lemak (g)')
                            ->numeric()
                            ->required(),

                        Forms\Components\TextInput::make('karbohidrat_g')
                            ->label('Karbohidrat (g)')
                            ->numeric()
                            ->required(),

                        Forms\Components\TextInput::make('serat_g')
                            ->label('Serat (g)')
                            ->numeric()
                            ->required(),

                        Forms\Components\TextInput::make('air_ml')
                            ->label('Air (ml)')
                            ->numeric()
                            ->required(),

                        Forms\Components\TextInput::make('sumber')
                            ->label('Sumber Referensi')
                            ->maxLength(255)
                            ->columnSpanFull(),
                    ])
                    ->columns(2),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('kode')
                    ->label('Kode')
                    ->searchable()
                    ->sortable(),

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
            ])
            ->defaultSort('usia_min_bulan', 'asc')
            ->filters([])
            ->actions([
                Tables\Actions\EditAction::make(),
            ])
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
            'create' => Pages\CreateKategoriUsia::route('/create'),
            'edit' => Pages\EditKategoriUsia::route('/{record}/edit'),
        ];
    }
}
