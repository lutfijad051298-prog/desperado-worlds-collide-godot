#!/usr/bin/env python3
"""Backward/forward walk checks vs a Master target list.
  back_check.py FRAMES_DIR --tops 104,116,98,110,104,116,98,110 [--lift-frames 3,7 --lift-range 28,36] [--max-bob 24 --aim-bob 18] [--tol 6]
Prints: head-top per frame vs targets (deviation), bob (max-min) vs limit/aim, passing-foot lift in the named frames
(lift = bottom y of the lowest boot minus bottom y of the higher boot; soles at 703), the 8->1 seam step vs the other steps.
Tolerance --tol is mine. Planted-foot travel: run tools/foot_check.py --dir backward on the same folder."""
import sys, glob, argparse, numpy as np
from PIL import Image
import scipy.ndimage as ndi
ap = argparse.ArgumentParser(); ap.add_argument("frames"); ap.add_argument("--tops", default="")
ap.add_argument("--lift-frames", default="3,7"); ap.add_argument("--lift-range", default="28,36")
ap.add_argument("--max-bob", type=float, default=24); ap.add_argument("--aim-bob", type=float, default=18); ap.add_argument("--tol", type=float, default=6); a = ap.parse_args()
fs = sorted(glob.glob(a.frames + "/*.png")); ims = [np.array(Image.open(f).convert("RGBA")) for f in fs]; N = len(ims)
m = [x[..., 3] > 128 for x in ims]; tops = [int(np.argmax(x.any(axis=1))) for x in m]
ok = True
print("head tops", tops, "bob", max(tops) - min(tops), f"(limit {a.max_bob:g}, aim {a.aim_bob:g})")
if max(tops) - min(tops) > a.max_bob: ok = False; print("FAIL bob over limit")
if a.tops:
    T = [int(v) for v in a.tops.split(",")]
    dev = [t - g for t, g in zip(tops, T)]; print("targets", T, "deviation", dev)
    if max(abs(d) for d in dev) > a.tol: ok = False; print(f"FAIL head-top deviation over {a.tol:g} px")
def lowest_two(x):
    r, g, b = [x[..., k].astype(int) for k in range(3)]
    mk = (x[..., 3] > 200) & (r < 110) & (g < 85) & (b < 75) & (r >= g - 5); mk[:540] = False
    lab, n = ndi.label(ndi.binary_closing(mk, iterations=2)); bots = []
    for k in range(1, n + 1):
        ys, xs = np.where(lab == k)
        if len(ys) >= 800: bots.append((int(ys.max()), int(xs.min()), int(xs.max())))
    if len(bots) == 1:   # merged: split at the x valley
        ys, xs = np.where(lab == lab[lab > 0][0]); c = np.array([xs.min(), xs.max()], float)
        for _ in range(20):
            l = np.abs(xs[:, None] - c[None]).argmin(1); c = np.array([xs[l == j].mean() if (l == j).any() else c[j] for j in range(2)])
        bots = [(int(ys[l == j].max()), 0, 0) for j in range(2)]
    return sorted(b[0] for b in bots)
lo, hi = [float(v) for v in a.lift_range.split(",")]
for fr in [int(v) for v in a.lift_frames.split(",")]:
    b = lowest_two(ims[fr - 1])
    lift = (b[-1] - b[0]) if len(b) >= 2 else 0
    print(f"f{fr} foot bottoms {b} lift {lift} px (want {lo:g}-{hi:g})")
    if not (lo - a.tol <= lift <= hi + a.tol): ok = False; print(f"FAIL f{fr} lift outside {lo:g}-{hi:g} +-{a.tol:g}")
st = [int((m[i] ^ m[(i + 1) % N]).sum()) for i in range(N)]
print("adjacent mask steps", st, "seam f8->f1", st[-1], "others median", int(np.median(st[:-1])))
if st[-1] > 1.5 * float(np.median(st[:-1])): ok = False; print("FAIL seam step over 1.5x the others")
print("PASS" if ok else "FAIL"); sys.exit(0 if ok else 1)
