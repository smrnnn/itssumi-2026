from pathlib import Path
from zipfile import ZipFile
from decimal import Decimal
import xml.etree.ElementTree as ET
import hashlib
import json
import math
import re

root = Path(__file__).resolve().parents[1]
source = Path("/root/itssumi-backups/who-antropometri")
output = root / "src/database/data/who_antropometri.json"

sd_fields = [
    "sd_min_3", "sd_min_2", "sd_min_1",
    "median",
    "sd_plus_1", "sd_plus_2", "sd_plus_3"
]

specs = [
    ("wfa", "", "BB_U", 0, 60, 1),
    ("lhfa", "_0-to-2", "PB_U", 0, 24, 1),
    ("lhfa", "_2-to-5", "TB_U", 24, 60, 1),
    ("bmi", "_0-to-2", "IMT_U", 0, 24, 1),
    ("bmi", "_2-to-5", "IMT_U", 24, 60, 1),
    ("wfl", "", "BB_PB", 45, 110, 0.5),
    ("wfh", "", "BB_TB", 65, 120, 0.5),
]

records = []
sources = {}
keys = set()

def check(condition, message):
    if not condition:
        raise ValueError(message)

def fixed(value, precision):
    return format(value, f".{precision}f")

for sex, gender in [("boys", "L"), ("girls", "P")]:
    for prefix, suffix, index, start, end, step in specs:

        name = f"{prefix}_{sex}{suffix}.xlsx"
        path = source / name

        sources[name] = hashlib.sha256(
            path.read_bytes()
        ).hexdigest()

        with ZipFile(path) as archive:
            sheet = ET.fromstring(
                archive.read("xl/worksheets/sheet1.xml")
            )

        expected = [
            Decimal(str(start)) + i * Decimal(str(step))
            for i in range(round((end - start) / step) + 1)
        ]

        dimensions = []
        imported = 0

        for row in sheet.findall(".//{*}sheetData/{*}row"):

            if int(row.get("r")) == 1:
                continue

            values = {}

            for cell in row.findall("{*}c"):
                value = cell.findtext("{*}v")

                if value is not None:
                    column = re.sub(r"\d+", "", cell.get("r"))
                    values[column] = Decimal(value)

            if not values:
                continue

            dimension = values["A"]
            dimensions.append(dimension)

            l = values["B"]
            m = values["C"]
            s = values["D"]

            columns = (
                "FGHIJKL" if prefix == "lhfa"
                else "EFGHIJK"
            )

            sd = [values[c] for c in columns]

            check(
                all(v.is_finite() for v in [dimension, l, m, s] + sd),
                f"Nilai tidak valid: {name}"
            )

            check(m > 0 and s > 0, f"LMS tidak valid: {name}")

            check(
                all(a < b for a, b in zip(sd, sd[1:])),
                f"Urutan SD tidak valid: {name}"
            )

            # Periksa kesesuaian SD dengan parameter LMS.
            for z, reference in zip(range(-3, 4), sd):
                lf, mf, sf = map(float, (l, m, s))

                if lf == 0:
                    calculated = mf * math.exp(sf * z)
                else:
                    calculated = mf * (
                        1 + lf * sf * z
                    ) ** (1 / lf)

                check(
                    abs(calculated - float(reference)) <= 0.06,
                    f"SD tidak sesuai LMS: {name}, {dimension}"
                )

            # Usia 24 bulan menggunakan BMI kelompok 2–5 tahun.
            if prefix == "bmi" and suffix == "_0-to-2":
                if dimension == 24:
                    continue

            by_size = index in ("BB_PB", "BB_TB")

            key = (gender, index, dimension)

            check(key not in keys, f"Data duplikat: {key}")
            keys.add(key)

            record = {
                "jenis_kelamin": gender,
                "indeks": index,
                "usia_bulan": None if by_size else int(dimension),
                "ukuran_cm": fixed(dimension, 1) if by_size else None,
                "l": fixed(l, 8),
                "m": fixed(m, 8),
                "s": fixed(s, 8),
                "sumber": f"WHO Child Growth Standards - {name}",
            }

            record.update({
                field: fixed(value, 3)
                for field, value in zip(sd_fields, sd)
            })

            records.append(record)
            imported += 1

        check(
            dimensions == expected,
            f"Rentang data tidak lengkap: {name}"
        )

        print(f"PASS: {name}: {imported} data")

check(len(sources) == 14, "Jumlah file tidak sesuai.")
check(len(records) == 852, "Jumlah data tidak sesuai.")

output.write_text(
    json.dumps({
        "sources_sha256": sources,
        "records": records,
    }, indent=2, ensure_ascii=False),
    encoding="utf-8"
)

print("\nTotal referensi valid:", len(records))
print("File JSON:", output)
print("KONVERSI DATASET BERHASIL.")
