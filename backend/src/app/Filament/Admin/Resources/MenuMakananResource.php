<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\MenuMakananResource\Pages;
use App\Models\MenuMakanan;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class MenuMakananResource extends Resource
{
    protected static ?string $model = MenuMakanan::class;

    protected static ?string $navigationIcon = 'heroicon-o-book-open';
    protected static ?string $navigationLabel = 'Menu Makanan';
    protected static ?string $modelLabel = 'Menu Makanan';
    protected static ?string $pluralModelLabel = 'Menu Makanan';
    protected static ?string $navigationGroup = 'Manajemen Menu';

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Section::make('Informasi Menu')->schema([
                Forms\Components\Select::make('kategori_usia_id')->label('Kategori Usia')
                    ->relationship('kategoriUsia', 'nama')->searchable()->preload()->required(),
                Forms\Components\TextInput::make('nama')->label('Nama Menu')->required()->maxLength(180),
                Forms\Components\Select::make('jenis_menu')->label('Jenis Menu')
                    ->options(['utama' => 'Makanan Utama', 'selingan' => 'Makanan Selingan'])->required(),
                Forms\Components\Toggle::make('aktif')->label('Aktif (sudah diverifikasi)')
                    ->default(false)->helperText('Aktifkan hanya setelah resep, kandungan gizi, dan alergen diperiksa.'),
                Forms\Components\Textarea::make('deskripsi')->label('Deskripsi')->rows(3)->columnSpanFull(),
                Forms\Components\Textarea::make('cara_membuat')->label('Cara Membuat')->rows(5)->columnSpanFull(),
            ])->columns(2),
            Forms\Components\Section::make('Kandungan Gizi per Porsi')->schema([
                Forms\Components\TextInput::make('energi_kkal')->label('Energi (kkal)')->numeric()->minValue(0),
                Forms\Components\TextInput::make('protein_g')->label('Protein (g)')->numeric()->minValue(0),
                Forms\Components\TextInput::make('lemak_g')->label('Lemak (g)')->numeric()->minValue(0),
                Forms\Components\TextInput::make('karbohidrat_g')->label('Karbohidrat (g)')->numeric()->minValue(0),
                Forms\Components\TextInput::make('serat_g')->label('Serat (g)')->numeric()->minValue(0),
            ])->columns(2),
            Forms\Components\Section::make('Foto')->schema([
                Forms\Components\FileUpload::make('foto_path')->label('Foto Menu')->image()
                    ->disk('public')->directory('menu-makanan')->maxSize(2048),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\ImageColumn::make('foto_path')->label('Foto')->disk('public')->square(),
                Tables\Columns\TextColumn::make('nama')->label('Menu')->searchable()->sortable(),
                Tables\Columns\TextColumn::make('kategoriUsia.nama')->label('Kategori Usia')->sortable(),
                Tables\Columns\TextColumn::make('jenis_menu')->label('Jenis')->badge(),
                Tables\Columns\TextColumn::make('energi_kkal')->label('Energi')->suffix(' kkal'),
                Tables\Columns\IconColumn::make('aktif')->label('Aktif')->boolean(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('kategori_usia_id')->label('Kategori Usia')->relationship('kategoriUsia', 'nama'),
                Tables\Filters\TernaryFilter::make('aktif')->label('Menu Aktif'),
            ])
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
            'index' => Pages\ListMenuMakanans::route('/'),
            'create' => Pages\CreateMenuMakanan::route('/create'),
            'edit' => Pages\EditMenuMakanan::route('/{record}/edit'),
        ];
    }
}
