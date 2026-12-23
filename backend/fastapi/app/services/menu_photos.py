"""Read only supported menu images from the dedicated media mount."""

import os
import re
import stat
from pathlib import Path

MAX_PHOTO_BYTES = 2 * 1024 * 1024
PHOTO_ROOT = Path("/menu-photos")
FILE_NAME = re.compile(
    r"[A-Za-z0-9][A-Za-z0-9._-]{0,254}\.(?:jpe?g|png|webp)",
    re.IGNORECASE | re.ASCII,
)


def photo_media_type(filename: str, data: bytes) -> str | None:
    ext = Path(filename).suffix.lower()
    if ext in {".jpeg", ".jpg"} and data.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if ext == ".png" and data.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if ext == ".webp" and data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "image/webp"
    return None


def read_menu_photo(
    photo_path: str | None,
    root: Path = PHOTO_ROOT,
) -> tuple[str, bytes] | None:
    if not isinstance(photo_path, str):
        return None

    # Laravel stores a relative path such as menu-makanan/01ABC.webp.
    # Never accept absolute paths, nested directories or client-supplied URLs.
    parts = photo_path.split("/")
    if len(parts) != 2 or parts[0] != "menu-makanan":
        return None
    filename = parts[1]
    if not FILE_NAME.fullmatch(filename):
        return None

    try:
        dir_fd = os.open(root, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    except OSError:
        return None

    fd = None
    try:
        fd = os.open(
            filename,
            os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK,
            dir_fd=dir_fd,
        )
        info = os.fstat(fd)
        if (
            not stat.S_ISREG(info.st_mode)
            or not 0 < info.st_size <= MAX_PHOTO_BYTES
        ):
            return None
        with os.fdopen(fd, "rb") as photo:
            fd = None
            data = photo.read(MAX_PHOTO_BYTES + 1)
        if not 0 < len(data) <= MAX_PHOTO_BYTES:
            return None
        media_type = photo_media_type(filename, data)
        if media_type is None:
            return None
        return media_type, data
    except OSError:
        return None
    finally:
        if fd is not None:
            os.close(fd)
        os.close(dir_fd)
