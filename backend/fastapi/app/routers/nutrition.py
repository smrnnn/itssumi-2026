from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
)

from sqlalchemy import text

from app.database import engine

from app.routers.auth import (
    AuthContext,
    get_current_user,
)

from app.routers.children import find_child
from app.routers.growth import find_record

from app.schemas.nutrition import (
    AKGResponse,
    GrowthSummaryResponse,
)
from app.schemas.recommendation import (
    RecommendationRequest,
    RecommendationResponse,
    RecommendationItem,
)

from app.services.nutrition import (
    local_today,
    get_akg,
    InvalidAgeError,
    NutritionReferenceError,
)

from app.services.anthropometry import assess_growth

from app.services.recommendation import (
    filter_recommendations,
    calculate_nutrition_contribution,
)

from app.services.recommendation_repository import (
    load_candidate_menus,
)


router = APIRouter(
    prefix="/api/v1/children/{child_id}/nutrition",
    tags=["Nutrition"],
)


# Status normal untuk masing-masing indeks (Permenkes 2/2020)
NORMAL_STATUSES = {
    "Berat badan normal",
    "Normal",
    "Gizi baik",
}


def summarize_assessment(assessment: dict) -> GrowthSummaryResponse:
    hasil = assessment["hasil"]
    flagged = assessment["perlu_verifikasi"]

    masalah = []
    fokus = set()

    for item in hasil:
        kode = item["indeks"]
        status = item["status"]
        perlu_verif = item["perlu_verifikasi"]

        if perlu_verif:
            masalah.append("pengukuran perlu diperiksa")
            continue

        if status in NORMAL_STATUSES:
            continue

        # Status menyimpang → catat ringkas
        if kode == "BB_U":
            masalah.append("berat badan kurang sesuai usia")
            fokus.update(["energi_kkal", "protein_g"])
        elif kode in ("PB_U", "TB_U"):
            masalah.append("tinggi badan kurang sesuai usia")
            fokus.add("protein_g")
        elif kode in ("BB_PB", "BB_TB"):
            masalah.append("berat tidak sesuai tinggi badan")
            fokus.update(["energi_kkal", "protein_g"])
        elif kode == "IMT_U":
            masalah.append("status gizi berdasarkan IMT perlu perhatian")
            fokus.update(["energi_kkal", "protein_g", "serat_g"])

    if flagged or masalah:
        ringkasan_teks = (
            "Perlu perhatian: " + "; ".join(dict.fromkeys(masalah)) + "."
            if masalah else
            "Perlu perhatian: hasil pengukuran perlu diperiksa ulang."
        )
        return GrowthSummaryResponse(
            child_id=assessment["child_id"],
            record_id=assessment["record_id"],
            tanggal_pengukuran=assessment["tanggal_pengukuran"],
            usia_bulan=assessment["usia_bulan"],
            status="perlu_perhatian",
            label="Perlu perhatian",
            ringkasan=ringkasan_teks,
            fokus_gizi=sorted(fokus),
            catatan="Pantau pertumbuhan dan konsultasikan bila perlu.",
        )

    return GrowthSummaryResponse(
        child_id=assessment["child_id"],
        record_id=assessment["record_id"],
        tanggal_pengukuran=assessment["tanggal_pengukuran"],
        usia_bulan=assessment["usia_bulan"],
        status="sesuai_usia",
        label="Sesuai usia",
        ringkasan="Pertumbuhan anak sesuai rentang usia.",
        fokus_gizi=[],
        catatan=None,
    )


@router.get("/akg", response_model=AKGResponse)
def get_child_akg(
    child_id: int,
    context: AuthContext = Depends(get_current_user),
):
    with engine.connect() as connection:
        child = find_child(
            connection, child_id, context.user.id
        )

        try:
            result = get_akg(
                connection,
                child.tanggal_lahir,
                local_today(),
            )
        except InvalidAgeError as error:
            raise HTTPException(
                status_code=422,
                detail=str(error),
            ) from None
        except NutritionReferenceError:
            raise HTTPException(
                status_code=503,
                detail="Referensi AKG belum tersedia.",
            ) from None

        return AKGResponse(child_id=child.id, **result)


@router.get(
    "/assessment/{record_id}",
    response_model=GrowthSummaryResponse,
)
def get_assessment(
    child_id: int,
    record_id: int,
    context: AuthContext = Depends(get_current_user),
):
    with engine.connect() as connection:
        child = find_child(
            connection, child_id, context.user.id
        )
        record = find_record(connection, child_id, record_id)

        try:
            result = assess_growth(connection, child, record)
        except NutritionReferenceError:
            raise HTTPException(
                status_code=503,
                detail="Referensi antropometri belum tersedia.",
            ) from None
        except ValueError:
            raise HTTPException(
                status_code=422,
                detail="Data pengukuran perlu diperiksa kembali.",
            ) from None

        return summarize_assessment(result)


@router.post(
    "/recommendations",
    response_model=RecommendationResponse,
)
def get_recommendations(
    child_id: int,
    data: RecommendationRequest,
    context: AuthContext = Depends(get_current_user),
):
    today = local_today()

    with engine.connect() as connection:
        child = find_child(
            connection, child_id, context.user.id
        )

        try:
            akg = get_akg(
                connection, child.tanggal_lahir, today
            )
        except InvalidAgeError as error:
            raise HTTPException(
                status_code=422,
                detail=str(error),
            ) from None
        except NutritionReferenceError:
            raise HTTPException(
                status_code=503,
                detail="Referensi AKG belum tersedia.",
            ) from None

        age = akg["usia_bulan"]

        def respond(status, reason, menus=None):
            return RecommendationResponse(
                child_id=child_id,
                usia_bulan=age,
                status=status,
                alasan=reason,
                menus=menus or [],
                catatan=(
                    "Kandidat menu berdasarkan usia dan alergi. "
                    "Bukan diagnosis atau pengganti terapi gizi."
                ),
            )

        if age < 6:
            return respond(
                "belum_usia_mpasi",
                "Anak belum memasuki usia MPASI.",
            )

        allergen_ids = connection.execute(
            text("""
                SELECT alergen_id
                FROM alergen_anak
                WHERE child_id = :child_id
                ORDER BY alergen_id
            """),
            {"child_id": child_id},
        ).scalars().all()

        if (
            not data.allergy_confirmed
            or len(set(data.alergen_ids)) != len(data.alergen_ids)
            or set(data.alergen_ids) != set(allergen_ids)
        ):
            return respond(
                "konfirmasi_alergi",
                "Konfirmasi kembali daftar alergi anak.",
            )

        if data.other_known_allergy:
            return respond(
                "alergi_lain",
                "Terdapat alergi di luar daftar sistem.",
            )

        # Rekomendasi menu tidak diblokir oleh status pertumbuhan
        candidates = load_candidate_menus(connection, age)

        selected = filter_recommendations(
            candidates,
            age,
            allergen_ids,
            allergy_confirmed=data.allergy_confirmed,
            other_known_allergy=data.other_known_allergy,
            clinical_review_required=False,
        )

        menus = [
            RecommendationItem(
                **menu,
                kontribusi_akg_persen=
                    calculate_nutrition_contribution(menu, akg),
            )
            for menu in selected
        ]

        if not menus:
            return respond(
                "menu_belum_tersedia",
                "Belum ada menu yang cocok untuk profil ini.",
            )

        return respond(
            "berhasil",
            "Rekomendasi menu tersedia.",
            menus,
        )