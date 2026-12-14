import unittest

from app.services.recommendation import (
    texture_for_age,
    has_complete_nutrition,
    filter_recommendations,
)


def make_menu(**changes):

    menu = {
        "id": 1,
        "nama": "Menu Pengujian",
        "aktif": 1,
        "terverifikasi": 1,
        "jenis_menu": "utama",
        "usia_min_bulan": 6,
        "usia_max_bulan": 8,
        "tekstur": "lumat",
        "alergen_ids": [1, 2],
        "jumlah_bahan": 3,
        "cara_membuat": "Langkah pengujian",
        "porsi_gram": 100,
        "energi_kkal": 120,
        "protein_g": 5,
        "lemak_g": 4,
        "karbohidrat_g": 16,
        "serat_g": 1,
        "sumber_gizi": "Referensi simulasi pengujian",
    }

    menu.update(changes)

    return menu


def recommend(menus, age=7, allergens=(), **changes):

    options = {
        "allergy_confirmed": True,
        "other_known_allergy": False,
        "clinical_review_required": False,
    }

    options.update(changes)

    return filter_recommendations(
        menus,
        age,
        allergens,
        **options,
    )


class RecommendationTest(unittest.TestCase):

    def test_01_texture_by_age(self):

        cases = [
            (0, None),
            (5, None),
            (6, "lumat"),
            (8, "lumat"),
            (9, "cincang"),
            (11, "cincang"),
            (12, "keluarga"),
            (23, "keluarga"),
            (24, "keluarga"),
            (59, "keluarga"),
        ]

        for age, expected in cases:
            self.assertEqual(
                texture_for_age(age),
                expected,
            )

        with self.assertRaises(ValueError):
            texture_for_age(60)


    def test_02_under_six_months(self):

        self.assertEqual(
            recommend([make_menu()], age=5),
            [],
        )


    def test_03_eligible_menu(self):

        menu = make_menu()

        self.assertEqual(
            recommend([menu]),
            [menu],
        )


    def test_04_inactive_and_unverified(self):

        menus = [
            make_menu(aktif=0),
            make_menu(terverifikasi=0),
            make_menu(terverifikasi=None),
        ]

        self.assertEqual(recommend(menus), [])


    def test_05_age_filter(self):

        menu = make_menu(
            usia_min_bulan=9,
            usia_max_bulan=11,
        )

        self.assertEqual(
            recommend([menu], age=7),
            [],
        )


    def test_06_texture_filter(self):

        menu = make_menu(tekstur="keluarga")

        self.assertEqual(recommend([menu]), [])


    def test_07_allergy_filter(self):

        first = make_menu(id=1, alergen_ids=[1, 2])
        second = make_menu(id=2, alergen_ids=[3])

        results = recommend(
            [first, second],
            allergens=[2],
        )

        self.assertEqual(
            [menu["id"] for menu in results],
            [2],
        )


    def test_08_unknown_allergy_information(self):

        menu = make_menu()

        self.assertEqual(
            recommend([menu], allergy_confirmed=False),
            [],
        )

        self.assertEqual(
            recommend([menu], other_known_allergy=True),
            [],
        )

        self.assertEqual(
            recommend([make_menu(alergen_ids=None)]),
            [],
        )


    def test_09_nutrition_validation(self):

        self.assertTrue(
            has_complete_nutrition(make_menu())
        )

        for changes in (
            {"protein_g": None},
            {"energi_kkal": 0},
            {"lemak_g": -1},
            {"porsi_gram": 0},
            {"serat_g": float("nan")},
            {"sumber_gizi": ""},
        ):

            menu = make_menu(**changes)

            self.assertFalse(
                has_complete_nutrition(menu)
            )

            self.assertEqual(recommend([menu]), [])


    def test_10_incomplete_recipe(self):

        menus = [
            make_menu(jumlah_bahan=0),
            make_menu(cara_membuat=None),
        ]

        self.assertEqual(recommend(menus), [])


    def test_11_clinical_review(self):

        self.assertEqual(
            recommend(
                [make_menu()],
                clinical_review_required=True,
            ),
            [],
        )


    def test_12_main_and_snack(self):

        main = make_menu(id=1, jenis_menu="utama")
        snack = make_menu(id=2, jenis_menu="selingan")

        results = recommend([snack, main])

        self.assertEqual(
            [menu["id"] for menu in results],
            [1, 2],
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
