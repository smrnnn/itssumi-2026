from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError

from app.database import engine

from app.routers.auth import (
    AuthContext,
    get_current_user,
)

from app.routers.profile import lock_current_account

from app.schemas.children import (
    ChildCreate,
    ChildUpdate,
    ChildResponse,
    AllergenResponse,
    AllergyUpdate,
)


router = APIRouter(
    prefix="/api/v1",
    tags=["Children and Allergies"],
)


# ==========================================
# FUNGSI PENDUKUNG
# ==========================================

def find_child(connection, child_id, user_id, lock=False):

    query = """
        SELECT id, nama, tanggal_lahir, jenis_kelamin
        FROM children
        WHERE id = :child_id
          AND user_id = :user_id
    """

    if lock:
        query += " FOR UPDATE"

    row = connection.execute(
        text(query),
        {
            "child_id": child_id,
            "user_id": user_id,
        },
    ).mappings().one_or_none()

    if row is None:
        raise HTTPException(
            status_code=404,
            detail="Data anak tidak ditemukan.",
        )

    return ChildResponse(**row)


def read_allergies(connection, child_id):

    rows = connection.execute(
        text("""
            SELECT a.id, a.nama, a.keterangan
            FROM alergen a
            JOIN alergen_anak aa
                ON aa.alergen_id = a.id
            WHERE aa.child_id = :child_id
            ORDER BY a.id
        """),
        {"child_id": child_id},
    ).mappings().all()

    return [AllergenResponse(**row) for row in rows]


# ==========================================
# DAFTAR DATA ANAK
# ==========================================

@router.get("/children", response_model=list[ChildResponse])
def list_children(
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        rows = connection.execute(
            text("""
                SELECT id, nama, tanggal_lahir, jenis_kelamin
                FROM children
                WHERE user_id = :user_id
                ORDER BY id
            """),
            {"user_id": context.user.id},
        ).mappings().all()

        return [ChildResponse(**row) for row in rows]


# ==========================================
# TAMBAH DATA ANAK
# ==========================================

@router.post(
    "/children",
    response_model=ChildResponse,
    status_code=201,
)
def create_child(
    data: ChildCreate,
    context: AuthContext = Depends(get_current_user),
):

    try:
        with engine.begin() as connection:

            lock_current_account(connection, context)

            existing = connection.execute(
                text("""
                    SELECT id FROM children
                    WHERE user_id = :user_id
                """),
                {"user_id": context.user.id},
            ).scalar_one_or_none()

            if existing is not None:
                raise HTTPException(
                    status_code=409,
                    detail="Profil anak sudah tersedia.",
                )

            result = connection.execute(
                text("""
                    INSERT INTO children (
                        user_id, nama, tanggal_lahir,
                        jenis_kelamin, created_at, updated_at
                    )
                    VALUES (
                        :user_id, :nama, :tanggal_lahir,
                        :jenis_kelamin, NOW(), NOW()
                    )
                """),
                {
                    "user_id": context.user.id,
                    **data.model_dump(),
                },
            )

            return find_child(
                connection,
                int(result.lastrowid),
                context.user.id,
            )

    except IntegrityError as error:

        if error.orig.args[0] == 1062:
            raise HTTPException(
                status_code=409,
                detail="Profil anak sudah tersedia.",
            ) from None

        raise


# ==========================================
# DETAIL DATA ANAK
# ==========================================

@router.get(
    "/children/{child_id}",
    response_model=ChildResponse,
)
def get_child(
    child_id: int,
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:
        return find_child(
            connection, child_id, context.user.id
        )


# ==========================================
# EDIT DATA ANAK
# ==========================================

@router.patch(
    "/children/{child_id}",
    response_model=ChildResponse,
)
def update_child(
    child_id: int,
    data: ChildUpdate,
    context: AuthContext = Depends(get_current_user),
):

    with engine.begin() as connection:

        lock_current_account(connection, context)

        find_child(
            connection, child_id,
            context.user.id, lock=True
        )

        values = data.model_dump(exclude_unset=True)

        if "tanggal_lahir" in values:

            earliest = connection.execute(
                text("""
                    SELECT MIN(tanggal_pengukuran)
                    FROM riwayat_pertumbuhan
                    WHERE child_id = :child_id
                """),
                {"child_id": child_id},
            ).scalar_one()

            if (
                earliest is not None
                and values["tanggal_lahir"] > earliest
            ):
                raise HTTPException(
                    status_code=422,
                    detail=(
                        "Tanggal lahir tidak boleh melebihi "
                        "tanggal pengukuran pertama."
                    ),
                )


        allowed = [
            "nama",
            "tanggal_lahir",
            "jenis_kelamin",
        ]

        fields = [
            f"{key} = :{key}"
            for key in allowed
            if key in values
        ]

        fields.append("updated_at = NOW()")

        connection.execute(
            text(
                "UPDATE children SET "
                + ", ".join(fields)
                + " WHERE id = :child_id"
                + " AND user_id = :user_id"
            ),
            {
                **values,
                "child_id": child_id,
                "user_id": context.user.id,
            },
        )

        return find_child(
            connection, child_id, context.user.id
        )


# ==========================================
# REFERENSI ALERGEN
# ==========================================

@router.get(
    "/allergens",
    response_model=list[AllergenResponse],
)
def list_allergens(
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        rows = connection.execute(
            text("""
                SELECT id, nama, keterangan
                FROM alergen
                ORDER BY id
            """)
        ).mappings().all()

        return [AllergenResponse(**row) for row in rows]


# ==========================================
# LIHAT ALERGI ANAK
# ==========================================

@router.get(
    "/children/{child_id}/allergies",
    response_model=list[AllergenResponse],
)
def get_allergies(
    child_id: int,
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        find_child(
            connection, child_id, context.user.id
        )

        return read_allergies(connection, child_id)


# ==========================================
# PERBARUI ALERGI ANAK
# ==========================================

@router.put(
    "/children/{child_id}/allergies",
    response_model=list[AllergenResponse],
)
def update_allergies(
    child_id: int,
    data: AllergyUpdate,
    context: AuthContext = Depends(get_current_user),
):

    with engine.begin() as connection:

        lock_current_account(connection, context)

        find_child(
            connection, child_id,
            context.user.id, lock=True
        )

        valid_ids = set(
            connection.execute(
                text("SELECT id FROM alergen")
            ).scalars().all()
        )

        if not set(data.alergen_ids).issubset(valid_ids):
            raise HTTPException(
                status_code=422,
                detail="Referensi alergen tidak valid.",
            )

        connection.execute(
            text("""
                DELETE FROM alergen_anak
                WHERE child_id = :child_id
            """),
            {"child_id": child_id},
        )

        if data.alergen_ids:
            connection.execute(
                text("""
                    INSERT INTO alergen_anak (
                        child_id, alergen_id,
                        created_at, updated_at
                    )
                    VALUES (
                        :child_id, :alergen_id,
                        NOW(), NOW()
                    )
                """),
                [
                    {
                        "child_id": child_id,
                        "alergen_id": allergen_id,
                    }
                    for allergen_id in data.alergen_ids
                ],
            )

        return read_allergies(connection, child_id)
