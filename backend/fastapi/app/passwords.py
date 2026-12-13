import bcrypt


BCRYPT_ROUNDS = 12


def validate_password(password: str) -> bytes:
    if not isinstance(password, str):
        raise ValueError("Password tidak valid.")

    if len(password) < 8:
        raise ValueError(
            "Password minimal 8 karakter."
        )

    encoded = password.encode("utf-8")

    if len(encoded) > 72:
        raise ValueError(
            "Password maksimal 72 byte."
        )

    if b"\x00" in encoded:
        raise ValueError(
            "Password mengandung karakter tidak valid."
        )

    return encoded


def hash_password(password: str) -> str:
    encoded = validate_password(password)

    hashed = bcrypt.hashpw(
        encoded,
        bcrypt.gensalt(
            rounds=BCRYPT_ROUNDS,
            prefix=b"2b",
        ),
    )

    # Gunakan format bcrypt yang kompatibel
    # dengan password Laravel/PHP.
    return (
        b"$2y$" + hashed[4:]
    ).decode("ascii")


def verify_password(
    password: str,
    hashed_password: str,
) -> bool:

    try:
        encoded = password.encode("utf-8")

        if not 1 <= len(encoded) <= 72:
            return False

        if b"\x00" in encoded:
            return False

        return bcrypt.checkpw(
            encoded,
            hashed_password.encode("ascii"),
        )

    except (ValueError, TypeError, AttributeError):
        return False
