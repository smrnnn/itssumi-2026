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


class ZScoreResult(BaseModel):
    indeks: str
    nilai_pengukuran: float | None
    z_score: float | None
    status: str | None
    perlu_verifikasi: bool
    catatan: str | None


class AssessmentResponse(BaseModel):
    child_id: int
    record_id: int
    tanggal_pengukuran: date

    usia_hari: int
    usia_bulan: int
    jenis_kelamin: str

    berat_badan: float
    tinggi_badan_asli: float
    tinggi_badan_koreksi: float | None
    posisi_pengukuran: str | None

    imt: float | None

    hasil: list[ZScoreResult]
    perlu_verifikasi: bool
    metode: str
    catatan: str
