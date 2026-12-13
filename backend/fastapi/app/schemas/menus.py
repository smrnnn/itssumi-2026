from typing import Literal
from pydantic import BaseModel

from app.schemas.children import AllergenResponse


class MenuResponse(BaseModel):
    id: int
    kategori_usia_id: int
    kategori_usia_nama: str

    nama: str
    jenis_menu: Literal["utama", "selingan"]

    deskripsi: str | None
    foto_path: str | None
    tekstur: str | None
    durasi_menit: int | None
    waktu_makan: str | None

    usia_min_bulan: int | None
    usia_max_bulan: int | None
    porsi_gram: float | None

    energi_kkal: float | None
    protein_g: float | None
    lemak_g: float | None
    karbohidrat_g: float | None
    serat_g: float | None

    sumber_gizi: str | None


class IngredientResponse(BaseModel):
    id: int
    nama_bahan: str
    jumlah: float | None
    satuan: str | None
    urutan: int


class MenuDetailResponse(MenuResponse):
    cara_membuat: str | None
    bahan: list[IngredientResponse]
    alergen: list[AllergenResponse]
