import os
import re

from fastapi.testclient import TestClient
from sqlalchemy import text

from app.main import app
from app.database import engine
from app.passwords import hash_password, verify_password


# Perlindungan database utama.
database = os.environ["DB_DATABASE"]

assert re.fullmatch(
    r"itssumi_test_[a-f0-9]{12}", database
)

assert database == os.environ["ITSSUMI_TEST_DB"]

with engine.connect() as connection:
    assert connection.execute(
        text("SELECT DATABASE()")
    ).scalar_one() == database

print("PASS: Menggunakan database pengujian terpisah.")


client = TestClient(app)

base = "/api/v1/auth"

account = {
    "name": "Test ItsSumi",
    "email": "mobile-user@example.com",
    "password": "ItsSumi-Test-123",
    "password_confirmation": "ItsSumi-Test-123",
}


def expect(response, status, label):
    assert response.status_code == status, (
        f"{label}: expected {status}, "
        f"received {response.status_code}"
    )
    print(f"PASS: {label}")


def headers(token):
    return {"Authorization": f"Bearer {token}"}


# Registrasi dengan role admin harus ditolak.
response = client.post(
    base + "/register",
    json={**account, "role": "super_admin"},
)
expect(response, 422, "Registrasi role admin ditolak")


# Konfirmasi password salah dan respons aman.
response = client.post(
    base + "/register",
    json={
        **account,
        "password_confirmation": "Wrong-confirmation",
    },
)
expect(response, 422, "Konfirmasi password salah ditolak")

assert account["password"] not in response.text
assert "Wrong-confirmation" not in response.text

print("PASS: Password tidak bocor melalui respons validasi.")


# Registrasi normal.
response = client.post(
    base + "/register",
    json=account,
)
expect(response, 201, "Registrasi akun berhasil")

data = response.json()
token = data["access_token"]
user_id = data["user"]["id"]

assert set(data["user"]) == {"id", "name", "email"}


# Verifikasi data yang tersimpan.
with engine.connect() as connection:

    row = connection.execute(
        text("""
            SELECT password FROM users
            WHERE id = :id
        """),
        {"id": user_id},
    ).mappings().one()

    assert row["password"] != account["password"]
    assert verify_password(
        account["password"], row["password"]
    )

    roles = connection.execute(
        text("""
            SELECT r.name, r.guard_name
            FROM roles r
            JOIN model_has_roles m
                ON m.role_id = r.id
            WHERE m.model_id = :id
              AND m.model_type = :model_type
        """),
        {
            "id": user_id,
            "model_type": r"App\Models\User",
        },
    ).all()

    assert [tuple(role) for role in roles] == [
        ("user", "web")
    ]

print("PASS: Password tersimpan sebagai hash bcrypt.")
print("PASS: Akun hanya memiliki role user.")


# Email duplikat.
expect(
    client.post(base + "/register", json=account),
    409,
    "Email duplikat ditolak",
)


# Profil pengguna.
expect(
    client.get(base + "/me"),
    401,
    "Profil tanpa token ditolak",
)

response = client.get(
    base + "/me", headers=headers(token)
)

expect(response, 200, "Profil dengan token berhasil")

assert response.json()["id"] == user_id


# Login salah.
expect(
    client.post(
        base + "/login",
        json={
            "email": account["email"],
            "password": "Wrong-password",
        },
    ),
    401,
    "Password salah ditolak",
)


# Login benar.
response = client.post(
    base + "/login",
    json={
        "email": account["email"],
        "password": account["password"],
    },
)

expect(response, 200, "Login berhasil")

login_token = response.json()["access_token"]


# Logout.
expect(
    client.post(
        base + "/logout",
        headers=headers(login_token),
    ),
    204,
    "Logout berhasil",
)

expect(
    client.get(
        base + "/me",
        headers=headers(login_token),
    ),
    401,
    "Token setelah logout ditolak",
)


# Simulasi perubahan password.
new_password = "ItsSumi-New-Test-456"

with engine.begin() as connection:

    connection.execute(
        text("""
            UPDATE users
            SET password = :password
            WHERE id = :id
        """),
        {
            "password": hash_password(new_password),
            "id": user_id,
        },
    )

expect(
    client.get(base + "/me", headers=headers(token)),
    401,
    "Token lama setelah perubahan password ditolak",
)

expect(
    client.post(
        base + "/login",
        json={
            "email": account["email"],
            "password": new_password,
        },
    ),
    200,
    "Login dengan password baru berhasil",
)


# Simulasi akun Super Admin.
with engine.begin() as connection:

    result = connection.execute(
        text("""
            INSERT INTO users
                (name, email, password, created_at, updated_at)
            VALUES
                (:name, :email, :password, NOW(), NOW())
        """),
        {
            "name": "Test Super Admin",
            "email": "mobile-admin@example.com",
            "password": hash_password(new_password),
        },
    )

    result = connection.execute(
        text("""
            INSERT INTO model_has_roles
                (role_id, model_type, model_id)
            SELECT id, :model_type, :user_id
            FROM roles
            WHERE name = 'super_admin'
              AND guard_name = 'web'
        """),
        {
            "model_type": r"App\Models\User",
            "user_id": result.lastrowid,
        },
    )

    assert result.rowcount == 1

expect(
    client.post(
        base + "/login",
        json={
            "email": "mobile-admin@example.com",
            "password": new_password,
        },
    ),
    401,
    "Login Super Admin melalui mobile ditolak",
)


# Pengujian pembatasan percobaan login.
attempt = {
    "email": "rate-limit@example.com",
    "password": "Wrong-password",
}

for _ in range(5):
    response = client.post(
        base + "/login", json=attempt
    )
    assert response.status_code == 401

response = client.post(
    base + "/login", json=attempt
)

expect(
    response,
    429,
    "Percobaan login keenam dibatasi",
)

assert int(response.headers["Retry-After"]) > 0

print("PASS: Header Retry-After tersedia.")

# Pengujian batas permintaan berdasarkan IP.
for _ in range(31):
    client.post(base + "/login", json=attempt)

expect(
    client.post(
        base + "/login",
        json={
            "email": "another-user@example.com",
            "password": "Wrong-password",
        },
    ),
    429,
    "Batas permintaan per IP berhasil diterapkan",
)

print("\nSELURUH PENGUJIAN AUTENTIKASI BERHASIL.")
