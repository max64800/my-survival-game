"""Bake periodic ore relief fields. RG is slope, B is the mineral mask, A is facet value."""
from pathlib import Path
import sys
import numpy as np
from scipy.ndimage import map_coordinates,gaussian_filter
from scipy.spatial import cKDTree

N=768
y,x=np.mgrid[:N,:N]/N
rng=np.random.default_rng(4241)
def field(n):
    return map_coordinates(rng.normal(size=(n,n)),[y*n,x*n],order=1,mode="grid-wrap")
def band(t):
    v=np.clip(t,0,1)
    return v*v*(3-2*v)
def cells(u,v,count):
    pts=np.stack([u%1,v%1],-1)
    centers=rng.random((count,2))
    ds,ix=cKDTree(centers,boxsize=1.).query(pts,2)
    return (ds[:,:,1]-ds[:,:,0])*np.sqrt(count),ix[:,:,0],ds[:,:,0]*np.sqrt(count)

def bake(style,silver):
    # Connected fracture network. Warp in rock space, then chip the edges.
    a,b=field(6),field(10)
    detail=field(35)
    grit=field(116)
    u=x+.022*a+.011*b+.0034*detail+.0008*grit
    v=y+.031*field(6)+.007*field(19)+.002*field(49)+.0008*field(143)
    fault,_,_=cells(u,v,13)
    seam=np.abs(np.sin(np.pi*(v*3-u*(2 if silver else 1)+.082*b)))
    grain=field(16)
    if style==0:
        width=np.clip(.21+.106*grain+.061*a+.052*detail,.015,.47)
        line=np.maximum(width-seam,.098+.042*b-.8*fault-.053*seam)
        relief=line*3.7
        count=1250 if silver else 680
    else:
        # Flattened plates of native metal collecting in folds of the host rock.
        count=205 if silver else 155
        edge,ix,radius=cells(u,v+(u if silver else 0),count)
        cluster=.6*a+.22*grain+.35*b+.47*(.5-seam)+rng.normal(0,.49,count)[ix]
        relief=np.minimum(.47-radius+.085*detail,.65*edge-.061)+np.clip(cluster,-1.,.25)*.72
        relief=np.maximum(relief,.036-.51*fault+.078*grain)
        count*=3
    edge,ix,radius=cells(u,v,count)
    p=relief+.017*grit-.06*band(1-edge*13)
    metal=band(.5+p*17)
    plane=rng.uniform(.32,.92,count)[ix]
    ledge=band((p+.035)*5)
    gap=band(1-np.abs(p+.048)*12)
    z=.009*ledge+.012*metal*plane+.009*metal*np.minimum(edge,.34)-.006*gap+.0014*detail
    z=gaussian_filter(z,1.2,mode="wrap")
    dx,dy=[(np.roll(z,1,i)-np.roll(z,-1,i))*N*.16 for i in [1,0]]
    scale=np.sqrt(dx*dx+dy*dy+1)
    value=.44+.055*b+.052*detail+.022*grit-.34*gap+metal*(plane-.41)+.19*band(1-np.abs(p-.059)*19)
    return np.uint8(np.clip(np.stack([.5+.5*dx/scale,.5+.5*dy/scale,metal,value],-1),0,1)*255+.5)

with Path(sys.argv[1]).open("wb") as out:
    for style in range(2):
        for silver in range(2):bake(style,silver).tofile(out)
