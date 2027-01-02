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



# ==========================================
# PENGUJIAN PROFIL DAN UBAH PASSWORD
# ==========================================

profile_path = "/api/v1/profile"

profile_account = {
    "name": "Test Profil",
    "email": "profile-test@example.com",
    "password": "Profile-Test-123",
    "password_confirmation": "Profile-Test-123",
}

response = client.post(
    base + "/register",
    json=profile_account,
)

expect(response, 201, "Akun pengujian profil dibuat")

profile_token = response.json()["access_token"]
profile_id = response.json()["user"]["id"]

profile_headers = headers(profile_token)

expect(
    client.patch(
        profile_path,
        json={"name": "Nama Baru"},
    ),
    401,
    "Edit profil tanpa JWT ditolak",
)

expect(
    client.patch(
        profile_path,
        headers=profile_headers,
        json={"name": "   "},
    ),
    422,
    "Nama kosong ditolak",
)

expect(
    client.patch(
        profile_path,
        headers=profile_headers,
        json={
            "name": "Nama Baru",
            "user_id": user_id,
        },
    ),
    422,
    "Perubahan ID pengguna ditolak",
)

response = client.patch(
    profile_path,
    headers=profile_headers,
    json={"name": "Nama Profil Baru"},
)

expect(response, 200, "Edit profil berhasil")

assert response.json()["name"] == "Nama Profil Baru"
assert response.json()["id"] == profile_id

response = client.get(
    base + "/me",
    headers=profile_headers,
)

assert response.status_code == 200
assert response.json()["name"] == "Nama Profil Baru"

with engine.connect() as connection:
    original_name = connection.execute(
        text("SELECT name FROM users WHERE id = :id"),
        {"id": user_id},
    ).scalar_one()

    assert original_name == account["name"]

print("PASS: Perubahan profil tersimpan.")
print("PASS: Akun pengguna lain tidak berubah.")

# Membuat sesi kedua pada akun yang sama.
response = client.post(
    base + "/login",
    json={
        "email": profile_account["email"],
        "password": profile_account["password"],
    },
)

expect(response, 200, "Sesi kedua berhasil dibuat")

second_token = response.json()["access_token"]

password_data = {
    "current_password": profile_account["password"],
    "new_password": "Profile-New-Test-456",
    "new_password_confirmation": "Profile-New-Test-456",
}

expect(
    client.put(
        profile_path + "/password",
        headers=profile_headers,
        json={
            **password_data,
            "current_password": "Wrong-password",
        },
    ),
    400,
    "Password saat ini yang salah ditolak",
)

expect(
    client.put(
        profile_path + "/password",
        headers=profile_headers,
        json={
            **password_data,
            "new_password_confirmation": "Wrong-confirmation",
        },
    ),
    422,
    "Konfirmasi password baru yang salah ditolak",
)

response = client.put(
    profile_path + "/password",
    headers=profile_headers,
    json=password_data,
)

expect(response, 200, "Ubah password berhasil")

assert response.json()["login_required"] is True

for old_token in [profile_token, second_token]:
    assert client.get(
        base + "/me",
        headers=headers(old_token),
    ).status_code == 401

print("PASS: Seluruh sesi JWT lama tidak berlaku.")

expect(
    client.post(
        base + "/login",
        json={
            "email": profile_account["email"],
            "password": profile_account["password"],
        },
    ),
    401,
    "Login dengan password lama ditolak",
)

expect(
    client.post(
        base + "/login",
        json={
            "email": profile_account["email"],
            "password": password_data["new_password"],
        },
    ),
    200,
    "Login dengan password baru berhasil",
)


# ==========================================
# PENGUJIAN DATA ANAK DAN ALERGI
# ==========================================

from datetime import datetime, timedelta, timezone
from sqlalchemy.exc import IntegrityError


children_path = "/api/v1/children"


def create_parent(email):
    response = client.post(
        base + "/register",
        json={
            "name": "Test Orang Tua",
            "email": email,
            "password": "Parent-Test-123",
            "password_confirmation": "Parent-Test-123",
        },
    )
    assert response.status_code == 201
    return headers(response.json()["access_token"])


parent_a = create_parent("parent-a@example.com")
parent_b = create_parent("parent-b@example.com")

today = datetime.now(
    timezone(timedelta(hours=7))
).date()

child_data = {
    "nama": "Anak Pengujian",
    "tanggal_lahir": (today - timedelta(days=365)).isoformat(),
    "jenis_kelamin": "L",
}

expect(
    client.get(children_path),
    401,
    "Data anak tanpa JWT ditolak",
)

expect(
    client.post(
        children_path,
        headers=parent_a,
        json={**child_data, "tanggal_lahir": (today + timedelta(days=1)).isoformat()},
    ),
    422,
    "Tanggal lahir masa depan ditolak",
)

expect(
    client.post(
        children_path,
        headers=parent_a,
        json={**child_data, "tanggal_lahir": (today - timedelta(days=2190)).isoformat()},
    ),
    422,
    "Usia di luar batas balita ditolak",
)

response = client.post(
    children_path,
    headers=parent_a,
    json=child_data,
)

expect(response, 201, "Profil anak berhasil dibuat")

child_id = response.json()["id"]
detail_path = f"{children_path}/{child_id}"

expect(
    client.post(
        children_path,
        headers=parent_a,
        json=child_data,
    ),
    409,
    "Profil anak ganda ditolak",
)

# Pastikan batas unik juga berlaku di database.
try:
    with engine.begin() as connection:
        connection.execute(
            text("""
                INSERT INTO children
                    (user_id, nama, tanggal_lahir, jenis_kelamin)
                SELECT user_id, nama, tanggal_lahir, jenis_kelamin
                FROM children
                WHERE id = :id
            """),
            {"id": child_id},
        )
except IntegrityError as error:
    assert error.orig.args[0] == 1062
    print("PASS: Database menolak profil anak ganda.")
else:
    raise AssertionError("Batas unik belum diterapkan.")

response = client.get(children_path, headers=parent_a)

assert response.status_code == 200
assert len(response.json()) == 1
assert response.json()[0]["id"] == child_id

print("PASS: Daftar anak milik orang tua berhasil diambil.")

response = client.get(children_path, headers=parent_b)

assert response.status_code == 200
assert response.json() == []

print("PASS: Data anak tidak tercampur antar akun.")

expect(
    client.get(detail_path, headers=parent_a),
    200,
    "Detail anak sendiri berhasil diakses",
)

expect(
    client.get(detail_path, headers=parent_b),
    404,
    "Detail anak pengguna lain ditolak",
)

expect(
    client.patch(
        detail_path,
        headers=parent_b,
        json={"nama": "Nama Tidak Sah"},
    ),
    404,
    "Perubahan anak pengguna lain ditolak",
)

response = client.patch(
    detail_path,
    headers=parent_a,
    json={"nama": "Nama Anak Baru"},
)

expect(response, 200, "Edit profil anak berhasil")

assert response.json()["nama"] == "Nama Anak Baru"

# Pengujian alergen.
response = client.get(
    "/api/v1/allergens",
    headers=parent_a,
)

expect(response, 200, "Referensi alergen berhasil diambil")

allergen_ids = [item["id"] for item in response.json()]
assert len(allergen_ids) == len(set(allergen_ids))

required_allergens = {
    "Susu sapi",
    "Telur",
    "Kacang tanah",
    "Kedelai",
    "Gandum",
    "Ikan",
    "Udang / kerang",
    "Kacang pohon",
    "Kacang arab",
}

actual_allergens = {
    item["nama"] for item in response.json()
}

assert required_allergens.issubset(actual_allergens)
print("PASS: Referensi alergen lengkap dan tidak duplikat.")

selected = allergen_ids[:2]
allergy_path = detail_path + "/allergies"

response = client.put(
    allergy_path,
    headers=parent_a,
    json={"alergen_ids": selected},
)

expect(response, 200, "Alergi anak berhasil disimpan")

assert {item["id"] for item in response.json()} == set(selected)

expect(
    client.put(
        allergy_path,
        headers=parent_a,
        json={"alergen_ids": [max(allergen_ids) + 1]},
    ),
    422,
    "Referensi alergen tidak valid ditolak",
)

expect(
    client.put(
        allergy_path,
        headers=parent_a,
        json={"alergen_ids": [selected[0], selected[0]]},
    ),
    422,
    "Alergen duplikat ditolak",
)

expect(
    client.get(allergy_path, headers=parent_b),
    404,
    "Akses alergi anak pengguna lain ditolak",
)

expect(
    client.put(
        allergy_path,
        headers=parent_b,
        json={"alergen_ids": []},
    ),
    404,
    "Perubahan alergi pengguna lain ditolak",
)

response = client.get(allergy_path, headers=parent_a)

assert response.status_code == 200
assert {item["id"] for item in response.json()} == set(selected)

print("PASS: Data alergi sebelumnya tetap terlindungi.")

response = client.put(
    allergy_path,
    headers=parent_a,
    json={"alergen_ids": []},
)

assert response.status_code == 200
assert response.json() == []

print("PASS: Pembaruan daftar alergi kosong berhasil.")
print("SELURUH PENGUJIAN DATA ANAK DAN ALERGI BERHASIL.")


# ==========================================
# PENGUJIAN RIWAYAT PERTUMBUHAN
# ==========================================



growth_path = detail_path + "/growth"

growth_data = {
    "tanggal_pengukuran": today.isoformat(),
    "berat_badan": 9.5,
    "tinggi_badan": 75.5,
    "posisi_pengukuran": "terlentang",
    "tempat_pengukuran": "Posyandu",
}

expect(
    client.get(growth_path),
    401,
    "Riwayat tanpa JWT ditolak",
)

expect(
    client.post(
        growth_path,
        headers=parent_a,
        json={**growth_data, "berat_badan": 0},
    ),
    422,
    "Berat badan nol ditolak",
)

expect(
    client.post(
        growth_path,
        headers=parent_a,
        json={**growth_data, "tinggi_badan": -10},
    ),
    422,
    "Tinggi badan negatif ditolak",
)

expect(
    client.post(
        growth_path,
        headers=parent_a,
        json={**growth_data, "berat_badan": 9.555},
    ),
    422,
    "Presisi pengukuran tidak valid ditolak",
)

expect(
    client.post(
        growth_path,
        headers=parent_a,
        json={
            **growth_data,
            "tanggal_pengukuran":
                (today + timedelta(days=1)).isoformat(),
        },
    ),
    422,
    "Tanggal pengukuran masa depan ditolak",
)

expect(
    client.post(
        growth_path,
        headers=parent_a,
        json={
            **growth_data,
            "tanggal_pengukuran":
                (today - timedelta(days=400)).isoformat(),
        },
    ),
    422,
    "Pengukuran sebelum kelahiran ditolak",
)

expect(
    client.post(
        growth_path,
        headers=parent_b,
        json=growth_data,
    ),
    404,
    "Penambahan riwayat anak pengguna lain ditolak",
)

response = client.post(
    growth_path,
    headers=parent_a,
    json=growth_data,
)

expect(response, 201, "Riwayat pertumbuhan berhasil disimpan")

record_id = response.json()["id"]

record_path = f"{growth_path}/{record_id}"

assert response.json()["berat_badan"] == 9.5
assert response.json()["tinggi_badan"] == 75.5
assert "kondisi_anak" not in response.json() and "catatan_bunda" not in response.json()
assert response.json()["tempat_pengukuran"] == "Posyandu"

response = client.post(
    growth_path,
    headers=parent_a,
    json={
        **growth_data,
        "tanggal_pengukuran":
            (today - timedelta(days=10)).isoformat(),
    },
)

expect(response, 201, "Pengukuran kedua berhasil disimpan")

response = client.get(
    growth_path,
    headers=parent_a,
)

assert response.status_code == 200
assert len(response.json()) == 2
assert response.json()[0]["id"] == record_id

print("PASS: Riwayat diurutkan dari pengukuran terbaru.")

expect(
    client.get(record_path, headers=parent_a),
    200,
    "Detail pengukuran berhasil diambil",
)

expect(
    client.get(growth_path, headers=parent_b),
    404,
    "Daftar riwayat pengguna lain ditolak",
)

expect(
    client.get(record_path, headers=parent_b),
    404,
    "Detail riwayat pengguna lain ditolak",
)

expect(
    client.patch(
        record_path,
        headers=parent_b,
        json={"berat_badan": 99},
    ),
    404,
    "Perubahan riwayat pengguna lain ditolak",
)

response = client.patch(
    record_path,
    headers=parent_a,
    json={
        "berat_badan": 9.7,
        "tempat_pengukuran": None,
    },
)

expect(response, 200, "Koreksi pengukuran berhasil")

response = client.get(
    record_path,
    headers=parent_a,
)

assert response.status_code == 200
assert response.json()["berat_badan"] == 9.7
assert response.json()["tinggi_badan"] == 75.5
assert response.json()["tempat_pengukuran"] is None
filtered = client.get(growth_path, headers=parent_a,
                      params={"month": today.month, "year": today.year})
assert filtered.status_code == 200
assert record_id in [r["id"] for r in filtered.json()]
assert all(r["tanggal_pengukuran"][:7] == today.isoformat()[:7] for r in filtered.json())
assert client.get(growth_path, headers=parent_a, params={"month": 13}).status_code == 422

print("PASS: Perubahan pengukuran tersimpan dengan benar.")

expect(
    client.patch(
        record_path,
        headers=parent_a,
        json={"child_id": 999},
    ),
    422,
    "Perubahan kepemilikan riwayat ditolak",
)


expect(
    client.patch(
        detail_path,
        headers=parent_a,
        json={"tanggal_lahir": today.isoformat()},
    ),
    422,
    "Perubahan tanggal lahir yang merusak riwayat ditolak",
)

response = client.get(
    detail_path,
    headers=parent_a,
)

assert response.status_code == 200
assert response.json()["tanggal_lahir"] == child_data["tanggal_lahir"]

print("PASS: Tanggal lahir sebelumnya tetap terlindungi.")

print("SELURUH PENGUJIAN RIWAYAT PERTUMBUHAN BERHASIL.")


# ==========================================
# PENGUJIAN MENU MAKANAN
# ==========================================

menu_path = "/api/v1/menus"

with engine.begin() as connection:

    kategori_id = connection.execute(
        text("""
            SELECT id FROM kategori_usia
            WHERE usia_min_bulan = 6
            LIMIT 1
        """)
    ).scalar_one()

    def insert_test_menu(nama, jenis, aktif):

        result = connection.execute(
            text("""
                INSERT INTO menu_makanan (
                    kategori_usia_id,
                    nama,
                    jenis_menu,
                    deskripsi,
                    cara_membuat,
                    usia_min_bulan,
                    usia_max_bulan,
                    aktif,
                    created_at,
                    updated_at
                )
                VALUES (
                    :kategori_id,
                    :nama,
                    :jenis,
                    'Data pengujian',
                    'Langkah pengujian',
                    6, 11, :aktif,
                    NOW(), NOW()
                )
            """),
            {
                "kategori_id": kategori_id,
                "nama": nama,
                "jenis": jenis,
                "aktif": aktif,
            },
        )

        return int(result.lastrowid)

    menu_utama = insert_test_menu(
        "Menu Utama Test", "utama", 1
    )

    menu_selingan = insert_test_menu(
        "Menu Selingan Test", "selingan", 1
    )

    menu_draft = insert_test_menu(
        "Menu Draft Test", "utama", 0
    )

    connection.execute(
        text("""
            INSERT INTO bahan_menu (
                menu_makanan_id,
                nama_bahan,
                jumlah,
                satuan,
                urutan
            )
            VALUES
                (:menu_id, 'Bahan Kedua', 20, 'gram', 2),
                (:menu_id, 'Bahan Pertama', 10, 'gram', 1)
        """),
        {"menu_id": menu_utama},
    )

    allergen_id = connection.execute(
        text("SELECT id FROM alergen ORDER BY id LIMIT 1")
    ).scalar_one()

    connection.execute(
        text("""
            INSERT INTO alergen_menu (
                menu_makanan_id,
                alergen_id
            )
            VALUES (:menu_id, :alergen_id)
        """),
        {
            "menu_id": menu_utama,
            "alergen_id": allergen_id,
        },
    )


    # Metadata verifikasi khusus database pengujian.
    reviewer_id = connection.execute(
        text("""
            SELECT mh.model_id
            FROM model_has_roles mh
            JOIN roles r ON r.id = mh.role_id
            WHERE r.name = 'super_admin'
              AND r.guard_name = 'web'
            LIMIT 1
        """)
    ).scalar_one()

    menu_unverified = insert_test_menu(
        "Menu Belum Terverifikasi Test", "utama", 1
    )

    menu_inactive_verified = insert_test_menu(
        "Menu Terverifikasi Nonaktif Test", "utama", 0
    )

    for verified_id in [
        menu_utama,
        menu_selingan,
        menu_inactive_verified,
    ]:
        connection.execute(
            text("""
                UPDATE menu_makanan
                SET terverifikasi = 1,
                    diverifikasi_pada = NOW(),
                    diverifikasi_oleh = :reviewer,
                    catatan_verifikasi = 'Simulasi pengujian'
                WHERE id = :menu_id
            """),
            {
                "reviewer": reviewer_id,
                "menu_id": verified_id,
            },
        )

print("PASS: Data menu pengujian disiapkan.")

expect(
    client.get(menu_path),
    401,
    "Menu tanpa JWT ditolak",
)

expect(
    client.get(f"{menu_path}/{menu_utama}"),
    401,
    "Detail menu tanpa JWT ditolak",
)

response = client.get(
    menu_path,
    headers=parent_a,
)

expect(response, 200, "Daftar menu berhasil diambil")

assert {item["id"] for item in response.json()} == {
    menu_utama,
    menu_selingan,
}


print("PASS: Hanya menu aktif dan terverifikasi yang ditampilkan.")

expect(
    client.get(
        f"{menu_path}/{menu_unverified}",
        headers=parent_a,
    ),
    404,
    "Menu aktif tetapi belum terverifikasi ditolak",
)

expect(
    client.get(
        f"{menu_path}/{menu_inactive_verified}",
        headers=parent_a,
    ),
    404,
    "Menu terverifikasi tetapi tidak aktif ditolak",
)


for jenis, expected_id in [
    ("utama", menu_utama),
    ("selingan", menu_selingan),
]:
    response = client.get(
        menu_path,
        headers=parent_a,
        params={"jenis_menu": jenis},
    )

    assert response.status_code == 200
    assert [item["id"] for item in response.json()] == [
        expected_id
    ]

    print(f"PASS: Filter menu {jenis} berhasil.")

expect(
    client.get(
        menu_path,
        headers=parent_a,
        params={"jenis_menu": "tidak-valid"},
    ),
    422,
    "Jenis menu tidak valid ditolak",
)

response = client.get(
    menu_path,
    headers=parent_a,
    params={"limit": 1, "offset": 1},
)

assert response.status_code == 200
assert len(response.json()) == 1

print("PASS: Pagination menu berhasil.")

response = client.get(
    f"{menu_path}/{menu_utama}",
    headers=parent_a,
)

expect(response, 200, "Detail menu berhasil diambil")

detail = response.json()

assert detail["cara_membuat"] == "Langkah pengujian"
assert detail["energi_kkal"] is None

assert [item["urutan"] for item in detail["bahan"]] == [1, 2]

assert detail["alergen"][0]["id"] == allergen_id

print("PASS: Bahan menu tampil berurutan.")
print("PASS: Referensi alergen menu tersedia.")
print("PASS: Cara membuat menu tersedia.")
print("PASS: Nilai gizi kosong tidak dianggap nol.")

expect(
    client.get(
        f"{menu_path}/{menu_draft}",
        headers=parent_a,
    ),
    404,
    "Akses menu draft ditolak",
)

expect(
    client.get(
        f"{menu_path}/999999",
        headers=parent_a,
    ),
    404,
    "Menu tidak ditemukan ditangani",
)

print("SELURUH PENGUJIAN MENU MAKANAN BERHASIL.")


# ==========================================
# PENGUJIAN USIA DAN AKG
# ==========================================

from datetime import date
from app.services.nutrition import (
    calculate_age,
    get_akg,
    InvalidAgeError,
)

birth = date(2020, 1, 15)

assert calculate_age(
    birth, date(2020, 1, 15)
) == (0, 0)

assert calculate_age(
    birth, date(2020, 7, 14)
)[1] == 5

assert calculate_age(
    birth, date(2020, 7, 15)
)[1] == 6

assert calculate_age(
    birth, date(2021, 1, 14)
)[1] == 11

assert calculate_age(
    birth, date(2021, 1, 15)
)[1] == 12

print("PASS: Perhitungan batas usia anak benar.")

expected = [
    (date(2020, 1, 15), (550, 9, 31, 59, 0, 700)),
    (date(2020, 7, 14), (550, 9, 31, 59, 0, 700)),
    (date(2020, 7, 15), (800, 15, 35, 105, 11, 900)),
    (date(2021, 1, 14), (800, 15, 35, 105, 11, 900)),
    (date(2021, 1, 15), (1350, 20, 45, 215, 19, 1150)),
    (date(2024, 1, 14), (1350, 20, 45, 215, 19, 1150)),
    (date(2024, 1, 15), (1400, 25, 50, 220, 20, 1450)),
    (date(2025, 1, 14), (1400, 25, 50, 220, 20, 1450)),
]

fields = (
    "energi_kkal",
    "protein_g",
    "lemak_g",
    "karbohidrat_g",
    "serat_g",
    "air_ml",
)

with engine.connect() as connection:

    for reference_date, expected_values in expected:

        result = get_akg(
            connection,
            birth,
            reference_date,
        )

        actual = tuple(result[field] for field in fields)

        assert actual == expected_values

        print(
            f"PASS: AKG usia "
            f"{result['usia_bulan']} bulan sesuai referensi."
        )

    try:
        get_akg(
            connection,
            birth,
            date(2025, 1, 15),
        )
    except InvalidAgeError:
        print("PASS: Usia 60 bulan ditolak.")
    else:
        raise AssertionError("Batas usia tidak berlaku.")

    try:
        get_akg(
            connection,
            birth,
            date(2020, 1, 14),
        )
    except InvalidAgeError:
        print("PASS: Tanggal sebelum kelahiran ditolak.")
    else:
        raise AssertionError("Tanggal tidak valid diterima.")

akg_path = detail_path + "/nutrition/akg"

expect(
    client.get(akg_path),
    401,
    "AKG tanpa JWT ditolak",
)

expect(
    client.get(akg_path, headers=parent_b),
    404,
    "Akses AKG anak pengguna lain ditolak",
)

response = client.get(
    akg_path,
    headers=parent_a,
)

expect(response, 200, "AKG anak berhasil diambil")

result = response.json()

assert result["child_id"] == child_id
assert result["usia_hari"] == 365

expected_energy = (
    800 if result["usia_bulan"] == 11 else 1350
)

assert result["usia_bulan"] in (11, 12)
assert result["energi_kkal"] == expected_energy
assert result["sumber"]

print("PASS: API AKG sesuai kelompok usia anak.")
print("SELURUH PENGUJIAN AKG BERHASIL.")


# ==========================================
# PENGUJIAN ANTROPOMETRI
# ==========================================

from decimal import Decimal

from app.services.anthropometry import (
    normalize_height,
    get_age_lms,
    get_size_lms,
)

from app.services.zscore import calculate_zscore

assert normalize_height(
    23, 80, "berdiri"
) == (Decimal("80.7"), "PB_U", "BB_PB")

assert normalize_height(
    24, 90, "terlentang"
) == (Decimal("89.3"), "TB_U", "BB_TB")

assert normalize_height(
    35, 100, "berdiri"
) == (Decimal("100"), "TB_U", "BB_TB")

print("PASS: Koreksi posisi pengukuran benar.")
print("PASS: Pemilihan indeks usia 24 bulan benar.")

with engine.connect() as connection:

    total = connection.execute(
        text("SELECT COUNT(*) FROM standar_antropometri")
    ).scalar_one()

    assert total == 852

    print("PASS: Seluruh referensi antropometri tersedia.")

    lms = get_age_lms(
        connection, "L", "BB_U", 0
    )

    assert lms == (0.3487, 3.3464, 0.14602)

    assert abs(
        calculate_zscore("BB_U", 3.3464, *lms)
    ) < 1e-8

    print("PASS: Parameter LMS sesuai referensi database.")

    female_lms = get_age_lms(
        connection, "P", "BB_U", 0
    )

    assert female_lms != lms

    print("PASS: Referensi jenis kelamin berbeda.")

    low = get_size_lms(
        connection, "L", "BB_TB", Decimal("80.0")
    )

    high = get_size_lms(
        connection, "L", "BB_TB", Decimal("80.5")
    )

    middle = get_size_lms(
        connection, "L", "BB_TB", Decimal("80.25")
    )

    for a, b, c in zip(low, high, middle):
        assert abs(c - (a + b) / 2) < 1e-8

    print("PASS: Interpolasi parameter LMS berhasil.")

    assert get_size_lms(
        connection, "L", "BB_TB", Decimal("130")
    ) is None

    print("PASS: Ukuran di luar referensi tidak dipaksakan.")

assessment_path = (
    detail_path
    + "/nutrition/assessment/"
    + str(record_id)
)

expect(
    client.get(assessment_path),
    401,
    "Penilaian tanpa JWT ditolak",
)

expect(
    client.get(assessment_path, headers=parent_b),
    404,
    "Penilaian anak pengguna lain ditolak",
)

response = client.get(
    assessment_path,
    headers=parent_a,
)

expect(response, 200, "Penilaian antropometri berhasil")

result = response.json()

assert result["child_id"] == child_id
assert result["record_id"] == record_id
assert result["status"] == "sesuai_usia"
assert result["label"] and result["ringkasan"]
assert result["fokus_gizi"] == []
assert "hasil" not in result
assert result["tanggal_pengukuran"] == growth_data["tanggal_pengukuran"]

# Uji perhitungan internal tanpa memaparkan hasil teknis di API orang tua.
from app.routers.children import find_child
from app.routers.growth import find_record
from app.services.anthropometry import assess_growth

with engine.connect() as connection:
    owner = connection.execute(
        text("SELECT user_id FROM children WHERE id=:id"), {"id": child_id}
    ).scalar_one()
    detail = assess_growth(
        connection, find_child(connection, child_id, owner),
        find_record(connection, child_id, record_id),
    )
assert detail["berat_badan"] == 9.7 and detail["tinggi_badan_asli"] == 75.5
assert detail["usia_hari"] == 365
assert abs(detail["imt"] - 9.7 / (0.755 ** 2)) < 0.0001
assert {r["indeks"] for r in detail["hasil"]} == {"BB_U", "PB_U", "BB_PB", "IMT_U"}
assert all(r["z_score"] is not None for r in detail["hasil"])

print("SELURUH PENGUJIAN ANTROPOMETRI BERHASIL.")


# ==========================================
# PENGUJIAN API REKOMENDASI
# ==========================================

recommendation_path = detail_path + "/nutrition/recommendations"

request_data = {
    "allergy_confirmed": True,
    "other_known_allergy": False,
    "alergen_ids": [],
}

expect(
    client.post(
        recommendation_path,
        json=request_data,
    ),
    401,
    "Rekomendasi tanpa JWT ditolak",
)

expect(
    client.post(
        recommendation_path,
        headers=parent_b,
        json=request_data,
    ),
    404,
    "Rekomendasi anak pengguna lain ditolak",
)

response = client.post(
    recommendation_path,
    headers=parent_a,
    json={
        **request_data,
        "allergy_confirmed": False,
    },
)

assert response.status_code == 200
assert response.json()["status"] == "konfirmasi_alergi"
assert response.json()["menus"] == []

print("PASS: Konfirmasi alergi wajib diberikan.")

response = client.post(
    recommendation_path,
    headers=parent_a,
    json={
        **request_data,
        "other_known_allergy": True,
    },
)

assert response.status_code == 200
assert response.json()["status"] == "alergi_lain"
assert response.json()["menus"] == []

print("PASS: Alergi lain menahan rekomendasi.")

response = client.post(
    recommendation_path,
    headers=parent_a,
    json=request_data,
)

assert response.status_code == 200
assert response.json()["status"] == "menu_belum_tersedia"

print("PASS: Menu belum terverifikasi tidak direkomendasikan.")

from app.services.recommendation import texture_for_age

akg_response = client.get(
    detail_path + "/nutrition/akg",
    headers=parent_a,
)

assert akg_response.status_code == 200

akg_result = akg_response.json()
age = akg_result["usia_bulan"]

# Fixture simulasi hanya pada database pengujian.
with engine.begin() as connection:

    reviewer_id = connection.execute(
        text("""
            SELECT mh.model_id
            FROM model_has_roles mh
            JOIN roles r ON r.id = mh.role_id
            WHERE r.name = 'super_admin'
              AND r.guard_name = 'web'
            LIMIT 1
        """)
    ).scalar_one()

    connection.execute(
        text("""
            UPDATE menu_makanan
            SET kategori_usia_id = :category,
                usia_min_bulan = :age,
                usia_max_bulan = :age,
                tekstur = :texture,
                porsi_gram = 100,
                energi_kkal = 120,
                protein_g = 5,
                lemak_g = 4,
                karbohidrat_g = 16,
                serat_g = 1,
                sumber_gizi = 'Referensi simulasi',
                aktif = 1,
                terverifikasi = 1,
                diverifikasi_pada = NOW(),
                diverifikasi_oleh = :reviewer,
                catatan_verifikasi = 'Simulasi pengujian'
            WHERE id = :menu_id
        """),
        {
            "category": akg_result["kategori_usia_id"],
            "age": age,
            "texture": texture_for_age(age),
            "reviewer": reviewer_id,
            "menu_id": menu_utama,
        },
    )

response = client.post(
    recommendation_path,
    headers=parent_a,
    json=request_data,
)

expect(response, 200, "API rekomendasi berhasil diakses")

recommendation = response.json()

assert recommendation["status"] == "berhasil"

assert [
    item["id"] for item in recommendation["menus"]
] == [menu_utama]

contribution = recommendation["menus"][0][
    "kontribusi_akg_persen"
]

assert contribution["energi_kkal"] == round(
    120 / akg_result["energi_kkal"] * 100,
    2,
)

print("PASS: Kandidat menu sesuai kriteria.")
print("PASS: Kontribusi AKG per porsi berhasil dihitung.")

# Tambahkan alergi yang cocok dengan menu pengujian.
expect(
    client.put(
        allergy_path,
        headers=parent_a,
        json={"alergen_ids": [allergen_id]},
    ),
    200,
    "Alergi pengujian rekomendasi disimpan",
)

response = client.post(
    recommendation_path,
    headers=parent_a,
    json=request_data,
)

assert response.status_code == 200
assert response.json()["status"] == "konfirmasi_alergi"

print("PASS: Daftar alergi lama tidak dapat digunakan.")

response = client.post(
    recommendation_path,
    headers=parent_a,
    json={
        **request_data,
        "alergen_ids": [allergen_id],
    },
)

assert response.status_code == 200
assert response.json()["status"] == "menu_belum_tersedia"
assert response.json()["menus"] == []

print("PASS: Menu dengan alergen anak berhasil disaring.")

print("SELURUH PENGUJIAN API REKOMENDASI BERHASIL.")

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
