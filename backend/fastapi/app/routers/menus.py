from typing import Literal

from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
    Query,
)

from sqlalchemy import text
from fastapi.responses import Response
from app.services.menu_photos import read_menu_photo

from app.database import engine

from app.routers.auth import (
    AuthContext,
    get_current_user,
)

from app.schemas.menus import (
    MenuResponse,
    MenuDetailResponse,
    IngredientResponse,
)

from app.schemas.children import AllergenResponse


router = APIRouter(
    prefix="/api/v1/menus",
    tags=["Menus"],
)


MENU_COLUMNS = """
    m.id,
    m.kategori_usia_id,
    k.nama AS kategori_usia_nama,
    m.nama,
    m.jenis_menu,
    m.deskripsi,
    m.foto_path,
    m.tekstur,
    m.durasi_menit,
    m.waktu_makan,
    m.usia_min_bulan,
    m.usia_max_bulan,
    m.porsi_gram,
    m.energi_kkal,
    m.protein_g,
    m.lemak_g,
    m.karbohidrat_g,
    m.serat_g,
    m.sumber_gizi
"""


# ==========================================
# DAFTAR MENU MAKANAN
# ==========================================

@router.get("", response_model=list[MenuResponse])
def list_menus(
    jenis_menu: Literal["utama", "selingan"] | None = None,
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    context: AuthContext = Depends(get_current_user),
):

    query = f"""
        SELECT {MENU_COLUMNS}
        FROM menu_makanan m
        JOIN kategori_usia k
            ON k.id = m.kategori_usia_id
        WHERE m.aktif = 1
              AND m.terverifikasi = 1
              AND m.diverifikasi_pada IS NOT NULL
              AND m.diverifikasi_oleh IS NOT NULL
              AND TRIM(COALESCE(m.catatan_verifikasi, '')) <> ''
    """

    params = {
        "limit": limit,
        "offset": offset,
    }

    if jenis_menu is not None:
        query += " AND m.jenis_menu = :jenis_menu"
        params["jenis_menu"] = jenis_menu

    query += """
        ORDER BY m.nama ASC, m.id ASC
        LIMIT :limit OFFSET :offset
    """

    with engine.connect() as connection:

        rows = connection.execute(
            text(query),
            params,
        ).mappings().all()

        return [MenuResponse(**row) for row in rows]


# ==========================================
# DETAIL MENU MAKANAN
# ==========================================

@router.get(
    "/{menu_id}",
    response_model=MenuDetailResponse,
)
def get_menu(
    menu_id: int,
    context: AuthContext = Depends(get_current_user),
):

    with engine.connect() as connection:

        menu = connection.execute(
            text(f"""
                SELECT
                    {MENU_COLUMNS},
                    m.cara_membuat
                FROM menu_makanan m
                JOIN kategori_usia k
                    ON k.id = m.kategori_usia_id
                WHERE m.id = :menu_id
                  AND m.aktif = 1
              AND m.terverifikasi = 1
              AND m.diverifikasi_pada IS NOT NULL
              AND m.diverifikasi_oleh IS NOT NULL
              AND TRIM(COALESCE(m.catatan_verifikasi, '')) <> ''
            """),
            {"menu_id": menu_id},
        ).mappings().one_or_none()

        if menu is None:
            raise HTTPException(
                status_code=404,
                detail="Menu makanan tidak ditemukan.",
            )

        ingredients = connection.execute(
            text("""
                SELECT
                    id, nama_bahan,
                    jumlah, satuan, urutan
                FROM bahan_menu
                WHERE menu_makanan_id = :menu_id
                ORDER BY urutan ASC, id ASC
            """),
            {"menu_id": menu_id},
        ).mappings().all()

        allergens = connection.execute(
            text("""
                SELECT
                    a.id,
                    a.nama,
                    a.keterangan
                FROM alergen a
                JOIN alergen_menu am
                    ON am.alergen_id = a.id
                WHERE am.menu_makanan_id = :menu_id
                ORDER BY a.id
            """),
            {"menu_id": menu_id},
        ).mappings().all()

        return MenuDetailResponse(
            **dict(menu),
            bahan=[
                IngredientResponse(**row)
                for row in ingredients
            ],
            alergen=[
                AllergenResponse(**row)
                for row in allergens
            ],
        )

# ==========================================
# FOTO MENU TERPUBLIKASI
# ==========================================

@router.get("/{menu_id}/photo", response_class=Response)
def get_menu_photo(
    menu_id: int,
    context: AuthContext = Depends(get_current_user),
):
    with engine.connect() as connection:
        row = connection.execute(
            text("""
                SELECT m.foto_path
                FROM menu_makanan m
                WHERE m.id = :menu_id
                  AND m.aktif = 1
                  AND m.terverifikasi = 1
                  AND m.diverifikasi_pada IS NOT NULL
                  AND m.diverifikasi_oleh IS NOT NULL
                  AND TRIM(COALESCE(m.catatan_verifikasi, '')) <> ''
            """),
            {"menu_id": menu_id},
        ).mappings().one_or_none()

    photo = read_menu_photo(row["foto_path"]) if row is not None else None
    if photo is None:
        raise HTTPException(
            status_code=404,
            detail="Foto menu tidak tersedia.",
        )

    media_type, content = photo
    return Response(
        content=content,
        media_type=media_type,
        headers={
            "Cache-Control": "private, no-store",
            "X-Content-Type-Options": "nosniff",
        },
    )
