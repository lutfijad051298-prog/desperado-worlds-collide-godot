#!/usr/bin/env python3
"""Idle breathing frames from a REST pose (and optionally a PEAK pose). Localized warp, NO alpha crossfade.

  tween_idle.py REST.png OUTDIR [--peak PEAK.png] [--n 14] [--hip-y 340] [--top-y 95]
                [--amp 6] [--chest 2.5] [--gain 1.0] [--prefix yassin_idle_f] [--preview]
With --peak : a dense flow field is computed from PEAK to REST (OpenCV Farneback); every frame samples
              REST at p + t*flow(p), so colors always come from REST and the shape moves toward PEAK
              (no ghosting). Flow is smoothed, clamped (--max-disp) and faded to zero at the hip line.
Without it  : a synthetic peak field is used: head/shoulders rise by --amp px (smooth ramp, 0 at the hip
              line) and the chest widens by --chest px, one coherent field so attached arms follow.
Fixed always: rows >= hip-y are copied from REST (boots, ground line y=703, pivot x=512 untouched).
Timing curve (14 frames): 1-3 inhale, 4-5 reach peak, 6-7 hold, 8-11 exhale, 12-14 return to rest.
Outputs: OUTDIR/<prefix>01..N.png, preview_strip.png, preview.gif (12 FPS), and a report table.
Needs Pillow, numpy, opencv-python-headless. Never writes next to the inputs."""
import argparse, os, sys
import numpy as np, cv2
from PIL import Image

# t per frame (0 = rest, 1 = peak). Frame 1 is exactly rest; frame 14 is close to rest, the loop closes into frame 1.
CURVE14 = [0.0, 0.25, 0.60, 0.88, 1.0, 1.0, 1.0, 0.86, 0.62, 0.38, 0.16, 0.08, 0.03, 0.01]

def curve(n):
    if n == 14: return CURVE14
    # other N: resample the same shape by linear interpolation
    xs = np.linspace(0, 1, 14); return list(np.interp(np.linspace(0, 1, n), xs, CURVE14))

def load(p): return np.asarray(Image.open(p).convert('RGBA'), dtype=np.float32) / 255.0
def premul(a): o = a.copy(); o[..., :3] *= o[..., 3:4]; return o
def unpremul(a):
    o = a.copy(); al = np.maximum(o[..., 3:4], 1e-6); o[..., :3] = np.clip(o[..., :3] / al, 0, 1); o[o[..., 3] < 1e-3] = 0; return o

def hip_mask(h, hip, fade=40):
    y = np.arange(h, dtype=np.float32); r = np.clip((hip - y) / fade, 0, 1); return r * r * (3 - 2 * r)

def synth_field(rest, hip, top, amp, chest):
    """Displacement D (content at p comes from p + D(p)); shape HxWx2 (dx, dy)."""
    h, w = rest.shape[:2]
    ys, xs = np.where(rest[..., 3] > 0.1); x0, x1 = xs.min(), xs.max(); cx = (x0 + x1) / 2
    lift = np.clip((hip - np.arange(h, dtype=np.float32)) / max(hip - top, 1), 0, 1); lift = lift * lift * (3 - 2 * lift)
    D = np.zeros((h, w, 2), np.float32)
    D[..., 1] = (amp * lift)[:, None]                       # head/shoulders move up (sample from below)
    yy = np.arange(h, dtype=np.float32)
    bell = np.exp(-((yy - (hip - 90)) / 70.0) ** 2)         # chest band around hip-90
    xx = (np.arange(w, dtype=np.float32) - cx) / max((x1 - x0) / 2, 1)
    D[..., 0] = -(chest * bell)[:, None] * xx[None, :]      # outward stretch: sample from the inside
    return D

def flow_field(rest, peak, hip, maxd):
    def g(a):
        al = a[..., 3:4]; return (np.clip((a[..., :3] * al + 0.5 * (1 - al)) * 255, 0, 255)).astype(np.uint8)
    gr, gp = cv2.cvtColor(g(rest), cv2.COLOR_RGB2GRAY), cv2.cvtColor(g(peak), cv2.COLOR_RGB2GRAY)
    F = cv2.calcOpticalFlowFarneback(gp, gr, None, 0.5, 5, 41, 5, 7, 1.5, 0)  # peak -> rest
    F = cv2.GaussianBlur(F, (0, 0), 9)
    m = np.linalg.norm(F, axis=2, keepdims=True); F = F * np.minimum(1.0, maxd / np.maximum(m, 1e-6))
    return F * hip_mask(F.shape[0], hip)[:, None, None]

def sample(P, D, t):
    h, w = P.shape[:2]
    gx, gy = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32))
    return cv2.remap(P, gx + t * D[..., 0], gy + t * D[..., 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=0)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('rest'); ap.add_argument('out'); ap.add_argument('--peak')
    ap.add_argument('--n', type=int, default=14); ap.add_argument('--hip-y', type=int, default=340)
    ap.add_argument('--top-y', type=int, default=95); ap.add_argument('--amp', type=float, default=6.0)
    ap.add_argument('--chest', type=float, default=2.5); ap.add_argument('--max-disp', type=float, default=14.0); ap.add_argument('--gain', type=float, default=1.0)
    ap.add_argument('--prefix', default='yassin_idle_f'); ap.add_argument('--preview', action='store_true', default=True)
    a = ap.parse_args()
    for p in [a.rest] + ([a.peak] if a.peak else []):
        if os.path.abspath(os.path.dirname(os.path.abspath(a.out))) == os.path.abspath(os.path.dirname(os.path.abspath(p))) and os.path.abspath(a.out) == os.path.dirname(os.path.abspath(p)):
            sys.exit('OUTDIR must differ from the input folder (never overwrite inputs)')
    os.makedirs(a.out, exist_ok=True)
    rest = load(a.rest); R = premul(rest)
    if a.peak:
        peak = load(a.peak)
        if peak.shape != rest.shape: sys.exit('size mismatch rest/peak')
        D = flow_field(rest, peak, a.hip_y, a.max_disp) * a.gain; src = 'flow(REST,PEAK)'
    else:
        D = synth_field(rest, a.hip_y, a.top_y, a.amp, a.chest); src = 'synthetic (REST only)'
    ts = curve(a.n); frames = []; rep = []
    for i, t in enumerate(ts):
        o = unpremul(sample(R, D, t))
        o[a.hip_y:] = rest[a.hip_y:]                       # boots / ground line fixed
        im = Image.fromarray((np.clip(o, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA')
        fn = os.path.join(a.out, '%s%02d.png' % (a.prefix, i + 1)); im.save(fn); frames.append(im)
        ys, xs = np.where(o[..., 3] > 0.06)
        rep.append((os.path.basename(fn), round(float(t), 2), int(ys.min()), int(ys.max()), int(xs.min()), int(xs.max()), int((o[..., 3] > 0.5).sum())))
    print('field:', src); print('frame t head_y soles_y xmin xmax area')
    for r in rep: print(*r)
    print('soles all equal:', len({r[3] for r in rep}) == 1, '| f01 identical to rest:', np.allclose(np.asarray(frames[0]), np.asarray(Image.open(a.rest).convert('RGBA'))))
    # preview strip + gif on neutral gray, cropped around the figure
    ys, xs = np.where(rest[..., 3] > 0.1); box = (max(xs.min() - 40, 0), max(ys.min() - 30, 0), min(xs.max() + 40, 1024), min(ys.max() + 20, 768))
    tiles = []
    for im in frames:
        bg = Image.new('RGBA', im.size, (170, 170, 170, 255)); bg.alpha_composite(im); tiles.append(bg.crop(box).convert('RGB'))
    tw, th = tiles[0].size; cols = 7; rows = -(-len(tiles) // cols)
    strip = Image.new('RGB', (cols * tw, rows * th), (170, 170, 170))
    for i, t in enumerate(tiles): strip.paste(t, ((i % cols) * tw, (i // cols) * th))
    strip.save(os.path.join(a.out, 'preview_strip.png'))
    tiles[0].save(os.path.join(a.out, 'preview.gif'), save_all=True, append_images=tiles[1:], duration=int(1000 / 12), loop=0, disposal=2)
    print('preview:', os.path.join(a.out, 'preview_strip.png'), os.path.join(a.out, 'preview.gif'))

if __name__ == '__main__': main()
