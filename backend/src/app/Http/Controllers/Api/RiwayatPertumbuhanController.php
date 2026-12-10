<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Children;
use App\Models\KategoriUsia;
use App\Models\RiwayatPertumbuhan;
use Carbon\Carbon;
use Illuminate\Http\Request;

class RiwayatPertumbuhanController extends Controller
{
    /**
     * Menampilkan daftar riwayat pertumbuhan untuk satu anak tertentu.
     */
    public function index(Request $request, $childId)
    {
        $child = Children::where('user_id', $request->user()->id)->find($childId);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan atau bukan milik Anda',
            ], 404);
        }

        $riwayat = RiwayatPertumbuhan::where('child_id', $child->id)
            ->orderByDesc('tanggal_pengukuran')
            ->orderByDesc('id')
            ->get()
            ->map(function ($item) use ($child) {
                $usiaBulan = (int) floor($child->tanggal_lahir->diffInMonths($item->tanggal_pengukuran));
                $kategoriUsia = KategoriUsia::where('usia_min_bulan', '<=', $usiaBulan)
                    ->where('usia_max_bulan', '>=', $usiaBulan)
                    ->first();

                return [
                    'id' => $item->id,
                    'child_id' => $item->child_id,
                    'tanggal_pengukuran' => $item->tanggal_pengukuran->format('Y-m-d'),
                    'usia_bulan_saat_ukur' => $usiaBulan,
                    'berat_badan' => (float) $item->berat_badan,
                    'tinggi_badan' => (float) $item->tinggi_badan,
                    'posisi_pengukuran' => $item->posisi_pengukuran,
                    'kondisi_anak' => $item->kondisi_anak,
                    'catatan_bunda' => $item->catatan_bunda,
                    'tempat_pengukuran' => $item->tempat_pengukuran,
                    'kategori_usia' => $kategoriUsia,
                ];
            });

        return response()->json([
            'success' => true,
            'message' => 'Daftar riwayat pertumbuhan berhasil diambil',
            'data' => [
                'child' => $child,
                'riwayat' => $riwayat,
            ],
        ]);
    }

    /**
     * Menyimpan catatan pengukuran berat & tinggi badan baru untuk anak.
     */
    public function store(Request $request, $childId)
    {
        $child = Children::where('user_id', $request->user()->id)->find($childId);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan atau bukan milik Anda',
            ], 404);
        }

        $validated = $request->validate([
            'tanggal_pengukuran' => 'required|date|after_or_equal:' . $child->tanggal_lahir->format('Y-m-d') . '|before_or_equal:today',
            'berat_badan' => 'required|numeric|gt:0|max:150',
            'tinggi_badan' => 'required|numeric|gt:0|max:200',
            'posisi_pengukuran' => 'nullable|in:terlentang,berdiri',
            'kondisi_anak' => 'nullable|array',
            'catatan_bunda' => 'nullable|string',
            'tempat_pengukuran' => 'nullable|string|max:150',
        ]);

        $riwayat = RiwayatPertumbuhan::create([
            'child_id' => $child->id,
            'tanggal_pengukuran' => $validated['tanggal_pengukuran'],
            'berat_badan' => $validated['berat_badan'],
            'tinggi_badan' => $validated['tinggi_badan'],
            'posisi_pengukuran' => $validated['posisi_pengukuran'] ?? null,
            'kondisi_anak' => $validated['kondisi_anak'] ?? null,
            'catatan_bunda' => $validated['catatan_bunda'] ?? null,
            'tempat_pengukuran' => $validated['tempat_pengukuran'] ?? null,
        ]);

        // Hitung usia dalam bulan saat pengukuran & tentukan kebutuhan AKG
        $tanggalUkur = Carbon::parse($validated['tanggal_pengukuran']);
        $usiaBulan = (int) floor($child->tanggal_lahir->diffInMonths($tanggalUkur));
        $kategoriUsia = KategoriUsia::where('usia_min_bulan', '<=', $usiaBulan)
            ->where('usia_max_bulan', '>=', $usiaBulan)
            ->first();

        return response()->json([
            'success' => true,
            'message' => 'Data riwayat pertumbuhan berhasil disimpan',
            'data' => [
                'riwayat' => $riwayat,
                'analisis_usia_akg' => [
                    'usia_bulan' => $usiaBulan,
                    'kategori_usia' => $kategoriUsia,
                    'catatan' => 'Hasil analisis bersifat edukatif dan tidak menggantikan diagnosis medis.',
                ],
            ],
        ], 201);
    }
}