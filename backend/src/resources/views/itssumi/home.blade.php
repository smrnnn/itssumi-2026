@extends('itssumi.layout')
@section('content')
@if(!$child)
<article><h1>Profil anak belum tersedia</h1><p>Tambahkan profil dan pengukuran anak melalui aplikasi Android, lalu buka kembali halaman ini.</p><a class="action" href="{{ route('itsweb.home') }}">Muat ulang</a></article>
@else
<article><div class="tag">Profil anak · {{ $akg['usia_bulan'] }} bulan</div>
<h1>{{ $child['nama'] }}</h1>
<p>Alergi tercatat: <strong>{{ collect($allergies)->pluck('nama')->join(', ') ?: 'Belum ada yang tercatat' }}</strong></p>
<p class="small">Jika data belum sesuai, perbarui di aplikasi Android sebelum melanjutkan.</p>
<details><summary>Referensi AKG · {{ $akg['kategori_usia_nama'] }}</summary>
<p>Energi {{ $akg['energi_kkal'] }} kkal · Protein {{ $akg['protein_g'] }} g · Lemak {{ $akg['lemak_g'] }} g · Karbohidrat {{ $akg['karbohidrat_g'] }} g · Serat {{ $akg['serat_g'] }} g</p>
<p class="small">{{ $akg['catatan'] }} · {{ $akg['sumber'] }}</p></details></article>
@if($result)
<article><h2>{{ $result['status'] === 'berhasil' ? 'Kandidat menu' : 'Rekomendasi belum tersedia' }}</h2>
<p>{{ $result['alasan'] }}</p><p class="small">{{ $result['catatan'] }}</p>
<a href="{{ route('itsweb.home') }}">Periksa ulang data</a></article>
@if($result['status'] === 'berhasil')
@foreach(['utama'=>'Menu utama','selingan'=>'Selingan'] as $type=>$title)
@php($items = collect($result['menus'])->where('jenis_menu', $type))
@if($items->isNotEmpty())
<h2>{{ $title }}</h2><div class="grid" style="margin-bottom:24px">
@foreach($items as $item)
<article>
@if($item['foto_path'])<img loading="lazy" src="{{ route('itsweb.photo',$item['id']) }}" alt="{{ $item['nama'] }}">@endif
<h3>{{ $item['nama'] }}</h3>
<p>{{ $item['porsi_gram'] }} g per porsi · {{ $item['energi_kkal'] }} kkal</p>
<a href="{{ route('itsweb.detail',$item['id']) }}" target="_blank" rel="noopener">Buka resep di tab baru →</a></article>
@endforeach
</div>
@endif
@endforeach
@endif
@elseif($akg['usia_bulan'] < 6)
<article><h2>Rekomendasi menu belum tersedia untuk usia ini.</h2></article>
@else
<article><h2>Periksa sebelum mencari menu</h2>
<form method="post" action="{{ route('itsweb.recommend') }}">@csrf
<input type="hidden" name="version" value="{{ $version }}">
<label><input type="checkbox" name="confirm" value="1" required> Saya sudah memeriksa dan mengonfirmasi daftar alergi di atas.</label>
<label>Adakah alergi lain yang belum tercatat?<select name="other" required><option value="">Pilih jawaban</option><option value="yes">Ya / belum yakin</option><option value="no">Tidak</option></select></label>
<label>Adakah keluhan kesehatan atau kesulitan makan yang perlu ditinjau?<select name="concern" required><option value="">Pilih jawaban</option><option value="yes">Ya / belum yakin</option><option value="no">Tidak</option></select></label>
<label>Apakah anak siap menerima makanan sesuai usianya?<select name="ready" required><option value="">Pilih jawaban</option><option value="yes">Ya</option><option value="no">Belum / tidak yakin</option></select></label>
<button>Cek rekomendasi</button></form></article>
@endif
@endif
@endsection
