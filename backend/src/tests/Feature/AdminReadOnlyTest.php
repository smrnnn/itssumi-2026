<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\Children;
use App\Models\AlergenAnak;
use App\Models\RiwayatPertumbuhan;
use App\Models\KategoriUsia;
use App\Models\StandarAntropometri;

use App\Filament\Admin\Resources\ChildrenResource;
use App\Filament\Admin\Resources\AlergenAnakResource;
use App\Filament\Admin\Resources\RiwayatPertumbuhanResource;
use App\Filament\Admin\Resources\KategoriUsiaResource;
use App\Filament\Admin\Resources\StandarAntropometriResource;
use App\Filament\Admin\Widgets\ItsSumiOverview;

use Filament\Facades\Filament;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AdminReadOnlyTest extends TestCase
{
    public function test_admin_access_and_read_only_resources(): void
    {
        // Pastikan database pengujian terpisah.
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

        DB::beginTransaction();

        try {
            $panel = Filament::getPanel('admin');

            $user = User::create([
                'name' => 'Test Pengguna',
                'email' => 'readonly-user@example.test',
                'password' => 'test-password-only',
            ]);

            $this->actingAs($user, 'web');

            $this->assertFalse(
                $user->canAccessPanel($panel)
            );

            $this->assertFalse(
                ItsSumiOverview::canView()
            );

            $admin = User::create([
                'name' => 'Test Super Admin',
                'email' => 'readonly-admin@example.test',
                'password' => 'test-password-only',
            ]);

            $roleModel = config('permission.models.role');

            $admin->assignRole(
                $roleModel::findOrCreate(
                    'super_admin', 'web'
                )
            );

            app(\Spatie\Permission\PermissionRegistrar::class)
                ->forgetCachedPermissions();

            $this->actingAs($admin, 'web');

            Filament::setCurrentPanel($panel);
            Filament::bootCurrentPanel();

            $this->assertTrue(
                $admin->canAccessPanel($panel)
            );

            $this->assertTrue(
                ItsSumiOverview::canView()
            );

            $resources = [
                ChildrenResource::class => new Children(),
                AlergenAnakResource::class => new AlergenAnak(),
                RiwayatPertumbuhanResource::class =>
                    new RiwayatPertumbuhan(),
                KategoriUsiaResource::class => new KategoriUsia(),
                StandarAntropometriResource::class =>
                    new StandarAntropometri(),
            ];

            foreach ($resources as $resource => $record) {

                $this->assertSame(
                    ['index'],
                    array_keys($resource::getPages())
                );

                $this->assertTrue(
                    $resource::canViewAny()
                );

                $this->assertFalse(
                    $resource::canCreate()
                );

                $this->assertFalse(
                    $resource::canEdit($record)
                );

                $this->assertFalse(
                    $resource::canDelete($record)
                );

                $this->assertFalse(
                    $resource::canDeleteAny()
                );
            }

        } finally {
            DB::rollBack();
        }
    }
}
