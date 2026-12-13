import math
import unittest

from app.services.zscore import (
    calculate_zscore,
    classify_zscore,
    requires_verification,
    evaluate_zscore,
)


class ZScoreTest(unittest.TestCase):

    def test_01_median(self):

        # Referensi BB/U laki-laki usia 0 bulan
        # dari database ItsSumi.

        result = calculate_zscore(
            "BB_U",
            3.3464,
            0.3487,
            3.3464,
            0.14602,
        )

        self.assertAlmostEqual(result, 0)


    def test_02_lms_linear(self):

        self.assertAlmostEqual(
            calculate_zscore("TB_U", 90, 1, 100, 0.05),
            -2,
        )

        self.assertAlmostEqual(
            calculate_zscore("TB_U", 115, 1, 100, 0.05),
            3,
        )


    def test_03_lms_zero(self):

        self.assertAlmostEqual(
            calculate_zscore(
                "BB_U",
                10 * math.exp(0.1),
                0,
                10,
                0.1,
            ),
            1,
        )


    def test_04_lms_nonlinear(self):

        self.assertAlmostEqual(
            calculate_zscore("BB_U", 12.1, 0.5, 10, 0.1),
            2,
        )

        self.assertAlmostEqual(
            calculate_zscore("BB_U", 8.1, 0.5, 10, 0.1),
            -2,
        )


    def test_05_extreme_correction(self):

        self.assertAlmostEqual(
            calculate_zscore("BB_U", 14.35, 0.5, 10, 0.1),
            4,
        )

        self.assertAlmostEqual(
            calculate_zscore("BB_U", 6.35, 0.5, 10, 0.1),
            -4,
        )


    def test_06_weight_for_age(self):

        cases = [
            (-3.01, "Berat badan sangat kurang"),
            (-3, "Berat badan kurang"),
            (-2.01, "Berat badan kurang"),
            (-2, "Berat badan normal"),
            (1, "Berat badan normal"),
            (1.01, "Risiko berat badan lebih"),
        ]

        for z, expected in cases:
            self.assertEqual(
                classify_zscore("BB_U", z),
                expected,
            )


    def test_07_height_for_age(self):

        cases = [
            (-3.01, "Sangat pendek"),
            (-3, "Pendek (stunting)"),
            (-2.01, "Pendek (stunting)"),
            (-2, "Normal"),
            (3, "Normal"),
            (3.01, "Tinggi"),
        ]

        for index in ("PB_U", "TB_U"):
            for z, expected in cases:
                self.assertEqual(
                    classify_zscore(index, z),
                    expected,
                )


    def test_08_weight_height_and_bmi(self):

        cases = [
            (-3.01, "Gizi buruk"),
            (-3, "Gizi kurang"),
            (-2.01, "Gizi kurang"),
            (-2, "Gizi baik"),
            (1, "Gizi baik"),
            (1.01, "Berisiko gizi lebih"),
            (2, "Berisiko gizi lebih"),
            (2.01, "Gizi lebih"),
            (3, "Gizi lebih"),
            (3.01, "Obesitas"),
        ]

        for index in ("BB_PB", "BB_TB", "IMT_U"):
            for z, expected in cases:
                self.assertEqual(
                    classify_zscore(index, z),
                    expected,
                )


    def test_09_extreme_verification(self):

        self.assertTrue(
            requires_verification("BB_U", -6.01)
        )

        self.assertTrue(
            requires_verification("TB_U", 6.01)
        )

        self.assertTrue(
            requires_verification("IMT_U", 5.01)
        )

        self.assertFalse(
            requires_verification("BB_U", 0)
        )

        result = evaluate_zscore(
            "TB_U", 50, 1, 100, 0.05
        )

        self.assertTrue(result["perlu_verifikasi"])
        self.assertIsNone(result["status"])


    def test_10_invalid_measurements(self):

        for value in (0, -1, float("nan"), float("inf")):

            with self.assertRaises(ValueError):
                calculate_zscore(
                    "BB_U", value, 1, 10, 0.1
                )

        with self.assertRaises(ValueError):
            calculate_zscore("BB_U", 10, 1, 0, 0.1)

        with self.assertRaises(ValueError):
            calculate_zscore("BB_U", 10, 1, 10, 0)

        with self.assertRaises(ValueError):
            calculate_zscore("INVALID", 10, 1, 10, 0.1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
