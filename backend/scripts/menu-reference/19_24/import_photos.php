<?php
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;

function demand($test, string $msg): void {
    if (!$test) { throw new RuntimeException($msg); }
}
function isDraft($m): bool {
    return !(bool)$m->aktif && !(bool)$m->terverifikasi
        && $m->diverifikasi_pada===null && $m->diverifikasi_oleh===null
        && $m->catatan_verifikasi===null;
}
function candidates(array $entries, bool $lock): array {
    $out=[];
    foreach ($entries as $e) {
        foreach ([[36,47],[48,59]] as [$a,$b]) {
            $name=$e['nama']." ($a-$b bulan)";
            $q=DB::table('menu_makanan')->where('nama',$name)->where('usia_min_bulan',$a)->where('usia_max_bulan',$b);
            if ($lock) { $q->lockForUpdate(); }
            $rows=$q->get();
            demand(count($rows)===1,"Menu tidak unik/tidak ditemukan: $name.");
            $m=$rows->first();
            demand(str_contains((string)$m->sumber_gizi,$e['recipe_url']),"Sumber resep berbeda: $name.");
            if (!isDraft($m)) {
                $status='LEWATI_BUKAN_DRAFT';
            } elseif (trim((string)$m->foto_path)!=='') {
                $status='LEWATI_SUDAH_ADA_FOTO';
            } else {
                $status='SIAP_ISI';
            }
            $out[]=['entry'=>$e,'menu'=>$m,'status'=>$status];
        }
    }
    return $out;
}
function validatePhoto(array $e): array {
    $raw=base64_decode($e['image_data']??'',true);
    demand(is_string($raw) && strlen($raw)>0 && strlen($raw)<=2097152,'Ukuran foto tidak valid.');
    demand(str_starts_with($raw,"\xff\xd8\xff") && str_ends_with($raw,"\xff\xd9"),'File bukan JPEG utuh.');
    $info=@getimagesizefromstring($raw);
    demand($info!==false && $info[2]===IMAGETYPE_JPEG && $info[0]>=100 && $info[1]>=100 && $info[0]<=4096 && $info[1]<=4096,'Dimensi/jenis foto tidak valid.');
    $hash=hash('sha256',$raw);
    demand(hash_equals((string)$e['sha256'],$hash),'Hash foto berbeda.');
    demand(preg_match('/^[A-Z0-9-]+$/D',$e['ref'])===1,'Kode foto tidak valid.');
    return [$raw,strtolower($e['ref']).'-'.substr($hash,0,16).'.jpg'];
}
function saveFile(string $folder,string $file,string $bytes): void {
    $path=$folder.DIRECTORY_SEPARATOR.$file;
    if (is_file($path) || is_link($path)) {
        demand(!is_link($path) && is_file($path) && hash_file('sha256',$path)===hash('sha256',$bytes),'Foto tujuan sudah ada dengan isi berbeda.');
        return;
    }
    $fp=@fopen($path,'xb');
    demand($fp!==false,'Gagal menulis foto; periksa permission storage.');
    try {
        $written=fwrite($fp,$bytes);
        demand($written===strlen($bytes) && fflush($fp),'Penulisan foto tidak lengkap.');
        fclose($fp); $fp=null;
        demand(chmod($path,0644),'Permission foto tidak dapat diatur.');
        demand(hash_file('sha256',$path)===hash('sha256',$bytes),'Hash file hasil penyimpanan berbeda.');
    } catch (Throwable $e) {
        if (is_resource($fp)) { fclose($fp); }
        @unlink($path);
        throw $e;
    }
}
try {
    demand(DB::selectOne('SELECT DATABASE() AS db')->db==='itssumi','Database bukan itssumi.');
    $payload=json_decode(base64_decode('__PAYLOAD__',true),true,512,JSON_THROW_ON_ERROR);
    $entries=$payload['entries'];
    $apply=$payload['mode']==='apply';
    demand(in_array($payload['mode'],['preview','apply'],true),'Mode tidak valid.');
    demand(count($entries)===2 && count(array_unique(array_column($entries,'ref')))===2,'Manifest foto tidak sesuai.');
    if (!$apply) { DB::statement('SET TRANSACTION READ ONLY'); }
    $result=DB::transaction(function() use ($entries,$apply) {
        $rows=candidates($entries,$apply);
        $images=[];
        if ($apply) {
            $folder=storage_path('app/public/menu-makanan');
            demand(is_dir($folder) && !is_link($folder),'Folder foto belum tersedia atau berupa symlink.');
            // Verify every required image before the first file or row is changed.
            foreach ($rows as $row) {
                if ($row['status']!=='SIAP_ISI') { continue; }
                $e=$row['entry'];
                if (!isset($images[$e['ref']])) { $images[$e['ref']]=validatePhoto($e); }
            }
        }
        $out=[];
        foreach ($rows as $row) {
            $e=$row['entry']; $m=$row['menu']; $status=$row['status'];
            if ($apply && $status==='SIAP_ISI') {
                [$bytes,$file]=$images[$e['ref']];
                saveFile($folder,$file,$bytes);
                $relative='menu-makanan/'.$file;
                $credit="\n\nFoto referensi: ".$e['credit']." | ".$e['license']." | ".$e['photo_page'].". Foto sumber bukan ukuran porsi yang dipersonalisasi dan bukan bukti kesesuaian gizi.";
                $desc=(string)$m->deskripsi.$credit;
                $n=DB::table('menu_makanan')->where('id',$m->id)->update(['foto_path'=>$relative,'deskripsi'=>$desc,'updated_at'=>now()]);
                demand($n===1,'Jumlah baris berubah tidak sesuai.');
                $saved=DB::table('menu_makanan')->where('id',$m->id)->first();
                demand(isDraft($saved) && $saved->foto_path===$relative && $saved->deskripsi===$desc,'Status atau foto tidak sesuai; rollback database.');
                $status='FOTO_TERSIMPAN';
            }
            $out[]=['id'=>$m->id,'nama'=>$m->nama,'ref'=>$e['ref'],'status'=>$status];
        }
        return $out;
    },1);
    echo json_encode($result,JSON_THROW_ON_ERROR|JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    fwrite(STDERR,'STOP: '.($e instanceof Illuminate\Database\QueryException?'Database menolak operasi. Periksa skema dan log lokal.':$e->getMessage()).PHP_EOL);
    exit(1);
}
