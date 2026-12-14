"""Build four original articulated dwarf review models in Blender.

Run in background mode. The meshes use Y-up design coordinates throughout.
"""
import math
from pathlib import Path
import random
import sys

import bpy
from mathutils import Vector

TAU = math.tau
OUT = Path(sys.argv[sys.argv.index("--") + 1])
OUT.mkdir(parents=True, exist_ok=True)
RNG = random.Random(737)
MATERIALS = {}


def xyz(p):
    return (p[0], -p[2], p[1])


def rgb(code):
    values = (int(code[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return Vector([v / 12.92 if v < .04045 else ((v + .055) / 1.055) ** 2.4 for v in values])


def material(finish):
    if finish in MATERIALS:
        return MATERIALS[finish]
    mat = bpy.data.materials.new(finish)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = {"metal": .39, "eye": .29, "hair": .71, "hide": .85}.get(finish, .91)
    bsdf.inputs["Metallic"].default_value = .62 if finish == "metal" else 0
    color = mat.node_tree.nodes.new("ShaderNodeVertexColor")
    color.layer_name = "Paint"
    mat.node_tree.links.new(color.outputs["Color"], bsdf.inputs["Base Color"])
    MATERIALS[finish] = mat
    return mat


def pivot(name, parent=None, at=(0, 0, 0)):
    node = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(node)
    node.parent = parent
    node.location = xyz(at)
    return node


def mesh(name, parent, vertices, faces, colors, finish, smooth=True):
    data = bpy.data.meshes.new(name)
    data.from_pydata([xyz(v) for v in vertices], [], faces)
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    obj.parent = parent
    data.materials.append(material(finish))
    layer = data.color_attributes.new(name="Paint", type="FLOAT_COLOR", domain="POINT")
    for entry, color in zip(layer.data, colors):
        entry.color = (*color, 1)
    for poly in data.polygons:
        poly.use_smooth = smooth
    return obj


def soften(points, steps=3):
    """Sample a Catmull–Rom path through the artist's profile points."""
    pivots = [Vector(p) for p in points]
    result = []
    for i, (b, c) in enumerate(zip(pivots, pivots[1:])):
        a = pivots[max(0, i - 1)]
        d = pivots[min(len(pivots) - 1, i + 2)]
        for j in range(steps):
            t = j / steps
            result.append(.5 * ((2*b) + (-a+c)*t + (2*a-5*b+4*c-d)*t*t + (-a+3*b-3*c+d)*t*t*t))
    return result + [pivots[-1]]


def surface(name, parent, rings, color, finish, relief=.075):
    count = len(rings[0])
    faces = []
    colors = []
    base = rgb(color)
    for j, ring in enumerate(rings):
        for k, (x, y, z) in enumerate(ring):
            variation = math.sin(x*19+y*15+z*26) * math.sin(z*23-y*17)*.5
            overhead = .19 * j / max(1, len(rings)-1)
            value = 1 + overhead + relief*(variation + RNG.uniform(-.39, .39) + .30*math.cos(k*TAU/count*3))
            colors.append(tuple(min(1, channel * value) for channel in base))
            if j:
                a = (j-1)*count
                b = j*count
                nxt = (k+1) % count
                faces.append((a+k, b+k, b+nxt, a+nxt))
    faces.append(tuple(range(count)))
    faces.append(tuple(reversed(range((len(rings)-1)*count, len(rings)*count))))
    return mesh(name, parent, [v for ring in rings for v in ring], faces, colors, finish)


def loft(name, parent, at, profile, color, finish="cloth", sides=20, square=1, steps=3):
    """Cross sections are (height, half width, half depth, forward offset)."""
    ox, oy, oz = at
    rings = []
    for y, rx, rz, z in soften(profile, steps):
        ring = []
        for k in range(sides):
            angle = TAU*k/sides
            c, s = math.cos(angle), math.sin(angle)
            ring.append((ox + max(.0005, rx)*math.copysign(abs(c)**square, c), oy+y,
                         oz+z+max(.0005, rz)*math.copysign(abs(s)**square, s)))
        rings.append(ring)
    return surface(name, parent, rings, color, finish)


def oval(name, parent, at, scale, color, finish="cloth", square=1):
    x, y, z = scale
    section = [(y*math.sin(t), max(.003, math.cos(t))*x, max(.003, math.cos(t))*z, 0)
               for t in (-math.pi/2, -1.24, -.79, -.39, 0, .39, .79, 1.24, math.pi/2)]
    return loft(name, parent, at, section, color, finish, 16, square, 1)


def sweep(name, parent, points, color, finish="hair", squash=.72, flute=.14, steps=3, sides=10):
    rings = []
    positions = soften(points, steps)
    for i, (x, y, z, radius) in enumerate(positions):
        tangent = (positions[min(i+1, len(positions)-1)] - positions[max(0, i-1)]).to_3d().normalized()
        front = Vector((0, 0, 1)) if abs(tangent.z) < .92 else Vector((0, 1, 0))
        across = tangent.cross(front).normalized()
        normal = across.cross(tangent).normalized()
        center = Vector((x, y, z))
        ring = []
        for j in range(sides):
            angle = j*TAU/sides
            width = max(.001, radius) * (1 + flute*math.cos(angle*3 + i*.16))
            ring.append(center + width*(math.cos(angle)*across + math.sin(angle)*normal*squash))
        rings.append(ring)
    return surface(name, parent, rings, color, finish, .19 if finish == "hair" else .08)


def line(name, parent, points, radius, color, finish="hide"):
    return sweep(name, parent, [(*point, radius) for point in points], color, finish, 1, 0, 2, 7)


def plate(name, parent, outline, depth, color, finish="hide"):
    center = sum((Vector(p) for p in outline), Vector()) / len(outline)
    rings = []
    for factor, offset in ((.89, -depth), (1, -.012), (.92, .005), (.77, .02)):
        rings.append([center + (Vector(p)-center)*factor + Vector((0, 0, offset)) for p in outline])
    obj = surface(name, parent, rings, color, finish, .24)
    # Outlines are clockwise as viewed from the front.
    if (Vector(outline[1])-Vector(outline[0])).cross(Vector(outline[2])-Vector(outline[1])).z > 0:
        for poly in obj.data.polygons:
            poly.flip()
    return obj


def stitches(parent, points, color="d0a97b", step=.036):
    for a, b in zip(points, points[1:]):
        a, b = Vector(a), Vector(b)
        count = max(1, round((b-a).length/step))
        for i in range(count):
            u = (i+.13)/count
            v = (i+.50)/count
            line("Saddle stitch", parent, [a.lerp(b, u), a.lerp(b, v)], .006, color)


def stud(parent, at, color, size=.022):
    return oval("Hammered rivet", parent, at, (size, size, size*.5), color, "metal")


def band(name, parent, at, width, depth, height, color, finish="hide"):
    return loft(name, parent, at, [(-height/2, width*.94, depth*.94, 0),
                                    (-height*.29, width, depth, 0),
                                    (height*.29, width, depth, 0),
                                    (height/2, width*.94, depth*.94, 0)], color, finish, 20, .75, 1)


LOOKS = {
    "happy": dict(name="Ginger", build=(1.03, 1, 1.07), skin="c4875e", blush="b96d50", hair=["873719","a54b21","b95c27","cf7539"],
                  cloth="315758", hem="57837d", pants="624234", leather="563324", edge="855539", metal="c8884d", eye="528d89"),
    "topknot": dict(name="Topknot", build=(1.14, 1.035, 1.01), skin="a87658", blush="a2634e", hair=["252026","322930","40333a","574048"],
                    cloth="68393a", hem="a05b4d", pants="38343c", leather="35292e", edge="5e4242", metal="a59995", eye="81938c"),
    "oldsly": dict(name="Elder", build=(.91, .985, .97), skin="bd8b6e", blush="a8755e", hair=["77747b","a39d97","c6beb0","e2d5be"],
                   cloth="4d6047", hem="8c9e68", pants="565145", leather="4b3a2a", edge="826444", metal="b6a269", eye="858858"),
    "blond": dict(name="Blond", build=(.96, 1.065, .96), skin="d4976c", blush="c9805d", hair=["895429","b27836","d39b4a","efbc65"],
                  cloth="ad652e", hem="d58a48", pants="3c4650", leather="50352b", edge="98633c", metal="d1a662", eye="558cb0"),
}


def dress_torso(body, key, look):
    cloth, hem, hide, edge, metal = (look[k] for k in ("cloth", "hem", "leather", "edge", "metal"))
    waist = .385 if key == "blond" else .42
    chest = .435 if key == "oldsly" else .49
    loft("Tailored tunic", body, (0, 0, 0),
         [(-.19,.464,.28,.02), (-.11,.486,.29,.02), (.16,waist,.286,0), (.39,chest,.32,0),
          (.62,.57,.31,-.02), (.71,.52,.25,-.025), (.81,.25,.19,-.02)],
         cloth, sides=28, square=.76)
    band("Heavy leather belt", body, (0, .055, .009), .48, .333, .132, hide)
    for y in (.008, .108):
        band("Burnished belt edge", body, (0, y, .01), .485, .338, .021, edge)
    plate("Forged buckle", body, [(-.104,.136,.378),(.104,.136,.378),(.124,.062,.382),
                                  (.064,-.015,.384),(-.068,-.015,.384),(-.124,.06,.382)], .042, metal, "metal")
    plate("Buckle inset", body, [(-.067,.104,.405),(.066,.104,.405),(.080,.058,.407),
                                 (.048,.012,.406),(-.049,.012,.406),(-.081,.059,.407)], .02, hide)
    line("Buckle pin", body, [(-.038,.061,.429),(.058,.061,.429)], .012, metal, "metal")
    for s in (-1, 1):
        y = -.14 if key == "topknot" else -.186
        panel = [(s*x,v,z) for x,v,z in ((.10,.006,.349),(.39,.004,.283),(.46,y+.018,.245),
                                         (.38,y-.038,.285),(.15,y-.055,.34),(.10,y-.022,.36))]
        plate("Split coat skirt", body, panel, .035, hide)
        path = [(s*x,v,z) for x,v,z in ((.12,-.03,.357),(.14,y-.018,.366),(.35,y-.009,.329),(.411,y+.026,.292))]
        stitches(body, path, hem)
        for x in (.17,.35):
            stud(body, (s*x,y+.026,.36 if x < .2 else .32), metal, .015)
        line("Tailored back seam", body, [(s*.12,.79,-.17),(s*.23,.59,-.296),
                                         (s*.18,.31,-.326),(s*.19,.14,-.319)], .009, hem)
    band("Folded collar", body, (0,.765,-.02), .264,.206,.083, hide)
    band("Collar welting", body, (0,.794,-.02), .267,.21,.023, hem)
    if key == "topknot":
        for s in (-1, 1):
            for row in range(3):
                y = .60-row*.104
                plate("Blackened brigandine", body, [(s*.13,y+.037,.296),(s*.44,y+.035,.225),
                      (s*.453,y-.024,.225),(s*.36,y-.063,.285),(s*.15,y-.055,.33)], .049, edge, "metal")
                stud(body,(s*.373,y-.013,.306),metal)
    else:
        for s in (-1, 1):
            route = [(s*.445,.698,.158),(s*.393,.53,.282),(s*.343,.295,.309),(s*.297,.123,.323)]
            line("Coat front piping", body, route, .014, hem)
            stitches(body, [(x+s*.034,y,z+.004) for x,y,z in route], "bc945c")
    if key == "blond":
        for s in (-1, 1):
            line("Crossed harness", body, [(s*.43,.71,-.219),(s*.28,.55,-.323),
                                           (-s*.08,.32,-.344),(-s*.35,.12,-.25)], .038, edge)
            stud(body, (s*.278,.46,.328), metal, .025)
    if key == "oldsly":
        loft("Wrapped wool hood",body,(0,0,0),[(.50,.31,.108,-.24),(.554,.372,.141,-.222),
             (.65,.415,.163,-.189),(.746,.337,.177,-.133),(.801,.243,.155,-.068)],
             hem,"cloth",sides=28,square=.73)
        for x in (-.21,.21):
            line("Hood binding",body,[(x,.783,-.236),(x*1.38,.703,-.341),
                 (x*1.55,.621,-.348),(x*1.18,.551,-.339)],.018,cloth)
        sash=[(-.422,.695,.256),(-.396,.658,.311),(-.254,.526,.366),(-.057,.393,.379),(.263,.169,.316)]
        line("Field satchel shoulder strap",body,sash,.029,edge)
        for x,y,z in (sash[0],sash[-1]):
            stud(body,(x,y,z+.028),metal,.024)

    side = -1 if key == "oldsly" else 1
    pouch = pivot("Swing_Pouch", body, (side*.385,.086,.15))
    pouch["flex"] = .28
    loft("Tool pouch", pouch, (side*.028,-.122,.07),
         [(-.13,.096,.064,0),(-.098,.145,.095,.022),(.046,.142,.095,.005),(.103,.111,.076,-.03)],
         edge, "hide", square=.64)
    plate("Overlapping pouch flap", pouch, [(-.136,-.03,.148),(.139,-.03,.148),(.121,-.119,.164),
          (.005,-.157,.183),(-.113,-.128,.171)], .041, hide)
    stitches(pouch,[(-.112,-.060,.173),(-.089,-.119,.189),(.004,-.143,.207),(.094,-.112,.189),(.108,-.059,.172)])
    stud(pouch,(.008,-.115,.218),metal,.025)


def arms(body, key, look):
    cloth, hem, skin, hide, edge, metal = (look[k] for k in ("cloth","hem","skin","leather","edge","metal"))
    for s, side in ((-1, "L"), (1, "R")):
        upper = pivot("Shoulder_"+side, body, (s*.50,.637,-.02))
        elbow = pivot("Elbow_"+side, upper, (s*.072,-.364,.008))
        palm = pivot("Hand_"+side, elbow, (s*.011,-.318,.019))
        loft("Cut sleeve",upper,(0,0,0),[(-.35,.134,.133,0),(-.249,.158,.162,0),
             (-.076,.207,.181,-.012),(.034,.171,.159,-.018),(.088,.115,.113,-.029)],
             cloth,square=.82)
        for row in range(3 if key=="topknot" else 2):
            a = -.022-row*.079
            loft("Layered shoulder guard",upper,(s*.04,a,-.004),[(-.105,.182,.171,.008),
                (-.055,.211,.193,0),(.004,.199,.175,-.007),(.05,.158,.146,-.015)],
                 edge if row % 2 == 0 else hide,"metal" if key=="topknot" else "hide",square=.76)
            for x in (-.117,.115):
                stud(upper,(x+s*.04,a-.053,.169),metal,.016)
        band("Rolled sleeve binding", upper, (s*.023,-.302,.009), .152,.147,.072,hem)
        band("Sleeve fold", upper, (s*.023,-.326,.011), .155,.151,.027,hem)
        loft("Tapered forearm",elbow,(0,0,0),[(-.326,.097,.084,.015),(-.228,.114,.095,.014),
             (-.10,.131,.113,.006),(-.01,.127,.123,0),(.047,.111,.107,0)],skin,"hide")
        loft("Leather gauntlet",elbow,(0,0,0),[(-.304,.111,.106,.013),(-.259,.129,.122,.014),
             (-.125,.151,.137,.014),(-.086,.149,.138,.015)],hide,"hide",square=.72)
        for y,w,d in ((-.28,.133,.127),(-.112,.161,.149)):
            band("Gauntlet trim",elbow,(0,y,.014),w,d,.036,edge)
            stud(elbow,(0,y,d+.022),metal)
        if key in ("blond","topknot"):
            plate("Gauntlet shield",elbow,[(-.065,-.126,.164),(.065,-.126,.164),(.077,-.19,.170),
                  (.036,-.264,.15),(-.038,-.262,.15),(-.078,-.19,.17)],.028,metal,"metal")
        oval("Palm",palm,(0,-.047,.018),(.111,.106,.074),skin,"hide",.80)
        for i in range(4):
            x=s*(i*.048-.066)
            length=(.094,.112,.107,.079)[i]
            sweep("Bent finger",palm,[(x,-.096,.024,.032),(x+s*.003,-.106-length*.6,.035,.027),
                  (x-s*.006,-.105-length,.071,.021),(x-s*.011,-.087-length,.093,.012)],
                  skin,"hide",.86,.055)
            oval("Knuckle plane",palm,(x,-.094,-.017),(.026,.027,.029),skin,"hide")
        sweep("Thumb",palm,[(-s*.08,-.042,.027,.048),(-s*.13,-.087,.065,.036),
              (-s*.118,-.139,.105,.029),(-s*.098,-.148,.116,.009)],skin,"hide",.92,0)


def legs(root, look):
    pants, hide, edge, metal = (look[k] for k in ("pants","leather","edge","metal"))
    for s, side in ((-1,"L"),(1,"R")):
        thigh = pivot("Hip_"+side, root, (s*.244,.935,.005))
        calf = pivot("Knee_"+side, thigh, (0,-.418,0))
        foot = pivot("Foot_"+side, calf, (0,-.402,0))
        loft("Heavy work trousers",thigh,(0,0,0),[(-.436,.173,.167,.003),(-.34,.196,.185,.011),
             (-.151,.221,.209,.008),(.027,.224,.219,.0),(.10,.174,.17,-.002)],
             pants,sides=24,square=.83)
        for y in (-.29,-.23):
            line("Doubled cloth fold",thigh,[(-.16,y+.037,.128),(-.03,y,.197),(.097,y-.014,.182),(.16,y-.006,.126)],.018,pants)
        loft("Tapered boot shaft",calf,(0,0,0),[(-.415,.177,.179,.01),(-.30,.17,.163,-.014),
             (-.145,.188,.171,-.015),(-.052,.191,.192,0),(.023,.157,.161,0)],hide,"hide",square=.8)
        band("Boot cuff",calf,(0,-.078,.003),.211,.217,.077,edge)
        for i in range(3):
            y=-.14-i*.048
            line("Boot lacing",calf,[(-.077,y,.177),(.071,y-.042,.166)],.011,"bf9568")
            line("Boot lacing",calf,[(.077,y,.175),(-.071,y-.042,.165)],.011,"bf9568")
        loft("Carved boot toe",foot,(0,0,0),[(-.103,.189,.329,.106),(-.051,.207,.349,.116),
             (.013,.204,.333,.116),(.077,.175,.289,.103),(.134,.142,.167,.01),(.154,.12,.117,-.015)],
             edge,"hide",sides=24,square=.74)
        loft("Stitched outsole",foot,(0,0,0),[(-.142,.192,.327,.108),(-.131,.215,.352,.114),
             (-.095,.215,.352,.115),(-.075,.205,.344,.115)],"282528","hide",sides=24,square=.73,steps=1)
        line("Toe cap seam",foot,[(-.181,-.019,.283),(-.105,.054,.332),(0,.070,.351),
                                  (.105,.054,.333),(.179,-.019,.283)],.013,hide)
        for x in (-.103,0,.103):
            stud(foot,(x,-.036,.447-abs(x)*.29),metal,.016)


def spring(parent, name, origin, length, weight):
    group = pivot(name, parent, origin)
    group["flex"] = length
    group["weight"] = weight
    return group


def braid(group, name, points, hair, metal):
    centerline = soften(points, 4)
    for strand in range(3):
        strand_points = []
        for i, (x, y, z, radius) in enumerate(centerline):
            u = i/(len(centerline)-1)
            phase = TAU*(strand/3 + u*3.08)
            strand_points.append((x+math.cos(phase)*radius*.59, y, z+math.sin(phase)*radius*.42, radius*.59))
        sweep(name, group, strand_points, hair[strand+1], squash=.88, flute=.16, steps=2, sides=9)
    x,y,z,r = points[-2]
    for offset, width, h in ((0,1.22,.056),(.026,1.27,.017),(-.025,1.27,.017)):
        band("Braided clasp",group,(x,y+offset,z),r*width,r*width*.88,h,metal,"metal")
    for j in (-1,0,1):
        x2,y2,z2,r2 = points[-1]
        sweep("Carved braid tip",group,[(x+j*r*.38,y-.021,z,r*.45),
              ((x+x2)/2+j*r*.50,(y+y2)/2,z2+.009,r*.54),
              (x2+j*r*.38,y2,z2,r2)],hair[2+(j==0)],steps=4)


def face(head, key, look):
    skin, blush, hair = look["skin"], look["blush"], look["hair"]
    width = {"happy":1.06,"topknot":1.09,"oldsly":.91,"blond":.96}[key]
    jaw = .275 if key == "topknot" else .216
    profile = [(.0,.116,.135,.00),(.06,jaw,.206,.014),(.154,.255,.247,.025),(.253,.286,.268,.007),
               (.366,.282,.254,.004),(.46,.265,.239,-.009),(.541,.215,.197,-.022),(.591,.112,.131,-.036),(.615,.025,.031,-.043)]
    skull = loft("Sculpted head",head,(0,0,0),[(y,x*width,z,o) for y,x,z,o in profile],skin,"hide",48,.83,5)
    if key in ("oldsly","blond","topknot"):
        shade=rgb(hair[1])
        for vertex, paint in zip(skull.data.vertices,skull.data.color_attributes["Paint"].data):
            x,neg_z,y=vertex.co
            boundary=.408+.038*math.sin(x*13)-.119*max(0,neg_z)
            amount=max(0,min(.74,(y-boundary)*23))*max(0,min(1,(neg_z+.10)*18))
            amount*=.83+.17*math.sin(y*173+x*211)
            paint.color=(*Vector(paint.color[:3]).lerp(shade,amount),1)
    oval("Neck",head,(0,-.008,-.026),(.171,.126,.155),skin,"hide")
    for s in (-1,1):
        x = s*.279*width
        ear = pivot("Ear",head,(x,.241,-.015))
        ear.rotation_euler[1] = s*.23
        oval("Ear rim",ear,(s*.031,.004,.005),(.088,.129,.052),skin,"hide",.91)
        oval("Recessed concha",ear,(s*.037,.010,.05),(.049,.082,.014),blush,"hide")
        sweep("Folded antihelix",ear,[(s*.014,-.068,.057,.012),
              (s*.029,-.003,.068,.017),(s*.063,.027,.059,.013),(s*.049,.069,.043,.006)],skin,"hide",.9,0)
        oval("Cheek plane",head,(s*.177,.235,.231),(.092,.073,.048),blush,"hide")
        if (key == "blond" and s == -1) or (key == "topknot" and s == 1):
            band("Small ear cuff",head,(x+s*.054,.167,.035),.032,.037,.024,look["metal"],"metal")

        x = s*.128*width
        y = .333+(.009 if key=="oldsly" and s==1 else 0)
        opened = .014 if key=="topknot" else (.027 if key=="oldsly" else .035)
        shut = key=="topknot" and s==-1
        oval("Eye socket",head,(x,y,.258),(.083,.056,.036),blush if key!="oldsly" else "70554d","hide")
        if not shut:
            oval("Warm sclera",head,(x,y,.275),(.062,opened,.026),"beae96","eye")
            oval("Iris",head,(x-.003,y,.300),(.026,opened*.94,.012),look["eye"],"eye")
            oval("Pupil",head,(x-.003,y,.310),(.014,opened*.75,.006),"201c22","eye")
            oval("Eye glint",head,(x-.009,y+.009,.316),(.005,.005,.002),"f9ecd7","eye")
        oy = 0 if shut else opened*.82
        sweep("Upper eyelid",head,[(x-.068,y-.009,.257,.008),(x-.041,y+oy,.285,.010),
              (x+.022,y+oy+.002,.292,.010),(x+.060,y-.001,.273,.007)],skin,"hide",.74,0)
        sweep("Lower eyelid",head,[(x-.063,y-.005,.268,.005),(x-.021,y-oy*.91-.003,.294,.008),
              (x+.027,y-oy*.80-.003,.29,.008),(x+.063,y-.001,.27,.005)],blush,"hide",.80,0)
        tilt = -.027 if key=="topknot" else (.031 if key=="oldsly" and s==1 else .0)
        brow = [(s*.046,.389+tilt,.279,.024),(s*.106,.415+tilt*.65,.263,.034),
                (s*.175,.419-tilt*.29,.241,.031),(s*.233,.378-tilt,.199,.009)]
        sweep("Carved brow",head,brow,hair[1],squash=.66)
        for j in range(3):
            sweep("Eyebrow etching",head,[(x2,y2-.013+j*.010,z+.011,r*.17) for x2,y2,z,r in brow],
                  hair[2],squash=.41,flute=.04)
    tip = {"happy":(.087,.054,.089),"topknot":(.111,.052,.088),"oldsly":(.059,.052,.104),"blond":(.070,.050,.083)}[key]
    sweep("Nose bridge",head,[(.0,.394,.245,.035),(.0,.335,.277,.052),
           (.013 if key=="topknot" else 0,.266,.328,tip[0]*.74)],skin,"hide",.83,.028)
    ny = .252 if key=="oldsly" else .263
    oval("Nose tip",head,(.015 if key=="topknot" else 0,ny,.331),tip,blush,"hide",.79)
    for s in (-1,1):
        oval("Nostril shadow",head,(s*tip[0]*.62,ny-.029,.381),(.018,.009,.011),"573831","hide")
    smile = .022 if key in ("happy","blond") else .009
    sweep("Mouth",head,[(-.13,.148+smile,.300,.007),(-.069,.141,.331,.013),
          (.01,.143,.351,.015),(.082,.147,.331,.011),(.131,.151+smile,.301,.005)],
          "5a3530","hide",.73,0)
    if key=="topknot":
        line("Healed brow scar",head,[(-.093,.518,.220),(-.109,.442,.252),(-.120,.391,.304),
             (-.137,.334,.32),(-.166,.272,.282),(-.178,.245,.273)],.008,"d09c82")
    if key=="oldsly":
        for i in range(3):
            y=.465+i*.027
            line("Forehead crease",head,[(-.158,y-.01,.191),(-.069,y,.228),(.023,y+.003,.237),(.126,y-.008,.209)],
                 .006,"9c7059")
        for s in (-1,1):
            for j in range(2):
                line("Crow's foot",head,[(s*.185,.319-j*.015,.282),(s*.213,.305-j*.021,.267),(s*.231,.307-j*.027,.242)],
                     .005,"89624f")
    if key=="blond":
        for s in (-1,1):
            for i in range(9):
                x=s*(.074+i*.012)
                y=.259+.012*math.sin(i*2.1+s)
                z=.283-.044*(abs(x)/.22)**2+.031
                oval("Freckle",head,(x,y,z),(.006,.005,.004),"a35b3e","hide")


def hairdo(head,key,look):
    hair, metal = look["hair"], look["metal"]
    beard_lengths = {"happy":.66,"topknot":.52,"oldsly":.72,"blond":.52}
    length = beard_lengths[key]
    beard = spring(head,"Swing_Beard",(0,.165,.36),length,1.18 if key=="oldsly" else 1)
    wide = {"happy":.305,"topknot":.308,"oldsly":.258,"blond":.267}[key]
    for i in range(17):
        u=(i-8)/8
        k=abs(u)
        y=-length*(.59-.31*k)
        z=.008+.025*math.cos(i*1.9)
        sweep("Overlapping beard lock",beard,[(u*wide,.089-.12*(1-k),-.09-.069*k,.057),
              (u*wide*.91,-.059-k*.029,.02+z-.065*k,.088-.022*k),
              (u*wide*.69,y*.58,.065+z,.079-.033*k),
              (u*wide*.47+.009*math.sin(i),y,.032+z,.013)],hair[(i*17)%3],squash=.65,flute=.24,steps=5,sides=13)
    for i in range(11):
        u=(i-5)/5
        k=abs(u)
        reach=length*(.69-.27*k)
        sweep("Foremost tapered beard lock",beard,[(u*wide*.84,-.049,.049-.025*k,.036),
              (u*wide*.85,-.158,.093-.025*k,.058-.018*k),
              (u*wide*.66,-reach*.73,.104+.007*math.sin(i),.048),
              (u*wide*.51+.019*math.cos(i),-reach,.046,.006)],
              hair[1+i%3],squash=.58,flute=.23,steps=5,sides=12)
    if key=="happy":
        strands=[(-.207,.51,.063),(0,.66,.072),(.207,.52,.063)]
    elif key=="topknot":
        strands=[(-.215,.46,.060),(.216,.48,.062)]
    elif key=="oldsly":
        strands=[(.026,.73,.076)]
    else:
        strands=[(-.126,.511,.066),(.126,.554,.062)]
    for x, extent,r in strands:
        sign=1 if x>=0 else -1
        braid(beard,"Three-strand beard braid",[(x,-.066,.085,r*.84),
              (x*1.13,-extent*.36,.126,r),(x*.99,-extent*.57,.143,r*.89),
              (x+sign*.025,-extent*.77,.129,r*.83),(x+sign*.045,-extent,.12,r*.055)],hair,metal)

    for s in (-1,1):
        stache = spring(head,"Swing_Moustache"+("L" if s<0 else "R"),(s*.026,.228,.361),.19,.46)
        for i in range(5):
            end = .232 if key in ("happy","oldsly") else .201
            droop = -.127 if key=="topknot" else (-.028 if key=="happy" else -.062)
            sweep("Carved moustache",stache,[(0,-.016+i*.012,.008,.023),
                  (s*.061,-.026+i*.01,.042,.048-i*.005),
                  (s*.142,-.063+i*.012,.025,.033),
                  (s*end,droop+i*.005,-.055,.004)],hair[1+i%3],squash=.68,flute=.22,sides=12)

    full=key=="happy"
    crest= {"happy":.264,"topknot":.26,"oldsly":.115,"blond":.193}[key]
    if full or key=="topknot":
        loft("Sculpted hair cap",head,(0,0,0),[(.311 if full else .371,.27,.226,-.087),(.442,.292,.251,-.04),
             (.55,.241,.224,-.022),(.614,.173,.175,-.032),(.657,.031,.049,-.059)],
             hair[0],"hair",sides=24)
    for i in range(13 if full or key=="topknot" else 9):
        count=12 if full or key=="topknot" else 8
        u=(i-count/2)/(count/2)
        k=abs(u)
        height={"happy":.684,"topknot":.665,"oldsly":.714,"blond":.739}[key]
        front=.219-k*.102
        wave=.016*math.sin(i*2.39)
        tuft=spring(head,"Swing_Crest"+str(i),(u*crest,.454-.063*k+wave,front),.31,.58)
        sweep("Chiseled swept-back hair",tuft,[(0,0,-.012,.030),(-u*.039+.019,.112,.009,.051-.010*k),
              (-u*.039+.043,height-.438-.065*k+wave,-.113,.068-.021*k),
              (-u*.069+.031,height-.46-.104*k,-.285,.055),
              (-u*.095+.014,.045-.100*k,-.425,.004)],hair[1+i%3],squash=.85,flute=.23,steps=6,sides=13)
    if full:
        back=spring(head,"Swing_BackMane",(0,.465,-.235),.62,1.11)
        for i in range(15):
            u=(i-7)/7
            a=abs(u)
            wave=.023*math.cos(i*2.2)
            sweep("Layered back mane",back,[(u*.21,.104-.08*a,.021,.043),
                  (u*.274+wave,-.056,-.068,.083-.018*a),(u*.33-wave,-.232,-.117,.091-.034*a),
                  (u*.35+wave,-.411+.09*a,-.165,.068),(u*.37-wave,-.579+.13*a+wave,-.178,.008)],
                  hair[i%4],squash=.67,flute=.24,steps=5,sides=13)
        for s in (-1,1):
            for i in range(3):
                sweep("Temple curls",head,[(s*(.22+i*.017),.494-i*.026,.102,.047),
                      (s*(.288+i*.008),.366,.112-i*.04,.051),
                      (s*(.307+i*.011),.183,.061-i*.065,.04),(s*(.32+i*.01),.125,-.022-i*.051,.006)],
                      hair[i+1],squash=.73)
    if key in ("topknot","oldsly"):
        base=.555 if key=="topknot" else .40
        tail=spring(head,"Swing_BackBraid",(0,base,-.257),.84 if key=="oldsly" else .67,1.18)
        if key=="topknot":
            oval("Knotted topknot",head,(0,.643,-.219),(.134,.113,.133),hair[1],"hair",.83)
            for i in range(5):
                theta=i*TAU/5
                sweep("Wrapped knot section",head,[(.087*math.cos(theta),.572,-.233+.10*math.sin(theta),.033),
                    (.115*math.cos(theta+.78),.651,-.222+.102*math.sin(theta+.78),.047),
                    (.047*math.cos(theta+1.6),.733,-.231+.067*math.sin(theta+1.6),.019)],hair[1+i%3],squash=.76)
            band("Topknot binding",head,(0,.584,-.258),.109,.099,.046,metal,"metal")
        l=.76 if key=="oldsly" else .59
        braid(tail,"Braided nape ponytail",[(0,.01,.007,.079),(.019,-.18,-.066,.083),
              (.058,-l*.58,-.115,.072),(.053,-l*.84,-.144,.054),(.086,-l,-.147,.005)],hair,metal)


def build(key,look):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATERIALS.clear()
    RNG.seed(737)
    root=pivot(look["name"])
    # Blender's axes for scale follow the same mapping as the points.
    x,y,z=look["build"]
    root.scale=(x,z,y)
    pelvis=pivot("Pelvis",root,(0,.935,.005))
    body=pivot("Chest",pelvis)
    head=pivot("Head",body,(0,.828,-.031))
    dress_torso(body,key,look)
    arms(body,key,look)
    legs(root,look)
    face(head,key,look)
    hairdo(head,key,look)
    path=OUT/(key+".glb")
    bpy.ops.export_scene.gltf(filepath=str(path),export_format="GLB",export_extras=True,
                              export_texcoords=False,export_animations=False)
    print(f"{look['name']}: {len(bpy.data.objects)} objects, {path.stat().st_size:,} bytes")


for key, look in LOOKS.items():
    build(key, look)


