<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        $reset = "
            aktif = 0,
            terverifikasi = 0,
            diverifikasi_pada = NULL,
            diverifikasi_oleh = NULL,
            catatan_verifikasi = NULL
        ";

        $resetNew = "
            NEW.aktif = 0,
            NEW.terverifikasi = 0,
            NEW.diverifikasi_pada = NULL,
            NEW.diverifikasi_oleh = NULL,
            NEW.catatan_verifikasi = NULL
        ";

        // Semua resep baru dimulai sebagai draft.
        DB::unprepared("
            CREATE TRIGGER itssumi_menu_bi
            BEFORE INSERT ON menu_makanan
            FOR EACH ROW
            SET {$resetNew}
        ");

        // Perubahan isi resep membatalkan verifikasi.
        $fields = [
            'kategori_usia_id',
            'nama',
            'jenis_menu',
            'deskripsi',
            'cara_membuat',
            'foto_path',
            'tekstur',
            'durasi_menit',
            'waktu_makan',
            'usia_min_bulan',
            'usia_max_bulan',
            'porsi_gram',
            'energi_kkal',
            'protein_g',
            'lemak_g',
            'karbohidrat_g',
            'serat_g',
            'sumber_gizi',
        ];

        $changes = implode(
            ' OR ',
            array_map(
                fn ($field) =>
                    "NOT (BINARY OLD.`{$field}` <=> BINARY NEW.`{$field}`)",
                $fields
            )
        );

        DB::unprepared("
            CREATE TRIGGER itssumi_menu_bu
            BEFORE UPDATE ON menu_makanan
            FOR EACH ROW
            BEGIN
                IF ({$changes})
                    OR NEW.terverifikasi <> 1
                    OR NEW.diverifikasi_pada IS NULL
                    OR NEW.diverifikasi_oleh IS NULL
                    OR TRIM(COALESCE(
                        NEW.catatan_verifikasi, ''
                    )) = ''
                THEN
                    SET {$resetNew};
                END IF;
            END
        ");

        // Perubahan bahan dan alergen menu.
        foreach ([
            'bahan_menu' => 'bahan',
            'alergen_menu' => 'alergen_menu',
        ] as $table => $name) {

            DB::unprepared("
                CREATE TRIGGER itssumi_{$name}_ai
                AFTER INSERT ON {$table}
                FOR EACH ROW
                UPDATE menu_makanan
                SET {$reset}
                WHERE id = NEW.menu_makanan_id
            ");

            DB::unprepared("
                CREATE TRIGGER itssumi_{$name}_au
                AFTER UPDATE ON {$table}
                FOR EACH ROW
                UPDATE menu_makanan
                SET {$reset}
                WHERE id IN (
                    OLD.menu_makanan_id,
                    NEW.menu_makanan_id
                )
            ");

            DB::unprepared("
                CREATE TRIGGER itssumi_{$name}_ad
                AFTER DELETE ON {$table}
                FOR EACH ROW
                UPDATE menu_makanan
                SET {$reset}
                WHERE id = OLD.menu_makanan_id
            ");
        }

        // Perubahan dan penghapusan master alergen.
        foreach ([
            'UPDATE' => 'bu',
            'DELETE' => 'bd',
        ] as $event => $suffix) {

            DB::unprepared("
                CREATE TRIGGER itssumi_alergen_master_{$suffix}
                BEFORE {$event} ON alergen
                FOR EACH ROW
                UPDATE menu_makanan
                SET {$reset}
                WHERE id IN (
                    SELECT menu_makanan_id
                    FROM alergen_menu
                    WHERE alergen_id = OLD.id
                )
            ");
        }

        // Perubahan referensi kategori usia.
        DB::unprepared("
            CREATE TRIGGER itssumi_kategori_bu
            BEFORE UPDATE ON kategori_usia
            FOR EACH ROW
            UPDATE menu_makanan
            SET {$reset}
            WHERE kategori_usia_id = OLD.id
        ");

        // Penghapusan akun peninjau.
        DB::unprepared("
            CREATE TRIGGER itssumi_reviewer_bd
            BEFORE DELETE ON users
            FOR EACH ROW
            UPDATE menu_makanan
            SET {$reset}
            WHERE diverifikasi_oleh = OLD.id
        ");

        // Pastikan tidak ada publikasi tanpa verifikasi.
        DB::table('menu_makanan')
            ->where('terverifikasi', false)
            ->update(['aktif' => false]);
    }

    public function down(): void
    {
        $triggers = [
            'itssumi_menu_bi',
            'itssumi_menu_bu',
            'itssumi_bahan_ai',
            'itssumi_bahan_au',
            'itssumi_bahan_ad',
            'itssumi_alergen_menu_ai',
            'itssumi_alergen_menu_au',
            'itssumi_alergen_menu_ad',
            'itssumi_alergen_master_bu',
            'itssumi_alergen_master_bd',
            'itssumi_kategori_bu',
            'itssumi_reviewer_bd',
        ];

        foreach ($triggers as $trigger) {
            DB::unprepared(
                "DROP TRIGGER IF EXISTS `{$trigger}`"
            );
        }
    }
};
