<?php

namespace App\Filament\Admin\Resources;

use App\Filament\Admin\Resources\MenuMakananResource\Pages;
use App\Models\MenuMakanan;
use Filament\Forms;
use Filament\Forms\Form;
use Filament\Resources\Resource;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Validation\Rule;

class MenuMakananResource extends Resource
{
    protected static ?string $model = MenuMakanan::class;

    protected static ?string $navigationIcon = 'heroicon-o-book-open';
    protected static ?string $navigationLabel = 'Menu Makanan';
    protected static ?string $modelLabel = 'Menu Makanan';
    protected static ?string $pluralModelLabel = 'Menu Makanan';
    protected static ?string $navigationGroup = 'Manajemen Menu';
    protected static ?int $navigationSort = 1;

    public static function form(Form $form): Form
    {
        return $form->schema([

            // INFORMASI MENU

            Forms\Components\Section::make('Informasi Menu')
                ->schema([

                    Forms\Components\TextInput::make('nama')
                        ->label('Nama Menu')
                        ->required()
                        ->maxLength(180),

                    Forms\Components\Select::make('kategori_usia_id')
                        ->label('Kategori Usia')
                        ->relationship(
                            name: 'kategoriUsia',
                            titleAttribute: 'nama',
                            modifyQueryUsing: fn (Builder $query) =>
                                $query->where('usia_max_bulan', '>=', 6)
                        )
                        ->rule(
                            Rule::exists('kategori_usia', 'id')
                                ->where(fn ($query) =>
                                    $query->where('usia_max_bulan', '>=', 6)
                                )
                        )
                        ->searchable()
                        ->preload()
                        ->required(),

                    Forms\Components\Select::make('jenis_menu')
                        ->label('Jenis Menu')
                        ->options([
                            'utama' => 'Makanan Utama',
                            'selingan' => 'Makanan Selingan',
                        ])
                        ->required(),

                    Forms\Components\Select::make('waktu_makan')
                        ->label('Waktu Makan')
                        ->options([
                            'Sarapan' => 'Sarapan',
                            'Makan siang' => 'Makan Siang',
                            'Makan malam' => 'Makan Malam',
                            'Camilan' => 'Camilan',
                        ])
                        ->required(),

                    Forms\Components\TextInput::make('usia_min_bulan')
                        ->label('Usia Minimum')
                        ->integer()
                        ->minValue(6)
                        ->maxValue(59)
                        ->suffix('bulan')
                        ->required(),

                    Forms\Components\TextInput::make('usia_max_bulan')
                        ->label('Usia Maksimum')
                        ->integer()
                        ->minValue(6)
                        ->maxValue(59)
                        ->gte('usia_min_bulan')
                        ->suffix('bulan')
                        ->required(),

                    Forms\Components\TextInput::make('durasi_menit')
                        ->label('Durasi Memasak')
                        ->integer()
                        ->minValue(1)
                        ->maxValue(1440)
                        ->suffix('menit'),

                    Forms\Components\TextInput::make('tekstur')
                        ->label('Tekstur Makanan')
                        ->maxLength(255)
                        ->required(),

                    Forms\Components\Textarea::make('deskripsi')
                        ->label('Deskripsi Menu')
                        ->rows(3)
                        ->columnSpanFull(),

                    Forms\Components\Textarea::make('cara_membuat')
                        ->label('Cara Membuat')
                        ->rows(6)
                        ->required()
                        ->columnSpanFull(),

                    Forms\Components\Toggle::make('aktif')
                        ->label('Status Aktif')
                        ->default(false)
                        ->disabled()
                        ->dehydrated()
                        ->dehydrateStateUsing(fn () => false)
                        ->helperText(
                            'Menu disimpan sebagai draft sampai proses verifikasi tersedia.'
                        ),

                ])->columns(2),

            // BAHAN MAKANAN

            Forms\Components\Section::make('Bahan Makanan')
                ->schema([

                    Forms\Components\Repeater::make('bahanMenu')
                        ->label('Daftar Bahan')
                        ->relationship()
                        ->orderColumn('urutan')
                        ->schema([

                            Forms\Components\TextInput::make('nama_bahan')
                                ->label('Nama Bahan')
                                ->required()
                                ->maxLength(150),

                            Forms\Components\TextInput::make('jumlah')
                                ->label('Jumlah')
                                ->numeric()
                                ->minValue(0.01)
                                ->maxValue(9999999.99)
                                ->step(0.01),

                            Forms\Components\TextInput::make('satuan')
                                ->label('Satuan')
                                ->maxLength(30)
                                ->requiredWith('jumlah'),

                        ])
                        ->columns(3)
                        ->defaultItems(1)
                        ->minItems(1)
                        ->maxItems(100)
                        ->addActionLabel('Tambah Bahan')
                        ->columnSpanFull(),

                ]),

            // ALERGEN

            Forms\Components\Section::make('Kandungan Alergen')
                ->schema([

                    Forms\Components\CheckboxList::make('alergen')
                        ->label('Pilih Alergen dalam Resep')
                        ->relationship('alergen', 'nama')
                        ->columns(2)
                        ->searchable()
                        ->helperText(
                            'Periksa semua bahan dan label produk. Pilihan kosong belum berarti menu bebas alergi.'
                        ),

                ]),

            // KANDUNGAN GIZI

            Forms\Components\Section::make('Kandungan Gizi per Porsi')
                ->description(
                    'Kosongkan apabila takaran dan nilai gizi belum diverifikasi.'
                )
                ->schema([

                    Forms\Components\TextInput::make('porsi_gram')
                        ->label('Berat Satu Porsi')
                        ->numeric()
                        ->minValue(0.01)
                        ->maxValue(999999.99)
                        ->step(0.01)
                        ->suffix('gram'),

                    Forms\Components\TextInput::make('energi_kkal')
                        ->label('Energi')
                        ->numeric()
                        ->minValue(0)
                        ->maxValue(999999.99)
                        ->step(0.01)
                        ->suffix('kkal'),

                    Forms\Components\TextInput::make('protein_g')
                        ->label('Protein')
                        ->numeric()
                        ->minValue(0)
                        ->maxValue(999999.99)
                        ->step(0.01)
                        ->suffix('gram'),

                    Forms\Components\TextInput::make('lemak_g')
                        ->label('Lemak')
                        ->numeric()
                        ->minValue(0)
                        ->maxValue(999999.99)
                        ->step(0.01)
                        ->suffix('gram'),

                    Forms\Components\TextInput::make('karbohidrat_g')
                        ->label('Karbohidrat')
                        ->numeric()
                        ->minValue(0)
                        ->maxValue(999999.99)
                        ->step(0.01)
                        ->suffix('gram'),

                    Forms\Components\TextInput::make('serat_g')
                        ->label('Serat')
                        ->numeric()
                        ->minValue(0)
                        ->maxValue(999999.99)
                        ->step(0.01)
                        ->suffix('gram'),

                    Forms\Components\TextInput::make('sumber_gizi')
                        ->label('Sumber Informasi Gizi')
                        ->maxLength(255)
                        ->columnSpanFull(),

                ])->columns(2),

            // FOTO MENU

            Forms\Components\Section::make('Foto Menu')
                ->schema([

                    Forms\Components\FileUpload::make('foto_path')
                        ->label('Upload Foto Makanan')
                        ->image()
                        ->acceptedFileTypes([
                            'image/jpeg',
                            'image/png',
                            'image/webp',
                        ])
                        ->disk('public')
                        ->directory('menu-makanan')
                        ->maxSize(2048),

                ]),

        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([

                Tables\Columns\ImageColumn::make('foto_path')
                    ->label('Foto')
                    ->disk('public')
                    ->square(),

                Tables\Columns\TextColumn::make('nama')
                    ->label('Nama Menu')
                    ->searchable()
                    ->sortable(),

                Tables\Columns\TextColumn::make('kategoriUsia.nama')
                    ->label('Kategori Usia')
                    ->sortable(),

                Tables\Columns\TextColumn::make('jenis_menu')
                    ->label('Jenis Menu')
                    ->badge(),

                Tables\Columns\TextColumn::make('usia_min_bulan')
                    ->label('Usia Minimum')
                    ->suffix(' bulan'),

                Tables\Columns\TextColumn::make('usia_max_bulan')
                    ->label('Usia Maksimum')
                    ->suffix(' bulan'),

                Tables\Columns\TextColumn::make('durasi_menit')
                    ->label('Durasi')
                    ->suffix(' menit')
                    ->toggleable(isToggledHiddenByDefault: true),

                Tables\Columns\TextColumn::make('energi_kkal')
                    ->label('Energi')
                    ->suffix(' kkal')
                    ->placeholder('Belum diverifikasi'),

                Tables\Columns\IconColumn::make('aktif')
                    ->label('Aktif')
                    ->boolean(),

            ])
            ->filters([

                Tables\Filters\SelectFilter::make('kategori_usia_id')
                    ->label('Kategori Usia')
                    ->relationship('kategoriUsia', 'nama'),

                Tables\Filters\TernaryFilter::make('aktif')
                    ->label('Menu Aktif'),

            ])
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
            'index' => Pages\ListMenuMakanans::route('/'),
            'create' => Pages\CreateMenuMakanan::route('/create'),
            'edit' => Pages\EditMenuMakanan::route('/{record}/edit'),
        ];
    }
}
