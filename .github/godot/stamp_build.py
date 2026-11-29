"""Isi scripts/autoload/build_info.gd dengan sidik COMPAT untuk update konten (lihat updater.gd).

Paket .pck dari rilis baru hanya boleh dipasang di aplikasi lama bila sidik ini sama: versi Godot,
project.godot & export_presets.cfg (tanpa baris versi), layout bus audio, kode updater, dan daftar
class_name (beserta extends-nya). Perubahan di luar itu (musik, suara, scene, script biasa,
terjemahan) cukup dikirim lewat paket konten tanpa pasang ulang aplikasi.

Pemakaian (dari root repo): GODOT_VERSION=4.3 python3 .github/godot/stamp_build.py
Mencetak sidik ke stdout. Jalankan sebelum import/export Godot.
"""
import hashlib
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BUILD_INFO = ROOT / "scripts/autoload/build_info.gd"
SKIP_DIRS = {".godot", ".git", "builds", "tests_tmp", "wiki", "android", "uts", "node_modules"}
# Baris yang diubah CI per build atau per versi, tidak memengaruhi kecocokan paket.
IGNORED_LINE = re.compile(r"^(config/version=|version/code=|version/name=|custom_template/)")


def text(path: Path) -> str:
    lines = path.read_text(encoding="utf-8").replace("\r\n", "\n").split("\n")
    return "\n".join(line for line in lines if not IGNORED_LINE.match(line))


def class_names() -> list[str]:
    found = []
    for path in sorted(ROOT.rglob("*.gd")):
        rel = path.relative_to(ROOT)
        if any(part in SKIP_DIRS for part in rel.parts):
            continue
        source = path.read_text(encoding="utf-8")
        name = re.search(r"^class_name\s+(\w+)", source, re.M)
        if name:
            base = re.search(r"^extends\s+(\S+)", source, re.M)
            found.append(f"{rel.as_posix()}:{name.group(1)}:{base.group(1) if base else ''}")
    return found


def compat() -> str:
    godot = os.environ.get("GODOT_VERSION", "")
    if not godot:
        sys.exit("GODOT_VERSION belum diisi")
    digest = hashlib.sha256()
    for part in [
        "godot=" + godot,
        text(ROOT / "project.godot"),
        text(ROOT / "export_presets.cfg"),
        text(ROOT / "default_bus_layout.tres"),
        text(ROOT / "scripts/autoload/updater.gd"),
        "\n".join(class_names()),
    ]:
        digest.update(part.encode("utf-8"))
        digest.update(b"\0")
    return digest.hexdigest()[:20]


def main() -> None:
    key = compat()
    source = BUILD_INFO.read_text(encoding="utf-8")
    stamped, count = re.subn(r'^const COMPAT := ".*"$', f'const COMPAT := "{key}"', source, flags=re.M)
    if count != 1:
        sys.exit("const COMPAT tidak ditemukan di build_info.gd")
    BUILD_INFO.write_text(stamped, encoding="utf-8", newline="\n")
    print(key)


if __name__ == "__main__":
    main()
