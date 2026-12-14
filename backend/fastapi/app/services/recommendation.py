import math


# ==========================================
# PENENTUAN TEKSTUR BERDASARKAN USIA
# ==========================================

def texture_for_age(age_months):

    if not 0 <= age_months <= 59:
        raise ValueError("Usia di luar batas ItsSumi.")

    if age_months < 6:
        return None

    if age_months < 9:
        return "lumat"

    if age_months < 12:
        return "cincang"

    return "keluarga"


# ==========================================
# VALIDASI INFORMASI GIZI
# ==========================================

def has_complete_nutrition(menu):

    fields = (
        "porsi_gram",
        "energi_kkal",
        "protein_g",
        "lemak_g",
        "karbohidrat_g",
        "serat_g",
    )

    for field in fields:

        value = menu.get(field)

        if value is None:
            return False

        try:
            number = float(value)
        except (TypeError, ValueError, OverflowError):
            return False

        if not math.isfinite(number) or number < 0:
            return False

        if field in ("porsi_gram", "energi_kkal"):
            if number <= 0:
                return False

    source = menu.get("sumber_gizi")

    return isinstance(source, str) and bool(source.strip())


# ==========================================
# PEMERIKSAAN KELAYAKAN MENU
# ==========================================

def menu_is_eligible(menu, age_months, child_allergens):

    texture = texture_for_age(age_months)

    if texture is None:
        return False

    # Menu harus aktif dan telah ditinjau.
    if menu.get("aktif") != 1:
        return False

    if menu.get("terverifikasi") != 1:
        return False

    if menu.get("jenis_menu") not in ("utama", "selingan"):
        return False

    # Penyaringan rentang usia.
    min_age = menu.get("usia_min_bulan")
    max_age = menu.get("usia_max_bulan")

    if min_age is None or max_age is None:
        return False

    if not 6 <= min_age <= age_months <= max_age <= 59:
        return False

    # Penyaringan tekstur.
    if menu.get("tekstur") != texture:
        return False

    # Penyaringan alergen yang tercatat.
    menu_allergens = menu.get("alergen_ids")

    if menu_allergens is None:
        return False

    if set(child_allergens).intersection(menu_allergens):
        return False

    # Pemeriksaan kelengkapan informasi resep.
    if not menu.get("jumlah_bahan", 0):
        return False

    if not str(menu.get("cara_membuat") or "").strip():
        return False

    if not has_complete_nutrition(menu):
        return False

    return True


# ==========================================
# ALGORITMA PENYARINGAN REKOMENDASI
# ==========================================

def filter_recommendations(
    menus,
    age_months,
    child_allergens,
    *,
    allergy_confirmed,
    other_known_allergy,
    clinical_review_required,
):

    texture = texture_for_age(age_months)

    if texture is None:
        return []

    # Daftar alergi kosong belum tentu berarti
    # anak tidak memiliki alergi.
    if allergy_confirmed is not True:
        return []

    if other_known_allergy is not False:
        return []

    # Jangan memberikan rekomendasi otomatis
    # apabila diperlukan penilaian tenaga kesehatan.
    if clinical_review_required is not False:
        return []

    if child_allergens is None:
        return []

    results = []

    for menu in menus:

        if menu_is_eligible(
            menu,
            age_months,
            child_allergens,
        ):
            results.append(menu)

    return sorted(
        results,
        key=lambda menu: (menu["nama"].casefold(), menu["id"]),
    )


def calculate_nutrition_contribution(menu, akg):

    fields = (
        "energi_kkal",
        "protein_g",
        "lemak_g",
        "karbohidrat_g",
        "serat_g",
    )

    result = {}

    for field in fields:

        reference = float(akg[field])

        result[field] = (
            round(float(menu[field]) / reference * 100, 2)
            if reference > 0 else None
        )

    return result
