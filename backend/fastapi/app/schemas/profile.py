from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    SecretStr,
    field_validator,
    model_validator,
)

from app.passwords import validate_password


class ProfileUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    name: str = Field(min_length=1, max_length=255)

    @field_validator("name")
    @classmethod
    def check_name(cls, value):
        value = value.strip()

        if not value:
            raise ValueError("Nama wajib diisi.")

        return value


class PasswordUpdate(BaseModel):
    model_config = ConfigDict(extra="forbid")

    current_password: SecretStr
    new_password: SecretStr
    new_password_confirmation: SecretStr

    @field_validator("new_password")
    @classmethod
    def check_password(cls, value):
        validate_password(value.get_secret_value())
        return value

    @model_validator(mode="after")
    def check_confirmation(self):

        current = self.current_password.get_secret_value()
        new = self.new_password.get_secret_value()
        confirmation = (
            self.new_password_confirmation.get_secret_value()
        )

        if new != confirmation:
            raise ValueError("Konfirmasi password tidak sesuai.")

        if current == new:
            raise ValueError("Password baru harus berbeda.")

        return self
