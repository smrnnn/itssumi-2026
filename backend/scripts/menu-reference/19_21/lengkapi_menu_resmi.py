#!/usr/bin/env python3
"""ItsSumi: dry-run by default; only --apply writes draft recipe data."""
import argparse
import base64
from datetime import datetime
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent

def run(args, data=None, stdout=None):
    return subprocess.run(args, input=data, stdout=stdout, check=True)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true', help='Backup database then update untouched draft rows in one transaction')
    args=parser.parse_args()
    raw=(ROOT/'pelengkapan.json').read_bytes()
    entries=json.loads(raw)
    if len(entries)!=23 or len({e['before']['nama'] for e in entries})!=23:
        raise SystemExit('STOP: Dataset tidak sesuai paket ini.')
    template=(ROOT/'update_drafts.php').read_text(encoding='utf-8')
    if template.count('__DATA_BASE64__')!=1:
        raise SystemExit('STOP: Template PHP berbeda.')
    program=template.replace('__DATA_BASE64__',base64.b64encode(raw).decode()).encode()
    base=['docker','exec','-i','-w','/var/www/html']
    # Syntax is verified using the actual PHP version in the user's container.
    run(base+['itssumi_php','php','-l'], data=program)
    print('\n=== PRATINJAU (baca saja) ===',flush=True)
    run(base+['-e','ITSSUMI_DRAFT_IMPORT=preview','itssumi_php','php'],data=program)
    if not args.apply:
        print('\nTidak ada perubahan database. Gunakan --apply setelah pratinjau sesuai.')
        return
    # A failure during backup prevents all writes. No passwords printed or passed to host arguments.
    os.umask(0o077)
    root=Path.home()/'itssumi-backups'
    root.mkdir(mode=0o700,exist_ok=True)
    folder=Path(tempfile.mkdtemp(prefix='pre-enrich-menus-'+datetime.now().strftime('%Y%m%d-'),dir=root))
    backup=folder/'itssumi.sql'
    try:
        with backup.open('xb') as output:
            run(['docker','exec','itssumi_db','sh','-ec',
                 'export MYSQL_PWD="${MARIADB_ROOT_PASSWORD:-${MYSQL_ROOT_PASSWORD:-}}"; test -n "$MYSQL_PWD"; exec mariadb-dump -u root --single-transaction --quick itssumi'],stdout=output)
        if backup.stat().st_size==0:
            raise RuntimeError('Backup kosong; impor dibatalkan.')
    except Exception:
        backup.unlink(missing_ok=True)
        raise
    print(f'\nPASS: Backup tersimpan: {backup}',flush=True)
    print('\n=== PELENGKAPAN DRAFT (transaksi) ===',flush=True)
    run(base+['-e','ITSSUMI_DRAFT_IMPORT=apply','itssumi_php','php'],data=program)
    print('\nPASS: Selesai. Tidak ada menu baru yang dipublikasikan.')

if __name__=='__main__':
    try:
        main()
    except (subprocess.CalledProcessError, OSError, RuntimeError) as exc:
        raise SystemExit(f'STOP: {exc}. Jangan ulangi --apply sebelum membaca pesan di atas.')
