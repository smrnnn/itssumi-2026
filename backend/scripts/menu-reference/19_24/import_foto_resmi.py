#!/usr/bin/env python3
"""ItsSumi 19.24: impor dua foto USDA public domain untuk empat draft yang cocok."""
import argparse, base64, hashlib, json, os, subprocess, tempfile
from pathlib import Path
from urllib.parse import urlparse
from urllib.request import Request, build_opener, HTTPRedirectHandler
from urllib.error import URLError

ROOT=Path(__file__).resolve().parent
BASE=['docker','exec','-i','-w','/var/www/html','itssumi_php','php']
MAX_BYTES=2*1024*1024
HOSTS={'thumb.wikimedia.org','upload.wikimedia.org','live.staticflickr.com'}

def allowed(url):
    p=urlparse(url)
    return p.scheme=='https' and p.hostname in HOSTS and p.username is None and p.password is None and p.port in (None,443)

class SafeRedirect(HTTPRedirectHandler):
    def redirect_request(self,req,fp,code,msg,headers,newurl):
        if not allowed(newurl): raise ValueError('Redirect foto ke domain yang tidak diizinkan.')
        return super().redirect_request(req,fp,code,msg,headers,newurl)

def validate(data):
    if not 0<len(data)<=MAX_BYTES or not data.startswith(b'\xff\xd8\xff') or not data.endswith(b'\xff\xd9'):
        raise ValueError('Foto bukan JPEG utuh atau melebihi batas 2 MB.')

def fetch(entry,local_dir=None):
    if local_dir is not None:
        file=local_dir/entry['local_filename']
        if not file.is_file() or file.stat().st_size>MAX_BYTES:
            raise ValueError(f'File lokal tidak tersedia/terlalu besar: {file}')
        data=file.read_bytes()
    else:
        url=entry['photo_url']
        if not allowed(url): raise ValueError('Domain foto tidak diizinkan.')
        req=Request(url,headers={'User-Agent':'ItsSumiAcademicProject/1.0 (recipe image attribution, public domain)','Accept':'image/jpeg'})
        with build_opener(SafeRedirect()).open(req,timeout=25) as response:
            if not allowed(response.geturl()): raise ValueError('URL akhir berbeda.')
            data=response.read(MAX_BYTES+1)
    validate(data)
    return dict(entry,image_data=base64.b64encode(data).decode(),sha256=hashlib.sha256(data).hexdigest())

def run(mode,entries,lint=False):
    src=(ROOT/'import_photos.php').read_text(encoding='utf-8')
    if src.count('__PAYLOAD__')!=1: raise ValueError('Template PHP tidak sesuai.')
    blob=base64.b64encode(json.dumps({'mode':mode,'entries':entries},ensure_ascii=False).encode()).decode()
    program=src.replace('__PAYLOAD__',blob).encode()
    if lint: subprocess.run(BASE+['-l'],input=program,check=True)
    result=subprocess.run(BASE,input=program,stdout=subprocess.PIPE,check=True)
    return json.loads(result.stdout)

def backup():
    os.umask(0o077)
    root=Path.home()/'itssumi-backups';root.mkdir(mode=0o700,exist_ok=True)
    folder=Path(tempfile.mkdtemp(prefix='pre-menu-photo-reference-',dir=root))
    file=folder/'itssumi.sql'
    try:
        with file.open('xb') as out:
            subprocess.run(['docker','exec','itssumi_db','sh','-ec','export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"; test -n "$MYSQL_PWD"; exec mariadb-dump -u root --single-transaction --quick itssumi'],stdout=out,check=True)
        if not file.stat().st_size: raise RuntimeError('Backup kosong.')
    except Exception:
        file.unlink(missing_ok=True);raise
    print(f'PASS: Backup: {file}')

def display(rows):
    for r in rows: print(f"{r['status']}: {r['nama']} (ID {r['id']})")

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply',action='store_true')
    parser.add_argument('--local-dir',type=Path,help='Gunakan file dari sumber foto resmi yang sudah diunduh; lihat PANDUAN.')
    args=parser.parse_args()
    entries=json.loads((ROOT/'foto_resmi.json').read_text(encoding='utf-8'))
    if {e['ref'] for e in entries}!={'USDA-ARROZ-25','USDA-SANDWICH-25'} or len(entries)!=2: raise ValueError('Manifest tidak sesuai.')
    print('=== PRATINJAU FOTO MENU ===',flush=True)
    rows=run('preview',entries,lint=True)
    display(rows)
    needed={r['ref'] for r in rows if r['status']=='SIAP_ISI'}
    if not args.apply:
        print(f'Pratinjau: {sum(r["status"]=="SIAP_ISI" for r in rows)} draft siap diisi. Tidak ada perubahan.')
        return
    if not needed:
        print('PASS: Tidak ada foto baru yang perlu diisi. Tidak ada perubahan.')
        return
    prepared=[]
    for e in entries:
        if e['ref'] in needed:
            print('Mengambil foto:',e['ref'],flush=True)
            prepared.append(fetch(e,args.local_dir))
        else: prepared.append(e)
    print('PASS: Foto lolos validasi awal; database belum diubah.')
    backup()
    saved=run('apply',prepared)
    display(saved)
    total=sum(r['status']=='FOTO_TERSIMPAN' for r in saved)
    print(f'PASS: {total} draft diisi foto. Tidak ada menu baru yang aktif/terverifikasi.')
    print('Catatan: foto sebagai referensi; status klinis dan jenis alergen tidak berubah.')

if __name__=='__main__':
    try: main()
    except (ValueError,RuntimeError,OSError,URLError,subprocess.CalledProcessError) as error:
        raise SystemExit(f'STOP: {error}. Jika unduh gagal, baca PANDUAN.md untuk opsi file lokal. Jangan mengubah status draft.')
