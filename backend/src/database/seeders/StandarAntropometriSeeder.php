<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class StandarAntropometriSeeder extends Seeder
{
    public function run(): void
    {
        $path = database_path('data/who_antropometri.json');

        if (!is_file($path)) {
            throw new RuntimeException(
                'File dataset WHO tidak ditemukan.'
            );
        }

        $dataset = json_decode(
            file_get_contents($path),
            true,
            512,
            JSON_THROW_ON_ERROR
        );

        $records = $dataset['records'] ?? [];

        if (count($records) !== 852) {
            throw new RuntimeException(
                'Jumlah referensi harus 852 data.'
            );
        }

        $keyOf = function (array $row): string {
            return implode('|', [
                $row['jenis_kelamin'],
                $row['indeks'],
                $row['usia_bulan'] !== null
                    ? 'usia:' . $row['usia_bulan']
                    : 'ukuran:' . number_format(
                        (float) $row['ukuran_cm'], 1, '.', ''
                    ),
            ]);
        };

        $expected = [];

        foreach ($records as $record) {
            $key = $keyOf($record);

            if (isset($expected[$key])) {
                throw new RuntimeException(
                    "Referensi duplikat: $key"
                );
            }

            $expected[$key] = $record;
        }

        $inserted = DB::transaction(function () use (
            $records, $expected, $keyOf
        ) {
            $inserted = false;

            if (DB::table('standar_antropometri')->count() === 0) {
                $now = now();

                foreach (array_chunk($records, 100) as $chunk) {
                    $rows = array_map(
                        fn ($row) => array_merge($row, [
                            'created_at' => $now,
                            'updated_at' => $now,
                        ]),
                        $chunk
                    );

                    DB::table('standar_antropometri')->insert($rows);
                }

                $inserted = true;
            }

            $actual = DB::table('standar_antropometri')->get();

            if ($actual->count() !== 852) {
                throw new RuntimeException(
                    'Jumlah data database tidak sesuai.'
                );
            }

            foreach ($actual as $item) {
                $row = (array) $item;
                $key = $keyOf($row);

                if (!isset($expected[$key])) {
                    throw new RuntimeException(
                        "Referensi tidak dikenal: $key"
                    );
                }

                foreach ($expected[$key] as $field => $value) {
                    $stored = $row[$field];

                    $matches = $value === null
                        ? $stored === null
                        : $stored !== null
                            && (string) $stored === (string) $value;

                    if (!$matches) {
                        throw new RuntimeException(
                            "Data tidak sesuai: $key / $field"
                        );
                    }
                }
            }

            return $inserted;
        });

        $this->command->info(
            $inserted
                ? 'PASS: 852 referensi WHO berhasil diimpor.'
                : 'PASS: Dataset sudah tersedia dan sesuai.'
        );

        $this->command->info(
            'PASS: Seluruh nilai database sesuai dengan JSON.'
        );
    }
}
