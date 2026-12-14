<?php

namespace App\Services;

use App\Models\MenuMakanan;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use DomainException;

class MenuVerificationService
{
    // Mengambil seluruh informasi resep untuk peninjauan.
    public static function snapshot(
        int $menuId,
        bool $lock = false
    ): array {
        $query = DB::table('menu_makanan')
            ->where('id', $menuId);

        if ($lock) {
            $query->lockForUpdate();
        }

        $menu = $query->first();

        if (!$menu) {
            throw new DomainException(
                'Menu makanan tidak ditemukan.'
            );
        }

        $category = DB::table('kategori_usia')
            ->where('id', $menu->kategori_usia_id);

        $ingredients = DB::table('bahan_menu')
            ->where('menu_makanan_id', $menuId)
            ->orderBy('urutan')
            ->orderBy('id');

        $pivot = DB::table('alergen_menu')
            ->where('menu_makanan_id', $menuId)
            ->orderBy('id');

        if ($lock) {
            $category->lockForUpdate();
            $ingredients->lockForUpdate();
            $pivot->lockForUpdate();
        }

        $categoryData = $category->first();
        $ingredientData = $ingredients->get();
        $pivotData = $pivot->get();

        $allergens = DB::table('alergen')
            ->whereIn(
                'id',
                $pivotData->pluck('alergen_id')->all()
            )
            ->orderBy('id');

        if ($lock) {
            $allergens->lockForUpdate();
        }

        return [
            'menu' => (array) $menu,
            'kategori' => (array) $categoryData,
            'bahan' => $ingredientData
                ->map(fn ($row) => (array) $row)
                ->all(),
            'alergen' => $allergens->get()
                ->map(fn ($row) => (array) $row)
                ->all(),
        ];
    }

    // Menandai versi resep yang sedang ditinjau.
    public static function fingerprint(array $snapshot): string
    {
        return hash_hmac(
            'sha256',
            json_encode($snapshot, JSON_THROW_ON_ERROR),
            config('app.key')
        );
    }

    // Memeriksa kelengkapan resep.
    public static function validateRecipe(array $snapshot): void
    {
        $menu = $snapshot['menu'];
        $category = $snapshot['kategori'];

        foreach ([
            'nama',
            'cara_membuat',
            'sumber_gizi',
            'waktu_makan',
        ] as $field) {
            if (trim((string) ($menu[$field] ?? '')) === '') {
                throw new DomainException(
                    "Informasi {$field} belum lengkap."
                );
            }
        }

        if (!in_array(
            $menu['jenis_menu'],
            ['utama', 'selingan'],
            true
        )) {
            throw new DomainException(
                'Jenis menu tidak valid.'
            );
        }

        $min = $menu['usia_min_bulan'];
        $max = $menu['usia_max_bulan'];

        if (
            $min === null ||
            $max === null ||
            $min < 6 ||
            $max > 59 ||
            $min > $max
        ) {
            throw new DomainException(
                'Rentang usia menu tidak valid.'
            );
        }

        if (
            !$category ||
            $min < $category['usia_min_bulan'] ||
            $max > $category['usia_max_bulan']
        ) {
            throw new DomainException(
                'Rentang usia tidak sesuai kategori usia.'
            );
        }

        $textures = [
            'lumat' => [6, 8],
            'cincang' => [9, 11],
            'keluarga' => [12, 59],
        ];

        $range = $textures[$menu['tekstur']] ?? null;

        if (
            !$range ||
            $min < $range[0] ||
            $max > $range[1]
        ) {
            throw new DomainException(
                'Tekstur tidak sesuai rentang usia.'
            );
        }

        if (empty($snapshot['bahan'])) {
            throw new DomainException(
                'Daftar bahan belum tersedia.'
            );
        }

        foreach ($snapshot['bahan'] as $ingredient) {
            if (
                trim($ingredient['nama_bahan']) === '' ||
                $ingredient['jumlah'] === null ||
                $ingredient['jumlah'] <= 0 ||
                trim((string) $ingredient['satuan']) === ''
            ) {
                throw new DomainException(
                    'Nama, jumlah dan satuan bahan harus lengkap.'
                );
            }
        }

        foreach ([
            'porsi_gram',
            'energi_kkal',
            'protein_g',
            'lemak_g',
            'karbohidrat_g',
            'serat_g',
        ] as $field) {
            $value = $menu[$field];

            if (
                $value === null ||
                !is_numeric($value) ||
                !is_finite((float) $value) ||
                $value < 0
            ) {
                throw new DomainException(
                    "Nilai {$field} belum valid."
                );
            }

            if (
                in_array($field, ['porsi_gram', 'energi_kkal'])
                && $value <= 0
            ) {
                throw new DomainException(
                    "Nilai {$field} harus lebih dari nol."
                );
            }
        }
    }

    // Verifikasi dan publikasi resep.
    public static function publish(
        int $menuId,
        User $reviewer,
        string $fingerprint,
        string $notes,
        bool $confirmed
    ): void {
        abort_unless(
            $reviewer->hasRole('super_admin'),
            403
        );

        $notes = trim($notes);

        if (!$confirmed) {
            throw new DomainException(
                'Konfirmasi peninjauan wajib diberikan.'
            );
        }

        if ($notes === '' || mb_strlen($notes) > 2000) {
            throw new DomainException(
                'Catatan verifikasi wajib diisi, maksimal 2000 karakter.'
            );
        }

        DB::transaction(function () use (
            $menuId,
            $reviewer,
            $fingerprint,
            $notes
        ) {
            $snapshot = self::snapshot($menuId, true);

            $menu = MenuMakanan::findOrFail($menuId);

            Gate::forUser($reviewer)
                ->authorize('update', $menu);

            if (!hash_equals(
                self::fingerprint($snapshot),
                $fingerprint
            )) {
                throw new DomainException(
                    'Resep telah berubah. Buka ulang peninjauan.'
                );
            }

            self::validateRecipe($snapshot);

            DB::table('menu_makanan')
                ->where('id', $menuId)
                ->update([
                    'terverifikasi' => true,
                    'diverifikasi_pada' => now(),
                    'diverifikasi_oleh' => $reviewer->id,
                    'catatan_verifikasi' => $notes,
                    'aktif' => true,
                    'updated_at' => now(),
                ]);

            $published = DB::table('menu_makanan')
                ->where('id', $menuId)
                ->first();

            if (
                !(bool) $published->aktif ||
                !(bool) $published->terverifikasi
            ) {
                throw new DomainException(
                    'Publikasi dibatalkan oleh pengamanan database.'
                );
            }
        }, 3);
    }
}
