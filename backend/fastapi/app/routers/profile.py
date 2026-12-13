import hmac
import time

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import text

from app.database import engine

from app.passwords import (
    hash_password,
    verify_password,
)

from app.rate_limit import RateLimiter

from app.routers.auth import (
    AuthContext,
    get_current_user,
    is_mobile_user,
    password_fingerprint,
    unauthorized,
)

from app.schemas.auth import UserResponse
from app.schemas.profile import ProfileUpdate, PasswordUpdate


router = APIRouter(
    prefix="/api/v1/profile",
    tags=["Profile"],
)

password_limiter = RateLimiter(limit=5)


def lock_current_account(connection, context):

    row = connection.execute(
        text("""
            SELECT id, name, email, password
            FROM users
            WHERE id = :id
            FOR UPDATE
        """),
        {"id": context.user.id},
    ).mappings().one_or_none()

    if row is None:
        raise unauthorized()

    session = connection.execute(
        text("""
            SELECT password_fingerprint, expires_at
            FROM mobile_auth_sessions
            WHERE jti = :jti
              AND user_id = :id
            FOR UPDATE
        """),
        {
            "jti": context.jti,
            "id": context.user.id,
        },
    ).mappings().one_or_none()

    if session is None:
        raise unauthorized()

    if session["expires_at"] <= int(time.time()):
        raise unauthorized()

    if not hmac.compare_digest(
        session["password_fingerprint"],
        password_fingerprint(row["password"]),
    ):
        raise unauthorized()

    if not is_mobile_user(connection, row["id"]):
        raise unauthorized()

    return row


# ==========================================
# EDIT PROFIL
# ==========================================

@router.patch("", response_model=UserResponse)
def update_profile(
    data: ProfileUpdate,
    context: AuthContext = Depends(get_current_user),
):

    with engine.begin() as connection:

        row = lock_current_account(connection, context)

        connection.execute(
            text("""
                UPDATE users
                SET name = :name,
                    updated_at = NOW()
                WHERE id = :id
            """),
            {
                "name": data.name,
                "id": row["id"],
            },
        )

        return UserResponse(
            id=row["id"],
            name=data.name,
            email=row["email"],
        )


# ==========================================
# UBAH PASSWORD
# ==========================================

@router.put("/password")
def update_password(
    data: PasswordUpdate,
    context: AuthContext = Depends(get_current_user),
):

    password_limiter.check(str(context.user.id))

    with engine.begin() as connection:

        row = lock_current_account(connection, context)

        current_password = (
            data.current_password.get_secret_value()
        )

        if not verify_password(
            current_password,
            row["password"],
        ):
            raise HTTPException(
                status_code=400,
                detail="Password saat ini salah.",
            )

        new_hash = hash_password(
            data.new_password.get_secret_value()
        )

        connection.execute(
            text("""
                UPDATE users
                SET password = :password,
                    updated_at = NOW()
                WHERE id = :id
            """),
            {
                "password": new_hash,
                "id": row["id"],
            },
        )

        connection.execute(
            text("""
                DELETE FROM mobile_auth_sessions
                WHERE user_id = :id
            """),
            {"id": row["id"]},
        )

    return {
        "message": "Password berhasil diubah.",
        "login_required": True,
    }
