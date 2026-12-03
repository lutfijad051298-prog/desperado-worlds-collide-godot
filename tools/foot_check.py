#!/usr/bin/env python3
"""Per-boot planted-foot check for walk frames.
  foot_check.py FRAMES_DIR --dir forward|backward [--fighter yassin] [--fps 12] [--plant-y 700] [--tol 10]
Target px per animation tick (1024 canvas) is READ FROM THE CODE, never edited:
  speed  = gdata.json CH.<fighter>.speed        S = 'const S :=' in main.gd
  mult   = 1.0 forward, backward multiplier = the 'else 0.8)' factor in the walk line of main.gd
  game_scale = fighters/<fighter>/fighter.json
  target = speed * S * mult / fps / game_scale
Method: boot mask (dark brown, y>540), merged boots split in two by x (2-means), per boot: bottom y and sole x (centre of its lowest 20 rows).
A boot is planted if its bottom y >= --plant-y (soles sit at 703). Planted boots are linked tick to tick (nearest x, must move opposite to
the walking direction); a planted foot that does not link is a hand-over (foot change), reported but not counted as slide.
Frames face right. Forward: planted foot should move LEFT (dx<0) by target per tick. Backward: RIGHT (dx>0).
slide = actual dx - expected dx (px per tick at 1024 scale); screen px = x game_scale. Verdict thresholds (--tol 10 px per tick) are my own, not from the spec."""
import sys, os, re, json, glob, argparse
import numpy as np
from PIL import Image
import scipy.ndimage as ndi
ap = argparse.ArgumentParser(); ap.add_argument("frames"); ap.add_argument("--dir", default="forward", choices=["forward", "backward"])
ap.add_argument("--fighter", default="yassin"); ap.add_argument("--fps", type=float, default=12.0); ap.add_argument("--plant-y", type=int, default=700)
ap.add_argument("--tol", type=float, default=10.0); ap.add_argument("--loop", type=int, default=1); a = ap.parse_args()
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
main = open(os.path.join(root, "main.gd")).read()
S = float(re.search(r"^const S := ([0-9.]+)", main, re.M).group(1))
m = re.search(r"f\.x \+= dirn \* float\(c\.speed\) \* S \* dt \* \(1\.0 if dirn == f\.face else ([0-9.]+)\)", main)
if not m: sys.exit("cannot find the walk speed line in main.gd (code changed?), refusing to guess")
back = float(m.group(1))
speed = float(json.load(open(os.path.join(root, "gdata.json")))["CH"][a.fighter]["speed"])
gs = float(json.load(open(os.path.join(root, "fighters", a.fighter, "fighter.json")))["game_scale"])
mult = 1.0 if a.dir == "forward" else back
target = speed * S * mult / a.fps / gs
print(f"code: speed {speed:g} x S {S:g} x {mult:g} ({a.dir}) / {a.fps:g} fps / game_scale {gs:g} = target {target:.2f} px per tick (1024 canvas) = {target*gs:.2f} screen px")
sign = -1.0 if a.dir == "forward" else 1.0   # expected sign of the planted foot dx in the frame
files = sorted(glob.glob(os.path.join(a.frames, "*.png")))
def boots(path):
    im = np.array(Image.open(path).convert("RGBA")).astype(int); r, g, b = im[..., 0], im[..., 1], im[..., 2]
    mk = (im[..., 3] > 200) & (r < 110) & (g < 85) & (b < 75) & (r >= g - 5); mk[:540] = False
    lab, n = ndi.label(ndi.binary_closing(mk, iterations=2)); out = []
    for k in range(1, n + 1):
        ys, xs = np.where(lab == k)
        if len(ys) < 800: continue
        out.append((ys, xs))
    if len(out) == 1 and (out[0][1].max() - out[0][1].min()) > 200:   # two boots merged: split by x with 2-means
        ys, xs = out[0]; c = np.array([xs.min(), xs.max()], float)
        for _ in range(20):
            lbl = np.abs(xs[:, None] - c[None, :]).argmin(1); c = np.array([xs[lbl == j].mean() if (lbl == j).any() else c[j] for j in range(2)])
        out = [(ys[lbl == 0], xs[lbl == 0]), (ys[lbl == 1], xs[lbl == 1])]
    res = []
    for ys, xs in out:
        bot = int(ys.max()); low = ys >= bot - 20
        res.append({"bot": bot, "x": float(xs[low].mean()), "split": False})
    return sorted(res, key=lambda d: d["x"])
F = [boots(f) for f in files]; N = len(F)
planted = [[b for b in fr if b["bot"] >= a.plant_y] for fr in F]
for i, fr in enumerate(F): print(f"f{i+1}: boots " + ", ".join(f"(bottom y {b['bot']}, sole x {b['x']:.0f}{' PLANTED' if b['bot']>=a.plant_y else ''})" for b in fr))
rows = []; worst = 0.0; linked = 0
rng = range(N) if a.loop else range(N - 1)
for i in rng:
    j = (i + 1) % N; best = None
    for p in planted[i]:
        for q in planted[j]:
            dx = q["x"] - p["x"]
            if dx * sign > 0 and abs(dx) < 3 * target and (best is None or abs(dx) < abs(best[0])):
                best = (dx, p, q)
    if best is None:
        rows.append(f"f{i+1}->f{j+1}: no linked planted boot (hand-over or both lifted)")
    else:
        dx = best[0]; slide = dx - sign * target; linked += 1; worst = max(worst, abs(slide))
        rows.append(f"f{i+1}->f{j+1}: planted dx {dx:+.1f} (target {sign*target:+.1f}) slide {slide:+.1f} px = {slide*gs:+.1f} screen px {'OK' if abs(slide)<=a.tol else 'SLIDE'}")
print("\n".join(rows))
bad = [r for r in rows if "SLIDE" in r]
print(f"linked ticks {linked}/{len(rows)}, worst |slide| {worst:.1f} px (tol {a.tol:g})")
print("PASS" if linked and not bad else "FAIL")
sys.exit(0 if linked and not bad else 1)
