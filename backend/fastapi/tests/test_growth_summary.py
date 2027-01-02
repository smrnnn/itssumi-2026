import unittest
from app.services.growth_summary import summarize_assessment


class SummaryTest(unittest.TestCase):
    def setUp(self):
        self.rows = [{"indeks": key, "status": value, "perlu_verifikasi": False}
                     for key, value in zip(["BB_U", "TB_U", "BB_TB", "IMT_U"],
                                           ["Berat badan normal", "Normal", "Gizi baik", "Gizi baik"])]
        self.data = dict(child_id=5, record_id=8, tanggal_pengukuran="2026-11-01",
                         usia_bulan=24, hasil=self.rows, perlu_verifikasi=False)

    def test_normal(self):
        self.assertEqual(summarize_assessment(self.data).status, "sesuai_usia")
        self.rows[1]["indeks"] = "PB_U"
        self.rows[2]["indeks"] = "BB_PB"
        self.data["usia_bulan"] = 23
        self.assertEqual(summarize_assessment(self.data).status, "sesuai_usia")

    def test_low(self):
        self.rows[2]["status"] = "Gizi kurang"
        response = summarize_assessment(self.data)
        self.assertIn("di bawah", response.ringkasan)
        self.assertEqual(response.fokus_gizi, [])

    def test_high(self):
        self.rows[1]["status"] = "Tinggi"
        self.assertIn("di atas", summarize_assessment(self.data).ringkasan)

    def test_missing(self):
        self.rows.pop()
        self.assertEqual(summarize_assessment(self.data).label, "Periksa kembali")

    def test_unknown(self):
        self.rows[2]["status"] = None
        self.assertEqual(summarize_assessment(self.data).label, "Periksa kembali")

    def test_flag(self):
        self.data["perlu_verifikasi"] = True
        self.assertEqual(summarize_assessment(self.data).status, "perlu_perhatian")
