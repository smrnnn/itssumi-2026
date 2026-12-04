<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\RiwayatPertumbuhanResource\Pages;
use App\Models\RiwayatPertumbuhan;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class RiwayatPertumbuhanResource extends Resource
{
    protected static ?string $model = RiwayatPertumbuhan::class;

    protected static ?string $navigationIcon = 'heroicon-o-chart-bar';
    protected static ?string $navigationLabel = 'Riwayat Pertumbuhan';
    protected static ?string $modelLabel = 'Riwayat Pertumbuhan';
    protected static ?string $pluralModelLabel = 'Riwayat Pertumbuhan';
    protected static ?string $navigationGroup = 'Data Pengguna';

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Section::make('Pengukuran Pertumbuhan')->schema([
                Forms\Components\Select::make('child_id')->label('Anak')
                    ->options(fn () => \App\Models\Children::query()->orderBy('nama')->pluck('nama', 'id')->all())
                    ->searchable()->required(),
                Forms\Components\DatePicker::make('tanggal_pengukuran')->label('Tanggal Pengukuran')->maxDate(now())->required(),
                Forms\Components\TextInput::make('berat_badan')->label('Berat Badan (kg)')->numeric()->minValue(0.01)->required(),
                Forms\Components\TextInput::make('tinggi_badan')->label('Panjang/Tinggi Badan (cm)')->numeric()->minValue(0.01)->required(),
                Forms\Components\Select::make('posisi_pengukuran')->label('Posisi Pengukuran')
                    ->options(['terlentang' => 'Terlentang', 'berdiri' => 'Berdiri']),
                Forms\Components\TextInput::make('tempat_pengukuran')->label('Tempat Pengukuran')->maxLength(150),
                Forms\Components\TagsInput::make('kondisi_anak')->label('Kondisi Anak')
                    ->helperText('Masukkan kondisi, bila ada. Format disimpan sebagai array JSON.'),
                Forms\Components\Textarea::make('catatan_bunda')->label('Catatan Bunda')->rows(3)->columnSpanFull(),
            ])->columns(2),
        ]);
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
            'index' => Pages\ListRiwayatPertumbuhans::route('/'),
            'create' => Pages\CreateRiwayatPertumbuhan::route('/create'),
            'edit' => Pages\EditRiwayatPertumbuhan::route('/{record}/edit'),
        ];
    }
}
