# Composes Edgar's get-up frames on the approved 600x400 canvas (ground row 360) from poses
# rendered through the real draw path at game scale (tools/getup_src.gd), so every frame
# shares one scale by construction. Factor 0.71 was measured, not guessed: the plain ko pose
# renders 316x74 at 960x540 and sits 224x53 on the knockdown canvas (224/316 = 0.709,
# 53/74 = 0.716).
from PIL import Image
import numpy as np, os

W, H, GROUND = 600, 400, 360
K = 0.71

def load(p):
    return Image.open(p).convert("RGBA")

def place(src, rot=0.0, x=300, dy=0.0):
    im = src.resize((max(1,int(src.width*K)), max(1,int(src.height*K))), Image.LANCZOS)
    # rotate about the planted foot, not the image centre, so the body does not slide
    a0 = np.array(im)[:,:,3] >= 200
    ys0, xs0 = np.nonzero(a0)
    low0 = ys0.max()
    band0 = xs0[ys0 >= low0-2]
    pivot = (int(band0.mean()), int(low0))
    if rot:
        w0, h0 = im.size
        im = im.rotate(rot, resample=Image.BICUBIC, expand=True, center=pivot)
        off = ((im.width - w0) // 2, (im.height - h0) // 2)
    else:
        off = (0, 0)
    # the planted foot lands exactly on (x, ground row) in every frame
    px = pivot[0] + off[0]
    py = pivot[1] + off[1]
    canvas = Image.new("RGBA", (W,H), (0,0,0,0))
    canvas.alpha_composite(im, (int(x - px), int(GROUND - 1 - py + dy)))
    # nothing may sink below the floor: lift the frame until its lowest solid pixel is on the row
    a2 = np.array(canvas)[:,:,3] >= 200
    ys2, _ = np.nonzero(a2)
    if len(ys2) and ys2.max() > GROUND - 1:
        canvas = Image.new("RGBA", (W,H), (0,0,0,0))
        canvas.alpha_composite(im, (int(x - px), int(GROUND - 1 - py + dy) - int(ys2.max() - (GROUND-1))))
    return canvas

TABLE = [
    ("g0",  None,                 0.0),
    ("g1",  "/tmp/gs_ko.png",    -4.0),
    ("g2",  "/tmp/gs_ko.png",   -10.0),
    ("g3",  "/tmp/gs_ko.png",   -18.0),
    ("g4",  "/tmp/gs_crouch.png", 70.0),
    ("g5",  "/tmp/gs_crouch.png", 45.0),
    ("g6",  "/tmp/gs_crouch.png", 15.0),
    ("g7",  "/tmp/gs_crouch.png",  0.0),
    ("g8",  "/tmp/gs_hit.png",    0.0),
    ("g9",  "/tmp/gs_idle.png",   2.0),
    ("g10", "/tmp/gs_idle.png",   0.0),
    ("g11", "/tmp/gs_idle.png",   0.0),
]

if __name__ == "__main__":
    out = "chars/edgar/getup"
    os.makedirs(out, exist_ok=True)
    for name, src, rot in TABLE:
        if src is None:
            img = load("chars/edgar/edgar_knock7.png")
        else:
            img = place(load(src), rot=rot)
        img.save(f"{out}/{name}.png")
    for name, _, _ in TABLE:
        a = np.array(load(f"{out}/{name}.png"))[:,:,3] >= 200
        ys, xs = np.nonzero(a)
        print(name, "x", xs.min(), xs.max(), "y", ys.min(), ys.max(), "w", xs.max()-xs.min()+1, "h", ys.max()-ys.min()+1)
    print("g0 identical to knock7:", np.abs(np.array(load("chars/edgar/edgar_knock7.png")).astype(int) - np.array(load(f"{out}/g0.png")).astype(int)).max() == 0)
