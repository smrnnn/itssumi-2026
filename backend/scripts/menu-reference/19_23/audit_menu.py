#!/usr/bin/env python3
"""Audit data menu ItsSumi; mode default hanya baca. Pengisian hanya kolom gizi NULL."""
from pathlib import Path
from collections import Counter
from decimal import Decimal
import argparse, base64, csv, json, os, re, subprocess, tempfile

HERE=Path(__file__).resolve().parent
BASE=['docker','exec','-i','-w','/var/www/html','itssumi_php','php']
NUTRIENTS=['porsi_gram','energi_kkal','protein_g','lemak_g','karbohidrat_g','serat_g']
REVIEW_FIELDS=['id','nama','kategori','usia_min_bulan','usia_max_bulan','snapshot','sumber_awal','kolom_kosong']+['lama_'+k for k in NUTRIENTS]+['isi_'+k for k in NUTRIENTS]+['bukti_sumber','basis_porsi','konfirmasi']
AUDIT_FIELDS=['id','nama','kategori','jenis_menu','usia_min_bulan','usia_max_bulan','tekstur','waktu_makan']+NUTRIENTS+['bahan_count','alergen_tercatat','foto','aktif','terverifikasi','draft_bersih','sumber_gizi','kekurangan_teknis','deskripsi','cara_membuat']
def invoke(payload, lint=False):
    template=(HERE/'audit_review.php').read_text(encoding='utf-8')
    if template.count('__PAYLOAD__')!=1: raise ValueError('Template PHP tidak valid.')
    data=template.replace('__PAYLOAD__',base64.b64encode(json.dumps(payload,ensure_ascii=False).encode()).decode()).encode()
    if lint: subprocess.run(BASE+['-l'],input=data,check=True)
    proc=subprocess.run(BASE,input=data,stdout=subprocess.PIPE,check=True)
    return json.loads(proc.stdout)

def safe_cell(v):
    if v is None: return ''
    if isinstance(v,list): v=' | '.join(str(x) for x in v)
    if isinstance(v,bool): return int(v)
    if isinstance(v,str) and v.lstrip().startswith(('=','+','-','@','\t','\r','\n')):
        return "'"+v
    return v

def write_csv(path,fields,rows):
    with path.open('w',encoding='utf-8-sig',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=fields,delimiter=';',extrasaction='ignore')
        writer.writeheader()
        for row in rows: writer.writerow({k:safe_cell(v) for k,v in row.items()})

def priority_rows(data):
    with (HERE/'prioritas_menu_lokal.csv').open(encoding='utf-8-sig',newline='') as f:
        keys=[(r['nama'],int(r['usia_min']),int(r['usia_max'])) for r in csv.DictReader(f)]
    index={(r['nama'],int(r['usia_min_bulan']),int(r['usia_max_bulan'])):r for r in data if r['usia_min_bulan'] is not None and r['usia_max_bulan'] is not None}
    return [index[k] for k in keys if k in index]

def summary(data):
    return {'total_menu':len(data),'aktif':sum(int(r['aktif'])==1 for r in data),
            'terverifikasi':sum(int(r['terverifikasi'])==1 for r in data),
            'draft_bersih':sum(bool(r['draft_bersih']) for r in data),
            'lengkap_teknis':sum(not r['kekurangan_teknis'] for r in data),
            'foto_file_ada':sum(r['foto']=='FILE_ADA' for r in data),
            'foto_belum_siap':sum(r['foto']!='FILE_ADA' for r in data),
            'kekurangan':dict(Counter(k for r in data for k in r['kekurangan_teknis'])),
            'kategori':dict(Counter(r['kategori'] for r in data))}

def export(data, root):
    root.mkdir(parents=True,exist_ok=True)
    folder=Path(tempfile.mkdtemp(prefix='ItsSumi_Audit_19_23_',dir=root))
    report=summary(data)
    priorities=priority_rows(data)
    write_csv(folder/'audit_semua_menu.csv',AUDIT_FIELDS,data)
    write_csv(folder/'prioritas_10_menu.csv',AUDIT_FIELDS,priorities)
    write_csv(folder/'bahan_semua_menu.csv',['id','nama','urutan','nama_bahan','jumlah','satuan'],[
        {'id':r['id'],'nama':r['nama'],**b} for r in data for b in r['bahan']])
    # Only clean drafts with at least one empty nutrient; current values are separate from input fields.
    reviewable=[r for r in priorities if r['draft_bersih'] and any(r[f] is None for f in NUTRIENTS)]
    write_csv(folder/'formulir_pelengkapan.csv',REVIEW_FIELDS,[
        {**{k:r[k] for k in REVIEW_FIELDS[:6]},'sumber_awal':r['sumber_gizi'],
         'kolom_kosong':', '.join(k for k in NUTRIENTS if r[k] is None),
         **{'lama_'+k:r[k] for k in NUTRIENTS}} for r in reviewable])
    (folder/'ringkasan.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    print('\n=== RINGKASAN AUDIT MENU ===')
    for k,v in report.items():
        if k not in ('kekurangan','kategori'): print(f'{k}: {v}')
    for k,v in sorted(report['kategori'].items()): print(f'Kategori {k}: {v}')
    print('\nKolom bermasalah:')
    for k,v in sorted(report['kekurangan'].items()): print(f'{k}: {v}')
    print(f'Prioritas ditemukan: {len(priorities)}/10')
    print(f'Baris formulir pengisian: {len(reviewable)}')
    print(f'PASS: Laporan: {folder}')
    print('PASS: Database hanya dibaca; tidak ada perubahan menu.')
    return folder

def read_review(path):
    rows=[]; ids=set()
    with path.open(encoding='utf-8-sig',newline='') as f:
        reader=csv.DictReader(f,delimiter=';')
        if not reader.fieldnames or not set(REVIEW_FIELDS).issubset(reader.fieldnames):
            raise ValueError('Kolom CSV berubah; gunakan formulir asli dengan pemisah titik koma.')
        for line,r in enumerate(reader,2):
            if None in r or any(r[k] is None for k in REVIEW_FIELDS):
                raise ValueError(f'Baris {line}: struktur CSV salah.')
            raw={k:r['isi_'+k].strip() for k in NUTRIENTS if r['isi_'+k].strip()}
            if not raw: continue
            try:
                idx=int(r['id'])
                if idx<=0 or idx in ids or not re.fullmatch('[0-9a-f]{64}',r['snapshot']):
                    raise ValueError()
            except ValueError: raise ValueError(f'Baris {line}: ID/hash salah atau duplikat.') from None
            ids.add(idx)
            if r['konfirmasi'].strip()!='DATA_DITINJAU':
                raise ValueError(f'Baris {line}: konfirmasi peninjauan belum diisi.')
            source=r['bukti_sumber'].strip(); basis=r['basis_porsi'].strip()
            if not 10<=len(source)<=2000 or not 10<=len(basis)<=2000:
                raise ValueError(f'Baris {line}: bukti sumber serta basis porsi harus lengkap.')
            values={}
            for key,value in raw.items():
                value=value.replace(',','.')
                if not re.fullmatch(r'[0-9]{1,6}(?:\.[0-9]{1,2})?',value):
                    raise ValueError(f'Baris {line}: {key} harus angka dengan maksimal 2 desimal.')
                num=Decimal(value)
                if key in ('porsi_gram','energi_kkal') and num<=0:
                    raise ValueError(f'Baris {line}: {key} harus positif.')
                values[key]=str(num)
            rows.append(dict(id=idx,snapshot=r['snapshot'],konfirmasi='DATA_DITINJAU',bukti_sumber=source,basis_porsi=basis,nilai=values))
    if not rows: raise ValueError('Tidak ada nilai tambahan yang diisi. Jangan isi perkiraan tanpa referensi.')
    if len(rows)>200: raise ValueError('Maksimum 200 baris per pengisian.')
    return sorted(rows,key=lambda x:x['id'])

def backup():
    os.umask(0o077)
    root=Path.home()/'itssumi-backups'; root.mkdir(mode=0o700,exist_ok=True)
    folder=Path(tempfile.mkdtemp(prefix='pre-review-menu-',dir=root))
    f=folder/'itssumi.sql'
    try:
        with f.open('xb') as output:
            subprocess.run(['docker','exec','itssumi_db','sh','-ec',
              'export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"; test -n "$MYSQL_PWD"; exec mariadb-dump -u root --single-transaction --quick itssumi'],stdout=output,check=True)
        if not f.stat().st_size: raise RuntimeError('Backup kosong.')
    except Exception:
        f.unlink(missing_ok=True); raise
    print(f'PASS: Backup: {f}')
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--output',type=Path,default=HERE)
    p.add_argument('--review',type=Path)
    p.add_argument('--apply',action='store_true')
    a=p.parse_args()
    if a.apply and not a.review: p.error('--apply membutuhkan --review dengan file CSV yang sudah ditinjau.')
    if not a.review:
        export(invoke({'mode':'audit'},lint=True),a.output)
    else:
        rows=read_review(a.review)
        result=invoke({'mode':'preview','rows':rows},lint=True)
        print('=== PRATINJAU PENGISIAN DRAFT ===')
        for r in result: print(f"ID {r['id']} {r['nama']}: {r['nilai']}")
        if a.apply:
            backup()
            invoke({'mode':'apply','rows':rows})
            print(f'PASS: {len(result)} draft dilengkapi; tidak ada publikasi.')
        else: print('PASS: Pratinjau selesai, database belum diubah.')
if __name__=='__main__':
    try: main()
    except (ValueError, OSError, RuntimeError, subprocess.CalledProcessError) as e:
        raise SystemExit(f'STOP: {e}')
