<!doctype html>
<html lang="id"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>@yield('title', 'Rekomendasi menu') · ItsSumi</title>
<style>
*{box-sizing:border-box}body{margin:0;font:16px/1.6 "Plus Jakarta Sans",system-ui,sans-serif;color:#243460;background:#f3f8ff}header{background:white;border-bottom:1px solid #c1e9f9}nav,main,footer{width:min(1100px,92%);margin:auto}nav,.inline{display:flex;align-items:center;gap:clamp(10px,2vw,25px);flex-wrap:wrap}nav{min-height:74px;padding:12px 0;font-size:.9rem}a,.link{color:#314fc6;text-decoration:none;font-weight:650}a:hover,.link:hover{text-decoration:underline}.brand{font-size:1.3rem;color:#111fa2;margin-right:auto;display:flex;align-items:center;gap:10px}.brand svg{width:36px;background:#5478ff;color:white;padding:6px;border-radius:12px}main{padding-top:32px}article,.hero{background:white;border:1px solid #b9e5f8;border-radius:22px;padding:clamp(20px,4vw,40px);margin-bottom:22px;box-shadow:0 5px 18px #22337706;overflow-wrap:anywhere}.hero{display:flex;justify-content:space-between;align-items:center;background:linear-gradient(115deg,#fff 60%,#eef2ff 78%,#fff9d8)}.hero svg{width:140px;flex:none;color:#5478ff}.hero p{max-width:580px}h1,h2,h3{color:#111fa2;line-height:1.25;margin:0 0 14px}h1{font-size:clamp(1.8rem,4vw,2.75rem);letter-spacing:-.04em}h1 span{color:#4764d8}p{margin:8px 0 14px}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,300px),1fr));gap:20px}.grid article{margin:0}input:not([type=checkbox]),select{display:block;margin:6px 0 17px;padding:12px 14px;border:1px solid #b6c7e6;border-radius:12px;width:100%;font:inherit;background:white;color:inherit}label{display:block;font-weight:550;margin-bottom:14px}input[type=checkbox]{accent-color:#405bcb;width:18px;height:18px;vertical-align:middle}button,.action{display:inline-block;background:#405bcd;color:white;border-radius:12px;border:0;padding:12px 20px;font:inherit;font-weight:650;cursor:pointer}.link{padding:0;background:none;font-size:inherit}.notice{padding:16px 20px;background:#fff9dc;border-left:4px solid #ffde42;border-radius:10px;margin:16px 0}.small,footer{font-size:.9rem;color:#516185}footer{padding:28px 0 44px}img{width:100%;max-height:360px;object-fit:cover;border-radius:14px;margin-bottom:15px}.steps{white-space:pre-line}.tag{display:inline-block;background:#eef2ff;color:#2440ab;font-weight:600;padding:5px 11px;border-radius:10px;font-size:.87rem;margin-bottom:14px}.login{max-width:540px;margin:auto}details{padding:12px 0}summary{cursor:pointer;color:#314fc6;font-weight:650}@media(max-width:600px){.hero svg{display:none}nav{font-size:.82rem}.brand{font-size:1.06rem}.brand svg{width:30px}main{padding-top:18px}}
</style></head><body>
<header><nav><a class="brand" href="{{ route('itsweb.home') }}"><svg aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 3C8 3 5 7 5 11c0 4 2 6 4 7.5M12 3c4 0 7 4 7 8 0 4-2 6-4 7.5M12 3v18"/>
                    </svg> ItsSumi</a>
<a href="{{ route('itsweb.home') }}">Beranda</a><a href="{{ route('itsweb.about') }}">Tentang</a>
@if(session()->has('itsweb_token'))
<form method="post" action="{{ route('itsweb.logout') }}">@csrf<button class="link">Keluar</button></form>
@endif
</nav></header>
<main>
@if(session('notice'))<p class="notice" role="status">{{ session('notice') }}</p>@endif
@if($errors->any())<p class="notice" role="alert">Periksa kembali semua kolom dan pilihan formulir.</p>@endif
@yield('content')
</main>
<footer>ItsSumi · Informasi di sini tidak menggantikan pemeriksaan tenaga kesehatan. Selalu periksa kembali bahan dan alergen.</footer>
</body></html>
