# Chain Warden (F1315, owner Dec 10): a big hooded jailer, about a head taller than a dwarf (1.75 m), NOT a dwarf.
# Reference (owner-approved): assets/concepts/creatures/new_enemies/chain_warden_jailer_v3.png.
# Hand-built by script (MODEL-RULES rule 1) the Forge Golem way (tools/asset_forge/stone_kit.py): every piece is a
# low-poly shape, a detailed copy (quilting, wool folds, leather wear, rivets) is baked onto it and 'hand painted'.
#
# Built in metres. Front = -Y, up = +Z. His RIGHT side = Blender -X (the game turns the model round).
# Moving parts (rigid, no skinning): body (torso, belt, keys, padlock, quilted skirt; the cape, hood and hood tail are
# their own swaying parts g_cape, g_hood, g_hoodtail), g_head (the iron helm-mask, turning inside the hood), g_arm_r/l (+ g_fore_r/l at the elbow),
# g_leg_r/l (+ g_shin_r/l at the knee, + g_foot_r/l at the ankle), g_apron (front leather flap) and g_flap
# (back flap), both hanging at the belt so the rig can swing them with the legs.
# The chain + hook are separate game models (chain_warden_link.glb / chain_warden_hook.glb).
#
#   blender -b -P tools/asset_forge/builds/monster_chain_warden.py -- [out.glb] [preview.png] [sil]
import math
import os
import random
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import bpy  # noqa: E402
import bmesh  # noqa: E402
import creature_kit as ck  # noqa: E402
import stone_kit as sk  # noqa: E402
from mathutils import Matrix, Vector, noise  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

MODELS = ["chain_warden_v1"]
GAME = Path(__file__).resolve().parents[3]
TAU = 2 * math.pi


def _lin(c):
	return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c)


# ------------------------------------------------------------------ shape builders (return bmesh for stone(build=))
def _frame(t):
	u = Vector((1, 0, 0))
	if abs(t.dot(u)) > 0.9:
		u = Vector((0, 0, 1))
	u = (u - t * u.dot(t)).normalized()
	return u, t.cross(u)


def _se(c, pw):  # superellipse coordinate (pw 2 = ellipse, higher = boxier)
	return math.copysign(abs(c) ** (2.0 / pw), c)


def loft(rings, n=20, pw=2.0, rfun=None, caps=True):
	"""Closed solid through rings (centre, rx, ry). th = -90 deg is the front for an upright loft."""
	def build(rnd):
		bm = bmesh.new()
		rows = []
		m = len(rings)
		for i, (C, rx, ry) in enumerate(rings):
			C = Vector(C)
			t = (Vector(rings[min(m - 1, i + 1)][0]) - Vector(rings[max(0, i - 1)][0])).normalized()
			u, w = _frame(t)
			row = []
			for k in range(n):
				th = TAU * k / n
				f = rfun(i, th) if rfun else 1.0
				row.append(bm.verts.new(C + u * (rx * f * _se(math.cos(th), pw)) + w * (ry * f * _se(math.sin(th), pw))))
			rows.append(row)
		for i in range(m - 1):
			for k in range(n):
				k2 = (k + 1) % n
				bm.faces.new((rows[i][k], rows[i][k2], rows[i + 1][k2], rows[i + 1][k]))
		if caps:
			for row in (rows[0], rows[-1]):
				c = bm.verts.new(sum((v.co for v in row), Vector()) / n)
				for k in range(n):
					bm.faces.new((row[k], row[(k + 1) % n], c))
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return build


def shell(rings, n=32, thick=0.035, a0=None, a1=None, rfun=None, zfun=None):
	"""A thick cloth sheet through upright rings (cx, cy, z, rx, ry): a full tube, or only the angles a0..a1
	(an open hood). rfun(i, th): radius factor (folds); zfun(i, th): height shift (ragged hem)."""
	full = a0 is None

	def build(rnd):
		bm = bmesh.new()
		outer, inner = [], []
		cols = n if full else n + 1
		for i, (cx, cy, z, rx, ry) in enumerate(rings):
			ro, ri = [], []
			for k in range(cols):
				if full:
					th = TAU * k / n
				else:
					b0 = a0(i) if callable(a0) else a0
					b1 = a1(i) if callable(a1) else a1
					th = b0 + (b1 - b0) * k / n
				f = rfun(i, th) if rfun else 1.0
				dz = zfun(i, th) if zfun else 0.0
				C = Vector((cx, cy, z + dz))
				P = C + Vector((rx * f * math.cos(th), ry * f * math.sin(th), 0))
				d = (P - C)
				ro.append(bm.verts.new(P))
				ri.append(bm.verts.new(C + d * max(0.2, 1.0 - thick / max(d.length, 1e-4))))
			outer.append(ro)
			inner.append(ri)
		m = len(rings)
		ks = range(n) if full else range(n)
		for i in range(m - 1):
			for k in ks:
				k2 = (k + 1) % cols
				bm.faces.new((outer[i][k], outer[i][k2], outer[i + 1][k2], outer[i + 1][k]))
				bm.faces.new((inner[i][k], inner[i + 1][k], inner[i + 1][k2], inner[i][k2]))
		for i in (0, m - 1):  # rims
			for k in ks:
				k2 = (k + 1) % cols
				bm.faces.new((outer[i][k], inner[i][k], inner[i][k2], outer[i][k2]))
		if not full:  # the two side edges of an open sheet
			for k in (0, cols - 1):
				for i in range(m - 1):
					bm.faces.new((outer[i][k], outer[i + 1][k], inner[i + 1][k], inner[i][k]))
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return build


def slab(pts_top, pts_bot, thick, normal):
	"""A thick flat-ish flap (apron): a strip from top edge points down to bottom edge points."""
	def build(rnd):
		bm = bmesh.new()
		nn = Vector(normal).normalized()
		rows = []
		for i, (a, b) in enumerate(zip(pts_top, pts_bot)):
			rows.append([bm.verts.new(Vector(a)), bm.verts.new(Vector(b)),
			             bm.verts.new(Vector(b) + nn * thick), bm.verts.new(Vector(a) + nn * thick)])
		for i in range(len(rows) - 1):
			for k in range(4):
				k2 = (k + 1) % 4
				bm.faces.new((rows[i][k], rows[i][k2], rows[i + 1][k2], rows[i + 1][k]))
		bm.faces.new(rows[0])
		bm.faces.new(rows[-1][::-1])
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return build


def frame_box(C, w, h, bar, thick, normal=(0, -1, 0)):
	"""A square buckle frame standing on the belt."""
	def build(rnd):
		bm = bmesh.new()
		Cv, nn = Vector(C), Vector(normal).normalized()
		u = Vector((1, 0, 0))
		v = nn.cross(u).normalized()
		pts = []
		for ox, oy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
			pts.append((Cv + u * (ox * w / 2) + v * (oy * h / 2), Cv + u * (ox * (w / 2 - bar)) + v * (oy * (h / 2 - bar))))
		rows = [[bm.verts.new(o), bm.verts.new(i), bm.verts.new(i + nn * thick), bm.verts.new(o + nn * thick)]
		        for o, i in pts]
		for i in range(4):
			j = (i + 1) % 4
			for k in range(4):
				k2 = (k + 1) % 4
				bm.faces.new((rows[i][k], rows[j][k], rows[j][k2], rows[i][k2]))
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return build


# ------------------------------------------------------------------ carved details (high copy only)
def quilt(C, t, R, period=0.075, depth=0.009):
	"""Diamond quilting round an axis (the gambeson): sunk stitch lines, puffed diamonds."""
	C, t = Vector(C), Vector(t).normalized()
	u, w = _frame(t)

	def f(co, nrm):
		d = co - C
		s = math.atan2(d.dot(w), d.dot(u)) * R
		h = d.dot(t)
		a, b = (s + h) / period, (s - h) / period
		m = min(abs(a - round(a)), abs(b - round(b)))
		return -depth * (1.0 - min(1.0, m / 0.24)) ** 2, 0.32 * max(0.0, 1.0 - m / 0.05)
	return f


def wraps(C, t, R, width=0.032):
	"""Linen strips wound round the forearm: each turn overlaps the last a little (a step + a dark edge)."""
	C, t = Vector(C), Vector(t).normalized()
	u, w = _frame(t)

	def f(co, nrm):
		d = co - C
		q = d.dot(t) / width + math.atan2(d.dot(w), d.dot(u)) / TAU
		fr = q - math.floor(q)
		return -0.004 * fr + 0.001 * noise.noise(co * 60.0), 0.3 * max(0.0, 1.0 - fr / 0.08)
	return f


def wool(seed, amp=0.004):
	off = Vector((seed * 1.3, seed * 0.7, seed * 2.1))

	def f(co, nrm):  # soft lumpy felt + long drape lines running down
		p = co + off
		return amp * 1.5 * noise.noise(Vector((p.x * 9, p.y * 9, p.z * 2.2))) + 0.002 * noise.noise(p * 35.0), 0.0
	return f


def leather(seed, amp=0.0025):
	off = Vector((seed * 2.3, seed * 1.1, seed * 0.4))

	def f(co, nrm):  # creases: thin sharp valleys of a noise field
		p = co + off
		c = abs(noise.noise(p * 14.0))
		return -amp * max(0.0, 1.0 - c / 0.10), 0.06 * max(0.0, 1.0 - c / 0.04)
	return f


def helm_face(eyes, holes):
	"""Dark eye slits and the breathing holes punched into the face plate."""
	def f(co, nrm):
		for (ex, ez, ew, eh) in eyes:
			if abs(co.x - ex) < ew and abs(co.z - ez) < eh and nrm.y < -0.4:
				e = min(ew - abs(co.x - ex), eh - abs(co.z - ez))
				return -0.010 * min(1.0, e / 0.004), 0.38
		if nrm.y < -0.55:
			for (hx, hz) in holes:
				r = math.hypot(co.x - hx, co.z - hz)
				if r < 0.0075:
					return -0.006 * (1.0 - (r / 0.0075) ** 2), 0.38
		return 0.0, 0.0
	return f


# ------------------------------------------------------------------ round 3 (owner Dec 10: "~10x more detail")
def combo(*fs):
	"""Several carved details on one piece: pushes add up, the darkest line wins."""
	def f(co, nrm):
		p, ln = 0.0, 0.0
		for g in fs:
			a, b = g(co, nrm)
			p += a
			ln = max(ln, b)
		return p, ln
	return f


def seam(dist, along, w=0.006, depth=0.0035, dash=0.022, face=None, stitch=0.0022):
	"""A sewn seam: a sunk groove along a line (dist(co) = how far from it) with raised stitches beside it.
	stitch=0: a plain hammered join (iron)."""
	def f(co, nrm):
		if face is not None and not face(nrm):
			return 0.0, 0.0
		d = dist(co)
		if d > w * 2.6:
			return 0.0, 0.0
		g = max(0.0, 1.0 - d / w)
		s = along(co) / dash
		fr = s - math.floor(s)
		st = max(0.0, 1.0 - abs(fr - 0.35) / 0.25) * max(0.0, 1.0 - abs(d - w * 1.6) / (w * 0.9))
		return -depth * g * g + stitch * st, 0.42 * g
	return f


def patch(c, w, h, face, axes=(0, 2)):
	"""A sewn-on square patch: a stitched outline, the cloth inside a little raised."""
	sm = seam(lambda co: abs(_rect_d(co, c, w, h, axes)), lambda co: co[axes[0]] + co[axes[1]], face=face)

	def f(co, nrm):
		if not face(nrm):
			return 0.0, 0.0
		d = _rect_d(co, c, w, h, axes)
		a, ln = sm(co, nrm)
		return a + (0.0025 * min(1.0, -d / 0.012) if d < 0 else 0.0), ln
	return f


def _rect_d(co, c, w, h, axes):
	dx, dz = abs(co[axes[0]] - c[0]) - w / 2, abs(co[axes[1]] - c[1]) - h / 2
	if dx < 0 and dz < 0:
		return max(dx, dz)
	return math.hypot(max(dx, 0.0), max(dz, 0.0))


def holes(pts, r=0.0048, depth=0.004):
	"""Punched holes (strap ends) or breathing holes: dark round dimples."""
	pts = [Vector(p) for p in pts]

	def f(co, nrm):
		for P in pts:
			d = (co - P).length
			if d < r:
				return -depth * (1.0 - (d / r) ** 2), 0.45
		return 0.0, 0.0
	return f


def scratches(seed, n, lo, hi, axes=(0, 2), ln=(0.03, 0.09), depth=0.0018, w=0.003):
	"""Knife cuts and scuffs on worn leather / iron: short straight grooves."""
	r = random.Random(seed)
	segs = []
	for _ in range(n):
		a = Vector((r.uniform(lo[0], hi[0]), r.uniform(lo[1], hi[1])))
		ang = r.uniform(0, math.pi)
		segs.append((a, Vector((math.cos(ang), math.sin(ang))) * r.uniform(*ln)))

	def f(co, nrm):
		p = Vector((co[axes[0]], co[axes[1]]))
		best = 9.0
		for a, ab in segs:
			t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
			best = min(best, (a + ab * t - p).length)
		if best > w:
			return 0.0, 0.0
		g = 1.0 - best / w
		return -depth * g, 0.3 * g
	return f


def torn(seed, n, depth, width):
	"""A torn hem: V-shaped bites (radians wide) at random places round the edge. Returns th -> how far up."""
	r = random.Random(seed)
	cuts = [(r.uniform(0, TAU), r.uniform(0.55, 1.0) * depth, r.uniform(0.6, 1.4) * width) for _ in range(n)]

	def z(th):
		v = 0.0
		for c, d, w in cuts:
			a = abs((th - c + math.pi) % TAU - math.pi)
			if a < w:
				v = max(v, d * (1.0 - a / w))
		return v
	return z


def bvh_of(*obs):
	vs, fs = [], []
	for ob in obs:
		mw = ob.matrix_world
		o = len(vs)
		vs += [mw @ v.co for v in ob.data.vertices]
		fs += [[o + i for i in p.vertices] for p in ob.data.polygons]
	return BVHTree.FromPolygons(vs, fs)


def hit(bvh, P, d, reach=0.5):
	"""Shoot a ray from outside (P - d*reach) along d: (surface point, outward normal) or None."""
	d = Vector(d).normalized()
	h, n, _, _ = bvh.ray_cast(Vector(P) - d * reach, d, reach * 2)
	if h is None:
		print("RAY MISS", tuple(round(x, 3) for x in P))
		return None
	n = n.normalized()
	return h, (n if n.dot(d) < 0 else -n)


def rivet_set(name, seed, spots, r=0.010, sink=None, pal=None):
	"""Iron rivet domes at (point, outward normal) spots: one piece, sunk a little into what they hold."""
	spots = [s for s in spots if s is not None]

	def build(rnd):
		bm = bmesh.new()
		for P, n in spots:  # round domes standing clear of a curved host (squashed ones shimmered)
			rr = r * rnd.uniform(0.95, 1.08)
			M = Matrix.Translation(P - n * (sink if sink is not None else 0.2 * rr)) @ \
				n.to_track_quat('Z', 'Y').to_matrix().to_4x4() @ Matrix.Diagonal((1, 1, 0.85, 1))
			bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=4, radius=rr, matrix=M)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	c = sum((P for P, _ in spots), Vector()) / len(spots)
	ext = max(0.05, max((P - c).length for P, _ in spots) * 2 + 0.03)
	return sk.stone(name, seed, (ext, ext, max(0.05, ext * 0.5)), tuple(c), cracks=0, chips=0.0, pal=pal or sk.IRON,
	                build=build, dents=0)


def merge(*builds):
	"""Several shape builders as one bmesh (one piece, one bake)."""
	def build(rnd):
		bm = bmesh.new()
		for b in builds:
			part = b(rnd)
			me = bpy.data.meshes.new("tmp")
			part.to_mesh(me)
			part.free()
			bm.from_mesh(me)
			bpy.data.meshes.remove(me)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return build


def obox(P, u, v, n, su, sv, sn):
	"""A box builder at P with its sides along u, v, n."""
	def build(rnd):
		bm = bmesh.new()
		M = Matrix((u * su, v * sv, n * sn)).transposed().to_4x4()
		M.translation = P
		bmesh.ops.create_cube(bm, size=1.0, matrix=M)
		return bm
	return build


def buckle(name, seed, C, nrm, w, h, bar, thick, up=(0, 0, 1)):
	"""A real buckle: a frame with a centre bar and the prong lying across it. C = back face centre, nrm out."""
	C, nn, up = Vector(C), Vector(nrm).normalized(), Vector(up)
	v = (up - nn * up.dot(nn)).normalized()
	u = v.cross(nn).normalized()

	def frame(rnd):
		bm = bmesh.new()
		pts = []
		for ox, oy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
			pts.append((C + u * (ox * w / 2) + v * (oy * h / 2), C + u * (ox * (w / 2 - bar)) + v * (oy * (h / 2 - bar))))
		rows = [[bm.verts.new(o), bm.verts.new(i_), bm.verts.new(i_ + nn * thick), bm.verts.new(o + nn * thick)]
		        for o, i_ in pts]
		for i in range(4):
			j = (i + 1) % 4
			for k in range(4):
				k2 = (k + 1) % 4
				bm.faces.new((rows[i][k], rows[j][k], rows[j][k2], rows[i][k2]))
		return bm
	mid = C + nn * (thick * 0.45)
	b = merge(frame, obox(mid, u, v, nn, bar * 0.8, h - 2 * bar, thick * 0.85),
	          obox(C + nn * (thick + 0.0012) + u * (w / 4 - bar / 4), u, v, nn, w / 2 - bar * 0.6, bar * 0.5, 0.009))
	return sk.stone(name, seed, (max(w, 0.06), 0.05, max(h, 0.06)), tuple(C), cracks=0, chips=0.3, pal=sk.IRON,
	                build=b, dents=12)


def panel(grid, thick, nrm):
	"""A thick bendy leather sheet through a grid of points (rows top to bottom), thickness along nrm."""
	def build(rnd):
		bm = bmesh.new()
		nn = Vector(nrm).normalized()
		R, Cn = len(grid), len(grid[0])
		F = [[bm.verts.new(Vector(p)) for p in row] for row in grid]
		B = [[bm.verts.new(Vector(p) + nn * thick) for p in row] for row in grid]
		for r in range(R - 1):
			for c in range(Cn - 1):
				bm.faces.new((F[r][c], F[r][c + 1], F[r + 1][c + 1], F[r + 1][c]))
				bm.faces.new((B[r][c], B[r + 1][c], B[r + 1][c + 1], B[r][c + 1]))
		loop = [(0, c) for c in range(Cn)] + [(r, Cn - 1) for r in range(1, R)] + \
		       [(R - 1, c) for c in range(Cn - 2, -1, -1)] + [(r, 0) for r in range(R - 2, 0, -1)]
		for k in range(len(loop)):
			(r1, c1), (r2, c2) = loop[k], loop[(k + 1) % len(loop)]
			bm.faces.new((F[r1][c1], F[r2][c2], B[r2][c2], B[r1][c1]))
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return build


def surf_path(bvh, rays):
	"""Points + outward normals where rays (origin_near_surface, inward dir) meet a surface."""
	pts, nors = [], []
	for P, d in rays:
		h = hit(bvh, P, d)
		if h:
			pts.append(h[0])
			nors.append(h[1])
	return pts, nors


def ring_rays(z, rx, ry, a0, a1, n, cy=0.01, cx=0.0):
	"""Rays aimed in at a vertical axis from round an ellipse at height z, angles a0..a1 (deg, -90 = front)."""
	out = []
	for k in range(n):
		a = math.radians(a0 + (a1 - a0) * k / (n - 1))
		P = Vector((cx + rx * math.cos(a), cy + ry * math.sin(a), z))
		out.append((P, Vector((cx, cy, z)) - P))
	return out


# ------------------------------------------------------------------ the body
def torso_r(z):
	"""Torso half-width / half-depth at height z (a barrel chest)."""
	T = ((0.90, 0.215, 0.165), (1.00, 0.225, 0.175), (1.12, 0.235, 0.185), (1.24, 0.240, 0.185),
	     (1.33, 0.205, 0.160), (1.40, 0.120, 0.110))
	if z <= T[0][0]:
		return T[0][1:]
	for a, b in zip(T, T[1:]):
		if z <= b[0]:
			k = (z - a[0]) / (b[0] - a[0])
			return (a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k)
	return T[-1][1:]


TORSO_Y = 0.01


def _ang(co, cy=TORSO_Y):
	return math.atan2(co.y - cy, co.x)


def build_body():
	"""Returns (cloth, gear): the big cloth pieces and the small leather/iron gear (two picture sheets)."""
	L, G = [], []
	rings = [((0, TORSO_Y, z), *torso_r(z)) for z in (0.90, 1.00, 1.12, 1.24, 1.33, 1.40)]
	jerkin = sk.stone("body_jerkin", 400, (0.48, 0.37, 0.50), (0, TORSO_Y, 1.15), cracks=0, chips=0.4,
	                  pal=sk.LEATHER, build=loft(rings, n=32, pw=2.4), bevel=2.0,
	                  detail=combo(leather(400, 0.003),
	                               seam(lambda co: abs(abs(co.x) - 0.12), lambda co: co.z, face=lambda n: n.y < -0.3),
	                               seam(lambda co: abs(co.x), lambda co: co.z, face=lambda n: n.y > 0.3),
	                               seam(lambda co: abs(co.y - TORSO_Y), lambda co: co.z, face=lambda n: abs(n.x) > 0.7),
	                               seam(lambda co: abs(co.z - 1.30), lambda co: _ang(co) * 0.2),
	                               seam(lambda co: abs(co.z - 1.075), lambda co: _ang(co) * 0.2)))
	L.append(jerkin)
	jb = bvh_of(jerkin)
	# belt: a thick leather band, stitched along both edges, iron rivets all round, a real buckle in front
	bz0, bz1 = 0.955, 1.055
	brx, bry = torso_r(1.0)
	ox, oy = brx + 0.03, bry + 0.03
	belt = sk.stone("body_belt", 401, (0.5, 0.4, 0.1), (0, TORSO_Y, 1.0), cracks=0, chips=0.6, pal=sk.LEATHER,
	                build=shell([(0, TORSO_Y, bz0, ox, oy), (0, TORSO_Y, bz1, ox, oy)], n=40, thick=0.04),
	                detail=combo(leather(401, 0.0015),
	                             seam(lambda co: abs(co.z - bz0 - 0.013), lambda co: _ang(co) * 0.24),
	                             seam(lambda co: abs(co.z - bz1 + 0.013), lambda co: _ang(co) * 0.24)))
	L.append(belt)
	bb = bvh_of(belt)
	by = TORSO_Y - oy
	G.append(buckle("body_buckle", 402, (0, by + 0.012, 1.005), (0, -1, 0), 0.13, 0.115, 0.026, 0.03))
	spots = []
	for k in range(16):
		a = -90 + 22.5 * k
		if abs(a + 90) < 40:
			continue  # the buckle and its tail
		ar = math.radians(a)
		spots.append(hit(bb, (ox * 1.3 * math.cos(ar), TORSO_Y + oy * 1.3 * math.sin(ar), 1.005),
		                 (-math.cos(ar), -math.sin(ar), 0)))
	G.append(rivet_set("body_beltrivets", 440, spots, r=0.012))
	# the belt's tail end: through the buckle, along the belt to his left, punched holes
	tp, tn = surf_path(bb, ring_rays(1.005, ox * 1.4, oy * 1.4, -84, -52, 7))
	G.append(sk.surface_strap("body_belttail", 441, tp, tn, 0.07, bb, thick=0.014, lift=0.016, cols=5,
	                          rivet_every=99, pal=sk.LEATHER,
	                          detail=combo(leather(441, 0.002), holes([P + n * 0.03 for P, n in zip(tp[2:6], tn[2:6])]))))
	# quilted skirt from under the belt to above the knee, flaring out, ragged hem, stitched hem band
	sk_rings = [(0, TORSO_Y, 0.97, brx + 0.012, bry + 0.012), (0, TORSO_Y + 0.01, 0.84, 0.30, 0.235),
	            (0, TORSO_Y + 0.02, 0.70, 0.355, 0.28), (0, TORSO_Y + 0.02, 0.62, 0.37, 0.31)]
	hem = torn(403, 9, 0.035, 0.16)
	skirt = sk.stone("body_skirt", 403, (0.74, 0.58, 0.36), (0, 0.02, 0.80), cracks=0, chips=0.0, pal=sk.QUILT,
	                 build=shell(sk_rings, n=48, thick=0.035,
	                             rfun=lambda i, th: 1.0 + 0.03 * i / 3 * math.sin(6 * th + 1.0),
	                             zfun=lambda i, th: (0.025 * math.sin(5 * th) + 0.012 * math.sin(11 * th + 2) + hem(th)
	                                                 + 0.065 * max(0.0, -math.sin(th)) ** 3)  # front hem lifted: the knees clear it (owner Dec 10)
	                             if i == 3 else 0.0),
	                 detail=combo(quilt((0, 0, 0.6), (0, 0, 1), 0.33),
	                              seam(lambda co: abs(co.z - 0.715), lambda co: _ang(co) * 0.33, w=0.007)), bevel=0.5)
	L.append(skirt)
	kb = bvh_of(skirt)
	# the wool cape over the shoulders (longer at the back): deep folds, torn hem, stitched hem, back seam, a patch
	cape = [(0, 0.02, 1.47, 0.165, 0.155), (0, 0.02, 1.41, 0.27, 0.225), (0, 0.025, 1.35, 0.37, 0.27),
	        (0, 0.03, 1.28, 0.475, 0.31), (0, 0.03, 1.20, 0.51, 0.33), (0, 0.035, 1.12, 0.525, 0.345)]
	cape_hem = torn(404, 16, 0.065, 0.10)

	def cape_r(i, th):
		k = i / (len(cape) - 1)
		f = 0.7 * math.sin(7 * th + 0.6) + 0.35 * math.sin(11 * th + 2.0) + 0.3 * (abs(math.sin(4.5 * th + 0.4)) - 0.6)
		return 1.0 + (0.015 + 0.10 * k * k) * f

	def cape_z(i, th):  # hem: front higher, the back hangs lower, torn
		back, front = max(0.0, math.sin(th)), max(0.0, -math.sin(th))
		if i == len(cape) - 2:  # the front opens up gradually (no fold-over)
			return 0.07 * front ** 3
		if i != len(cape) - 1:
			return 0.0
		return (-0.12 * back ** 1.5 + 0.14 * front ** 3 + 0.02 * math.sin(9 * th) + 0.012 * math.sin(17 * th + 1.0)
		        + cape_hem(th) * (1.0 - front))
	capeo = sk.stone("body_cape", 404, (1.0, 0.7, 0.4), (0, 0.03, 1.28), cracks=0, chips=0.0, pal=sk.WOOL,
	                 build=shell(cape, n=72, thick=0.035, rfun=cape_r, zfun=cape_z,
	                             a0=lambda i: -math.pi / 2 + math.radians(14 + 5.0 * i),
	                             a1=lambda i: 1.5 * math.pi - math.radians(14 + 5.0 * i)), bevel=0.6, grain=1.5,
	                 detail=combo(wool(404),
	                              seam(lambda co: abs(co.z - 1.17), lambda co: _ang(co, 0.03) * 0.45, w=0.008,
	                                   depth=0.004, dash=0.03),
	                              seam(lambda co: abs(co.x), lambda co: co.z, face=lambda n: n.y > 0.4, w=0.008),
	                              patch((0.13, 1.29), 0.13, 0.11, face=lambda n: n.y > 0.4)))
	L.append(capeo)
	cb = bvh_of(capeo)
	# a leather mantle over the shoulders, hanging on the cape and following its folds (same fold pattern, 4.5 cm out)
	mz = (1.325, 1.28, 1.20)
	mant = []
	for z in mz:
		j = max(k for k in range(len(cape) - 1) if cape[k][2] >= z)
		t = (cape[j][2] - z) / (cape[j][2] - cape[j + 1][2])
		mant.append((j, t, tuple(cape[j][q] + (cape[j + 1][q] - cape[j][q]) * t for q in range(5))))

	def mant_r(i, th):
		j, t, (cx, cy, z, rx, ry) = mant[i]
		f = ((1 - t) * cape[j][3] * cape_r(j, th) + t * cape[j + 1][3] * cape_r(j + 1, th)) / rx
		return f + 0.045 / ry

	mhem = torn(409, 18, 0.03, 0.08)

	def mant_z(i, th):  # dagged (scalloped) bottom edge, only ever upward (the cape widens below)
		return (0.035 * abs(math.sin(9 * th + 0.5)) ** 0.6 + abs(mhem(th))) if i == len(mz) - 1 else 0.0
	G.append(sk.stone("body_mantle", 409, (1.1, 0.75, 0.15), (0, 0.03, 1.27), cracks=0, chips=0.6, pal=sk.LEATHER,
	                  build=shell([m[2] for m in mant], n=72, thick=0.02, rfun=mant_r, zfun=mant_z,
	                              a0=lambda i: -math.pi / 2 + math.radians(45 + 3.5 * i),
	                              a1=lambda i: 1.5 * math.pi - math.radians(45 + 3.5 * i)), bevel=0.5,
	                  detail=combo(leather(409, 0.003),
	                               seam(lambda co: abs(co.z - 1.245), lambda co: _ang(co, 0.03) * 0.5, w=0.007),
	                               scratches(409, 10, (-0.5, 1.2), (0.5, 1.32), axes=(0, 2)),
	                               patch((0.36, 1.26), 0.09, 0.06, face=lambda n: n.y > 0.3))))
	# hood: an open sheet round the back and sides of the helm, peaked at the back; its bottom flares out over the
	# cape with a torn edge; deep folds; a thick rolled rim round the face opening
	hood = [(0, 0.045, 1.35, 0.45, 0.355), (0, 0.035, 1.39, 0.32, 0.28), (0, 0.03, 1.46, 0.235, 0.24),
	        (0, 0.02, 1.54, 0.205, 0.225), (0, 0.015, 1.61, 0.185, 0.21), (0, 0.02, 1.685, 0.155, 0.185),
	        (0, 0.06, 1.72, 0.09, 0.12), (0, 0.10, 1.745, 0.03, 0.045), (0, 0.115, 1.755, 0.006, 0.008)]  # tip closed (owner Dec 10: hole on top)
	OPEN = [math.radians(d) for d in (64, 60, 55, 50, 42, 30, 6, 1, 1)]  # face opening half-angle per ring (shut above the rim)
	AMP = (0.06, 0.05, 0.045, 0.035, 0.028, 0.016, 0.01, 0.01, 0.0)
	hood_hem = torn(405, 14, 0.035, 0.12)

	def hood_r(i, th):
		return 1.0 + AMP[i] * (0.7 * math.sin(5 * th + 0.3 * i) + 0.4 * math.sin(9 * th + 1.3)
		                       + 0.25 * math.sin(13 * th + 0.7 * i))

	def hood_z(i, th):
		return (hood_hem(th) + 0.012 * math.sin(7 * th)) if i == 0 else 0.0
	a0 = lambda i: -math.pi / 2 + OPEN[i]  # noqa: E731
	a1 = lambda i: 1.5 * math.pi - OPEN[i]  # noqa: E731
	# owner Dec 10: "the hood needs more texture ... the red dress, with little diamonds": quilted like the skirt
	L.append(sk.stone("body_hood", 405, (0.8, 0.66, 0.42), (0, 0.05, 1.55), cracks=0, chips=0.0, pal=sk.QUILT,
	                  build=shell(hood, n=40, thick=0.04, a0=a0, a1=a1, rfun=hood_r, zfun=hood_z), bevel=0.6, grain=1.5,
	                  detail=combo(quilt((0, 0.04, 1.35), (0, 0, 1), 0.24, period=0.062, depth=0.008),
	                               seam(lambda co: abs(co.x), lambda co: co.z, face=lambda n: n.y > 0.3, w=0.008),
	                               seam(lambda co: abs(co.z - 1.40), lambda co: _ang(co, 0.035) * 0.33, w=0.007),
	                               patch((0.10, 1.57), 0.08, 0.09, face=lambda n: n.y > 0.4),
	                               patch((-0.14, 1.44), 0.07, 0.06, face=lambda n: n.y > 0.3))))

	def hood_pt(i, a):
		cx, cy, z, rx, ry = hood[i]
		f = hood_r(i, a)
		return Vector((cx + rx * f * math.cos(a), cy + ry * f * math.sin(a), z + hood_z(i, a)))
	rim = [hood_pt(i, a0(i)) for i in range(6)]
	rim += [hood_pt(5, -math.pi / 2 + OPEN[5] * (1 - 2 * t / 4)) for t in range(1, 4)]
	rim += [hood_pt(i, a1(i)) for i in range(5, -1, -1)]
	rr = [0.03, 0.029, 0.027, 0.025, 0.023, 0.022, 0.021, 0.021, 0.021, 0.022, 0.023, 0.025, 0.027, 0.029, 0.03]
	L.append(sk.stone("body_hoodrim", 406, (0.6, 0.3, 0.4), tuple(sum(rim, Vector()) / len(rim)), cracks=0, chips=0.0,
	                  pal=sk.WOOL, build=loft([(P, r, r * 0.85) for P, r in zip(rim, rr)], n=10,
	                                          rfun=lambda i, th: 1.0 + 0.12 * math.sin(3 * th + 1.7 * i)),
	                  detail=wool(406, 0.003), bevel=0.5, grain=1.3))
	# a long hood tail hanging down his back from the peak (its own swinging part, g_hoodtail)
	tail = [((0, 0.12, 1.76), 0.045, 0.04), ((0, 0.235, 1.725), 0.043, 0.038), ((0, 0.29, 1.645), 0.04, 0.035),
	        ((0, 0.315, 1.555), 0.036, 0.031), ((0, 0.34, 1.475), 0.032, 0.028), ((0, 0.385, 1.405), 0.028, 0.024),
	        ((0, 0.43, 1.365), 0.02, 0.017), ((0, 0.452, 1.352), 0.009, 0.008)]
	L.append(sk.stone("body_hoodtail", 408, (0.1, 0.45, 0.5), (0, 0.34, 1.5), cracks=0, chips=0.0, pal=sk.QUILT,
	                  build=loft(tail, n=12, rfun=lambda i, th: 1.0 + 0.1 * math.sin(3 * th + i)), bevel=0.5, grain=1.4,
	                  detail=combo(quilt((0, 0.2, 1.74), (0, 0.5, -0.87), 0.045, period=0.045, depth=0.005), seam(lambda co: abs(co.x), lambda co: co.z,
	                                                      face=lambda n: n.y > 0.5, w=0.006))))
	# a dark neck under the helm (nothing hollow shows inside the hood)
	L.append(sk.stone("body_neck", 407, (0.16, 0.16, 0.14), (0, 0.02, 1.40), cracks=0, chips=0.0, pal=sk.WOOL,
	                  build=loft([((0, 0.02, 1.30), 0.10, 0.095), ((0, 0.02, 1.44), 0.085, 0.08),
	                              ((0, 0.02, 1.47), 0.08, 0.075)], n=16)))
	# cape clasp: two iron bosses on the cape's front edges, a short chain sagging between them
	bos = [hit(cb, (sx * 0.175, -0.6, 1.335), (0, 1, 0)) for sx in (-1, 1)]
	if all(bos):
		G.append(sk.stone("body_clasp", 442, (0.3, 0.06, 0.08), (0, bos[0][0].y, 1.335), cracks=0, chips=0.3,
		                  pal=sk.IRON, dents=20,
		                  build=merge(*[loft([(P - n * 0.012, 0.027, 0.027), (P + n * 0.006, 0.03, 0.03),
		                                      (P + n * 0.015, 0.022, 0.022), (P + n * 0.019, 0.009, 0.009)], n=12)
		                                for P, n in bos])))
		A, B = bos[0][0] + bos[0][1] * 0.012, bos[1][0] + bos[1][1] * 0.012
		G.append(sk.chain("body_claspchain", 443, [A, (A + B) * 0.5 + Vector((0, -0.012, -0.05)), B],
		                  link_len=0.042, minor=0.0075))
	# hip tassets: riveted leather flaps hanging from the belt over the skirt's sides
	for sx in (-1, 1):
		grid = []
		for r, (z, x) in enumerate(((1.03, 0.235), (0.95, 0.258), (0.86, 0.283), (0.77, 0.308))):
			row = []
			for c in range(5):
				y = (c / 4 - 0.5) * (0.17 + 0.02 * r) + TORSO_Y
				zz = z + ((0.012 * math.sin(c * 2.1 + sx) - (0.02 if c in (1, 3) else 0.0)) if r == 3 else 0.0)
				row.append((sx * (x + 0.006 * math.sin(c * 1.7 + r)), y, zz))
			grid.append(row)
		tas = sk.stone("body_tasset_%s" % ("l" if sx > 0 else "r"), 444 + (sx > 0), (0.1, 0.2, 0.28),
		               (sx * 0.30, TORSO_Y, 0.90), cracks=0, chips=0.8, pal=sk.LEATHER,
		               build=panel(grid, 0.016, (sx, 0, 0)),
		               detail=combo(leather(444, 0.003), scratches(444 + sx, 6, (-0.08, 0.76), (0.09, 0.95), axes=(1, 2)),
		                            seam(lambda co: abs(abs(co.y - TORSO_Y) - (0.07 + 0.03 * (1.0 - co.z) / 0.26)),
		                                 lambda co: co.z)))
		G.append(tas)
		tb = bvh_of(tas)
		G.append(rivet_set("body_tasrivets_%s" % ("l" if sx > 0 else "r"), 446 + (sx > 0),
		                   [hit(tb, (sx * 0.29, TORSO_Y + dy, 0.975), (-sx, 0, 0)) for dy in (-0.05, 0.05)], r=0.011))
	# a leather pouch on his left back hip, flap stitched, iron stud
	pn = Vector((0.715, 0.70, 0))
	pc = Vector((0.20, 0.136, 0.965)) + pn * 0.06
	pouch = sk.stone("body_pouch", 448, (0.12, 0.075, 0.13), tuple(pc), cracks=0, chips=0.5, pal=sk.LEATHER,
	                 round_=0.7, rot=(0, 0, -46), detail=combo(leather(448, 0.003),
	                                                         seam(lambda co: abs(co.z - 0.975), lambda co: co.x + co.y)))
	G.append(pouch)
	G.append(rivet_set("body_pouchstud", 449, [hit(bvh_of(pouch), pc + pn * 0.2 + Vector((0, 0, 0.0)), -pn)], r=0.012))
	G += build_chest(jb)
	G += build_belt_things(bb, kb)
	return L, G


def build_chest(jb):
	"""The front of the jerkin: a stitched placket, two buckled straps, riveted iron plates, a shackle on a ring."""
	G = []
	pp, pn = surf_path(jb, [((0, -0.4, z), (0, 1, 0)) for z in (1.30, 1.25, 1.20, 1.15, 1.10, 1.06)])
	G.append(sk.surface_strap("body_placket", 450, pp, pn, 0.075, jb, thick=0.024, lift=-0.014, cols=5,
	                          rivet_every=99, pal=sk.LEATHER,
	                          detail=combo(leather(450, 0.002),
	                                       seam(lambda co: abs(abs(co.x) - 0.026), lambda co: co.z))))
	plk = bvh_of(G[-1])
	G.append(rivet_set("body_plstuds", 451, [hit(plk, (0, -0.4, z), (0, 1, 0)) for z in (1.18, 1.09)], r=0.012))
	straps = []
	for k, z in enumerate((1.135, 1.225)):
		rx, ry = torso_r(z)
		sp, sn = surf_path(jb, ring_rays(z, rx * 1.5, ry * 1.5, -145, -35, 13))
		w = 0.042
		st = sk.surface_strap("body_strap%d" % k, 430 + k, sp, sn, w, jb, thick=0.028, lift=-0.006, cols=5,
		                      rivet_every=99, pal=sk.LEATHER,
		                      detail=combo(leather(430 + k, 0.002),
		                                   seam(lambda co, z=z: abs(abs(co.z - z) - 0.013), lambda co: co.x, w=0.004,
		                                        depth=0.0025)))
		G.append(st)
		straps.append(st)
		stb = bvh_of(st)
		bx = 0.05 if k == 0 else -0.05
		h_ = hit(stb, (bx, -0.4, z), (0, 1, 0))
		if h_:
			G.append(buckle("body_sbuckle%d" % k, 432 + k, h_[0] - Vector((0, 0, 0)) + Vector((0, 0.004, 0)),
			                (0, -1, 0), 0.055, 0.07, 0.011, 0.016))
		# the strap's end coming out of the buckle, holes punched in it
		sgn = 1 if bx > 0 else -1
		ep, en = surf_path(jb, ring_rays(z, rx * 1.5, ry * 1.5, -90 + sgn * 22, -90 + sgn * 44, 6))
		G.append(sk.surface_strap("body_stail%d" % k, 434 + k, ep, en, 0.026, jb, thick=0.016, lift=0.016, cols=4,
		                          rivet_every=99, pal=sk.LEATHER,
		                          detail=combo(leather(434 + k, 0.002),
		                                       holes([P + n * 0.03 for P, n in zip(ep[2:], en[2:])]))))
		# rivets where the strap runs under the cape
		G.append(rivet_set("body_srivets%d" % k, 436 + k,
		                   [hit(stb, P + n * 0.3, -n) for P, n in zip(sp[1:3], sn[1:3])] +
		                   [hit(stb, P + n * 0.3, -n) for P, n in zip(sp[-3:-1], sn[-3:-1])], r=0.009))
	# riveted iron plates on the belly, beside the placket
	for sx in (-1, 1):
		qp, qn = surf_path(jb, [((sx * x, -0.4, 1.085), (0, 1, 0)) for x in (0.05, 0.08, 0.11, 0.14, 0.165)])
		G.append(sk.surface_strap("body_plate_%s" % ("l" if sx > 0 else "r"), 452 + (sx > 0), qp, qn, 0.042, jb,
		                          thick=0.014, lift=-0.006, cols=5, rivet_every=2, rivet_r=0.007,
		                          detail=scratches(452 + sx, 4, (-0.17, 1.065), (0.17, 1.105), ln=(0.02, 0.05))))
	# a D-ring riveted on the upper strap (his right) with an open shackle hanging from it
	h_ = hit(bvh_of(straps[1]), (-0.13, -0.4, 1.205), (0, 1, 0))
	if h_:
		rc = h_[0] + Vector((0, -0.012, 0))
		G.append(sk.iron_ring("body_dring", 454, rc, Vector((1, 0, 0)), 0.02, 0.0055))
		z0 = rc.z - 0.02
		y0 = rc.y - 0.008
		pin = loft([((rc.x - 0.04, y0, z0), 0.008, 0.008), ((rc.x + 0.04, y0, z0), 0.008, 0.008)], n=8)
		path = [(rc.x - 0.034, y0, z0 - 0.004), (rc.x - 0.034, y0, z0 - 0.045)]
		for k in range(1, 8):
			a = math.pi + math.pi * k / 8
			path.append((rc.x + 0.034 * math.cos(a), y0, z0 - 0.045 + 0.034 * math.sin(a)))
		path += [(rc.x + 0.034, y0, z0 - 0.045), (rc.x + 0.034, y0, z0 - 0.004)]
		u = loft([(p, 0.0085, 0.0085) for p in path], n=8)
		G.append(sk.stone("body_shackle", 455, (0.09, 0.03, 0.1), (rc.x, y0, z0 - 0.04), cracks=0, chips=0.3,
		                  pal=sk.IRON, build=merge(pin, u), dents=20))
	return G


def build_belt_things(bb, kb):
	"""Iron key ring with keys on his right hip, a padlock on his left: both hang on leather loops from the belt
	and lie over the skirt (never inside it)."""
	L = []
	for side, x in (("key", -0.135), ("lock", 0.135)):
		top = hit(bb, (x, -0.5, 0.975), (0, 1, 0))
		s1 = hit(kb, (x, -0.5, 0.92), (0, 1, 0))
		s2 = hit(kb, (x, -0.5, 0.875), (0, 1, 0))
		pts = [top[0] + top[1] * 0.004 + Vector((0, 0, 0.02)), s1[0] + s1[1] * 0.013, s2[0] + s2[1] * 0.013]
		L.append(sk.strap("body_%sloop" % side, 456 + len(L), pts, [top[1], s1[1], s2[1]], 0.03, thick=0.012,
		                  rivet_every=99, pal=sk.LEATHER))
	# the key ring lies against the skirt, the keys fanned out below it, alternating in front/behind the ring
	s = hit(kb, (-0.135, -0.5, 0.835), (0, 1, 0))
	nrm = s[1]
	down = (Vector((0, 0, -1)) - nrm * nrm.dot(Vector((0, 0, -1)))).normalized()
	kc = s[0] + nrm * 0.045
	L.append(sk.iron_ring("body_keyring", 410, kc, nrm, 0.042, 0.007, up=-down))
	side = nrm.cross(down).normalized()
	for i, (dx, ln, tilt) in enumerate(((-0.03, 0.11, 24), (-0.015, 0.135, 11), (0.0, 0.125, 0),
	                                    (0.015, 0.10, -12), (0.03, 0.09, -24))):
		dv = (down * math.cos(math.radians(tilt)) + side * math.sin(math.radians(tilt))).normalized()
		off = nrm * (-0.026, -0.013, 0.007, 0.02, 0.033)[i]
		top = kc + down * 0.042 + side * dx + off
		bit = top + dv * ln
		sv = nrm.cross(dv).normalized()

		def key_build(rnd, top=top, bit=bit, dv=dv, sv=sv, i=i):
			bm = bmesh.new()
			parts = [(top + dv * 0.012, 0.016, 0.006), ((top + bit) * 0.5, 0.0075, (bit - top).length / 2 - 0.004),
			         (top + dv * 0.04, 0.012, 0.004), (bit - dv * 0.012 + sv * 0.012, 0.012, 0.009),
			         (bit - dv * 0.028 + sv * 0.010, 0.009, 0.005)]
			for P, sx_, sz_ in parts:
				M = Matrix((sv * sx_ * 2, nrm * 0.008, -dv * sz_ * 2)).transposed().to_4x4()
				M.translation = P
				bmesh.ops.create_cube(bm, size=1.0, matrix=M)
			sk._torus(bm, top - dv * 0.004, nrm, -dv, 0.015, 0.0045, seg=10, mseg=4)
			bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
			return bm
		L.append(sk.stone("body_key%d" % i, 411 + i, (0.04, 0.02, 0.13), tuple((top + bit) * 0.5), cracks=0,
		                  chips=0.2, pal=sk.IRON, build=key_build, dents=10))
	# the padlock: a fat iron body with a keyhole, its shackle through a ring on the loop
	s = hit(kb, (0.135, -0.5, 0.82), (0, 1, 0))
	nrm = s[1]
	down = (Vector((0, 0, -1)) - nrm * nrm.dot(Vector((0, 0, -1)))).normalized()
	pc = s[0] + nrm * 0.032
	sv = nrm.cross(down).normalized()

	def lock_build(rnd):
		bm = bmesh.new()
		M = Matrix((sv * 0.078, nrm * 0.036, -down * 0.072)).transposed().to_4x4()
		M.translation = pc
		bmesh.ops.create_cube(bm, size=1.0, matrix=M)
		sk._torus(bm, pc - down * 0.05, nrm, -down, 0.026, 0.0065, seg=10, mseg=4)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	L.append(sk.stone("body_padlock", 415, (0.08, 0.05, 0.12), tuple(pc), cracks=0, chips=0.3, pal=sk.IRON,
	                  build=lock_build, dents=20,
	                  detail=holes([pc + nrm * 0.018 - down * 0.008], r=0.008, depth=0.006)))
	return L


def skirt_ry(z):
	"""How far the quilted skirt reaches out front/back at height z (the apron hangs just outside it)."""
	T = ((0.97, 0.187), (0.84, 0.235), (0.70, 0.28), (0.62, 0.31))
	if z >= T[0][0]:
		return T[0][1]
	for a, b in zip(T, T[1:]):
		if z >= b[0]:
			return a[1] + (b[1] - a[1]) * (a[0] - z) / (a[0] - b[0])
	return T[-1][1]


def build_flaps():
	"""Front apron and back flap: long scuffed leather tucked under the belt, bent folds, torn bottoms,
	stitched borders, iron studs and a riveted cross strap."""
	out = []
	for tag, sgn, seed, zb in (("apron", -1, 420, 0.47), ("back", 1, 421, 0.53)):
		zs = (1.02, 0.94, 0.82, 0.70, 0.58, zb)
		r_ = random.Random(seed)
		bite = {r_.randrange(1, 8), r_.randrange(1, 8)}
		grid = []
		for r, z in enumerate(zs):
			hw = 0.10 + 0.015 * r / 5
			row = []
			for c in range(9):
				t = c / 8 - 0.5
				x = 2 * t * hw
				y0 = TORSO_Y + sgn * (0.17 if r == 0 else skirt_ry(z) + 0.045)
				y = y0 + sgn * 0.012 * math.sin(x * 28 + seed) * (r / 5)
				zz = z
				if r == 5:
					zz += 0.02 * math.sin(x * 40 + seed) + (0.035 if c in bite else 0.0) + r_.uniform(-0.008, 0.008)
				row.append((x, y, zz))
			grid.append(row)
		hw_z = lambda z: 0.10 + 0.015 * (1.02 - z) / 0.55  # noqa: E731
		flap = sk.stone("flap_%s" % tag, seed, (0.24, 0.1, 0.55), (0, TORSO_Y + sgn * 0.22, 0.75), cracks=0,
		                chips=0.8, pal=sk.LEATHER, build=panel(grid, 0.022, (0, sgn, 0)),
		                detail=combo(leather(seed, 0.0035),
		                             seam(lambda co, f=hw_z: abs(abs(co.x) - (f(co.z) - 0.017)), lambda co: co.z),
		                             seam(lambda co: abs(co.z - 0.925), lambda co: co.x),
		                             scratches(seed, 14, (-0.1, 0.5), (0.1, 0.92)),
		                             patch((0.04 * -sgn, 0.80), 0.07, 0.06, face=lambda n, s=sgn: n.y * s > 0.5)))
		out.append(flap)
		fb = bvh_of(flap)
		out.append(rivet_set("flap_%sstuds" % tag, seed + 2,
		                     [hit(fb, (x, TORSO_Y + sgn * 0.5, 0.905), (0, -sgn, 0)) for x in (-0.075, 0.0, 0.075)],
		                     r=0.012))
		cp, cn = surf_path(fb, [((x, TORSO_Y + sgn * 0.5, 0.66), (0, -sgn, 0)) for x in (-0.1, -0.05, 0.0, 0.05, 0.1)])
		out.append(sk.surface_strap("flap_%sband" % tag, seed + 4, cp, cn, 0.035, fb, thick=0.02, lift=-0.01, cols=4,
		                            rivet_every=99, pal=sk.LEATHER, detail=leather(seed + 4, 0.002)))
		bnd = bvh_of(out[-1])
		out.append(rivet_set("flap_%sbandriv" % tag, seed + 6,
		                     [hit(bnd, (x, TORSO_Y + sgn * 0.5, 0.66), (0, -sgn, 0)) for x in (-0.085, 0.085)], r=0.011))
	return [o for o in out if o.name.startswith("flap_apron")], [o for o in out if o.name.startswith("flap_back")]


# ------------------------------------------------------------------ head
HELM_C = Vector((0, -0.035, 1.55))


def build_head():
	C = HELM_C
	# egg-shaped (owner Dec 10: "too squared"): narrower at the jaw, widest at the eyes, dome on top
	rings = [((C.x, C.y, 1.43), 0.084, 0.094), ((C.x, C.y, 1.46), 0.099, 0.109), ((C.x, C.y, 1.53), 0.108, 0.118),
	         ((C.x, C.y + 0.002, 1.57), 0.108, 0.118), ((C.x, C.y + 0.004, 1.615), 0.097, 0.107),
	         ((C.x, C.y + 0.006, 1.645), 0.074, 0.083), ((C.x, C.y + 0.008, 1.665), 0.036, 0.04)]
	fy = C.y - 0.118 + 0.008  # nose bar sunk 8 mm into the round mask (no shimmer)
	eyes = [(-0.043, 1.570, 0.028, 0.0085), (0.043, 1.570, 0.028, 0.0085)]
	holes_ = [(x * 0.022, 1.475 + r * 0.021) for r in range(3) for x in range(-2, 3) if not (r == 2 and abs(x) == 2)]
	helm = sk.stone("head_helm", 500, (0.22, 0.24, 0.27), tuple(C), cracks=0, chips=0.6, pal=sk.IRON,
	                build=loft(rings, n=32, pw=2.2), dents=60, bevel=2.0,  # owner Dec 10: rounder mask
	                detail=combo(helm_face(eyes, holes_),
	                             seam(lambda co: abs(abs(co.x) - 0.074), lambda co: co.z, face=lambda n: n.y < -0.3,
	                                  stitch=0.0, w=0.004, depth=0.003),
	                             scratches(500, 10, (-0.1, 1.44), (0.1, 1.66), ln=(0.015, 0.05), depth=0.0012)))
	L = [helm]
	hb = bvh_of(helm)
	# riveted brow ridge round the front and a nose bar down the middle
	pts, nors = [], []
	for k in range(9):
		a = math.radians(-90 - 62 + 124 * k / 8)
		ca, sa = math.cos(a), math.sin(a)
		x, y = 0.105 * _se(ca, 2.2), 0.115 * _se(sa, 2.2)  # brow sits on the narrowing dome
		pts.append(Vector((C.x + x, C.y + y, 1.594)))
		nors.append(Vector((x / 0.105 ** 2, y / 0.115 ** 2, 0)).normalized())
	L.append(sk.strap("head_brow", 501, pts, nors, 0.034, thick=0.018, rivet_every=2, rivet_r=0.009))
	L.append(sk.strap("head_nose", 502, [Vector((0, fy, z)) for z in (1.584, 1.555, 1.53, 1.505)],
	                  [Vector((0, -1, 0))] * 4, 0.022, thick=0.016, rivet_every=2, rivet_r=0.007))
	# a riveted chin band round the jaw, a crest band from the brow over the top to the back
	cp, cn = surf_path(hb, ring_rays(1.452, 0.3, 0.3, -160, -20, 11, cy=C.y))
	L.append(sk.surface_strap("head_chin", 503, cp, cn, 0.03, hb, thick=0.014, lift=-0.005, cols=5, rivet_every=2,
	                          rivet_r=0.0065, mid_rivets=True))
	crest = []
	for k in range(9):
		a = math.radians(25 + 140 * k / 8)  # angle from the front, round over the top
		P = Vector((0, C.y - 0.3 * math.cos(a), 1.55 + 0.3 * math.sin(a)))
		crest.append((P, Vector((0, C.y, 1.55)) - P))
	kp, kn = surf_path(hb, crest)
	kp, kn = zip(*[(p, n) for p, n in zip(kp, kn) if p.z > 1.58 or p.y > C.y])
	L.append(sk.surface_strap("head_crest", 504, list(kp), list(kn), 0.03, hb, thick=0.014, lift=-0.005, cols=5,
	                          rivet_every=2, rivet_r=0.0065, mid_rivets=True))
	# rivet rows down both cheek plates
	L.append(rivet_set("head_rivets", 505, [hit(hb, (sx * 0.092, -0.4, z), (0, 1, 0)) for sx in (-1, 1)
	                                        for z in (1.475, 1.50, 1.525, 1.55)], r=0.009))
	return L


def eyes(eye_m):
	fy = HELM_C.y - 0.118
	return [sk.blob("eye_%d" % i, (sx * 0.043, fy - 0.0005, 1.570), (0.024, 0.004, 0.0055), eye_m)
	        for i, sx in enumerate((-1, 1))]


# ------------------------------------------------------------------ arm (his right, -X; mirrored for the left)
SH = Vector((-0.30, 0.0, 1.22))   # shoulder hinge (centre of the round shoulder)
EL = Vector((-0.41, 0.02, 0.985))  # elbow
WR = Vector((-0.455, 0.0, 0.79))   # wrist


def _arm_cx(z):
	k = (SH.z - z) / (SH.z - EL.z)
	return SH.x - 0.025 + (EL.x - SH.x + 0.025) * k


def build_arm():
	up = [((SH.x - 0.015, SH.y, SH.z + 0.085), 0.05, 0.05), ((SH.x - 0.02, SH.y, SH.z + 0.055), 0.095, 0.095),
	      ((SH.x - 0.025, SH.y, SH.z), 0.125, 0.12), ((-0.355, 0.01, 1.10), 0.115, 0.11),
	      ((EL.x, EL.y, EL.z + 0.02), 0.104, 0.10), ((EL.x, EL.y, EL.z - 0.04), 0.096, 0.094)]
	A = {"arm_upper": sk.stone("arm_upper", 600, (0.25, 0.25, 0.40), (-0.34, 0.01, 1.12), cracks=0, chips=0.0,
	                           pal=sk.QUILT, build=loft(up, n=20), detail=quilt(SH, EL - SH, 0.11, 0.06, 0.008),
	                           bevel=0.5)}
	# three riveted iron lames hanging from under the cape over the outside of the upper arm, like roof tiles
	for k, (zt, zb, rt, rb) in enumerate(((1.15, 1.065, 0.105, 0.15), (1.085, 1.005, 0.10, 0.14),
	                                      (1.025, 0.95, 0.095, 0.13))):
		cxt, cxb = _arm_cx(zt), _arm_cx(zb)
		rings = [(cxt, 0.01, zt, rt, rt * 0.95), ((cxt + cxb) / 2, 0.01, (zt + zb) / 2, (rt + rb) / 2, (rt + rb) / 2 * 0.95),
		         (cxb, 0.01, zb, rb, rb * 0.95), (cxb, 0.01, zb - 0.008, rb - 0.007, (rb - 0.007) * 0.95)]
		a0_, a1_ = 0.55 * math.pi, 1.45 * math.pi
		sl = (rb - rt) / (zt - zb)
		spots = []
		for a in (0.78 * math.pi, math.pi, 1.22 * math.pi):
			z = zb + 0.02
			rr = rt + (rb - rt) * (zt - z) / (zt - zb)
			n = Vector((math.cos(a), math.sin(a), sl)).normalized()
			spots.append((Vector((cxb + rr * math.cos(a), 0.01 + rr * 0.95 * math.sin(a), z)), n))

		def lame_build(rnd, rings=rings, spots=spots):
			bm = shell(rings, n=18, thick=0.011, a0=a0_, a1=a1_)(rnd)
			for P, n in spots:
				sk._rivet(bm, P - n * 0.001, n, 0.0105)
			bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
			return bm
		A["arm_lame%d" % k] = sk.stone("arm_lame%d" % k, 620 + k, (0.2, 0.3, 0.1), (cxb - 0.1, 0.01, (zt + zb) / 2),
		                               cracks=0, chips=0.4, pal=sk.IRON, build=lame_build, dents=25,
		                               detail=scratches(620 + k, 4, (-0.6, 0.94), (-0.3, 1.15), axes=(0, 2),
		                                                ln=(0.02, 0.05), depth=0.0012))
	ax = (WR - EL).normalized()
	fo = [(EL + ax * -0.01, 0.094, 0.092), (EL + ax * 0.07, 0.097, 0.095), (EL + ax * 0.10, 0.09, 0.088)]
	A["arm_cuff"] = sk.stone("arm_cuff", 601, (0.2, 0.2, 0.14), tuple(EL + ax * 0.05), cracks=0, chips=0.0,
	                         pal=sk.QUILT, build=loft(fo, n=18), detail=quilt(EL, ax, 0.095, 0.06, 0.007), bevel=0.5)
	wr = [(EL + ax * 0.095, 0.087, 0.085), (EL + ax * 0.15, 0.084, 0.08), (WR + ax * -0.01, 0.078, 0.074)]
	A["arm_wrap"] = sk.stone("arm_wrap", 602, (0.17, 0.17, 0.12), tuple(EL + ax * 0.15), cracks=0, chips=0.0,
	                         pal=sk.LINEN, build=loft(wr, n=18, rfun=lambda i, th: 1.0 + 0.04 * math.sin(3 * th + 2 * i)),
	                         detail=wraps(EL, ax, 0.08), bevel=0.4)
	gl = [(WR + ax * -0.025, 0.084, 0.082), (WR + ax * 0.02, 0.094, 0.09), (WR + ax * 0.045, 0.09, 0.086)]
	A["arm_glove"] = sk.stone("arm_glove", 603, (0.19, 0.19, 0.07), tuple(WR + ax * 0.01), cracks=0, chips=0.5,
	                          pal=sk.LEATHER, build=loft(gl, n=18), detail=leather(603), bevel=1.0)
	# the glove's flared gauntlet cuff, stitched round its top
	gc = [(WR + ax * -0.055, 0.104, 0.10), (WR + ax * -0.025, 0.097, 0.094), (WR + ax * 0.012, 0.091, 0.088)]
	top_c = WR + ax * -0.055
	A["arm_gcuff"] = sk.stone("arm_gcuff", 605, (0.21, 0.21, 0.07), tuple(WR + ax * -0.02), cracks=0, chips=0.6,
	                          pal=sk.LEATHER, build=loft(gc, n=20, rfun=lambda i, th: 1.0 + 0.03 * math.sin(4 * th)),
	                          bevel=1.0, detail=combo(leather(605),
	                                                   seam(lambda co: abs((co - top_c).dot(ax) - 0.012),
	                                                        lambda co: math.atan2(co.y - WR.y, co.x - WR.x) * 0.1)))
	# the fist: a chunky gloved block, a row of knuckles across the front, the thumb across them
	F = WR + ax * 0.115
	A["arm_fist"] = sk.stone("arm_fist", 604, (0.12, 0.13, 0.13), tuple(F + Vector((0, 0.01, 0))), cracks=0,
	                         chips=0.6, pal=sk.LEATHER, round_=0.6, detail=leather(604, 0.002))
	knucks = []
	for i in range(4):
		z = F.z + 0.04 - i * 0.03
		A["arm_knuck%d" % i] = sk.stone("arm_knuck%d" % i, 610 + i, (0.085, 0.06, 0.036), (F.x - 0.004, F.y - 0.055, z),
		                                 cracks=0, chips=0.3, pal=sk.LEATHER, round_=0.8, rot=(0, 0, 0))
		knucks.append(A["arm_knuck%d" % i])
	A["arm_thumb"] = sk.stone("arm_thumb", 615, (0.05, 0.075, 0.045), (F.x + 0.045, F.y - 0.045, F.z + 0.035),
	                          cracks=0, chips=0.3, pal=sk.LEATHER, round_=0.8, rot=(0, -25, 15))
	kb = bvh_of(*knucks)
	A["arm_studs"] = rivet_set("arm_studs", 616, [hit(kb, (F.x - 0.004 + dx, F.y - 0.4, F.z + 0.04 - i * 0.03), (0, 1, 0))
	                                              for i in range(4) for dx in (-0.02, 0.02)], r=0.0085)
	return A


UPPER_ARM = ("arm_upper", "arm_lame")


# ------------------------------------------------------------------ leg (his right, -X; mirrored for the left)
HIP = Vector((-0.15, 0.01, 0.76))
KNEE = Vector((-0.155, -0.005, 0.42))
ANKLE = Vector((-0.155, 0.0, 0.11))


def build_leg():
	th = [((HIP.x + 0.01, HIP.y, 0.86), 0.10, 0.10), ((HIP.x, HIP.y, 0.76), 0.125, 0.125),
	      ((HIP.x - 0.005, HIP.y - 0.005, 0.60), 0.14, 0.14), ((KNEE.x, KNEE.y, 0.47), 0.13, 0.13),
	      ((KNEE.x, KNEE.y, 0.40), 0.115, 0.118)]
	L = {"leg_thigh": sk.stone("leg_thigh", 700, (0.28, 0.28, 0.48), (HIP.x, HIP.y, 0.63), cracks=0, chips=0.0,
	                           pal=sk.TROUSER, build=loft(th, n=24, rfun=lambda i, a: 1.0 + 0.04 * math.sin(3 * a + i)),
	                           detail=combo(wool(700, 0.003),
	                                        seam(lambda co: abs(co.y - HIP.y), lambda co: co.z, face=lambda n: n.x < -0.6),
	                                        patch((HIP.x + 0.02, 0.58), 0.08, 0.07, face=lambda n: n.y < -0.5)),
	                           bevel=0.5)}
	sh = [((KNEE.x, KNEE.y, 0.45), 0.112, 0.115), ((KNEE.x, KNEE.y, 0.37), 0.125, 0.125),
	      ((KNEE.x, KNEE.y + 0.005, 0.345), 0.118, 0.12)]
	L["leg_shin"] = sk.stone("leg_shin", 701, (0.25, 0.25, 0.14), (KNEE.x, KNEE.y, 0.39), cracks=0, chips=0.0,
	                         pal=sk.TROUSER, build=loft(sh, n=20, rfun=lambda i, a: 1.0 + 0.05 * math.sin(4 * a + 2 * i)),
	                         detail=wool(701, 0.003), bevel=0.5)
	# linen wraps binding the trousers from the boot cuff up under the knee
	wp = [((KNEE.x, KNEE.y, 0.38), 0.125, 0.128), ((KNEE.x, KNEE.y, 0.395), 0.14, 0.143),
	      ((KNEE.x, KNEE.y, 0.43), 0.135, 0.138), ((KNEE.x, KNEE.y, 0.455), 0.11, 0.113)]
	L["leg_wrap"] = sk.stone("leg_wrap", 706, (0.28, 0.28, 0.08), (KNEE.x, KNEE.y, 0.42), cracks=0, chips=0.0,
	                         pal=sk.LINEN, build=loft(wp, n=24, rfun=lambda i, a: 1.0 + 0.03 * math.sin(3 * a + 1.3 * i)),
	                         detail=wraps(KNEE, Vector((0, 0, 1)), 0.135, width=0.022), bevel=0.4)
	# iron knee guard: a riveted dome cop over the front, a fan wing on the outside
	x = KNEE.x
	cop = loft([((x, -0.095, 0.43), 0.072, 0.078), ((x, -0.135, 0.43), 0.07, 0.074), ((x, -0.162, 0.43), 0.052, 0.055),
	            ((x, -0.172, 0.43), 0.02, 0.02)], n=16, pw=2.3)
	wing = loft([((x - 0.11, -0.04, 0.43), 0.06, 0.065), ((x - 0.152, -0.04, 0.43), 0.058, 0.06),
	             ((x - 0.162, -0.04, 0.43), 0.035, 0.035)], n=14, pw=2.3)
	L["leg_kneecop"] = sk.stone("leg_kneecop", 707, (0.18, 0.16, 0.16), (x - 0.04, -0.12, 0.43), cracks=0, chips=0.4,
	                            pal=sk.IRON, build=merge(cop, wing), dents=30,
	                            detail=scratches(707, 6, (-0.25, 0.37), (-0.05, 0.49), ln=(0.015, 0.04), depth=0.0012))
	cb = bvh_of(L["leg_kneecop"])
	L["leg_kneeriv"] = rivet_set("leg_kneeriv", 708, [hit(cb, (x + dx, -0.4, 0.43 + dz), (0, 1, 0))
	                                                  for dx, dz in ((-0.05, 0.04), (0.05, 0.04), (-0.05, -0.04),
	                                                                 (0.05, -0.04))] +
	                             [hit(cb, (x - 0.4, -0.04, 0.43 + dz), (1, 0, 0)) for dz in (-0.035, 0.035)], r=0.009)
	# tall leather boot shaft, two buckled straps round it, a torn fold-down cuff
	bs = [((ANKLE.x, ANKLE.y + 0.005, 0.10), 0.085, 0.095), ((ANKLE.x, ANKLE.y + 0.005, 0.20), 0.095, 0.10),
	      ((ANKLE.x, ANKLE.y, 0.33), 0.105, 0.11)]
	L["leg_bootshaft"] = sk.stone("leg_bootshaft", 702, (0.21, 0.22, 0.24), (ANKLE.x, 0.0, 0.22), cracks=0,
	                              chips=0.5, pal=sk.LEATHER, build=loft(bs, n=24), bevel=1.0,
	                              detail=combo(leather(702),
	                                           seam(lambda co: abs(co.y - 0.004), lambda co: co.z, face=lambda n: n.x < -0.6),
	                                           scratches(702, 6, (-0.1, 0.1), (0.1, 0.3), axes=(1, 2))))
	for k, z in enumerate((0.165, 0.255)):
		f = (z - 0.10) / 0.10 if z < 0.20 else (z - 0.20) / 0.13
		rx = (0.085 + 0.01 * f) if z < 0.20 else (0.095 + 0.01 * f)
		ry = (0.095 + 0.005 * f) if z < 0.20 else (0.10 + 0.01 * f)
		cy = ANKLE.y + 0.005 if z < 0.20 else ANKLE.y + 0.005 * (1 - f)
		L["leg_bstrap%d" % k] = sk.stone("leg_bstrap%d" % k, 709 + k, (0.25, 0.25, 0.04), (ANKLE.x, cy, z), cracks=0,
		                                 chips=0.4, pal=sk.LEATHER,
		                                 build=shell([(ANKLE.x, cy, z - 0.014, rx + 0.014, ry + 0.014),
		                                              (ANKLE.x, cy, z + 0.014, rx + 0.014, ry + 0.014)], n=28, thick=0.022),
		                                 detail=leather(709 + k, 0.0015))
		L["leg_bbuckle%d" % k] = buckle("leg_bbuckle%d" % k, 711 + k, (ANKLE.x - rx - 0.014 + 0.004, cy, z), (-1, 0, 0),
		                                0.036, 0.042, 0.008, 0.012)
	cuff_t = torn(703, 5, 0.018, 0.3)
	L["leg_cuff"] = sk.stone("leg_cuff", 703, (0.25, 0.25, 0.08), (ANKLE.x, 0.0, 0.345), cracks=0, chips=0.6,
	                         pal=sk.LEATHER,
	                         build=shell([(ANKLE.x, 0.0, 0.31, 0.128, 0.133), (ANKLE.x, 0.0, 0.385, 0.138, 0.143)],
	                                     n=32, thick=0.03,
	                                     zfun=lambda i, a: (0.008 * math.sin(3 * a) - cuff_t(a)) if i == 1 else 0.0),
	                         detail=combo(leather(703),
	                                      seam(lambda co: abs(co.z - 0.33), lambda co: math.atan2(co.y, co.x - ANKLE.x) * 0.13)))
	# boot foot: heel to toe, chunky and blunt, iron toe cap, a thick sole with a heel, hobnails, an instep strap
	ft = [((ANKLE.x, 0.10, 0.075), 0.072, 0.03), ((ANKLE.x, 0.06, 0.085), 0.088, 0.075),
	      ((ANKLE.x, -0.04, 0.075), 0.095, 0.07), ((ANKLE.x, -0.13, 0.06), 0.092, 0.056),
	      ((ANKLE.x, -0.175, 0.052), 0.075, 0.042)]
	L["leg_foot"] = sk.stone("leg_foot", 704, (0.19, 0.30, 0.15), (ANKLE.x, -0.04, 0.07), cracks=0, chips=0.6,
	                         pal=sk.LEATHER, build=loft([(Vector(c), rx, rz) for c, rx, rz in ft], n=20, pw=2.6),
	                         detail=combo(leather(704), seam(lambda co: abs(co.x - ANKLE.x), lambda co: co.y,
	                                                         face=lambda n: n.z > 0.6)), bevel=1.0)
	cap = [((ANKLE.x, -0.11, 0.058), 0.106, 0.072), ((ANKLE.x, -0.15, 0.055), 0.104, 0.066),
	       ((ANKLE.x, -0.19, 0.05), 0.08, 0.05), ((ANKLE.x, -0.202, 0.05), 0.045, 0.03)]
	L["leg_toecap"] = sk.stone("leg_toecap", 705, (0.21, 0.1, 0.13), (ANKLE.x, -0.15, 0.055), cracks=0, chips=0.4,
	                           pal=sk.IRON, build=loft(cap, n=20, pw=2.6), dents=30)
	tb = bvh_of(L["leg_toecap"])
	L["leg_toeriv"] = rivet_set("leg_toeriv", 712, [hit(tb, (ANKLE.x + 0.3 * math.cos(math.radians(a)), -0.12,
	                                                         0.058 + 0.3 * math.sin(math.radians(a))),
	                                                     (-math.cos(math.radians(a)), 0, -math.sin(math.radians(a))))
	                                                 for a in (15, 50, 90, 130, 165)], r=0.0085)
	so = [((ANKLE.x, 0.125, 0.03), 0.07, 0.03), ((ANKLE.x, 0.06, 0.028), 0.088, 0.028),
	      ((ANKLE.x, -0.04, 0.02), 0.098, 0.02), ((ANKLE.x, -0.13, 0.02), 0.096, 0.02),
	      ((ANKLE.x, -0.185, 0.025), 0.08, 0.022), ((ANKLE.x, -0.212, 0.03), 0.05, 0.018)]
	L["leg_sole"] = sk.stone("leg_sole", 713, (0.21, 0.35, 0.06), (ANKLE.x, -0.04, 0.025), cracks=0, chips=0.7,
	                         pal=sk.TROUSER, build=loft([(Vector(c), rx, rz) for c, rx, rz in so], n=20, pw=3.5),
	                         bevel=0.8, detail=leather(713, 0.003))
	sb = bvh_of(L["leg_sole"])
	L["leg_hob"] = rivet_set("leg_hob", 714, [hit(sb, (ANKLE.x + sx * 0.3, y, 0.022), (-sx, 0, 0))
	                                          for sx in (-1, 1) for y in (0.08, 0.02, -0.04, -0.10, -0.15)], r=0.009)
	fb = bvh_of(L["leg_foot"])
	ip, inn = surf_path(fb, [((ANKLE.x + 0.3 * math.cos(math.radians(a)), 0.03, 0.06 + 0.3 * math.sin(math.radians(a))),
	                          (-math.cos(math.radians(a)), 0, -math.sin(math.radians(a)))) for a in range(10, 171, 20)])
	L["leg_fstrap"] = sk.surface_strap("leg_fstrap", 715, ip, inn, 0.032, fb, thick=0.02, lift=-0.006, cols=4,
	                                   rivet_every=99, pal=sk.LEATHER, detail=leather(715, 0.002))
	L["leg_fbuckle"] = buckle("leg_fbuckle", 716, ip[1] + inn[1] * 0.008, inn[1], 0.03, 0.048, 0.007, 0.014,
	                          up=(0, -1, 0))
	return L


UPPER_LEG = ("leg_thigh",)
SHIN = ("leg_shin", "leg_bootshaft", "leg_cuff", "leg_wrap", "leg_kneecop", "leg_kneeriv", "leg_bstrap", "leg_bbuckle")
FOOT = ("leg_foot", "leg_toecap", "leg_toeriv", "leg_sole", "leg_hob", "leg_fstrap", "leg_fbuckle")


# ------------------------------------------------------------------ build
def build(out, preview=None, sil=False):
	ck.reset()
	sk.setup(os.path.join(tempfile.gettempdir(), "chain_warden_bake"), gz=(0.0, 1.8), sil=sil, mirror=("arm_", "leg_"))
	eye_m = ck.eye_mat(_lin((1.0, 0.42, 0.08)))

	with ck.part("body", (0, 0, 0)):
		cloth, gear = build_body()
	# the cape (+ its clasp) swings on its own hinge at the neck; the hood tail on its own at the peak
	ck._parts["g_cape"] = Vector((0, 0.02, 1.47))
	ck._parts["g_hoodtail"] = Vector((0, 0.13, 1.75))
	ck._parts["g_hood"] = Vector((0, 0.03, 1.42))  # owner Dec 10: the hood sways like the shoulders
	for o in bpy.context.scene.objects:
		if o.name.startswith(("body_cape", "body_clasp", "body_mantle")):
			o["part"] = "g_cape"
		elif o.name.startswith("body_hoodtail"):
			o["part"] = "g_hoodtail"
		elif o.name.startswith(("body_hood", "body_hoodrim")):
			o["part"] = "g_hood"
	with ck.part("g_head", (0, -0.01, 1.44)):
		head = build_head()
		eyes(eye_m)
	brx, bry = torso_r(1.0)
	ck._parts["g_apron"] = Vector((0, TORSO_Y - bry - 0.06, 1.0))
	ck._parts["g_flap"] = Vector((0, TORSO_Y + bry + 0.06, 1.0))
	aprons, flaps = build_flaps()
	for o in aprons:
		o["part"] = "g_apron"
	for o in flaps:
		o["part"] = "g_flap"
	with ck.part("g_arm_r", tuple(SH)):
		arm = build_arm()
	with ck.part("g_leg_r", tuple(HIP)):
		leg = build_leg()
	for tag, lows, res in (("warden_body", cloth, 2048), ("warden_gear", gear + aprons + flaps, 2048),
	                       ("warden_head", head, 2048), ("warden_arm", list(arm.values()), 2048),
	                       ("warden_leg", list(leg.values()), 2048)):
		sk.bake_group(tag, lows, res)
	with ck.part("g_arm_l", (-SH.x, SH.y, SH.z)):
		sk.mirror_copy(list(arm.values()), "_m")
	with ck.part("g_leg_l", (-HIP.x, HIP.y, HIP.z)):
		sk.mirror_copy(list(leg.values()), "_m")
	for sd, sx in (("r", 1), ("l", -1)):
		ck._parts["g_fore_" + sd] = Vector((sx * EL.x, EL.y, EL.z))
		ck._parents["g_fore_" + sd] = "g_arm_" + sd
		ck._parts["g_shin_" + sd] = Vector((sx * KNEE.x, KNEE.y, KNEE.z))
		ck._parents["g_shin_" + sd] = "g_leg_" + sd
		ck._parts["g_foot_" + sd] = Vector((sx * ANKLE.x, ANKLE.y, ANKLE.z))
		ck._parents["g_foot_" + sd] = "g_shin_" + sd
	for o in bpy.context.scene.objects:
		sd = "l" if o.name.endswith("_m") else "r"
		if o.name.startswith("arm_") and not o.name.startswith(UPPER_ARM):
			o["part"] = "g_fore_" + sd
		elif o.name.startswith(SHIN):
			o["part"] = "g_shin_" + sd
		elif o.name.startswith(FOOT):
			o["part"] = "g_foot_" + sd
	meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
	print("PIECES", len(meshes))
	bad = sk.shimmer_check([o for o in meshes if "eye" not in o.name])
	for b_ in bad:
		print("SHIMMER", *b_)
	print("SHIMMER_COUNT", len(bad))
	ck.save(out, preview)


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	sil = "sil" in args
	args = [a for a in args if a != "sil"]
	out = args[0] if args else str(GAME / "assets" / "models" / "monsters" / (MODELS[0] + ".glb"))
	build(out, args[1] if len(args) > 1 else None, sil)
