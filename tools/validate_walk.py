#!/usr/bin/env python3
"""Walk-cycle checks on top of validate_sheet.py (spec v2). usage: validate_walk.py <anim_dir> [--max-contact-gap 3]
Runs validate_sheet.py first, then:
  contact : every frame has at least one foot on the ground line (lowest opaque row within 3 px of 704)
  slide   : planted-foot x speed between consecutive frames stays steady (max/median <= 2.0), walks have no foot sliding spikes
  inplace : body centre (bbox centre) drifts <= 40 px over the cycle (engine does the moving)
  proportion: head-top y varies <= 14 px, bbox height varies <= 24 px, width varies <= 40% of the median
  loop    : last frame -> first frame step is no bigger than 1.5 x the largest ordinary step
Prints a table per frame and PASS/FAILED. Exit code 1 on failure."""
import json, os, subprocess, sys
import numpy as np
from PIL import Image
d = sys.argv[1]
rc = subprocess.call([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "validate_sheet.py"), d], stdout=subprocess.DEVNULL)
ok = rc == 0
def bad(m):
    global ok; ok = False; print("FAIL:", m)
if rc != 0: bad("validate_sheet.py failed (run it for details)")
md = json.load(open(os.path.join(d, "metadata.json")))
im = Image.open(os.path.join(d, md.get("sheet", "sprite_sheet.png"))).convert("RGBA")
n, cols = md["frames"], md.get("cols", 4)
rows = []
for i in range(n):
    a = np.array(im.crop(((i % cols) * 1024, (i // cols) * 768, (i % cols) * 1024 + 1024, (i // cols) * 768 + 768)))[..., 3] > 16
    ys, xs = np.where(a)
    bottom = ys.max()
    sole = a[bottom - 3:bottom + 1].any(0); cx = np.where(sole)[0]
    # planted foot = the contact column cluster; use its x mean (front/back foot may both touch)
    rows.append(dict(i=i, top=ys.min(), bottom=bottom, h=ys.max() - ys.min() + 1, w=xs.max() - xs.min() + 1,
                     cx=(xs.min() + xs.max()) / 2, contact_x=cx.mean(), contact_lo=cx.min(), contact_hi=cx.max(), mask=a))
print("frame top bottom h w centre_x contact_x[lo-hi]")
for r in rows: print(r["i"], r["top"], r["bottom"], r["h"], r["w"], round(r["cx"], 1), "%.1f[%d-%d]" % (r["contact_x"], r["contact_lo"], r["contact_hi"]))
for r in rows:
    if abs((r["bottom"] + 1) - 704) > 3: bad(f"frame {r['i']}: no foot on the ground line (lowest row {r['bottom']+1})")
cxs = [r["cx"] for r in rows]
if max(cxs) - min(cxs) > 40: bad(f"body centre drifts {max(cxs)-min(cxs):.0f} px (walk must be in place)")
tops = [r["top"] for r in rows]; hs = [r["h"] for r in rows]; ws = [r["w"] for r in rows]
if max(tops) - min(tops) > 14: bad(f"head-top varies {max(tops)-min(tops)} px (> 14)")
if max(hs) - min(hs) > 24: bad(f"height varies {max(hs)-min(hs)} px (> 24)")
if (max(ws) - min(ws)) > 0.4 * float(np.median(ws)): bad("body width varies more than 40%")
# foot slide: step of the planted contact x between neighbours (wrapping), steady speed
steps = [abs(rows[(i + 1) % n]["contact_x"] - rows[i]["contact_x"]) for i in range(n)]
core = steps[:-1] if n > 2 else steps
med = float(np.median(core)) if core else 0
print("contact steps", [round(s, 1) for s in steps], "median", round(med, 1))
if med > 0 and max(core) / med > 2.0 and max(core) > 12: bad(f"foot slide spike: max step {max(core):.1f} vs median {med:.1f}")
def pose_diff(a, b): return float((a["mask"] ^ b["mask"]).sum())
pd = [pose_diff(rows[i], rows[(i + 1) % n]) for i in range(n)]
print("pose step (px changed)", [int(x) for x in pd])
if pd[-1] > 1.5 * max(pd[:-1]): bad(f"loop closure: last->first step {int(pd[-1])} > 1.5 x largest step {int(max(pd[:-1]))}")
print("PASS" if ok else "FAILED"); sys.exit(0 if ok else 1)
