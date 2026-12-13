from datetime import date, datetime, timezone, timedelta

from sqlalchemy import text


class InvalidAgeError(ValueError):
    pass


class NutritionReferenceError(RuntimeError):
    pass


# ==========================================
# TANGGAL INDONESIA BARAT
# ==========================================

def local_today() -> date:
    return datetime.now(
        timezone(timedelta(hours=7))
    ).date()


# ==========================================
# PERHITUNGAN USIA ANAK
# ==========================================

def calculate_age(birth_date: date, reference_date: date):

    if birth_date > reference_date:
        raise InvalidAgeError(
            "Tanggal lahir tidak valid."
        )

    age_days = (reference_date - birth_date).days

    age_months = (
        (reference_date.year - birth_date.year) * 12
        + reference_date.month - birth_date.month
        - int(reference_date.day < birth_date.day)
    )

    return age_days, age_months


# ==========================================
# PENGAMBILAN REFERENSI AKG
# ==========================================

def get_akg(connection, birth_date, reference_date):

    age_days, age_months = calculate_age(
        birth_date,
        reference_date,
    )

    if not 0 <= age_months <= 59:
        raise InvalidAgeError(
            "AKG ItsSumi tersedia untuk usia 0-59 bulan."
        )

    rows = connection.execute(
        text("""
            SELECT
                id AS kategori_usia_id,
                nama AS kategori_usia_nama,
                usia_min_bulan,
                usia_max_bulan,
                energi_kkal,
                protein_g,
                lemak_g,
                karbohidrat_g,
                serat_g,
                air_ml,
                sumber
            FROM kategori_usia
            WHERE :age BETWEEN
                usia_min_bulan AND usia_max_bulan
        """),
        {"age": age_months},
    ).mappings().all()

    if len(rows) != 1:
        raise NutritionReferenceError(
            "Referensi AKG tidak lengkap atau tumpang tindih."
        )

    return {
        "usia_hari": age_days,
        "usia_bulan": age_months,
        "tanggal_acuan": reference_date,
        **dict(rows[0]),
        "catatan": (
            "Acuan kecukupan gizi kelompok usia. "
            "Bukan kebutuhan individual atau resep terapi gizi."
        ),
    }
