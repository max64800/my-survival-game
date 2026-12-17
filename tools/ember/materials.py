"""Generate repeatable triplanar relief data. R worn height, G fine height, B oxide, A sediment."""
import numpy as np
from pathlib import Path
rng=np.random.default_rng(42)
n=1024
y,x=np.mgrid[:n,:n]/n
def noise(nx,ny,u=x,v=y):
    tile=rng.normal(size=(ny,nx))
    q=u*nx; r=v*ny
    i=q.astype(int)%nx; j=r.astype(int)%ny
    a,b=q%1,r%1
    a=a*a*(3-2*a);b=b*b*(3-2*b)
    return (tile[j,i]*(1-a)+tile[j,(i+1)%nx]*a)*(1-b)+(tile[(j+1)%ny,i]*(1-a)+tile[(j+1)%ny,(i+1)%nx]*a)*b
def bands(base,ratio=1):
    return sum(noise(base*(2**i),base*ratio*(2**i))/(1.89**i) for i in range(5))
wet=bands(3)
drift=bands(6)
grit=bands(56)
u=(x+.013*wet+.004*drift+.001*grit)%1
v=(y+.017*wet+.006*drift+.0016*grit)%1
def chips(nx,ny):
    px=u*nx;py=v*ny
    offsets=rng.uniform(.09,.91,size=(ny,nx,2))
    low=np.ones_like(x)*100;high=low.copy()
    for dx in [-1,0,1]:
        for dy in [-1,0,1]:
            i=px.astype(int)+dx;j=py.astype(int)+dy
            ov=offsets[j%ny,i%nx]
            d=(px-i-ov[:,:,0])**2+(py-j-ov[:,:,1])**2
            high=np.minimum(high,np.maximum(d,low))
            low=np.minimum(low,d)
    return np.sqrt(high)-np.sqrt(low)
def sat(a):return np.clip(a,0,1)
def ramps(a):
    a=sat(a)
    return a*a*(3-2*a)
joints=chips(6,14)
chips2=chips(21,26)
broken=ramps((.052-joints)*21)*ramps(.51+.43*drift+.08*grit)
ledge=ramps(joints*3.6)
shale=.24+.35*ledge-.25*broken+.095*wet+.055*drift+.023*grit
pebble=ramps(chips2*3.7)*ramps(.36+.48*drift+.12*grit)
floor=.33+.46*pebble+.11*grit+.071*wet-.083*broken
fine=.51+.18*grit+.073*noise(413,413)
oxide=.41+.17*bands(14,3)+.13*drift+.08*grit
(Path(__file__).parent/'beds.dat').write_bytes((sat(np.stack((shale,fine,oxide,floor),axis=2))*255).astype(np.uint8).tobytes())
