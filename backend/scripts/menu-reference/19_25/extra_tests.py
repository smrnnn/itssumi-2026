# Appended to a temporary COPY of the project's isolated API integration test.
# All database operations here are reads in the already-isolated test database.
def _itssumi_final_menu_check():
    import base64
    import re
    import tempfile
    from pathlib import Path
    from unittest.mock import patch
    from fastapi.testclient import TestClient
    from sqlalchemy import text
    from app.main import app as current_app
    from app.database import engine as isolated_engine
    from app.routers import menus as menu_router
    from app.services.menu_photos import read_menu_photo

    with isolated_engine.connect() as conn:
        db = conn.execute(text("SELECT DATABASE()")).scalar_one()
        if not re.fullmatch(r"itssumi_(?:[a-z0-9]+_)*test_(?:[a-z0-9]+_)*[a-f0-9]{8,32}", db):
            raise RuntimeError("STOP: Database foto bukan database pengujian.")
        visible = conn.execute(text("""
            SELECT id FROM menu_makanan
            WHERE aktif = 1 AND terverifikasi = 1
              AND diverifikasi_pada IS NOT NULL
              AND diverifikasi_oleh IS NOT NULL
              AND TRIM(COALESCE(catatan_verifikasi, '')) <> ''
            ORDER BY id LIMIT 1
        """)).scalar_one_or_none()
        draft = conn.execute(text("""
            SELECT id FROM menu_makanan
            WHERE aktif = 0 OR terverifikasi = 0
            ORDER BY id LIMIT 1
        """)).scalar_one_or_none()
        missing = conn.execute(text(
            "SELECT COALESCE(MAX(id), 0) + 1 FROM menu_makanan"
        )).scalar_one()
    if visible is None or draft is None:
        raise AssertionError("Fixture menu aktif/draft dari pengujian lama tidak tersedia.")
    print("PASS: Pengujian foto memakai database sementara.")

    # Reuse the JWT for the test parent from the existing regression suite.
    # Only the fixture image path is redirected; authorization, SQL, and HTTP
    # responses are real. No production image or recipe is overwritten.
    with TestClient(current_app) as photo_client:
        headers = parent_a
        catalog = photo_client.get("/api/v1/menus", headers=headers)
        assert catalog.status_code == 200, (
            "JWT fixture tidak bisa mengakses katalog", catalog.status_code
        )
        detail = photo_client.get(f"/api/v1/menus/{visible}", headers=headers)
        assert detail.status_code == 200
        assert photo_client.get(f"/api/v1/menus/{draft}", headers=headers).status_code == 404

        url = f"/api/v1/menus/{visible}/photo"
        assert photo_client.get(url).status_code == 401
        print("PASS: Foto tanpa JWT ditolak.")

        png = base64.b64decode(
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aL2kAAAAASUVORK5CYII="
        )
        with tempfile.TemporaryDirectory(prefix="itssumi-test-photo-") as folder:
            root = Path(folder)
            (root / "fixture.png").write_bytes(png)
            def load_fixture(_path):
                return read_menu_photo("menu-makanan/fixture.png", root)
            with patch.object(menu_router, "read_menu_photo", side_effect=load_fixture) as reader:
                response = photo_client.get(url, headers=headers)
                assert response.status_code == 200, response.status_code
                assert response.content == png
                assert response.headers["content-type"] == "image/png"
                assert response.headers["cache-control"] == "private, no-store"
                assert response.headers["x-content-type-options"] == "nosniff"
                print("PASS: Foto fixture menu terpublikasi diterima melalui API.")
                for menu_id in (draft, missing):
                    response = photo_client.get(
                        f"/api/v1/menus/{menu_id}/photo", headers=headers
                    )
                    assert response.status_code == 404
                assert reader.call_count == 1
                print("PASS: Foto draft dan menu tidak ditemukan ditolak.")

            with patch.object(menu_router, "read_menu_photo", return_value=None):
                assert photo_client.get(url, headers=headers).status_code == 404
                print("PASS: Foto yang tidak tersedia menghasilkan 404.")

        # Check the actual current recommendation response contract and safety
        # gate with the authenticated fixture, independent of menu fixtures.
        children = photo_client.get("/api/v1/children", headers=headers)
        assert children.status_code == 200 and children.json()
        child = children.json()[0]["id"]
        allergies = photo_client.get(
            f"/api/v1/children/{child}/allergies", headers=headers
        )
        assert allergies.status_code == 200
        payload = {
            "allergy_confirmed": True,
            "other_known_allergy": False,
            "clinical_concern": True,
            "feeding_ready": True,
            "alergen_ids": [item["id"] for item in allergies.json()],
        }
        rec_url = f"/api/v1/children/{child}/nutrition/recommendations"
        assert photo_client.post(rec_url, json=payload).status_code == 401
        blocked = photo_client.post(rec_url, headers=headers, json=payload)
        assert blocked.status_code == 200, blocked.status_code
        body = blocked.json()
        assert body["child_id"] == child
        assert body["menus"] == [] and body["status"] != "berhasil"
        assert isinstance(body["alasan"], str) and isinstance(body["catatan"], str)
        print("PASS: Skrining rekomendasi menahan kandidat saat ada keluhan kesehatan.")
    print("PASS: PENGUJIAN TAMBAHAN MENU DAN FOTO SELESAI.")


_itssumi_final_menu_check()
