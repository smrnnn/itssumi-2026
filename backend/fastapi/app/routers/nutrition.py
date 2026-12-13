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
