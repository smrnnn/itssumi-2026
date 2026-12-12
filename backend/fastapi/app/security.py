import os
from datetime import datetime, timedelta, timezone
from uuid import uuid4

import jwt
from jwt.exceptions import InvalidTokenError


SECRET_KEY = bytes.fromhex(
    os.environ["JWT_SECRET_KEY"]
)

ALGORITHM = "HS256"
ISSUER = "itssumi-api"
AUDIENCE = "itssumi-mobile"

ACCESS_TOKEN_MINUTES = int(
    os.environ.get("JWT_ACCESS_TOKEN_MINUTES", "30")
)

if len(SECRET_KEY) < 32:
    raise RuntimeError("JWT secret is too short.")

if not 1 <= ACCESS_TOKEN_MINUTES <= 60:
    raise RuntimeError("Invalid access token lifetime.")


def create_access_token(user_id: int) -> str:
    if type(user_id) is not int or user_id <= 0:
        raise ValueError("Invalid user ID.")

    now = datetime.now(timezone.utc)

    payload = {
        "sub": str(user_id),
        "iat": now,
        "nbf": now,
        "exp": now + timedelta(
            minutes=ACCESS_TOKEN_MINUTES
        ),
        "iss": ISSUER,
        "aud": AUDIENCE,
        "jti": str(uuid4()),
        "type": "access",
    }

    return jwt.encode(
        payload,
        SECRET_KEY,
        algorithm=ALGORITHM,
    )


def decode_access_token(token: str) -> dict:
    payload = jwt.decode(
        token,
        SECRET_KEY,
        algorithms=[ALGORITHM],
        issuer=ISSUER,
        audience=AUDIENCE,
        options={
            "require": [
                "sub", "iat", "nbf", "exp",
                "iss", "aud", "jti", "type"
            ]
        },
    )

    if payload["type"] != "access":
        raise InvalidTokenError("Invalid token type.")

    subject = payload["sub"]

    if not (
        subject.isascii()
        and subject.isdigit()
        and int(subject) > 0
    ):
        raise InvalidTokenError("Invalid subject.")

    return payload
