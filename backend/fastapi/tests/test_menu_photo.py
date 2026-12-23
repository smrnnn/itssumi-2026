import tempfile
import unittest
from pathlib import Path

from app.services.menu_photos import MAX_PHOTO_BYTES, read_menu_photo


class MenuPhotoTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name) / "photos"
        self.root.mkdir()

    def tearDown(self):
        self.temp.cleanup()

    def test_supported_signatures(self):
        # Synthetic signatures test MIME matching, not image decoding.
        for name, data, mime in [
            ("example.jpg", b"\xff\xd8\xfftest", "image/jpeg"),
            ("example.png", b"\x89PNG\r\n\x1a\ntest", "image/png"),
            ("example.webp", b"RIFF\x00\x00\x00\x00WEBPtest", "image/webp"),
        ]:
            with self.subTest(name=name):
                (self.root / name).write_bytes(data)
                self.assertEqual(
                    read_menu_photo("menu-makanan/" + name, self.root),
                    (mime, data),
                )

    def test_missing_and_empty(self):
        (self.root / "empty.png").touch()
        for value in (None, "", "menu-makanan/missing.jpg", "menu-makanan/empty.png"):
            self.assertIsNone(read_menu_photo(value, self.root))

    def test_rejects_paths_outside_folder(self):
        parent_photo = self.root.parent / "outside.png"
        parent_photo.write_bytes(b"\x89PNG\r\n\x1a\n")
        for value in (
            str(parent_photo),
            "menu-makanan/../outside.png",
            "../outside.png",
            "other/outside.png",
            "menu-makanan/subdir/outside.png",
            "https://example.test/outside.png",
            "menu-makanan/..\\outside.png",
        ):
            self.assertIsNone(read_menu_photo(value, self.root))

    def test_rejects_symlink(self):
        outside = self.root.parent / "outside.png"
        outside.write_bytes(b"\x89PNG\r\n\x1a\n")
        (self.root / "link.png").symlink_to(outside)
        self.assertIsNone(read_menu_photo("menu-makanan/link.png", self.root))

    def test_rejects_non_regular_file(self):
        (self.root / "folder.png").mkdir()
        self.assertIsNone(read_menu_photo("menu-makanan/folder.png", self.root))

    def test_rejects_mismatched_signature(self):
        (self.root / "wrong.jpg").write_bytes(b"\x89PNG\r\n\x1a\n")
        self.assertIsNone(read_menu_photo("menu-makanan/wrong.jpg", self.root))
        (self.root / "fake.png").write_bytes(b"<html>test</html>")
        self.assertIsNone(read_menu_photo("menu-makanan/fake.png", self.root))

    def test_rejects_oversized_file(self):
        (self.root / "big.png").write_bytes(b"\x89PNG\r\n\x1a\n" + b"x" * MAX_PHOTO_BYTES)
        self.assertIsNone(read_menu_photo("menu-makanan/big.png", self.root))


if __name__ == "__main__":
    unittest.main()
