from pydantic import (
    BaseModel,
    EmailStr,
    Field,
    SecretStr,
    field_validator,
    model_validator,
    ConfigDict,
)

from app.passwords import validate_password


class RegisterRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str = Field(
        min_length=1,
        max_length=255,
    )

    email: EmailStr = Field(max_length=255)

    password: SecretStr
    password_confirmation: SecretStr

    @field_validator("name")
    @classmethod
    def validate_name(cls, value):
        value = value.strip()

        if not value:
            raise ValueError("Nama wajib diisi.")

        return value

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value):
        return value.lower()

    @field_validator("password")
    @classmethod
    def check_password(cls, value):
        validate_password(value.get_secret_value())
        return value

    @model_validator(mode="after")
    def check_confirmation(self):
        if (
            self.password.get_secret_value()
            != self.password_confirmation.get_secret_value()
        ):
            raise ValueError(
                "Konfirmasi password tidak sesuai."
            )

        return self


class LoginRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    email: EmailStr = Field(max_length=255)
    password: SecretStr

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value):
        return value.lower()


class UserResponse(BaseModel):
    id: int
    name: str
    email: EmailStr


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int
    user: UserResponse
