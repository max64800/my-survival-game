"""Stone kit (F1305): carved stones built the 'pro' way, for stone creatures like the Forge Golem.
Prototype and the owner-approved look: golem_chunk_test.py (the test fist, Dec 9).
Research: reports/Quality 3D monster pipeline.md (chopped planes + soft bevels + bake + painted light).

Per stone:
  1. Low poly (~350 tris): a box chopped by flat plane cuts (corners, edges, chips), optional extra shallow
     cuts (round_ = pillow-like), optional shared rounded shell (env) so many stones make one round shape.
  2. High copy: bevelled, voxel remeshed, chisel chips, hand-placed tapering cracks, bumps; masks as vertex colours.
Per group (one moving part of a creature):
  3. All its stones share ONE picture sheet (atlas): UVs packed together, each stone baked high -> low into it.
  4. 'Hand paint' with numpy: height gradient, painted key light, AO, worn edges, chips, speckles, dark cracks
     with an ember glow (emission sheet).
Iron (bands, straps, rings, chains) is made the same way with the IRON palette: low poly kept small.

Use (inside Blender, after creature_kit.reset()):
    import stone_kit as sk
    sk.setup(out_dir, gz=(0.0, 2.0))
    lows = [sk.stone("palm", 11, (0.5, 0.3, 0.4), (0, 0, 0), cracks=2, round_=0.6), ...]
    sk.bake_group("golem_arm", lows, 2048)
Rules: no two surfaces in one place (shell insets differ by >= 1 cm), golem faces -Y.
"""
import math
import os
import random

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector, kdtree, noise

SIL = [False]  # silhouette mode: low polys only, no high copy / bake
_st = {"out": None, "gz": (0.0, 2.0), "mirror": ()}
_chunks = {}  # low object name -> dict(low, high, pal, scale)


def setup(out_dir, gz=(0.0, 2.0), sil=False, mirror=()):
	"""Call once after creature_kit.reset(). gz = the creature's height range (top light, bottom dark).
	mirror: name prefixes of stones that get a mirror copy later (their copy darkens the joins it touches too)."""
	os.makedirs(out_dir, exist_ok=True)
	_st["out"], _st["gz"], _st["mirror"] = out_dir, gz, tuple(mirror)
	SIL[0] = sil
	_chunks.clear()
	scene = bpy.context.scene
	scene.render.engine = 'CYCLES'
	scene.cycles.device = 'CPU'
	scene.cycles.samples = 16
	_make_hmat()


def link(name, bm):
	me = bpy.data.meshes.new(name)
	bm.to_mesh(me)
	bm.free()
	ob = bpy.data.objects.new(name, me)
	bpy.context.scene.collection.objects.link(ob)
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


def c3(*rgb):
	return np.array(rgb, dtype=np.float32) / 255.0


STONE = dict(id=0, lo=c3(66, 40, 30), hi=c3(140, 92, 66), speck=c3(172, 138, 112), chip=c3(150, 106, 80),
             edge=c3(186, 146, 112), edge_amt=0.5, glow_seams=True)
IRON = dict(id=1, lo=c3(52, 36, 30), hi=c3(104, 70, 52), rust=c3(150, 74, 36), speck=c3(170, 120, 90),
            chip=c3(150, 110, 84), edge=c3(196, 160, 128), edge_amt=0.85, rough=0.55)
# F1315 (Chain Warden jailer): cloth and leather, painted the same way (no glow, soft edges)
QUILT = dict(id=2, lo=c3(78, 26, 20), hi=c3(150, 58, 40), speck=c3(170, 92, 66), chip=c3(120, 60, 44),
             edge=c3(186, 104, 78), edge_amt=0.35, rough=0.95, no_glow=True, specks=0.25)
WOOL = dict(id=3, lo=c3(26, 20, 18), hi=c3(66, 52, 44), speck=c3(84, 68, 56), chip=c3(64, 50, 42),
            edge=c3(98, 80, 66), edge_amt=0.3, rough=0.97, no_glow=True, specks=0.25)
LEATHER = dict(id=4, lo=c3(52, 30, 18), hi=c3(126, 78, 44), speck=c3(150, 104, 66), chip=c3(160, 116, 80),
               edge=c3(176, 128, 86), edge_amt=0.55, rough=0.7, rust=c3(84, 46, 24), no_glow=True, specks=0.25)
LINEN = dict(id=5, lo=c3(98, 78, 56), hi=c3(190, 162, 122), speck=c3(150, 120, 90), chip=c3(170, 140, 104),
             edge=c3(214, 190, 150), edge_amt=0.3, rough=0.95, no_glow=True, specks=0.25)
TROUSER = dict(id=6, lo=c3(36, 26, 22), hi=c3(96, 70, 54), speck=c3(116, 90, 70), chip=c3(90, 70, 54),
               edge=c3(124, 98, 78), edge_amt=0.3, rough=0.95, no_glow=True, specks=0.25)
PALS = (STONE, IRON, QUILT, WOOL, LEATHER, LINEN, TROUSER)
L_DIR = np.array([-0.35, -0.55, 0.76], dtype=np.float32)
L_DIR /= np.linalg.norm(L_DIR)


# ------------------------------------------------------------------ mask material of the high copies
_h = {}


def _make_hmat():
	hmat = bpy.data.materials.new("sk_hmat")
	hn, hl = hmat.node_tree.nodes, hmat.node_tree.links
	hn.clear()
	out = hn.new("ShaderNodeOutputMaterial")
	em = hn.new("ShaderNodeEmission")
	attr = hn.new("ShaderNodeVertexColor")
	ao = hn.new("ShaderNodeAmbientOcclusion")
	ao.only_local = True
	ao.samples = 32
	ao.inputs["Distance"].default_value = 0.06
	sep = hn.new("ShaderNodeSeparateColor")
	comb = hn.new("ShaderNodeCombineColor")
	hl.new(em.outputs[0], out.inputs["Surface"])
	_h.update(mat=hmat, em=em, attr=attr, ao=ao, sep=sep, comb=comb, links=hl)


def _emit_mask(name):
	h = _h
	h["attr"].layer_name = name
	hl = h["links"]
	for lk in list(h["em"].inputs["Color"].links):
		hl.remove(lk)
	if name == "mask_a":  # R convexity, G local AO, B crack
		hl.new(h["attr"].outputs["Color"], h["sep"].inputs[0])
		hl.new(h["sep"].outputs[0], h["comb"].inputs[0])
		hl.new(h["ao"].outputs["AO"], h["comb"].inputs[1])
		hl.new(h["sep"].outputs[2], h["comb"].inputs[2])
		hl.new(h["comb"].outputs[0], h["em"].inputs["Color"])
	else:
		hl.new(h["attr"].outputs["Color"], h["em"].inputs["Color"])


# ------------------------------------------------------------------ one stone (or iron piece)
def shell_cut(bm, env):
	"""Trim by flat cuts tangent to an ellipsoid: env = (centre, radii, inset[, ztop])."""
	EC, ER = Vector(env[0]), Vector(env[1]) - Vector((env[2],) * 3)
	ztop = env[3] if len(env) > 3 else 0.35
	nf = 40
	for k in range(nf):  # fibonacci directions; skip those above ztop (e.g. where a fist meets the band)
		zz = 1 - 2 * (k + 0.5) / nf
		if zz > ztop:
			continue
		rr, ph = math.sqrt(1 - zz * zz), k * 2.39996
		u = Vector((rr * math.cos(ph), rr * math.sin(ph), zz))
		P = EC + Vector((ER.x * u.x, ER.y * u.y, ER.z * u.z))
		n = Vector((u.x / ER.x, u.y / ER.y, u.z / ER.z)).normalized()
		if support(bm, n, P) > 0:
			cut(bm, P, n)


def stone(name, seed, size, loc, cracks=1, chips=1.0, pal=None, build=None, dents=0, rot=(0, 0, 0),
          round_=0.0, env=None, detail=None, bevel=1.0, grain=1.0):
	"""A carved stone. size/loc in metres (x, y, z); rot in degrees (XYZ) about its centre.
	round_: 0 = blocky chisel cuts, 1 = pillow-like. env: shared rounded shell (see shell_cut).
	build(rnd) -> bmesh: a ready shape instead of the carved box (iron pieces). Returns the low-poly object.
	detail(co, normal) -> (push_m, line 0..1): F1315 cloth patterns carved into the high copy (quilting, weave,
	wrinkles); line darkens like a crack (seams, stitches). bevel scales the high copy's edge round-off,
	grain the all-over surface noise."""
	pal = pal or STONE
	rnd = random.Random(seed)
	C = Vector(loc)
	sx, sy, sz = size
	scale = min(size) / 0.36
	if pal.get("glow_seams") and build is None:  # F1305: many amber cracks over the whole golem, more on big stones
		cracks += 2 + int(round(2.5 * (sx * sy + sy * sz + sx * sz) ** 0.5))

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
			M = Euler([math.radians(a) for a in rot], 'XYZ').to_matrix()
			bmesh.ops.rotate(bm, cent=C, matrix=M, verts=bm.verts[:])
		if env is not None:
			shell_cut(bm, env)
	bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(1.0), verts=bm.verts[:], edges=bm.edges[:])
	carved = bm.copy()

	sharp = [e for e in bm.edges if e.calc_face_angle(0) > math.radians(25)]
	if build is None:
		bmesh.ops.bevel(bm, geom=sharp, offset=0.010 * scale, segments=1, affect='EDGES', clamp_overlap=True)
	bmesh.ops.triangulate(bm, faces=bm.faces[:])
	low = link(name, bm)
	for p in low.data.polygons:
		p.use_smooth = True
	if SIL[0]:
		carved.free()
		return low

	# ---- 2. high detail
	sharp = [e for e in carved.edges if e.calc_face_angle(0) > math.radians(25)]
	bmesh.ops.bevel(carved, geom=sharp, offset=0.032 * scale * (1.0 + 0.8 * round_) * (0.4 if build else 1.0) * bevel,
	                segments=5, profile=0.55, affect='EDGES', clamp_overlap=True)
	hi0 = link("hi0", carved)
	rm = hi0.modifiers.new("rm", 'REMESH')
	rm.mode = 'VOXEL'
	rm.voxel_size = 0.0032 * max(1.0, max(size) / 0.6)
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
	for _ in range(int(16 * chips * min(scale, 1.0) * (1.0 - 0.6 * round_) + (1 if chips > 0 else 0))):  # chip scoops: flat facets bitten out of edges
		v0 = rnd.choice(edge_vs)
		P, nP = v0.co.copy(), v0.normal.copy()
		r = rnd.uniform(0.02, 0.05) * min(scale, 1.0)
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
	if pal.get("glow_seams") and build is None:  # F1305: battle wear on every golem stone
		area = (sx * sy + sy * sz + sx * sz) ** 0.5
		for _ in range(int(3 + 4 * area)):  # gouges: chunks knocked out of a flat face (a tilted flat cut, not a crater)
			v0 = rnd.choice(verts)
			P, nP = v0.co.copy(), v0.normal.copy()
			r = rnd.uniform(0.025, 0.055) * min(max(scale, 0.7), 1.2)
			depth = rnd.uniform(0.10, 0.20) * r
			nc = jit(nP, 0.7)
			Q = P - nP * depth
			for co, idx, dist in kd.find_range(P, r):
				v = verts[idx]
				sdist = (v.co - Q).dot(nc)
				if sdist > 0 and v.normal.dot(nP) > 0.3:
					w = 1.0 - sstep(0.75 * r, r, dist)
					v.co -= nc * sdist * w
					chipm[idx] = max(chipm[idx], 0.8 * w)
		for _ in range(int(2 + 3 * area)):  # scratch marks: 2-4 straight parallel grooves, like claws or a pick
			v0 = rnd.choice(verts)
			P0, nP = v0.co.copy(), v0.normal.copy()
			t = nP.cross(jit(Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))), 0.0)).normalized()
			sd_ = nP.cross(t).normalized()
			Ls, gap = rnd.uniform(0.06, 0.16), rnd.uniform(0.012, 0.022)
			for k in range(rnd.randint(2, 4)):
				Pk = P0 + sd_ * gap * k + t * rnd.uniform(-0.015, 0.015)
				Lk = Ls * rnd.uniform(0.7, 1.0)
				for co, idx, dist in kd.find_range(Pk, Lk):
					v = verts[idx]
					d = v.co - Pk
					if d.dot(nP) < -0.03 or v.normal.dot(nP) < 0.5:
						continue
					along, side = d.dot(t), abs(d.dot(sd_))
					if abs(along) > Lk:
						continue
					taper = 1.0 - sstep(0.55 * Lk, Lk, abs(along))
					c = max(0.0, 1.0 - side / 0.0045) * taper
					if c > 0:
						v.co -= nP * 0.0035 * c
						chipm[idx] = max(chipm[idx], c)
	for _ in range(dents):  # hammer dents (metal only; on stone they read as moon craters)
		v0 = rnd.choice(verts)
		P, nP = v0.co.copy(), v0.normal.copy()
		r = rnd.uniform(0.012, 0.03)
		depth = rnd.uniform(0.0015, 0.0035)
		for co, idx, dist in kd.find_range(P, r):
			f = 1.0 - (dist / r) ** 2
			verts[idx].co -= nP * depth * f * f
	crack = [0.0] * N
	for _ in range(cracks):  # hand-placed cracks: wobbly line across the surface, tapering out
		v0 = rnd.choice(verts)
		P0, nP = v0.co.copy(), v0.normal.copy()
		t = jit(Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))), 0.0)
		pn = nP.cross(t).normalized()
		Lc = rnd.uniform(0.18, 0.32) * max(scale, 0.6) * (1.35 if pal.get("glow_seams") else 1.0)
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
		disp = (noise.noise(p * 3.0) * 0.004 + noise.noise(p * 13.0) * 0.0012) * grain
		disp -= crack[v.index] * 0.014
		if detail is not None:
			push, line = detail(v.co, v.normal)
			disp += push
			crack[v.index] = max(crack[v.index], line)
		v.co += v.normal * disp
	hb.normal_update()
	conv = convexity()

	gz0, gz1 = _st["gz"]
	la = hb.verts.layers.float_color.new("mask_a")
	lb = hb.verts.layers.float_color.new("mask_b")
	lc = hb.verts.layers.float_color.new("mask_c")
	ld = hb.verts.layers.float_color.new("mask_d")
	for v in hb.verts:  # adding layers invalidates old BMVert refs: loop hb.verts again
		p = v.co + off
		k = max(0.0, min(1.0, 0.5 + conv[v.index] * 6.0))
		v[la] = (k, 0.0, crack[v.index], 1.0)
		# F1317: a palette may bring its own dark->light map (the moth's wings fade charcoal->rust out along the span)
		h = pal["hfun"](v.co) if "hfun" in pal else (v.co.z - gz0) / (gz1 - gz0)
		v[lb] = (h, 0.05 + 0.45 * (1.0 + noise.noise(p * 4.0)),
		         0.5 + 0.5 * noise.noise(p * 14.0 + Vector((9, 1, 4))), 1.0)
		sd = sstep(0.38, 0.62, noise.noise(p * 75.0))
		sl = sstep(0.42, 0.66, noise.noise(p * 60.0 + Vector((3, 7, 1))))
		v[lc] = (sd, sl, chipm[v.index], 1.0)
		v[ld] = (pal["id"] / 10.0 + 0.05, 1.0, 0.0, 1.0)  # R = palette, G = 'baked here' (coverage)
	high = link(name + "_high", hb)
	high.data.materials.append(_h["mat"])
	for p in high.data.polygons:
		p.use_smooth = True
	high.hide_render = True
	_chunks[low.name] = dict(low=low, high=high, pal=pal, scale=max(1.0, max(size) / 0.6))
	return low


# ------------------------------------------------------------------ iron pieces
def _rivet(bm, P, n, r):
	M = Matrix.Translation(P) @ n.to_track_quat('Z', 'Y').to_matrix().to_4x4() @ Matrix.Diagonal((1, 1, 0.65, 1))
	bmesh.ops.create_uvsphere(bm, u_segments=7, v_segments=4, radius=r, matrix=M)


def cross2(a, b):
	return a.x * b.y - a.y * b.x


def section_radii(obj, z, C2, angles):
	"""Distance from C2 to an object's outline at height z, for each angle (0 where no section)."""
	bm = bmesh.new()
	bm.from_mesh(obj.data)
	bm.transform(obj.matrix_world)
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


def ring_band(name, seed, objs, z, h, c2, nseg=24, thick=0.04, rivet_r=0.034):
	"""A rusty iron band round a vertical limb, hugging the given stones, one row of big rivets."""
	c2 = Vector(c2)
	angs = [2 * math.pi * i / nseg for i in range(nseg)]
	rad = [0.0] * nseg
	for zz in (z - h / 2, z - h / 4, z, z + h / 4, z + h / 2):
		for ob in objs:
			rr = section_radii(ob, zz, c2, angs)
			rad = [max(x, y) for x, y in zip(rad, rr)]
	rad = [0.25 * rad[i - 1] + 0.5 * rad[i] + 0.25 * rad[(i + 1) % nseg] for i in range(nseg)]
	rad = [max(r, rad[i]) for i, r in enumerate([max(rad[i - 1], rad[i], rad[(i + 1) % nseg]) for i in range(nseg)])]

	def build(rnd):
		bm = bmesh.new()
		rows = []
		for i, th in enumerate(angs):
			ro = rad[i] + thick + rnd.uniform(-0.002, 0.002)
			ri = max(0.05, rad[i] - 0.03)
			dz = rnd.uniform(-0.003, 0.003)
			c, s_ = math.cos(th), math.sin(th)
			z0, z1 = z - h / 2 + dz, z + h / 2 + dz
			rows.append([bm.verts.new((c2.x + r_ * c, c2.y + r_ * s_, zz)) for r_, zz in
			             ((ro, z0), (ro, z1), (ri, z1), (ri, z0))])
		for i in range(nseg):
			j = (i + 1) % nseg
			for k in range(4):
				k2 = (k + 1) % 4
				bm.faces.new((rows[i][k], rows[j][k], rows[j][k2], rows[i][k2]))
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		for i in range(0, nseg, 2):
			th = angs[i] + math.pi / nseg
			rr = 0.5 * (rad[i] + rad[(i + 1) % nseg]) + thick - 0.004
			n = Vector((math.cos(th), math.sin(th), 0.0))
			_rivet(bm, Vector((c2.x, c2.y, z)) + n * rr, n, rivet_r)
		return bm

	return stone(name, seed, (0.5, 0.45, h), (c2.x, c2.y, z), cracks=0, chips=0.35, pal=IRON, build=build, dents=70)


def strap(name, seed, pts, nors, width, thick=0.035, rivet_every=2, rivet_r=0.026, closed=False, pal=None,
          detail=None):
	"""A flat iron strap along a path lying on a surface (pts + outward normals), rivets down the middle."""
	def build(rnd):
		bm = bmesh.new()
		n_ = len(pts)
		rows = []
		for i in range(n_):
			a, b = pts[max(0, i - 1)], pts[min(n_ - 1, i + 1)]
			if closed:
				a, b = pts[i - 1], pts[(i + 1) % n_]
			t = (b - a).normalized()
			nn = nors[i].normalized()
			side = nn.cross(t).normalized() * (width / 2 + rnd.uniform(-0.002, 0.002))
			P = pts[i]
			rows.append([bm.verts.new(P + side), bm.verts.new(P + side + nn * thick),
			             bm.verts.new(P - side + nn * thick), bm.verts.new(P - side)])
		last = n_ if closed else n_ - 1
		for i in range(last):
			j = (i + 1) % n_
			for k in range(4):
				k2 = (k + 1) % 4
				bm.faces.new((rows[i][k], rows[j][k], rows[j][k2], rows[i][k2]))
		if not closed:
			bm.faces.new(rows[0][::-1])
			bm.faces.new(rows[-1])
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		for i in range(1, n_ - (0 if closed else 1), rivet_every):
			_rivet(bm, pts[i] + nors[i].normalized() * (thick - 0.004), nors[i].normalized(), rivet_r)
		return bm

	c = sum(pts, Vector()) / len(pts)
	return stone(name, seed, (0.3, 0.3, 0.13), tuple(c), cracks=0, chips=0.3, pal=pal or IRON, build=build,
	             dents=50 if pal in (None, IRON) else 0, detail=detail)


def surface_strap(name, seed, pts, nors, width, bvh, thick=0.04, lift=0.01, cols=6, rivet_every=2, rivet_r=0.03,
                  mid_rivets=False, pal=None, detail=None):
	"""An iron strap that hugs a curved surface across its width too (bent over a round shoulder, not a flat plate).
	pts/nors: the path's middle line on the surface; bvh: the surface it lies on."""
	def build(rnd):
		bm = bmesh.new()
		n_ = len(pts)
		grid_b, grid_t, mids = [], [], []
		for i in range(n_):
			a, b = pts[max(0, i - 1)], pts[min(n_ - 1, i + 1)]
			t = (b - a).normalized()
			nn = nors[i].normalized()
			side = nn.cross(t).normalized()
			rb, rt = [], []
			for k in range(cols):
				o = (k / (cols - 1) - 0.5) * (width + rnd.uniform(-0.003, 0.003))
				Q = pts[i] + side * o
				hit, hn, _, _ = bvh.ray_cast(Q + nn * 0.4, -nn)
				if hit is None or (hit - Q).length > 0.3:
					hit, hn = Q, nn
				hn = (hn + nn).normalized()  # soften: follow the surface, not every facet
				P = hit + hn * lift
				rb.append(bm.verts.new(P))
				rt.append(bm.verts.new(P + hn * thick))
			grid_b.append(rb)
			grid_t.append(rt)
			mids.append((rt[cols // 2].co.copy(), nn))
		for i in range(n_ - 1):
			for k in range(cols - 1):
				bm.faces.new((grid_t[i][k], grid_t[i][k + 1], grid_t[i + 1][k + 1], grid_t[i + 1][k]))
				bm.faces.new((grid_b[i][k], grid_b[i + 1][k], grid_b[i + 1][k + 1], grid_b[i][k + 1]))
			for k in (0, cols - 1):  # side walls
				bm.faces.new((grid_b[i][k], grid_t[i][k], grid_t[i + 1][k], grid_b[i + 1][k]))
		for i in (0, n_ - 1):  # end caps
			for k in range(cols - 1):
				bm.faces.new((grid_b[i][k], grid_b[i][k + 1], grid_t[i][k + 1], grid_t[i][k]))
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		for i in range(1, n_ - 1, rivet_every):
			P, nn = mids[i]
			if mid_rivets:  # one row of big domed rivets down the middle (the golem's shoulder band)
				_rivet(bm, P - nn * 0.004, nn, rivet_r)
				continue
			for k in (1, cols - 2):  # two rivet rows, near the edges like the concept
				_rivet(bm, (grid_t[i][k].co + grid_t[i][k + (1 if k == 1 else -1)].co) * 0.5 - nn * 0.004, nn, rivet_r)
		return bm

	c = sum(pts, Vector()) / len(pts)
	return stone(name, seed, (0.3, 0.3, 0.13), tuple(c), cracks=0, chips=0.3, pal=pal or IRON, build=build,
	             dents=50 if pal in (None, IRON) else 0, detail=detail)


def _torus(bm, C, axis, up, major, minor, seg=8, mseg=4):
	"""A low-poly ring: centre C, its hole looks along `axis`."""
	axis = axis.normalized()
	u = up - axis * up.dot(axis)
	u.normalize()
	w = axis.cross(u)
	rings = []
	for i in range(seg):
		a = 2 * math.pi * i / seg
		d = u * math.cos(a) + w * math.sin(a)
		rings.append([bm.verts.new(C + d * (major + minor * math.cos(2 * math.pi * j / mseg + math.pi / mseg))
		                           + axis * (minor * math.sin(2 * math.pi * j / mseg + math.pi / mseg)))
		              for j in range(mseg)])
	for i in range(seg):
		for j in range(mseg):
			i2, j2 = (i + 1) % seg, (j + 1) % mseg
			bm.faces.new((rings[i][j], rings[i2][j], rings[i2][j2], rings[i][j2]))


def iron_ring(name, seed, C, axis, major, minor, up=Vector((0, 0, 1))):
	def build(rnd):
		bm = bmesh.new()
		_torus(bm, Vector(C), Vector(axis), up, major, minor, seg=12, mseg=5)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return stone(name, seed, (0.2, 0.2, 0.13), tuple(C), cracks=0, chips=0.2, pal=IRON, build=build, dents=20)


def chain(name, seed, pts, link_len=0.07, minor=0.013):
	"""Chain links along a path, each turned 90 degrees from the last."""
	samples = []
	acc = 0.0
	for a, b in zip(pts, pts[1:]):
		L = (b - a).length
		while acc <= L:
			samples.append((a + (b - a) * (acc / L), (b - a).normalized()))
			acc += link_len
		acc -= L

	def build(rnd):
		bm = bmesh.new()
		for i, (P, t) in enumerate(samples):
			side = t.cross(Vector((0, 1, 0)) if abs(t.y) < 0.9 else Vector((1, 0, 0))).normalized()
			if i % 2:
				side = t.cross(side).normalized()
			# an oval link: torus whose hole looks along `side`, stretched along t
			bm2 = bmesh.new()
			_torus(bm2, Vector(), Vector((0, 0, 1)), Vector((1, 0, 0)), link_len * 0.42, minor, seg=8, mseg=4)
			for v in bm2.verts:
				v.co.x *= 1.35
			M = Matrix((t, side.cross(t), side)).transposed()
			for v in bm2.verts:
				v.co = P + M @ v.co
			me = bpy.data.meshes.new("tmp")
			bm2.to_mesh(me)
			bm2.free()
			bm.from_mesh(me)
			bpy.data.meshes.remove(me)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm

	c = sum(pts, Vector()) / len(pts)
	return stone(name, seed, (0.2, 0.2, 0.13), tuple(c), cracks=0, chips=0.15, pal=IRON, build=build, dents=0)


def blob(name, C, R, mat, subdiv=2):
	"""A smooth lump with one plain material: the glowing ember core between the stones, the eyes."""
	bm = bmesh.new()
	bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=1.0)
	for v in bm.verts:
		v.co = Vector(C) + Vector((v.co.x * R[0], v.co.y * R[1], v.co.z * R[2]))
	ob = link(name, bm)
	for p in ob.data.polygons:
		p.use_smooth = True
	ob.data.materials.append(mat)
	return ob


# ------------------------------------------------------------------ shared picture sheet per group
def _ss(e0, e1, x):
	t = np.clip((x - e0) / (e1 - e0 + 1e-9), 0, 1)
	return t * t * (3 - 2 * t)


def _paint(sel, pal, A, B, M, NO, seam):
	convx, ao, crk = A[..., 0], A[..., 1], A[..., 2]
	height, n1, n2 = B[..., 0], (B[..., 1] - 0.05) / 0.9, B[..., 2]
	spd, spl, chp = M[..., 0], M[..., 1], M[..., 2]
	light = np.clip((NO * L_DIR).sum(-1), 0, 1)
	top = np.clip(NO[..., 2], 0, 1)
	col = pal['lo'] + (pal['hi'] - pal['lo']) * (np.clip(height, 0, 1) ** 0.9)[..., None]
	col = col * (0.82 + 0.36 * n1[..., None]) * (0.90 + 0.20 * n2[..., None])
	col = col + c3(26, 4, -8) * (n1 - 0.5)[..., None]
	if 'rust' in pal:  # rust blotches
		rb = _ss(0.45, 0.75, n1 * 0.7 + n2 * 0.5)
		col = col + (pal['rust'] - col) * (0.75 * rb)[..., None]
	col = col * (0.80 + 0.40 * light[..., None] + 0.12 * top[..., None])
	col = col * (0.60 + 0.40 * np.clip(ao, 0, 1))[..., None]
	sa = pal.get('specks', 1.0)  # F1315: cloth has far fewer stone specks
	col = col * (1.0 - 0.28 * sa * spd)[..., None]
	col = col + (pal['speck'] - col) * (0.30 * sa * spl)[..., None]
	col = col + (pal['chip'] - col) * (0.45 * chp)[..., None]
	cv = convx[sel]
	edge = _ss(np.percentile(cv, 72), np.percentile(cv, 97), convx)
	col = col + (pal['edge'] - col) * (edge * pal.get('edge_amt', 0.72))[..., None]
	cav = _ss(np.percentile(cv, 30), np.percentile(cv, 3), convx)
	col = col * (1.0 - 0.32 * cav)[..., None]
	col = col * (1.0 - 0.7 * seam)[..., None]  # dark joins where the stone meets the next one
	cr = _ss(0.05, 0.45, crk)
	col = col + (c3(30, 13, 9) - col) * cr[..., None]
	g = _ss(0.40, 0.85, crk)
	if pal.get("glow_seams"):  # embers glow out of the cracks and the deepest joins, in patches
		g = np.maximum(_ss(0.22, 0.70, crk), 1.0 * _ss(0.78, 1.0, seam) * _ss(0.50, 0.68, n1))
	if pal.get("no_glow"):
		g = g * 0.0
	glow = g[..., None] * c3(255, 120, 30)
	return np.clip(col, 0, 1), glow


def _seams(lows):
	"""mask_d B = how close each spot of a stone's high copy is to ANOTHER stone (1 = touching): dark joins."""
	from mathutils.bvhtree import BVHTree
	ids = {ch["high"].name for ch in _chunks.values()}
	srcs = [o for o in bpy.context.scene.objects if o.type == 'MESH' and o.name not in ids
	        and "core" not in o.name and "eye" not in o.name]
	MX = Matrix.Diagonal((-1, 1, 1, 1))
	for lo in lows:
		vs, fs = [], []
		for ob in srcs:
			if ob is lo:
				continue
			mats = [ob.matrix_world]
			if ob.name.startswith(_st["mirror"]):
				mats.append(MX @ ob.matrix_world)
			for mw in mats:
				base = len(vs)
				vs += [mw @ v.co for v in ob.data.vertices]
				fs += [[base + i for i in p.vertices] for p in ob.data.polygons]
		bvh = BVHTree.FromPolygons(vs, fs)
		hi = _chunks[lo.name]["high"]
		at = hi.data.color_attributes["mask_d"]
		n = len(at.data)
		col = np.empty(n * 4, np.float32)
		at.data.foreach_get("color", col)
		col = col.reshape(n, 4)
		s = _chunks[lo.name]["scale"]
		for i, v in enumerate(hi.data.vertices):
			hit = bvh.find_nearest(v.co, 0.06 * s)
			if hit[0] is not None:
				col[i, 2] = 1.0 - sstep(0.004 * s, 0.045 * s, hit[3])
		at.data.foreach_set("color", col.ravel())


def bake_group(tag, lows, res=2048):
	"""Pack the UVs of all `lows` into one sheet, bake each stone's high copy into it, paint it,
	and give them all one material named `tag` (albedo + normal + ember emission)."""
	if SIL[0]:
		m = bpy.data.materials.get(tag) or bpy.data.materials.new(tag)
		for lo in lows:
			lo.data.materials.clear()
			lo.data.materials.append(m)
		return m
	out = _st["out"]
	bpy.ops.object.select_all(action='DESELECT')
	for lo in lows:
		lo.select_set(True)
	bpy.context.view_layer.objects.active = lows[0]
	bpy.ops.object.mode_set(mode='EDIT')
	bpy.ops.mesh.select_all(action='SELECT')
	bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.01)
	bpy.ops.uv.select_all(action='SELECT')
	bpy.ops.uv.average_islands_scale()
	bpy.ops.uv.pack_islands(margin=0.004)
	bpy.ops.object.mode_set(mode='OBJECT')

	mat = bpy.data.materials.new(tag)
	ln = mat.node_tree.nodes
	ln.clear()
	img_node = ln.new("ShaderNodeTexImage")
	ln.active = img_node
	for lo in lows:
		lo.data.materials.clear()
		lo.data.materials.append(mat)

	def new_img(t, fill):
		img = bpy.data.images.new(tag + t, res, res, alpha=False, float_buffer=False)
		img.colorspace_settings.name = 'Non-Color'
		img.pixels.foreach_set(np.tile(np.array(fill, np.float32), res * res))
		return img

	_seams(lows)
	imgs = {}
	for t, btype, kw, mask, fill in (("_normal", 'NORMAL', dict(normal_space='TANGENT'), None, (0.5, 0.5, 1, 1)),
	                                  ("_nobj", 'NORMAL', dict(normal_space='OBJECT'), None, (0.5, 0.5, 0.5, 1)),
	                                  ("_ma", 'EMIT', {}, "mask_a", (0, 0, 0, 1)),
	                                  ("_mb", 'EMIT', {}, "mask_b", (0, 0, 0, 1)),
	                                  ("_mc", 'EMIT', {}, "mask_c", (0, 0, 0, 1)),
	                                  ("_md", 'EMIT', {}, "mask_d", (0, 0, 0, 1))):
		img = new_img(t, fill)
		img_node.image = img
		if mask:
			_emit_mask(mask)
		for lo in lows:
			ch = _chunks[lo.name]
			bpy.ops.object.select_all(action='DESELECT')
			ch["high"].hide_set(False)
			ch["high"].select_set(True)
			lo.select_set(True)
			bpy.context.view_layer.objects.active = lo
			s = ch["scale"]
			bpy.ops.object.bake(type=btype, use_selected_to_active=True, cage_extrusion=0.03 * s,
			                    max_ray_distance=0.08 * s, margin=3, use_clear=False, **kw)
			ch["high"].hide_set(True)
		imgs[t] = img
		print("BAKED %s%s (%d stones)" % (tag, t, len(lows)))

	def arr(img):
		a = np.empty(res * res * 4, dtype=np.float32)
		img.pixels.foreach_get(a)
		return a.reshape(res, res, 4)[..., :3]

	A, B, M, D, NO = arr(imgs["_ma"]), arr(imgs["_mb"]), arr(imgs["_mc"]), arr(imgs["_md"]), arr(imgs["_nobj"]) * 2 - 1
	cov = D[..., 1] > 0.5
	pid = np.round((D[..., 0] - 0.05) * 10.0).astype(int)
	col = np.zeros((res, res, 3), np.float32)
	glow = np.zeros((res, res, 3), np.float32)
	rough = np.full((res, res), 0.85, np.float32)
	for pal in PALS:
		sel = cov & (pid == pal["id"])
		if not sel.any():
			continue
		c, g = _paint(sel, pal, A, B, M, NO, D[..., 2])
		col[sel], glow[sel] = c[sel], g[sel]
		rough[sel] = pal.get("rough", 0.85)
	# fill the empty space around islands with the average colour (no dark seams when mipmapped)
	col[~cov] = col[cov].mean(0)

	def to_img(t, rgb, srgb=True):
		img = bpy.data.images.new(tag + t, res, res, alpha=False, float_buffer=False)
		if not srgb:
			img.colorspace_settings.name = 'Non-Color'
		rgba = np.concatenate([rgb, np.ones((res, res, 1), np.float32)], -1).astype(np.float32)
		img.pixels.foreach_set(rgba.ravel())
		img.filepath_raw = os.path.join(out, tag + t + ".png")
		img.file_format = 'PNG'
		img.save()
		return img

	alb = to_img("_albedo", col)
	emi = to_img("_emit", glow)
	rgh = to_img("_rough", np.repeat(rough[..., None], 3, -1), srgb=False)
	nrm = imgs["_normal"]
	nrm.filepath_raw = os.path.join(out, tag + "_normal.png")
	nrm.file_format = 'PNG'
	nrm.save()

	ln.clear()
	o = ln.new("ShaderNodeOutputMaterial")
	bsdf = ln.new("ShaderNodeBsdfPrincipled")
	t_a = ln.new("ShaderNodeTexImage"); t_a.image = alb
	t_n = ln.new("ShaderNodeTexImage"); t_n.image = nrm
	t_e = ln.new("ShaderNodeTexImage"); t_e.image = emi
	t_r = ln.new("ShaderNodeTexImage"); t_r.image = rgh
	nmap = ln.new("ShaderNodeNormalMap")
	sep = ln.new("ShaderNodeSeparateColor")
	ll = mat.node_tree.links
	ll.new(t_a.outputs[0], bsdf.inputs["Base Color"])
	ll.new(t_n.outputs[0], nmap.inputs["Color"])
	ll.new(nmap.outputs[0], bsdf.inputs["Normal"])
	ll.new(t_e.outputs[0], bsdf.inputs["Emission Color"])
	ll.new(t_r.outputs[0], sep.inputs[0])
	ll.new(sep.outputs[0], bsdf.inputs["Roughness"])
	bsdf.inputs["Emission Strength"].default_value = 3.0
	ll.new(bsdf.outputs[0], o.inputs["Surface"])
	for lo in lows:  # the high copies are done with
		ch = _chunks.pop(lo.name)
		bpy.data.objects.remove(ch["high"])
	return mat


# ------------------------------------------------------------------ helpers
def mirror_copy(objs, suffix):
	"""Copies mirrored left<->right (x -> -x), same material and picture sheet. Normals kept facing out."""
	out = []
	for ob in objs:
		me = ob.data.copy()
		me.name = ob.name + suffix
		M = Matrix.Diagonal((-1, 1, 1, 1)) @ ob.matrix_world
		me.transform(M)
		me.flip_normals()
		cp = bpy.data.objects.new(ob.name + suffix, me)
		bpy.context.scene.collection.objects.link(cp)
		out.append(cp)
	return out


def shimmer_check(objs, tol=0.004):
	"""Rule 2: count faces of different objects lying in the same place (same plane, centres within tol)."""
	data = []
	for ob in objs:
		mw = ob.matrix_world
		nm = mw.to_3x3().inverted().transposed()
		fs = [(mw @ p.center, (nm @ p.normal).normalized(), p.area) for p in ob.data.polygons]
		kd = kdtree.KDTree(len(fs))
		for i, f in enumerate(fs):
			kd.insert(f[0], i)
		kd.balance()
		data.append((ob, fs, kd))
	bad = []
	for i, (oa, fa, _) in enumerate(data):
		for ob_, fb, kdb in data[i + 1:]:
			for c, n, a in fa:
				if a < 1e-5:
					continue
				for co, j, d in kdb.find_range(c, max(tol, math.sqrt(a) * 0.5)):
					n2 = fb[j][1]
					if abs(n.dot(n2)) > 0.995 and abs((co - c).dot(n)) < tol:
						bad.append((oa.name, ob_.name, tuple(round(x, 3) for x in c), tuple(round(x, 2) for x in n),
						            round(a, 5)))
						break
	return bad
