@extends('itssumi.layout')
@section('content')
<article><div class="tag">{{ $menu['jenis_menu'] }} · {{ $menu['tekstur'] }}</div>
<h1>{{ $menu['nama'] }}</h1>
@if($menu['foto_path'])<img src="{{ route('itsweb.photo',$menu['id']) }}" alt="{{ $menu['nama'] }}">@endif
<p>{{ $menu['deskripsi'] }}</p>
<p class="notice">Alergen tercatat: {{ collect($menu['alergen'])->pluck('nama')->join(', ') ?: 'Tidak tercantum' }}. Periksa kembali seluruh bahan.</p>
<div class="grid"><section><h2>Bahan</h2><ul>
@foreach($menu['bahan'] as $row)
<li>{{ $row['nama_bahan'] }} · {{ $row['jumlah'] ?? '—' }} {{ $row['satuan'] }}</li>
@endforeach
</ul></section><section><h2>Cara membuat</h2><p class="steps">{{ $menu['cara_membuat'] }}</p></section></div>
<p class="small">Porsi {{ $menu['porsi_gram'] ?? '—' }} g · Energi {{ $menu['energi_kkal'] ?? '—' }} kkal · Sumber gizi: {{ $menu['sumber_gizi'] }}</p>
<a href="{{ route('itsweb.home') }}">Kembali ke beranda</a></article>
@endsection
