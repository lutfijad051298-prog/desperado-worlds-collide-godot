# Composes Edgar's get-up frames on the approved 600x400 canvas (ground row 360).
# Source art is placed at the same pixel scale the knockdown set uses, with the
# feet planted on the ground row. Frame table is the approved 12-pose plan.
from PIL import Image
import numpy as np, json, sys

W, H, GROUND = 600, 400, 360
SCALE = 0.405  # spec game_scale: source art -> set scale

def load(name):
    return Image.open(f"chars/edgar/{name}").convert("RGBA")

def place(src, feet_x, rot=0.0, pivot=None):
    """Scale, rotate about pivot (in scaled image space), then plant the lowest
    pixel of the result on the ground row."""
    im = src.resize((max(1,int(src.width*SCALE)), max(1,int(src.height*SCALE))), Image.LANCZOS)
    if rot:
        im = im.rotate(rot, resample=Image.BICUBIC, expand=True)
    a = np.array(im)[:,:,3] > 8
    ys, xs = np.nonzero(a)
    if len(ys) == 0:
        raise SystemExit("empty frame")
    # x anchor: feet_x is the horizontal centre of the lowest 10% of pixels
    low = ys.max()
    band = xs[ys >= low-3]
    cx = int(band.mean())
    dx = feet_x - cx
    dy = GROUND - 1 - ys.max()
    canvas = Image.new("RGBA", (W, H), (0,0,0,0))
    canvas.alpha_composite(im, (dx, dy))
    return canvas

if __name__ == "__main__":
    import os
    os.makedirs("chars/edgar/getup", exist_ok=True)
    # anchor frames only for now: g0 must equal knock7, g10/g11 are the idle stance
    g0 = load("edgar_knock7.png")            # already composed at set scale
    g0.save("chars/edgar/getup/g0.png")
    idle = load("edgar_idle1.webp")
    g10 = place(idle, feet_x=300)
    g10.save("chars/edgar/getup/g10.png")
    g11 = g10.copy(); g11.save("chars/edgar/getup/g11.png")
    # report the anchors
    for n in ["g0","g10","g11"]:
        a = np.array(Image.open(f"chars/edgar/getup/{n}.png"))[:,:,3] > 8
        ys, xs = np.nonzero(a)
        print(n, "bbox x", xs.min(), xs.max(), "y", ys.min(), ys.max(), "w", xs.max()-xs.min()+1, "h", ys.max()-ys.min()+1)
    k7 = np.array(load("edgar_knock7.png"))
    d = np.abs(k7.astype(int) - np.array(Image.open("chars/edgar/getup/g0.png"))).max()
    print("g0 vs knock7 max pixel diff:", d)
