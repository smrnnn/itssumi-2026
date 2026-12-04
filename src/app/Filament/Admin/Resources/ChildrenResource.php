<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\ChildrenResource\Pages;
use App\Models\Children;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;

class ChildrenResource extends Resource
{
    protected static ?string $model = Children::class;

    protected static ?string $navigationIcon = 'heroicon-o-user-group';
    protected static ?string $navigationLabel = 'Data Anak';
    protected static ?string $modelLabel = 'Data Anak';
    protected static ?string $pluralModelLabel = 'Data Anak';
    protected static ?string $navigationGroup = 'Data Pengguna';

    public static function form(Form $form): Form
    {
        return $form->schema([
            Forms\Components\Section::make('Data Anak')->schema([
                Forms\Components\Select::make('user_id')->label('Orang Tua / Akun')
                    ->options(fn () => \App\Models\User::query()->orderBy('name')->pluck('name', 'id')->all())
                    ->searchable()->required(),
                Forms\Components\TextInput::make('nama')->label('Nama Anak')->required()->maxLength(150),
                Forms\Components\DatePicker::make('tanggal_lahir')->label('Tanggal Lahir')
                    ->maxDate(now())->required(),
                Forms\Components\Select::make('jenis_kelamin')->label('Jenis Kelamin')
                    ->options(['L' => 'Laki-laki', 'P' => 'Perempuan'])->required(),
            ])->columns(2),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                Tables\Columns\TextColumn::make('nama')->label('Anak')->searchable(),
                Tables\Columns\TextColumn::make('user.name')->label('Orang Tua')->searchable(),
                Tables\Columns\TextColumn::make('tanggal_lahir')->label('Tanggal Lahir')->date('d M Y')->sortable(),
                Tables\Columns\TextColumn::make('jenis_kelamin')->label('JK')->formatStateUsing(fn ($state) => $state === 'L' ? 'Laki-laki' : 'Perempuan'),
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
            'index' => Pages\ListChildrens::route('/'),
            'create' => Pages\CreateChildren::route('/create'),
            'edit' => Pages\EditChildren::route('/{record}/edit'),
        ];
    }
}
