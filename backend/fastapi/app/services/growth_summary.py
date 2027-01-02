"""Ringkas satu pengukuran tanpa menyimpulkan asupan atau penyebab."""
from app.schemas.nutrition import GrowthSummaryResponse

# Status sesuai keluaran zscore.classify_zscore.
_RANGES = {
    "BB_U": ("Berat badan menurut usia", "Berat badan normal",
             {"Berat badan kurang", "Berat badan sangat kurang"},
             {"Risiko berat badan lebih"}),
    "TB_U": ("Tinggi badan menurut usia", "Normal",
             {"Pendek (stunting)", "Sangat pendek"}, {"Tinggi"}),
    "PB_U": ("Panjang badan menurut usia", "Normal",
             {"Pendek (stunting)", "Sangat pendek"}, {"Tinggi"}),
    "BB_TB": ("Berat badan menurut tinggi", "Gizi baik",
              {"Gizi buruk", "Gizi kurang"},
              {"Berisiko gizi lebih", "Gizi lebih", "Obesitas"}),
}
_RANGES["BB_PB"] = ("Berat badan menurut panjang badan", *_RANGES["BB_TB"][1:])
_RANGES["IMT_U"] = ("Perbandingan berat dan tinggi menurut usia", *_RANGES["BB_TB"][1:])


def summarize_assessment(assessment: dict) -> GrowthSummaryResponse:
    rows = assessment.get("hasil") or []
    age = assessment["usia_bulan"]
    expected = {"BB_U", "IMT_U", "PB_U", "BB_PB"} if age < 24 else {
        "BB_U", "IMT_U", "TB_U", "BB_TB"
    }
    invalid = (assessment.get("perlu_verifikasi") is not False or
               len(rows) != 4 or {r.get("indeks") for r in rows} != expected)
    notes = {}
    for row in rows:
        key = row.get("indeks")
        if key not in expected or row.get("perlu_verifikasi") is not False:
            invalid = True
            continue
        title, normal, low, high = _RANGES[key]
        value = row.get("status")
        if value == normal:
            continue
        if value not in low | high:
            invalid = True
            continue
        direction = "di bawah" if value in low else "di atas"
        notes[key] = f"{title} {direction} rentang acuan."
    if invalid:
        message = "Periksa kembali tanggal, berat, tinggi, dan posisi saat diukur."
    elif notes:
        if "BB_TB" in notes or "BB_PB" in notes:
            notes.pop("IMT_U", None)
        message = " ".join(notes.values())
    else:
        message = "Hasil pengukuran berada dalam rentang acuan."
    attention = invalid or bool(notes)
    return GrowthSummaryResponse(
        child_id=assessment["child_id"], record_id=assessment["record_id"],
        tanggal_pengukuran=assessment["tanggal_pengukuran"], usia_bulan=age,
        status="perlu_perhatian" if attention else "sesuai_usia",
        label="Periksa kembali" if invalid else ("Perlu perhatian" if notes else "Sesuai usia"),
        ringkasan=message, fokus_gizi=[],
        catatan="Diskusikan hasil ini dengan tenaga kesehatan." if attention else None,
    )
