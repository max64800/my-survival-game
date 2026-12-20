"""Build tabletop props at the scale and viewpoint of the craft activities."""
from pathlib import Path
from random import Random
from math import cos, sin, pi, degrees, atan2
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "assets/models/workshop"


def material(color, rough=0.8, metal=0.0):
    kit.COLORS.setdefault(color, color)
    return kit.mat(color, rough=rough, metal=metal)


def painted(name, color, seed, contrast):
    """Bake pore and wash variations into a small repeatable albedo."""
    key = (name, color)
    if key in kit._mats:
        return kit._mats[key]
    import bpy
    width = 128
    rng = Random(seed)
    image = bpy.data.images.new(name, width, width)
    pixels = []
    for y in range(width):
        for x in range(width):
            u, v = 2*pi*x/width, 2*pi*y/width
            wash = sin(4*u + 2*sin(3*v))*sin(3*v + cos(2*u))
            fleck = sin(17*u + 8*v)*cos(9*u-13*v)
            tone = .88 + contrast*(.55*wash + .27*fleck + rng.uniform(-1,1))
            pixels.extend([max(0.0, min(1.0, c*tone))**(1/2.2) for c in color] + [1])
    image.pixels.foreach_set(pixels)
    image.pack()
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat["tile"] = .23
    nodes = mat.node_tree.nodes
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = image
    mat.node_tree.links.new(tex.outputs["Color"], nodes["Principled BSDF"].inputs["Base Color"])
    nodes["Principled BSDF"].inputs["Roughness"].default_value = .83
    kit._mats[key] = mat
    return mat


def profile(name, layers, sides, seed, materials, dents_scale=0.036):
    """Turn an irregular radial profile. Each ring shares the same dent pattern."""
    rng = Random(seed)
    dents = [rng.uniform(1-dents_scale, 1+dents_scale) for _ in range(sides)]
    vertices = [(r * dents[i] * cos(i * 2*pi/sides),
                 r * dents[i] * sin(i * 2*pi/sides), z)
                for r, z in layers for i in range(sides)]
    faces = [tuple(reversed(range(sides)))]
    for j in range(len(layers) - 1):
        for i in range(sides):
            a, b = i + j*sides, (i+1) % sides + j*sides
            faces.append((a, b, b+sides, a+sides))
    faces.append(tuple(range(len(vertices)-sides, len(vertices))))
    obj = kit._mesh_obj(name, vertices, faces, materials[0])
    for mat in materials[1:]:
        obj.data.materials.append(mat)
    if any("tile" in mat for mat in materials):
        kit._uv_box(obj, 0.55)
    for face in obj.data.polygons:
        if 0 < face.index < len(faces)-1:
            band = (face.index-1)//sides
            face.material_index = min(band, len(materials)-1)
    return obj


def mushroom_slice():
    """A cut cap with a pale stem, toasted skin and broken radial gills."""
    flesh=material((.63,.38,.159))
    edge=material((.25,.078,.022))
    gills=material((.11,.035,.012))
    pts=[(-.097,-.005),(-.095,.032),(-.064,.071),(-.018,.085),
         (.032,.083),(.071,.064),(.097,.027),(.095,-.011),
         (.039,-.015),(.03,-.041),(.047,-.084),(-.029,-.09),
         (-.024,-.039),(-.036,-.011)]
    verts=[(x,y,z) for z in [-.021,.016] for x,y in pts]
    n=len(pts)
    faces=[tuple(range(n)),tuple(reversed(range(n,2*n)))]
    for i in range(n):
        j=(i+1)%n
        faces.append((i,i+n,j+n,j))
    cap=kit._mesh_obj("cap cross-section",verts,faces,flesh,False)
    cap.data.materials.append(edge)
    for face in list(cap.data.polygons)[2:9]:
        face.material_index=1
    for i in range(7):
        a=i*pi/6
        kit.box((.034,.007,.005),(.066*cos(a),.044*sin(a),.018),
                gills,bevel=0,wobble=0,rot=(0,0,degrees(a)))
    kit.box((.007,.04,.005),(.011,-.051,.018),edge,bevel=0,wobble=0,rot=(0,0,8))


def mushroom(at, seed, cap):
    rind = painted("roast_cap", cap, 73, .24)
    flesh = material((.67,.43,.23))
    gill = material((.20,.075,.036))
    fan = seed == 2
    bell = seed == 5
    stem = profile("split stalk", [(.032,-.173),(.049,-.140),(.034,-.055),(.062,0)],
                   13, seed, [flesh], .16)
    stem.location = at
    stem.rotation_euler.y = -.23 if fan else .18
    full = [(.042,-.023),(.129,-.029),(.176,.012),(.172,.057),(.136,.102),(.070,.133),(.009,.136)]
    fan_layers = [(.031,-.026),(.128,-.039),(.197,-.025),(.205,.018),(.167,.043),(.077,.058),(.008,.060)]
    bell_layers = [(.034,-.011),(.099,-.013),(.123,.012),(.111,.043),(.084,.111),(.051,.157),(.009,.162)]
    dome = profile("seared cap", fan_layers if fan else (bell_layers if bell else full),
                   28, seed, [gill,gill,flesh,rind,rind,rind], .15 if fan else .074)
    dome.scale = (1.26,.69,1.0) if fan else (1.05,.88,1.0)
    dome.rotation_euler = (-.64 if fan else .24,.42 if bell else -.19,seed*.33)
    dome.location = at
    for i in range(19 if fan else 13):
        theta = 2*pi*i/(19 if fan else 13)
        width = .13 if fan else .078
        spread = .124 if fan else .098
        kit.box((width, .007, .006),
                (at[0]+spread*cos(theta),at[1]+spread*sin(theta)*(.68 if fan else .93),at[2]-.021),
                flesh,bevel=0,wobble=0,rot=(0,0,degrees(theta)))
    if not bell:
        for i in range(8):
            theta=i*2.4+seed
            radius=.025+.008*i
            kit.cone(.012+(i%3)*.004,.005,.008,
                     (at[0]+radius*cos(theta),at[1]+radius*sin(theta)*.82,
                      at[2]+(.066 if fan else .133)-radius*.12),flesh,verts=6,bevel=0)


def skewer(meat):
    steel = material((0.27,0.19,0.12), 0.4, 0.52)
    kit.cylinder(0.017, 2.38, (0,0,0), steel, rot=(0,90,0), verts=12)
    kit.cone(0.024, 0.0, 0.16, (1.22,0,0), steel, rot=(0,90,0))
    kit.ring(0.09, 0.019, (-1.19,0,0), steel)
    rng = Random(47)
    char = material((0.075,0.026,0.015))
    pepper = material((0.32,0.10,0.035))
    for i, x in enumerate([-0.86,-0.50,-0.14,0.23,0.59,0.89]):
        if not meat and i not in [1,4]:
            mushroom((x,0,0.035*((i%2)*2-1)), i,
                     {0: (.34,.057,.025),2: (.49,.254,.076),3: (.22,.073,.043),5: (.135,.18,.15)}[i])
            continue
        brown = material((rng.uniform(.37,.50),rng.uniform(.16,.25),.064)) if meat else material((.58,.28,.055))
        width = rng.uniform(0.20,0.30)
        cut = kit.box((width, rng.uniform(0.29,0.39), rng.uniform(0.25,0.32)), (x,0,0), brown,
                      bevel=0.053, wobble=.022, rot=(rng.uniform(-22,22),0,rng.uniform(-7,7)))
        kit.roughen(cut, .009, 1, i)
        for side in [-1,1]:
            for j in range(4):
                kit.box((width * .65,.012,.012),(x,(j-1.5)*.058,side*.134), char,
                        bevel=.005, wobble=.006, rot=(0,0,10))
            for j in range(11):
                kit.cone(rng.uniform(.009,.019),.004,.012,
                         (x+rng.uniform(-.085,.085),rng.uniform(-.10,.10),side*.142),
                         pepper, verts=5, bevel=0)


def brazier():
    iron = kit.tex_mat("iron")
    coal = [material(rgb,0.96) for rgb in [(0.026,.022,.020),(.043,.034,.030),(.072,.054,.043)]]
    material((.36,.036,.004))
    ember = kit.mat((.36,.036,.004), glow=.48)
    for y in [-.56,.56]:
        kit.box((2.78,.09,.26),(0,y,.16),iron,bevel=.039)
        for x in [-1.27,1.27]:
            kit.rivet((x,y,.29), r=.047)
    for x in [-1.37,1.37]:
        kit.box((.09,1.1,.26),(x,0,.16),iron,bevel=.036)
        kit.box((.13,.15,.39),(x,0,.29),iron,bevel=.036)
    kit.box((2.68,1.02,.13),(0,0,.065),iron,bevel=.035)
    rng = Random(14)
    for x in [-1.18,-.78,-.39,0,.39,.78,1.18]:
        for y in [-.56,.56]:
            kit.box((.093,.11,.059),(x,y,.283),kit.tex_mat("bronze","dark"),bevel=.011,wobble=.003)
            kit.rivet((x,y,.319),iron,r=.016)
    for i in range(144):
        x=(i%16-7.5)*.161+rng.uniform(-.017,.017)
        y=(i//16-4)*.111+rng.uniform(-.017,.017)
        s=rng.uniform(.065,.119)
        lump=kit.gem((0,0,0),(.091,.066,s*.71),ember if rng.random()<.17 else coal[i%3],seed=i)
        lump.location=(x,y,.132+s*.38)
        lump.rotation_euler.z=rng.uniform(-.63,.63)
        if i%3 == 0:
            kit.box((s,.019,.012),(x,y,.132+s*.89),ember,bevel=.006,rot=(0,7,rng.uniform(0,180)))


def vessel(cup):
    dark = material((.079,.044,.022) if cup else (.063,.068,.061),.69,.30)
    wall = kit.tex_mat("wood" if cup else "iron")
    trim = material((.42,.235,.09),.44,.63)
    r,h = (.52,.65) if cup else (1.02,.52)
    shell = [(r*.73,.03),(r*.87,.04),(r*.93,.13),(r*.98,h*.56),(r,h*.94),
             (r*.99,h),(r*.92,h),(r*.90,h*.90),(r*.83,.15),(r*.12,.12)]
    profile("hollow vessel", shell,64,24,[dark,wall,wall,wall,trim,trim,dark,dark,dark])
    bronze=kit.tex_mat("bronze","b")
    if cup:
        for i in range(16):
            a=i*pi/8
            kit.box((.047,.177,.257),(.508*cos(a),.508*sin(a),.29),kit.tex_mat("wood","abc"[i%3]),
                    bevel=.009,wobble=.003,rot=(0,4,degrees(a)))
            kit.rivet((.523*cos(a),.523*sin(a),.425),bronze,r=.015)
        kit.ring(.491,.022,(0,0,.619),bronze,seg=48)
    else:
        for i in range(28):
            a=i*pi/14
            kit.box((.049,.088,.058),(1.01*cos(a),1.01*sin(a),.409),bronze,rot=(0,0,degrees(a)),bevel=.012,wobble=.003)
        kit.ring(.968,.018,(0,0,.516),bronze,seg=56)
    for level in ([.15,.45] if cup else [.29,.45]):
        kit.ring(r*(.94 if level<.4 else .98),.028,(0,0,level),trim,seg=64)
    for side in ([1] if cup else [-1,1]):
        grip = kit.ring(r*(.48 if cup else .24),.048 if cup else .04,
                        (r*side,0,h*.58),trim,rot=(0,90,0),seg=32)
        grip.scale.x = .91 if cup else 1.25
        for y in [-.12,.12]:
            kit.rivet((side*r*.945,y,h*.84),trim,r=.039)
    if not cup:
        for i in range(18):
            a = i*pi/9
            kit.rivet((.985*cos(a),.985*sin(a),.47),trim,r=.024)


def oven():
    iron = kit.tex_mat("iron")
    bronze = material((.31,.17,.071),.44,.66)
    soot = material((.072,.039,.022))
    material((.51,.080,.02))
    hot = kit.mat((.51,.080,.02),glow=.59)
    kit.box((2.3,1.52,.16),(0,0,.08),soot,bevel=.09)
    for sign in [-1,1]:
        kit.box((.16,1.68,.23),(sign*1.2,0,.18),iron,bevel=.06)
        kit.box((2.45,.105,.17),(0,sign*.77,.18),iron,bevel=.035)
        for x in [-1,-.64,.64,1]:
            kit.rivet((x,sign*.77,.272),bronze,r=.033)
        kit.box((.064,1.40,.035),(sign*.89,0,.174),hot,bevel=.012)
    for i in range(9):
        kit.cylinder(.023, 2.18, (0,(i-4)*.16,.19),bronze,rot=(0,90,0),verts=12)


def pie(lattice):
    baked = [painted("toasted_rim",(.33,.107,.031),61,.24),
             painted("pastry_flakes",(.55,.229,.066),62,.22),
             painted("egg_wash",(.68,.324,.111),63,.18)]
    jam = painted("pie_filling",(.25,.067,.036) if lattice else (.36,.152,.067),64,.28)
    pan = kit.tex_mat("iron")
    profile("pie tin",[(.70,.018),(.75,.047),(.82,.22),(.866,.247),
                       (.876,.282),(.83,.306),(.79,.252),(.73,.055)],64,4,[pan])
    profile("hand crimped pastry",[(.675,.060),(.711,.103),(.767,.245),
                                   (.806,.295),(.77,.333),(.72,.304)],64,41,baked,.01)
    profile("fruit and gravy",[(.69,.24),(.739,.281),(.738,.32),(.42,.339),(.03,.343)],
            64,8,[jam])
    rng = Random(22)
    for i in range(47):
        a = i*2*pi/47
        fold=kit.taper(.051,.061,.062,.069,.052,(0,0,0),baked[i%3],bevel=.014)
        fold.location=(.773*cos(a),.773*sin(a),.32)
        fold.rotation_euler.z = a+.29
    if lattice:
        filling = [painted("roasted_filling",(.25,.087,.048),84,.26),
                   painted("fungal_filling",(.50,.273,.105),85,.19)]
        for k in range(58):
            a,r=rng.random()*2*pi,rng.uniform(.09,.696)
            radius=rng.uniform(.026,.075)
            obj=kit.gem((r*cos(a),r*sin(a),.338),(radius*1.3,radius,.029),filling[k%2],seed=k)
            kit._uv_box(obj,.21)
        for axis in range(2):
            for i in range(-3,4):
                edge=i*.204
                length=(.749**2-edge**2)**.5
                points=[]
                for j in range(29):
                    v=-length+length*2*j/28
                    cross=(.017 if axis else -.017)*cos(v*pi/.204+i*pi)
                    bend=.014*sin(v*14+i*.8)
                    points.append((edge+bend,v,.358+cross) if axis else (v,edge+bend,.358+cross))
                ribbon("hand woven pastry",points,[.049+.008*sin(j*.8+i) for j in range(29)],.017,baked[(i+1)%3])
    else:
        lid=profile("domed pastry lid",[(.744,.324),(.738,.349),(.68,.388),(.56,.414),
                                        (.36,.433),(.16,.442),(.012,.445)],64,64,baked,.043)
        for i in range(5):
            a=i*2*pi/5+.19
            x,y=.31*cos(a),.31*sin(a)
            kit.box((.136,.028,.015),(x,y,.436),jam,bevel=.008,wobble=.006,rot=(0,0,degrees(a)))
    if not lattice:
        for i in range(7):
            a=i*2*pi/7
            for side in [-1,1]:
                for j in range(3):
                    r=.46+j*.065
                    b=a+.042*side
                    grain=kit.gem((0,0,0),(.063,.024,.014),baked[1],seed=i+j)
                    grain.location=(r*cos(b),r*sin(b),.428-j*.01)
                    grain.rotation_euler.z=a+side*.55
    # Press flakes into the lid. The open lattice gets its texture from the exposed filling.
    if not lattice:
        for i in range(68):
            a,r=rng.random()*2*pi,rng.uniform(.05,.55)
            w=rng.uniform(.004,.015)
            kit.cone(w,w*.52,.012,(r*cos(a),r*sin(a),.446-.11*r*r),baked[i%3],verts=5,bevel=0)


def seedbed():
    rng = Random(17)
    earth = kit.tex_mat("soil", "dark")
    kit.box((2.82,2.76,.12),(0,0,.06),earth,bevel=.11,wobble=.003)
    for side in [-1,1]:
        for i in range(15):
            kit.stone((.23,rng.uniform(.14,.25),rng.uniform(.052,.145)),
                      ((i-7)*.19,side*1.38,.11),rng.uniform(-24,24),dark=i%3==0)
        for i in range(13):
            kit.stone((rng.uniform(.14,.26),.21,rng.uniform(.068,.141)),
                      (side*1.4,(i-6)*.204,.097),rng.uniform(-24,24),dark=i%4==0)
    dirt = [material(c) for c in [(.16,.082,.043),(.076,.043,.027),(.235,.129,.065)]]
    for x,y in [(0,-.07),(-.74,.75),(.76,.72),(-.74,-.65),(.76,-.67)]:
        for i in range(19):
            a=i*2*pi/19
            r=rng.uniform(.175,.322)
            kit.gem((x+r*cos(a),y+r*sin(a),.121+.018*sin(i*2.4)),(.083,.068,.049),dirt[i%3],seed=i)
    for i in range(340):
        x, y = rng.uniform(-1.32,1.32),rng.uniform(-1.30,1.30)
        r = rng.uniform(.012,.031)
        kit.gem((x,y,.121),(r*1.6,r,r*.44),dirt[i%3],seed=i)


def spoon():
    copper = kit.tex_mat("copper", "dark")
    wood = kit.tex_mat("wood", "dark")
    bowl = profile("hammered ladle",[(.018,.031),(.075,.043),(.131,.070),(.166,.108),
                                     (.163,.124),(.151,.124),(.132,.094),(.043,.058),(.012,.058)],
                   36,83,[copper])
    bowl.scale.y = 1.19
    kit.box((.064,.57,.049),(0,-.43,.112),wood,bevel=.018,wobble=.005)
    kit.cylinder(.038,.18,(0,-.19,.116),copper,rot=(90,0,0),verts=12)
    for y in [-.14,-.24,-.62]:
        kit.rivet((0,y,.144),r=.021)


def counter():
    """Workstation close-up. Keep a single datum for the underside of all props."""
    iron = kit.tex_mat("iron","dark")
    bronze = kit.tex_mat("bronze","b")
    kit.box((7.4,5.4,.18),(0,0,-.27),iron,bevel=.02,wobble=0)
    for i in range(10):
        y=(i-4.5)*.528
        kit.box((7.32,.521,.15),(0,y,-.11),kit.tex_mat("wood","abc"[i%3]),bevel=.018,wobble=.003)
    kit.box((3.52,2.18,.099),(0,0,-.05),kit.tex_mat("stone","dark"),bevel=.041,wobble=.003)
    for side in (-1,1):
        y=side*1.14
        kit.box((3.62,.115,.086),(0,y,-.011),iron,bevel=.017,wobble=.002)
        kit.box((3.29,.018,.012),(0,y,.033),bronze,bevel=.003,wobble=0)
        for i in range(-6,7):
            kit.box((.085,.085,.026),(i*.247,y,.041),bronze,bevel=.006,wobble=.001,rot=(0,0,45))
            kit.rivet((i*.247,y,.055),iron,r=.015)
        for y in (-.98,.98):
            kit.box((.34,.20,.041),(side*1.61,y,.01),iron,bevel=.017,wobble=.003)
            for x in (1.50,1.70):
                kit.rivet((side*x,y,.035),bronze,r=.024)
        kit.box((.05,2.11,.04),(side*1.78,0,-.019),bronze,bevel=.007,wobble=.002)


def jeweler_mat():
    """Saddle-stitched octagonal hide with an embossed border and clipped corners."""
    leather=kit.tex_mat("leather","dark")
    rim=kit.tex_mat("leather","b")
    cord=material((.41,.244,.112))
    bronze=kit.tex_mat("bronze","b")
    outline=[(-1.40,-.88),(1.36,-.88),(1.54,-.71),(1.54,.72),
             (1.38,.87),(-1.38,.87),(-1.56,.70),(-1.56,-.71)]
    verts=[(x*k,y*k,z) for k,z in [(1,-.024),(1,-.006),(.993,0)] for x,y in outline]
    faces=[tuple(reversed(range(8))),tuple(range(16,24))]
    for j in [0,8]:
        for i in range(8):
            a,b=j+i,j+(i+1)%8
            faces.append((a,b,b+8,a+8))
    pad=kit._mesh_obj("cut hide",verts,faces,leather,False)
    kit._uv_box(pad,.84)
    toolmark=material((.072,.028,.014))
    crease=material((.224,.097,.038))
    for side in [-1,1]:
        for i in range(-12,13):
            for angle in [-45,45]:
                kit.box((.062,.009,.003),(i*.092,side*.754,.003),toolmark,bevel=0,wobble=0,
                        rot=(0,0,angle))
        for x in [-1.32,1.32]:
            for j in range(3):
                kit.box((.136-j*.027,.016,.005),(x,side*(.58-.035*j),.004),crease,bevel=0,wobble=0)
    rng=Random(223)
    for i in range(54):
        x,y=rng.uniform(-1.21,1.21),rng.uniform(-.69,.69)
        kit.box((rng.uniform(.034,.174),.004,.003),(x,y,.003),toolmark if i%4 else crease,
                bevel=0,wobble=0,rot=(0,0,rng.uniform(-56,43)))
    for i,(x,y) in enumerate(outline):
        u,v=outline[(i+1)%8]
        length=((u-x)**2+(v-y)**2)**.5
        angle=degrees(atan2(v-y,u-x))
        kit.box((length*.95,.028,.012),((x+u)*.478,(y+v)*.478,.002),rim,bevel=.005,wobble=0,rot=(0,0,angle))
        n=round(length/.078)
        for k in range(n):
            t=(k+.5)/n
            kit.box((.045,.009,.006),((x+(u-x)*t)*.955,(y+(v-y)*t)*.955,.01),
                    cord,bevel=0,wobble=0,rot=(0,0,angle+18))
    for sign in [-1,1]:
        for end in [-1,1]:
            at=(sign*1.343,end*.706,.008)
            kit.box((.109,.109,.018),at,bronze,bevel=.009,wobble=0,rot=(0,0,45))
            kit.rivet((at[0],at[1],.022),r=.023)


def fittings():
    """Tools arranged in a crescent. Leave the middle clear for reversing the piece."""
    steel=kit.tex_mat("iron","a")
    brass=kit.tex_mat("bronze","c")
    wood=kit.tex_mat("wood","dark")
    hide=kit.tex_mat("leather","b")
    rng=Random(328)
    # A small cup for loose rivets, with two overturned on the slab.
    dish=profile("beaten parts cup",[(.11,.004),(.16,.05),(.18,.117),(.163,.128),
                                      (.145,.065),(.10,.032),(.01,.032)],20,36,[steel,steel,brass,steel])
    dish.location=(-1.52,-.689,0)
    for i in range(18):
        a=i*2.4
        r=.117*(i/18)**.5
        kit.cylinder(.029,.052,(-1.52+r*cos(a),-.689+r*sin(a),.071+.023*(i%3)),brass if i%3 else steel,
                     rot=(i*7,25,i*31),verts=6,bevel=.004)
    for i in range(9):
        kit.rivet((-1.59+rng.uniform(-.07,.065),-.21+rng.uniform(-.16,.22),.014+i%3*.007),brass,r=.013+i%3*.007)
    # Smith's crossed tongs, with stitched grip bindings and curved jaws.
    for side in [-1,1]:
        path=[(1.54+side*w,y,z) for w,y,z in [(.12,-.74,.049),(.106,-.39,.055),(.016,-.19,.067),
              (-.056,-.085,.068),(-.072,-.01,.061),(-.025,.081,.054)]]
        ribbon("tongs",path,[.026,.024,.035,.024,.021,.015],.016,steel)
        kit.cylinder(.039,.231,(1.54+side*.113,-.61,.041),wood,rot=(90,0,side*2),verts=9)
        for y in (-.72,-.50):
            kit.cylinder(.042,.024,(1.54+side*.113,y,.041),brass,rot=(90,0,0),verts=10)
    kit.rivet((1.54,-.166,.094),brass,r=.035)
    # Rolled tool wallet with punches of different lengths.
    kit.box((.43,.47,.035),(1.58,.51,.021),hide,bevel=.014,wobble=.004)
    for j in range(4):
        x=1.433+j*.095
        kit.cylinder(.029,.42+j*.032,(x,.516,.071),steel,rot=(90,0,0),verts=8)
        kit.cone(.029,.008,.081,(x,.263-j*.016,.071),brass,rot=(90,0,0),verts=8)
    kit.box((.44,.096,.031),(1.58,.52,.11),hide,bevel=.013,wobble=.004)
    kit.rivet((1.56,.52,.129),brass,r=.022)
    for j in range(3):
        kit.box((.024,.14,.012),(1.43+j*.125,.52,.129),brass,bevel=.004,wobble=.001)
    for j in range(7):
        a=.24*j
        kit.box((.009,.046,.004),(-1.29+j*.077,-.733+.008*sin(a),.006),
                brass,bevel=0,wobble=0,rot=(0,0,-19))


def provisions():
    """Folded woven cloth, a bowl of cracked salt, sliced root and herb sprigs."""
    rng=Random(81)
    cloth=kit.tex_mat("cloth","b")
    stripe=kit.tex_mat("bannercloth","dark")
    copper=kit.tex_mat("copper","b")
    salt=material((.76,.63,.42))
    skin=material((.28,.061,.029))
    inner=material((.74,.325,.081))
    for j in range(3):
        kit.box((.67,.74,.036),(1.676+j*.017,-.563,.023+j*.033),cloth,bevel=.016,wobble=.004)
    for y in (-.82,-.773,-.288):
        kit.box((.629,.024,.008),(1.71,y,.112),stripe,bevel=.002,wobble=.001)
    for i in range(14):
        kit.box((.022,rng.uniform(.04,.095),.017),(1.421+i*.043,-.946,.087),cloth,bevel=.004,wobble=.001)
    cup=profile("rock salt",[(.103,.001),(.17,.106),(.182,.142),(.165,.146),(.145,.086),
                              (.115,.044),(.012,.045)],24,32,[copper])
    cup.location=(1.62,-.52,.117)
    kit.cone(.13,.10,.06,(1.62,-.52,.203),salt,verts=13)
    for i in range(48):
        a=i*2.41
        r=.14*(i/48)**.5
        kit.gem((1.62+r*cos(a),-.52+r*sin(a),.255-r*.31),(.022,.014,.018),salt,seed=i)
    for j in range(5):
        x,y=-1.641+j*.056,.29-j*.069
        kit.cylinder(.088,.037,(x,y,.023+j*.024),skin,verts=12)
        kit.cylinder(.073,.009,(x,y,.042+j*.024),inner,verts=11)
        kit.ring(.027,.004,(x,y,.049+j*.024),salt,seg=9)
    stalk=material((.08,.16,.038))
    herb=material((.19,.31,.044))
    for j in range(3):
        a=j*.64-.58
        kit.cylinder(.009,.31,(1.531+.125*sin(a),.12+.125*cos(a),.019+j*.009),
                     stalk,rot=(90,0,-degrees(a)),verts=6,bevel=0)
        for i in range(5):
            x,y=1.536+sin(a)*i*.049,.12+cos(a)*i*.049
            for side in [-1,1]:
                leaf=kit.gem((0,0,0),(.076,.024,.014),herb if i%2 else stalk,seed=i+9)
                leaf.location=(x+side*.043,y,.023+j*.011)
                leaf.rotation_euler.z=side*.67-a


def farm_accessories():
    """Garden tool, twisted string, seed tray and moss at the lip of the cave."""
    rng=Random(127)
    fiber=kit.tex_mat("rope","a")
    oak=kit.tex_mat("wood","b")
    blade=kit.tex_mat("iron","b")
    moss=material((.085,.121,.035))
    seed=material((.45,.21,.048))
    for i in range(5):
        kit.ring(.198+.021*(i%2),.024,(1.991,.59,.023+i*.039),fiber,rot=(0,i*1.7,0))
    ribbon("frayed string",[(2.18,.51,.15),(2.19,.31,.047),(2.09,.16,.023),(1.87,.11,.023),
           (1.818,.015,.025),(1.86,-.048,.018)],[.023]*6,.017,fiber)
    kit.box((.58,.46,.087),(-1.991,-.59,.046),oak,bevel=.041)
    for i in [-1,1]:
        kit.box((.057,.455,.11),(-1.99+i*.259,-.59,.141),oak,bevel=.014)
        kit.box((.463,.052,.104),(-1.99,-.59+i*.21,.139),oak,bevel=.012)
    for i in range(43):
        x,y=rng.uniform(-.223,.223),rng.uniform(-.16,.16)
        grain=kit.gem((0,0,0),(.048,.024,.027),seed,seed=i)
        grain.location=(-1.99+x,-.59+y,.109+rng.uniform(-.008,.024))
        grain.rotation_euler.z=i*.917
    for side in [-1,1]:
        for i in range(23):
            x=side*rng.uniform(1.47,1.86)
            y=rng.choice([-1,1])*rng.uniform(.81,1.35)
            kit.gem((x,y,.025),(.062,.04,.026),moss,seed=i)
    # Riveted scoop with a bronze ferrule.
    kit.cylinder(.064,.40,(2.06,-1.06,.069),oak,rot=(90,0,0),verts=11)
    kit.cylinder(.076,.10,(2.06,-.816,.071),kit.tex_mat("bronze","c"),rot=(90,0,0),verts=11)
    kit.cylinder(.027,.25,(2.06,-.676,.067),blade,rot=(90,0,0))
    kit.taper(.283,.36,.201,.39,.057,(2.06,-.399,.007),blade,bevel=.028)
    kit.rivet((2.06,-.52,.069),r=.027)


def inlay():
    """Hand-struck octagonal die, recessed seat and eight gold indexing marks."""
    iron=kit.tex_mat("iron","dark")
    bronze=kit.tex_mat("bronze","b")
    lip=kit.tex_mat("copper","c")
    profile("burnished jaw",[(.367,.002),(.404,.022),(.406,.061),(.389,.09),(.34,.119),(.31,.118),
           (.29,.074),(.245,.054),(.052,.049)],16,13,[iron,bronze,iron,bronze,lip,iron,iron,iron],.008)
    for i in range(8):
        a=i*pi/4
        kit.box((.069,.048,.034),(.337*cos(a),.337*sin(a),.116),lip,rot=(0,0,i*45),bevel=.008,wobble=.002)
        kit.rivet((.338*cos(a),.338*sin(a),.135),iron,r=.013)
        for j in range(1,4):
            b=a+j*pi/16
            kit.box((.021,.007,.006),(.326*cos(b),.326*sin(b),.12),iron,bevel=0,wobble=0,rot=(0,0,degrees(b)))


def tuber():
    root = painted("tuber_skin",(.26,.085,.032),113,.24)
    green = material((.08,.26,.075))
    light = material((.22,.41,.12))
    twig = material((.30,.14,.056))
    body = profile("buried root",[(.022,-.52),(.054,-.42),(.092,-.25),(.111,-.09),
                                  (.093,-.008),(.041,.029)],22,9,[root],.10)
    body.rotation_euler.y = .13
    for i in range(8):
        a = i*2.4
        p = (.072*cos(a),.072*sin(a),-.22-.032*i)
        q = (.14*cos(a+.27),.14*sin(a+.27),p[2]-.075)
        kit.cylinder(.009,.088,tuple((p[k]+q[k])/2 for k in range(3)),twig,verts=5,
                     rot=(32*cos(a),32*sin(a),0))
    for i in range(6):
        a = i*pi/3+.28
        span = .128 + (i%3)*.033
        tip = (span*cos(a),span*sin(a),.074+(i%2)*.05)
        mid = tuple(.46*x for x in tip[:2]) + (.095,)
        width = .042 + i%2*.015
        verts=[]
        for j in range(10):
            t=j/9
            spread=width*(sin(pi*t)**.72)*(1+.13*sin(j*2.4+i))
            z=tip[2]*t+sin(pi*t)*.066
            x,y=tip[0]*t,tip[1]*t
            verts.extend([(x+spread*sin(a),y-spread*cos(a),z-.012*sin(pi*t)),
                          (x,y,z),(x-spread*sin(a),y+spread*cos(a),z-.018*sin(pi*t))])
        faces=[]
        for j in range(9):
            k=j*3
            faces.extend([(k,k+3,k+4,k+1),(k+1,k+4,k+5,k+2)])
        leaf = kit._mesh_obj("veined tuber leaf",verts,faces,green)
        leaf.data.materials.append(light)
        for face in leaf.data.polygons:
            face.material_index=face.index%2
        shell = leaf.modifiers.new("leaf thickness","SOLIDIFY")
        shell.thickness = .006


def prep_board():
    wood = kit.tex_mat("wood", "dark")
    cut = material((.17,.078,.034))
    iron = kit.tex_mat("iron", "a")
    kit.box((.73,1.16,.078),(0,0,.049),wood,bevel=.05,wobble=.001)
    kit.ring(.075,.019,(0,.53,.088),iron)
    rng = Random(48)
    for i in range(36):
        x,y = rng.uniform(-.28,.28),rng.uniform(-.47,.46)
        kit.box((rng.uniform(.043,.21),.007,.004),(x,y,.095),cut,
                bevel=0,wobble=0,rot=(0,0,rng.uniform(-42,42)))
    kit.box((.071,.20,.047),(-.235,-.13,.111),wood,bevel=.015,wobble=0,rot=(0,0,-11))
    blade=kit.taper(.104,.30,.067,.268,.022,(0,0,0),iron,bevel=.009)
    blade.location=(-.226,.096,.097)
    blade.rotation_euler.z = -.11
    for y in [-.20,-.09]:
        kit.rivet((-.24,y,.139),r=.012)


def farm_ground():
    """Cave-floor surround for the square portable seed bed."""
    rng = Random(124)
    slate = kit.tex_mat("basalt", "dark")
    cliff = kit.tex_mat("basalt", "b")
    kit.box((5.65,3.85,.20),(0,0,-.115),slate,bevel=.09,wobble=.018)
    for i in range(33):
        side = -1 if i%2 else 1
        x = side*rng.uniform(1.54,2.73)
        y = rng.uniform(-1.63,1.63)
        w = rng.uniform(.035,.19)
        rock = kit.stone((w*rng.uniform(1.1,2.1),w,w*rng.uniform(.39,.71)),(x,y,.014),
                         rng.uniform(-153,153),dark=i%4==0)
        rock.data.materials[0] = cliff if i%3==0 else slate
    for x,y in [(-2.27,-1.19),(-1.95,.81),(1.89,-.89),(2.35,1.21)]:
        kit.box((.69,.49,.081),(x,y,-.008),cliff,bevel=.044,wobble=.022,
                rot=(0,0,x*19))
    grit = [material((.038,.033,.031)), material((.09,.077,.059))]
    for i in range(56):
        x = rng.choice((-1,1))*rng.uniform(1.49,2.77)
        y = rng.uniform(-1.6,1.6)
        kit.cone(rng.uniform(.012,.042),.010,.008,(x,y,.009),
                 grit[i%2],verts=5,bevel=0)


def kitchen_dressing():
    """A static group of pots, sacks, utensils and spills around the playable space."""
    rng = Random(21)
    bronze = kit.tex_mat("bronze","dark")
    clay = kit.tex_mat("clay","c")
    wood = kit.tex_mat("wood","dark")
    sack = kit.tex_mat("sack","b")
    grain = material((.50,.32,.145))
    herb = material((.21,.28,.085))
    for j,(x,y,r) in enumerate([(1.77,.70,.19),(2.14,.55,.145),(2.04,.92,.105)]):
        body = profile("capped spice jar",[(r*.77,.009),(r,.058),(r,.22),(r*.68,.27),
                       (r*.71,.31),(r*.66,.36)],22,j,[clay,clay,clay,bronze,bronze])
        body.location = (x,y,0)
        kit.ring(r*.68,.014,(x,y,.315),bronze)
        kit.cylinder(r*.72,.054,(x,y,.354),wood,verts=16,bevel=.012)
    kit.box((.62,.33,.12),(-1.95,-.57,.064),sack,bevel=.061,wobble=.017,
            rot=(0,0,12))
    for i in range(8):
        kit.box((.013,.028,.008),(-2.07+i*.031,-.70+i*.006,.128),wood,bevel=0,wobble=0)
    for i in range(31):
        x,y = rng.uniform(-2.23,-1.53),rng.uniform(-.98,-.73)
        kit.cone(rng.uniform(.007,.020),.005,.011,(x,y,.011),
                 grain if i%3 else herb,verts=5,bevel=0,rot=(0,0,rng.uniform(0,180)))
    kit.ring(.114,.024,(2.04,-.90,.062),bronze)
    for i in range(13):
        a = rng.uniform(0,2*pi)
        r = rng.uniform(.005,.09)
        kit.box((.035,.013,.010),(2.04+r*cos(a),-.90+r*sin(a),.047),herb,
                bevel=.002,wobble=0,rot=(0,0,rng.uniform(0,180)))


def bench_dressing():
    """Small burnishers, sorted offcuts, a roll and oil at the table edges."""
    rng = Random(42)
    metal = kit.tex_mat("bronze","b")
    iron = kit.tex_mat("iron","dark")
    wood = kit.tex_mat("wood","dark")
    leather = kit.tex_mat("leather","b")
    for i in range(4):
        x,y = -1.86+i*.123,.73+i*.035
        kit.cylinder(.043,.19,(x,y,.054),wood,rot=(62,45,0),verts=10)
        kit.cone(.027,.006,.19,(x+.075,y+.063,.059),iron,rot=(62,45,0),verts=10)
    kit.box((.66,.32,.10),(1.91,.76,.056),leather,bevel=.073,wobble=.018,rot=(0,0,-16))
    kit.ring(.054,.016,(1.63,.81,.126),metal)
    for i in range(12):
        x,y = rng.uniform(1.64,2.13),rng.uniform(-.93,-.64)
        kit.rivet((x,y,.033),metal if i%3 else iron,r=.024+i%3*.006)
    kit.box((.48,.36,.066),(1.88,-.77,.027),wood,bevel=.035,wobble=.008)


def ribbon(name, centers, widths, height, mat):
    """Connected cross-sections with rounded corners and repeating hand-painted grain."""
    verts = []
    for i, (x,y,z) in enumerate(centers):
        before = centers[max(0,i-1)]
        after = centers[min(len(centers)-1,i+1)]
        dx,dy = after[0]-before[0],after[1]-before[1]
        reach = max(.0001,(dx*dx+dy*dy)**.5)
        for j in range(8):
            a=j*pi/4
            w=widths[i]*cos(a)
            verts.append((x-dy/reach*w,y+dx/reach*w,z+height*sin(a)))
    faces=[tuple(reversed(range(8)))]
    for i in range(len(centers)-1):
        for j in range(8):
            v=8*i+j
            n=8*i+(j+1)%8
            faces.append((v,n,n+8,v+8))
    faces.append(tuple(range(len(verts)-8,len(verts))))
    obj=kit._mesh_obj(name,verts,faces,mat)
    if "tile" in mat:
        kit._uv_box(obj,mat["tile"])
    return obj


def snail_skewer():
    skewer_metal = kit.tex_mat("bronze","dark")
    flesh = painted("scored_snail",(.39,.147,.087),104,.28)
    glaze = material((.13,.047,.020),.45)
    root = painted("tuber_wedge",(.73,.43,.14),105,.28)
    kit.cylinder(.019,2.38,(0,0,0),skewer_metal,rot=(0,90,0),verts=12)
    kit.cone(.028,0,.14,(-1.22,0,0),skewer_metal,rot=(0,-90,0))
    kit.ring(.088,.024,(1.22,0,0),skewer_metal)
    for i,x in enumerate([-.82,-.30,.20,.72]):
        points=[]
        widths=[]
        for j in range(29):
            t=j/28
            a=t*7.65+i*.45
            r=.018+.157*t
            points.append((x+r*cos(a),r*sin(a)*.94,.035+.027*sin(a*2.0)))
            widths.append(.031+.019*t)
        curl = ribbon("rolled seared snail",points,widths,.101,flesh)
        curl.rotation_euler.x = (-1)**i*.16
        for j in range(6):
            y=(j-2.5)*.038
            kit.box((.080,.009,.013),(x+.027*cos(j),y,.126),glaze,
                    bevel=.004,wobble=0,rot=(0,0,36))
    for x in [-.53,-.055,.47,.95]:
        kit.box((.147,.29,.22),(x,0,0),root,bevel=.055,wobble=.026,rot=(12,12,17))


def kettle():
    copper=kit.tex_mat("copper","b")
    brass=kit.tex_mat("bronze","dark")
    dark=material((.073,.038,.021),.47,.25)
    profile("hammered brew kettle",[(.34,.01),(.42,.06),(.467,.21),(.434,.40),
                                   (.365,.57),(.388,.63),(.328,.67),(.01,.67)],
            52,37,[dark,copper,copper,copper,brass,brass,copper],.059)
    for r,z in [(.415,.105),(.38,.62)]:
        kit.ring(r,.025,(0,0,z),brass,seg=48)
    kit.rivet((-.045,0,.704),brass,r=.055)
    kit.ring(.25,.011,(0,0,.67),brass,seg=32)
    for i in range(12):
        a=i*pi/6
        kit.box((.064,.039,.014),(.196*cos(a),.196*sin(a),.672),brass,
                rot=(0,0,degrees(a)+37),bevel=.004,wobble=.001)
    kit.box((.18,.046,.053),(0,0,.741),brass,bevel=.014)
    for side in [-1,1]:
        kit.cylinder(.018,.07,(.074*side,0,.702),brass,verts=10)
    handle=kit.ring(.212,.033,(-.418,0,.351),brass,rot=(90,0,0),seg=30)
    handle.scale.z=1.12
    for pos in [(-.38,0,.19),(-.39,0,.49)]:
        kit.rivet(pos,brass,r=.048)
    centers=[(.32,0,.40),(.45,0,.43),(.55,0,.51),(.63,0,.61),(.72,0,.68)]
    ribbon("raised pouring spout",centers,[.136,.125,.106,.087,.068],.077,copper)
    lip=kit.ring(.054,.015,(.72,0,.68),dark,rot=(0,90,0),seg=24)
    lip.scale.z=1.18
    for i in range(12):
        a=i*pi/6
        kit.rivet((.46*cos(a),.46*sin(a),.212),brass,r=.032)


def oven_shell():
    iron=kit.tex_mat("iron","dark")
    rust=kit.tex_mat("rust","dark")
    trim=kit.tex_mat("bronze","dark")
    fire=material((.14,.038,.013))
    for side in [-1,1]:
        kit.box((.22,.945,.49),(side*.994,.386,.21),iron,bevel=.064,wobble=.017)
        kit.box((.12,.93,.09),(side*.902,.335,.107),rust,bevel=.033,wobble=.012)
        for j in range(3):
            kit.rivet((side*.998,.12+j*.29,.479),trim,r=.039)
    kit.box((2.18,.26,.47),(0,1.010,.22),iron,bevel=.078,wobble=.020)
    kit.box((2.13,.33,.22),(0,.805,.08),fire,bevel=.064,wobble=.014)
    kit.box((1.72,.085,.075),(0,.875,.462),trim,bevel=.030,wobble=.010)
    for j in range(-5,6):
        x=j*.171
        kit.box((.159,.186,.105),(x,.972,.491),kit.tex_mat("brickochre","abc"[j%3]),bevel=.024,wobble=.006)
    for side in [-1,1]:
        for j in range(4):
            kit.box((.144,.23,.098),(side*1.007,.015+.265*j,.492),iron,bevel=.016,wobble=.004)
            kit.rivet((side*1.007,.015+.265*j,.552),trim,r=.036)
    for x in [-.69,-.42,.42,.69]:
        kit.rivet((x,.98,.485),trim,r=.032)


def precision_tool(kind):
    forged=kit.tex_mat("iron","b")
    wood=kit.tex_mat("wood","dark")
    rim=kit.tex_mat("bronze","dark")
    if kind=="hammer":
        # Face at origin, rear handle along the negative Blender Y axis.
        kit.box((.22,.21,.23),(0,0,.126),forged,bevel=.037,wobble=.009)
        kit.box((.104,.64,.096),(0,-.363,.202),wood,bevel=.029,wobble=.007)
        kit.box((.120,.114,.123),(0,-.115,.193),rim,bevel=.014,wobble=.003)
        for j in range(3):
            kit.band((.106,.032,.108),(0,-.50-j*.048,.201),rim,rivets=0)
    elif kind=="pry":
        kit.taper(.055,.100,.038,.078,.040,(0,-.045,.008),forged,bevel=.011)
        kit.box((.057,.23,.047),(0,-.19,.072),forged,bevel=.015,wobble=.002,rot=(11,0,0))
        kit.box((.112,.32,.104),(0,-.39,.104),wood,bevel=.028,wobble=.005)
        kit.cylinder(.065,.07,(0,-.256,.100),rim,rot=(90,0,0),verts=12)
    else:
        kit.cone(.021,.045,.127,(0,0,.075),forged,verts=12)
        kit.cylinder(.049,.29,(0,0,.276),wood,verts=12,bevel=.010)
        for z in [.157,.371]:
            kit.ring(.048,.012,(0,0,z),rim,seg=20)
        kit.cylinder(.043,.039,(0,0,.444),forged,verts=12,bevel=.010)


BUILDS = {
    "craft_mushroom_slice": mushroom_slice,
    "craft_seed_tools": farm_accessories,
    "craft_facet_die": inlay,
    "craft_counter": counter,
    "craft_fittings": fittings,
    "craft_provisions": provisions,
    "craft_skewer_fungal": lambda: skewer(False),
    "craft_skewer_roast": lambda: skewer(True),
    "craft_charcoal_grill": brazier,
    "craft_stew_pot": lambda: vessel(False),
    "craft_ale_tankard": lambda: vessel(True),
    "craft_oven_rack": oven,
    "craft_pie_lattice": lambda: pie(True),
    "craft_pie_herb": lambda: pie(False),
    "craft_soil_bed": seedbed,
    "craft_ladle": spoon,
    "craft_jeweler_mat": jeweler_mat,
    "craft_tuber": tuber,
    "craft_cook_board": prep_board,
    "craft_farm_ground": farm_ground,
    "craft_kitchen_dressing": kitchen_dressing,
    "craft_bench_dressing": bench_dressing,
    "craft_skewer_snail": snail_skewer,
    "craft_brew_kettle": kettle,
    "craft_oven_mouth": oven_shell,
    "craft_rivet_hammer": lambda: precision_tool("hammer"),
    "craft_pry_tool": lambda: precision_tool("pry"),
    "craft_setting_punch": lambda: precision_tool("punch"),
}
if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    ids = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else list(BUILDS)
    for item in ids:
        kit.reset()
        kit.rng.seed(7)
        BUILDS[item]()
        # Flush the last object's rotation before the kit joins the scene.
        kit.bpy.context.view_layer.update()
        kit.save(str(OUT / f"{item}.glb"), recenter=False)
