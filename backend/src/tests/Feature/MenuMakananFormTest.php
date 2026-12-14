<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\Alergen;
use App\Models\KategoriUsia;
use App\Models\MenuMakanan;
use App\Filament\Admin\Resources\MenuMakananResource\Pages\CreateMenuMakanan;
use Database\Seeders\KategoriUsiaSeeder;
use Filament\Facades\Filament;
use Filament\Forms\Components\Repeater;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;
use Tests\TestCase;

class MenuMakananFormTest extends TestCase
{
    public function test_admin_can_save_menu_as_draft(): void
    {
        // Pastikan pengujian tidak menggunakan database utama.
        $database = DB::selectOne(
            'SELECT DATABASE() AS db'
        )->db;

        $this->assertMatchesRegularExpression(
            '/^itssumi_test_[a-f0-9]{12}$/',
            $database
        );

        $this->assertSame(
            getenv('ITSSUMI_TEST_DB'),
            $database
        );

        $this->withoutVite();

        // Pasang trigger hanya pada database pengujian.
        $migration = require database_path(
            'migrations/2026_12_13_000007_protect_menu_verification.php'
        );

        $migration->up();


        $this->seed(KategoriUsiaSeeder::class);

        $admin = User::create([
            'name' => 'Test Admin',
            'email' => 'admin@example.test',
            'password' => 'test-password-only',
        ]);

        $roleModel = config('permission.models.role');

        $admin->assignRole(
            $roleModel::findOrCreate('super_admin', 'web')
        );

        app(\Spatie\Permission\PermissionRegistrar::class)
            ->forgetCachedPermissions();

        $this->actingAs($admin, 'web');
        Livewire::actingAs($admin, 'web');

        Filament::setCurrentPanel(
            Filament::getPanel('admin')
        );

        Filament::bootCurrentPanel();

        $this->assertTrue(
            $admin->canAccessPanel(Filament::getPanel('admin')),
            'Admin tidak memiliki akses panel.'
        );

        $this->assertTrue(
            \App\Filament\Admin\Resources\MenuMakananResource::canCreate(),
            'Admin tidak memiliki izin membuat menu.'
        );

        $kategori = KategoriUsia::where(
            'kode', '6_11_BULAN'
        )->firstOrFail();

        $alergen = Alergen::create([
            'nama' => 'Telur',
        ]);

        $undoRepeaterFake = Repeater::fake();

        try {
            $data = [
                'nama' => 'TEST_ONLY',
                'kategori_usia_id' => $kategori->id,
                'jenis_menu' => 'utama',
                'waktu_makan' => 'Sarapan',
                'usia_min_bulan' => 6,
                'usia_max_bulan' => 8,
                'durasi_menit' => 25,
                'tekstur' => 'lumat',
                'deskripsi' => 'Data pengujian',
                'cara_membuat' => 'Pengujian form',
                'bahanMenu' => [
                    [
                        'nama_bahan' => 'Bahan Uji A',
                        'jumlah' => 50,
                        'satuan' => 'gram',
                    ],
                    [
                        'nama_bahan' => 'Bahan Uji B',
                        'jumlah' => 20,
                        'satuan' => 'gram',
                    ],
                ],
                'alergen' => [(string) $alergen->id],
            ];

            // Uji rentang usia yang salah.
            Livewire::test(CreateMenuMakanan::class)
                ->assertStatus(200)
                ->assertFormExists()
                ->fillForm(array_merge($data, [
                    'usia_min_bulan' => 10,
                    'usia_max_bulan' => 6,
                ]))
                ->call('create')
                ->assertHasFormErrors([
                    'usia_max_bulan' => 'gte',
                ]);

            $this->assertDatabaseCount(
                'menu_makanan', 0
            );

            // Uji penyimpanan menu yang valid.
            Livewire::test(CreateMenuMakanan::class)
                ->assertStatus(200)
                ->assertFormExists()
                ->fillForm($data)
                ->call('create')
                ->assertHasNoFormErrors();

            $menu = MenuMakanan::where(
                'nama', 'TEST_ONLY'
            )->firstOrFail();

            $this->assertSame(6, $menu->usia_min_bulan);
            $this->assertSame(8, $menu->usia_max_bulan);
            $this->assertSame(25, $menu->durasi_menit);
            $this->assertSame('lumat', $menu->tekstur);

            $this->assertFalse($menu->aktif);
            $this->assertNull($menu->energi_kkal);
            $this->assertNull($menu->porsi_gram);

            $this->assertSame(
                2, $menu->bahanMenu()->count()
            );

            $this->assertSame(
                1, $menu->alergen()->count()
            );

            $this->assertDatabaseHas('alergen_menu', [
                'menu_makanan_id' => $menu->id,
                'alergen_id' => $alergen->id,
            ]);

            $this->assertDatabaseCount(
                'menu_makanan', 1
            );

            // PENGUJIAN VERIFIKASI RESEP

            $service = \App\Services\MenuVerificationService::class;

            $publish = function () use ($service, $menu, $admin) {

                $snapshot = $service::snapshot($menu->id);

                $service::publish(
                    $menu->id,
                    $admin,
                    $service::fingerprint($snapshot),
                    'Catatan simulasi pengujian',
                    true
                );
            };

            // Resep dengan gizi belum lengkap harus ditolak.
            try {
                $publish();
                $this->fail('Resep tidak lengkap berhasil dipublikasikan.');
            } catch (\DomainException $error) {
                $this->assertFalse($menu->refresh()->aktif);
            }

            // Lengkapi data gizi khusus pengujian.
            $menu->update([
                'porsi_gram' => 100,
                'energi_kkal' => 120,
                'protein_g' => 5,
                'lemak_g' => 4,
                'karbohidrat_g' => 16,
                'serat_g' => 1,
                'sumber_gizi' => 'Referensi simulasi',
            ]);

            $publish();

            $menu->refresh();

            $this->assertTrue($menu->aktif);
            $this->assertTrue($menu->terverifikasi);
            $this->assertNotNull($menu->diverifikasi_pada);

            $this->assertEquals(
                $admin->id,
                $menu->diverifikasi_oleh
            );

            // Simpan fingerprint sebelum perubahan.
            $oldFingerprint = $service::fingerprint(
                $service::snapshot($menu->id)
            );

            // Ubah salah satu bahan.
            $menu->bahanMenu()->firstOrFail()->update([
                'jumlah' => 55,
            ]);

            $menu->refresh();

            $this->assertFalse($menu->aktif);
            $this->assertFalse($menu->terverifikasi);
            $this->assertNull($menu->diverifikasi_pada);

            // Fingerprint lama tidak boleh digunakan.
            try {
                $service::publish(
                    $menu->id,
                    $admin,
                    $oldFingerprint,
                    'Simulasi peninjauan lama',
                    true
                );

                $this->fail('Fingerprint lama diterima.');

            } catch (\DomainException $error) {
                $this->assertFalse($menu->refresh()->aktif);
            }

            // Publikasikan kembali versi terbaru.
            $publish();

            $this->assertTrue($menu->refresh()->aktif);

            // Perubahan alergen membatalkan publikasi.
            $menu->alergen()->detach($alergen->id);

            $this->assertFalse($menu->refresh()->aktif);
            $this->assertFalse($menu->terverifikasi);

            // Perubahan informasi resep juga membatalkan publikasi.
            $publish();

            $menu->update([
                'cara_membuat' => 'Langkah pengujian diperbarui',
            ]);

            $this->assertFalse($menu->refresh()->aktif);
            $this->assertFalse($menu->terverifikasi);


        } finally {
            $undoRepeaterFake();
        }
    }
}
