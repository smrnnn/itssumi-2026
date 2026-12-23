<?php
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

function demand($ok, string $msg): void {
    if (!$ok) throw new RuntimeException($msg);
}
function matches($actual, $expected): bool {
    if ($expected === null) return $actual === null;
    if (is_int($expected) || is_float($expected)) {
        return $actual !== null && is_numeric($actual) && abs((float)$actual-(float)$expected)<0.00001;
    }
    return is_string($actual) && $actual === $expected;
}
function matchFields($row, array $expected): bool {
    foreach ($expected as $k=>$v) {
        if (!property_exists($row,$k) || !matches($row->$k,$v)) return false;
    }
    return true;
}
function matchIngredients($rows, array $expected): bool {
    if ($rows->count()!==count($expected)) return false;
    foreach ($rows as $i=>$row) {
        if (!matchFields($row,$expected[$i]+['urutan'=>$i+1])) return false;
    }
    return true;
}
function sortedNames(array $names): array {
    $names=array_values(array_unique($names)); sort($names,SORT_STRING); return $names;
}
function inspectAndUpdate(array $data, bool $apply): void {
    demand(DB::selectOne('SELECT DATABASE() AS db')->db==='itssumi','Database tujuan bukan itssumi.');
    demand(count($data)===23,'Dataset target tidak sesuai.');
    $allergens=DB::table('alergen')->pluck('id','nama')->all();
    $cats=DB::table('kategori_usia')->pluck('id','kode')->all();
    $beforeMenu=DB::table('menu_makanan')->count();
    $beforeActive=DB::table('menu_makanan')->where('aktif',1)->count();
    $beforeVerified=DB::table('menu_makanan')->where('terverifikasi',1)->count();
    $seen=[]; $planned=0; $skipped=0; $already=0; $bahan=0; $method=0; $gizi=0; $waktu=0;
    foreach ($data as $p) {
        $old=$p['before']; $name=$old['nama']; $updates=$p['changes'];
        demand(isset($cats[$p['kategori']]),'Kategori tidak ditemukan.');
        demand(!isset($seen[$name]),'Target ganda.'); $seen[$name]=1;
        foreach ($updates as $key=>$value) {
            demand(in_array($key,['deskripsi','cara_membuat','energi_kkal','protein_g','lemak_g','waktu_makan'],true),'Kolom pembaruan di luar izin.');
            demand($old[$key]===null || $key==='deskripsi','Tidak boleh menimpa data yang sudah ada.');
        }
        $old['kategori_usia_id']=(int)$cats[$p['kategori']];
        $new=array_replace($old,$updates);
        $oldBahan=$p['bahan_awal'];
        $newBahan=array_merge($oldBahan,$p['tambah_bahan']);
        $oldAllergy=sortedNames($p['alergen_awal']);
        $newAllergy=sortedNames(array_merge($oldAllergy,$p['tambah_alergen']));
        foreach ($newAllergy as $n) demand(isset($allergens[$n]),'Master alergen tidak ada: '.$n);
        $q=DB::table('menu_makanan')->where('nama',$name)
            ->where('kategori_usia_id',$old['kategori_usia_id'])
            ->where('usia_min_bulan',$old['usia_min_bulan'])
            ->where('usia_max_bulan',$old['usia_max_bulan']);
        if ($apply) $q->lockForUpdate();
        $rows=$q->get();
        if ($rows->count()!==1) { printf("LEWATI: %s (tidak unik/tidak ditemukan)\n",$name); $skipped++; continue; }
        $row=$rows->first(); $id=$row->id;
        $q=DB::table('bahan_menu')->where('menu_makanan_id',$id)->orderBy('urutan')->orderBy('id');
        if ($apply) $q->lockForUpdate();
        $currentBahan=$q->get();
        $q=DB::table('alergen_menu')->where('menu_makanan_id',$id);
        if ($apply) $q->lockForUpdate();
        $currentPivot=$q->get(['alergen_id']);
        $reverse=array_flip($allergens);
        $currentAllergy=[];
        foreach ($currentPivot as $a) $currentAllergy[]=$reverse[$a->alergen_id]??'__UNKNOWN__';
        $currentAllergy=sortedNames($currentAllergy);
        if (matchFields($row,$new) && matchIngredients($currentBahan,$newBahan) && $currentAllergy===$newAllergy) {
            printf("SUDAH: %s\n",$name); $already++; continue;
        }
        if (!matchFields($row,$old) || !matchIngredients($currentBahan,$oldBahan) || $currentAllergy!==$oldAllergy) {
            printf("LEWATI: %s (draft tidak sama dengan impor awal/ada edit pengguna)\n",$name); $skipped++; continue;
        }
        printf("%s: %s | %d bahan tambahan\n",$apply?'UPDATE':'PRATINJAU',$name,count($p['tambah_bahan']));
        if ($apply) {
            DB::table('menu_makanan')->where('id',$id)->update($updates+['updated_at'=>now()]);
            foreach ($p['tambah_bahan'] as $i=>$ingredient) {
                DB::table('bahan_menu')->insert($ingredient+['menu_makanan_id'=>$id,'urutan'=>count($oldBahan)+$i+1,'created_at'=>now(),'updated_at'=>now()]);
            }
            foreach (array_diff($newAllergy,$oldAllergy) as $n) {
                DB::table('alergen_menu')->insert(['menu_makanan_id'=>$id,'alergen_id'=>$allergens[$n],'created_at'=>now(),'updated_at'=>now()]);
            }
            $saved=DB::table('menu_makanan')->where('id',$id)->first();
            demand($saved && matchFields($saved,$new),'Pemeriksaan data/status akhir gagal; rollback.');
            demand(matchIngredients(DB::table('bahan_menu')->where('menu_makanan_id',$id)->orderBy('urutan')->orderBy('id')->get(),$newBahan),'Pemeriksaan bahan akhir gagal; rollback.');
            $actualNames=DB::table('alergen_menu')->join('alergen','alergen.id','=','alergen_menu.alergen_id')->where('alergen_menu.menu_makanan_id',$id)->pluck('alergen.nama')->all();
            demand(sortedNames($actualNames)===$newAllergy,'Pemeriksaan alergen akhir gagal; rollback.');
        }
        $planned++; $bahan+=count($p['tambah_bahan']);
        $method+=(int)isset($updates['cara_membuat']);
        $gizi+=(int)isset($updates['energi_kkal']);
        $waktu+=(int)isset($updates['waktu_makan']);
    }
    demand(DB::table('menu_makanan')->count()===$beforeMenu,'Jumlah menu berubah; rollback.');
    demand(DB::table('menu_makanan')->where('aktif',1)->count()===$beforeActive && DB::table('menu_makanan')->where('terverifikasi',1)->count()===$beforeVerified,'Status publikasi berubah; rollback.');
    printf("\nTarget diperbarui: %d\nSudah diterapkan: %d\nDilewati karena perubahan: %d\nTambahan bahan: %d\nTambahan cara membuat: %d\nTambahan energi/protein/lemak: %d\nTambahan waktu makan: %d\n",$planned,$already,$skipped,$bahan,$method,$gizi,$waktu);
    echo "PASS: Tidak ada menu baru, tidak ada publikasi otomatis.\n";
}
try {
    $data=json_decode(base64_decode('__DATA_BASE64__',true),true,512,JSON_THROW_ON_ERROR);
    demand(is_array($data),'Data tidak valid.');
    $apply=getenv('ITSSUMI_DRAFT_IMPORT')==='apply';
    if ($apply) {
        demand((int)DB::selectOne("SELECT GET_LOCK('itssumi_official_draft_import',10) AS got")->got===1,'Import lain sedang berjalan.');
        try { DB::transaction(fn()=>inspectAndUpdate($data,true),1); }
        finally { DB::selectOne("SELECT RELEASE_LOCK('itssumi_official_draft_import')"); }
        echo "PASS: Transaksi berhasil disimpan.\n";
    } else {
        inspectAndUpdate($data,false);
        echo "PASS: Pratinjau baca saja.\n";
    }
} catch (Throwable $e) {
    fwrite(STDERR,"STOP: ".($e instanceof Illuminate\Database\QueryException?'Database menolak operasi; transaksi dibatalkan. Periksa skema dan log lokal.':$e->getMessage())."\n");
    exit(1);
}
