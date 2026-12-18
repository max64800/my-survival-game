"""Offline workshop sculpt. Run with python tools/workshop_forge.py <scratch>,
then set FORGE_DIR to that folder and run tools/bake_workshop.gd in Godot.
Lengths are metres, Y is up, +Z faces the player. No collision geometry."""
from pathlib import Path
import sys
import math
import random
import numpy as np
from scipy.spatial import cKDTree
from math import sin, cos, pi, tau, sqrt

OUT = Path(sys.argv[1])
OUT.mkdir(exist_ok=True, parents=True)
rng = random.Random(42)
rnd = rng.uniform
V = np.asarray
X,Y,Z = np.eye(3)
rows = []
# Each finish selects a brush in the shader. RGB values are linear pigments.
rock=(.197,.169,.144,0)
slate=(.072,.083,.099,0)
sand=(.354,.236,.137,0)
brick=(.307,.083,.032,0)
iron=(.062,.067,.076,1)
steel=(.265,.286,.317,1)
brass=(.547,.249,.064,1)
copper=(.407,.116,.041,1)
dark=(.024,.016,.017,0)
oak=(.221,.084,.032,2)
wood=(.37,.178,.064,2)
root=(.108,.039,.018,2)
hide=(.249,.087,.033,3)
straw=(.53,.294,.088,3)
red=(.338,.033,.016,3)
linen=(.647,.446,.25,3)
teal=(.017,.121,.124,3)
coal=(.823,.079,.003,4)
fire=(1.,.404,.032,4)
blue=(.045,.583,.703,4)
water=(.018,.108,.127,5)
dirt=(.092,.037,.019,6)
ribbon=(.52,.033,.011,7)
bark=(.12,.046,.018,8)

def tint(c,k):
    return (*[min(1.,i*k) for i in c[:3]],c[3])

def unit(a):
    return a/max(1.e-9,np.linalg.norm(a))

def face(poly,c,center):
    p=V(poly)
    n=unit(np.cross(p[1]-p[0],p[2]-p[0]))
    if n.dot(np.mean(p,axis=0)-center)<0:
        n=-n
        p=p[::-1]
    if n.dot(n)<.9: return
    # Godot front faces are clockwise.
    for j in range(1,len(p)-1):
        for point in (p[0],p[j+1],p[j]):
            rows.append((*point,*n,*c[:3],1.,c[3],0.))

def loft(rings,c,caps=True):
    rings=V(rings)
    center=rings.mean(axis=(0,1))
    for i,(a,b) in enumerate(zip(rings,rings[1:])):
        for j in range(len(a)):
            k=(j+1)%len(a)
            shade=1. if len(rings)<4 else (1.12 if i==len(rings)-2 else (.79 if i==0 else 1.))
            face([a[j],a[k],b[k],b[j]],tint(c,shade),center)
    if caps:
        for r in [rings[0],rings[-1]]:face(r,c,center)

def octagon(w,d,e):
    a,b=w/2,d/2
    e=min(e,.47*a,.47*b)
    return V([(-a+e,-b),(a-e,-b),(a,-b+e),(a,b-e),(a-e,b),(-a+e,b),(-a,b-e),(-a,-b+e)])

def beam(a,b,w,d,c,e=.012,front=Z):
    a,b=V(a),V(b)
    axis=unit(b-a)
    if abs(axis.dot(front))>.95:front=Y
    u=unit(np.cross(axis,front))
    v=np.cross(u,axis)
    h=min(np.linalg.norm(b-a)*.18,w*.16,d*.16,e*.65)
    def ring(p,r):
        return [p+x*u+y*v for x,y in octagon(w-r,d-r,e)]
    loft([ring(a,h*1.6),ring(a+axis*h,0),ring(b-axis*h,0),ring(b,h*1.6)],c)

def box(p,size,c,e=.013):
    w,h,d=size
    beam(V(p)-Y*h/2,V(p)+Y*h/2,w,d,c,e)

def axis_basis(axis):
    u=unit(np.cross(axis,X if abs(axis[0])<.85 else Z))
    return u,np.cross(axis,u)

def rod(a,b,r,c,r2=None,n=12,bevel=.006):
    a,b=V(a),V(b)
    axis=unit(b-a)
    u,v=axis_basis(axis)
    if r2 is None:r2=r
    e=min(bevel,r*.19,r2*.19,np.linalg.norm(b-a)*.19)
    loop=V([u*cos(i*tau/n)+v*sin(i*tau/n) for i in range(n)])
    if e<.001: loft([a+loop*r,b+loop*r2],c)
    else: loft([a+loop*(r-e),a+axis*e+loop*r,b-axis*e+loop*r2,b+loop*(r2-e)],c)

def drum(x,y,z,r,h,c,top=None,n=16):
    rod((x,y,z),(x,y+h,z),r,c,top,n)

def tube(path,r,c,n=7):
    path=V(path)
    u,v=axis_basis(unit(path[1]-path[0]))
    last=None
    for i,p in enumerate(path):
        axis=unit(path[min(i+1,len(path)-1)]-path[max(i-1,0)])
        v=unit(np.cross(axis,u))
        u=np.cross(v,axis)
        ring=[p+r*(u*cos(j*tau/n)+v*sin(j*tau/n)) for j in range(n)]
        if last is not None:loft([last,ring],c,False)
        last=ring

def oval(p,scale,c,n=12,m=7,exp=1.,noise=0.,dent=0.):
    def f(x):return math.copysign(abs(x)**exp,x)
    rings=[]
    for j in range(m+1):
        a=pi*(j/m-.5)*.99995
        ring=[]
        for i in range(n):
            t=tau*i/n
            x,z=f(cos(t)*cos(a)),f(sin(t)*cos(a))
            y=f(sin(a))
            if y>0:y-=dent*max(0.,1.-x*x-z*z)
            ring.append(V(p)+V(scale)*V([x,y,z])*(1+rnd(-noise,noise)))
        rings.append(ring)
    loft(rings,c)

def chunk(p,size,c):
    loop=[(cos(i*tau/7)*rnd(.79,1.07),sin(i*tau/7)*rnd(.79,1.07)) for i in range(7)]
    loft([[V(p)+V(size)*V((x*r+off,y+rnd(-.11,.11),z*r)) for x,z in loop]
          for y,r,off in [(-.89,.66,0),(-.3,1,0),(.51,.85,.06),(.93,.42,.14)]],c)

def save(name):
    if len(sys.argv)>2 and name not in sys.argv[2:]:
        rows.clear()
        return
    data=np.array(rows,dtype='<f4')
    assert np.isfinite(data).all() and len(rows)%3==0
    # Bake short-range contact shadows from area-weighted samples of the sculpt.
    tri=data[:, :3].reshape(-1,3,3)
    area=np.linalg.norm(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]),axis=1)
    gen=np.random.default_rng(42)
    sample=tri[gen.choice(len(tri),size=24000,p=area/area.sum())]
    cloud=(sample*gen.dirichlet([1,1,1],len(sample))[:,:,None]).sum(axis=1)
    tree=cKDTree(cloud)
    pts,index=np.unique(data[:,:6],axis=0,return_inverse=True)
    hits=np.zeros(len(pts))
    for distance in (.026,.063,.12):
        loc=pts[:,:3]+distance*pts[:,3:6]
        occ=tree.query_ball_point(loc,distance*.92,return_length=True)
        hits+=np.minimum(1.,occ*area.sum()/(len(sample)*distance**2*2.3))
    data[:,6:9]*=(1.-hits[index.ravel(),None]*.185)
    data.tofile(OUT/(name+'.bin'))
    print(name,len(rows)//3)
    rows.clear()

def diamond(x,y,z,r,c):
    for side in (-1,1):
        for t in (-1,1):
            beam((x+side*r,y,z),(x,y+t*r,z),.17*r,.028,c,.005)

# A wedge of the kiln wall, or a voussoir when the axis points towards the player.
def wedge(center,a,b,inner,outer,height,c,arch=False,shrink=0.):
    def ring(z,e):
        r=inner+e-z*shrink
        s=outer-e-z*shrink
        j=e/max(outer,.02)
        return [V(center)+V((cos(t)*radius,sin(t)*radius,z) if arch else
                            (sin(t)*radius,z,cos(t)*radius))
                for t,radius in [(a+j,r),(a+j,s),(b-j,s),(b-j,r)]]
    e=min(.014,height*.19,(outer-inner)*.14,(b-a)*inner*.21)
    loft([ring(0,e),ring(e,0),ring(height-e,0),ring(height,e)],c)

def arch(x,y,z,r,w,d,c,legs):
    for side in (-1,1):
        for i in range(legs):
            box((x+side*(r+w/2),y-(i+.5)*w,z+d/2),(w,w-.003,d),tint(c,rnd(.72,1.1)),.019)
    for i in range(9):
        wedge((x,y,z),pi*i/9+.004,pi*(i+1)/9-.004,r,r+w*(1.24 if i==4 else 1),
              d+(.031 if i==4 else 0),tint(c,rnd(.78,1.18)),True)

def hearth(x,y,z,r,span,depth,w,c,grate=False,live=False):
    # Recessed opening. The lintel rests above the arch and the coals are inside.
    box((x,y+span*.5,z-depth),(2*r+.12,span+2*r,.07),dark)
    box((x,y-.012,z-depth*.43),(2*r+.16,.054,depth*1.2),iron)
    arch(x,y+span,z-.138,r,w,.168,c,round(span/w))
    if live:
        for i in range(37):
            xx=r*rnd(-.84,.84)
            zz=rnd(-depth*.78,-.037)
            chunk((x+xx,y+rnd(.012,.042),z+zz),(.052,.031,.046),rng.choice([dark,coal,dark,slate]))
        for i in range(2):
            rod((x-r*.77,y+.064,z-.212+i*.134),(x+r*.79,y+.069,z-.178+i*.126),.032,dark,.043,8)
    else:
        cold_coals(x,y,z,r,depth)
    if grate:
        box((x,y+.09,z),(r*2.09,.028,.04),iron)
        for i in [-1,1]:
            box((x+i*r*.69,y+.076,z-.008),(.025,.154,.033),iron)

def cold_coals(x,y,z,r,depth):
    for i in range(23):
        xx=r*rnd(-.82,.82)
        zz=rnd(-depth*.78,-.021)
        chunk((x+xx,y+rnd(.014,.049),z+zz),(.056,.038,.049),rng.choice([coal,fire,dark,coal]))
    for i in range(8):
        xx=(i-3.5)*r*.173
        h=.086+.044*sin(8*i)
        chunk((x+xx,y+.086,z-.196),(.044,h,.047),tint(coal,.67+.35*cos(i*5)))
    for i in range(2):
        rod((x-r*.84,y+.063+i*.051,z-.158),(x+r*.84,y+.077+i*.055,z-.123),.04,root,.046,8)
def stack(x,y,z,r,h):
    drum(x,y,z,r,h,iron,r*.84,10)
    for t in [.08,.74]:
        drum(x,y+h*t,z,r*(1.09-.16*t),.048,copper,n=10)
    drum(x,y+h-.047,z,r*1.06,.052,steel,n=10)
    drum(x,y+h+.003,z,r*.86,.007,dark,n=10)

# Keep the random streams for the untouched V2 assets stable.
def resume_v2(offset):
    rng.seed(42)
    for _ in range(offset): rng.getrandbits(32)

def furnace(x,r,top):
    z=-.059
    front=z+r*1.021
    drum(x,.004,z,r*1.05,.132,slate,r*1.1,13)
    drum(x,.115,z-.139,r*.64,.577,dark,n=12)
    # Split stones with battered, slightly twisted faces. Break courses at the jambs.
    levels=[.102,.271,.408,.55,.692,.824,.959,1.069]
    profile=[1.065,1.025,1.,.97,.93,.834,.653,.51]
    for i,(y,end) in enumerate(zip(levels,levels[1:])):
        gap=[.45,.46,.45,.32,0,0,0][i]
        count=[11,13,11,14,13,12,10][i]
        start=gap if gap else i*.31
        cuts=np.linspace(start,start+tau-gap*2,count+1)
        for j in range(1,count): cuts[j]+=rnd(-.074,.074)
        for j,(a,b) in enumerate(zip(cuts,cuts[1:])):
            push=rnd(-.009,.011)
            twist=rnd(-.014,.014)
            rings=[]
            h=end-y
            for t,e in [(0,.014),(.015,0),(h-.015,0),(h,.014)]:
                rad=r*(profile[i]+(profile[i+1]-profile[i])*t/h)+push
                ring=[]
                for angle,depth in [(a,.198),(a,0),((a+b)*.5,-.018),(b,0),(b,.198)]:
                    u=angle+twist*t/h+(.5*(a+b)-angle)*(e*3.4)
                    R=rad-depth+(e if depth>0 else -e)+rnd(-.006,.006)
                    ring.append((x+R*sin(u),y+t+rnd(-.006,.006),z+R*cos(u)))
                rings.append(ring)
            loft(rings,tint(rng.choice([rock,rock,slate,sand]),rnd(.5,1.08)))
    drum(x,.657,z,r*.915,.395,tint(slate,.66),r*.48,18)
    hearth(x,.142,front,.215,.247,.294,.119,tint(sand,.74),True,True)
    for j in range(3):
        box((x+(j-1)*.218,.092,front-.048),(.221,.093,.246),tint(slate,rnd(.68,1.2)),.025)
    for side in [-1,1]:
        for j in range(8):
            chunk((x+side*rnd(.28,.392),.031+rnd(0,.021),front-rnd(.003,.112)),(.044,.042,.055),rng.choice([dark,dark,slate]))
    # Blackened compression hoops and four forged lugs.
    for y,rad in [(.719,1.035),(.991,.726)]:
        drum(x,y,z,r*rad,.061,iron,r*rad-(.047 if y<.8 else .057),16)
        drum(x,y+.013,z,r*rad-.006,.012,copper,r*rad-.016,16)
        for j in range(4):
            t=j*pi/2+pi/4
            p=V((x,y+.026,z))
            v=V((sin(t),0,cos(t)))
            rod(p+v*(r*rad-.065),p+v*(r*rad+.009),.031,iron,.024,7)
    stack(x,1.047,z,r*.468,top-1.047)
    drum(x,top-.103,z,r*.455,.061,tint(iron,.48),n=10)

furnace(0,.571,1.477)
save("smelter")
for sign in (-1,1):
    furnace(.712*sign,.507,1.406)
    tube([(sign*.724,1.23,-.059),(sign*.434,1.23,-.059),(sign*.315,1.177,-.059),
          (sign*.204,.942,-.059),(0,.93,-.059)],.07,copper,10)
    rod((sign*.31,1.173,-.059),(sign*.341,1.205,-.059),.089,iron)
    rod((sign*.452,1.23,-.059),(sign*.491,1.23,-.059),.084,brass)
drum(0,.006,-.059,.244,.333,slate,.219,8)
drum(0,.299,-.059,.18,.695,iron,.121,8)
for j in range(5): drum(0,.462+.094*j,-.059,.183-.009*j,.036,copper,n=8)
box((0,.241,.247),(.302,.268,.548),slate,.036)
box((0,.38,.28),(.161,.022,.468),coal)
for s in [-1,1]:box((.107*s,.393,.28),(.059,.09,.484),iron)
save("twin_smelter")
resume_v2(8719)

# Squat firebrick bee-hive kiln, corbelled courses and vent crown.
drum(-.062,.008,0,.636,.098,slate)
for i,(r,upper) in enumerate(zip([.615,.622,.619,.609,.583,.523,.437,.33],[.622,.619,.609,.583,.523,.437,.33,.229])):
    for j in range(16):
        a=(j+(i%2)*.5)*tau/16
        if i<4 and abs(math.remainder(a,tau))<.64:continue
        wedge((-.062,.103+.125*i,0),a-.192,a+.192,r-.154,r,.123,tint(brick,rnd(.69,1.27)),False,(r-upper)/.125)
drum(-.062,.112,-.15,.412,.547,dark)
for side in [-1,1]:
    for j in range(4):
        box((-.062+side*.384,.169+.123*j,.325),(.175,.122,.311),tint(brick,.87+.09*(j%2)),.019)
box((-.062,.588,.347),(.64,.121,.297),brick,.028)
hearth(-.062,.106,.596,.202,.222,.294,.111,sand)
for r,y in [(.621,.616),(.534,.87)]:
    drum(-.062,y,0,r,.049,iron,r-.021)
drum(-.062,1.088,0,.241,.143,brick,.219)
drum(-.062,1.209,0,.259,.066,slate)
drum(-.062,1.272,0,.187,.008,dark)
save("kiln")

# Bakery. Leave a real void through the front wall with a stone hearth shelf.
for i in range(3):
    for j in range(4):
        box((-.483+j*.294,.085+i*.153,-.047),(.289,.15,.931),tint(rock,rnd(.75,1.29)),.023)
box((-.048,.493,.014),(1.19,.099,1.091),slate,.036)
for side in (-1,1):
    for i in range(3):
        box((-.05+side*.437,.636+i*.166,-.028),(.223,.163,.826),tint(brick,rnd(.89,1.24)),.019)
box((-.05,.805,-.283),(.866,.57,.32),dark)
for i in range(3):
    for j in range(3):
        box((-.383+.333*j,.636+.166*i,-.442),(.328,.162,.126),tint(brick,.8+.11*((i+j)%3)),.018)
for s in [-1,1]:
    for h in [.631,.961]:box((-.05+s*.486,h,.384),(.137,.041,.084),copper)
hearth(-.05,.562,.463,.269,.226,.397,.115,sand,live=True)
for i in range(3):
    box((-.05,1.103+.064*i,-.04),(1.12-i*.205,.092,.879-i*.083),[slate,brick,slate][i],.029)
stack(-.05,1.216,-.203,.161,.204)
# Baker's peel, blade below the shaft, resting in a side hook.
box((.53,.701,.16),(.195,.071,.109),iron)
rod((.609,.251,.204),(.554,1.279,.046),.026,wood,.025,10)
rod((.609,.281,.202),(.601,.413,.182),.04,iron)
loft([[(.571-d*.42,y,z-d),(.571+d*.42,y,z+d),(.627+d*.42,y,z+d),(.627-d*.42,y,z-d)] for y,z,d in
      [(.022,.247,.113),(.073,.238,.157),(.236,.21,.147),(.312,.197,.042)]],steel)
save('stone_oven')

# Tempered iron anvil on a banded oak stump. Horn tapers below the face.
drum(-.073,.004,0,.319,.435,oak,.301,14)
for h in [.071,.339]:
    drum(-.073,h,0,.324-.039*h,.055,iron,n=14)
    drum(-.073,h+.036,0,.327-.039*h,.012,brass,n=14)
box((-.085,.461,0),(.541,.093,.379),iron,.035)
loft([[V((-.084+x,y,z)) for x,z in octagon(w,d,.031)] for y,w,d in
      [(.497,.468,.304),(.562,.287,.221),(.657,.229,.192),(.731,.415,.254)]],iron)
box((-.129,.766,0),(.625,.117,.249),iron,.022)
box((-.129,.833,0),(.626,.047,.253),steel,.013)
# Low flattened horn forged into the face, with a continuous underside.
loft([[(x,y+h*sin(t),w*cos(t)) for t in np.arange(12)*tau/12]
      for x,y,h,w in [(.15,.783,.065,.107),(.209,.792,.057,.097),(.338,.815,.03,.052),(.476,.832,.009,.012)]],steel)
box((-.353,.855,0),(.053,.006,.05),dark,.004)
for x in [-.289,.111]:box((x,.428,.161),(.049,.129,.079),copper)
for i in range(13):
    x=rnd(-.291,.104); z=rnd(-.09,.09)
    rod((x,.856,z),(x+.035,.856,z+.018),.0025,iron,.0005,4)
save('anvil')

def bronze_axe():
    # Reuse the inventory axe, including the wrapped grip and bevel normals.
    import json
    b=(Path(__file__).resolve().parents[1]/'assets/models/items/axe_bronze.glb').read_bytes()
    n=int.from_bytes(b[12:16],'little')
    g=json.loads(b[20:20+n])
    def data(idx):
        a=g['accessors'][idx]
        v=g['bufferViews'][a['bufferView']]
        dtype={5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']]
        return np.frombuffer(b,dtype,count=a['count']*(3 if a['type']=='VEC3' else 1),
                             offset=28+n+v.get('byteOffset',0)+a.get('byteOffset',0))
    turn=V([[.5,-sqrt(.75),0],[-sqrt(.75),-.5,0],[0,0,-1]])
    paint=dict(bronze_c=copper,wood_b=wood,leather_dark=root,iron_c=steel,
               bronze_dark=tint(copper,.53),iron=iron,bronze_b=brass)
    for prim in g['meshes'][0]['primitives']:
        c=paint[g['materials'][prim['material']]['name']]
        pts=data(prim['attributes']['POSITION']).reshape(-1,3)@turn+(.361,.992,0)
        norm=data(prim['attributes']['NORMAL']).reshape(-1,3)@turn
        for i in data(prim['indices']).reshape(-1,3)[:,::-1].ravel():
            rows.append((*pts[i],*norm[i],*c[:3],1.,c[3],0.))

rng.seed(93)
drum(0,.001,0,.313,.565,bark,.265,17)
for j in range(23):
    a=j*tau/23
    radial=V([cos(a),0,sin(a)])
    tangent=np.cross(Y,radial)
    flare=rnd(.308,.392)
    rings=[]
    for y,r,w in [(.004,flare,.046),(.153,.322,.043),(.39,.304,.041),(.544,.292,.039),(rnd(.55,.578),.279,.031)]:
        rings.append([radial*(r+d)+tangent*(t+.014*sin(11*y+j))+y*Y
                      for d,t in [(-.081,-w),(-.006,-w),(.011,w*.33),(-.013,w),(-.081,w)]])
    loft(rings,tint(bark,rnd(.54,1.54)))
drum(0,.55,0,.274,.03,wood,.267,23)
for j in range(11):
    a=rnd(0,tau)
    p=V([.266*cos(a),.581,.266*sin(a)])
    q=p*rnd(.34,.81);q[1]=.581
    rod(p,q,.006,root,.001,4)
    rod((p+q)*.5,q+Z*.035,.004,bark,.001,4)
for j in range(18):
    p=V([rnd(-.155,.115),.581,rnd(-.173,.152)])
    rod(p,p+X*rnd(.028,.099)+Z*rnd(-.045,.034),.004,oak,.0005,4)
bronze_axe()
save("chopping_block")
resume_v2(14661)

# A layered char bed, angular stones, split logs with glowing cracks.
drum(0,.002,0,.495,.041,dirt,n=16)
for j in range(13):
    a=tau*j/13
    chunk((.433*cos(a),.096,.433*sin(a)),(.158,rnd(.092,.139),.158),tint(rock,rnd(.65,1.25)))
for j in range(43):
    a=j*2.4;r=.314*sqrt(j/43)
    chunk((r*cos(a),.065,r*sin(a)),(.083,.053,.078),rng.choice([dark,coal,fire,slate,coal]))
for j in range(5):
    a=tau*j/5
    axis=V([cos(a),0,sin(a)])
    p=axis*.306+Y*.106
    q=-axis*.065+Y*(.217+.021*(j%2))
    rod(p,q,.067,bark,.061,8)
    rod(p,p+unit(p-q)*.007,.052,wood,n=8)
    rod(p*.73+q*.27+Y*.063,q+Y*.044,.008,coal,.003,5)
save("campfire")

# Overlapping irregular ore fragments. No box beneath them.
for level,(nx,nz) in enumerate([(5,4),(4,3),(4,3),(3,2),(2,2)]):
    for i in range(nx):
        for j in range(nz):
            x=(i-(nx-1)/2)*.129+rnd(-.021,.021)
            z=(j-(nz-1)/2)*.099+rnd(-.014,.014)
            y=.074+.098*level+rnd(-.01,.012)
            c=rng.choice([slate,rock,iron,slate])
            chunk((x,y,z),(.109,.092,.089),tint(c,rnd(.69,1.28)))
            if rng.random()<.56:
                chunk((x+.024,y+.057,z+.023),(.076,.044,.05),rng.choice([copper,brass,steel]))
save("crate_ore_fill")

# Hammered copper cistern with a rear supply pipe, folded rim and three feet.
for j in range(3):
    a=tau*j/3
    v=V([sin(a),0,cos(a)])
    beam(v*.308,v*.219+Y*.227,.122,.109,iron,.024)
    rod(v*.308,v*.308+.044*Y,.083,copper,.067,8)
drum(0,.119,0,.264,.071,iron,.298,12)
def lip(r,y):
    return [((r+.005*sin(5*t))*sin(t),y+.006*sin(3*t),(r+.005*sin(5*t))*cos(t))
            for t in np.arange(32)*tau/32]
loft([lip(r,h) for r,h in [(.213,.155),(.316,.205),(.385,.296),(.409,.406),(.436,.43),(.43,.456)]],copper,False)
for j in range(32):
    a,b=lip(.43,.456),lip(.398,.449)
    face([a[j-1],a[j],b[j],b[j-1]],brass,V([0,-1,0]))
loft([lip(.398,.449),lip(.379,.392),lip(.359,.301)],tint(copper,.7),False)
for r,y in [(.428,.456),(.396,.315),(.314,.202)]:
    path=lip(r,y)
    tube(path+[path[0]],.012,brass)
drum(0,.317,0,.378,.038,water,n=32)
for i in range(12):
    a=tau*i/12
    v=V([sin(a),0,cos(a)])
    rod(v*.388+Y*.36,v*.408+Y*.36,.016,brass,.012,7)
box((0,.082,-.407),(.279,.153,.202),slate,.039)
tube([(0,.118,-.412),(0,.656,-.412),(0,.74,-.39),(0,.805,-.323),
      (0,.817,-.229),(0,.817,-.081),(0,.781,0),(0,.716,0)],.053,copper,12)
for y in [.146,.397,.62]:drum(0,y,-.412,.073,.058,iron,n=10)
rod((0,.815,-.238),(0,.815,-.181),.069,brass,n=10)
drum(0,.692,0,.078,.058,brass,.064,10)
drum(0,.688,0,.051,.01,dark)
oval((0,.669,0),(.015,.025,.015),(.072,.32,.39,9))
save("copper_drip_basin")
resume_v2(27131)

for i in range(14):
    a=i*tau/14
    wedge((0,0,0),a+.006,a+tau/14-.006,.184,.216,.438,tint(oak,rnd(.7,1.44)),False,-.084)
drum(0,.003,0,.215,.025,root)
drum(0,.336,0,.232,.014,water)
for y in [.051,.354]:
    for j in range(14):
        a=j*tau/14
        wedge((0,y,0),a,a+tau/14,.21+y*.084,.228+y*.084,.046,iron)
        wedge((0,y+.034,0),a,a+tau/14,.223+y*.084,.23+y*.084,.01,brass)
for side in (-1,1):
    rod((side*.215,.374,0),(side*.276,.374,0),.039,brass)
tube([(.266*cos(i*pi/18),.374+.312*sin(i*pi/18),0) for i in range(19)],.014,steel)
rod((-.109,.674,0),(.109,.674,0),.028,wood)
save("drip_bucket")

def crystal(x,y,z,r,h,c):
    loft([[V([x+cos(a*tau/6)*r*k,y+u*h,z+sin(a*tau/6)*r*k]) for a in range(6)]
          for u,k in [(0,.63),(.23,1),(.69,.93),(1,.026)]],c)
box((0,.375,-.129),(.254,.705,.097),slate,.052)
box((0,.363,-.068),(.18,.59,.053),iron,.036)
for y in [.172,.607]:box((0,y,-.046),(.256,.051,.043),brass)
beam((0,.149,-.063),(0,.322,.079),.081,.071,copper)
drum(0,.307,.069,.075,.117,iron,.151,8)
drum(0,.392,.069,.157,.042,brass,n=8)
crystal(0,.414,.069,.109,.359,blue)
save('crystal_sconce')

drum(0,.004,0,.183,.117,slate,.135,8)
drum(0,.11,0,.084,.773,oak,.061,8)
for y in [.107,.246,.778]:
    drum(0,y,0,.088,.061,iron,n=8)
    drum(0,y+.042,0,.091,.014,brass,n=8)
drum(0,.82,0,.072,.128,iron,.16,10)
drum(0,.923,0,.171,.035,brass,n=10)
oval((0,1.048,0),(.128,.134,.128),tint(blue,.78),12,8)
for j in range(4):
    a=tau*j/4+.7854
    rod((.142*cos(a),.936,.142*sin(a)),(.11*cos(a),1.161,.11*sin(a)),.012,copper)
drum(0,1.151,0,.148,.081,iron,.049,10)
drum(0,1.212,0,.052,.045,brass,.028,8)
save('glow_lamp')

rod((0,.003,0),(0,1.029,0),.036,wood,.048,8)
for h in [.053,.776,.936]:
    drum(0,h,0,.054,.086,iron,n=8)
drum(0,.996,0,.065,.085,brass,.103,8)
crystal(0,1.049,0,.082,.298,fire)
for j in range(2):
    for i in range(11):
        def corner(k,v):
            t=k/11
            return (.025+t*(.208-.036*j),.915-.111*j-.084*t+.089*v-.025*sin(t*4)-.043*(k==11 and v==.5),.016+.025*sin(7*t+j))
        for v in [0,.5]:
            face([corner(i,v),corner(i+1,v),corner(i+1,v+.5),corner(i,v+.5)],ribbon,V([0,.9,-1]))
drum(0,.899,0,.059,.048,hide,n=8)
drum(0,.785,0,.06,.046,hide,n=8)
save("glow_marker")

# Bedding sits in the original oak frame. Quilt edges droop over both rails.
oval((0,.391,0),(.889,.111,.432),tint(linen,.71),26,12,.36,.026)
oval((-.592,.535,-.024),(.245,.108,.357),tint(linen,.77),28,14,.69,.053,.13)
def cover(u,v):
    x=-.329+u*1.169+.022*sin(11*v)+.011*sin(23*v+u)
    z=(v-.5)*.94
    y=.54+.014*sin(14*u+2*v)+.012*sin(31*u-v*6)+.009*cos(15*v+u*13)
    y-=.167*(abs(z)/.47)**16
    z-=.016*(abs(z)/.47)**18*(1 if z>0 else -1)
    return (x,y,z)
edges=[0,.041,.056,.083,.095]+[.125+i*.037 for i in range(21)]+[.89,.902,.935,.95,1.]
for i,(a,b) in enumerate(zip(edges,edges[1:])):
    for j in range(24):
        v,w=j/24,(j+1)/24
        face([cover(a,v),cover(b,v),cover(b,w),cover(a,w)],linen if i in (1,3,26,28) else teal,V([.2,.22,0]))
for u in [0,1]:
    tube([cover(u,j/24) for j in range(25)],.014,teal)
for v in [0,1]:
    tube([cover(u,v) for u in edges],.012,teal)
save('bed')

# Softly mounded soil, with grit and a few pale roots.
def soil(i,j):
    x=(i-9)*.061
    z=(j-9)*.061
    h=.166+.009*sin(x*16+z*7)+.006*cos(z*19-4*x)+.01*cos(x*26+z*12)
    return (x,h+rnd(-.006,.006),z)
field=[[soil(i,j) for j in range(19)] for i in range(19)]
for i in range(18):
    for j in range(18):
        face([field[i][j],field[i+1][j],field[i+1][j+1],field[i][j+1]],tint(dirt,rnd(.86,1.09)),V([0,-1,0]))
for i in range(22):
    p=field[rng.randrange(1,18)][rng.randrange(1,18)]
    chunk(p,(.024,.009,.018),tint(rng.choice([dirt,rock,root]),rnd(.6,.92)))
for edge in [field[0],field[-1],[r[0] for r in field],[r[-1] for r in field]]:
    for a,b in zip(edge,edge[1:]):
        face([a,b,(b[0],.016,b[2]),(a[0],.016,a[2])],dirt,V([0,0,0]))
box((0,.018,0),(1.094,.032,1.094),dirt)
save('farm_plot')

# Two thin pear-shaped leaves share a hinge. Pleats open only at the pump end.
outline=[(-.289,.047),(-.107,.164),(.042,.219),(.149,.207),(.219,.159),(.26,.087),(.269,0)]
outline+= [(x,-z) for x,z in outline[-2::-1]]
def leaf(t,pad=0,scale=1.):
    return [(x,.187+pad+t*(.018+.49*(x+.289)),z*scale) for x,z in outline]
for t in (0,1):
    loft([leaf(t,-.02,.96),leaf(t,-.014),leaf(t,.014),leaf(t,.02,.96)],oak)
    y=.187+.261*t
    beam((.157,y-.029*t,0),(.452,y+.102*t,0),.043,.061,wood)
    for x,z in outline[1:-1:2]:
        h=.187+t*(.018+.49*(x+.289))
        rod((x,h,z*.854),(x,h+.024,z*.854),.01,brass,n=6)
    rod((.412,y+.084*t,-.097),(.412,y+.084*t,.097),.027,root,n=9)
for j in range(4):
    loft([leaf(j/4,0,.83),leaf((j+.43)/4,0,1.01),leaf((j+.64)/4,0,1.),leaf((j+1)/4,0,.83)],tint(hide,.56+.085*j),False)
for x in [-.157,.157]:
    box((x,.082,0),(.065,.164,.224 if x<0 else .31),oak)
    box((x,.023,0),(.092,.046,.27 if x<0 else .358),iron)
rod((-.238,.204,-.099),(-.238,.204,.099),.033,iron)
rod((-.252,.201,0),(-.332,.201,0),.049,iron,.032)
rod((-.318,.201,0),(-.514,.201,0),.033,copper,.013)
rod((-.314,.201,0),(-.347,.201,0),.042,brass,.036)
rod((-.502,.201,0),(-.519,.201,0),.018,brass)
rod((-.518,.201,0),(-.52,.201,0),.011,dark)
save('bellows')

# Dry wheel, broad oak trestle and an offset crank.
for x in [-.259,.173]:
    box((x,.053,0),(.138,.106,.538),root)
    for s in [-1,1]:
        beam((x,.06,.18*s),(x,.567,0),.093,.105,oak)
    box((x,.536,0),(.146,.141,.148),iron)
    rod((x-.079,.529,0),(x+.079,.529,0),.061,brass)
for z in [-.171,.171]:box((-.046,.101,z),(.479,.074,.088),oak)
rod((-.138,.529,0),(.048,.529,0),.288,rock,n=32,bevel=.024)
for x in [-.145,.042]:
    rod((x,.529,0),(x+.017,.529,0),.133,slate,n=24)
    rod((x-.012,.529,0),(x+.032,.529,0),.079,copper)
rod((-.366,.529,0),(.301,.529,0),.032,steel)
beam((.288,.53,0),(.288,.388,.062),.048,.044,iron)
rod((.265,.385,.062),(.429,.385,.062),.032,wood,.041)
save('grindstone')

# Practice target with a sack head, padded shoulders and a sewn bullseye.
for s in [-1,1]:
    beam((-.294,.054,s*.268),(.294,.054,-s*.268),.107,.107,root)
    beam((s*.221,.066,.196),(0,.396,0),.079,.086,oak)
drum(0,.072,0,.078,1.271,wood,n=10)
for h in [.113,.536,1.222]:drum(0,h,0,.093,.064,iron,n=10)
rod((-.523,1.096,0),(.523,1.096,0),.056,oak)
oval((0,.912,0),(.247,.341,.189),hide,16,10,.73,.045)
for s in [-1,1]:
    rod((.179*s,1.097,0),(.41*s,1.097,0),.118,straw,.076,10)
    for i in range(3):
        x=s*(.303+i*.036)
        rod((x,1.097,0),(x+.024*s,1.097,0),.102-i*.006,root)
    oval((s*.219,1.136,0),(.139,.112,.155),root,10,6,.76)
for h in [.677,.748]:
    drum(0,h,0,.219 if h<.7 else .243,.053,root,n=14)
for i,(r,c) in enumerate([(.211,root),(.185,linen),(.143,red),(.098,linen),(.052,red)]):
    rod((0,.983,.118+.018*i),(0,.983,.194+.013*i),r,c,n=18)
oval((0,1.411,0),(.167,.194,.144),straw,18,10,.76,.041)
drum(0,1.235,0,.12,.065,root)
for j in range(5):
    x=-.079+j*.038
    beam((x,1.37,.144),(x+.022,1.4,.145),.009,.014,root,.002)
for s in [-1,1]:
    for d in [-1,1]:
        beam((s*.061-.023,1.453-.022*d,.126),(s*.061+.023,1.453+.022*d,.136),.014,.019,dark,.004)
drum(0,1.543,0,.122,.026,root)
for j in range(7):
    rod((0,1.54,0),(rnd(-.079,.079),rnd(1.603,1.645),rnd(-.039,.04)),.016,straw,.006,5)
save('training_dummy')

# Taut hide and angled trestle with eyelets, leather ties and a scraped centre.
for s in [-1,1]:
    for d in [-1,1]:
        rod((s*.688,.015,d*.407),(s*.688,1.568,0),.048,oak,.042,9)
    for j in range(5):drum(s*.688,1.385+j*.025,0,.086,.022,straw,n=9)
for y in [.185,1.47]:
    rod((-.788,y,.397-.254*y),(.788,y,.397-.254*y),.053,root)
def skin(x,y):
    xx=x*(.45+.043*cos(7*y)-.092*cos(3*y)+.029*sin(14*y+3*x))
    yy=.817+y*(.501+.052*cos(6*x)-.041*cos(3*x)+.017*sin(13*x))
    return V((xx,yy,.397-.254*yy+.067*(1-x*x)*(1-y*y)+.015*sin(11*x+2*y)))
for i in range(16):
    for j in range(16):
        x,y=i/8-1,j/8-1
        c=tint(hide,.69+.82*(1-x*x)*(1-y*y))
        face([skin(x,y),skin(x+.125,y),skin(x+.125,y+.125),skin(x,y+.125)],c,V([0,.8,-1]))
for side in [-1,1]:
    for swap in [False,True]:
        path=[skin(i/8-1,side) if swap else skin(side,i/8-1) for i in range(17)]
        tube(path,.012,root,5)
        for i in range(1,17,3):
            a=path[i]
            b=V([a[0],.185 if side<0 else 1.47,0]) if swap else V([side*.688,a[1],0])
            b[2]=.397-.254*b[1]
            rod(a,b,.011,straw,n=6)
            rod(path[max(0,i-1)],b,.008,wood,n=6)
            rod(a-Z*.01,a+Z*.016,.021,copper,n=8)
save('tanning_rack')
