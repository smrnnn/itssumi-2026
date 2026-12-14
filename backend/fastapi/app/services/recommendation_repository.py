from sqlalchemy import text

from app.services.recommendation import texture_for_age


# ==========================================
# PENGAMBILAN KANDIDAT MENU
# ==========================================

def load_candidate_menus(connection, age_months):

    texture = texture_for_age(age_months)

    if texture is None:
        return []

    rows = connection.execute(
        text("""
            SELECT
                m.id,
                m.kategori_usia_id,
                m.nama,
                m.jenis_menu,
                m.deskripsi,
                m.foto_path,
                m.tekstur,
                m.waktu_makan,
                m.durasi_menit,
                m.usia_min_bulan,
                m.usia_max_bulan,
                m.porsi_gram,
                m.energi_kkal,
                m.protein_g,
                m.lemak_g,
                m.karbohidrat_g,
                m.serat_g,
                m.sumber_gizi,
                m.cara_membuat,
                m.aktif,
                m.terverifikasi,

                (
                    SELECT COUNT(*)
                    FROM bahan_menu b
                    WHERE b.menu_makanan_id = m.id
                ) AS jumlah_bahan,

                am.alergen_id

            FROM menu_makanan m

            LEFT JOIN alergen_menu am
                ON am.menu_makanan_id = m.id

            WHERE m.aktif = 1

              AND m.terverifikasi = 1

              AND m.diverifikasi_pada IS NOT NULL

              AND m.diverifikasi_oleh IS NOT NULL

              AND TRIM(
                  COALESCE(m.catatan_verifikasi, '')
              ) <> ''

              AND :age BETWEEN
                  m.usia_min_bulan AND m.usia_max_bulan

              AND m.tekstur = :texture

            ORDER BY m.nama, m.id, am.alergen_id
        """),
        {
            "age": age_months,
            "texture": texture,
        },
    ).mappings().all()

    menus = {}

    for row in rows:

        data = dict(row)

        menu_id = data["id"]
        allergen_id = data.pop("alergen_id")

        if menu_id not in menus:

            data["alergen_ids"] = []

            menus[menu_id] = data

        if allergen_id is not None:

            menus[menu_id]["alergen_ids"].append(
                allergen_id
            )

    return list(menus.values())
