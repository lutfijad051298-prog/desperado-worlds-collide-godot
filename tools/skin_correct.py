#!/usr/bin/env python3
"""Uniform skin-only colour shift. skin_correct.py FRAMES_DIR OUT_DIR REF.png
Builds a soft skin mask (orange/pink hues; excludes white shirt/wraps, olive pants, dark boots/hair), measures the median skin RGB
over all frames, and adds ONE constant per-channel offset (reference median - walk median) to masked pixels. Lighting/shadow detail is kept
(offset, not replacement). Prints before/after medians."""
import sys, glob, os, numpy as np
from PIL import Image, ImageFilter
import scipy.ndimage as ndi
def strict(a):
    m=(a[...,3]>200)&(a[...,0]>170)&(a[...,0].astype(int)-a[...,2]>60)&(a[...,1]>90)&(a[...,1]<190)
    lab,n=ndi.label(m)   # drop small specks (pants highlights): keep components of >= 300 px
    if n==0: return m
    sz=ndi.sum(m,lab,range(1,n+1)); keep=np.zeros(n+1,bool); keep[1:]=sz>=300
    return keep[lab]
from PIL import ImageFilter as _IF
def broad(a):
    # skin-hue pixels (hue <= 26 deg, i.e. orange/pink, not tan/olive) within 7 px of a strict skin pixel
    r,g,b=[a[...,i].astype(float) for i in range(3)]
    hue=60*(g-b)/np.maximum(r-b,1)
    cand=(a[...,3]>0)&(r>=110)&(r-b>=45)&(g>=b)&(hue<=26)
    near=np.array(Image.fromarray((strict(a)*255).astype(np.uint8)).filter(_IF.MaxFilter(15)))>0
    return cand&near
def med(arrs):
    px=np.concatenate([a[strict(a)][:,:3] for a in arrs]); return np.median(px,axis=0)
src,out,ref=sys.argv[1:4]; os.makedirs(out,exist_ok=True)
fs=sorted(glob.glob(src+'/*.png')); arrs=[np.array(Image.open(f).convert('RGBA')) for f in fs]
target=med([np.array(Image.open(ref).convert('RGBA'))]); cur=med(arrs); delta=target-cur
print('target',target,'before',cur,'delta',delta)
res=[]
for f,a in zip(fs,arrs):
    m=Image.fromarray((broad(a)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))
    w=(np.array(m).astype(float)/255)[...,None]
    o=a.copy().astype(float); o[...,:3]=np.clip(o[...,:3]+delta*w,0,255)
    o=o.astype(np.uint8); o[...,3]=a[...,3]; res.append(o)
    Image.fromarray(o).save(os.path.join(out,os.path.basename(f)))
print('after (re-run strict sampler, pixel set can change)',med(res))
px0=np.concatenate([a[strict(a)][:,:3] for a in arrs]); px1=np.concatenate([o[strict(a)][:,:3] for a,o in zip(arrs,res)])
print('same pixels before',np.median(px0,axis=0),'after',np.median(px1,axis=0))
ia=np.array(Image.open(ref).convert('RGBA')); bm=lambda L:np.median(np.concatenate([x[broad(x)][:,:3] for x in L]),axis=0)
print('BROAD mask median: idle',bm([ia]),'walk before',bm(arrs),'walk after',bm(res))
print('mask px per frame',[int(broad(a).sum()) for a in arrs])
