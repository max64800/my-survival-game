"""Blender background build. Set FORGE_DIR to an empty scratch directory,
then run bake_workshop.gd with BAKE_EQUIPMENT=1. Coordinates in metres, Y up.
"""
import bmesh
import os
import sys
from array import array
from pathlib import Path
from math import pi, tau, sin, cos
from mathutils import Vector as V

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit
kit.reset()
out = Path(os.environ["FORGE_DIR"])
out.mkdir(exist_ok=True, parents=True)
iron = (.029,.026,.028,1)
oak = (.176,.063,.024,2)
gilt = (.61,.32,.097,1)
palettes = {
    'copper': ((.458,.099,.044,1), (.95,.42,.214,1), (.094,.029,.019,3)),
    'bronze': ((.375,.202,.053,1), (.883,.608,.243,1), (.012,.087,.071,3)),
    'silver': ((.234,.281,.329,1), (.807,.866,.904,1), (.025,.039,.063,3))
}


def solid(rings,c,e=0):
    bm=bmesh.new()
    vs=[[bm.verts.new(p) for p in ring] for ring in rings]
    bm.faces.new(vs[0])
    bm.faces.new(vs[-1])
    for a,b in zip(vs,vs[1:]):
        for i in range(len(a)):
            bm.faces.new([a[i-1],a[i],b[i],b[i-1]])
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if e:
        bmesh.ops.bevel(bm,geom=list(bm.edges),offset=e,segments=1,affect='EDGES',clamp_overlap=True)
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.normal_update()
    for f in bm.faces:
        for v in reversed(list(f.verts)):
            rows.extend((*v.co,*f.normal,*c[:3],1,c[3],0))
    bm.free()


def rod(a,b,r,c,end=None,n=10):
    d=(V(b)-V(a)).normalized()
    u=d.orthogonal().normalized()
    v=d.cross(u)
    ring=[u*cos(tau*i/n)+v*sin(tau*i/n) for i in range(n)]
    solid([[V(p)+q*w for q in ring] for p,w in [(a,r),(b,end or r)]],c)


def slab(poly,h,c,e=.002,z=0,angle=0):
    solid([[(x*cos(angle)-w*sin(angle),y,w*cos(angle)+x*sin(angle)) for x,y in poly]
           for w in [z-h,z+h]],c,e)


def bar(a,b,w,h,c,z=0):
    p=V(a)
    q=V(b)
    d=(q-p).normalized()
    s=V((-d.y,d.x))*w
    slab([p-s,q-s,q+s,p+s],h,c,min(.003,h*.36,w*.36),z)


def crest(x,y,z,r,sides=(-1,1)):
    for side in sides:
        for width,depth,c in [(1,0,iron),(.83,.004,rim),(.59,.007,wrap)]:
            a=r*width
            slab([(x-a,y),(x,y+a*1.34),(x+a,y),(x,y-a*1.34)],.003,c,.001,side*(z+depth))
        if t==2:
            rod((x,y,side*(z+.009)),(x,y,side*(z+.019)),r*.37,gilt,.001,4)


def haft(y,r,x=0,long=False):
    def band(a,b,s,c,end=1):
        rod((x,a,0),(x,b,0),s*r,c,end*s*r)
    band(.01,y,1,oak,.87)
    band(0,.042,1.58,metal,.76)
    band(.01,.018,1.53,rim)
    end=min(y*.73,.32 if long else .193)
    for a,b in [(.04,end)]+([(.54,.72)] if long else []):
        band(a,b,1.1,iron)
        for i in range(8):
            l=(b-a)/8
            band(a+i*l,a+(i+.96)*l,1.27,wrap, .91)
        band(b,b+.013,1.35,rim)
    band(y-.142,y-.04,1.24,wrap,1.16)
    band(y-.063,y,1.53,metal)
    for i in range(1+t):
        band(y-.144+i*.024,y-.134+i*.024,1.34,rim)
    if t:
        band(y-.161,y-.145,1.51,iron)
        band(.027,.039,1.47,wrap)


def ground(rings,paints):
    """Colour whole facets by section, keeping both sides of the grind continuous."""
    first=len(rows)
    sections={tuple(V(p)):i for i,ring in enumerate(rings) for p in ring}
    solid(rings,metal)
    for j in range(first,len(rows),36):
        strip=min(sections[tuple(rows[k:k+3])] for k in (j,j+12,j+24))
        c=paints[min(strip,len(paints)-1)]
        if t<0:
            c=stain(c,.74+.31*abs(sin(j)))
        for k in (j,j+12,j+24):
            rows[k+6:k+9]=array('f',c[:3])


def eye(x,y,r):
    # Peened wedge and a compact socket. No oversized crest on the cheek.
    rod((x,y-.039,0),(x,y+.036,0),r,stain(metal,.69),r*.94,10)
    rod((x,y+.035,0),(x,y+.041,0),r*.94,metal,r*.83,10)
    rod((x,y+.04,0),(x,y+.045,0),r*.68,oak,r*.6,9)
    if t<0:
        for i in range(4):
            h=y-.062+i*.008
            rod((x,h,0),(x,h+.0076,0),r*.94,wrap,r*.9)
    elif t>0:
        for side in [-1,1]:
            for j in range(t):
                h=y-.009+j*.014
                for sign in [-1,1]:
                    bar((x+sign*.014,h+.009),(x,h-.003),.002,.002,
                        gilt if t==2 else rim,side*r*.94)


def pickaxe():
    y=.584
    haft(y+.025,.018)
    for s in [-1,1]:
        # One long piercing tine and a shorter dressed chisel. The last
        # section collapses both axes on the point and only Z on the chisel.
        chisel=s<0 and t!=2
        length=(.186 if chisel else .23)+.006*t
        turn=.102+.015*t
        rings=[]
        for i,(u,h,d) in enumerate([(0,.029,.024),(.22,.026,.019),(.46,.021,.014),
                                    (.67,.015,.01),(.83,.01,.007),(.94,.005,.0032),(1,.00042,.00031)]):
            if chisel:
                h+=.021*u**4
            cy=y+.012*u-turn*u*u*(.75 if chisel else 1)
            if t<0 and i in (1,3,4):
                cy+=.004*(-1 if i==3 else 1)
            rings.append([(s*(length*u+a*h*u*.45),cy+a*h,b*d) for a,b in
                          [(1,.53),(.57,1),(-.57,1),(-1,.53),(-1,-.53),(-.57,-1),(.57,-1),(1,-.53)]])
        ground(rings,[stain(metal,.62),metal,metal,stain(metal,1.15),rim,rim])
        if t>0:
            # A narrow ridge follows the actual spine.
            for a,b in zip(rings[:3],rings[1:4]):
                rod(a[0],b[0],.0026,gilt if t==2 else rim,.002,6)
    eye(0,y,.032)


def axe(big=False):
    x=0 if big else -.049
    y=1.056 if big else .507
    k=1.26 if big else 1
    haft(y+.02,.022 if big else .018,x,big)
    for s in [1,-1]:
        if s<0 and not big:
            # The poll is a compact striking face.
            rod((x,y,0),(x-.061,y,0),.028,stain(metal,.72),.022,8)
            rod((x-.06,y,0),(x-.073,y,0),.024,metal,.023,8)
            continue
        # Stations from heel to toe. Each strip follows the curved cutting
        # line, with a convex grind that ends at 0.54 mm across the edge.
        outline=[(.082,-.121),(.119,-.098),(.144,-.065),(.155,-.022),
                 (.154,.019),(.145,.051),(.133,.077)]
        if t==1:
            outline=[(.062,-.139),(.112,-.111),(.149,-.071),(.163,-.026),
                     (.162,.024),(.15,.058),(.131,.088)]
        if t==2:
            outline=[(.063,-.157),(.121,-.119),(.154,-.075),(.166,-.021),
                     (.163,.031),(.146,.074),(.118,.109)]
        if t<0:
            outline=[(.089,-.091),(.115,-.073),(.137,-.047),(.14,-.016),
                     (.148,.017),(.134,.045),(.123,.066)]
        width=(.78 if t<=0 else .93) if s<0 else 1.
        rings=[]
        for u,d in [(0,.022),(.37,.016),(.67,.012),(.843,.008),(.94,.0037),(1,.00027)]:
            profile=[]
            for i,(a,h) in enumerate(outline):
                v=i/6
                # Undercut the beard behind the edge without scalloping the blade.
                reach=a*u+.041*sin(pi*u)*(1-v)**4
                height=(v-.5)*.053*(1-u)+u*h+sin(pi*u)*(.035*(1-v)**3-.014*v**3)
                profile.append((x+s*k*reach*width,y+height*k,d*(1-.19*abs(2*v-1))))
            rings.append(profile+[(px,py,-pz) for px,py,pz in reversed(profile)])
        ground(rings,[stain(metal,.68),metal,stain(metal,.89),stain(rim,.72),rim])
        if t>0:
            for i in [0,6]:
                for a,b in zip(rings[:2],rings[1:3]):
                    rod(a[i],b[i],.0025,gilt if t==2 else rim,.002,6)
    eye(x,y,.035 if big else .032)


def spear():
    base=1.18
    length=.384+t*.047
    haft(base,.021,0,True)
    w=.058+t*.012
    def face(p,d,c):
        slab([(x*w,base+y*length) for x,y in p],d,c,.002)
    for s in [1,-1]:
        contour=[(.48,0),(1,.34),(.69,.62),(0,1)]
        if t:
            contour=[(.45,0),(1.16,.25),(.85,.26),(.91,.43),(0,1)]
        if t==2:
            contour=[(.54,0),(1.15,.16),(.78,.19),(1,.32),(.71,.35),(.81,.66),(0,1)]
        face([(s*a,b) for a,b in contour]+[(0,0)],.018,metal)
        face([(s*a,b) for a,b in contour]+[(s*a*.71,b) for a,b in reversed(contour[:-1])],.019,rim)
        g=.098
        if t:
            bar((0,base),(s*g,base+.065*t-.022),.022,.033,metal)
            if t:
                bar((s*g*.75,base+.05*t-.027),(s*g*1.09,base+.083*t),.014,.035,rim)
    face([(-.28,0),(0,.78),(.28,0)],.021,wrap if t else iron)
    if t==2:
        face([(-.11,.09),(0,.62),(.11,.09)],.023,gilt)
    crest(0,base,.033 if t else .021,.044)

def great_maul():
    """A broad crushing die opposite a hooked fluke, forged over a long socket."""
    y=1.18
    haft(y,.024,0,True)
    soot=(.025,.022,.021,1)
    dark=stain(metal,.38)
    # Octagonal section with broad flats and clipped, uneven corners.
    def ring(x,h,w,d,chip=0):
        points=[(1,.67),(.65,1),(-.68,1),(-1,.62),(-1,-.66),(-.63,-1),(.68,-1),(1,-.64)]
        return [(x+chip*.51*sin(i*17+x*140),y+h+w*p+chip*cos(31*x+i*9),
                 q*d+chip*.75*sin(47*x+6*i)) for i,(p,q) in enumerate(points)]

    def collar(h,r,l,c,q=1):
        rod((0,y+h,0),(0,y+h+l,0),r,c,r*q,8)

    if t<0:
        # Flaked basalt, two rawhide hoops and a split oak wedge.
        ground([ring(x,h,w,d,.009) for x,h,w,d in [
            (-.221,-.064,.021,.032),(-.156,-.013,.085,.068),(-.108,0,.105,.076),
            (.066,.003,.092,.084),(.155,-.002,.112,.086),(.204,0,.096,.068)]],
            [rim,dark,metal,stain(metal,.74),rim])
        for x in [-.086,.068]:
            for i in range(3):
                a=x+i*.014
                solid([ring(a,0,.116,.091),ring(a+.013,0,.113,.093)],stain(wrap,.54+.12*i))
        # A long wedge of dark stone follows the chipped ridge under the lashings.
        for side in [-1,1]:
            slab([(-.055,y+.066),(.001,y+.033),(.057,y+.051),(.017,y-.017),
                  (-.022,y-.061),(-.044,y+.011)],.01,stain(metal,.6),.004,side*.078)
        collar(-.19,.029,.115,oak,1.85)
        for i in range(5):
            collar(-.174+.016*i,.039+.003*i,.014,wrap)
        collar(.087,.034,.042,oak,.82)
        return

    collar(-.235,.028,.15,dark,1.7)
    collar(-.218,.036,.014,metal)
    collar(-.159,.043,.017,metal)
    collar(-.114,.055,.048,metal,1.4)
    for i in [-1,1]:
        # Long pointed langets protect the shaft from glancing hits.
        slab([(i*.018,y-.278),(i*.017,y-.099),(i*.063,y-.083),
              (i*.035,y-.177)],.014,stain(metal,.69),.002)
    # Waist, reinforcing bands and the flared striking block.
    solid([ring(-.112,0,.078,.064),ring(-.062,0,.101,.078),
           ring(.071,0,.101,.078),ring(.16,0,.069,.059)],dark,.004)
    for x in [-.088,.066]:
        solid([ring(x,0,.102,.082),ring(x+.022,0,.102,.082)],metal,.003)
    ground([ring(.126,0,.079,.069),ring(.151,0,.09,.075),
            ring(.178,0,.116,.093),ring(.204,0,.116,.093),
            ring(.219,0,.101,.081)], [metal,stain(metal,.76),metal,rim])
    solid([ring(.216,0,.098,.078),ring(.227,0,.093,.074)],soot)
    # Individually ground teeth, with a recessed cross channel between them.
    for a in [-1,1]:
        for b in [-1,1]:
            def tooth(x,w,d):
                return [(x,y+a*.044+dy*w,b*.035+dz*d) for dy,dz in
                        [(1,.75),(.7,1),(-.76,1),(-1,.65),(-1,-.7),(-.68,-1),(.7,-1),(1,-.65)]]
            ground([tooth(.222,.042,.033),tooth(.24,.04,.031),
                    tooth(.256+.009*t,.024-.009*t,.019-.007*t)], [stain(metal,.65),rim])
    # Copper has a single short beak. Bronze has a deep hook with a
    # stepped back. Silver splits into opposing, swept armour piercers.
    if t==0:
        ground([ring(-.094,0,.078,.063),ring(-.149,.003,.062,.052),
                ring(-.197,-.017,.046,.04),ring(-.244,-.073,.003,.002)],
               [metal,stain(metal,.69),rim])
    elif t==1:
        ground([ring(-.094,0,.077,.061),ring(-.154,.022,.068,.052),
                ring(-.218,.016,.049,.03),ring(-.268,-.032,.026,.015),
                ring(-.293,-.126,.001,.001)], [metal,dark,metal,rim])
        slab([(-.106,y+.04),(-.128,y+.129),(-.199,y+.055),(-.163,y+.042)],.018,metal,.004)
    else:
        solid([ring(-.091,0,.082,.065),ring(-.151,0,.094,.061)],metal,.004)
        for sign in [1,-1]:
            ground([ring(-.141,.045*sign,.046,.053),ring(-.194,.059*sign,.035,.035),
                    ring(-.245,.085*sign,.022,.018),ring(-.293,.144*sign,.001,.001)],
                   [dark,metal,rim])
        slab([(-.12,y-.04),(-.217,y),(-.12,y+.04)],.02,gilt,.003)
    # Ridged face plate, deep angular visor and a pointed chin.
    for side in [-1,1]:
        def plate(poly,z,h,c):
            slab([(x,y+dy) for x,dy in poly],h,c,.0015,side*z)
        plate([(-.066,.086),(0,.111),(.066,.086),(.056,-.052),
               (0,-.137),(-.056,-.052)],.082,.011,soot)
        for sign in [-1,1]:
            def half(poly,z,h,c):
                plate([(x*sign,dy) for x,dy in poly],z,h,c)
            half([(0,.087),(.064,.107),(.075,.063),(.014,.013),(0,.02)],.096,.008,metal)
            half([(.008,-.002),(.063,.033),(.05,-.048),(.021,-.101)],.095,.007,stain(metal,.78))
            half([(.013,.02),(.068,.066),(.058,.047),(.015,.012)],.105,.002,rim)
            if t>0:
                # Taper the visor horns in depth, too, even at grazing angles.
                def horn(x,h,z,r):
                    return [(sign*(x+r*u),y+h,side*(z+r*v)) for u,v in
                            [(-1,0),(-.45,-.64),(.62,-.65),(1,0),(.5,.8),(-.6,.8)]]
                ground([horn(.059,.05,.085,.024),horn(.076,.098,.085,.018),
                        horn(.094,.14,.083,.01),horn(.11,.151+.023*t,.072,.0005)],
                       [metal,stain(metal,.77),rim])
                half([(.013,-.025),(.044,-.011),(.021,-.053)],.102,.002,dark)
        plate([(0,.114),(.017,.038),(0,-.123),(-.017,.038)],.103,.009,gilt if t==2 else metal)
    collar(.081,.048,.038,metal,.86)
    if t==2:
        rod((0,y+.108,0),(0,y+.204,0),.036,rim,.001,5)


def mace():
    y=.558
    haft(y,.022)
    rod((0,y-.128,0),(0,y+.108,0),.052,metal,.06)
    for i in range(6+t):
        a=i*tau/(6+t)
        outline=[(.04,-.122),(.116,-.046),(.109,.052),(.043,.114)]
        if t==2:
            outline=[(.041,-.136),(.115,-.092),(.085,-.043),(.104,.071),(.127,.153),(.042,.078)]
        elif t:
            outline=[(.04,-.134),(.107,-.066),(.094,-.036),(.14,.058),(.087,.051),(.067,.128),(.045,.108)]
        slab([(x,y+b) for x,b in outline],.019,metal,.007,angle=a)
        slab([(.065,y-.087),(.079,y+.027),((.136 if t==1 else .10),y+.052)],.02,rim,angle=a)
    rod((0,y-.137,0),(0,y-.108,0),.064,rim)
    rod((0,y+.09,0),(0,y+.135,0),.063,wrap)
    rod((0,y+.114,0),(0,y+.167+.041*t,0),.055,rim,.007,8)


# Thin, tapered sections have different colours on the ground edge, land and fuller.
def stain(c,f):
    return tuple(min(.99,x*f) for x in c[:3])+(c[3],)


def stud(x,y,z,r,c):
    rod((x,y,z-.003),(x,y,z+r*.53),r,c,r*.57,8)


def sword():
    base=.209
    length=[.81,.905,.967,1.017][t+1]
    w=[.047,.044,.048,.042][t+1]
    # A lenticular grind on flint, a fuller with a pair of ridges on the forged blades.
    stations=[(0,1),(.064,1.02),(.12,.92),(.57,.78),(.815,.605),(.94,.293),(1,.004)]
    if t<0:
        stations=[(0,.79),(.08,1.1),(.14,.98),(.25,1),(.29,.84),(.31,.94),(.63,.78),(.73,.6),(.75,.67),(.91,.42),(1,.01)]
    elif t==1:
        stations=[(0,.93),(.056,1.13),(.084,.94),(.42,.91),(.79,.75),(.97,.2),(1,.004)]
    elif t==2:
        stations=[(0,1.24),(.075,1.08),(.117,.87),(.68,.72),(.86,.52),(.977,.148),(1,.003)]
    xs=[-1,-.69,-.31,-.19,.19,.31,.69,1]
    zs=[.00035,.008,.012,.007,.007,.012,.008,.00035]
    rings=[]
    for i,(u,b) in enumerate(stations):
        section=[]
        for s in [1,-1]:
            for j in (range(8) if s>0 else reversed(range(8))):
                x=xs[j]*w*b
                if t<0:
                    x+=.003*sin(i*13+j*1.8)*(1-u)
                section.append((x,base+u*length,s*zs[j]*(1-u**3*.995)))
        rings.append(section)
    begin=len(rows)
    solid(rings,metal)
    for j in range(begin,len(rows),36):
        x,y,z=[sum(rows[j+12*k+m] for k in range(3))/3 for m in range(3)]
        u=(y-base)/length
        c=stain(metal,.95+.14*sin(u*8))
        if abs(rows[j+3])>.32:
            c=rim if abs(x)>.42*w*(1-u**4) else stain(metal,.42)
        elif abs(x)<.19*w*(1-u**3):
            c=stain(metal,.39)
        if t<0:
            c=stain(c,.77+.34*abs(sin(j)))
        for k in range(3):
            rows[j+k*12+6:j+k*12+9]=array('f',c[:3])
    # Dark wrapped leather over an oval tang, with a peened pommel and ferrules.
    rod((0,.018,0),(0,base-.022,0),.016,iron,.016)
    for i in range(11):
        h=.037+i*.0136
        r=.0235-.003*sin(pi*i/10)
        rod((0,h,0),(0,h+.0134,0),r,stain(wrap,.54+.22*(i%2)),r*.92,12)
    for h in ([.029] if t<0 else [.029,.18]):
        rod((0,h,0),(0,h+.014,0),.028,metal,.027)
        rod((0,h+.002,0),(0,h+.005,0),.029,rim)
    rod((0,.002,0),(0,.029,0),.023,metal,.037,8)
    rod((0,.026,0),(0,.039,0),.037,stain(metal,.65),.022,8)
    rod((0,-.004,0),(0,.004,0),.012,rim)
    if t<0:
        # Carved hardwood guard with a recessed stone tang and a leather ferrule below it.
        profile=[(-.119,-.018),(-.113,.001),(-.057,.022),(0,.024),(.057,.022),
                 (.113,.001),(.119,-.018),(.076,-.009),(.042,-.012),(.027,-.022),
                 (-.027,-.022),(-.042,-.012),(-.076,-.009)]
        slab([(x,base+h) for x,h in profile],.026,stain(oak,.76),.004)
        rod((0,base-.035,0),(0,base-.012,0),.023,stain(oak,.46),.019,10)
        for i in range(3):
            y=base-.036+i*.007
            rod((0,y,0),(0,y+.0064,0),.026+i*.001,stain(wrap,.56),.026+i*.001,12)
        return
    for s in [-1,1]:
        # Forged quillons sweep into narrow, chamfered hooks.
        stations=[(0,0,.023),(.04,-.005,.017),(.091,.012*t-.015,.011),
                  (.129,.019*t-.017,.009),(.147,.043*t-.024,.014),(.158,.057*t-.025,.004)]
        sections=[]
        for x,h,r in stations:
            sections.append([(s*x,base+h+r*a,r*b*1.33) for a,b in
                             [(1,.6),(.58,1),(-.58,1),(-1,.58),(-1,-.58),(-.58,-1),(.58,-1),(1,-.6)]])
        solid(sections,stain(metal,.67))
        for i in range(4):
            x,h,r=stations[i]
            x2,h2,r2=stations[i+1]
            rod((s*x,base+h+r*.89,0),(s*x2,base+h2+r2*.89,0),.003,rim,.002,6)
        if t>0:
            slab([(0,base+.014),(s*.082,base+.018),(s*.112,base+.072*t),
                  (s*.064,base+.041),(0,base+.034)],.008,metal,.002)
    slab([(-.039,base),(-.026,base+.04),(0,base+.077),(.026,base+.04),(.039,base),(0,base-.022)],.022,metal,.004)
    crest(0,base+.019,.022,.019)
    if t>0:
        for side in [-1,1]:
            for i in range(3+t):
                y=base+.098+i*.029
                for s in [-1,1]:
                    bar((s*.005,y),(0,y+.011),.0014,.001,gilt if t==2 else rim,side*.0074)


def strapped_back(y):
    leather=(.108,.038,.016,3)
    # Grip at the leading rim. A broad cuff crosses the forearm at the boss.
    for s in [-1,1]:
        rod((-.126,y+s*.091,-.014),(-.126,y+s*.091,-.097),.015,iron)
        rod((-.126,y+s*.091,-.028),(-.126,y+s*.091,-.041),.024,metal)
        rod((-.126,y+s*.074,-.097),(-.126,y+s*.097,-.097),.021,rim)
    rod((-.126,y-.076,-.097),(-.126,y+.076,-.097),.018,leather)
    for i in range(10):
        h=y-.072+i*.0144
        rod((-.126,h,-.097),(-.126,h+.012,-.097),.0195,stain(leather,1.26))
    def cuff(x,w,r,c):
        rings=[]
        for i in range(21):
            a=pi*(-.24+1.48*i/20)
            rings.append([(x+dx,y+cos(a)*k,-.097-sin(a)*k)
                          for dx,k in [(-w,r),(w,r),(w,r+.009),(-w,r+.009)]])
        solid(rings,c,.001)
    cuff(.008,.048,.092,leather)
    for s in [-1,1]:
        cuff(.008+s*.042,.004,.100,stain(leather,1.7))
        h=y+s*.075
        slab([(-.044,h-.021),(.06,h-.021),(.06,h+.021),(-.044,h+.021)],.014,leather,.003,-.029)
        for x in [-.027,.043]:
            rod((x,h,-.038),(x,h,-.048),.007,rim)


def shield():
    y=.272
    # Planed boards with staggered grain. Clip each one against the actual outline.
    if t<=0:
        contour=[(.236*cos(tau*i/28),.236*sin(tau*i/28)) for i in range(28)]
    elif t==1:
        contour=[(-.182,.215),(.182,.215),(.229,.14),(.21,-.041),(.155,-.146),
                 (.071,-.216),(0,-.251),(-.071,-.216),(-.155,-.146),(-.21,-.041),(-.229,.14)]
    else:
        contour=[(0,.246),(.103,.205),(.197,.202),(.216,.114),(.187,-.051),(.103,-.174),
                 (0,-.267),(-.103,-.174),(-.187,-.051),(-.216,.114),(-.197,.202),(-.103,.205)]

    def clip(points,bound,s):
        result=[]
        for i,(x,h) in enumerate(points):
            a,b=points[i-1]
            if (a<bound)!=(x<bound):
                result.append((bound,b+(h-b)*(bound-a)/(x-a)))
            if (x-bound)*s>=0:
                result.append((x,h))
        return result

    slab([(x,y+h) for x,h in contour],.013,stain(oak,.18),.003)
    for i in range(9):
        pts=clip(clip(contour,(i-4.5)*.054+.0007,1),(i-3.5)*.054-.0007,-1)
        if len(pts)<3: continue
        board=stain(oak,.4+.14*sin(17*i))
        if t>0 and abs(i-4) in (1,2):
            board=stain(wrap,.33+.12*sin(i))
        slab([(x,y+h) for x,h in pts],.018,board,.0018)
    # Continuous folded rim with exposed nails driven through the outer band.
    for i,(x,h) in enumerate(contour):
        a,b=contour[i-1]
        def corner(px,py):
            return [(px*f,y+py*f,z) for f,z in [(1.01,-.023),(1.02,.019),(.994,.028),(.91,.028),(.89,.023),(.89,-.023)]]
        solid([corner(x,h),corner(a,b)],stain(metal,.55+.12*sin(i*3)))
        rod((x*.906,y+h*.906,.027),(a*.906,y+b*.906,.027),.0028,rim,n=6)
        if t>0 or i%2==0:
            stud(.956*x,y+.956*h,.028,.006,iron)
    for s in [-1,1]:
        span=.11 if s<0 and t>0 else .156
        bar((-span,y+.112*s),(span,y+.112*s),.014,.012,stain(oak,.44),-.028)
        if not os.getenv("STRAPPED"): rod((0,y+s*.1,-.017),(0,y+s*.1,-.087),.017,iron)
        if t<=0:
            bar((-.204,y+.105*s),(.204,y+.105*s),.014,.005,stain(metal,.43),.021)
            for x in [-.154,-.061,.061,.154]:
                stud(x,y+.105*s,.026,.006,rim)
        else:
            for k in [-1,1]:
                x,h=(.114,-.13) if k<0 else (.164,.158)
                bar((s*.026,y+.028*k),(s*x,y+h),.012,.005,stain(metal,.53),.022)
                stud(s*x*.88,y+h*.88,.027,.006,rim)
                if t==2:
                    bar((s*.053,y+.036*k),(s*.142,y+k*.084),.006,.004,stain(metal,.77),.022)
            if t==2:
                slab([(s*.015,y),(s*.113,y+.051),(s*.175,y),(s*.114,y+.018)],.004,metal,.001,.022)
    if os.getenv("STRAPPED"): strapped_back(y)
    else: rod((0,y-.112,-.084),(0,y+.112,-.084),.019,stain(wrap,.45))
    for z,h,r,c,q in [(.017,.013,.092,iron,.95),(.029,.009,.084,metal,.9),
                      (.037,.019,.065,stain(metal,.47),.9),(.056,.023,.059,metal,.61),(.079,.009,.036,rim,.41)]:
        rod((0,y,z),(0,y,z+h),r,c,r*q,16)
    for i in range(8):
        a=tau*i/8
        stud(.073*cos(a),y+.073*sin(a),.038,.005,iron)

def crossbow():
    walnut=stain(oak,.45)
    dark=stain(iron,.7)
    steel=stain(metal,.5)
    # Sculpted cheek rest, wrist, lock swell and grooved fore-end, Y forward.
    def section(y,w,b,z):
        return [(x*w,y,h) for x,h in [(-.8,b),(.8,b),(1,b+.009),(1,z-.006),(.8,z),(-.8,z),(-1,z-.006),(-1,b+.009)]]
    solid([section(*item) for item in [(0,.041,-.093,.024),(.041,.039,-.087,.023),
        (.13,.033,-.06,.018),(.183,.024,-.028,.008),(.251,.026,-.035,.029),
        (.295,.038,-.047,.035),(.39,.035,-.034,.036),(.584,.029,-.021,.036),(.692,.039,-.027,.035)]],walnut)
    solid([section(0,.044,-.096,.028),section(.014,.043,-.094,.026)],steel)
    for s in [-1,1]:
        bar((s*.018,.296),(s*.018,.69),.009,.006,steel,.038)
        rod((s*.036,.305,-.01),(s*.029,.566,-.004),.004,metal,n=7)
        # Recurved limbs taper to horn nocks. Joined loft avoids square elbows.
        path=[(0,.619,.028),(.089,.627,.024),(.154,.613,.021),(.237,.572,.017),
              (.301,.519,.013),(.347,.46,.009),(.38,.436,.006),(.395,.449,.004)]
        rings=[]
        for x,h,r in path:
            rings.append([(s*x,h+r*i*.57,.018+j*r) for i,j in [(-1,-.77),(-.71,-1),(.71,-1),(1,-.77),(1,.77),(.71,1),(-.71,1),(-1,.77)]])
        solid(rings,walnut if t<0 else steel)
        for i in range(len(path)-1):
            x,h,r=path[i]
            a,b,q=path[i+1]
            rod((s*x,h,.018+r),(s*a,b,.018+q),.0036,metal,.0028,7)
        for k in range(5):
            x=.066+k*.006
            rod((s*x,.624,.018),(s*(x+.0055),.624,.018),.028,stain(wrap,.59 if k%2 else .9),n=10)
        rod((s*.369,.441,.017),(s*.393,.441,.017),.011,metal,.014)
        rod((s*.381,.44,.017),(s*.381,.438,.053),.008,iron)
        # UV.y carries the bowstring travel (zero at the nocks) or 2 for bolt geometry.
        start=len(rows)
        rod((s*.381,.438,.053),(0,.294,.053),.0033,(.53,.424,.315,3),n=6)
        for k in range(start,len(rows),12):
            rows[k+11]=1 if abs(rows[k])<.01 else 0
        if t==2:
            # Laminated spring with a shorter inner leaf, bound to the main prod.
            for (ax,ay),(bx,by) in zip([(.04,.578),(.147,.587),(.237,.554)],[(.147,.587),(.237,.554),(.302,.519)]):
                bar((s*ax,ay),(s*bx,by),.006,.011,metal,.018)
            for i in range(3):
                x=.272+i*.006
                rod((s*x,.536-i*.004,.018),(s*(x+.006),.532-i*.004,.018),.021,gilt,n=8)
        if t>0:
            slab([(s*.026,.52),(s*.146,.61),(s*.1,.628),(s*.026,.601)],.008,steel,.003,.005)
            rod((s*.028,.535,.014),(s*.131,.615,.014),.004,rim)
            stud(s*.069,.584,.014,.009,metal)
        # Stirrup and bridle.
        rod((s*.022,.666,0),(s*.058,.774,-.013),.007,steel)
        rod((s*.058,.774,-.013),(s*.044,.791,-.013),.007,steel)
        rod((s*.044,.791,-.013),(0,.791,-.013),.007,steel)
    for i in range(9):
        h=.133+i*.008
        solid([section(h,.035,-.063+i*.003,.023),section(h+.0078,.034,-.060+i*.003,.022)],stain(wrap,.66+i%2*.18))
    for h in [.254,.332,.573,.661]:
        solid([section(h,.041,-.048 if h<.4 else -.031,.037),section(h+.011,.041,-.046 if h<.4 else -.031,.037)],metal)
    # Downward trigger bow, pivot pins, catch, quarrel and fletching.
    for side in [-1,1]:
        rod((side*.029,.303,0),(side*.045,.303,0),.011,metal,.008)
        rod((side*.018,.284,.029),(side*.018,.287,.067),.009,iron)
        for i in range(2):
            start=len(rows)
            slab([(side*.005,.302+i*.01),(side*.021,.321+i*.01),(side*.007,.396+i*.01)],.003,stain(wrap,.62),.001,.055+i*.003)
            for k in range(start+11,len(rows),12):
                rows[k]=2
    for a,b in zip([(.258,-.04),(.274,-.109),(.361,-.099)],[(.274,-.109),(.361,-.099),(.394,-.029)]):
        rod((0,*a),(0,*b),.005,steel)
    rod((0,.324,-.041),(0,.31,-.082),.009,iron,.005)
    start=len(rows)
    rod((0,.293,.054),(0,.742,.054),.008,stain(oak,1.32))
    rod((0,.717,.054),(0,.753,.054),.012,steel)
    rod((0,.738,.054),(0,.826,.054),.022,metal,.0006,4)
    for k in range(start+11,len(rows),12):
        rows[k]=2
    if t==2:
        for s in [-1,1]:
            rod((s*.024,.326,.045),(s*.024,.552,.045),.0026,gilt)


palettes['stone']=((.156,.143,.126,0),(.41,.38,.324,0),(.247,.153,.078,3))
for t,(tier,(metal,rim,wrap)) in enumerate(palettes.items()):
    if tier=='stone':
        t=-1
    for name,build in [('pickaxe',pickaxe),('axe',axe),('axe_2h',lambda:axe(True)),
                       ('sword',sword),('spear',spear),('mace',mace),
                       ('mace_2h',great_maul),('shield',shield),('crossbow',crossbow)]:
        if t<0 and name not in ['sword','crossbow','shield','axe','axe_2h','pickaxe','mace_2h']: continue
        if os.getenv("EDGE_ONLY") and name not in ("axe","axe_2h","pickaxe"): continue
        if os.getenv("GEAR_KIND") and name!=os.getenv("GEAR_KIND"): continue
        rows=array('f')
        build()
        if name=='shield' and os.getenv('STRAPPED'): name='braced'
        with (out/f'{name}_{tier}.bin').open('wb') as f:
            rows.tofile(f)
        print(name,tier,len(rows)//36)
