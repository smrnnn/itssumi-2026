@extends('itssumi.layout')
@section('content')
<section class="hero"><div><h1>Temukan menu<br><span>untuk si kecil</span></h1>
<p>Gunakan akun orang tua dari aplikasi ItsSumi untuk melihat profil, memeriksa alergi, dan mencari menu sesuai usia anak.</p></div><svg aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1" viewBox="0 0 80 80">
                    <circle cx="40" cy="26" r="14" stroke-width="1.5"/>
                    <circle cx="34" cy="23" r="2" fill="currentColor" stroke="none"/>
                    <circle cx="46" cy="23" r="2" fill="currentColor" stroke="none"/>
                    <path stroke-linecap="round" d="M34 31c2 2.5 10 2.5 12 0" stroke-width="1.5"/>
                    <path stroke-linecap="round" d="M22 68c0-9.9 8.1-18 18-18s18 8.1 18 18" stroke-width="1.5"/>
                    <path stroke-linecap="round" d="M32 54c2 4 4 7 8 10M48 54c-2 4-4 7-8 10" stroke-width="1.2"/>
                </svg></section>
<article class="login"><h2>Masuk ke ItsSumi</h2>
<form method="post" action="{{ route('itsweb.login') }}">@csrf
<label>Email<input name="email" type="email" maxlength="255" autocomplete="username" required></label>
<label>Kata sandi<input name="password" type="password" autocomplete="current-password" required></label>
<button>Masuk</button></form><p class="small">Belum punya akun? Daftar melalui aplikasi ItsSumi di Android.</p></article>
@endsection
