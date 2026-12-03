#!/usr/bin/env python3
"""Split a generated animation sheet (grid of poses) into production frames.
  split_sheet.py SHEET.png OUTDIR --anim walk_forward [--cols 4 --rows 2 --frames 8] [--rest REST.png]
                 [--key auto|green|alpha] [--anchor torso|bbox] [--per-frame-scale] [--fps 12] [--prefix yassin_walk_f]
Pipeline: grid -> cells -> key (flat #00FF00 with despill, or existing alpha) -> drop stray specks -> crop
  -> ONE global scale so the median figure height equals the Rest height (600 px; per-frame scale only with
  --per-frame-scale, so the natural bob is kept) -> place on 1024x768 with the lowest sole row at y=703
  (ground line 704) and the body centre at x=512 (torso centroid; --anchor bbox centres the bounding box).
Writes OUTDIR/frames/<prefix>NN.png, OUTDIR/anim/sprite_sheet.png + metadata.json, OUTDIR/preview_strip.png,
then runs validate_walk.py (or validate_sheet.py for non-walk anims) on OUTDIR/anim and prints its verdict.
Never touches the game folders; copy the result in only after approval. Needs Pillow, numpy, scipy."""
import argparse, json, os, subprocess, sys
import numpy as np
from PIL import Image
from scipy import ndimage

def key_green(rgb):
    r, g, b = [rgb[..., i].astype(np.float32) for i in range(3)]
    gr = g - np.maximum(r, b)
    a = np.clip(1.0 - (gr - 20) / 120.0, 0, 1); a[gr <= 20] = 1.0; a[gr >= 140] = 0.0
    edge = (gr > 0) & (a > 0)
    g2 = np.where(edge, np.minimum(g, np.maximum(r, b)), g)
    return np.dstack([r, g2, b, a * 255]).astype(np.uint8)

def to_rgba(cell, mode):
    arr = np.array(cell.convert("RGBA"))
    has_alpha = arr[..., 3].min() < 250
    if mode == "alpha" or (mode == "auto" and has_alpha): return arr
    c = arr[:6, :6, :3].reshape(-1, 3).mean(0)   # corner colour decides auto
    if mode == "green" or (c[1] > 150 and c[0] < 100 and c[2] < 100): return key_green(arr[..., :3])
    sys.exit("cannot key this sheet: no alpha and the corner is not green (%s). Ask for a #00FF00 background or transparency." % c.astype(int))

def clean(arr, min_blob=300):
    m = arr[..., 3] > 16
    lab, n = ndimage.label(m)
    if n > 1:
        sizes = ndimage.sum(m, lab, range(1, n + 1))
        keep = {i + 1 for i, s in enumerate(sizes) if s >= max(min_blob, 0.02 * sizes.max())}
        drop = ~np.isin(lab, list(keep)); arr = arr.copy(); arr[drop] = 0
    return arr

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet"); ap.add_argument("out"); ap.add_argument("--anim", default="walk_forward")
    ap.add_argument("--cols", type=int, default=4); ap.add_argument("--rows", type=int, default=2)
    ap.add_argument("--frames", type=int, default=8); ap.add_argument("--rest")
    ap.add_argument("--key", default="auto", choices=["auto", "green", "alpha"])
    ap.add_argument("--anchor", default="torso", choices=["torso", "bbox"])
    ap.add_argument("--per-frame-scale", action="store_true"); ap.add_argument("--fps", type=int, default=12)
    ap.add_argument("--prefix", default=None); ap.add_argument("--no-loop", action="store_true")
    a = ap.parse_args()
    prefix = a.prefix or "yassin_%s_f" % a.anim
    sheet = Image.open(a.sheet); W, H = sheet.size; cw, ch = W // a.cols, H // a.rows
    print("sheet %dx%d grid %dx%d cell %dx%d%s" % (W, H, a.cols, a.rows, cw, ch, "" if (W % a.cols == 0 and H % a.rows == 0) else "  (WARNING: size not divisible, edge pixels dropped)"))
    rest_h = 600
    if a.rest:
        ra = np.array(Image.open(a.rest).convert("RGBA"))[..., 3] > 16; ys = np.where(ra.any(1))[0]; rest_h = int(ys.max() - ys.min() + 1)
    figs = []
    for i in range(a.frames):
        r, c = divmod(i, a.cols)
        arr = clean(to_rgba(sheet.crop((c * cw, r * ch, c * cw + cw, r * ch + ch)), a.key))
        ys, xs = np.where(arr[..., 3] > 16)
        if len(ys) == 0: sys.exit("cell %d is empty" % i)
        touch = xs.min() == 0 or ys.min() == 0 or xs.max() == cw - 1 or ys.max() == ch - 1
        if touch: print("WARNING: figure %d touches its cell edge (cropped or neighbour bleed)" % i)
        figs.append(arr[ys.min():ys.max() + 1, xs.min():xs.max() + 1])
    hs = [f.shape[0] for f in figs]; gs = rest_h / float(np.median(hs))
    print("figure heights (source px):", hs, "global scale %.4f -> median %d px" % (gs, rest_h))
    os.makedirs(os.path.join(a.out, "frames"), exist_ok=True); os.makedirs(os.path.join(a.out, "anim"), exist_ok=True)
    frames = []
    for i, f in enumerate(figs):
        s = (rest_h / f.shape[0]) if a.per_frame_scale else gs
        im = Image.fromarray(f, "RGBA"); nw, nh = max(1, round(im.width * s)), max(1, round(im.height * s))
        p = np.array(im).astype(np.float32); p[..., :3] *= p[..., 3:4] / 255.0       # premultiply for a clean resample
        pim = Image.fromarray(p.astype(np.uint8), "RGBA").resize((nw, nh), Image.LANCZOS)
        q = np.array(pim).astype(np.float32); al = np.maximum(q[..., 3:4], 1.0); q[..., :3] = np.clip(q[..., :3] * 255.0 / al, 0, 255); q[q[..., 3] < 2] = 0
        fig = q.astype(np.uint8)
        al8 = fig[..., 3] > 16; ys, xs = np.where(al8)
        if a.anchor == "torso":
            top = ys.min(); sel = (ys < top + 0.45 * (ys.max() - top)); cx = xs[sel].mean() if sel.any() else (xs.min() + xs.max()) / 2
        else: cx = (xs.min() + xs.max()) / 2
        x0 = int(round(512 - cx)); y0 = 704 - (ys.max() + 1)   # lowest opaque row -> y=703
        canvas = np.zeros((768, 1024, 4), np.uint8)
        yy0, xx0 = max(y0, 0), max(x0, 0); yy1, xx1 = min(y0 + fig.shape[0], 768), min(x0 + fig.shape[1], 1024)
        canvas[yy0:yy1, xx0:xx1] = fig[yy0 - y0:yy1 - y0, xx0 - x0:xx1 - x0]
        cy, cx2 = np.where(canvas[..., 3] > 16)
        if cx2.min() < 8 or cy.min() < 8 or cx2.max() > 1015: print("WARNING: frame %d is closer than 8 px to the canvas edge (or cropped)" % (i + 1))
        out = Image.fromarray(canvas, "RGBA"); out.save(os.path.join(a.out, "frames", "%s%02d.png" % (prefix, i + 1))); frames.append(out)
    cols = 4; rows = -(-len(frames) // cols); S = Image.new("RGBA", (cols * 1024, rows * 768), (0, 0, 0, 0))
    for i, f in enumerate(frames): S.paste(f, ((i % cols) * 1024, (i // cols) * 768))
    S.save(os.path.join(a.out, "anim", "sprite_sheet.png"), optimize=True)
    json.dump({"anim": a.anim, "sheet": "sprite_sheet.png", "frames": len(frames), "cols": cols, "frame_size": [1024, 768], "fps": a.fps,
               "loop": not a.no_loop, "pivot": [512, 704], "phases": None, "order": "row-major", "grounded": True,
               "note": "assembled by split_sheet.py, not approved"}, open(os.path.join(a.out, "anim", "metadata.json"), "w"))
    b = frames[0].getbbox(); allb = [f.getbbox() for f in frames]
    box = (min(x[0] for x in allb) - 30, min(x[1] for x in allb) - 20, max(x[2] for x in allb) + 30, max(x[3] for x in allb) + 15)
    tw, th = box[2] - box[0], box[3] - box[1]; strip = Image.new("RGB", (len(frames) * tw, th), (170, 170, 170))
    for i, f in enumerate(frames):
        bg = Image.new("RGBA", f.size, (170, 170, 170, 255)); bg.alpha_composite(f); strip.paste(bg.crop(box).convert("RGB"), (i * tw, 0))
    strip.save(os.path.join(a.out, "preview_strip.png"))
    tool = "validate_walk.py" if a.anim.startswith("walk") or a.anim.startswith("dash") else "validate_sheet.py"
    print("--- %s on %s" % (tool, os.path.join(a.out, "anim")))
    sys.exit(subprocess.call([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), tool), os.path.join(a.out, "anim")]))

if __name__ == "__main__": main()
