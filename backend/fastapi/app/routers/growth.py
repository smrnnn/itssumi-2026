import json
from datetime import datetime, timezone, timedelta

from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
    Query,
)

from sqlalchemy import text

from app.database import engine

from app.routers.auth import (
    AuthContext,
    get_current_user,
)

from app.routers.profile import lock_current_account
from app.routers.children import find_child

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
    posisi_pengukuran, kondisi_anak,
    catatan_bunda, tempat_pengukuran
"""

WRITABLE_FIELDS = (
    "tanggal_pengukuran",
    "berat_badan",
    "tinggi_badan",
    "posisi_pengukuran",
    "kondisi_anak",
    "catatan_bunda",
    "tempat_pengukuran",
)


# ==========================================
# VALIDASI TANGGAL PENGUKURAN
# ==========================================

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


def serialize_record(row):

    values = dict(row)

    raw_conditions = values["kondisi_anak"]

    values["kondisi_anak"] = (
        json.loads(raw_conditions) or []
        if raw_conditions else []
    )

    return GrowthResponse(**values)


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


def prepare_values(data):

    values = data.model_dump(exclude_unset=True)

    if "kondisi_anak" in values:
        values["kondisi_anak"] = json.dumps(
            values["kondisi_anak"] or [],
            ensure_ascii=False,
        )

    return values


# ==========================================
# DAFTAR RIWAYAT PERTUMBUHAN
# ==========================================

@router.get("", response_model=list[GrowthResponse])
def list_growth(
    child_id: int,
    limit: int = Query(default=100, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        find_child(
            connection, child_id, context.user.id
        )

        rows = connection.execute(
            text(f"""
                SELECT {COLUMNS}
                FROM riwayat_pertumbuhan
                WHERE child_id = :child_id
                ORDER BY tanggal_pengukuran DESC, id DESC
                LIMIT :limit OFFSET :offset
            """),
            {
                "child_id": child_id,
                "limit": limit,
                "offset": offset,
            },
        ).mappings().all()

        return [serialize_record(row) for row in rows]


# ==========================================
# TAMBAH PENGUKURAN
# ==========================================

@router.post(
    "",
    response_model=GrowthResponse,
    status_code=201,
)
def create_growth(
    child_id: int,
    data: GrowthCreate,
    context: AuthContext = Depends(get_current_user),
):

    with engine.begin() as connection:

        lock_current_account(connection, context)

        child = find_child(
            connection,
            child_id,
            context.user.id,
            lock=True,
        )

        validate_measurement_date(
            data.tanggal_pengukuran,
            child.tanggal_lahir,
        )

        values = data.model_dump()

        values["kondisi_anak"] = json.dumps(
            data.kondisi_anak,
            ensure_ascii=False,
        )

        result = connection.execute(
            text("""
                INSERT INTO riwayat_pertumbuhan (
                    child_id, tanggal_pengukuran,
                    berat_badan, tinggi_badan,
                    posisi_pengukuran, kondisi_anak,
                    catatan_bunda, tempat_pengukuran,
                    created_at, updated_at
                )
                VALUES (
                    :child_id, :tanggal_pengukuran,
                    :berat_badan, :tinggi_badan,
                    :posisi_pengukuran, :kondisi_anak,
                    :catatan_bunda, :tempat_pengukuran,
                    NOW(), NOW()
                )
            """),
            {
                "child_id": child_id,
                **values,
            },
        )

        return find_record(
            connection,
            child_id,
            int(result.lastrowid),
        )


# ==========================================
# DETAIL PENGUKURAN
# ==========================================

@router.get("/{record_id}", response_model=GrowthResponse)
def get_growth(
    child_id: int,
    record_id: int,
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        find_child(
            connection, child_id, context.user.id
        )

        return find_record(
            connection, child_id, record_id
        )


# ==========================================
# KOREKSI PENGUKURAN
# ==========================================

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
            connection,
            child_id,
            context.user.id,
            lock=True,
        )

        record = find_record(
            connection,
            child_id,
            record_id,
            lock=True,
        )

        validate_measurement_date(
            data.tanggal_pengukuran
            or record.tanggal_pengukuran,
            child.tanggal_lahir,
        )

        values = prepare_values(data)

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

        return find_record(
            connection, child_id, record_id
        )
