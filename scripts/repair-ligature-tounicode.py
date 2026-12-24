#!/usr/bin/env python3
"""Restore the ToUnicode maps of the T1 (cm-super) text fonts in a PDF tagged by
Acrobat, using the maps pdfTeX wrote in the untagged build.

Acrobat's autotag rewrites these maps and sends the ligature codes fi, fl, ff,
ffi, ffl to a single "f", so text extraction and screen readers say "frst",
"fnite", "coefcient".  The T1 encoding fixes which character each code means,
so the map from any build of the thesis is correct for every font of the same
family and size.  Nothing else in the file (tags, alt text, reading order) is
touched.

Usage, from the project root:
    python3 scripts/repair-ligature-tounicode.py TAGGED.pdf UNTAGGED.pdf OUTPUT.pdf
"""
import re, sys
import pikepdf

tagged, untagged, output = sys.argv[1:4]
src = pikepdf.open(untagged)
good = {}
for page in src.pages:
    for _, font in page.Resources.get('/Font', {}).items():
        name = re.sub(r'^/[A-Z]{6}\+', '', str(font.get('/BaseFont')))
        tu = font.get('/ToUnicode')
        if tu is not None and name.startswith('SF') and name not in good:
            good[name] = tu.read_bytes()

pdf = pikepdf.open(tagged)
fixed, missing = set(), set()
done = set()
for page in pdf.pages:
    for _, font in page.Resources.get('/Font', {}).items():
        if font.objgen in done:
            continue
        done.add(font.objgen)
        name = re.sub(r'^/[A-Z]{6}\+', '', str(font.get('/BaseFont')))
        if not name.startswith('SF'):
            continue
        if name in good:
            font.ToUnicode = pdf.make_stream(good[name])
            fixed.add(name)
        else:
            missing.add(name)
pdf.save(output)
print('repaired:', ', '.join(sorted(fixed)))
if missing:
    print('no map found in the untagged PDF for:', ', '.join(sorted(missing)))
