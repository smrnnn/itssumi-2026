from decimal import Decimal

from sqlalchemy import text

from app.services.nutrition import (
    calculate_age,
    InvalidAgeError,
    NutritionReferenceError,
)

from app.services.zscore import evaluate_zscore


# ==========================================
# PENYESUAIAN PANJANG DAN TINGGI BADAN
# ==========================================

def normalize_height(age_months, height, position):

    height = Decimal(str(height))

    if position not in ("terlentang", "berdiri"):
        raise ValueError("Posisi pengukuran belum tersedia.")

    if age_months < 24:

        if position == "berdiri":
            height += Decimal("0.7")

        return height, "PB_U", "BB_PB"

    if position == "terlentang":
        height -= Decimal("0.7")

    return height, "TB_U", "BB_TB"


# ==========================================
# PARAMETER LMS
# ==========================================

def extract_lms(row):

    if row is None:
        raise NutritionReferenceError(
            "Referensi antropometri tidak tersedia."
        )

    if any(row[key] is None for key in ("l", "m", "s")):
        raise NutritionReferenceError(
            "Parameter LMS belum lengkap."
        )

    return tuple(float(row[key]) for key in ("l", "m", "s"))


# ==========================================
# REFERENSI BERDASARKAN USIA
# ==========================================

def get_age_lms(connection, sex, index, age_months):

    row = connection.execute(
        text("""
            SELECT l, m, s
            FROM standar_antropometri
            WHERE jenis_kelamin = :sex
              AND indeks = :index
              AND usia_bulan = :age
        """),
        {
            "sex": sex,
            "index": index,
            "age": age_months,
        },
    ).mappings().one_or_none()

    return extract_lms(row)


# ==========================================
# REFERENSI BERDASARKAN PANJANG/TINGGI
# ==========================================

def get_size_lms(connection, sex, index, height):

    params = {
        "sex": sex,
        "index": index,
        "height": height,
    }

    lower = connection.execute(
        text("""
            SELECT ukuran_cm, l, m, s
            FROM standar_antropometri
            WHERE jenis_kelamin = :sex
              AND indeks = :index
              AND ukuran_cm <= :height
            ORDER BY ukuran_cm DESC
            LIMIT 1
        """),
        params,
    ).mappings().one_or_none()

    upper = connection.execute(
        text("""
            SELECT ukuran_cm, l, m, s
            FROM standar_antropometri
            WHERE jenis_kelamin = :sex
              AND indeks = :index
              AND ukuran_cm >= :height
            ORDER BY ukuran_cm ASC
            LIMIT 1
        """),
        params,
    ).mappings().one_or_none()

    if lower is None or upper is None:
        return None

    low_lms = extract_lms(lower)
    high_lms = extract_lms(upper)

    low_size = lower["ukuran_cm"]
    high_size = upper["ukuran_cm"]

    if low_size == high_size:
        return low_lms

    # Jangan melakukan interpolasi jika referensi berlubang.
    if high_size - low_size > Decimal("0.5"):
        raise NutritionReferenceError(
            "Interval referensi antropometri tidak lengkap."
        )

    fraction = float(
        (height - low_size) / (high_size - low_size)
    )

    return tuple(
        low + fraction * (high - low)
        for low, high in zip(low_lms, high_lms)
    )


# ==========================================
# HASIL YANG MEMERLUKAN VERIFIKASI
# ==========================================

def unavailable_result(index, value, reason):

    return {
        "indeks": index,
        "nilai_pengukuran": float(value) if value is not None else None,
        "z_score": None,
        "status": None,
        "perlu_verifikasi": True,
        "catatan": reason,
    }


# ==========================================
# PENILAIAN ANTROPOMETRI ANAK
# ==========================================

def assess_growth(connection, child, record):

    days, months = calculate_age(
        child.tanggal_lahir,
        record.tanggal_pengukuran,
    )

    if not 0 <= months <= 59:
        raise InvalidAgeError(
            "Penilaian tersedia untuk usia 0-59 bulan."
        )

    sex = child.jenis_kelamin
    weight = record.berat_badan
    height = record.tinggi_badan

    results = []
    corrected_height = None
    bmi = None

    weight_lms = get_age_lms(
        connection, sex, "BB_U", months
    )

    results.append(
        evaluate_zscore(
            "BB_U", weight, *weight_lms
        )
    )

    height_index = "PB_U" if months < 24 else "TB_U"
    size_index = "BB_PB" if months < 24 else "BB_TB"

    invalid_position = (
        record.posisi_pengukuran
        not in ("terlentang", "berdiri")
        or (
            months < 9
            and record.posisi_pengukuran == "berdiri"
        )
    )

    if invalid_position:

        reason = (
            "Posisi pengukuran perlu diperiksa kembali."
        )

        results.extend([
            unavailable_result(
                height_index, height, reason
            ),
            unavailable_result(
                size_index, weight, reason
            ),
            unavailable_result(
                "IMT_U", None, reason
            ),
        ])

    else:

        corrected_height, height_index, size_index = (
            normalize_height(
                months,
                height,
                record.posisi_pengukuran,
            )
        )

        if corrected_height <= 0:
            raise ValueError(
                "Panjang atau tinggi badan tidak valid."
            )

        height_lms = get_age_lms(
            connection, sex, height_index, months
        )

        height_result = evaluate_zscore(
            height_index,
            corrected_height,
            *height_lms,
        )

        results.append(height_result)

        size_lms = get_size_lms(
            connection,
            sex,
            size_index,
            corrected_height,
        )

        if size_lms is None:

            results.append(
                unavailable_result(
                    size_index,
                    weight,
                    "Ukuran di luar rentang referensi.",
                )
            )

        else:

            results.append(
                evaluate_zscore(
                    size_index,
                    weight,
                    *size_lms,
                )
            )

        bmi = float(weight) / (
            float(corrected_height) / 100
        ) ** 2

        bmi_lms = get_age_lms(
            connection, sex, "IMT_U", months
        )

        results.append(
            evaluate_zscore(
                "IMT_U", bmi, *bmi_lms
            )
        )

    return {
        "child_id": child.id,
        "record_id": record.id,
        "tanggal_pengukuran": record.tanggal_pengukuran,
        "usia_hari": days,
        "usia_bulan": months,
        "jenis_kelamin": sex,
        "berat_badan": float(weight),
        "tinggi_badan_asli": float(height),
        "tinggi_badan_koreksi": (
            float(corrected_height)
            if corrected_height is not None else None
        ),
        "posisi_pengukuran": record.posisi_pengukuran,
        "imt": round(bmi, 4) if bmi is not None else None,
        "hasil": results,
        "perlu_verifikasi": any(
            item["perlu_verifikasi"] for item in results
        ),
        "metode": "LMS referensi bulanan",
        "catatan": (
            "Estimasi antropometri untuk pengembangan aplikasi. "
            "Bukan diagnosis medis atau pengganti pemeriksaan "
            "tenaga kesehatan. Belum mencakup penilaian edema."
        ),
    }
