"""Bake damaged tiles from the game's intact masonry. Run from project root with
Python, NumPy, SciPy and Shapely 2.1 after regenerating the intact GLBs.
Keep all nine moving chunks. No changes to floor triggers or puzzle data.
"""
import ast, copy, json, math, random, struct
from collections import defaultdict
from pathlib import Path
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from shapely import Polygon, Point, MultiPoint, box, LineString, constrained_delaunay_triangles, get_parts, union_all
from shapely.geometry.polygon import orient

ROOT = Path("assets/models")
source = ast.parse(Path("tools/asset_forge/builds/dungeon_orrin.py").read_text(encoding="utf8"))
echo = next(ast.literal_eval(x.value) for x in source.body if isinstance(x, ast.Assign)
            and getattr(x.targets[0], "id", "") == "ORRIN_BRICK_OUTLINES")


def parts(family):
    blob = (ROOT / "build" / ("floor__"+family+".glb")).read_bytes()
    end = 20 + struct.unpack_from("<I",blob,12)[0]
    gl = json.loads(blob[20:end])
    def view(i):
        v = gl["bufferViews"][i]
        start = end+8+v.get("byteOffset",0)
        return blob[start:start+v["byteLength"]]
    def arr(i,n):
        a = gl["accessors"][i]
        dtype = {5123:"<u2",5125:"<u4",5126:"<f4"}[a["componentType"]]
        return np.frombuffer(view(a["bufferView"]),dtype,n*a["count"],a.get("byteOffset",0)).reshape(-1,n)
    stones = []
    for prim in gl["meshes"][0]["primitives"]:
        attrs = prim["attributes"]
        data = np.hstack([arr(attrs[k],n) for k,n in [("POSITION",3),("NORMAL",3),("TEXCOORD_0",2)]])
        idx = arr(prim["indices"],1).reshape(-1,3)
        # Connect by position across UV and hard-normal seams.
        xyz,rev = np.unique(data[:,:3].round(4),axis=0,return_inverse=True)
        t = rev.ravel()[idx]
        graph = coo_matrix((np.ones(t.size),(t.ravel(),t[:,[1,2,0]].ravel())),shape=(len(xyz),len(xyz)))
        n,lab = connected_components(graph,directed=False)
        for i in range(n):
            tri = data[idx[lab[t[:,0]]==i]].reshape(-1,8)
            if tri.size: stones.append((prim["material"],tri))
    return gl,[view(i["bufferView"]) for i in gl["images"]],stones


def write(name,src,images,chunks):
    gl = {k:copy.deepcopy(src[k]) for k in ("asset","materials","textures","images","samplers")}
    gl.update(scene=0,scenes=[dict(nodes=list(range(9)))],nodes=[],meshes=[],accessors=[],bufferViews=[])
    data = bytearray()
    def add(block):
        data.extend(bytes(-len(data)%4))
        gl["bufferViews"].append(dict(buffer=0,byteOffset=len(data),byteLength=len(block)))
        data.extend(block)
        return len(gl["bufferViews"])-1
    def acc(a,scalar=False):
        desc = dict(bufferView=add(a.astype("<u4" if scalar else "<f4").tobytes()),
                    componentType=5125 if scalar else 5126,count=len(a),
                    type="SCALAR" if scalar else "VEC"+str(a.shape[1]))
        if not scalar:
            desc.update(min=a.astype("f").min(0).tolist(),max=a.astype("f").max(0).tolist())
        gl["accessors"].append(desc)
        return len(gl["accessors"])-1
    for img,block in zip(gl["images"],images):
        img["bufferView"]=add(block)
    for i,chunk in enumerate(chunks):
        assert chunk,(name,i)
        gl["nodes"].append(dict(mesh=i,name=f"chunk_{i}"))
        prims=[]
        for mat,groups in sorted(chunk.items()):
            a,idx=np.unique(np.vstack(groups).astype("f"),axis=0,return_inverse=True)
            attrs=dict(POSITION=acc(a[:,:3]),NORMAL=acc(a[:,3:6]),TEXCOORD_0=acc(a[:,6:]))
            prims.append(dict(material=mat,indices=acc(idx.ravel(),True),attributes=attrs))
        gl["meshes"].append(dict(name=f"chunk_{i}",primitives=prims))
    data.extend(bytes(-len(data)%4))
    gl["buffers"]=[dict(byteLength=len(data))]
    j=json.dumps(gl,separators=(",",":")).encode()
    j+=b" "*(-len(j)%4)
    header=struct.pack("<4sIII4s",b"glTF",2,28+len(j)+len(data),len(j),b"JSON")
    (ROOT/"dungeon"/(name+".glb")).write_bytes(header+j+struct.pack("<I4s",len(data),b"BIN\0")+data)
    print(name,sum(len(c) for c in chunks),"materials across 9 chunks")


def sculpt(poly,low,high,bevel,slant,seed):
    # Cap the split stones, with the cut sides picking up their own highlights.
    poly=orient(poly,sign=1)
    cx,cz=poly.centroid.coords[0]
    tris=[]
    def vert(p,y):
        x,z=p
        return [x,y+slant*(x-cx+.54*(z-cz)),z]
    def face(a,b,c):
        v=np.array([a,b,c])
        n=np.cross(v[1]-v[0],v[2]-v[0])
        mag=np.linalg.norm(n)
        if mag<1e-8:return
        n/=mag
        uv=v[:,[[2,1],[0,2],[0,1]][np.argmax(np.abs(n))]]*1.51+seed
        tris.append(np.column_stack([v,np.tile(n,(3,1)),uv]))
    inset=poly.buffer(-bevel,join_style="mitre")
    if inset.geom_type!="Polygon" or inset.is_empty or len(inset.exterior.coords)!=len(poly.exterior.coords):
        inset=poly
    for cap,y,top in [(inset,high,True),(poly,low,False)]:
        for t in constrained_delaunay_triangles(cap).geoms:
            pts=[vert(q,y) for q in list(orient(t,sign=-1 if top else 1).exterior.coords)[:3]]
            face(*pts)
    for ring in [poly.exterior,*poly.interiors]:
        for a,b in zip(ring.coords,ring.coords[1:]):
            def inner(p):
                if inset is poly or ring!=poly.exterior:return p
                return min(inset.exterior.coords,key=lambda q:math.dist(p,q))
            h=high-bevel*.75 if inset is not poly else high
            l,r=vert(a,low),vert(b,low)
            m,n=vert(a,h),vert(b,h)
            face(l,m,n);face(l,n,r)
            if h<high:
                u,v=vert(inner(a),high),vert(inner(b),high)
                face(m,u,v);face(m,v,n)
    return np.vstack(tris)


def bake(name,outline,cracks=()):
    brick="brick" in name or "echo" in name
    src,images,stones=parts("clay_brick" if brick else "cut_stone")
    rng=random.Random(42)
    hole=Polygon(outline)
    if "broken" in name:
        hole=hole.buffer(.065,join_style="bevel")
    # Break up long cut planes. Separate small nicks expose the layer below.
    nicks=[]
    for i in range(17):
        x,z=hole.exterior.interpolate((i+.25)/17,normalized=True).coords[0]
        nicks.append(Point(x,z).buffer(rng.uniform(.023,.069),quad_segs=1))
    hole=union_all([hole,*nicks]).simplify(.008)
    damage=union_all([hole]+[LineString(c).buffer(.012,join_style="mitre") for c in cracks])
    chunks=[defaultdict(list) for _ in range(9)]
    def place(mat,tri):
        x,z=tri[:,[0,2]].mean(0)
        i=int(np.searchsorted([-.33,.33],z)*3+np.searchsorted([-.33,.33],x))
        chunks[i][mat].append(tri)
    for m,tri in stones:
        label=src["materials"][m]["name"]
        if label.startswith("hbcopper"):continue
        poly=MultiPoint(tri[:,[0,2]]).convex_hull
        lo,hi=tri[:,1].min(),tri[:,1].max()
        core=label in ("hbmortar_a","greystone_dark")
        wood=label in ("wood_dark","hbtimber_a")
        if poly.disjoint(damage) and not core and not wood:
            place(m,tri)
            continue
        cut=poly.difference(damage.buffer(.035 if core else -.07 if wood else .003,join_style="mitre"))
        if core:
            edges=[-1,-.33,.33,1]
            for i in range(9):
                x,z=i%3,i//3
                for part in get_parts(cut.intersection(box(edges[x],edges[z],edges[x+1],edges[z+1]))):
                    if part.area>.001:
                        chunks[i][m].append(sculpt(part.simplify(.004),lo,hi,0,0,.13))
            continue
        for p in get_parts(cut):
            if p.area<(.006 if brick else .011) or p.buffer(-.018).is_empty:continue
            p=p.simplify(.009)
            place(m,sculpt(p,lo,hi if wood else hi-rng.uniform(0,.006),
                           .009 if brick else .014,0 if wood else rng.uniform(-.026,.026),rng.random()))
    # A splinter of the surviving bearer falls last even on the widest tear.
    if not chunks[4]:
        left=min(hole.exterior.coords,key=lambda q:q[0])
        x,z=left
        splinter=Polygon([(x-.08,z-.05),(x-.08,z+.06),(-.09,z*.38),(-.25,z*.52),(-.12,z*.34-.055)])
        chunks[4][14 if brick else 5].append(sculpt(splinter.buffer(0),.047,.119,.006,.04,.2))
    # Small clusters on the lip, with long shards pointing along different faults.
    # Keep these on the moving mesh, so nothing floats after a collapse.
    centers=[]
    for _ in range(200):
        x,z=rng.uniform(-.8,.8),rng.uniform(-.8,.8)
        if not .085<damage.distance(Point(x,z))<.19:continue
        if any(math.hypot(x-a,z-b)<.41 for a,b in centers):continue
        centers.append((x,z))
        if len(centers)==(6 if "broken" in name else 4):break
    for x,z in centers:
        angle=rng.random()*math.tau
        for j in range(5):
            a=angle+j*1.55
            dx,dz=math.cos(a),math.sin(a)
            r=[.091,.055,.043,.029,.022][j]
            cx=x+dx*(.11 if j else 0)
            cz=z+dz*(.11 if j else 0)
            if damage.distance(Point(cx,cz))<r*.55:continue
            pts=[(-1,-.44),(.34,-.66),(1,.06),(.68,.53),(-.58,.64),(-.93,.23)]
            chip=Polygon([(cx+r*(u*dx-v*dz),cz+r*(u*dz+v*dx)) for u,v in pts])
            m=rng.choice([6,8,10,12,13] if brick else [0,1,2,3,4])
            place(m,sculpt(chip,.228,.25+r*.53,r*.25,rng.uniform(-.19,.19),rng.random()))
    write(name,src,images,chunks)


if __name__=="__main__":
    bake("floor_crumbling_brick",[(-.72,-.17),(-.43,-.29),(-.54,-.51),(-.31,-.66),
        (.08,-.28),(.29,-.45),(.57,-.15),(.44,.02),(.69,.28),(.39,.6),(.11,.32),
        (-.15,.58),(-.34,.4),(-.19,.24),(-.43,.1),(-.55,.16)])
    bake("floor_broken_flagstone",[(-.83,.21),(-.43,-.11),(-.54,-.32),(-.21,-.27),
        (.09,-.67),(.43,-.52),(.36,-.28),(.72,-.13),(.41,.09),(.51,.38),
        (.15,.33),(-.07,.74),(-.24,.39),(-.4,.48),(-.37,.23)],
        [[(-.42,-.23),(-.69,-.49),(-.65,-.57),(-.91,-.85)],[(.34,.22),(.69,.55),(.67,.63),(.94,.79)]])
    bake("floor_crumbling_flagstone",[(-.54,-.44),(-.18,-.32),(-.05,-.49),(.14,-.16),
        (.49,-.28),(.27,.08),(.63,.46),(.16,.32),(-.03,.52),(-.12,.25),(-.47,.37),(-.26,.03)],
        [[(-.38,-.31),(-.58,-.61),(-.76,-.63),(-.81,-.92)],[(.28,-.16),(.58,-.48),(.65,-.44),(.89,-.68)],
         [(-.14,.21),(-.45,.51),(-.42,.64),(-.63,.9)],[(.39,.32),(.71,.68),(.86,.71)]])
    for i,points in enumerate(echo,1):
        bake(f"floor_orrin_echo_{i}",points)
