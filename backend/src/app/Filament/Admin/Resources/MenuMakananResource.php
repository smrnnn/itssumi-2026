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

                    Forms\Components\Select::make('tekstur')
                        ->label('Tekstur Makanan')
                        ->options([
                            'lumat' => 'Lumat / Saring (6-8 bulan)',
                            'cincang' => 'Cincang (9-11 bulan)',
                            'keluarga' => 'Makanan Keluarga (12-59 bulan)',
                        ])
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
                            'Perubahan resep akan mengembalikan menu menjadi draft.'
                        ),

                ])->columns(2),

            // BAHAN MAKANAN

            Forms\Components\Section::make('Bahan Makanan')
                ->schema([

                    Forms\Components\Repeater::make('bahanMenu')
                        ->label('Daftar Bahan')
                        ->hintAction(
                            Forms\Components\Actions\Action::make('bulkInputBahan')
                                ->label('Input Bahan Sekaligus')
                                ->icon('heroicon-o-clipboard-document-list')
                                ->modalHeading('Input Bahan Sekaligus')
                                ->modalDescription(
                                    'Masukkan satu bahan setiap baris. Format: nama | jumlah | satuan.'
                                )
                                ->modalSubmitActionLabel('Masukkan Bahan')
                                ->form([
                                    Forms\Components\Textarea::make('daftar_bahan')
                                        ->label('Daftar Bahan Makanan')
                                        ->placeholder(
                                            "Nasi putih | 100 | gram\nWortel | 10 | gram\nMinyak goreng | 5 | ml"
                                        )
                                        ->rows(12)
                                        ->maxLength(24000)
                                        ->required(),
                                ])
                                ->action(function (
                                    array $data,
                                    Forms\Components\Repeater $component,
                                    Forms\Components\Actions\Action $action
                                ): void {

                                    $items = [];

                                    $lines = preg_split(
                                        '/\R/u',
                                        trim($data['daftar_bahan'])
                                    );

                                    $reject = function (string $message) use ($action) {

                                        \Filament\Notifications\Notification::make()
                                            ->title('Input belum valid')
                                            ->body($message)
                                            ->danger()
                                            ->send();

                                        $action->halt();
                                    };

                                    foreach ($lines as $index => $line) {

                                        if (trim($line) === '') {
                                            continue;
                                        }

                                        $parts = array_map(
                                            'trim',
                                            explode('|', $line)
                                        );

                                        if (count($parts) !== 3) {
                                            $reject(
                                                'Periksa format pada baris ' . ($index + 1)
                                            );
                                        }

                                        [$nama, $jumlah, $satuan] = $parts;

                                        $jumlah = str_replace(',', '.', $jumlah);

                                        if (
                                            $nama === '' ||
                                            mb_strlen($nama) > 150 ||
                                            $satuan === '' ||
                                            mb_strlen($satuan) > 30 ||
                                            !preg_match('/^\d{1,7}(\.\d{1,2})?$/D', $jumlah) ||
                                            (float) $jumlah <= 0
                                        ) {
                                            $reject(
                                                'Data bahan tidak valid pada baris ' . ($index + 1)
                                            );
                                        }

                                        $items[] = [
                                            'nama_bahan' => $nama,
                                            'jumlah' => $jumlah,
                                            'satuan' => $satuan,
                                        ];
                                    }

                                    if (empty($items)) {
                                        $reject('Daftar bahan masih kosong.');
                                    }

                                    $state = $component->getState() ?? [];

                                    // Buang baris input kosong yang belum tersimpan.
                                    foreach ($state as $key => $item) {
                                        if (
                                            !str_starts_with((string) $key, 'record-') &&
                                            blank($item['nama_bahan'] ?? null) &&
                                            blank($item['jumlah'] ?? null) &&
                                            blank($item['satuan'] ?? null)
                                        ) {
                                            unset($state[$key]);
                                        }
                                    }

                                    if (count($state) + count($items) > 100) {
                                        $reject('Maksimal 100 bahan dalam satu resep.');
                                    }

                                    // Tambahkan bahan tanpa menghapus bahan lama.
                                    foreach ($items as $item) {
                                        $state[(string) \Illuminate\Support\Str::uuid()] = $item;
                                    }

                                    $component->state($state);
                                    $component->callAfterStateUpdated();

                                    \Filament\Notifications\Notification::make()
                                        ->title(
                                            count($items) . ' bahan berhasil dimasukkan'
                                        )
                                        ->success()
                                        ->send();
                                })
                        )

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

                Tables\Columns\IconColumn::make('terverifikasi')
                    ->label('Terverifikasi')
                    ->boolean(),

                Tables\Columns\TextColumn::make('diverifikasi_pada')
                    ->label('Waktu Verifikasi')
                    ->dateTime('d/m/Y H:i')
                    ->placeholder('Belum ditinjau')
                    ->toggleable(),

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

                Tables\Actions\Action::make('verifyMenu')
                    ->label('Verifikasi & Publikasikan')
                    ->icon('heroicon-o-check-circle')
                    ->color('success')
                    ->visible(
                        fn (MenuMakanan $record): bool =>
                            !$record->aktif &&
                            (\Filament\Facades\Filament::auth()
                                ->user()?->hasRole('super_admin') ?? false)
                    )
                    ->modalHeading('Peninjauan Resep')
                    ->modalDescription(
                        'Pastikan resep sudah diperiksa oleh peninjau yang kompeten sebelum dipublikasikan.'
                    )
                    ->modalSubmitActionLabel('Publikasikan Menu')
                    ->modalWidth('5xl')
                    ->fillForm(function (MenuMakanan $record): array {

                        $snapshot = \App\Services\MenuVerificationService::snapshot(
                            $record->id
                        );

                        return [
                            'ringkasan' => json_encode(
                                $snapshot,
                                JSON_PRETTY_PRINT |
                                JSON_UNESCAPED_UNICODE |
                                JSON_UNESCAPED_SLASHES
                            ),
                            'fingerprint' =>
                                \App\Services\MenuVerificationService::fingerprint(
                                    $snapshot
                                ),
                            'konfirmasi' => false,
                        ];
                    })
                    ->form([

                        Forms\Components\Textarea::make('ringkasan')
                            ->label('Data Resep yang Ditinjau')
                            ->rows(16)
                            ->disabled()
                            ->dehydrated(false),

                        Forms\Components\Hidden::make('fingerprint')
                            ->required(),

                        Forms\Components\Checkbox::make('konfirmasi')
                            ->label(
                                'Saya mengonfirmasi bahwa bahan, alergen, risiko kontaminasi silang, usia, tekstur, porsi dan nilai gizi telah ditinjau.'
                            )
                            ->rule('accepted')
                            ->required(),

                        Forms\Components\Textarea::make('catatan_verifikasi')
                            ->label('Catatan Peninjauan')
                            ->helperText(
                                'Cantumkan sumber gizi, identitas atau kualifikasi peninjau, serta hasil pemeriksaan resep.'
                            )
                            ->rows(5)
                            ->required()
                            ->maxLength(2000),

                    ])
                    ->action(function (
                        MenuMakanan $record,
                        array $data
                    ): void {

                        try {
                            \App\Services\MenuVerificationService::publish(
                                $record->id,
                                \Filament\Facades\Filament::auth()->user(),
                                $data['fingerprint'],
                                $data['catatan_verifikasi'],
                                ($data['konfirmasi'] ?? false) === true
                            );

                            \Filament\Notifications\Notification::make()
                                ->title('Menu berhasil dipublikasikan')
                                ->success()
                                ->send();

                        } catch (\DomainException $error) {

                            \Filament\Notifications\Notification::make()
                                ->title('Verifikasi belum berhasil')
                                ->body($error->getMessage())
                                ->danger()
                                ->send();
                        }
                    }),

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
