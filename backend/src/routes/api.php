<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Models\MenuMakanan;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ChildController;
use App\Http\Controllers\Api\RiwayatPertumbuhanController;

// API mengambil daftar menu makanan aktif
Route::get('/menu-makanan', function () {
    $menus = MenuMakanan::with('kategoriUsia')
        ->where('aktif', true)
        ->get();

    return response()->json([
        'success' => true,
        'message' => 'Daftar menu makanan berhasil diambil',
        'data' => $menus,
    ]);
});

// API registrasi dan login
Route::middleware('throttle:5,1')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
});

// API yang memerlukan autentikasi Sanctum
Route::middleware('auth:sanctum')->group(function () {

    // Profil pengguna yang sedang login
    Route::get('/me', [AuthController::class, 'me']);

    // Logout pengguna
    Route::post('/logout', [AuthController::class, 'logout']);

    // Informasi pengguna
    Route::get('/user', function (Request $request) {
        return $request->user();
    });

    // CRUD Data Anak
    Route::apiResource('children', ChildController::class);

    // Riwayat Pertumbuhan Anak
    Route::get('/children/{child}/riwayat-pertumbuhan', [RiwayatPertumbuhanController::class, 'index']);
    Route::post('/children/{child}/riwayat-pertumbuhan', [RiwayatPertumbuhanController::class, 'store']);

});