#!/usr/bin/env python3
"""instance-garamond.py — create static EB Garamond weights.

xdvipdfmx cannot embed variable fonts, so we instantiate the four static
weights the book class needs from the variable TTFs. Run inside the font
directory that already contains EBGaramond-var.ttf and
EBGaramond-Italic-var.ttf.
"""
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

JOBS = [
    ("EBGaramond-var.ttf",        400, "EBGaramond-Static.ttf",           "Regular"),
    ("EBGaramond-var.ttf",        700, "EBGaramond-StaticBold.ttf",       "Bold"),
    ("EBGaramond-Italic-var.ttf", 400, "EBGaramond-StaticItalic.ttf",     "Italic"),
    ("EBGaramond-Italic-var.ttf", 700, "EBGaramond-StaticBoldItalic.ttf", "Bold Italic"),
]

for src, wght, out, sub in JOBS:
    f = TTFont(src)
    instantiateVariableFont(f, {"wght": wght}, inplace=True)
    for rec in f["name"].names:
        if rec.nameID in (1, 16):
            rec.string = "EB Garamond Static"
        elif rec.nameID in (2, 17):
            rec.string = sub
        elif rec.nameID == 4:
            rec.string = "EB Garamond Static " + sub
        elif rec.nameID == 6:
            rec.string = "EBGaramondStatic-" + sub.replace(" ", "")
    f.save(out)
    print("wrote", out)
