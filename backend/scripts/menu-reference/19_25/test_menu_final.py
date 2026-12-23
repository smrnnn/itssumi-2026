#!/usr/bin/env python3
"""Run the existing integration suite once, with additional isolated assertions."""
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = Path.cwd()


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def run(args, **kwargs):
    return subprocess.run(args, check=True, **kwargs)


def main_snapshot():
    result = run(
        ["docker", "exec", "-i", "itssumi_fastapi", "python", "-"],
        input=(HERE / "check_main.py").read_text(),
        text=True, stdout=subprocess.PIPE,
    )
    match = None
    for line in result.stdout.splitlines():
        if line.startswith("SNAPSHOT="):
            match = line.split("=", 1)[1]
        else:
            print(line, flush=True)
    require(match and re.fullmatch("[0-9a-f]{64}", match), "Snapshot tidak tersedia.")
    return match


def main():
    for path in ("scripts/test-fastapi-auth.sh", "fastapi/tests/test_auth.py",
                 "fastapi/tests/test_recommendation.py", "fastapi/tests/test_menu_photo.py"):
        require((ROOT / path).is_file(), "File tidak ditemukan: " + path)
    branch = subprocess.check_output(["git", "branch", "--show-current"], text=True).strip()
    require(branch == "integrasi/backend", "Gunakan branch integrasi/backend.")
    script = (ROOT / "scripts/test-fastapi-auth.sh").read_text()
    original = (ROOT / "fastapi/tests/test_auth.py").read_text()
    # Do not run an unfamiliar harness or alter the original test files.
    require(re.search(r"itssumi_(?:[a-z0-9]+_)*test_", script) and "DROP DATABASE" in script
            and "--skip-triggers" in script and re.search(r"trap.*cleanup.*EXIT", script),
            "Struktur script database terisolasi berbeda. Kirim isi scripts/test-fastapi-auth.sh.")
    marker = "fastapi/tests/test_auth.py"
    require(script.count(marker) == 1,
            "Lokasi test_auth.py dalam harness berbeda. Kirim: grep -n test_auth.py scripts/test-fastapi-auth.sh")
    require("parent_a" in original and "recommendations" in original,
            "Fixture parent_a/rekomendasi belum ditemukan dalam test_auth.py.")
    extra = (HERE / "extra_tests.py").read_text()
    composite = original.rstrip() + "\n\n" + extra + "\n"
    compile(composite, "combined_test_auth.py", "exec")

    print("\n=== 1. Validasi foto database utama (baca saja) ===", flush=True)
    before = main_snapshot()
    print("\n=== 2. Unit test rekomendasi dan foto ===", flush=True)
    env = dict(os.environ, PYTHONPATH=str(ROOT / "fastapi"))
    for pattern in ("test_recommendation.py", "test_menu_photo.py"):
        run([sys.executable, "-m", "unittest", "discover", "-s", "fastapi/tests",
             "-p", pattern, "-v"], env=env)

    print("\n=== 3. Regresi API terisolasi + pengujian foto ===", flush=True)
    temp_paths = []
    try:
        with tempfile.NamedTemporaryFile(
            dir=ROOT / "fastapi/tests", prefix=".itssumi-final-", suffix=".py",
            mode="w", encoding="utf-8", delete=False
        ) as temp_test:
            temp_paths.append(Path(temp_test.name))
            temp_test.write(composite)
        replacement = temp_paths[0].relative_to(ROOT).as_posix()
        with tempfile.NamedTemporaryFile(
            dir=ROOT / "scripts", prefix=".itssumi-final-", suffix=".sh",
            mode="w", encoding="utf-8", delete=False
        ) as temp_script:
            temp_paths.append(Path(temp_script.name))
            temp_script.write(script.replace(marker, replacement, 1))
        run(["bash", "-n", str(temp_paths[1])])
        # Preserve streaming terminal output. Also require the new assertions
        # to actually run; a skipped suffix must not be reported as PASS.
        process = subprocess.Popen(
            ["bash", str(temp_paths[1])], cwd=ROOT, stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT, text=True, bufsize=1
        )
        completed_extra = False
        try:
            for line in process.stdout:
                print(line, end="", flush=True)
                if "PASS: PENGUJIAN TAMBAHAN MENU DAN FOTO SELESAI." in line:
                    completed_extra = True
        finally:
            code = process.wait()
        require(code == 0, f"Regresi API gagal (exit {code}). Lihat pesan di atas.")
        require(completed_extra, "Pengujian tambahan tidak dijalankan.")
    finally:
        for path in temp_paths:
            path.unlink(missing_ok=True)

    print("\n=== 4. Konfirmasi database utama tidak berubah ===", flush=True)
    after = main_snapshot()
    require(before == after, "Snapshot menu berbeda; periksa apakah admin mengedit data saat tes.")
    print("PASS: Daftar menu, status publikasi, dan path foto database utama tidak berubah.")
    print("\nPENGUJIAN BACKEND MENU DAN REKOMENDASI BERHASIL.", flush=True)


if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, subprocess.CalledProcessError, OSError, SyntaxError) as exc:
        print("STOP:", exc, file=sys.stderr)
        sys.exit(1)
