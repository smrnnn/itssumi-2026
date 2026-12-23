"""Read-only check of the running API's real menu database and mount."""
import hashlib
import json
from sqlalchemy import text
from app.database import engine
from app.services.menu_photos import read_menu_photo

EXPECTED = {
    f"{name} [USDA] ({age} bulan)"
    for name in (
        "Nasi Beras Merah dengan Ayam dan Sayuran",
        "Roti Mini Isi Salad Telur",
    )
    for age in ("36-47", "48-59")
}
with engine.connect() as connection:
    database = connection.execute(text("SELECT DATABASE()")).scalar_one()
    if database != "itssumi":
        raise RuntimeError("STOP: Database API bukan itssumi.")
    rows = [dict(row) for row in connection.execute(text("""
        SELECT id, nama, aktif, terverifikasi, foto_path
        FROM menu_makanan ORDER BY id
    """)).mappings()]
    matched = {row["nama"]: row for row in rows if row["nama"] in EXPECTED}
    if set(matched) != EXPECTED:
        raise RuntimeError("STOP: Empat entri USDA tahap 19.24 belum lengkap.")
    for name in sorted(EXPECTED):
        photo = read_menu_photo(matched[name]["foto_path"])
        if not photo:
            raise RuntimeError("Foto belum dapat dibaca FastAPI: " + name)
        print("PASS: Foto terbaca — " + name)
    print("Total menu:", len(rows))
    print("Aktif:", sum(bool(row["aktif"]) for row in rows))
    print("Terverifikasi:", sum(bool(row["terverifikasi"]) for row in rows))
    snapshot = json.dumps(rows, sort_keys=True, ensure_ascii=True, default=str)
    print("SNAPSHOT=" + hashlib.sha256(snapshot.encode()).hexdigest())
