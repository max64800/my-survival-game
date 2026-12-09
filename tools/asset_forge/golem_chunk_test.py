"""F1305 test: stone chunks built the 'pro' way (research report: Quality 3D monster pipeline),
assembled into a golem FIST so the owner can judge a real piece of the monster.

Per chunk (all by script, headless Blender):
  1. Low-poly block chopped by flat plane cuts (big corner cuts, edge cuts, chips) + 1-step chamfer.
  2. High-detail copy: bevelled, voxel remeshed, then sculpt-like passes:
       - flat chip scoops on the edges (little planar facets, like chisel hits)
       - shallow dents on the faces
       - 0-3 hand-placed cracks (wobbly lines that taper out), deep V
       - gentle broad bumps
  3. Bake high -> low: tangent normal, object normal (painted light), masks via emission bakes.
  4. 'Hand paint' with numpy: height gradient (whole fist), painted key light, AO, worn light edges,
     fresh light chips, dark/light speckles, dark cracks with an ember core.
  5. Renders: fist 3/4, side, top-ish, close-up + flat black silhouette.

Run:  blender -b -P tools/asset_forge/golem_chunk_test.py -- <out_dir>
"""
import bpy, bmesh, math, random, sys, os
import numpy as np
from mathutils import Vector, noise, kdtree

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = argv[0] if argv else os.path.abspath("chunk_out")
SIL = "sil" in argv[1:]  # silhouette-only: low polys + flat black renders, no bake
os.makedirs(OUT, exist_ok=True)

for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.device = 'CPU'
scene.cycles.samples = 16

# whole-assembly height range (for the top-light / bottom-dark gradient)
GZ0, GZ1 = -0.30, 0.62


def link(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


def cut(bm, co, no):
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no, clear_outer=True)
    bnd = [e for e in bm.edges if e.is_boundary]
    if bnd:
        bmesh.ops.holes_fill(bm, edges=bnd, sides=0)


def sstep(e0, e1, x):
    t = min(1.0, max(0.0, (x - e0) / (e1 - e0 + 1e-9)))
    return t * t * (3 - 2 * t)


def support(bm, n, c):
    return max((v.co - c).dot(n) for v in bm.verts)


# ------------------------------------------------------------------ materials shared by every chunk
hmat = bpy.data.materials.new("hmat")
hn, hl = hmat.node_tree.nodes, hmat.node_tree.links
hn.clear()
h_out = hn.new("ShaderNodeOutputMaterial")
h_em = hn.new("ShaderNodeEmission")
h_attr = hn.new("ShaderNodeVertexColor")
h_ao = hn.new("ShaderNodeAmbientOcclusion")
h_ao.only_local = True
h_ao.samples = 32
h_ao.inputs["Distance"].default_value = 0.06
h_sep = hn.new("ShaderNodeSeparateColor")
h_comb = hn.new("ShaderNodeCombineColor")
hl.new(h_em.outputs[0], h_out.inputs["Surface"])


def emit_mask(name):
    h_attr.layer_name = name
    for l in list(h_em.inputs["Color"].links):
        hl.remove(l)
    if name == "mask_a":  # R convexity, G local AO, B crack
        hl.new(h_attr.outputs["Color"], h_sep.inputs[0])
        hl.new(h_sep.outputs[0], h_comb.inputs[0])
        hl.new(h_ao.outputs["AO"], h_comb.inputs[1])
        hl.new(h_sep.outputs[2], h_comb.inputs[2])
        hl.new(h_comb.outputs[0], h_em.inputs["Color"])
    else:
        hl.new(h_attr.outputs["Color"], h_em.inputs["Color"])


def c3(*rgb):
    return np.array(rgb, dtype=np.float32) / 255.0


STONE = dict(lo=c3(100, 62, 42), hi=c3(180, 126, 88), speck=c3(214, 182, 150), chip=c3(200, 150, 112),
             edge=c3(228, 196, 160))
IRON = dict(lo=c3(52, 36, 30), hi=c3(104, 70, 52), rust=c3(150, 74, 36), speck=c3(170, 120, 90),
            chip=c3(150, 110, 84), edge=c3(196, 160, 128), edge_amt=0.85, rough=0.55)

L_DIR = np.array([-0.35, -0.55, 0.76], dtype=np.float32)
L_DIR /= np.linalg.norm(L_DIR)


def make_chunk(name, seed, size, loc, res=1024, cracks=2, chips=1.0, pal=None, build=None, dents=0,
               rot=(0, 0, 0), round_=0.0, env=None):
    """rot: degrees (XYZ) the carved stone is turned about its centre. round_: 0 = blocky chisel cuts,
    1 = pillow-like (many shallow facets + soft bevel), for finger and knuckle stones.
    env: (centre, radii, inset) shared rounded shell: the stone is trimmed by flat cuts tangent to one
    ellipsoid, so all the stones of a fist together make one round lump. Different insets per row keep
    overlapping stones' cut faces >= 1 cm apart (no shimmer)."""
    pal = pal or STONE
    rnd = random.Random(seed)
    C = Vector(loc)
    sx, sy, sz = size
    scale = min(size) / 0.36

    def jit(v, a):
        return (v + Vector((rnd.uniform(-a, a), rnd.uniform(-a, a), rnd.uniform(-a, a)))).normalized()

    # ---- 1. carved low poly
    if build is not None:
        bm = build(rnd)
    else:
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co = C + Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
        for ax in (-1, 1):
            for ay in (-1, 1):
                for az in (-1, 1):
                    n = jit(Vector((ax * 1.0, ay * 1.0, az * 0.9)), 0.45)
                    cut(bm, C + n * support(bm, n, C) * rnd.uniform(0.64, 0.80), n)
        for a, b in ((0, 1), (0, 2), (1, 2)):
            for s1 in (-1, 1):
                for s2 in (-1, 1):
                    d = [0.0, 0.0, 0.0]
                    d[a], d[b] = s1, s2
                    n = jit(Vector(d), 0.35)
                    cut(bm, C + n * support(bm, n, C) * rnd.uniform(0.86, 0.94), n)
        for _ in range(5):
            n = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.6, 1))).normalized()
            cut(bm, C + n * support(bm, n, C) * rnd.uniform(0.95, 0.975), n)
        for _ in range(int(round_ * 16)):  # extra shallow facets: rounds the stone into a pillow
            n = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))).normalized()
            cut(bm, C + n * support(bm, n, C) * rnd.uniform(0.93, 0.965), n)
        if any(rot):
            from mathutils import Euler
            M = Euler([math.radians(a) for a in rot], 'XYZ').to_matrix()
            bmesh.ops.rotate(bm, cent=C, matrix=M, verts=bm.verts[:])
        if env is not None:
            EC, ER = Vector(env[0]), Vector(env[1]) - Vector((env[2],) * 3)
            ztop = env[3] if len(env) > 3 else 0.35
            nf = 40
            for k in range(nf):  # fibonacci directions, skip the top (it meets the wrist band)
                zz = 1 - 2 * (k + 0.5) / nf
                if zz > ztop:
                    continue
                rr, ph = math.sqrt(1 - zz * zz), k * 2.39996
                u = Vector((rr * math.cos(ph), rr * math.sin(ph), zz))
                P = EC + Vector((ER.x * u.x, ER.y * u.y, ER.z * u.z))
                n = Vector((u.x / ER.x, u.y / ER.y, u.z / ER.z)).normalized()
                if support(bm, n, P) > 0:
                    cut(bm, P, n)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(1.0), verts=bm.verts[:], edges=bm.edges[:])
    carved = bm.copy()

    sharp = [e for e in bm.edges if e.calc_face_angle(0) > math.radians(25)]
    bmesh.ops.bevel(bm, geom=sharp, offset=0.010 * scale, segments=1, affect='EDGES', clamp_overlap=True)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    low = link(name + "_low", bm)
    for p in low.data.polygons:
        p.use_smooth = True
    if SIL:
        carved.free()
        return low

    # ---- 2. high detail
    sharp = [e for e in carved.edges if e.calc_face_angle(0) > math.radians(25)]
    bmesh.ops.bevel(carved, geom=sharp, offset=0.032 * scale * (1.0 + 0.8 * round_), segments=5, profile=0.55,
                    affect='EDGES', clamp_overlap=True)
    hi0 = link("hi0", carved)
    rm = hi0.modifiers.new("rm", 'REMESH')
    rm.mode = 'VOXEL'
    rm.voxel_size = 0.0032
    dg = bpy.context.evaluated_depsgraph_get()
    hme = bpy.data.meshes.new_from_object(hi0.evaluated_get(dg))
    bpy.data.objects.remove(hi0)
    hb = bmesh.new()
    hb.from_mesh(hme)
    bpy.data.meshes.remove(hme)
    hb.normal_update()
    verts = hb.verts[:]
    N = len(verts)

    def convexity():
        out = []
        for v in verts:
            nbs = [e.other_vert(v).co for e in v.link_edges]
            Lm = sum((q - v.co).length for q in nbs) / max(1, len(nbs)) + 1e-9
            out.append(-sum(v.normal.dot(q - v.co) for q in nbs) / max(1, len(nbs)) / Lm)
        for _ in range(3):
            out = [0.5 * out[v.index] + 0.5 * sum(out[e.other_vert(v).index] for e in v.link_edges)
                   / max(1, len(v.link_edges)) for v in verts]
        return out

    kd = kdtree.KDTree(N)
    for v in verts:
        kd.insert(v.co, v.index)
    kd.balance()

    conv0 = convexity()
    thr = sorted(conv0)[int(N * 0.95)]
    edge_vs = [v for v in verts if conv0[v.index] > thr]
    chipm = [0.0] * N
    # chip scoops: flat facets bitten out of edges
    for _ in range(int(16 * chips * scale + 1)):
        v0 = rnd.choice(edge_vs)
        P, nP = v0.co.copy(), v0.normal.copy()
        r = rnd.uniform(0.02, 0.055) * scale
        depth = rnd.uniform(0.12, 0.26) * r
        nc = jit(nP, 0.55)
        Q = P - nP * depth
        for co, idx, dist in kd.find_range(P, r):
            v = verts[idx]
            s = (v.co - Q).dot(nc)
            if s > 0:
                w = 1.0 - sstep(0.85 * r, r, dist)
                v.co -= nc * s * w
                chipm[idx] = max(chipm[idx], w)
    # shallow dents on faces
    for _ in range(dents):  # hammer dents (metal only; on stone they read as moon craters)
        v0 = rnd.choice(verts)
        P, nP = v0.co.copy(), v0.normal.copy()
        r = rnd.uniform(0.012, 0.03)
        depth = rnd.uniform(0.0015, 0.0035)
        for co, idx, dist in kd.find_range(P, r):
            f = 1.0 - (dist / r) ** 2
            verts[idx].co -= nP * depth * f * f
    # hand-placed cracks: wobbly line across the surface, tapering out
    crack = [0.0] * N
    for _ in range(cracks):
        v0 = rnd.choice(verts)
        P0, nP = v0.co.copy(), v0.normal.copy()
        t = jit(Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))), 0.0)
        pn = nP.cross(t).normalized()
        Lc = rnd.uniform(0.18, 0.32) * max(scale, 0.6)
        o = Vector((rnd.uniform(0, 50), rnd.uniform(0, 50), rnd.uniform(0, 50)))
        for co, idx, dist in kd.find_range(P0, Lc):
            v = verts[idx]
            if (v.co - P0).dot(nP) < -0.06 * scale:  # stay on this side of the stone
                continue
            q = v.co + o
            dd = (v.co - P0).dot(pn) + noise.noise(q * 16.0) * 0.014 + noise.noise(q * 48.0) * 0.004
            taper = 1.0 - sstep(0.45 * Lc, Lc, dist)
            wdt = 0.0075 * taper + 1e-4
            c = max(0.0, 1.0 - abs(dd) / wdt) * taper
            crack[idx] = max(crack[idx], c)
    off = Vector((seed * 3.1, seed * 1.7, seed * 2.3))
    for v in verts:
        p = v.co + off
        disp = noise.noise(p * 3.0) * 0.004 + noise.noise(p * 13.0) * 0.0012
        disp -= crack[v.index] * 0.014
        v.co += v.normal * disp
    hb.normal_update()
    conv = convexity()

    la = hb.verts.layers.float_color.new("mask_a")
    lb = hb.verts.layers.float_color.new("mask_b")
    lc = hb.verts.layers.float_color.new("mask_c")
    for v in hb.verts:  # adding layers invalidates old BMVert refs
        p = v.co + off
        k = max(0.0, min(1.0, 0.5 + conv[v.index] * 6.0))
        v[la] = (k, 0.0, crack[v.index], 1.0)
        h = (v.co.z - GZ0) / (GZ1 - GZ0)
        v[lb] = (h, 0.5 + 0.5 * noise.noise(p * 4.0), 0.5 + 0.5 * noise.noise(p * 14.0 + Vector((9, 1, 4))), 1.0)
        sd = sstep(0.38, 0.62, noise.noise(p * 75.0))
        sl = sstep(0.42, 0.66, noise.noise(p * 60.0 + Vector((3, 7, 1))))
        v[lc] = (sd, sl, chipm[v.index], 1.0)
    high = link(name + "_high", hb)
    high.data.materials.append(hmat)
    for p in high.data.polygons:
        p.use_smooth = True

    # ---- 3. bake
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active = low
    low.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.015)
    bpy.ops.object.mode_set(mode='OBJECT')
    lmat = bpy.data.materials.new(name + "_mat")
    ln = lmat.node_tree.nodes
    ln.clear()
    img_node = ln.new("ShaderNodeTexImage")
    low.data.materials.append(lmat)

    def bake(tag, btype, **kw):
        img = bpy.data.images.new(name + tag, res, res, alpha=False, float_buffer=False)
        img.colorspace_settings.name = 'Non-Color'
        img_node.image = img
        ln.active = img_node
        bpy.ops.object.select_all(action='DESELECT')
        high.select_set(True)
        low.select_set(True)
        bpy.context.view_layer.objects.active = low
        bpy.ops.object.bake(type=btype, use_selected_to_active=True, cage_extrusion=0.03,
                            max_ray_distance=0.08, margin=12, **kw)
        return img

    nrm_t = bake("_normal", 'NORMAL', normal_space='TANGENT')
    nrm_o = bake("_nobj", 'NORMAL', normal_space='OBJECT')
    emit_mask("mask_a"); mk_a = bake("_ma", 'EMIT')
    emit_mask("mask_b"); mk_b = bake("_mb", 'EMIT')
    emit_mask("mask_c"); mk_c = bake("_mc", 'EMIT')

    def arr(img):
        a = np.empty(res * res * 4, dtype=np.float32)
        img.pixels.foreach_get(a)
        return a.reshape(res, res, 4)[..., :3]

    # ---- 4. paint
    A, B, M, NO = arr(mk_a), arr(mk_b), arr(mk_c), arr(nrm_o) * 2.0 - 1.0
    convx, ao, crk = A[..., 0], A[..., 1], A[..., 2]
    height, n1, n2 = B[..., 0], B[..., 1], B[..., 2]
    spd, spl, chp = M[..., 0], M[..., 1], M[..., 2]

    def ss(e0, e1, x):
        t = np.clip((x - e0) / (e1 - e0 + 1e-9), 0, 1)
        return t * t * (3 - 2 * t)

    light = np.clip((NO * L_DIR).sum(-1), 0, 1)
    top = np.clip(NO[..., 2], 0, 1)
    lo_c, hi_c = pal['lo'], pal['hi']
    col = lo_c + (hi_c - lo_c) * (np.clip(height, 0, 1) ** 0.9)[..., None]
    col = col * (0.82 + 0.36 * n1[..., None]) * (0.90 + 0.20 * n2[..., None])
    col = col + c3(26, 4, -8) * (n1 - 0.5)[..., None]
    if 'rust' in pal:  # rust blotches
        rb = ss(0.45, 0.75, n1 * 0.7 + n2 * 0.5)
        col = col + (pal['rust'] - col) * (0.75 * rb)[..., None]
    col = col * (0.80 + 0.40 * light[..., None] + 0.12 * top[..., None])
    col = col * (0.60 + 0.40 * np.clip(ao, 0, 1))[..., None]
    # speckles
    col = col * (1.0 - 0.28 * spd)[..., None]
    col = col + (pal['speck'] - col) * (0.30 * spl)[..., None]
    # fresh chips: lighter, warmer
    col = col + (pal['chip'] - col) * (0.45 * chp)[..., None]
    # worn edges + hollows
    edge = ss(np.percentile(convx, 55), np.percentile(convx, 96), convx)
    col = col + (pal['edge'] - col) * (edge * pal.get('edge_amt', 0.72))[..., None]
    cav = ss(np.percentile(convx, 30), np.percentile(convx, 3), convx)
    col = col * (1.0 - 0.32 * cav)[..., None]
    # cracks
    cr = ss(0.05, 0.45, crk)
    col = col + (c3(30, 13, 9) - col) * cr[..., None]
    col = np.clip(col, 0, 1)
    glow = ss(0.40, 0.85, crk)[..., None] * c3(255, 120, 30)

    def to_img(tag, rgb, srgb=True):
        img = bpy.data.images.new(name + tag, res, res, alpha=False, float_buffer=False)
        if not srgb:
            img.colorspace_settings.name = 'Non-Color'
        rgba = np.concatenate([rgb, np.ones((res, res, 1), np.float32)], -1).astype(np.float32)
        img.pixels.foreach_set(rgba.ravel())
        img.filepath_raw = os.path.join(OUT, name + tag + ".png")
        img.file_format = 'PNG'
        img.save()
        return img

    alb = to_img("_albedo", col)
    emi = to_img("_emit", glow)
    nrm_t.filepath_raw = os.path.join(OUT, name + "_normal.png")
    nrm_t.file_format = 'PNG'
    nrm_t.save()

    # final look material
    ln.clear()
    o = ln.new("ShaderNodeOutputMaterial")
    bsdf = ln.new("ShaderNodeBsdfPrincipled")
    t_a = ln.new("ShaderNodeTexImage"); t_a.image = alb
    t_n = ln.new("ShaderNodeTexImage"); t_n.image = nrm_t
    t_e = ln.new("ShaderNodeTexImage"); t_e.image = emi
    nmap = ln.new("ShaderNodeNormalMap")
    ll = lmat.node_tree.links
    ll.new(t_a.outputs[0], bsdf.inputs["Base Color"])
    ll.new(t_n.outputs[0], nmap.inputs["Color"])
    ll.new(nmap.outputs[0], bsdf.inputs["Normal"])
    ll.new(t_e.outputs[0], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = 4.0
    bsdf.inputs["Roughness"].default_value = pal.get('rough', 0.85)
    ll.new(bsdf.outputs[0], o.inputs["Surface"])
    high.hide_render = True
    high.hide_set(True)
    print("CHUNK %s low_tris=%d high_verts=%d" % (name, len(low.data.polygons), N))
    return low


# ------------------------------------------------------------------ the fist (faces -Y, golem's left is -X)
# A clenched fist hanging at the end of the arm: big rounded back-of-hand stone, a row of 4 knuckle
# stones on the front, a second row folding down and under, a thumb lying across the front,
# and a narrower forearm above the wrist band (concept forge_golem_v2.png).
FX = (-0.213, -0.071, 0.071, 0.206)  # finger columns, index (thumb side, -X) to pinky
FW = (0.138, 0.138, 0.136, 0.126)    # ~4 mm seams between neighbours
ENV_C, ENV_R = (0.0, -0.01, -0.035), (0.315, 0.26, 0.245)  # the fist's rounded shell
parts = [
    # name, seed, size (x,y,z), centre, res, cracks, rot (deg), round, shell inset
    ("palm", 11, (0.56, 0.30, 0.46), (0.0, 0.065, 0.01), 1024, 2, (0, 0, 0), 0.6, (0.036, 0.95)),
    ("thumb_a", 25, (0.15, 0.20, 0.18), (-0.30, -0.09, -0.07), 512, 1, (20, 0, 0), 0.7, None),
    ("thumb_b", 26, (0.27, 0.13, 0.12), (-0.10, -0.272, -0.125), 512, 1, (15, 0, -8), 0.8, None),
    ("arm_a", 27, (0.20, 0.30, 0.38), (-0.094, 0.06, 0.43), 1024, 1, (0, 0, 0), 0.3, None),
    ("arm_b", 28, (0.19, 0.29, 0.36), (0.098, 0.07, 0.42), 1024, 1, (0, 0, 0), 0.3, None),
]
for i, (x, w) in enumerate(zip(FX, FW)):
    dz = 0.015 if i == 3 else 0.0  # pinky sits a little higher
    parts.append(("knuck%d" % i, 31 + i, (w, 0.22, 0.21), (x, -0.16, 0.05 + dz), 512, i % 2,
                  (-6, 0, 0), 0.8, -0.022))
    parts.append(("fold%d" % i, 41 + i, (w * 0.96, 0.21, 0.17), (x, -0.13, -0.135 + dz), 512, 0,
                  (28, 0, 0), 0.9, 0.012))
    parts.append(("tip%d" % i, 51 + i, (w * 0.88, 0.17, 0.12), (x, -0.01, -0.24 + dz), 256, 0,
                  (10, 0, 0), 0.9, 0.024))
for nm, sd, sz, c, rs, ncr, rt, rd, ei in parts:
    make_chunk(nm, sd, sz, c, rs, ncr, rot=rt, round_=rd,
               env=None if ei is None else (ENV_C, ENV_R) + (ei if isinstance(ei, tuple) else (ei,)))


def cross2(a, b):
    return a.x * b.y - a.y * b.x


def section_radii(obj, z, C2, angles):
    """Distance from C2 to the stone's outline at height z, for each angle (0 where no section)."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:],
                               plane_co=(0, 0, z), plane_no=(0, 0, 1))
    segs = [(e.verts[0].co.xy - C2, e.verts[1].co.xy - C2) for e in r['geom_cut']
            if isinstance(e, bmesh.types.BMEdge)]
    bm.free()
    out = []
    for th in angles:
        d = Vector((math.cos(th), math.sin(th)))
        best = 0.0
        for a, b in segs:
            e = b - a
            den = cross2(d, e)
            if abs(den) < 1e-9:
                continue
            sdist = cross2(a, e) / den
            t = cross2(a, d) / den
            if 0.0 <= t <= 1.0 and sdist > best:
                best = sdist
        out.append(best)
    return out


# ------------------------------------------------------------------ rusty iron wrist band with rivets
BZ, BH, NSEG = 0.26, 0.17, 24
BC = Vector((0.0, 0.06))
angs = [2 * math.pi * i / NSEG for i in range(NSEG)]
objs = [bpy.data.objects[n] for n in ("palm_low", "arm_a_low", "arm_b_low")]
rad = [0.0] * NSEG
for zz in (BZ - BH / 2, BZ - BH / 4, BZ, BZ + BH / 4, BZ + BH / 2):
    for ob in objs:
        rr = section_radii(ob, zz, BC, angs)
        rad = [max(x, y) for x, y in zip(rad, rr)]
# smooth the outline a little so the band reads as forged, not stone-shaped
rad = [0.25 * rad[i - 1] + 0.5 * rad[i] + 0.25 * rad[(i + 1) % NSEG] for i in range(NSEG)]
rad = [max(r, rad[i]) for i, r in enumerate([max(rad[i - 1], rad[i], rad[(i + 1) % NSEG]) for i in range(NSEG)])]


def band_build(rnd):
    from mathutils import Matrix
    bm = bmesh.new()
    rows = []
    for i, th in enumerate(angs):
        ro = rad[i] + 0.04 + rnd.uniform(-0.002, 0.002)
        ri = max(0.05, rad[i] - 0.03)
        dz = rnd.uniform(-0.003, 0.003)
        c, s_ = math.cos(th), math.sin(th)
        z0, z1 = BZ - BH / 2 + dz, BZ + BH / 2 + dz
        rows.append([bm.verts.new((BC.x + r_ * c, BC.y + r_ * s_, z)) for r_, z in
                     ((ro, z0), (ro, z1), (ri, z1), (ri, z0))])
    for i in range(NSEG):
        j = (i + 1) % NSEG
        for k in range(4):
            k2 = (k + 1) % 4
            bm.faces.new((rows[i][k], rows[j][k], rows[j][k2], rows[i][k2]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    for i in range(0, NSEG, 2):
        th = angs[i] + math.pi / NSEG
        rr = 0.5 * (rad[i] + rad[(i + 1) % NSEG]) + 0.036
        n = Vector((math.cos(th), math.sin(th), 0.0))
        P = Vector((BC.x, BC.y, BZ)) + n * rr
        M = Matrix.Translation(P) @ n.to_track_quat('Z', 'Y').to_matrix().to_4x4() @ Matrix.Diagonal((1, 1, 0.65, 1))
        bmesh.ops.create_uvsphere(bm, u_segments=7, v_segments=4, radius=0.034, matrix=M)
    return bm


make_chunk("band", 31, (0.5, 0.45, 0.13), (0, 0, BZ), 1024, cracks=0, chips=0.35, pal=IRON,
           build=band_build, dents=70)

# ember heart: glows through the seams between the stones
core_bm = bmesh.new()
bmesh.ops.create_icosphere(core_bm, subdivisions=3, radius=1.0)
for v in core_bm.verts:
    v.co = Vector((v.co.x * 0.022 + 0.003, v.co.y * 0.17, v.co.z * 0.15 + 0.43))
core = link("ember_core", core_bm)
cmat = bpy.data.materials.new("ember")
cn = cmat.node_tree.nodes
cn.clear()
ce = cn.new("ShaderNodeEmission")
ce.inputs[0].default_value = (1.0, 0.26, 0.03, 1)
ce.inputs[1].default_value = 1.6
co_ = cn.new("ShaderNodeOutputMaterial")
cmat.node_tree.links.new(ce.outputs[0], co_.inputs["Surface"])
core.data.materials.append(cmat)

# ------------------------------------------------------------------ renders
world = bpy.data.worlds.new("w")
scene.world = world
world.node_tree.nodes["Background"].inputs[0].default_value = (0.05, 0.05, 0.06, 1)


def sun(name, rot, e, col):
    d = bpy.data.lights.new(name, 'SUN')
    d.energy = e
    d.color = col
    d.angle = math.radians(3)
    ob = bpy.data.objects.new(name, d)
    ob.rotation_euler = [math.radians(a) for a in rot]
    scene.collection.objects.link(ob)


sun("key", (50, 0, -35), 3.5, (1.0, 0.92, 0.82))
sun("rim", (60, 0, 160), 2.5, (1.0, 0.55, 0.3))
sun("fill", (70, 0, 60), 0.6, (0.6, 0.7, 1.0))

cam_d = bpy.data.cameras.new("cam")
cam_d.lens = 55
cam = bpy.data.objects.new("cam", cam_d)
scene.collection.objects.link(cam)
scene.camera = cam
scene.render.resolution_x = scene.render.resolution_y = 1000
scene.cycles.samples = 64
scene.view_settings.view_transform = 'Standard'


def shoot(name, pos, target=(0, -0.05, 0.02)):
    cam.location = Vector(pos)
    d = Vector(target) - cam.location
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    scene.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)


if SIL:
    scene.render.engine = 'BLENDER_WORKBENCH'
    sh = scene.display.shading
    sh.light, sh.color_type, sh.single_color = 'FLAT', 'SINGLE', (0, 0, 0)
    sh.background_type, sh.background_color = 'VIEWPORT', (1, 1, 1)
    scene.render.resolution_x = scene.render.resolution_y = 500
    shoot("sil_front", (0.0, -2.1, 0.15), target=(0, 0, 0.1))
    shoot("sil_side", (-2.1, 0.0, 0.15), target=(0, 0, 0.1))
    shoot("sil_34", (1.15, -1.75, 0.65), target=(0, 0, 0.1))
    shoot("sil_under", (0.6, -1.6, -1.0), target=(0, 0, 0.0))
    sh.light, sh.single_color = 'STUDIO', (0.6, 0.45, 0.35)
    shoot("clay_34", (1.15, -1.75, 0.65), target=(0, 0, 0.1))
    shoot("clay_side", (-2.1, -0.3, 0.15), target=(0, 0, 0.1))
    print("FIST_DONE")
    sys.exit(0)
shoot("fist_34", (1.15, -1.75, 0.85))
shoot("fist_front", (0.0, -2.1, 0.35))
shoot("fist_side", (-2.0, -0.4, 0.5))
shoot("fist_close", (0.35, -0.85, 0.3), target=(-0.05, -0.25, 0.0))

scene.render.engine = 'BLENDER_WORKBENCH'
sh = scene.display.shading
sh.light = 'FLAT'
sh.color_type = 'SINGLE'
sh.single_color = (0, 0, 0)
sh.background_type = 'VIEWPORT'
sh.background_color = (1, 1, 1)
shoot("fist_silhouette", (1.15, -1.75, 0.85))
print("FIST_DONE")
