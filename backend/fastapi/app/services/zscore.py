import math


AGE_WEIGHT = "BB_U"

HEIGHT_INDICES = {
    "PB_U",
    "TB_U",
}

WEIGHT_INDICES = {
    "BB_U",
    "BB_PB",
    "BB_TB",
    "IMT_U",
}

VALID_INDICES = HEIGHT_INDICES | WEIGHT_INDICES


# ==========================================
# VALIDASI PARAMETER LMS
# ==========================================

def validate_lms(l, m, s):

    l, m, s = float(l), float(m), float(s)

    if not all(math.isfinite(v) for v in (l, m, s)):
        raise ValueError("Parameter LMS tidak valid.")

    if m <= 0 or s <= 0:
        raise ValueError("Parameter M dan S harus positif.")

    return l, m, s


# ==========================================
# NILAI PENGUKURAN PADA Z-SCORE TERTENTU
# ==========================================

def measurement_at_z(z, l, m, s):

    l, m, s = validate_lms(l, m, s)

    if l == 0:
        return m * math.exp(s * z)

    base = 1 + l * s * z

    if base <= 0:
        raise ValueError("Referensi LMS tidak valid.")

    return m * math.exp(
        math.log1p(l * s * z) / l
    )


# ==========================================
# PERHITUNGAN Z-SCORE LMS
# ==========================================

def calculate_zscore(index, value, l, m, s):

    if index not in VALID_INDICES:
        raise ValueError("Indeks antropometri tidak valid.")

    value = float(value)
    l, m, s = validate_lms(l, m, s)

    if not math.isfinite(value) or value <= 0:
        raise ValueError("Nilai pengukuran tidak valid.")

    log_ratio = math.log(value / m)

    if l == 0:
        z = log_ratio / s
    else:
        z = math.expm1(l * log_ratio) / (l * s)

    # Koreksi WHO untuk indeks berbasis berat
    # pada hasil di luar -3 SD atau +3 SD.

    if index in WEIGHT_INDICES:

        if z > 3:

            sd3 = measurement_at_z(3, l, m, s)
            sd2 = measurement_at_z(2, l, m, s)

            z = 3 + (value - sd3) / (sd3 - sd2)

        elif z < -3:

            sd3 = measurement_at_z(-3, l, m, s)
            sd2 = measurement_at_z(-2, l, m, s)

            z = -3 + (value - sd3) / (sd2 - sd3)

    if not math.isfinite(z):
        raise ValueError("Hasil Z-score tidak valid.")

    # Mengatasi selisih sangat kecil akibat floating point.
    for boundary in (-3, -2, 0, 1, 2, 3):
        if math.isclose(
            z, boundary,
            rel_tol=0,
            abs_tol=1e-12,
        ):
            return float(boundary)

    return z


# ==========================================
# PEMERIKSAAN HASIL EKSTREM
# ==========================================

def requires_verification(index, z):

    if index not in VALID_INDICES:
        raise ValueError("Indeks tidak valid.")

    if not math.isfinite(z):
        raise ValueError("Z-score tidak valid.")

    if index == AGE_WEIGHT:
        return z < -6 or z > 5

    if index in HEIGHT_INDICES:
        return abs(z) > 6

    return abs(z) > 5


# ==========================================
# KLASIFIKASI STATUS GIZI
# PERMENKES NOMOR 2 TAHUN 2020
# ==========================================

def classify_zscore(index, z):

    if index not in VALID_INDICES:
        raise ValueError("Indeks tidak valid.")

    if not math.isfinite(z):
        raise ValueError("Z-score tidak valid.")

    # Berat badan menurut umur
    if index == "BB_U":

        if z < -3:
            return "Berat badan sangat kurang"

        if z < -2:
            return "Berat badan kurang"

        if z <= 1:
            return "Berat badan normal"

        return "Risiko berat badan lebih"

    # Panjang atau tinggi badan menurut umur
    if index in HEIGHT_INDICES:

        if z < -3:
            return "Sangat pendek"

        if z < -2:
            return "Pendek (stunting)"

        if z <= 3:
            return "Normal"

        return "Tinggi"

    # BB/PB, BB/TB dan IMT/U
    if z < -3:
        return "Gizi buruk"

    if z < -2:
        return "Gizi kurang"

    if z <= 1:
        return "Gizi baik"

    if z <= 2:
        return "Berisiko gizi lebih"

    if z <= 3:
        return "Gizi lebih"

    return "Obesitas"


# ==========================================
# HASIL PENILAIAN PER INDEKS
# ==========================================

def evaluate_zscore(index, value, l, m, s):

    z = calculate_zscore(index, value, l, m, s)

    flagged = requires_verification(index, z)

    return {
        "indeks": index,
        "nilai_pengukuran": float(value),
        "z_score": round(z, 4),
        "status": (
            None if flagged
            else classify_zscore(index, z)
        ),
        "perlu_verifikasi": flagged,
        "catatan": (
            "Hasil ekstrem. Periksa kembali pengukuran "
            "dan konsultasikan dengan tenaga kesehatan."
            if flagged else None
        ),
    }
