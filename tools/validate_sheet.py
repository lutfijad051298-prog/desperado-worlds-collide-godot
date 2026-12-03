#!/usr/bin/env python3
"""Validate a fighter animation sheet against Technical-Generation-Specification v2.
usage: validate_sheet.py <anim_dir>   (folder with metadata.json + sprite sheet)
Checks: sheet size, frame count, transparency (alpha used, corners clear), empty frames,
8 px canvas margin / clipping, ground contact y=704 +-6 (idle, walk*, guard, crouch, or
metadata "grounded": true), height variation between neighbouring frames < 24 px,
phases (if present) sum to the frame count."""
import json, sys, os
from PIL import Image
MARGIN, GROUND, GTOL, HJUMP = 8, 704, 6, 24
d = sys.argv[1]
md = json.load(open(os.path.join(d, "metadata.json")))
im = Image.open(os.path.join(d, md.get("sheet", "sprite_sheet.png")))
if im.mode != "RGBA": print("FAIL: sheet is not RGBA"); sys.exit(1)
n, cols = md["frames"], md.get("cols", 4)
rows = -(-n // cols)
anim = md.get("anim", "")
grounded = md.get("grounded", anim in ("idle", "walk_forward", "walk_backward", "guard", "crouch"))
ok = True
def bad(m):
    global ok; ok = False; print("FAIL:", m)
if im.size != (cols * 1024, rows * 768): bad(f"sheet {im.size} != {(cols*1024, rows*768)}")
ph = md.get("phases")
if ph:
    s = ph.get("startup", 0) + ph.get("active", 0) + ph.get("recovery", 0)
    if s != n: bad(f"phases sum {s} != frames {n}")
prev = None; hs = []
for i in range(n):
    fr = im.crop(((i % cols) * 1024, (i // cols) * 768, (i % cols) * 1024 + 1024, (i // cols) * 768 + 768))
    a = fr.split()[3]
    if a.getpixel((0, 0)) > 0 or a.getpixel((1023, 767)) > 0: bad(f"frame {i}: canvas corner not transparent (background not removed)")
    bb = a.point(lambda v: 255 if v > 16 else 0).getbbox()
    if bb is None: bad(f"frame {i} is empty"); continue
    l, t, r, b = bb
    msg = f"frame {i}: bbox x{l}-{r} y{t}-{b} h={b-t} feet_y={b}"
    if l < MARGIN or t < MARGIN or r > 1024 - MARGIN or b > 768 - MARGIN: bad(msg + f" closer than {MARGIN} px to the canvas edge (clipping)")
    if grounded and abs(b - GROUND) > GTOL: bad(msg + f" feet not on ground line {GROUND} (+-{GTOL})")
    if prev is not None and abs((b - t) - prev) > HJUMP: bad(msg + f" height jumps >= {HJUMP} px vs previous frame (scale drift)")
    prev = b - t; hs.append(prev)
    print(msg)
if hs: print(f"height min {min(hs)} max {max(hs)}")
print("PASS" if ok else "FAILED")
sys.exit(0 if ok else 1)
