import hashlib
import hmac
import time
from dataclasses import dataclass

from fastapi import APIRouter, Depends, HTTPException, Response
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

from jwt.exceptions import InvalidTokenError
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError

from app.database import engine
from app.rate_limit import (
    limit_auth_ip,
    limit_login_account,
)

from app.passwords import (
    hash_password,
    verify_password,
)

from app.security import (
    SECRET_KEY,
    ACCESS_TOKEN_MINUTES,
    create_access_token,
    decode_access_token,
)

from app.schemas.auth import (
    RegisterRequest,
    LoginRequest,
    UserResponse,
    AuthResponse,
)


router = APIRouter(
    prefix="/api/v1/auth",
    tags=["Authentication"],
)

bearer = HTTPBearer(auto_error=False)

MODEL_TYPE = r"App\Models\User"

DUMMY_HASH = hash_password("Dummy-password-not-an-account")


@dataclass
class AuthContext:
    user: UserResponse
    jti: str


# ==========================================
# FUNGSI PENDUKUNG
# ==========================================

def unauthorized(message="Sesi tidak valid atau telah berakhir."):
    return HTTPException(
        status_code=401,
        detail=message,
        headers={"WWW-Authenticate": "Bearer"},
    )


def password_fingerprint(password_hash: str) -> str:
    return hmac.new(
        SECRET_KEY,
        b"password-session:" + password_hash.encode("utf-8"),
        hashlib.sha256,
    ).hexdigest()


def is_mobile_user(connection, user_id: int) -> bool:
    roles = connection.execute(
        text("""
            SELECT r.name, r.guard_name
            FROM roles r
            JOIN model_has_roles m
                ON m.role_id = r.id
            WHERE m.model_id = :user_id
              AND m.model_type = :model_type
        """),
        {
            "user_id": user_id,
            "model_type": MODEL_TYPE,
        },
    ).all()

    return {
        (role.name, role.guard_name)
        for role in roles
    } == {("user", "web")}


def issue_session(connection, user, hashed_password):
    token = create_access_token(user.id)
    payload = decode_access_token(token)

    connection.execute(
        text("""
            INSERT INTO mobile_auth_sessions
                (jti, user_id, password_fingerprint, expires_at)
            VALUES
                (:jti, :user_id, :fingerprint, :expires_at)
        """),
        {
            "jti": payload["jti"],
            "user_id": user.id,
            "fingerprint": password_fingerprint(hashed_password),
            "expires_at": payload["exp"],
        },
    )

    return AuthResponse(
        access_token=token,
        expires_in=ACCESS_TOKEN_MINUTES * 60,
        user=user,
    )


# ==========================================
# REGISTER
# ==========================================

@router.post(
    "/register",
    dependencies=[Depends(limit_auth_ip)],
    response_model=AuthResponse,
    status_code=201,
)
def register(data: RegisterRequest):

    hashed_password = hash_password(
        data.password.get_secret_value()
    )

    try:
        with engine.begin() as connection:

            role_id = connection.execute(
                text("""
                    SELECT id
                    FROM roles
                    WHERE name = 'user'
                      AND guard_name = 'web'
                """)
            ).scalar_one_or_none()

            if role_id is None:
                raise HTTPException(
                    status_code=503,
                    detail="Role pengguna belum tersedia.",
                )

            result = connection.execute(
                text("""
                    INSERT INTO users
                        (name, email, password, created_at, updated_at)
                    VALUES
                        (:name, :email, :password, NOW(), NOW())
                """),
                {
                    "name": data.name,
                    "email": str(data.email),
                    "password": hashed_password,
                },
            )

            user_id = int(result.lastrowid)

            connection.execute(
                text("""
                    INSERT INTO model_has_roles
                        (role_id, model_type, model_id)
                    VALUES
                        (:role_id, :model_type, :user_id)
                """),
                {
                    "role_id": role_id,
                    "model_type": MODEL_TYPE,
                    "user_id": user_id,
                },
            )

            user = UserResponse(
                id=user_id,
                name=data.name,
                email=data.email,
            )

            return issue_session(
                connection,
                user,
                hashed_password,
            )

    except IntegrityError as error:
        if error.orig.args[0] == 1062:
            raise HTTPException(
                status_code=409,
                detail="Data akun sudah terdaftar.",
            ) from None

        raise


# ==========================================
# LOGIN
# ==========================================

@router.post(
    "/login",
    dependencies=[Depends(limit_auth_ip)],
    response_model=AuthResponse,
)
def login(data: LoginRequest):
    limit_login_account(str(data.email))

    with engine.begin() as connection:

        row = connection.execute(
            text("""
                SELECT id, name, email, password
                FROM users
                WHERE email = :email
            """),
            {"email": str(data.email)},
        ).mappings().one_or_none()

        hashed_password = (
            row["password"] if row else DUMMY_HASH
        )

        valid_password = verify_password(
            data.password.get_secret_value(),
            hashed_password,
        )

        if not row or not valid_password:
            raise unauthorized("Email atau password salah.")

        if not is_mobile_user(connection, row["id"]):
            raise unauthorized("Email atau password salah.")

        user = UserResponse(
            id=row["id"],
            name=row["name"],
            email=row["email"],
        )

        return issue_session(
            connection,
            user,
            hashed_password,
        )


# ==========================================
# VALIDASI PENGGUNA DAN SESI JWT
# ==========================================

def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
) -> AuthContext:

    if credentials is None:
        raise unauthorized()

    try:
        payload = decode_access_token(
            credentials.credentials
        )
    except InvalidTokenError:
        raise unauthorized() from None

    user_id = int(payload["sub"])
    jti = payload["jti"]

    with engine.connect() as connection:

        row = connection.execute(
            text("""
                SELECT
                    u.id,
                    u.name,
                    u.email,
                    u.password,
                    s.password_fingerprint,
                    s.expires_at
                FROM mobile_auth_sessions s
                JOIN users u ON u.id = s.user_id
                WHERE s.jti = :jti
                  AND s.user_id = :user_id
            """),
            {
                "jti": jti,
                "user_id": user_id,
            },
        ).mappings().one_or_none()

        if row is None:
            raise unauthorized()

        if row["expires_at"] <= int(time.time()):
            raise unauthorized()

        if not hmac.compare_digest(
            row["password_fingerprint"],
            password_fingerprint(row["password"]),
        ):
            raise unauthorized()

        if not is_mobile_user(connection, user_id):
            raise unauthorized()

        return AuthContext(
            user=UserResponse(
                id=row["id"],
                name=row["name"],
                email=row["email"],
            ),
            jti=jti,
        )


# ==========================================
# PROFIL PENGGUNA
# ==========================================

@router.get("/me", response_model=UserResponse)
def me(
    context: AuthContext = Depends(get_current_user),
):
    return context.user


# ==========================================
# LOGOUT
# ==========================================

@router.post(
    "/logout",
    status_code=204,
    response_class=Response,
)
def logout(
    context: AuthContext = Depends(get_current_user),
):

    with engine.begin() as connection:
        connection.execute(
            text("""
                DELETE FROM mobile_auth_sessions
                WHERE jti = :jti
                  AND user_id = :user_id
            """),
            {
                "jti": context.jti,
                "user_id": context.user.id,
            },
        )

    return Response(status_code=204)
