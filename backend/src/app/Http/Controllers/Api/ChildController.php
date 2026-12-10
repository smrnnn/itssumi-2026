<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Children;
use Illuminate\Http\Request;

class ChildController extends Controller
{
    /**
     * Menampilkan semua data anak milik pengguna yang sedang login.
     */
    public function index(Request $request)
    {
        $children = Children::with('alergen')
            ->where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar data anak berhasil diambil',
            'data' => $children,
        ]);
    }

    /**
     * Menyimpan profil anak baru milik pengguna yang sedang login.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'nama' => 'required|string|max:150',
            'tanggal_lahir' => 'required|date|before_or_equal:today',
            'jenis_kelamin' => 'required|in:L,P',
            'alergen_ids' => 'nullable|array',
            'alergen_ids.*' => 'integer|exists:alergen,id',
        ]);

        $child = Children::create([
            'user_id' => $request->user()->id,
            'nama' => $validated['nama'],
            'tanggal_lahir' => $validated['tanggal_lahir'],
            'jenis_kelamin' => $validated['jenis_kelamin'],
        ]);

        if (!empty($validated['alergen_ids'])) {
            $child->alergen()->sync($validated['alergen_ids']);
        }

        $child->load('alergen');

        return response()->json([
            'success' => true,
            'message' => 'Data anak berhasil ditambahkan',
            'data' => $child,
        ], 201);
    }

    /**
     * Menampilkan detail satu data anak (hanya milik user yang login).
     */
    public function show(Request $request, $id)
    {
        $child = Children::with(['alergen', 'riwayatPertumbuhan'])
            ->where('user_id', $request->user()->id)
            ->find($id);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan atau bukan milik Anda',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail data anak berhasil diambil',
            'data' => $child,
        ]);
    }

    /**
     * Memperbarui data anak (hanya milik user yang login).
     */
    public function update(Request $request, $id)
    {
        $child = Children::where('user_id', $request->user()->id)->find($id);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan atau bukan milik Anda',
            ], 404);
        }

        $validated = $request->validate([
            'nama' => 'sometimes|required|string|max:150',
            'tanggal_lahir' => 'sometimes|required|date|before_or_equal:today',
            'jenis_kelamin' => 'sometimes|required|in:L,P',
            'alergen_ids' => 'nullable|array',
            'alergen_ids.*' => 'integer|exists:alergen,id',
        ]);

        $child->update($request->only(['nama', 'tanggal_lahir', 'jenis_kelamin']));

        if ($request->has('alergen_ids')) {
            $child->alergen()->sync($validated['alergen_ids'] ?? []);
        }

        $child->load('alergen');

        return response()->json([
            'success' => true,
            'message' => 'Data anak berhasil diperbarui',
            'data' => $child,
        ]);
    }

    /**
     * Menghapus data anak (hanya milik user yang login).
     */
    public function destroy(Request $request, $id)
    {
        $child = Children::where('user_id', $request->user()->id)->find($id);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan atau bukan milik Anda',
            ], 404);
        }

        $child->delete();

        return response()->json([
            'success' => true,
            'message' => 'Data anak berhasil dihapus',
        ]);
    }
}