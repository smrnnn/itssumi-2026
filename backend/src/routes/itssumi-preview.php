<?php

use App\Http\Controllers\ItsSumiWebController as Portal;
use Illuminate\Support\Facades\Route;

Route::prefix('web')->name('itsweb.')->group(function () {
    Route::get('/', [Portal::class, 'home'])->name('home');
    Route::post('/data/{action}', [Portal::class, 'data'])
        ->where('action', '[a-z]+')->middleware('throttle:150,1')->name('data');
    Route::get('/menu/{id}/foto', [Portal::class, 'photo'])->whereNumber('id')->name('photo');
});
