from typing import Annotated, Literal

from pydantic import BaseModel, Field, StrictBool, ConfigDict


class RecommendationRequest(BaseModel):

    model_config = ConfigDict(extra="forbid")

    allergy_confirmed: StrictBool
    other_known_allergy: StrictBool
    clinical_concern: StrictBool
    feeding_ready: StrictBool

    alergen_ids: list[
        Annotated[int, Field(strict=True, gt=0)]
    ] = Field(max_length=100)


class RecommendationItem(BaseModel):

    id: int
    nama: str
    jenis_menu: Literal["utama", "selingan"]

    tekstur: str
    foto_path: str | None

    porsi_gram: float
    energi_kkal: float
    protein_g: float
    lemak_g: float
    karbohidrat_g: float
    serat_g: float

    sumber_gizi: str
    alergen_ids: list[int]

    kontribusi_akg_persen: dict[str, float | None]


class RecommendationResponse(BaseModel):

    child_id: int
    usia_bulan: int
    status: str
    alasan: str

    menus: list[RecommendationItem]

    catatan: str
