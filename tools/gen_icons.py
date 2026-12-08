#!/usr/bin/env python3
"""Generate derived icon assets from assets/icon.svg at build time."""
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
MASTER = os.path.join(ROOT, "assets", "icon.svg")
ICON0 = os.path.join(ROOT, "assets", "icon0.png")
ICON_ICO = os.path.join(ROOT, "assets", "icon.ico")
ICO_SIZES = [16, 24, 32, 48, 64, 128, 256]


def full_bleed_svg(src):
    """Strip rounded-corner alpha cutouts so PS5 icon0.png has opaque corners."""
    return re.sub(r'\s+(?:rx|ry)="[^"]+"', "", src, count=2)


def rsvg_render(svg_path, size):
    return subprocess.run(
        ["rsvg-convert", "-w", str(size), "-h", str(size), svg_path],
        check=True,
        stdout=subprocess.PIPE,
    ).stdout


def ql_render(svg_path, size):
    tmpdir = tempfile.mkdtemp(prefix="nexuswk-icon-")
    tmp_svg = os.path.join(tmpdir, os.urandom(4).hex() + ".svg")
    shutil.copyfile(svg_path, tmp_svg)
    subprocess.run(["qlmanage", "-t", "-s", str(size), "-o", tmpdir, tmp_svg],
                   check=True, stdout=subprocess.DEVNULL)
    with open(tmp_svg + ".png", "rb") as f:
        data = f.read()
    shutil.rmtree(tmpdir, ignore_errors=True)
    return data


def find_renderer():
    if shutil.which("rsvg-convert"):
        return rsvg_render
    if sys.platform == "darwin" and shutil.which("qlmanage"):
        return ql_render
    sys.exit("Error: no SVG renderer found (need rsvg-convert or macOS qlmanage).")


def build_ico(pngs):
    header = struct.pack("<HHH", 0, 1, len(pngs))
    entries = b""
    offset = 6 + 16 * len(pngs)
    for size, blob in pngs:
        dim = 0 if size >= 256 else size
        entries += struct.pack("<BBBBHHII", dim, dim, 0, 0, 1, 32, len(blob), offset)
        offset += len(blob)
    return header + entries + b"".join(blob for _, blob in pngs)


def main():
    render = find_renderer()
    with open(MASTER, "r", encoding="utf-8") as f:
        master_src = f.read()
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False, encoding="utf-8") as tf:
        tf.write(full_bleed_svg(master_src))
        square_svg = tf.name
    try:
        with open(ICON0, "wb") as f:
            f.write(render(square_svg, 512))
    finally:
        os.remove(square_svg)
    pngs = [(size, render(MASTER, size)) for size in ICO_SIZES]
    with open(ICON_ICO, "wb") as f:
        f.write(build_ico(pngs))
    print("Generated icon assets from assets/icon.svg:")
    for path in (ICON0, ICON_ICO):
        print(f"  {os.path.relpath(path, ROOT)} ({os.path.getsize(path)} bytes)")


if __name__ == "__main__":
    main()
