<?php
// Template: wrapper replaces the marker with base64-encoded reviewed JSON.
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

function demand($condition, string $message): void {
    if (!$condition) { throw new RuntimeException($message); }
}

function cols(string $table): array {
    $result = [];
    foreach (DB::select('SELECT COLUMN_NAME AS c, IS_NULLABLE AS n, COLUMN_DEFAULT AS d, CHARACTER_MAXIMUM_LENGTH AS len, COLUMN_TYPE AS typ, EXTRA AS extra FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?', [$table]) as $row) {
        $result[$row->c] = $row;
    }
    return $result;
}

function checkRow(string $table, array $row, array $metadata): void {
    foreach ($row as $key => $value) {
        demand(isset($metadata[$key]), "Kolom $table.$key tidak tersedia.");
        $c = $metadata[$key];
        if ($value === null) {
            demand($c->n === 'YES', "$table.$key tidak boleh NULL. Hentikan; periksa skema, jangan gunakan angka palsu.");
        } elseif (is_string($value) && $c->len !== null) {
            demand(mb_strlen($value) <= (int)$c->len, "$table.$key terlalu panjang untuk skema ini.");
        }
        if ($value !== null && str_starts_with((string)$c->typ, 'enum(')) {
            preg_match_all("/'((?:[^']|'')*)'/", $c->typ, $matches);
            demand(in_array((string)$value, $matches[1], true), "$table.$key memiliki pilihan yang tidak sesuai: $value");
        }
    }
    foreach ($metadata as $key => $c) {
        if ($c->n === 'NO' && $c->d === null && !str_contains($c->extra, 'auto_increment') && !str_contains($c->extra, 'GENERATED')) {
            demand(array_key_exists($key, $row), "Kolom wajib tambahan $table.$key belum dipetakan.");
        }
    }
}

function runImport(array $references, bool $apply): void {
    demand(DB::selectOne('SELECT DATABASE() AS db')->db === 'itssumi', 'STOP: Database tujuan bukan itssumi.');
    $required = [
        'menu_makanan' => ['id','kategori_usia_id','nama','jenis_menu','deskripsi','cara_membuat','foto_path','tekstur','durasi_menit','waktu_makan','usia_min_bulan','usia_max_bulan','porsi_gram','sumber_gizi','energi_kkal','protein_g','lemak_g','karbohidrat_g','serat_g','aktif','terverifikasi','diverifikasi_pada','diverifikasi_oleh','catatan_verifikasi','created_at','updated_at'],
        'bahan_menu' => ['id','menu_makanan_id','nama_bahan','jumlah','satuan','urutan','created_at','updated_at'],
        'alergen_menu' => ['menu_makanan_id','alergen_id','created_at','updated_at'],
        'kategori_usia' => ['id','kode','nama','usia_min_bulan','usia_max_bulan'],
        'alergen' => ['id','nama'],
    ];
    $meta = [];
    foreach ($required as $table => $fields) {
        demand(Schema::hasColumns($table,$fields), "STOP: Struktur tabel $table berbeda. Kirim SHOW CREATE TABLE.");
        $meta[$table] = cols($table);
    }
    // No missing nutrient values may be silently replaced by zeros/defaults.
    foreach (['porsi_gram','energi_kkal','protein_g','lemak_g','karbohidrat_g','serat_g','foto_path','diverifikasi_pada','diverifikasi_oleh','catatan_verifikasi'] as $field) {
        demand($meta['menu_makanan'][$field]->n === 'YES', "STOP: menu_makanan.$field harus menerima NULL untuk draft ini.");
    }
    $cats = DB::table('kategori_usia')->orderBy('usia_min_bulan')->get();
    $ages = [];
    foreach ($cats as $c) {
        demand($c->usia_min_bulan !== null && $c->usia_max_bulan !== null && (int)$c->usia_min_bulan <= (int)$c->usia_max_bulan, 'Rentang kategori usia tidak valid.');
        printf("Kategori %s (%s): %d-%d bulan\n", $c->kode, $c->nama, $c->usia_min_bulan, $c->usia_max_bulan);
        for ($age=max(6,(int)$c->usia_min_bulan); $age<=min(59,(int)$c->usia_max_bulan); $age++) {
            demand(!isset($ages[$age]), "Kategori usia tumpang tindih pada $age bulan.");
            $ages[$age] = $c->id;
        }
    }
    for ($age=6; $age<=59; $age++) { demand(isset($ages[$age]), "Kategori untuk $age bulan belum tersedia."); }
    $allergens = [];
    foreach (DB::table('alergen')->get(['id','nama']) as $a) {
        $key = mb_strtolower(trim($a->nama));
        demand(!isset($allergens[$key]), 'Nama alergen ganda.');
        $allergens[$key] = $a->id;
    }
    $now = now()->toDateTimeString();
    $plans = [];
    $skipped = 0;
    $counts = [];
    foreach ($references as $r) {
        $lo = (int)$r['usia_min_bulan']; $hi = (int)$r['usia_max_bulan'];
        demand($lo >= 6 && $hi <= 59 && $lo <= $hi, 'Umur di luar cakupan.');
        demand(in_array($r['jenis_menu'], ['utama','selingan'],true),'Jenis menu salah.');
        $split = [];
        foreach ($cats as $c) {
            $a=max($lo,(int)$c->usia_min_bulan); $b=min($hi,(int)$c->usia_max_bulan);
            if ($a<=$b) { $split[] = [$c,$a,$b]; }
        }
        foreach ($split as [$c,$a,$b]) {
            // Suffix only for a source age range spanning more than one DB category.
            $name=$r['nama'].(count($split)>1 ? " ($a-$b bulan)" : '');
            $existing=DB::table('menu_makanan')->whereIn('nama',[$name,$r['nama']])->where(function($q) use($a,$b) {
                $q->whereNull('usia_min_bulan')->orWhereNull('usia_max_bulan')->orWhere(function($inner) use($a,$b) {
                    $inner->where('usia_min_bulan','<=',$b)->where('usia_max_bulan','>=',$a);
                });
            })->exists();
            if ($existing) { $skipped++; printf("LEWATI: %s (sudah ada)\n",$name); continue; }
            $source=$r['sumber'].' hlm. '.$r['halaman'].' | '.$r['url'];
            $slen=$meta['menu_makanan']['sumber_gizi']->len;
            if ($slen!==null && mb_strlen($source)>(int)$slen) {
                $source=$r['sumber'].' hlm. '.$r['halaman'].' | '.$r['ref'].' (URL di CSV)';
            }
            // The first sentence is an explicit safety status; the notes do not imply clinical approval.
            $desc='DRAFT Rujukan '.$r['ref'].'. '.$r['konteks'].'. Alergen belum lengkap. ';
            $desc.=($r['tipe_data']==='indeks menu'?'Hanya indeks menu; resep belum tersedia. ':'Takaran bahan = satu resep'.($r['porsi_resep']?' ('.$r['porsi_resep'].' porsi sumber)':' (jumlah porsi belum dipastikan)').'; bahan belum lengkap; gizi yang tersedia per porsi sumber. ');
            $desc.=($r['jenis_usulan']?'Jenis menu masih usulan. ':'').$r['catatan'];
            $dlen=$meta['menu_makanan']['deskripsi']->len;
            if ($dlen!==null && mb_strlen($desc)>(int)$dlen) {
                // Preserve safety warning and refer to the CSV for full notes.
                $desc='DRAFT '.$r['ref'].'. '.$r['tipe_data'].'; ALERGEN BELUM LENGKAP. Gizi dan penggunaan PMT harus ditinjau. Catatan lengkap di CSV.';
            }
            $n=$r['gizi_per_porsi'];
            $row=[
                'kategori_usia_id'=>$c->id,'nama'=>$name,'jenis_menu'=>$r['jenis_menu'],
                'deskripsi'=>$desc,'cara_membuat'=>$r['cara_membuat'] ?? ($meta['menu_makanan']['cara_membuat']->n==='YES'?null:''),
                'foto_path'=>null,'tekstur'=>$r['tekstur'],'durasi_menit'=>null,'waktu_makan'=>null,
                'usia_min_bulan'=>$a,'usia_max_bulan'=>$b,'porsi_gram'=>null,'sumber_gizi'=>$source,
                'energi_kkal'=>$n['energi_kkal']??null,'protein_g'=>$n['protein_g']??null,'lemak_g'=>$n['lemak_g']??null,
                'karbohidrat_g'=>null,'serat_g'=>null,
                'aktif'=>0,'terverifikasi'=>0,'diverifikasi_pada'=>null,'diverifikasi_oleh'=>null,'catatan_verifikasi'=>null,
                'created_at'=>$now,'updated_at'=>$now,
            ];
            // If an optional time field is non-nullable with a default, leave it to the DB, rather than guessing.
            foreach (['durasi_menit','waktu_makan'] as $field) {
                if ($meta['menu_makanan'][$field]->n!=='YES' && $meta['menu_makanan'][$field]->d!==null) { unset($row[$field]); }
            }
            checkRow('menu_makanan',$row,$meta['menu_makanan']);
            $bahan=[];
            foreach ($r['bahan'] as $i=>$item) {
                demand(is_numeric($item['jumlah']) && $item['jumlah']>0,'Jumlah bahan tidak valid.');
                $brow=['menu_makanan_id'=>1,'nama_bahan'=>$item['nama_bahan'],'jumlah'=>$item['jumlah'],'satuan'=>$item['satuan'],'urutan'=>$i+1,'created_at'=>$now,'updated_at'=>$now];
                checkRow('bahan_menu',$brow,$meta['bahan_menu']);
                $bahan[]=$brow;
            }
            $pivot=[];
            foreach ($r['alergen_teridentifikasi'] as $known) {
                $key=mb_strtolower(trim($known)); demand(isset($allergens[$key]),"Alergen master '$known' tidak ditemukan.");
                $prow=['menu_makanan_id'=>1,'alergen_id'=>$allergens[$key],'created_at'=>$now,'updated_at'=>$now];
                checkRow('alergen_menu',$prow,$meta['alergen_menu']);
                $pivot[]=$prow;
            }
            $plans[]=[$row,$bahan,$pivot];
            $counts[$c->kode][$r['jenis_menu']]=($counts[$c->kode][$r['jenis_menu']]??0)+1;
            printf("%s: %s | %s | %s | %d bahan\n",$apply?'SIAP IMPOR':'PRATINJAU',$name,$c->kode,$r['jenis_menu'],count($bahan));
        }
    }
    $before=DB::table('menu_makanan')->count();
    $activeBefore=DB::table('menu_makanan')->where('aktif',1)->count();
    $verifiedBefore=DB::table('menu_makanan')->where('terverifikasi',1)->count();
    $nBahan=0; $nPivot=0; $inserted=0;
    if ($apply) {
        foreach ($plans as [$row,$bahan,$pivot]) {
            $id=DB::table('menu_makanan')->insertGetId($row);
            foreach ($bahan as $brow) { $brow['menu_makanan_id']=$id; DB::table('bahan_menu')->insert($brow); $nBahan++; }
            foreach ($pivot as $prow) { $prow['menu_makanan_id']=$id; DB::table('alergen_menu')->insert($prow); $nPivot++; }
            $saved=DB::table('menu_makanan')->where('id',$id)->first();
            demand($saved && !(bool)$saved->aktif && !(bool)$saved->terverifikasi && $saved->diverifikasi_pada===null && $saved->diverifikasi_oleh===null && $saved->catatan_verifikasi===null,'Trigger/status tidak sesuai: rollback seluruh impor.');
            demand($saved->porsi_gram===null && $saved->karbohidrat_g===null && $saved->serat_g===null,'Nilai yang tidak tersedia telah berubah: rollback.');
            $inserted++;
        }
        demand(DB::table('menu_makanan')->count()===$before+$inserted,'Jumlah menu tidak cocok.');
        demand(DB::table('menu_makanan')->where('aktif',1)->count()===$activeBefore && DB::table('menu_makanan')->where('terverifikasi',1)->count()===$verifiedBefore,'Status publikasi berubah: rollback.');
    } else {
        foreach ($plans as [$row,$bahan,$pivot]) { $nBahan+=count($bahan); $nPivot+=count($pivot); }
    }
    echo "\nRINGKASAN KATEGORI (baris baru)\n";
    foreach ($cats as $c) { printf("%s: utama=%d, selingan=%d\n",$c->kode,$counts[$c->kode]['utama']??0,$counts[$c->kode]['selingan']??0); }
    printf("Referensi unik: %d\nBaris baru: %d\nDilewati: %d\nBaris bahan: %d\nAlergen teridentifikasi (belum lengkap): %d\n",count($references),count($plans),$skipped,$nBahan,$nPivot);
    echo $apply ? "PASS: Semua baris baru DRAFT, belum terverifikasi.\n" : "PASS: Pratinjau berhasil; database belum diubah.\n";
}

try {
    $data=json_decode(base64_decode('__DATA_BASE64__',true),true,512,JSON_THROW_ON_ERROR);
    demand(is_array($data) && count($data)>0,'Dataset kosong.');
    $apply=getenv('ITSSUMI_DRAFT_IMPORT')==='apply';
    if ($apply) {
        demand((int)DB::selectOne("SELECT GET_LOCK('itssumi_official_draft_import', 10) AS got")->got===1,'Import lain berjalan; coba lagi nanti.');
        try { DB::transaction(fn()=>runImport($data,true),1); }
        finally { DB::selectOne("SELECT RELEASE_LOCK('itssumi_official_draft_import')"); }
        echo "PASS: Transaksi impor selesai dan disimpan.\n";
    } else { runImport($data,false); }
} catch (Throwable $e) {
    // Do not emit credentials or SQL bindings; preflight errors are explicit.
    fwrite(STDERR,"STOP: ".($e instanceof Illuminate\Database\QueryException ? 'Database menolak operasi; perubahan transaksi dibatalkan. Periksa skema dan log lokal.' : $e->getMessage())."\n");
    exit(1);
}
