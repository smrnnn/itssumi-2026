from datetime import date, datetime, timezone, timedelta
from typing import Literal, Annotated

from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    field_validator,
    model_validator,
)


def validate_birth_date(value: date) -> date:
    today = datetime.now(
        timezone(timedelta(hours=7))
    ).date()

    if value > today:
        raise ValueError("Tanggal lahir tidak valid.")

    months = (
        (today.year - value.year) * 12
        + today.month - value.month
        - int(today.day < value.day)
    )

    if not 0 <= months <= 59:
        raise ValueError("Usia anak harus 0-59 bulan.")

    return value


def clean_name(value: str) -> str:
    value = value.strip()

    if not value:
        raise ValueError("Nama anak wajib diisi.")

    return value


class ChildCreate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    nama: str = Field(min_length=1, max_length=150)
    tanggal_lahir: date
    jenis_kelamin: Literal["L", "P"]

    @field_validator("nama")
    @classmethod
    def check_name(cls, value):
        return clean_name(value)

    @field_validator("tanggal_lahir")
    @classmethod
    def check_birth_date(cls, value):
        return validate_birth_date(value)


class ChildUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    nama: str | None = Field(default=None, max_length=150)
    tanggal_lahir: date | None = None
    jenis_kelamin: Literal["L", "P"] | None = None

    @field_validator("nama")
    @classmethod
    def check_name(cls, value):
        return clean_name(value) if value is not None else value

    @field_validator("tanggal_lahir")
    @classmethod
    def check_birth_date(cls, value):
        return validate_birth_date(value) if value is not None else value

    @model_validator(mode="after")
    def check_fields(self):
        if not self.model_fields_set:
            raise ValueError("Tidak ada data yang diperbarui.")

        for field in self.model_fields_set:
            if getattr(self, field) is None:
                raise ValueError("Data tidak boleh kosong.")

        return self


class ChildResponse(BaseModel):
    id: int
    nama: str
    tanggal_lahir: date
    jenis_kelamin: Literal["L", "P"]


class AllergenResponse(BaseModel):
    id: int
    nama: str
    keterangan: str | None = None


class AllergyUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    alergen_ids: list[
        Annotated[int, Field(strict=True, gt=0)]
    ] = Field(max_length=100)

    @field_validator("alergen_ids")
    @classmethod
    def check_duplicates(cls, value):
        if len(value) != len(set(value)):
            raise ValueError("Alergen tidak boleh duplikat.")

        return value
