<?php
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

function demand($condition, string $message): void {
    if (!$condition) { throw new RuntimeException($message); }
}
function fetchRows($query, bool $lock): array {
    if ($lock) { $query->lockForUpdate(); }
    return $query->get()->map(fn($r)=>(array)$r)->all();
}
function snapshot(int $id, bool $lock=false): array {
    $rows=fetchRows(DB::table('menu_makanan')->where('id',$id),$lock);
    demand(count($rows)===1, "Menu ID $id tidak ditemukan.");
    $m=$rows[0];
    $category=fetchRows(DB::table('kategori_usia')->where('id',$m['kategori_usia_id']),$lock);
    $ingredients=fetchRows(DB::table('bahan_menu')->where('menu_makanan_id',$id)->orderBy('urutan')->orderBy('id'),$lock);
    $pivot=fetchRows(DB::table('alergen_menu')->where('menu_makanan_id',$id)->orderBy('id'),$lock);
    $ids=array_column($pivot,'alergen_id');
    $allergens=fetchRows(DB::table('alergen')->whereIn('id',$ids)->orderBy('id'),$lock);
    return ['menu'=>$m,'kategori'=>$category,'bahan'=>$ingredients,'pivot'=>$pivot,'alergen'=>$allergens];
}
function fingerprint(array $snapshot): string {
    return hash('sha256',json_encode($snapshot,JSON_THROW_ON_ERROR));
}
function positive($x): bool {
    return is_numeric($x) && is_finite((float)$x) && $x>0;
}
function nonnegative($x): bool {
    return is_numeric($x) && is_finite((float)$x) && $x>=0;
}
function draft(array $m): bool {
    return !(bool)$m['aktif'] && !(bool)$m['terverifikasi']
        && $m['diverifikasi_pada']===null && $m['diverifikasi_oleh']===null
        && $m['catatan_verifikasi']===null;
}
function auditOne(array $s): array {
    $m=$s['menu'];
    $c=$s['kategori'][0]??[];
    $missing=[];
    foreach (['nama','cara_membuat','sumber_gizi','waktu_makan'] as $f) {
        if (trim((string)($m[$f]??''))==='') { $missing[]=$f; }
    }
    foreach (['porsi_gram','energi_kkal','protein_g','lemak_g','karbohidrat_g','serat_g'] as $f) {
        if (in_array($f,['porsi_gram','energi_kkal'],true)?!positive($m[$f]):!nonnegative($m[$f])) { $missing[]=$f; }
    }
    if (nonnegative($m['serat_g']) && nonnegative($m['karbohidrat_g']) && $m['serat_g']>$m['karbohidrat_g']) {
        $missing[]='serat_melebihi_karbohidrat';
    }
    if (!in_array($m['jenis_menu'],['utama','selingan'],true)) { $missing[]='jenis_menu'; }
    $a=$m['usia_min_bulan']; $b=$m['usia_max_bulan'];
    if ($a===null || $b===null || $a<6 || $a>$b || $b>59 || !$c
        || $a<$c['usia_min_bulan'] || $b>$c['usia_max_bulan']) { $missing[]='rentang_usia'; }
    $ranges=['lumat'=>[6,8],'cincang'=>[9,11],'keluarga'=>[12,59]];
    $r=$ranges[$m['tekstur']??'']??null;
    if (!$r || $a===null || $b===null || $a<$r[0] || $b>$r[1]) { $missing[]='tekstur'; }
    if (!$s['bahan']) { $missing[]='daftar_bahan'; }
    foreach ($s['bahan'] as $ingredient) {
        if (trim((string)$ingredient['nama_bahan'])==='' || !positive($ingredient['jumlah'])
            || trim((string)$ingredient['satuan'])==='') { $missing[]='takaran_bahan'; break; }
    }
    $photo='BELUM_ADA';
    $path=(string)($m['foto_path']??'');
    if ($path!=='') {
        if (str_starts_with($path,'menu-makanan/') && !str_contains($path,'..') && !str_contains($path,"\\") && !str_contains($path,"\0")) {
            $photo=Storage::disk('public')->exists($path)?'FILE_ADA':'FILE_TIDAK_ADA';
        } else { $photo='PATH_PERLU_DITINJAU'; }
    }
    $out=array_intersect_key($m,array_flip(['id','nama','jenis_menu','usia_min_bulan','usia_max_bulan','tekstur','waktu_makan','porsi_gram','energi_kkal','protein_g','lemak_g','karbohidrat_g','serat_g','aktif','terverifikasi','sumber_gizi','deskripsi','cara_membuat']));
    $out['kategori']=$c['kode']??'';
    $out['foto']=$photo;
    $out['bahan_count']=count($s['bahan']);
    $out['alergen_tercatat']=array_column($s['alergen'],'nama');
    $out['kekurangan_teknis']=$missing;
    $out['draft_bersih']=draft($m);
    $out['snapshot']=fingerprint($s);
    $out['bahan']=array_map(fn($b)=>array_intersect_key($b,array_flip(['nama_bahan','jumlah','satuan','urutan'])),$s['bahan']);
    return $out;
}
function review(array $entries, bool $apply): array {
    $fields=['porsi_gram','energi_kkal','protein_g','lemak_g','karbohidrat_g','serat_g'];
    demand(count($entries)>0 && count($entries)<=200,'Jumlah baris pengisian tidak valid.');
    $ids=[]; $result=[];
    foreach ($entries as $row) {
        $id=(int)$row['id'];
        demand($id>0 && !isset($ids[$id]),'ID menu tidak valid atau duplikat.');
        $ids[$id]=true;
        $s=snapshot($id,$apply);
        $m=$s['menu'];
        demand(draft($m),"Menu $id bukan draft bersih; tidak diubah.");
        demand(hash_equals(fingerprint($s),(string)$row['snapshot']),"Menu $id telah berubah. Ekspor ulang audit.");
        demand($row['konfirmasi']==='DATA_DITINJAU',"Menu $id belum dikonfirmasi.");
        $source=trim((string)$row['bukti_sumber']);
        $basis=trim((string)$row['basis_porsi']);
        demand(mb_strlen($source)>=10 && mb_strlen($source)<=2000 && mb_strlen($basis)>=10 && mb_strlen($basis)<=2000,"Bukti sumber/basis porsi $id belum lengkap.");
        $patch=$row['nilai'];
        demand(is_array($patch) && count($patch)>0,"Menu $id tidak mempunyai nilai baru.");
        foreach ($patch as $f=>$value) {
            demand(in_array($f,$fields,true),"Kolom tidak diizinkan.");
            demand($m[$f]===null,"Menu $id: $f sudah berisi; tidak boleh ditimpa.");
            demand(in_array($f,['porsi_gram','energi_kkal'],true)?positive($value):nonnegative($value),"Menu $id: $f tidak valid.");
            demand($value<=999999.99,"Menu $id: $f melebihi presisi skema.");
        }
        $combined=array_replace($m,$patch);
        if (nonnegative($combined['karbohidrat_g']) && nonnegative($combined['serat_g'])) {
            demand($combined['serat_g']<=$combined['karbohidrat_g'],"Menu $id: serat melebihi karbohidrat.");
        }
        $record='\n\nPelengkapan DRAFT — nilai baru: '.implode(', ',array_keys($patch)).'. Bukti: '.$source.'. Basis porsi: '.$basis.'. Data isian peninjau; belum merupakan verifikasi publikasi.';
        $desc=(string)$m['deskripsi'].str_replace('\\n',"\n",$record);
        if ($apply) {
            DB::table('menu_makanan')->where('id',$id)->update($patch+['deskripsi'=>$desc,'updated_at'=>now()]);
            $saved=(array)DB::table('menu_makanan')->where('id',$id)->first();
            demand(draft($saved),"Status menu $id berubah; rollback.");
            foreach ($patch as $f=>$value) {
                demand($saved[$f]!==null && abs((float)$saved[$f]-(float)$value)<0.001,"Nilai menu $id berubah; rollback.");
            }
        }
        $result[]=['id'=>$id,'nama'=>$m['nama'],'nilai'=>$patch];
    }
    return $result;
}
try {
    demand(DB::selectOne('SELECT DATABASE() AS db')->db==='itssumi','Database tujuan bukan itssumi.');
    $payload=json_decode(base64_decode('__PAYLOAD__',true),true,512,JSON_THROW_ON_ERROR);
    $mode=$payload['mode'];
    demand(in_array($mode,['audit','preview','apply'],true),'Mode tidak valid.');
    if ($mode!=='apply') { DB::statement('SET TRANSACTION READ ONLY'); }
    $out=DB::transaction(function() use($mode,$payload) {
        if ($mode==='audit') {
            $result=[];
            foreach (DB::table('menu_makanan')->orderBy('id')->pluck('id') as $id) {
                $result[]=auditOne(snapshot((int)$id));
            }
            return $result;
        }
        return review($payload['rows'],$mode==='apply');
    },1);
    echo json_encode($out,JSON_THROW_ON_ERROR|JSON_UNESCAPED_UNICODE|JSON_INVALID_UTF8_SUBSTITUTE);
} catch (Throwable $e) {
    fwrite(STDERR,'STOP: '.($e instanceof Illuminate\Database\QueryException?'Database menolak operasi. Periksa skema/container; tidak ada transaksi review yang diterapkan.':$e->getMessage()).PHP_EOL);
    exit(1);
}
