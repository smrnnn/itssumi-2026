from datetime import date, datetime, timezone, timedelta

from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
    Query,
)

from sqlalchemy import text

from app.database import engine
from app.routers.auth import AuthContext, get_current_user
from app.routers.profile import lock_current_account
from app.routers.children import find_child
from app.services.nutrition import calculate_age

from app.schemas.growth import (
    GrowthCreate,
    GrowthUpdate,
    GrowthResponse,
)


router = APIRouter(
    prefix="/api/v1/children/{child_id}/growth",
    tags=["Growth"],
)


COLUMNS = """
    id, child_id, tanggal_pengukuran,
    berat_badan, tinggi_badan,
    posisi_pengukuran, tempat_pengukuran
"""

WRITABLE_FIELDS = (
    "tanggal_pengukuran",
    "berat_badan",
    "tinggi_badan",
    "posisi_pengukuran",
    "tempat_pengukuran",
)


def validate_measurement_date(measured, birth):
    today = datetime.now(
        timezone(timedelta(hours=7))
    ).date()

    if measured < birth:
        raise HTTPException(
            status_code=422,
            detail="Pengukuran tidak boleh sebelum kelahiran.",
        )

    if measured > today:
        raise HTTPException(
            status_code=422,
            detail="Tanggal pengukuran tidak boleh di masa depan.",
        )

    months = (
        (measured.year - birth.year) * 12
        + measured.month - birth.month
        - int(measured.day < birth.day)
    )

    if not 0 <= months <= 59:
        raise HTTPException(
            status_code=422,
            detail="Usia saat pengukuran harus 0-59 bulan.",
        )


def default_position_for_age(age_months: int) -> str:
    return "terlentang" if age_months < 24 else "berdiri"


def serialize_record(row) -> GrowthResponse:
    return GrowthResponse(**dict(row))


def find_record(connection, child_id, record_id, lock=False):
    query = f"""
        SELECT {COLUMNS}
        FROM riwayat_pertumbuhan
        WHERE id = :record_id
          AND child_id = :child_id
    """
    if lock:
        query += " FOR UPDATE"

    row = connection.execute(
        text(query),
        {
            "record_id": record_id,
            "child_id": child_id,
        },
    ).mappings().one_or_none()

    if row is None:
        raise HTTPException(
            status_code=404,
            detail="Riwayat pertumbuhan tidak ditemukan.",
        )

    return serialize_record(row)


@router.get("", response_model=list[GrowthResponse])
def list_growth(
    child_id: int,
    month: int | None = Query(default=None, ge=1, le=12),
    year: int | None = Query(default=None, ge=2000, le=2100),
    from_date: date | None = Query(default=None, alias="from"),
    to_date: date | None = Query(default=None, alias="to"),
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    context: AuthContext = Depends(get_current_user),
):
    with engine.connect() as connection:
        find_child(connection, child_id, context.user.id)

        query = f"""
            SELECT {COLUMNS}
            FROM riwayat_pertumbuhan
            WHERE child_id = :child_id
        """
        params = {
            "child_id": child_id,
            "limit": limit,
            "offset": offset,
        }

        if month is not None:
            query += " AND MONTH(tanggal_pengukuran) = :month"
            params["month"] = month

        if year is not None:
            query += " AND YEAR(tanggal_pengukuran) = :year"
            params["year"] = year

        if from_date is not None:
            query += " AND tanggal_pengukuran >= :from_date"
            params["from_date"] = from_date

        if to_date is not None:
            query += " AND tanggal_pengukuran <= :to_date"
            params["to_date"] = to_date

        query += """
            ORDER BY tanggal_pengukuran DESC, id DESC
            LIMIT :limit OFFSET :offset
        """

        rows = connection.execute(text(query), params).mappings().all()
        return [serialize_record(row) for row in rows]


@router.post("", response_model=GrowthResponse, status_code=201)
def create_growth(
    child_id: int,
    data: GrowthCreate,
    context: AuthContext = Depends(get_current_user),
):
    with engine.begin() as connection:
        lock_current_account(connection, context)

        child = find_child(
            connection, child_id, context.user.id, lock=True
        )

        validate_measurement_date(
            data.tanggal_pengukuran,
            child.tanggal_lahir,
        )

        _, age_months = calculate_age(
            child.tanggal_lahir,
            data.tanggal_pengukuran,
        )
        position = (
            data.posisi_pengukuran
            or default_position_for_age(age_months)
        )

        result = connection.execute(
            text("""
                INSERT INTO riwayat_pertumbuhan (
                    child_id, tanggal_pengukuran,
                    berat_badan, tinggi_badan,
                    posisi_pengukuran, tempat_pengukuran,
                    created_at, updated_at
                )
                VALUES (
                    :child_id, :tanggal_pengukuran,
                    :berat_badan, :tinggi_badan,
                    :posisi_pengukuran, :tempat_pengukuran,
                    NOW(), NOW()
                )
            """),
            {
                "child_id": child_id,
                "tanggal_pengukuran": data.tanggal_pengukuran,
                "berat_badan": data.berat_badan,
                "tinggi_badan": data.tinggi_badan,
                "posisi_pengukuran": position,
                "tempat_pengukuran": data.tempat_pengukuran,
            },
        )

        return find_record(
            connection, child_id, int(result.lastrowid)
        )


@router.get("/{record_id}", response_model=GrowthResponse)
def get_growth(
    child_id: int,
    record_id: int,
    context: AuthContext = Depends(get_current_user),
):
    with engine.connect() as connection:
        find_child(connection, child_id, context.user.id)
        return find_record(connection, child_id, record_id)


@router.patch("/{record_id}", response_model=GrowthResponse)
def update_growth(
    child_id: int,
    record_id: int,
    data: GrowthUpdate,
    context: AuthContext = Depends(get_current_user),
):
    with engine.begin() as connection:
        lock_current_account(connection, context)

        child = find_child(
            connection, child_id, context.user.id, lock=True
        )

        record = find_record(
            connection, child_id, record_id, lock=True
        )

        validate_measurement_date(
            data.tanggal_pengukuran or record.tanggal_pengukuran,
            child.tanggal_lahir,
        )

        values = data.model_dump(exclude_unset=True)

        fields = [
            f"{key} = :{key}"
            for key in WRITABLE_FIELDS
            if key in values
        ]
        fields.append("updated_at = NOW()")

        connection.execute(
            text(
                "UPDATE riwayat_pertumbuhan SET "
                + ", ".join(fields)
                + " WHERE id = :record_id"
                + " AND child_id = :child_id"
            ),
            {
                **values,
                "record_id": record_id,
                "child_id": child_id,
            },
        )

        return find_record(connection, child_id, record_id)