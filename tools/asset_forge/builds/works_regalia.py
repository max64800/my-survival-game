"""F1362. The Vigil and Works bosses, on the Pit Boss's carved skeleton.

Blender coordinates here are Z up and -Y forward. Weapons are made along local
+Y and the rig's hand slot is the origin. Called by kaykit_miners.py.
"""
import math
import bpy
import numpy as np
import skeleton_gear as G

# Breastplate, edging, cloth, apron, chest proportions, amount of skirt overhang.
OUTFITS = {
    "bell_ringer": ("brass_patina", "brass_capt", "robe_red", "robe_wine", (1.20, 1.06, 1.16), .10),
    "forge_foreman": ("iron_scale", "copper", "wool_ash", "leather_apron", (1.17, 1.04, 1.13), .075),
    "master_of_works": ("iron_midnight", "brass_capt", "robe_wine", "leather_oxblood", (1.26, 1.08, 1.19), .13),
    "gearmaster": ("brass_dark", "brass_capt", "robe_teal", "robe_teal", (1.07, 1.04, 1.06), .145),
    "smeltwarden": ("iron_slag", "copper", "leather_scorch", "leather_tan", (1.20, 1.05, 1.16), .09),
}
DYES = {
    "brass_patina": ("bronze_b", (.29, .245, .13)),
    "iron_scale": ("iron_b", (.24, .25, .26)),
    "iron_midnight": ("iron_b", (.135, .18, .235)),
    "iron_slag": ("iron_b", (.225, .17, .135)),
    "robe_teal": ("sack_b", (.055, .245, .235)),
    "robe_wine": ("sack_b", (.29, .048, .038)),
    "leather_oxblood": ("leather_dark", (.35, .087, .059)),
}
UP, FRONT, RIGHT = (0, 0, 1), (0, -1, 0), (1, 0, 0)


def configure(cfg, name, k):
    for tag, (source, rgb) in DYES.items():
        k.PAINT[tag] = (source, rgb, .96, 0.)
        k.TILE[tag] = .36
    cfg.update(works=name, outfit="captain", new_beard=True, new_body=True, rib_k=OUTFITS[name][4])
    # The new carved hands are already centered on the sockets. Retire the
    # old bell hammer's 39 degree correction for the pack's fingers.
    cfg.pop("grip", None)
    cfg.pop("apron", None)  # The shaped, weighted apron replaces the legacy overlay.


def tube(name, pts, radius, up, mat, n=8, **kwargs):
    import skeleton_body as body
    return body.path_tube(name, pts, [(radius, radius)] * len(pts), up, mat, n=n, **kwargs)


def apron(k, add, pts, out, weight, name, plate, trim, cloth, strap):
    """Tailored over the actual tattered skirt. The seams use the skirt weights."""
    import skeleton_body as body
    leather = k.paint_mat(OUTFITS[name][3])
    drop = OUTFITS[name][5] + .055
    # A split smith's apron, a long processional tabard, or two narrower tails.
    split = name in ("forge_foreman", "master_of_works", "smeltwarden")
    half = 3 if name == "gearmaster" else 4
    panels = [(-half, 0), (0, half)] if split else [(-half, half)]
    for lo, hi in panels:
        rows, normals = [], []
        for j in range(1, 9):
            row, no = [], []
            t = (j-1)/7
            for i in range(lo, hi+1):
                a = i / half
                d = out[j][i]
                p = pts[j][i] + d*(.021 + .007*math.cos(i*2.5) + .016*t)
                p[2] = pts[1][i][2]*(1-t) + (pts[-2][i][2] - drop*(1-.45*abs(a)))*t
                if split and i == 0:
                    p[0] += (-1 if hi == 0 else 1)*(.004+.028*t*t)
                    p[2] += .045*t**3
                if j == 8:
                    p[2] += .012*math.sin(7.3*i+.4)
                row.append(p)
                no.append(d)
            rows.append(row)
            normals.append(no)
        add(body.sheet("apron", rows, normals, .009, leather), weight)
        for edge in (0,-1):
            path = [row[edge]+n[edge]*.007 for row,n in zip(rows,normals)]
            add(tube("bound_edge", path, .006, RIGHT, strap, tile=.25), weight)
            for j in (0,2,5,7):
                add(body.dome("stud", path[j], normals[j][edge],
                    [(-.003,.008),(.006,.008),(.01,.003)], trim, n=7), weight)
        # Bright hem and small chevrons on the hanging front flap.
        for j in ([3,5,7] if name=="master_of_works" else [6,7]):
            path = [p+d*.008 for p,d in zip(rows[j],normals[j])]
            for i,p in enumerate(path):
                p[2] -= .02*math.sin(math.pi*i/(len(path)-1))
            add(tube("hem", path, .005 if j==7 else .008, UP, trim if j!=6 else plate, tile=.24), weight)
        # An overlapping iron scale with a beaten lip on each smith's thigh.
        if split:
            for a in range(2 if name=="master_of_works" else 1):
                mask = [[p+d*(.016+.013*q) for p,d in zip(rows[j],normals[j])]
                        for q,j in enumerate([a*2, a*2+1])]
                add(body.sheet("apron_scale",mask,normals[a*2:a*2+2],.009,plate),weight)
                lip = [p+d*.010 for p,d in zip(mask[1],normals[a*2+1])]
                add(tube("scale_roll",lip,.008,UP,trim,tile=.26),weight)


def crown(name, skull, at, ridge, trim, plate, iron):
    """Mount headgear to the dented helmet. Keep the jaw and teeth in view."""
    import skeleton_body as body
    before = set(bpy.data.objects)
    top = max(ridge, key=lambda p:p[2])
    c = np.array([0.,skull.C[1],top[2]])
    def band(p,r,wire,material,vertical=False):
        path = [p+np.array([math.cos(t)*r, 0 if vertical else math.sin(t)*r,
                            math.sin(t)*r if vertical else 0]) for t in np.arange(16)*math.pi/8]
        tube("boss_band",path,wire,FRONT if vertical else UP,material,closed=True,tile=.28)
    def button(p,d,r,material):
        G.lathe("cap", [(-.016,r*.8),(.003,r),(.013,r*.91),(.02,r*.58)],p,d,[material],
                n=8,up=UP,jit=.0007)
    # Brow descending to a point above the nose. Each boss has a distinct profile.
    for side in [-1,1]:
        arc = [at(side*a,.31,.013)+np.array([0.,0.,-.022+.025*math.sin(a*1.65)])
               for a in np.linspace(.03,1.45,9)]
        tube("brow",arc,.014,UP,trim,tile=.26)
        base = at(side*1.26,.48,.002)
        button(base,(side,0,0),.034,trim)
        cheek = [at(side*t,.33,.016)+np.array([0.,0.,-u]) for t,u in
                 [(1.23,0),(1.19,.057),(1.1,.111),(.95,.15)]]
        body.path_tube("cheek",cheek,[(.036,.015),(.039,.018),(.031,.017),(.012,.012)],
                       (side,0,0),plate,n=9,ex=3.2,jit=.001,tile=.32)
        if name in ("forge_foreman","master_of_works"):
            # Furnace stacks and swept blade fins, with brass sockets.
            root = at(side*1.5,.62,-.014)
            vec = np.array([.54*side,.22,.83]) if name=="master_of_works" else np.array([side*.37,.1,.924])
            height = .212 if name=="master_of_works" else (.16 if side<0 else .092)
            G.lathe("fin",[(0,.043),(.042,.052),(.066,.039),(height,.007 if name=="master_of_works" else .028)],
                    root,vec,[plate,trim],n=8,ex=3.2,up=FRONT,fmat=lambda i,k: int(i==1))
            if name=="forge_foreman":
                G.lathe("vent",[(height-.018,.036),(height,.037),(height+.008,.027)],
                        root,vec,[trim],n=9)
        if name=="bell_ringer":
            # The yoke splits into swept, notched temple guards.
            path = [base+np.array([side*x,y,z]) for x,y,z in
                    [(-.02,0,0),(.05,.01,.02),(.09,.022,.07),(.102,.038,.121),(.092,.055,.178)]]
            body.path_tube("yoke",path,[(.036,.045),(.047,.046),(.046,.034),(.032,.026),(.006,.004)],
                           FRONT,plate,n=9,ex=2.7,jit=.001,tile=.35)
            button(path[1],FRONT,.024,trim)
    if name=="bell_ringer":
        G.lathe("bell", [(-.068,.134),(-.05,.136),(-.04,.116),(.01,.093),(.052,.061),(.067,.03)],
                c,UP,[plate,trim],n=12,jit=.001,fmat=lambda i,k:int(i in (0,3)))
        band(c+np.array([0,0,.108]),.063,.016,trim,True)
        for t in np.arange(8)*math.pi/4:
            d = np.array([math.cos(t),math.sin(t),0])
            path = [c+d*r+np.array([0,0,z]) for r,z in [(.12,-.05),(.098,.007),(.065,.048)]]
            tube("flute",path,.007,d,trim)
    elif name=="gearmaster":
        # A toothed diadem and a second, smaller wheel over the eyes.
        G.lathe("spindle",[(-.055,.097),(.016,.114),(.042,.105),(.061,.065)],c,UP,[plate],n=12)
        band(c+np.array([0,0,.029]),.127,.022,trim)
        for i,t in enumerate(np.arange(12)*math.pi/6):
            d = np.array([math.cos(t),math.sin(t),0])
            G.lathe("tooth",[(.109,.033),(.149,.031),(.179,.023)],c+np.array([0,0,.029]),d,[trim],n=8,ex=4,up=UP)
        hub = at(0,.60,.02)
        band(hub,.044,.011,trim,True)
        button(hub,FRONT,.025,iron)
    elif name=="master_of_works":
        # A tall ridged comb runs over the crown from brow to nape.
        p = [v+np.array([0.,0.,.023]) for v in ridge]
        body.path_tube("comb",p,[(.028,.033+.094*math.sin(math.pi*j/(len(p)-1))) for j in range(len(p))],
                       RIGHT,trim,n=9,ex=2.8,jit=.001,tile=.32)
    if name in ("smeltwarden","forge_foreman","master_of_works"):
        # Curved, vented face plates. Keep the eye line open on the two smiths.
        mask = name=="smeltwarden"
        angles = np.linspace(-1.26,1.26,17)
        dirs = [np.array([math.sin(t),-math.cos(t),0]) for t in angles]
        rows=[]
        for j in range(5):
            rows.append([at(t,.32,.022 + .025*math.cos(t)) + np.array([0,0,
                         (-.008 if mask else -.081) - j*(.043 if mask else .024) + .02*abs(t)**2])
                         for t in angles])
        slots = [(1,i) for i in (3,4,5,6,9,10,11,12)] if mask else []
        body.sheet("visor",rows,[dirs]*5,.009,plate,skip=slots)
        for j in [0,4]:
            tube("visor_edge",rows[j],.009,UP,trim,tile=.23)
        for i in [4,6,8,10,12]:
            tube("grille",[rows[j][i]+dirs[i]*.009 for j in (2,3,4)],.006,RIGHT,iron)
    else:
        button(at(0,.31,.012), FRONT, .024, trim)
    return [o for o in bpy.data.objects if o not in before and o.type=='MESH']


def haft_details(k, kind):
    radius = {"forge_hammer":.055,"master_hammer":.06,"cog_staff":.034,"ladle":.022}[kind]
    grip = k.paint_mat("leather_apron")
    for i in range(5):
        G.lathe("wrap",[(-.017,radius*.93),(-.013,radius+.004),(.012,radius+.004),(.017,radius*.94)],
                (0,.332+i*.04,0),(0,1,0),[grip],n=11,jit=.0008)
    if kind in ("forge_hammer","master_hammer"):
        # Raised cheeks around the hammer eye. The seam remains visible between them.
        master = kind == "master_hammer"
        dist, h = (.156,1.15) if master else (.125,1.07)
        metal = k.paint_mat("brass_dark" if master else "copper")
        for side in (-1,1):
            for row in (-1,1):
                for x in [-1,1]:
                    loc = (x*(.068 if master else .05),h+row*.087,side*dist)
                    G.lathe("hammer_rivet",[(-.014,.018),(.008,.021),(.016,.013)],loc,(0,0,side),[metal],n=7)
                if side < 0: continue
                y = h+row*(.126 if master else .132)
                G.lathe("jaw",[(-.028,.08),(-.017,.092),(.009,.08),(.021,.046)],(0,y,0),(0,row,0),
                        [metal,k.paint_mat("iron_midnight")],n=8,ex=3.4,fmat=lambda i,j:int(i==2))
            if not master:
                G.lathe("hot_rim",[(-.009,.109),(.008,.12),(.019,.104)],(side*.178,h,0),(side,0,0),
                        [metal],n=8,ex=3.4,up=UP)
    if kind=="ladle":
        mat = k.paint_mat("copper")
        k.kit.ring(.172,.013,(0,1.41,0),mat,rot=(0,90,0),seg=16)
        k.kit.ring(.139,.012,(-.097,1.41,0),mat,rot=(0,90,0),seg=16)
        for t in np.arange(8)*math.pi/4:
            path=[(-.186*math.sin(a),1.41+.184*math.cos(a)*math.cos(t),.184*math.cos(a)*math.sin(t))
                  for a in np.linspace(0,1.46,9)]
            tube("ladle_flute",path,.011,(0,-math.sin(t),math.cos(t)),mat)
    for y in (.29,.544):
        G.lathe("ferrule",[(-.012,radius*.89),(-.008,radius+.008),(.008,radius+.008),(.012,radius*.9)],
                (0,y,0),(0,1,0),[k.paint_mat("brass_dark")],n=10)


def bell_maul(k,wood):
    # Double flared, ribbed bell faces with raised steel lands, bronze collars,
    # an octagonal blackened eye and a heavy leather-bound ash handle.
    bronze, dark, gold, grip = map(k.paint_mat,("brass_patina","iron_midnight","brass_capt","leather_vault"))
    y=1.065
    G.lathe("ash",[(-.27,.037),(-.23,.051),(-.17,.035),(.51,.035),(.55,.046),(.68,.048),(1.08,.061)],(0,0,0),(0,1,0),
            [wood],n=11,ex=2.25,jit=.001,tile=.45)
    for i in range(13):
        G.lathe("leather",[(-.023,.032),(-.016,.052),(.016,.052),(.023,.032)],(0,-.11+i*.048,0),
                (0,1,0),[grip],n=11,jit=.001,seed=i)
    for gy,r in [(-.24,.072),(-.154,.059),(.517,.056),(.72,.067),(.815,.073)]:
        G.lathe("binding",[(-.026,.04),(-.018,r),(.013,r),(.02,r*.83)],(0,gy,0),(0,1,0),[gold],n=10)
    G.lathe("sleeve",[(.69,.055),(.78,.078),(.9,.08),(.98,.14)],(0,0,0),(0,1,0),[dark],n=10)
    G.lathe("waist",[(-.12,.154),(-.089,.194),(.089,.194),(.12,.154)],(0,y,0),RIGHT,[dark],n=8,up=UP,ex=3.1)
    for side in [-1,1]:
        axis=(side,0,0)
        G.lathe("bell_face",[(.078,.153),(.105,.194),(.132,.189),(.153,.155),(.225,.175),(.27,.213),
                (.294,.219),(.305,.187),(.331,.178),(.338,.16)],(0,y,0),axis,[bronze,dark,gold],n=12,
                up=UP,jit=.0015,tile=.42,seed=91+side,fmat=lambda i,z:[0,2,1,0,0,2,1,1,0][i])
        for j,t in enumerate(np.arange(10)*math.pi/5):
            d=np.array([0,math.cos(t),math.sin(t)])
            path=[d*r+np.array([x*side,y,0]) for x,r in [(.127,.18),(.16,.154),(.22,.172),(.276,.211)]]
            tube("rib",path,.012,d,gold if j%2==0 else dark,n=6)
        G.lathe("pin",[(-.015,.068),(.023,.073),(.033,.051),(.04,.043)],(0,y,.174*side),(0,0,side),[gold,dark],
                n=8,fmat=lambda i,z:int(i==2))


def gorget(add, pts, normals, name, weight, rim, worn):
    """Curved bands pinned to the actual cuirass, with each order's hallmark."""
    import skeleton_body as body

    def on(row,col,lift=.012):
        return pts[row][col] + normals[row][col]*lift

    for side in (-1,1):
        for j in range(2):
            # Double chevron with a steel undercut. Unlike the belt, the
            # outer pins follow the chest as it rolls above the spine.
            arc = [on(2+j+i//2,10+side*(6-i),.012) for i in range(7)]
            add(tube("collar",arc,.008 if not j else .005,UP,rim if not j else worn),weight)
        for col in (4,6):
            c=10+side*col
            add(body.dome("pin",on(2,c),normals[2][c],[(-.012,.013),(.01,.017),(.018,.011)],rim,n=8),weight)
    c=on(5,10,.021)
    core = .049 if name in ("bell_ringer","master_of_works") else .036
    add(G.lathe("seal",[(-.025,core*.75),(-.008,core),(.004,core),(.01,core*.76)],
                c,FRONT,[worn,rim],n=8,up=UP,fmat=lambda i,j:int(i>0)),weight)
    if name=="bell_ringer":
        # A little bell and clapper echo the head of the maul.
        add(G.lathe("chime",[(-.04,.032),(-.029,.048),(-.019,.047),(.011,.028),(.042,.02)],
                    c+np.array([0,-.026,-.036]),UP,[rim,worn],n=10,fmat=lambda i,j:int(i==1)),weight)
        add(G.lathe("clapper",[(-.017,.011),(0,.017),(.018,.012),(.032,.006)],
                    c+np.array([0,-.026,-.084]),UP,[worn],n=8),weight)
    else:
        add(G.lathe("seal_boss",[(-.005,core*.59),(.012,core*.54),(.026,.009)],
                    c+np.array([0,-.011,0]),FRONT,[worn],n=5 if name=="forge_foreman" else 8,up=UP),weight)
