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
