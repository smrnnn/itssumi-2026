<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\ChildrenResource\Pages;
use App\Models\Children;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

class ChildrenResource extends Resource
{
    protected static ?string $model = Children::class;

    protected static ?string $navigationIcon = 'heroicon-o-user-group';
    protected static ?string $navigationLabel = 'Data Anak';
    protected static ?string $modelLabel = 'Data Anak';
    protected static ?string $pluralModelLabel = 'Data Anak';
    protected static ?string $navigationGroup = 'Data Pengguna';

    protected static ?int $navigationSort = 1;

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
                Tables\Columns\TextColumn::make('nama')->label('Anak')->searchable(),
                Tables\Columns\TextColumn::make('user.name')->label('Orang Tua')->searchable(),
                Tables\Columns\TextColumn::make('tanggal_lahir')->label('Tanggal Lahir')->date('d M Y')->sortable(),
                Tables\Columns\TextColumn::make('usia')
                    ->label('Usia Saat Ini')
                    ->getStateUsing(fn (Children $record): string =>
                        $record->tanggal_lahir === null
                        || $record->tanggal_lahir->isFuture()
                            ? '—'
                            : ((int) $record->tanggal_lahir->diffInMonths(today())) . ' bulan'
                    ),
                Tables\Columns\TextColumn::make('jenis_kelamin')->label('JK')->formatStateUsing(fn ($state) => $state === 'L' ? 'Laki-laki' : 'Perempuan'),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('jenis_kelamin')
                    ->label('Jenis Kelamin')
                    ->options([
                        'L' => 'Laki-laki',
                        'P' => 'Perempuan',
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
            'index' => Pages\ListChildrens::route('/'),
        ];
    }
}
