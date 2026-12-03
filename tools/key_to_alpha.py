#!/usr/bin/env python3
"""Remove a flat #00FF00 key into clean RGBA with despill. usage: key_to_alpha.py in.png out.png"""
import sys
import numpy as np
from PIL import Image
im = np.array(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
# greenness: how much green exceeds the other channels
gr = g - np.maximum(r, b)
a = np.clip(1.0 - (gr - 20) / 120.0, 0, 1)      # fully keyed above ~140, fully kept below ~20
a[gr <= 20] = 1.0
a[gr >= 140] = 0.0
# despill: limit green to max(r,b) on edge pixels
edge = (a > 0) & (a < 1) | ((gr > 0) & (a > 0))
g2 = np.where(edge | (gr > 0), np.minimum(g, np.maximum(r, b)), g)
out = np.dstack([r, g2, b, a * 255]).astype(np.uint8)
Image.fromarray(out, "RGBA").save(sys.argv[2])
print("ok")
