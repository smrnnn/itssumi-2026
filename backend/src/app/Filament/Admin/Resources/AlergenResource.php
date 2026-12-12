<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\AlergenResource\Pages;
use App\Models\Alergen;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class AlergenResource extends Resource
{
    protected static ?string $model = Alergen::class;

    protected static ?string $navigationIcon = 'heroicon-o-shield-exclamation';

    protected static ?string $navigationLabel = 'Daftar Alergen';

    protected static ?string $modelLabel = 'Alergen';

    protected static ?string $pluralModelLabel = 'Daftar Alergen';

    protected static ?string $navigationGroup = 'Referensi Gizi';
    protected static ?int $navigationSort = 1;

    public static function form(Form $form): Form
    {
        return $form
            ->schema([
                Forms\Components\Section::make('Informasi Alergen')
                    ->description('Kelola daftar bahan makanan yang berpotensi menyebabkan alergi.')
                    ->schema([
                        Forms\Components\TextInput::make('nama')
                            ->label('Nama Alergen')
                            ->required()
                            ->maxLength(100),

                        Forms\Components\Textarea::make('keterangan')
                            ->label('Keterangan')
                            ->rows(3)
                            ->maxLength(1000)
                            ->columnSpanFull(),
                    ])
                    ->columns(2),
            ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('nama')
                    ->label('Nama Alergen')
                    ->searchable()
                    ->sortable(),

                Tables\Columns\TextColumn::make('keterangan')
                    ->label('Keterangan')
                    ->limit(60)
                    ->wrap()
                    ->placeholder('-'),

                Tables\Columns\TextColumn::make('created_at')
                    ->label('Tanggal Dibuat')
                    ->dateTime('d M Y H:i')
                    ->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->defaultSort('nama', 'asc')
            ->filters([])
            ->actions([
                Tables\Actions\EditAction::make(),
            ])
            ->bulkActions([
                Tables\Actions\BulkActionGroup::make([
                    Tables\Actions\DeleteBulkAction::make(),
                ]),
            ]);
    }

    public static function getRelations(): array
    {
        return [];
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListAlergens::route('/'),
            'create' => Pages\CreateAlergen::route('/create'),
            'edit' => Pages\EditAlergen::route('/{record}/edit'),
        ];
    }
}
