#!/usr/bin/env python3
"""Trim blank margins from figure PDFs (like pdfcrop), keeping a small border.

Usage, from the project root:
    python3 scripts/crop-figure-margins.py figures/a.pdf [figures/b.pdf ...]

Each page is rendered with pdftoppm at 300 dpi to find the inked bounding box;
the MediaBox and CropBox are then set to that box plus MARGIN points.  The
drawing itself is not changed.  Re-exporting a figure from its notebook
restores the original margins, so run this again afterwards.
Requires pikepdf, Pillow and poppler's pdftoppm.
"""
import subprocess, sys, tempfile
from pathlib import Path
import pikepdf
from PIL import Image

MARGIN = 2.0   # points
DPI = 300

def ink_box(pdf):
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "p"
        subprocess.run(["pdftoppm", "-r", str(DPI), "-f", "1", "-l", "1",
                        "-gray", "-singlefile", str(pdf), str(out)], check=True)
        im = Image.open(str(out) + ".pgm").point(lambda v: 255 if v > 245 else 0)
        box = Image.eval(im, lambda v: 255 - v).getbbox()
        return box, im.size

for name in sys.argv[1:]:
    path = Path(name)
    with pikepdf.open(path, allow_overwriting_input=True) as pdf:
        page = pdf.pages[0]
        x0, y0, x1, y1 = [float(v) for v in page.MediaBox]
        (l, t, r, b), (w, h) = ink_box(path)
        sx, sy = (x1 - x0) / w, (y1 - y0) / h
        new = [max(x0, x0 + l * sx - MARGIN), max(y0, y1 - b * sy - MARGIN),
               min(x1, x0 + r * sx + MARGIN), min(y1, y1 - t * sy + MARGIN)]
        page.MediaBox = pikepdf.Array(new)
        page.CropBox = pikepdf.Array(new)
        pdf.save(path)
        print(f"{name}: {x1-x0:.0f}x{y1-y0:.0f} -> {new[2]-new[0]:.0f}x{new[3]-new[1]:.0f} pt")
