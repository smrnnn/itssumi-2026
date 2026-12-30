from datetime import date

from pydantic import BaseModel


class AKGResponse(BaseModel):
    child_id: int

    usia_hari: int
    usia_bulan: int
    tanggal_acuan: date

    kategori_usia_id: int
    kategori_usia_nama: str

    usia_min_bulan: int
    usia_max_bulan: int

    energi_kkal: int
    protein_g: float
    lemak_g: float
    karbohidrat_g: float
    serat_g: float
    air_ml: int

    sumber: str
    catatan: str


class GrowthSummaryResponse(BaseModel):
    child_id: int
    record_id: int
    tanggal_pengukuran: date
    usia_bulan: int

    status: str
    label: str
    ringkasan: str
    fokus_gizi: list[str] = []

    catatan: str | None = None