from datetime import date
from decimal import Decimal
from typing import Annotated, Literal

from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    StringConstraints,
    model_validator,
)


Measurement = Annotated[
    Decimal,
    Field(gt=0, max_digits=6, decimal_places=2)
]

Position = Literal["terlentang", "berdiri"]

Condition = Annotated[
    str,
    StringConstraints(
        strip_whitespace=True,
        min_length=1,
        max_length=100,
    )
]

Conditions = Annotated[
    list[Condition],
    Field(max_length=20)
]

Note = Annotated[str, Field(max_length=2000)]
Location = Annotated[str, Field(max_length=150)]


class GrowthCreate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    tanggal_pengukuran: date
    berat_badan: Measurement
    tinggi_badan: Measurement
    posisi_pengukuran: Position

    kondisi_anak: Conditions = Field(default_factory=list)
    catatan_bunda: Note | None = None
    tempat_pengukuran: Location | None = None


class GrowthUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    tanggal_pengukuran: date | None = None
    berat_badan: Measurement | None = None
    tinggi_badan: Measurement | None = None
    posisi_pengukuran: Position | None = None

    kondisi_anak: Conditions | None = None
    catatan_bunda: Note | None = None
    tempat_pengukuran: Location | None = None

    @model_validator(mode="after")
    def validate_update(self):

        if not self.model_fields_set:
            raise ValueError("Tidak ada data yang diperbarui.")

        required = {
            "tanggal_pengukuran",
            "berat_badan",
            "tinggi_badan",
            "posisi_pengukuran",
        }

        for field in required & self.model_fields_set:
            if getattr(self, field) is None:
                raise ValueError("Data pengukuran wajib diisi.")

        return self


class GrowthResponse(BaseModel):
    id: int
    child_id: int

    tanggal_pengukuran: date
    berat_badan: float
    tinggi_badan: float
    posisi_pengukuran: Position | None

    kondisi_anak: list[str]
    catatan_bunda: str | None
    tempat_pengukuran: str | None
