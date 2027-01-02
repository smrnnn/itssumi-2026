@extends('itssumi.layout')
@section('content')
<article><h1>Permintaan belum berhasil</h1><p role="alert">{{ $message }}</p><a class="action" href="{{ route('itsweb.home') }}">Kembali ke beranda</a></article>
@endsection
