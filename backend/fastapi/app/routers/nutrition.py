from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
)

from app.database import engine

from app.routers.auth import (
    AuthContext,
    get_current_user,
)

from app.routers.children import find_child

from app.schemas.nutrition import AKGResponse

from app.services.nutrition import (
    local_today,
    get_akg,
    InvalidAgeError,
    NutritionReferenceError,
)


router = APIRouter(
    prefix="/api/v1/children/{child_id}/nutrition",
    tags=["Nutrition"],
)


@router.get(
    "/akg",
    response_model=AKGResponse,
)
def get_child_akg(
    child_id: int,
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        child = find_child(
            connection,
            child_id,
            context.user.id,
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

        return AKGResponse(
            child_id=child.id,
            **result,
        )


from app.routers.growth import find_record
from app.schemas.nutrition import AssessmentResponse
from app.services.anthropometry import assess_growth


@router.get(
    "/assessment/{record_id}",
    response_model=AssessmentResponse,
)
def get_assessment(
    child_id: int,
    record_id: int,
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        child = find_child(
            connection,
            child_id,
            context.user.id,
        )

        record = find_record(
            connection,
            child_id,
            record_id,
        )

        try:

            result = assess_growth(
                connection, child, record
            )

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

        return AssessmentResponse(**result)


from sqlalchemy import text

from app.schemas.recommendation import (
    RecommendationRequest,
    RecommendationResponse,
    RecommendationItem,
)

from app.services.recommendation import (
    filter_recommendations,
    calculate_nutrition_contribution,
)

from app.services.recommendation_repository import (
    load_candidate_menus,
)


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
            connection,
            child_id,
            context.user.id,
        )

        try:
            akg = get_akg(
                connection,
                child.tanggal_lahir,
                today,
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
                    "Kandidat menu berdasarkan informasi yang tersedia. "
                    "Bukan jaminan bebas alergen, diagnosis, "
                    "atau pengganti terapi gizi."
                ),
            )

        # MPASI belum diberikan sebelum usia 6 bulan.
        if age < 6:
            return respond(
                "belum_usia_mpasi",
                "Anak belum memasuki usia MPASI.",
            )

        # Ambil daftar alergi anak yang tersimpan.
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
                "Terdapat alergi di luar referensi sistem.",
            )

        if data.clinical_concern or not data.feeding_ready:
            return respond(
                "perlu_peninjauan",
                "Kondisi atau kemampuan makan anak perlu ditinjau.",
            )

        # Ambil pengukuran pertumbuhan terbaru.
        latest_id = connection.execute(
            text("""
                SELECT id
                FROM riwayat_pertumbuhan
                WHERE child_id = :child_id
                ORDER BY tanggal_pengukuran DESC, id DESC
                LIMIT 1
            """),
            {"child_id": child_id},
        ).scalar_one_or_none()

        if latest_id is None:
            return respond(
                "data_pertumbuhan_belum_ada",
                "Lengkapi data pertumbuhan anak terlebih dahulu.",
            )

        record = find_record(
            connection,
            child_id,
            latest_id,
        )

        measurement_age = (
            today - record.tanggal_pengukuran
        ).days

        # Aturan konservatif internal aplikasi.
        if not 0 <= measurement_age <= 30:
            return respond(
                "pengukuran_perlu_diperbarui",
                "Data pertumbuhan perlu diperbarui.",
            )

        try:
            assessment = assess_growth(
                connection,
                child,
                record,
            )

        except NutritionReferenceError:
            raise HTTPException(
                status_code=503,
                detail="Referensi antropometri belum tersedia.",
            ) from None

        except ValueError:
            return respond(
                "perlu_peninjauan",
                "Data pengukuran perlu diperiksa kembali.",
            )

        normal_statuses = {
            "Berat badan normal",
            "Normal",
            "Gizi baik",
        }

        review_required = (
            assessment["perlu_verifikasi"]
            or len(assessment["hasil"]) != 4
            or any(
                item["status"] not in normal_statuses
                for item in assessment["hasil"]
            )
        )

        if review_required:
            return respond(
                "perlu_peninjauan",
                "Hasil pertumbuhan memerlukan penilaian tenaga kesehatan.",
            )

        # Ambil dan saring kandidat menu.
        candidates = load_candidate_menus(
            connection,
            age,
        )

        selected = filter_recommendations(
            candidates,
            age,
            allergen_ids,
            allergy_confirmed=data.allergy_confirmed,
            other_known_allergy=data.other_known_allergy,
            clinical_review_required=review_required,
        )

        menus = [
            RecommendationItem(
                **menu,
                kontribusi_akg_persen=
                    calculate_nutrition_contribution(
                        menu,
                        akg,
                    ),
            )
            for menu in selected
        ]

        if not menus:
            return respond(
                "menu_belum_tersedia",
                "Belum ada menu yang memenuhi seluruh kriteria.",
            )

        return respond(
            "berhasil",
            "Kandidat menu ditemukan berdasarkan profil anak.",
            menus,
        )
