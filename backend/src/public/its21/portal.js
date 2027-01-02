'use strict';
const $=q=>document.querySelector(q), app=$('#app'), modal=$('#modal'), config=document.body.dataset;
const root=config.root, logo=config.logo, signed=config.signed==='1';
const e=x=>String(x??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const icons={
 home:'M3 10 12 3l9 7v10H15v-7H9v7H3Z', food:'M4 3v6q3 3 6 0V3M7 3v18M19 21V3Q13 8 15 14h4',
 history:'M6 3h14v18H6zM3 7h5M3 12h5M3 17h5M11 8h5M11 12h5',
 profile:'M16 7a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21v-2q0-6 8-6t8 6v2Z',
 exit:'M10 4H4v16h6M10 12h11m-5-5 5 5-5 5', plus:'M12 5v14M5 12h14', close:'M6 6l12 12M6 18 18 6',
 eye:'M2 12Q12-2 22 12 12 26 2 12ZM15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0',
 weight:'M4 4h16q2 0 2 2l-2 14H4L2 6q0-2 2-2M7 9q5-4 10 0M12 12l2-4',
 height:'M3 16 16 3l5 5L8 21ZM7 12l2 2m1-5 3 3m0-6 2 2',
 date:'M3 5h18v16H3ZM7 3v4m10-4v4M3 10h18M8 15h2m4 0h2',
 chart:'M3 3v18h18M6 15l5-6 4 3 6-8', arrow:'M4 12h16m-6-6 6 6-6 6',
 lock:'M5 10h14v11H5zM8 10V7a4 4 0 0 1 8 0v3', edit:'M4 16 17 3l4 4L8 20l-5 1zM14 6l4 4', heart:'M12 21 3 12C-2 4 7 0 12 6c5-6 14-2 9 6Z'
};
const icon=k=>`<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="${icons[k]}"/></svg>`;
const brand=`<a class="brand" href="#beranda"><img alt="" src="${e(logo)}">ItsSumi</a>`;
const btn=(key,label,cls='',ic='',id='')=>`<button type="button" class="${cls}" data-act="${key}" data-id="${id}">${ic?icon(ic):''}${label}</button>`;
const field=(name,label,value='',type='text',attrs='required')=>`<label class="field">${label}<input type="${type}" name="${name}" value="${e(value)}" ${attrs}></label>`;
const secret=(name,label,old=false)=>`<label class="field">${label}<span class="secret"><input type="password" name="${name}" autocomplete="${old?'current':'new'}-password" required ${old?'':'minlength="8"'}><button type="button" data-act="eye" aria-label="Tampilkan kata sandi">${icon('eye')}</button></span></label>`;
const form=(key,content,label)=>`<form class="stack" data-form="${key}">${content}<div class="error" role="alert"></div><button class="primary">${label}</button></form>`;
const select=(name,label,choices,v='')=>`<label class="field">${label}<select name="${name}" required><option value="">Pilih jawaban</option>${choices.map(([k,t])=>`<option value="${k}" ${k===v?'selected':''}>${t}</option>`).join('')}</select></label>`;
const row=(key,val)=>`<div class="row"><span>${e(key)}</span><strong>${e(val)}</strong></div>`;
const empty=(title,msg,action='',ic='food')=>`<article class="card empty"><span class="chip">${icon(ic)}</span><h2>${e(title)}</h2><p>${e(msg)}</p>${action}</article>`;
const loading='<div class="loading" role="status">Memuat data…</div>';
const fmt=d=>d?new Date(d+'T12:00:00').toLocaleDateString('id-ID',{day:'numeric',month:'short',year:'numeric'}):'—';
const today=()=>new Intl.DateTimeFormat('sv-SE',{timeZone:'Asia/Jakarta'}).format(new Date());
const val=(x,u='')=>x==null?'—':e(x)+' '+u;
let timer,gen=0,me,child,records=[],allergies=[],menus=[],page,metric='berat_badan',filter='semua',busy=false,detailGen=0;
function toast(t){clearTimeout(timer);$('#toast').textContent=t;timer=setTimeout(()=>$('#toast').textContent='',4400)}
function resetSession(t){sessionStorage.setItem('itsNotice',t);location.replace(root+'?renew='+Date.now())}
async function api(action,data={}){
 const res=await fetch(root+'/data/'+action,{method:'POST',headers:{'Content-Type':'application/json','Accept':'application/json','X-CSRF-TOKEN':$('meta[name=csrf-token]').content},body:JSON.stringify(data),cache:'no-store'});
 if(res.status===419||(signed&&res.status===401)){resetSession('Sesi berakhir. Silakan masuk lagi.');throw Error('Sesi berakhir.')}
 const json=await res.json().catch(()=>null);
 if(!res.ok||!json)throw Error(typeof json?.detail==='string'?json.detail:'Tidak dapat memuat data. Coba lagi.');
 return json;
}
function auth(register=false){
 app.innerHTML=`<div class="auth"><section class="intro"><div class="art"><img alt="" src="${e(logo)}"></div><h1>Langkah kecil hari ini,<br><span>cerita besar nanti.</span></h1><p>Catat pertumbuhan dan temukan inspirasi menu si kecil bersama ItsSumi.</p></section><main class="authmain"><div>${brand}<h1>${register?'Buat akun orang tua':'Selamat datang!'}</h1><p>${register?'Satu akun untuk website dan aplikasi Android.':'Masuk dengan akun ItsSumi milikmu.'}</p>
 ${form(register?'register':'login',(register?field('name','Nama lengkap','','text','required maxlength="255"'):'')+field('email','Email','','email','required autocomplete="email" maxlength="255"')+secret('password','Kata sandi',!register)+(register?secret('password_confirmation','Konfirmasi kata sandi')+'<small>Minimal 8 karakter dan maksimal 72 byte.</small>':''),register?'Daftar':'Masuk')}
 <p class="center">${register?'Sudah punya akun? '+btn('login','Masuk'):'Belum punya akun? '+btn('register','Daftar sekarang')}</p></div></main></div>`;
}
function openBox(title,html,recipeDetail=false,editorDetail=false){
 modal.classList.toggle('v263-detail',recipeDetail);
 modal.classList.toggle('v264-editor',editorDetail);
 modal.innerHTML=`<div class="bar"><h2 id="modalTitle">${e(title)}</h2>${btn('close','<span aria-label="Tutup">Tutup</span>','','close')}</div>${html}`;
 modal.setAttribute('aria-labelledby','modalTitle');if(!modal.open)modal.showModal();modal.scrollTop=0
}
const childButton=()=>btn('child',child?'Edit data anak':'Tambah data anak','soft',child?'edit':'plus');
const addMeasure=()=>btn('measure','Catat pengukuran','primary','plus');
const noChild=()=>empty('Yuk, lengkapi profil anak','Tambahkan data anak untuk mulai mencatat pertumbuhan dan melihat acuan gizi.',childButton(),'heart');
const labels={beranda:['Beranda','home'],menu:['Menu','food'],catatan:['Catatan','history'],profil:['Profil','profile']};
function shell(){
 app.innerHTML=`<aside>${brand}<nav>${Object.entries(labels).map(([id,[name,ic]])=>`<a href="#${id}" class="${id===(page==='rekomendasi'?'menu':page)?'on':''}" ${id===(page==='rekomendasi'?'menu':page)?'aria-current="page"':''}>${icon(ic)}${name}</a>`).join('')}</nav>${btn('logout','Keluar','','exit')}</aside>
 <main class="main"><div class="wrap"><div class="bar top"><h1>${page==='beranda'?'Halo, '+e(me.name.split(' ')[0])+'!':page==='rekomendasi'?'Rekomendasi menu':labels[page][0]}</h1><a class="pair" href="#profil"><b>${e(me.name)}</b><span class="avatar line" style="justify-content:center">${e(me.name[0].toUpperCase())}</span></a></div><div id="panel" class="stack">${loading}</div><p class="foot">ItsSumi · Informasi pertumbuhan dan menu bersifat edukatif. Konsultasikan hasil dengan tenaga kesehatan.</p></div></main>`;
}
function assessment(a){
 const summary=typeof a?.ringkasan==='string'?a.ringkasan.trim():'';
 if(!summary)return '<article class="card"><h2>Ringkasan pengukuran</h2><p>Ringkasan belum tersedia.</p></article>';
 return `<article class="card"><h2>Ringkasan pengukuran</h2><strong>${e(a.label)}</strong><p>${e(summary)}</p>${a.catatan?'<p>'+e(a.catatan)+'</p>':''}<small>${e(fmt(a.tanggal_pengukuran))}</small></article>`;
}
const nutrients=[['energi_kkal','Energi','kkal'],['protein_g','Protein','g'],['lemak_g','Lemak','g'],['karbohidrat_g','Karbohidrat','g'],['serat_g','Serat','g']];
function childAge(c){
 const birth=String(c?.tanggal_lahir||'').match(/^(\d{4})-(\d{2})-(\d{2})$/);
 if(!birth)return '—';
 const [y,m,d]=today().split('-').map(Number), month=(y-Number(birth[1]))*12+m-Number(birth[2])-(d<Number(birth[3])?1:0);
 if(month<0)return '—';
 return [month>=12?Math.floor(month/12)+' tahun':'',month<12||month%12?month%12+' bulan':''].filter(Boolean).join(' ');
}
const childGender=c=>c.jenis_kelamin==='L'?'Laki-laki':c.jenis_kelamin==='P'?'Perempuan':'—';
function childHero(c,latest,compact=false){
 const age=childAge(c);
 return `<section class="hero v26-hero ${compact?'v26-compact':''}">
 <div class="v26-identity"><span class="v26-avatar">${icon('profile')}</span><div><h2>${e(c.nama)}</h2><p>${e(age)} · ${e(childGender(c))}</p></div></div>
 ${compact?addMeasure():`<div class="v26-measures"><div><small>${icon('weight')} Berat badan</small><strong>${val(latest?.berat_badan,'kg')}</strong></div><div><small>${icon('height')} Tinggi badan</small><strong>${val(latest?.tinggi_badan,'cm')}</strong></div></div>
 <div class="v26-last">${icon('date')} ${latest?'Terakhir diukur '+e(fmt(latest.tanggal_pengukuran)):'Belum ada pengukuran'}</div>`}
 </section>`;
}
function akgCard(a){
 if(a?.child_id!==child.id||!Number.isInteger(a.usia_bulan))return unavailable(Error('Acuan gizi belum tersedia.'));
 const items=[['energi_kkal','Energi','kkal','⚡','gold'],['protein_g','Protein','g','P',''],['lemak_g','Lemak','g','L','gold'],['karbohidrat_g','Karbohidrat','g','K',''],['serat_g','Serat','g','S','mint'],['air_ml','Cairan','ml','A','mint']];
 return `<article class="card v26-akg"><div class="bar"><div><h2>Acuan gizi harian</h2><small>AKG · ${e(a.kategori_usia_nama)}</small></div><span class="tag">Per hari</span></div>
 <div class="v26-nutrients">${items.map(([k,t,u,ic,cls])=>`<div class="v26-nutrient"><span class="chip ${cls}">${ic}</span><span>${t}</span><strong>${Number.isFinite(a[k])?a[k].toLocaleString('id-ID')+' '+u:'—'}</strong></div>`).join('')}</div>
 <details><summary>Tentang acuan gizi</summary><p>${e(a.catatan||'Acuan kelompok usia.')}</p><small>${e(a.sumber)}</small></details></article>`;
}
const unavailable=x=>`<article class="card"><p>${e(x.message)}</p>${btn('reload','Coba lagi')}</article>`;
function dashboard(akg){
 const latest=records[0];
 return `<div class="v26-home"><div class="stack">${childHero(child,latest)}
 <a class="primary v26-recommend" href="#rekomendasi">${icon('food')} Rekomendasi menu ${icon('arrow')}</a>
 <div class="v26-quick">${addMeasure()}<a class="soft" href="#profil">${icon('edit')} Edit profil anak</a></div></div>
 ${akg instanceof Error?unavailable(akg):akgCard(akg)}</div>`;
}
let historyYear='',historyMonth='',historyLimit=5,historyChildId=null;
const monthNames=['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
function shownHistory(){
 return records.filter(r=>{
  const d=String(r.tanggal_pengukuran||'');
  return (!historyYear||d.slice(0,4)===historyYear)&&(!historyMonth||d.slice(5,7)===historyMonth);
 }).sort((a,b)=>String(b.tanggal_pengukuran).localeCompare(String(a.tanggal_pengukuran))||Number(b.id)-Number(a.id));
}
function historyFilters(){
 const years=[...new Set(records.map(r=>String(r.tanggal_pengukuran||'').slice(0,4)).filter(v=>/^\d{4}$/.test(v)))].sort().reverse();
 if(historyYear&&!years.includes(historyYear))historyYear='';
 return `<div class="v26-filters"><label>Tahun<select id="historyYear"><option value="">Semua tahun</option>${years.map(y=>`<option value="${e(y)}" ${historyYear===y?'selected':''}>${e(y)}</option>`).join('')}</select></label>
 <label>Bulan<select id="historyMonth"><option value="">Semua bulan</option>${monthNames.map((m,i)=>{const v=String(i+1).padStart(2,'0');return `<option value="${v}" ${historyMonth===v?'selected':''}>${m}</option>`}).join('')}</select></label></div>`;
}
function plot(){
 const chart=$('#chart');if(!chart)return;
 const dat=shownHistory().filter(x=>x[metric]!=null&&Number.isFinite(Number(x[metric]))&&Number(x[metric])>0).slice(0,12).reverse();
 const values=dat.map(x=>Number(x[metric])),unit=metric==='berat_badan'?'kg':'cm';
 chart.innerHTML=`<div class="bar"><h2>Grafik pertumbuhan</h2>${historyFilters()}</div>
 <div class="v26-metrics">${['berat_badan','tinggi_badan'].map((v,i)=>btn('metric',i?'Tinggi badan':'Berat badan','tab '+(metric===v?'on':''),i?'height':'weight',v)).join('')}</div><div id="plotBody"></div>`;
 const body=chart.querySelector('#plotBody');
 if(!dat.length){body.innerHTML='<p class="v26-no-data">Belum ada pengukuran pada periode ini.</p>';return}
 const spread=Math.max(...values)-Math.min(...values),pad=Math.max(spread*.18,unit==='kg'?1:2);
 const lo=Math.max(0,Math.min(...values)-pad),hi=Math.max(...values)+pad;
 const ys=Array.from({length:5},(_,i)=>hi-(hi-lo)*i/4), pts=values.map((v,i)=>[values.length===1?275:58+i*415/(values.length-1),24+(hi-v)*132/(hi-lo)]);
 body.innerHTML=`<div class="bar v26-selected" aria-live="polite"><strong id="plotValue"></strong><span id="plotDate"></span></div>
 <div class="chart"><svg viewBox="0 0 505 194" role="group" aria-label="Tren pengukuran">
 <defs><linearGradient id="shade" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#6382fc" stop-opacity=".22"/><stop offset="1" stop-color="#6382fc" stop-opacity=".01"/></linearGradient></defs>
 ${ys.map((v,i)=>`<path d="M58 ${24+i*33}H485" stroke="#dce5f6"/><text x="48" y="${28+i*33}" text-anchor="end" font-size="10" fill="#61718a">${v.toLocaleString('id-ID',{maximumFractionDigits:1})}</text>`).join('')}
 <polygon points="${pts[0][0]},156 ${pts.join(' ')} ${pts.at(-1)[0]},156" fill="url(#shade)"/><polyline points="${pts.join(' ')}" fill="none" stroke="#4764db" stroke-width="3"/>
 ${pts.map(([x,y],i)=>`<circle cx="${x}" cy="${y}" r="5" tabindex="0" role="button" aria-label="${e(fmt(dat[i].tanggal_pengukuran))} ${values[i]} ${unit}" data-point="${i}" stroke="white" stroke-width="2" fill="#405bcd"/>${i===0||i===pts.length-1||((pts.length<=6)&&i%2===0)?`<text x="${x}" y="177" text-anchor="middle" font-size="10" fill="#61718a">${e(fmt(dat[i].tanggal_pengukuran))}</text>`:''}`).join('')}</svg></div>
 <small>${dat.length} pengukuran ditampilkan. Pilih titik untuk melihat tanggal.</small>`;
 const show=i=>{body.querySelector('#plotValue').textContent=values[i].toLocaleString('id-ID')+' '+unit;body.querySelector('#plotDate').textContent=fmt(dat[i].tanggal_pengukuran)};
 show(dat.length-1);body.querySelectorAll('circle').forEach(el=>['focus','click','mouseenter'].forEach(ev=>el.addEventListener(ev,()=>show(+el.dataset.point))));
}
function historyList(){
 const rows=shownHistory(),list=$('#historyList');if(!list)return;
 list.innerHTML=`<div class="bar"><h2>Riwayat pengukuran</h2><small>${rows.length} catatan</small></div>${rows.length?`<div class="v26-timeline">${rows.slice(0,historyLimit).map(r=>`<article class="card v26-record"><div class="bar"><div><strong>${e(fmt(r.tanggal_pengukuran))}</strong>${r.id===records[0]?.id?'<span class="tag">Terbaru</span>':''}<div class="line v26-record-values"><span>${icon('weight')}${val(r.berat_badan,'kg')}</span><span>${icon('height')}${val(r.tinggi_badan,'cm')}</span></div>${r.tempat_pengukuran?`<small>${e(r.tempat_pengukuran)}</small>`:''}</div>${btn('measure','Koreksi','soft','edit',r.id)}</div></article>`).join('')}</div>${rows.length>historyLimit?btn('morehistory','Lihat lainnya','soft'):''}`:'<article class="card empty"><p>Belum ada catatan pada periode ini.</p></article>'}`;
}
function historyPage(){
 if(historyChildId!==child.id){historyChildId=child.id;historyYear='';historyMonth='';historyLimit=5;metric='berat_badan'}
 return `<div class="stack">${childHero(child,records[0],true)}<article class="card" id="chart"></article><div class="stack" id="historyList"></div></div>`;
}
// 26.4: data anak didahulukan; akun orang tua tetap dapat dibuka tanpa profil anak.
let profileAllergyIssue='';
function validAllergenList(list){
 return Array.isArray(list)&&list.every(a=>Number.isInteger(a?.id)&&a.id>0&&typeof a.nama==='string'&&a.nama.trim())&&new Set(list.map(a=>a.id)).size===list.length;
}
function profile(){
 const hasChild=validChild(child);
 const childPanel=hasChild?`<section class="hero v26-hero v264-child"><div class="v264-identity-line"><div class="v26-identity"><span class="v26-avatar">${icon('profile')}</span><div><h2>${e(child.nama)}</h2><p>${e(childAge(child))}</p></div></div>${btn('child','Edit','soft','edit')}</div>
 <div class="v264-identity-grid"><div><small>Tanggal lahir</small><strong>${e(fmt(child.tanggal_lahir))}</strong></div><div><small>Jenis kelamin</small><strong>${e(childGender(child))}</strong></div></div></section>`:
 empty('Profil anak belum tersedia','Tambahkan profil anak untuk mulai menggunakan rekomendasi menu dan catatan pertumbuhan.',btn('child','Tambah profil anak','primary','plus'),'profile');
 const allergyPanel=hasChild?`<article class="card v264-allergies"><div class="bar"><h2 class="v264-heading">${icon('heart')} Alergi makanan</h2>${btn('allergies','Edit','soft','edit')}</div>
 ${profileAllergyIssue?`<p class="notice">${e(profileAllergyIssue)}</p>`:allergies.length?`<div class="v264-tags">${allergies.map(a=>'<span class="tag">'+e(a.nama)+'</span>').join('')}</div><small>Digunakan untuk menyaring rekomendasi menu anak.</small>`:'<p>Belum ada alergi tercatat.</p><small>Periksa daftar alergi sebelum meminta rekomendasi.</small>'}</article>`:'';
 return `<div class="v264-profile"><div class="stack">${childPanel}${allergyPanel}</div>
 <div class="stack v264-account"><h2>Akun orang tua</h2><article class="card"><div class="v264-account-row"><span class="chip v264-account-avatar">${icon('profile')}</span><div class="v264-account-copy"><strong>${e(me.name)}</strong><small>${e(me.email)}</small></div>${btn('profile','Edit','soft','edit')}</div>
 ${btn('password','<span>Ubah kata sandi</span>'+icon('arrow'),'v264-password-link','lock')}</article>
 <button type="button" class="card v264-logout" data-act="logout">${icon('exit')} Keluar dari akun</button></div></div>`;
}
const photo=m=>`<div class="photo">${icon('food')}${m.foto_path?`<img loading="lazy" src="${e(root)}/menu/${Number(m.id)}/foto" alt="${e(recipeTitle(m.nama))}">`:''}</div>`;
// 26.2: katalog umum dan rekomendasi dipisahkan.
const validChild=c=>Number.isInteger(c?.id)&&c.id>0;
const validMenu=m=>Number.isInteger(m?.id)&&m.id>0&&typeof m.nama==='string'&&m.nama.trim()&&['utama','selingan'].includes(m.jenis_menu);
const recipeTitle=name=>String(name??'').replace(/\s*(?:\[USDA\]\s*)?\(\d+\s*[-–]\s*\d+\s*bulan\)\s*$/i,'').trim()||String(name??'');
const numberText=(v,unit='')=>Number.isFinite(v)&&v>=0?v.toLocaleString('id-ID',{maximumFractionDigits:2})+(unit?' '+unit:''):'—';
const typeLabel=m=>m.jenis_menu==='utama'?'Menu utama':'Selingan';
function ageText(months){
 return [months>=12?Math.floor(months/12)+' tahun':'',months<12||months%12?months%12+' bulan':''].filter(Boolean).join(' ');
}
function menuHero(age,action){
 return `<section class="hero v26-hero v26-menu-hero"><div class="v26-identity"><span class="v26-avatar">${icon('profile')}</span><div><h2>${e(child.nama)}</h2><p>${e(age)}</p></div></div>${action}</section>`;
}
function catalogCard(m){
 const age=Number.isInteger(m.usia_min_bulan)&&Number.isInteger(m.usia_max_bulan)?m.usia_min_bulan+'–'+m.usia_max_bulan+' bulan':m.kategori_usia_nama;
 const meta=[age,m.waktu_makan].filter(Boolean).join(' · ');
 return `<button type="button" class="card v262-catalog-card" data-act="detail" data-id="${m.id}">
 ${photo(m)}<div class="v262-card-copy"><h3>${e(recipeTitle(m.nama))}</h3><small>${e(meta)}</small><div class="v262-card-bottom"><span>${Number.isFinite(m.energi_kkal)?'<span class="v262-energy" aria-hidden="true">⚡</span> '+e(numberText(m.energi_kkal,'kkal')):'Lihat resep'}</span>${icon('arrow')}</div></div></button>`;
}
function menuTabs(value,action,all=false){
 const types=all?[['semua','Semua'],['utama','Menu utama'],['selingan','Selingan']]:[['utama','Menu utama'],['selingan','Selingan']];
 return types.map(([v,t])=>`<button type="button" class="tab ${value===v?'on':''}" data-act="${action}" data-id="${v}" aria-pressed="${value===v}">${t}</button>`).join('');
}
function catalog(){
 return `<div class="stack v262-menu">${menuHero(childAge(child),'<a class="primary" href="#rekomendasi">'+icon('food')+' Lihat rekomendasi anak</a>')}
 <section id="catalogBlock" class="stack"><div class="bar"><h2>Katalog resep</h2><small id="catalogCount" aria-live="polite"></small></div>
 <div class="v262-controls"><div id="filters" class="v262-tabs"></div><input type="search" id="search" aria-label="Cari menu" placeholder="Cari nama menu…" disabled></div>
 <p class="v262-hint">Katalog umum, belum disaring menurut usia dan alergi anak.</p>
 <div id="list" aria-live="polite">${loading}</div></section></div>`;
}
function filterMenus(){
 const filters=$('#filters'),list=$('#list'),search=$('#search'),count=$('#catalogCount');
 if(!filters||!list||!search||!count)return;
 filters.innerHTML=menuTabs(filter,'filter');
 const q=search.value.trim().toLocaleLowerCase('id-ID'),visible=menus.filter(m=>m.jenis_menu===filter&&recipeTitle(m.nama).toLocaleLowerCase('id-ID').includes(q));
 count.textContent=visible.length+' menu';
 list.innerHTML=visible.length?`<div class="v262-grid">${visible.map(catalogCard).join('')}</div>`:q?empty('Menu tidak ditemukan','Coba kata kunci lain.',btn('clear','Hapus pencarian','soft')):empty('Belum ada menu','Belum ada resep terbit dalam kategori ini.');
}
let recAllergens=null,recResult=null,recType='semua',recPending=false;
function recShell(){
 return `<div class="stack v262-menu"><a class="v262-back" href="#menu">← Kembali ke katalog</a><div id="recHeader">${menuHero(childAge(child),'')}</div><div id="recContent" class="stack" aria-live="polite">${loading}</div></div>`;
}
function recForm(){
 const names=recAllergens.map(a=>a.nama);
 return `<article class="card v262-confirm stack"><div><h2>Alergi ${e(child.nama)}</h2><div class="v262-allergen-list">${names.length?names.map(name=>'<span class="tag">'+e(name)+'</span>').join(''):'<p>Belum ada alergi tercatat.</p>'}</div></div>
 <p>Daftar ini sudah benar dan tidak ada alergi lain yang diketahui?</p><div class="v262-confirm-actions">${btn('confirmrec','Ya, lihat rekomendasi','primary','food')}<a class="soft" href="#profil">Belum yakin, periksa profil</a></div><div id="recError" class="error" role="alert"></div></article>`;
}
async function loadRec(n){
 recAllergens=null;recResult=null;recType='semua';recPending=false;
 $('#recHeader').innerHTML=menuHero(childAge(child),'');
 $('#recContent').innerHTML=loading;
 try{
  const list=await api('allergies',{child:child.id});
  if(n!==gen||page!=='rekomendasi')return;
  if(!Array.isArray(list)||list.some(a=>!Number.isInteger(a?.id)||a.id<=0||typeof a.nama!=='string')||new Set(list.map(a=>a.id)).size!==list.length)throw Error('Daftar alergi tidak valid.');
  recAllergens=list;$('#recContent').innerHTML=recForm();
 }catch(x){if(n===gen&&page==='rekomendasi')$('#recContent').innerHTML=unavailable(x)}
}
function contribution(m,k,t,u,i){
 const raw=m.kontribusi_akg_persen?.[k],pct=Number.isFinite(raw)&&raw>=0?raw:null;
 return `<div class="v262-contribution v262-n${i}"><span class="v262-nlabel"><i></i>${t}</span><span class="v262-amount">${e(numberText(m[k],u))}</span><span class="v262-track" aria-hidden="true">${pct===null?'':`<i style="width:${Math.min(100,pct)}%"></i>`}</span><strong>${pct===null?'—':e(numberText(pct)+'%')}</strong></div>`;
}
function recommendedCard(m){
 return `<article class="card v262-rec-card"><div class="v262-rec-top">${photo(m)}<div><h3>${e(recipeTitle(m.nama))}</h3><small>${typeLabel(m)} · ${e(numberText(m.porsi_gram,'g'))} per porsi</small></div></div>
 <div class="v262-contributions"><h3>Kontribusi per porsi terhadap AKG</h3>${nutrients.map(([k,t,u],i)=>contribution(m,k,t,u,i)).join('')}${nutrients.some(([k])=>!Number.isFinite(m.kontribusi_akg_persen?.[k])||m.kontribusi_akg_persen[k]<0)?'<small>— Persentase belum tersedia.</small>':''}</div>
 ${btn('detail','Lihat resep','primary','arrow',m.id)}</article>`;
}
function renderRec(){
 const result=recResult,node=$('#recContent');
 if(!node||!result)return;
 $('#recHeader').innerHTML=menuHero(ageText(result.usia_bulan),btn('recheck','Cek alergi','soft','heart'));
 if(result.status!=='berhasil'||!result.menus.length){
  node.innerHTML=empty('Rekomendasi belum tersedia',result.alasan||'Belum ada menu yang sesuai.',btn('recheck','Periksa kembali alergi','soft'),'food');return;
 }
 const types=new Set(result.menus.map(m=>m.jenis_menu)),visible=result.menus.filter(m=>recType==='semua'||m.jenis_menu===recType);
 node.innerHTML=`<div class="bar"><h2>Rekomendasi untuk anak</h2><small>${visible.length} menu</small></div><p class="v262-hint">Persentase mengacu pada AKG kelompok usia. Periksa bahan dan alergen sebelum menyajikan.</p>
 ${types.size>1?`<div class="v262-tabs">${menuTabs(recType,'recfilter',true)}</div>`:''}
 <div class="v262-grid">${visible.map(recommendedCard).join('')}</div>`;
}
async function confirmRec(el){
 if(page!=='rekomendasi'||!validChild(child)||!recAllergens||recPending)return;
 const n=gen,childId=child.id,ids=recAllergens.map(a=>a.id);
 recPending=true;el.disabled=true;el.textContent='Memuat…';$('#recError').textContent='';
 try{
  const result=await api('recommend',{child:childId,allergy_confirmed:true,other_known_allergy:false,alergen_ids:ids});
  if(n!==gen||page!=='rekomendasi')return;
  if(result?.child_id!==childId||!Number.isInteger(result.usia_bulan)||result.usia_bulan<0||result.usia_bulan>59||typeof result.status!=='string'||!Array.isArray(result.menus)||result.menus.some(m=>!validMenu(m))||(result.status==='berhasil'&&(!result.menus.length||result.usia_bulan<6))||(result.status!=='berhasil'&&result.menus.length))throw Error('Respons rekomendasi tidak valid. Muat ulang dan coba lagi.');
  recResult=result;recType='semua';renderRec();
 }catch(x){if(n===gen&&page==='rekomendasi')$('#recError').textContent=x.message}
 finally{if(n===gen){recPending=false;el.disabled=false;el.innerHTML=icon('food')+' Ya, lihat rekomendasi'}}
}
// 26.3: detail resep. Semua nilai bahan/gizi tetap dari API.
const recipeText=x=>typeof x==='string'?x.trim():'';
const usdaRecipeCopy={
 'Nasi Beras Merah dengan Ayam dan Sayuran':['Nasi merah berbumbu dengan ayam panggang, paprika, dan tomat.','Periksa label kaldu, minyak semprot, dan bumbu.'],
 'Nasi Kacang Tunggak dan Sayuran':['Nasi merah dengan kacang tunggak dan sayuran.','Periksa seledri, kaldu, dan bumbu kemasan.'],
 'Roti Mini Isi Salad Telur':['Roti mini dengan isian salad telur dan sayur.','Juga mengandung mustard dan seledri. Periksa label roti dan mayones.'],
 'Panekuk Panggang dengan Pir Berbumbu':['Panekuk panggang dengan pir berbumbu.','Periksa premiks untuk susu, telur, dan kedelai.']
};
function recipeCopy(m){
 const known=Object.hasOwn(usdaRecipeCopy,recipeTitle(m.nama))&&/\[USDA\]|DRAFT USDA-/i.test(m.nama+' '+recipeText(m.deskripsi));
 const desc=recipeText(m.deskripsi).split(/\n\s*Foto referensi\s*:/i)[0].trim();
 // Hanya metadata impor yang disembunyikan, bukan deskripsi biasa.
 return {intro:/^DRAFT\b/i.test(desc)?(known?usdaRecipeCopy[recipeTitle(m.nama)][0]:''):desc,
 warning:known?usdaRecipeCopy[recipeTitle(m.nama)][1]:'Periksa semua bahan dan label kemasan.'};
}
function recipeYield(m){
 const matches=[];
 // Hanya gunakan takaran eksplisit. Jangan menebak dari berat per porsi.
 const pattern=/(?:\b(?:bahan|resep|takaran|prosedur sumber)\s+untuk\s+(\d+)\s+porsi\b|\bbahan\s*=\s*satu resep\s*\(\s*(\d+)\s+porsi\b)/gi;
 for(const text of [recipeText(m.deskripsi),recipeText(m.cara_membuat)]){
  for(const match of text.matchAll(pattern)){const n=Number(match[1]||match[2]);if(Number.isSafeInteger(n)&&n>0)matches.push(n)}
 }
 const unique=[...new Set(matches)];return unique.length===1?unique[0]:null;
}
function recipeSteps(m){
 let text=recipeText(m.cara_membuat).replace(/\r\n?/g,'\n');
 if(recipeYield(m))text=text.replace(/^Ringkasan prosedur sumber untuk \d+ porsi \(bukan instruksi porsi individu\)\.\s*/i,'');
 if(!text)return [];
 // Preserve numbered steps and wrapped lines. Decimal numbers are not markers.
 const numbered=text.match(/^\s*1[.)]\s+/);
 if(numbered)return text.split(/\n+(?=\s*\d+[.)]\s+)|(?<=[.!?])\s+(?=\d+[.)]\s+)/).map(x=>x.replace(/^\s*\d+[.)]\s+/,'').trim()).filter(Boolean);
 const lines=text.split(/\n+/).map(x=>x.trim()).filter(Boolean);
 if(lines.length>1)return lines.map(x=>x.replace(/^[-•]\s+/,''));
 // Only separate complete sentences; keep amounts, temperatures and
 // short abbreviations together. No rewriting or new cooking instructions.
 const chunks=[];let start=0;
 for(const hit of text.matchAll(/[.!?]\s+(?=[A-ZÀ-ÖØ-Þ])/g)){
  const tail=text.slice(start,hit.index);
  if(/(?:\b(?:sdt|sdm|tsk|g|kg|ml|gr|lt|no|hal|dr|dll|dsb|dst|mis|menit)|\b[A-Za-z])$/i.test(tail))continue;
  chunks.push(text.slice(start,hit.index+1).trim());start=hit.index+hit[0].length;
 }
 chunks.push(text.slice(start).trim());return chunks.filter(Boolean);
}
function recipeIngredients(m){
 if(!Array.isArray(m.bahan))return [];
 return m.bahan.filter(b=>typeof b?.nama_bahan==='string'&&b.nama_bahan.trim()).map((b,i)=>({...b,_index:i})).sort((a,b)=>(Number.isFinite(a.urutan)?a.urutan:a._index)-(Number.isFinite(b.urutan)?b.urutan:b._index)||a._index-b._index);
}
function recipeAmount(b){
 const unit=recipeText(b.satuan),measure=unit.toLowerCase()==='gram'?'g':unit;
 return Number.isFinite(b.jumlah)&&b.jumlah>=0?[numberText(b.jumlah),measure].filter(Boolean).join(' '):(measure?'— '+measure:'—');
}
function recipe(m){
 const {intro,warning}=recipeCopy(m),count=recipeYield(m),items=recipeIngredients(m),steps=recipeSteps(m);
 const allergens=Array.isArray(m.alergen)?m.alergen.map(a=>recipeText(a?.nama)).filter(Boolean):null;
 const alertTitle=allergens===null?'Informasi alergen belum tersedia':allergens.length?'Alergen tercatat: '+allergens.join(', '):'Alergen belum tercatat';
 const age=Number.isInteger(m.usia_min_bulan)&&Number.isInteger(m.usia_max_bulan)?m.usia_min_bulan+'–'+m.usia_max_bulan+' bulan':recipeText(m.kategori_usia_nama);
 const tags=[age,Number.isFinite(m.durasi_menit)&&m.durasi_menit>0?numberText(m.durasi_menit,'menit'):'',recipeText(m.waktu_makan)||typeLabel(m),recipeText(m.tekstur)?'Tekstur '+m.tekstur:''].filter(Boolean);
 return `<div class="v263-body stack" id="recipeDetail">
 <section class="card v263-summary"><div class="v263-summary-top">${photo(m)}<div class="v263-summary-copy"><h3>${e(recipeTitle(m.nama))}</h3>${Number.isFinite(m.energi_kkal)?'<strong class="v263-energy">'+e(numberText(m.energi_kkal,'kkal'))+' per porsi</strong>':''}${Number.isFinite(m.porsi_gram)?'<small>±'+e(numberText(m.porsi_gram,'g'))+' per porsi</small>':''}</div></div>
 ${intro?'<p class="v263-intro">'+e(intro)+'</p>':''}<div class="v263-tags">${tags.map(t=>'<span class="tag">'+e(t)+'</span>').join('')}</div></section>
 <div class="v263-allergy"><span class="v263-info" aria-hidden="true">i</span><div><strong>${e(alertTitle)}</strong><p>Daftar bisa belum lengkap. ${e(warning)}</p></div></div>
 <div class="v263-tabs" aria-label="Bagian resep">${[['bahan','Bahan'],['masak','Cara masak'],['gizi','Gizi']].map(([v,t],i)=>`<button type="button" class="tab ${i===0?'on':''}" data-act="recipetab" data-id="${v}" aria-pressed="${i===0}" aria-controls="v263-${v}">${t}</button>`).join('')}</div>
 <section class="card v263-pane" id="v263-bahan" data-recipe-pane="bahan"><h3>Bahan-bahan</h3>${count?'<p class="v263-yield">Takaran untuk '+count+' porsi</p>':'<small>Takaran mengikuti resep; jumlah porsi belum dapat dipastikan.</small>'}
 ${items.length?`<div class="v263-checkhead"><small id="v263-count" aria-live="polite">0 dari ${items.length} siap</small>${btn('recipeall','Pilih semua')}</div><progress id="v263-progress" max="${items.length}" value="0" aria-label="Bahan siap"></progress>
 <div class="v263-ingredients">${items.map(b=>`<label class="v263-ingredient"><input type="checkbox" data-recipe-check><span class="v263-ingredient-name">${e(b.nama_bahan)}</span><strong>${e(recipeAmount(b))}</strong></label>`).join('')}</div>`:'<p class="v263-empty">Bahan belum tersedia.</p>'}</section>
 <section class="card v263-pane" id="v263-masak" data-recipe-pane="masak" hidden><h3>Cara memasak</h3>${steps.length?`<ol class="v263-steps">${steps.map(t=>'<li>'+e(t)+'</li>').join('')}</ol>`:'<p class="v263-empty">Cara memasak belum tersedia.</p>'}</section>
 <section class="card v263-pane" id="v263-gizi" data-recipe-pane="gizi" hidden><h3>Gizi per porsi</h3>${Number.isFinite(m.porsi_gram)?'<small>Berat sekitar '+e(numberText(m.porsi_gram,'g'))+'</small>':''}<div class="v263-nutrition">${nutrients.map(([k,t,u],i)=>`<div class="v263-nutrition-row v262-n${i}"><span class="v262-nlabel"><i></i>${t}</span><strong>${e(numberText(m[k],u))}</strong></div>`).join('')}</div>${nutrients.some(([k])=>!Number.isFinite(m[k])||m[k]<0)?'<small>— Data belum tersedia.</small>':''}</section></div>`;
}
function recipeChecklist(){
 const detail=modal.querySelector('#recipeDetail');if(!modal.open||!detail)return;
 const checks=[...detail.querySelectorAll('[data-recipe-check]')],ready=checks.filter(c=>c.checked).length;
 if(!checks.length)return;
 detail.querySelector('#v263-count').textContent=ready+' dari '+checks.length+' siap';
 detail.querySelector('#v263-progress').value=ready;
 detail.querySelector('[data-act="recipeall"]').textContent=ready===checks.length?'Batalkan':'Pilih semua';
}
function recipeTab(id){
 const detail=modal.querySelector('#recipeDetail');if(!modal.open||!detail||!['bahan','masak','gizi'].includes(id))return;
 detail.querySelectorAll('[data-recipe-pane]').forEach(el=>el.hidden=el.dataset.recipePane!==id);
 detail.querySelectorAll('[data-act="recipetab"]').forEach(el=>{const active=el.dataset.id===id;el.classList.toggle('on',active);el.setAttribute('aria-pressed',String(active))});
}
function recipeAll(){
 const detail=modal.querySelector('#recipeDetail');if(!modal.open||!detail)return;
 const checks=[...detail.querySelectorAll('[data-recipe-check]')],checked=!checks.every(c=>c.checked);
 checks.forEach(c=>c.checked=checked);recipeChecklist();
}
async function all(key,params,limit){
 let arr=[];for(let offset=0;;offset+=limit){const chunk=await api(key,{...params,limit,offset});if(!Array.isArray(chunk))throw Error('Daftar data tidak valid.');arr.push(...chunk);if(chunk.length<limit)return arr;}
}
async function render(){
 if(!signed){auth(location.hash==='#daftar');return}
 const n=++gen;++detailGen;modal.close();page=location.hash==='#rekomendasi'?'rekomendasi':Object.hasOwn(labels,location.hash.slice(1))?location.hash.slice(1):'beranda';
 app.innerHTML=loading;window.scrollTo(0,0);
 try{
  const user=await api('me');if(n!==gen)return;me=user;shell();
  const rows=await api('children');if(n!==gen)return;child=rows[0];const data={child:child?.id};
  let html;
  if(page==='menu'||page==='rekomendasi'){
   menus=[];filter='utama';
   if(!validChild(child)){$('#panel').innerHTML=empty('Lengkapi data anak','Tambahkan profil anak untuk melihat katalog dan rekomendasi menu.',btn('child','Tambah data anak','soft','plus'),'heart');return}
   if(page==='rekomendasi'){$('#panel').innerHTML=recShell();await loadRec(n);return}
   $('#panel').innerHTML=catalog();
   try{
    const list=await all('menus',{},100);if(n!==gen)return;
    if(!list.every(validMenu))throw Error('Daftar menu tidak valid.');
    menus=list;$('#search').disabled=false;$('#search').oninput=filterMenus;filterMenus();
   }catch(x){if(n===gen)$('#list').innerHTML=unavailable(Error('Katalog gagal dimuat. '+x.message))}
   return;
  }
  else if(page==='profil'){
   profileAllergyIssue='';allergies=[];
   if(validChild(child)){
    const list=await api('allergies',data).catch(()=>null);if(n!==gen)return;
    if(validAllergenList(list))allergies=list;else profileAllergyIssue='Daftar alergi belum dapat dimuat. Coba buka kembali.';
   }
   html=profile()
  }
  else if(!child)html=noChild();
  else{
   const history=page==='catatan'?await all('growth',data,200):await api('growth',{...data,limit:12});
   if(n!==gen)return;records=history;
   if(page==='catatan')html=historyPage();
   else{
    const akg=await api('akg',data).catch(x=>x);
    if(n!==gen)return;html=dashboard(akg);
   }
  }
  $('#panel').innerHTML=html;if(page==='catatan'){plot();historyList()}
 }catch(x){if(n===gen)($('#panel')||app).innerHTML=unavailable(x)}
}
const hidden=(key,v)=>`<input type="hidden" name="${key}" value="${e(v)}">`;
function editor(key,content,label){
 return `<form class="v264-form" data-form="${key}"><div class="v264-form-content stack">${content}</div><div class="v264-footer"><div class="error" role="alert"></div><button type="submit" class="primary">${label}</button></div></form>`;
}
function openEditor(title,key,content,label){
 ++detailGen;openBox(title,editor(key,content,label),false,true);
}
function formSection(title,ic,content){
 return `<section class="card v264-form-card stack"><h3 class="v264-heading">${icon(ic)} ${title}</h3>${content}</section>`;
}
function formChild(c){
 return `<section class="hero v26-hero v264-form-child"><div class="v26-identity"><span class="v26-avatar">${icon('profile')}</span><div><h2>${e(c.nama)}</h2><p>${e(childAge(c))} · ${e(childGender(c))}</p></div></div></section>`;
}
function radioChoices(name,label,options,value='',required=true){
 return `<fieldset class="v264-choice-group"><legend>${label}</legend><div class="v264-choices">${options.map(([k,t])=>`<label class="v264-choice"><input type="radio" name="${name}" value="${e(k)}"${value===k?' checked':''}${required?' required':''}><span>${e(t)}</span></label>`).join('')}</div></fieldset>`;
}
function childForm(){
 const editing=validChild(child),c=editing?child:{};
 openEditor(editing?'Edit data anak':'Tambah profil anak',editing?'edit':'create',
 formSection('Data anak','profile',hidden('child',c.id)+field('nama','Nama anak *',c.nama,'text','required maxlength="150"')+
 field('tanggal_lahir','Tanggal lahir *',c.tanggal_lahir,'date','required max="'+today()+'"')+
 radioChoices('jenis_kelamin','Jenis kelamin *',[['L','Laki-laki'],['P','Perempuan']],c.jenis_kelamin)+
 '<small>Usia dihitung otomatis dari tanggal lahir (0–59 bulan).</small>'),'Simpan data anak');
}
function measurement(id){
 if(!validChild(child))throw Error('Tambahkan profil anak terlebih dahulu.');
 const r=id?records.find(x=>x.id===id):{};
 if(!r||(id&&r.child_id!=null&&r.child_id!==child.id))throw Error('Pengukuran tidak tersedia. Muat ulang Catatan.');
 const place=field('tempat_pengukuran','Tempat pengukuran (opsional)',r.tempat_pengukuran,'text','maxlength="150" list="v264-facilities" placeholder="Pilih atau tulis tempat"')+
 '<datalist id="v264-facilities"><option value="Posyandu"><option value="Puskesmas"><option value="Rumah"><option value="Dokter Anak"></datalist>';
 openEditor(id?'Koreksi pengukuran':'Catat pengukuran',id?'correct':'measure',
 hidden('child',child.id)+hidden('id',id)+formChild(child)+
 formSection('Hasil pengukuran','height',field('tanggal_pengukuran','Tanggal pengukuran *',r.tanggal_pengukuran||today(),'date',`required min="${e(child.tanggal_lahir)}" max="${today()}"`)+
 '<div class="fields">'+field('berat_badan','Berat badan (kg) *',r.berat_badan,'number','required min="0.01" max="9999.99" step="0.01" inputmode="decimal" placeholder="0,0"')+
 field('tinggi_badan','Panjang/tinggi badan (cm) *',r.tinggi_badan,'number','required min="0.01" max="9999.99" step="0.01" inputmode="decimal" placeholder="0,0"')+'</div>'+
 radioChoices('posisi_pengukuran','Posisi saat diukur *',[['terlentang','Terlentang'],['berdiri','Berdiri']],r.posisi_pengukuran)+
 '<small>Pilih sesuai posisi anak saat diukur.</small>')+formSection('Tempat pengukuran','profile',place),'Simpan pengukuran');
}
function allergiesEditor(options,saved){
 if(!validAllergenList(options)||!options.length||!validAllergenList(saved)||saved.some(a=>!options.some(x=>x.id===a.id)))throw Error('Daftar alergi belum lengkap. Coba lagi nanti.');
 return formChild(child)+formSection('Alergi makanan','heart',
 hidden('child',child.id)+'<p>Pilih alergi makanan yang diketahui.</p><div class="v264-choices v264-allergy-choices">'+
 options.map(x=>`<label class="v264-choice"><input type="checkbox" name="ids" value="${x.id}"${saved.some(y=>y.id===x.id)?' checked':''}><span>${e(x.nama)}</span></label>`).join('')+
 `</div><label class="check v264-empty-allergy" id="v264-empty-allergy"${saved.length?' hidden':''}><input type="checkbox" name="confirm_empty" value="1"${saved.length?' disabled':' required'}>Simpan daftar alergi kosong</label><small>Daftar kosong berarti belum ada alergi tercatat.</small>`);
}
function syncEmptyAllergy(f){
 if(!f||f.dataset.form!=='saveallergies')return;
 const hasSelection=!!f.querySelector('input[name="ids"]:checked'),label=f.querySelector('#v264-empty-allergy'),box=f.querySelector('input[name="confirm_empty"]');
 label.hidden=hasSelection;box.disabled=hasSelection;box.required=!hasSelection;box.checked=false;
}
function validDate(d){
 if(typeof d!=='string'||!/^\d{4}-\d{2}-\d{2}$/.test(d))return false;
 const t=new Date(d+'T00:00:00Z');return Number.isFinite(t.getTime())&&t.toISOString().slice(0,10)===d;
}
function childMonths(d){
 if(!validDate(d))return null;
 const [y,m,day]=today().split('-').map(Number),[by,bm,bd]=d.split('-').map(Number);
 return (y-by)*12+m-bm-(day<bd?1:0);
}
function checkedFormData(key,d,fd){
 if(['create','edit'].includes(key)){
  d.nama=String(d.nama??'').trim();
  if(!d.nama||d.nama.length>150)throw Error('Isi nama anak (maksimal 150 karakter).');
  const age=childMonths(d.tanggal_lahir);
  if(age===null||age<0||age>59||d.tanggal_lahir>today())throw Error('Tanggal lahir harus sesuai usia anak 0–59 bulan.');
  if(!['L','P'].includes(d.jenis_kelamin))throw Error('Pilih jenis kelamin anak.');
  if(key==='edit'&&(!validChild(child)||String(child.id)!==String(d.child)))throw Error('Profil anak berubah. Muat ulang halaman.');
  if(key==='create')delete d.child;
 }
 if(['register','profile'].includes(key)){
  d.name=String(d.name??'').trim();if(!d.name||d.name.length>255)throw Error('Isi nama orang tua (maksimal 255 karakter).');
 }
 if(['register','password'].includes(key)){
  if(d.password!==d.password_confirmation)throw Error('Konfirmasi kata sandi tidak sama.');
  if(typeof d.password!=='string'||[...d.password].length<8||new TextEncoder().encode(d.password).length>72)throw Error('Kata sandi harus minimal 8 karakter dan maksimal 72 byte.');
  if(key==='password'&&(!d.current_password||d.current_password===d.password))throw Error('Gunakan kata sandi baru yang berbeda dari kata sandi lama.');
 }
 if(['measure','correct','saveallergies'].includes(key)&&(!validChild(child)||String(child.id)!==String(d.child)))throw Error('Profil anak berubah. Muat ulang halaman.');
 if(key==='saveallergies'){
  d.alergen_ids=fd.getAll('ids').map(Number);
  if(d.alergen_ids.some(id=>!Number.isInteger(id)||id<=0)||new Set(d.alergen_ids).size!==d.alergen_ids.length||d.alergen_ids.length>100)throw Error('Pilihan alergi tidak valid.');
  if(!d.alergen_ids.length&&d.confirm_empty!=='1')throw Error('Konfirmasi daftar alergi kosong terlebih dahulu.');
  delete d.ids;delete d.confirm_empty;
 }
 if(key==='measure'||key==='correct'){
  if(!validDate(d.tanggal_pengukuran)||d.tanggal_pengukuran<child.tanggal_lahir||d.tanggal_pengukuran>today())throw Error('Tanggal pengukuran tidak valid.');
  for(const k of ['berat_badan','tinggi_badan']){
   const value=String(d[k]??'');
   if(!/^\d{1,4}(?:\.\d{1,2})?$/.test(value)||Number(value)<=0||Number(value)>9999.99)throw Error('Isi berat dan tinggi badan dengan angka positif, maksimal 2 desimal.');
  }
  if(!['terlentang','berdiri'].includes(d.posisi_pengukuran))throw Error('Pilih posisi anak saat diukur.');
  d.tempat_pengukuran=String(d.tempat_pengukuran??'').trim()||null;
  if(d.tempat_pengukuran?.length>150)throw Error('Tempat pengukuran maksimal 150 karakter.');
  if(key==='measure')delete d.id;
  else if(!records.some(r=>String(r.id)===String(d.id)))throw Error('Catatan pengukuran berubah. Muat ulang halaman.');
 }
 return d;
}
async function action(key,id,el){
 switch(key){
 case 'close':++detailGen;modal.close();return;
 case 'recipetab':recipeTab(id);return;
 case 'recipeall':recipeAll();return;
 case 'eye':{const input=el.previousElementSibling;input.type=input.type==='password'?'text':'password';el.setAttribute('aria-label',input.type==='text'?'Sembunyikan kata sandi':'Tampilkan kata sandi');return}
 case 'login':location.hash='masuk';return;
 case 'register':location.hash='daftar';return;
 case 'logout':openEditor('Keluar dari ItsSumi?','logout','<p>Sesi website di perangkat ini akan ditutup.</p>','Keluar');return;
 case 'profile':openEditor('Edit nama orang tua','profile',formSection('Akun orang tua','profile',field('name','Nama orang tua *',me.name,'text','required maxlength="255"')+'<div class="field">Email <span class="v264-readonly">'+e(me.email)+'</span></div>'),'Simpan nama');return;
 case 'password':openEditor('Ubah kata sandi','password',formSection('Kata sandi','lock',secret('current_password','Kata sandi lama *',true)+secret('password','Kata sandi baru *')+secret('password_confirmation','Ulangi kata sandi baru *')+'<small>Minimal 8 karakter, maksimal 72 byte. Setelah disimpan, masuk kembali di semua perangkat.</small>'),'Ubah kata sandi');return;
 case 'child':childForm();return;
 case 'measure':measurement(+id);return;
 case 'reload':await render();return;
 case 'metric':metric=id;plot();return;
 case 'morehistory':historyLimit+=5;historyList();return;
 case 'clear':$('#search').value='';filterMenus();return;
 case 'filter':if(['utama','selingan'].includes(id)){filter=id;filterMenus()}return;
 case 'recfilter':if(['semua','utama','selingan'].includes(id)){recType=id;renderRec()}return;
 case 'recheck':if(!recPending&&page==='rekomendasi')await loadRec(gen);return;
 case 'confirmrec':await confirmRec(el);return;
 }
 const seq=++detailGen;openBox('ItsSumi',loading);
 const show=(t,h)=>{if(seq===detailGen&&modal.open)openBox(t,h)};
 try{
  if(key==='assessment'){const a=await api(key,{child:child.id,id:+id});show('Hasil pengukuran',assessment(a));}
  if(key==='detail'){
   const m=await api(key,{id:+id});
   if(seq!==detailGen||!modal.open)return;
   if(!validMenu(m)||m.id!==+id)throw Error('Detail resep tidak valid. Coba lagi.');
   openBox('Detail resep',recipe(m),true);
  }
  if(key==='allergies'){
   if(!validChild(child))throw Error('Tambahkan profil anak terlebih dahulu.');
   const childId=child.id;
   const [options,saved]=await Promise.all([api('allergens'),api('allergies',{child:childId})]);
   if(seq!==detailGen||!modal.open||child?.id!==childId)return;
   openEditor('Edit alergi anak','saveallergies',allergiesEditor(options,saved),'Simpan alergi');
  }
 }catch(x){show('Belum berhasil',`<p role="alert">${e(x.message)}</p>`)}
}
document.addEventListener('change',ev=>{
 if(ev.target.matches?.('input[name="ids"]')&&ev.target.form?.dataset.form==='saveallergies'){syncEmptyAllergy(ev.target.form);return}
 if(ev.target.matches?.('[data-recipe-check]')){recipeChecklist();return}
 if(page!=='catatan')return;
 if(ev.target.id==='historyYear'){historyYear=ev.target.value;historyLimit=5;plot();historyList()}
 if(ev.target.id==='historyMonth'){historyMonth=ev.target.value;historyLimit=5;plot();historyList()}
});
document.addEventListener('error',ev=>{if(ev.target.matches?.('.photo img'))ev.target.remove()},true);
document.addEventListener('click',ev=>{
 const el=ev.target.closest('[data-act]');if(!el||busy)return;
 action(el.dataset.act,el.dataset.id,el).catch(x=>toast(x.message))
});
modal.addEventListener('cancel',ev=>{if(busy)ev.preventDefault();else ++detailGen});
document.addEventListener('submit',async ev=>{
 ev.preventDefault();if(busy)return;
 const f=ev.target,key=f.dataset.form;if(!key)return;const fd=new FormData(f),d=Object.fromEntries(fd),err=f.querySelector('.error'),submit=f.querySelector('button[type="submit"],button:not([type])');
 err.textContent='';busy=true;submit.disabled=true;
 const original=submit.textContent;submit.textContent='Memproses…';
 try{
  checkedFormData(key,d,fd);
  const res=await api(key,d);
  if(key==='logout'||key==='password'){resetSession(res.notice||'Kata sandi diperbarui. Silakan masuk lagi.');return}
  if(key==='login'||key==='register'){location.replace(root+'?masuk=1');return}
  modal.close();toast(key==='create'?'Profil tersimpan. Lengkapi alergi dan pengukuran anak.':'Perubahan tersimpan.');
  if(key==='create'){location.hash='profil';if(page==='profil')await render()}else await render();
 }catch(x){err.textContent=x instanceof TypeError?'Koneksi terputus. Periksa data sebelum mengulang.':x.message}
 finally{busy=false;submit.disabled=false;submit.textContent=original}
});
window.addEventListener('pageshow',ev=>{if(ev.persisted)location.reload()});
window.addEventListener('hashchange',render);
if(location.search)history.replaceState(null,'',root+location.hash);
render();
const notice=sessionStorage.getItem('itsNotice');if(notice){toast(notice);sessionStorage.removeItem('itsNotice')}

