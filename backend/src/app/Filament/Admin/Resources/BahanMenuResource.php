<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\BahanMenuResource\Pages;
use App\Models\BahanMenu;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class BahanMenuResource extends Resource
{
    protected static ?string $model = BahanMenu::class;

    protected static ?string $navigationIcon = 'heroicon-o-list-bullet';
    protected static ?string $navigationLabel = 'Bahan Menu';
    protected static ?string $modelLabel = 'Bahan Menu';
    protected static ?string $pluralModelLabel = 'Bahan Menu';
    protected static ?string $navigationGroup = 'Manajemen Menu';
    protected static ?int $navigationSort = 2;

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Section::make('Bahan untuk Menu')->schema([
                Forms\Components\Select::make('menu_makanan_id')->label('Menu Makanan')
                    ->options(fn () => \App\Models\MenuMakanan::query()->orderBy('nama')->pluck('nama', 'id')->all())
                    ->searchable()->required(),
                Forms\Components\TextInput::make('nama_bahan')->label('Nama Bahan')->required()->maxLength(150),
                Forms\Components\TextInput::make('jumlah')->label('Jumlah')->numeric()->minValue(0),
                Forms\Components\TextInput::make('satuan')->label('Satuan (gram, ml, dll.)')->maxLength(30),
                Forms\Components\TextInput::make('urutan')->label('Urutan')->integer()->minValue(0)->default(0)->required(),
            ])->columns(2),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('menuMakanan.nama')->label('Menu')->searchable()->sortable(),
                Tables\Columns\TextColumn::make('nama_bahan')->label('Bahan')->searchable(),
                Tables\Columns\TextColumn::make('jumlah')->label('Jumlah'),
                Tables\Columns\TextColumn::make('satuan')->label('Satuan'),
                Tables\Columns\TextColumn::make('urutan')->label('Urutan')->sortable(),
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
            'index' => Pages\ListBahanMenus::route('/'),
            'create' => Pages\CreateBahanMenu::route('/create'),
            'edit' => Pages\EditBahanMenu::route('/{record}/edit'),
        ];
    }
}
