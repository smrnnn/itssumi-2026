<?php

namespace App\Filament\Admin\Widgets;

use App\Models\User;
use App\Models\Children;
use App\Models\MenuMakanan;
use App\Models\RiwayatPertumbuhan;
use App\Models\StandarAntropometri;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

class ItsSumiOverview extends StatsOverviewWidget
{
    protected static ?int $sort = -10;

    protected static ?string $pollingInterval = null;

    public static function canView(): bool
    {
        return auth()->user()?->hasRole('super_admin') ?? false;
    }

    protected function getStats(): array
    {
        return [
            Stat::make('Total Pengguna', User::count())
                ->description('Akun yang terdaftar')
                ->descriptionIcon('heroicon-m-users')
                ->color('info'),

            Stat::make('Total Anak', Children::count())
                ->description('Profil anak terdaftar')
                ->descriptionIcon('heroicon-m-user-group')
                ->color('success'),

            Stat::make('Total Menu', MenuMakanan::count())
                ->description('Seluruh resep makanan')
                ->descriptionIcon('heroicon-m-book-open')
                ->color('warning'),

            Stat::make(
                'Menu Aktif',
                MenuMakanan::where('aktif', true)->count()
            )
                ->description('Menu yang dipublikasikan')
                ->descriptionIcon('heroicon-m-check-circle')
                ->color('success'),

            Stat::make(
                'Riwayat Pertumbuhan',
                RiwayatPertumbuhan::count()
            )
                ->description('Catatan pengukuran anak')
                ->descriptionIcon('heroicon-m-chart-bar')
                ->color('info'),

            Stat::make(
                'Referensi Antropometri',
                StandarAntropometri::count()
            )
                ->description('Referensi WHO')
                ->descriptionIcon('heroicon-m-circle-stack')
                ->color('success'),
        ];
    }
}
