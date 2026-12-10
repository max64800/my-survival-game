"""F1317: the Soot Moth at Chain Warden detail ("same level of details and amazability", owner Dec 10).

Same moth as soot_moth_v0 (owner-approved shape, Dec 9 rounds 1-4: shaggy fur, mantis grab arms with spikes and pale
fangs, two-piece feathery antennae, three-piece wings with a bone to every corner), now built the stone_kit way:
every part is a carved high-detail copy baked onto a low one, painted by hand in numpy (like the Chain Warden).
  - wings: real torn bites and burn holes in the outline, raised branching veins + cross-veins (cells), scale rows,
    zig-zag bands, ringed glowing eye-spots, smouldering edges and hole rims, ember dust; a pillow bulge and a wave
  - fur: hundreds of flat layered locks (ruff, chest, banded belly fringes, face) with strand grooves + ember grains
  - legs: segmented chitin plates (grooves + raised lips), pitting, dark spikes; fangs with growth rings
  - antennae: twice the barbs, flat feather blades whose tips glow faintly
Node names and pivots are the same as v0 (src/combat/monster_model.gd _tag_forged goes by them).
Bake groups are named glow_* so the game's dive blaze still lights them; the eyes keep their eye* material.

Run: blender --background --factory-startup --python monster_soot_moth_v1.py -- [out.glb] [preview.png]
"""
import math
import os
import random
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy  # noqa: E402
import bmesh  # noqa: E402
import creature_kit as ck  # noqa: E402
import stone_kit as sk  # noqa: E402
import monster_chain_warden as cw  # noqa: E402  (shape helpers: loft, merge, _frame)
import monster_soot_moth as v0  # noqa: E402  (outlines, body shape, the wing cut)
from mathutils import Vector, kdtree, noise  # noqa: E402

MODELS = ["soot_moth_v1"]
GAME = Path(__file__).resolve().parents[3]
TAU = 2 * math.pi
BODY_Z, WING_Z = v0.BODY_Z, v0.WING_Z
WING_CUTS = (0.19, 0.3, 0.44, 0.58, 0.68)  # where each wing is cut into its 6 "bones" (out from the middle, m)
WING_BONES = ("wing", "web_in", "web_mid", "web_out", "web_tip", "web_end")
HIND_DROP = 0.045  # the hind wing sits this much under the fore wing (>1 cm clear where they overlap: rule 2)
c3 = sk.c3


def _lin(c):
	return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c)


def moth_h(co):
	"""Dark->light along the wing (charcoal root, rust tips); the antennae get lighter toward their tips."""
	if co.y < -0.33:
		return 0.75 + 0.25 * min(1.0, max(0.0, (co.z - 0.68) / 0.3))
	return 0.12 + 0.88 * min(1.0, max(0.0, (abs(co.x) - 0.1) / 0.55))


FUR = dict(id=7, lo=c3(50, 40, 35), hi=c3(156, 134, 114), speck=c3(164, 144, 124), chip=c3(110, 92, 80),
           edge=c3(184, 166, 146), edge_amt=0.5, rough=0.96, specks=0.35)
WING = dict(id=8, lo=c3(30, 20, 18), hi=c3(160, 70, 32), speck=c3(190, 116, 64), chip=c3(120, 70, 40),
            edge=c3(206, 136, 84), edge_amt=0.45, rough=0.85, specks=0.45, hfun=moth_h)
CHITIN = dict(id=9, lo=c3(24, 11, 8), hi=c3(98, 46, 30), speck=c3(140, 80, 50), chip=c3(150, 90, 60),
              edge=c3(198, 126, 86), edge_amt=0.85, rough=0.42, specks=0.2)
FANG = sk.LINEN  # pale bone (no glow)


# ------------------------------------------------------------------ shape builders
def add_tube(bm, pts, r0, r1, n=6, flat=1.0, up=None, rfun=None, closed=False):
	"""A tapered tube along pts into bm. flat < 1 squashes it into a ribbon (a fur lock, a feather blade) across `up`."""
	pts = [Vector(p) for p in pts]
	m = len(pts)

	def tan(i):
		if closed:
			return (pts[(i + 1) % m] - pts[(i - 1) % m]).normalized()
		return (pts[min(m - 1, i + 1)] - pts[max(0, i - 1)]).normalized()
	t0 = tan(0)
	if up is not None:
		w = Vector(up) - t0 * t0.dot(Vector(up))
		if w.length < 1e-5:
			w = cw._frame(t0)[1]
	else:
		w = cw._frame(t0)[1]
	w.normalize()
	rows = []
	for i in range(m):
		t = tan(i)
		w = w - t * t.dot(w)  # carried along the curve (no sudden twist)
		if w.length < 1e-6:
			w = cw._frame(t)[1]
		w.normalize()
		u = t.cross(w)
		k = i / (m - 1) if m > 1 else 0.0
		r = (r0 + (r1 - r0) * k) * (rfun(k) if rfun else 1.0)
		rows.append([bm.verts.new(pts[i] + u * (r * math.cos(TAU * j / n)) + w * (r * flat * math.sin(TAU * j / n)))
		             for j in range(n)])
	for i in range(m if closed else m - 1):
		i2 = (i + 1) % m
		for j in range(n):
			j2 = (j + 1) % n
			bm.faces.new((rows[i][j], rows[i][j2], rows[i2][j2], rows[i2][j]))
	if not closed:
		c0 = bm.verts.new(pts[0])
		tip = bm.verts.new(pts[-1] + tan(m - 1) * r1 * 0.8)
		for j in range(n):
			j2 = (j + 1) % n
			bm.faces.new((rows[0][j2], rows[0][j], c0))
			bm.faces.new((rows[-1][j], rows[-1][j2], tip))


def tubes(specs):
	def build(rnd):
		bm = bmesh.new()
		for s in specs:
			add_tube(bm, **s)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		return bm
	return build


def egg(C, rx, ry, rz, n=12, m=9):
	"""An egg along y (rings for cw.loft)."""
	C = Vector(C)
	rings = []
	for i in range(m):
		a = -math.pi / 2 + math.pi * (i + 0.5) / m
		f = math.cos(a)
		rings.append(((C.x, C.y + ry * math.sin(a), C.z), rx * f, rz * f))
	return cw.loft(rings, n=n)


def stone(name, seed, size, pal, build, detail, bevel=0.12, grain=0.6):
	return sk.stone(name, seed, size, (0, 0, 0), cracks=0, chips=0.0, pal=pal, build=build, dents=0,
	                detail=detail, bevel=bevel, grain=grain)


# ------------------------------------------------------------------ carved details
def fur(seed, amp=0.0024):
	"""Strand grooves running back along the body, soft clumps, and ember grains caught in the fur (they glow)."""
	off = Vector((seed * 1.7, seed * 0.9, seed * 2.6))

	def f(co, nrm):
		p = co + off
		n1 = noise.noise(Vector((p.x * 120.0, p.y * 18.0, p.z * 120.0)))
		g = max(0.0, 1.0 - abs(n1) / 0.14)
		push = -amp * g + 0.0018 * noise.noise(p * 28.0)
		line = 0.26 * g
		e = noise.noise(p * 62.0 + Vector((5, 2, 8)))
		if e > 0.66:
			line = min(1.0, 0.62 + (e - 0.66) * 3.0)
			push += 0.0008
		return push, line
	return f


def chitin(segs, seed):
	"""Leg armour: plates every 2 cm (a sunk groove + the next plate's raised lip), pitting; spikes darker."""
	segs = [(Vector(a), Vector(b), ra, rb) for a, b, ra, rb in segs]
	off = Vector((seed * 2.1, seed * 1.3, seed * 0.7))

	def f(co, nrm):
		best = None
		for A, B, ra, rb in segs:
			ab = B - A
			t = max(0.0, min(1.0, (co - A).dot(ab) / ab.length_squared))
			ex = (A + ab * t - co).length - (ra + (rb - ra) * t)
			if best is None or ex < best[0]:
				best = (ex, t, ab.length)
		ex, t, L = best
		p = co + off
		pit = -0.0012 * max(0.0, noise.noise(p * 90.0) - 0.3)
		if ex > 0.01:  # a spike / spur standing off the leg: black and smooth
			return pit * 0.3, 0.34
		s = t * L / 0.02
		fr = s - math.floor(s)
		g = max(0.0, 1.0 - min(fr, 1.0 - fr) / 0.12)
		lip = 0.0016 * max(0.0, 1.0 - abs(fr - 0.2) / 0.18)
		return -0.003 * g + lip + pit, 0.38 * g
	return f


def rings_along(bases, period=0.011):
	"""Fangs: growth rings out from the root, the tip a little darker."""
	bases = [Vector(b) for b in bases]

	def f(co, nrm):
		d = min((co - b).length for b in bases)
		fr = (d / period) % 1.0
		g = max(0.0, 1.0 - min(fr, 1.0 - fr) / 0.15)
		return -0.0012 * g, 0.22 * g + 0.15 * min(1.0, max(0.0, (d - 0.06) / 0.04))
	return f


class Near:
	"""Distance to polylines in the wing plane (x, y), with a width per point: sampled densely into a kd-tree."""

	def __init__(self, lines, step=0.002):
		self.pts, self.w = [], []
		for pts, w0, w1, closed in lines:
			pts = [Vector((p[0], p[1], 0)) for p in pts]
			segs = list(zip(pts, pts[1:] + pts[:1])) if closed else list(zip(pts, pts[1:]))
			tot = sum((b - a).length for a, b in segs) or 1.0
			run = 0.0
			for a, b in segs:
				L = (b - a).length
				k = max(1, int(L / step))
				for i in range(k):
					q = run + L * i / k
					self.pts.append(a.lerp(b, i / k))
					self.w.append(w0 + (w1 - w0) * q / tot)
				run += L
		self.kd = kdtree.KDTree(len(self.pts))
		for i, p in enumerate(self.pts):
			self.kd.insert(p, i)
		self.kd.balance()

	def dist(self, x, y):
		_, i, d = self.kd.find(Vector((x, y, 0)))
		return d, self.w[i]

	def profile(self, x, y, reach=0.008):
		"""Height 0..1 of a round ridge (a vein) of the stored widths at (x, y)."""
		best = 0.0
		for _, i, d in self.kd.find_range(Vector((x, y, 0)), reach):
			w = self.w[i]
			if d < w:
				best = max(best, math.sqrt(1.0 - (d / w) ** 2))
		return best


# ------------------------------------------------------------------ the wings
FORE_HOLES = [((0.62, -0.17), 0.016), ((0.36, -0.02), 0.012), ((0.69, -0.075), 0.012)]
HIND_HOLES = [((0.48, 0.30), 0.013), ((0.25, 0.30), 0.011)]


def ragged(outline, seed, bites):
	"""The outline with points every ~1.2 cm, soft scallops on the outer/back edges and torn V bites."""
	r = random.Random(seed)
	c = sum((Vector(q) for q in outline), Vector((0, 0))) / len(outline)
	out, edge_ok = [], []
	n = len(outline)
	for i in range(n):
		a, b = Vector(outline[i]), Vector(outline[(i + 1) % n])
		L = (b - a).length
		k = max(3, int(L / 0.012))
		nsc = max(1, round(L / 0.045))
		for j in range(k):
			t = j / k
			p = a.lerp(b, t)
			ok = p.x > 0.14 and min(a.x, b.x) > 0.1
			if ok and p.x > 0.26:
				p = p + (c - p).normalized() * 0.011 * (0.5 - 0.5 * math.cos(TAU * t * nsc))
			out.append(p)
			edge_ok.append(ok and p.x > 0.3)
	idx = [i for i, ok in enumerate(edge_ok) if ok]
	for _ in range(bites):
		m = r.choice(idx)
		depth, half = r.uniform(0.018, 0.034), r.choice((2, 3))
		for j in range(-half, half + 1):
			i = (m + j) % len(out)
			if edge_ok[i]:
				out[i] = out[i] + (c - out[i]).normalized() * depth * (1.0 - abs(j) / (half + 1)) * r.uniform(0.8, 1.1)
	return out


def hole_poly(C, rr, seed):
	r = random.Random(seed)
	k = 11
	return [Vector((C[0] + rr * r.uniform(0.75, 1.2) * math.cos(TAU * i / k),
	                C[1] + rr * r.uniform(0.75, 1.2) * math.sin(TAU * i / k))) for i in range(k)]


def _inside(p, poly):
	x, y = p
	ins = False
	for a, b in zip(poly, poly[1:] + poly[:1]):
		if (a.y > y) != (b.y > y) and x < a.x + (y - a.y) * (b.x - a.x) / (b.y - a.y):
			ins = not ins
	return ins


def veins_of(outline):
	"""A bone to every corner (owner, Dec 9), forks on the long ones, and cross-veins between them (the cells)."""
	B = Vector(outline[0]).lerp(Vector(outline[-1]), 0.5)
	mains, lines = [], []
	cs = [Vector(q) for q in outline[1:-1]]
	for k, q in enumerate(cs):
		tip = B.lerp(q, 0.93)
		pts = []
		for i in range(9):
			t = i / 8
			pts.append(B.lerp(tip, t) + Vector((0, 0.018 * math.sin(t * math.pi))))
		mains.append(pts)
		lines.append((pts, 0.0068, 0.0034, False))
		if (q - B).length > 0.33 and k + 1 < len(cs):  # a fork toward the middle of the next edge
			f0 = pts[5]
			f1 = B.lerp(q.lerp(cs[k + 1], 0.5), 0.92)
			lines.append(([f0, f0.lerp(f1, 0.5) + Vector((0, 0.008)), f1], 0.0046, 0.003, False))
	for a, b in zip(mains, mains[1:]):
		for ii in (4, 6):
			p, q = a[ii], b[ii]
			mid = p.lerp(q, 0.5) + (p.lerp(q, 0.5) - B).normalized() * 0.012
			lines.append(([p, mid, q], 0.0036, 0.0036, False))
	return B, lines


def wing_stone(name, outline, z0, spot, holes, bands, seed):
	edge = ragged(outline, seed, bites=5)
	hp = [hole_poly(C, r, seed + i) for i, (C, r) in enumerate(holes)]
	B, vlines = veins_of(outline)
	near_edge = Near([(edge, 0, 0, True)])
	near_hole = Near([(h, 0, 0, True) for h in hp])
	near_vein = Near(vlines)
	rnd_off = seed * 0.37

	def de(x, y):
		return near_edge.dist(x, y)[0]

	def zf(x, y):
		return v0.wing_z(x, z0) + 0.016 * min(1.0, de(x, y) / 0.09) + 0.003 * noise.noise(Vector((x * 5, y * 5, rnd_off)))

	def th(x, y):
		return 0.0045 + 0.004 * max(0.0, 1.0 - (x - 0.09) / 0.6) * min(1.0, de(x, y) / 0.05)

	def build(rnd):
		bm = bmesh.new()
		loops = [edge] + hp
		for poly in loops:
			vs = [bm.verts.new((p.x, p.y, 0.0)) for p in poly]
			for a, b in zip(vs, vs[1:] + vs[:1]):
				bm.edges.new((a, b))
		bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=bm.edges[:])
		drop = [f for f in bm.faces if not _inside(f.calc_center_median().xy, edge)
		        or any(_inside(f.calc_center_median().xy, h) for h in hp)]
		bmesh.ops.delete(bm, geom=drop, context="FACES_ONLY")
		for ax in (0, 1):  # a grid of extra points inside, so the wing can bulge and wave
			lo_, hi_ = (0.1, 0.8) if ax == 0 else (-0.3, 0.42)
			v = lo_
			while v < hi_:
				no = (1, 0, 0) if ax == 0 else (0, 1, 0)
				co = (v, 0, 0) if ax == 0 else (0, v, 0)
				bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], dist=1e-5, plane_co=co, plane_no=no)
				v += 0.035
		bmesh.ops.triangulate(bm, faces=bm.faces[:])
		out = bmesh.new()
		top, bot = {}, {}
		for v in bm.verts:
			x, y = v.co.x, v.co.y
			z, t = zf(x, y), th(x, y)
			top[v] = out.verts.new((x, y, z + t))
			bot[v] = out.verts.new((x, y, z - t))
		for f in bm.faces:
			out.faces.new([top[v] for v in f.verts])
			out.faces.new([bot[v] for v in reversed(f.verts)])
		for e in bm.edges:
			if len(e.link_faces) == 1:
				a, b = e.verts
				out.faces.new((top[a], top[b], bot[b], bot[a]))
		bm.free()
		bmesh.ops.recalc_face_normals(out, faces=out.faces[:])
		return out

	(sx_, sy_), sr = spot

	def detail(co, nrm):
		x, y = co.x, co.y
		push, line = 0.0, 0.0
		p = Vector((x, y))
		d = p - B
		r = d.length
		ang = math.atan2(d.y, d.x)
		# scale rows (shingles round the wing root)
		q = r / 0.012
		s = ang * r / 0.012 + 0.5 * math.floor(q)
		fs = s - math.floor(s)
		vv = (q + 0.35 * (1.0 - (2 * fs - 1) ** 2)) % 1.0
		push -= 0.0009 * vv
		if vv > 0.9:
			line = 0.12
		# zig-zag bands
		for r0 in bands:
			tri = abs(((ang * 28.0) / TAU * 4) % 2 - 1)
			if abs(r - r0 - 0.012 * tri) < 0.005:
				line = max(line, 0.36)
				push -= 0.001
		# veins (raised, a little darker)
		pv = near_vein.profile(x, y)
		if pv > 0:
			push += 0.0042 * pv
			line = max(line, 0.16) if pv > 0.3 else line
		# the eye-spot (round 2, like the concept sheet): a white-hot middle fading out to orange, a dark ring,
		# a rust ring and a dark rim
		ds = math.hypot(x - sx_, y - sy_) / (sr * 1.3)
		if ds < 1.08:
			if ds < 0.6:
				push, line = push + 0.0018 * (1 - ds), 0.97 - 0.33 * (ds / 0.6) ** 1.5
			elif ds < 0.72:
				line = 0.4
			elif ds < 0.95:
				push, line = push + 0.001, 0.0
			else:
				line = 0.38
		# charred edges, smouldering in places
		e = de(x, y)
		if e < 0.035:  # one smouldering band all round (round 1 looked dashed), brighter in places
			line = max(line, 0.36 * (1.0 - e / 0.035))
			if e < 0.0075:
				line = 0.72 + 0.22 * max(0.0, min(1.0, 0.5 + noise.noise(co * 30.0)))
		# burn holes: glowing rims, then char
		if hp:
			dh = near_hole.dist(x, y)[0]
			if dh < 0.005:
				line = 0.95
			elif dh < 0.024:
				line = max(line, 0.42 * (1.0 - (dh - 0.005) / 0.019) + 0.1)
				push -= 0.0012
		# ember dust settled on the wing
		ed = noise.noise(co * 80.0 + Vector((3, 9, 1)))
		if ed > 0.68:
			line, push = max(line, 0.72), push + 0.0006
		return push, line

	return stone(name, seed, (0.6, 0.4, 0.05), WING, build, detail, bevel=0.4, grain=0.35)


# ------------------------------------------------------------------ the body
def lock(R, root, out, back, ln, w, n=6):
	"""One flat fur lock: rooted in the surface, lifting off it, sweeping back, the tip curling down a little."""
	root, out, back = Vector(root), Vector(out).normalized(), Vector(back).normalized()
	side = out.cross(back)
	curl = R.uniform(-0.25, 0.25)
	pts = [root - out * 0.01,
	       root + out * ln * 0.3 + back * ln * 0.22,
	       root + out * ln * 0.5 + back * ln * 0.55 + side * ln * curl * 0.3,
	       root + out * ln * 0.48 + back * ln * 0.85 + side * ln * curl * 0.7,
	       root + out * ln * 0.36 + back * ln * 1.05 + side * ln * curl]
	# a leaf shape: narrow root, wide middle, a sharp tip (round 1's even ribbons melted into lumps)
	return dict(pts=pts, r0=w * 0.6, r1=0.0035, n=n, flat=0.45, up=out, rfun=lambda k: 1.0 + 1.1 * math.sin(math.pi * k ** 0.8))


def body_rings():
	rings = []
	for i in range(41):
		t = i / 40
		y, wdt, hgt, z = v0.body_shape(t)
		bump = 1.0
		if t > 0.42:  # the abdomen's segments: each a swollen band, pinched where they meet
			s = (t - 0.42) / 0.58 * 6
			bump = 1.0 + 0.07 * math.sin(math.pi * (s % 1.0))
		rings.append(((0, y, z), wdt * bump, hgt * bump))
	return rings


def seg_detail(seed):
	fu = fur(seed)

	def f(co, nrm):
		push, line = fu(co, nrm)
		t = (co.y + 0.25) / 0.67
		if t > 0.42:
			s = (t - 0.42) / 0.58 * 6
			fr = s % 1.0
			g = max(0.0, 1.0 - min(fr, 1.0 - fr) / 0.07)
			push -= 0.005 * g
			line = max(line, 0.32 * g + 0.14 * fr)  # pinched grooves; each band darker toward its back
			if g > 0.55:  # the deep seams between the bands smoulder (concept sheet: glowing belly rings)
				line = 0.5 + 0.38 * (g - 0.55) / 0.45
		return push, line
	return f


def build_body(R, face):
	core = cw.loft(body_rings(), n=20)
	# the neck ruff: three rows of long locks sweeping back over the shoulders (a big fluffy mane)
	ruff = []
	for row, (yy, ln, cnt) in enumerate(((-0.275, 0.13, 40), (-0.235, 0.115, 40), (-0.195, 0.095, 34))):
		for i in range(cnt):
			a = ((i + 0.5 * row) / cnt) * TAU
			out = Vector((math.cos(a), 0, math.sin(a) * 0.9))
			root = Vector((out.x * 0.09, yy, BODY_Z + out.z * 0.085))
			ruff.append(lock(R, root, out + Vector((0, 0.15, 0)), Vector((0, 1, 0)) + out * 0.35,
			                 ln * R.uniform(0.8, 1.15), R.uniform(0.016, 0.021)))
	# the chest: shingled rows of locks, staggered (top and sides thick, underneath thinner)
	chest = []
	for row in range(8):
		t = 0.03 + 0.33 * row / 7
		y, wdt, hgt, z = v0.body_shape(t)
		cnt = 22
		for i in range(cnt):
			a = (-0.18 + 1.36 * (i + 0.5 * (row % 2)) / cnt) * math.pi
			out = Vector((math.cos(a), 0, math.sin(a)))
			root = Vector((out.x * wdt * 0.85, y, z + out.z * hgt * 0.85))
			chest.append(lock(R, root, out, Vector((0, 1, 0)) + out * 0.2, R.uniform(0.075, 0.12), R.uniform(0.014, 0.019)))
		for i in range(7):  # a few under the chest
			a = R.uniform(1.25, 1.75) * math.pi
			out = Vector((math.cos(a), 0, math.sin(a)))
			root = Vector((out.x * wdt * 0.85, y, z + out.z * hgt * 0.85))
			chest.append(lock(R, root, out, Vector((0, 1, 0)), R.uniform(0.05, 0.08), 0.013))
	chest = [c for c in chest if not near_root(c["pts"])]  # (the wing roots sit there)
	ruff = [c for c in ruff if not near_root(c["pts"])]
	# the banded belly: a fringe of short locks at the front of every segment, lying back over it
	belly = []
	for s in range(6):
		t = 0.42 + 0.58 * s / 6 + 0.01
		y, wdt, hgt, z = v0.body_shape(t)
		cnt = 26 - 2 * s
		ln = 0.065 * (1.0 - 0.09 * s)
		for i in range(cnt):
			a = (-0.12 + 1.24 * (i + 0.5 * (s % 2)) / cnt) * math.pi
			out = Vector((math.cos(a), 0, math.sin(a)))
			root = Vector((out.x * wdt * 0.92, y, z + out.z * hgt * 0.92))
			belly.append(lock(R, root, out * 0.6, Vector((0, 1, -0.12)), ln * R.uniform(0.85, 1.15),
			                  R.uniform(0.012, 0.016) * (1.0 - 0.06 * s)))
	# the legs' hips sit under the chest: locks reaching down there would clash with the hip caps (rule 2)
	chest = [c for c in chest if not near_hip(c["pts"])]
	belly = [c for c in belly if not near_hip(c["pts"])]
	ruff = [c for c in ruff if not near_hip(c["pts"])]
	# rule 2: the core and all its fur are ONE piece, so the carving melts them into one surface (no clashing faces)
	return [stone("body_core", 3, (0.4, 0.6, 0.4), FUR, cw.merge(core, face, tubes(ruff + chest + belly)), seg_detail(3), bevel=0.2)]


def near_root(pts):
	return any(abs(p[0]) > 0.06 and -0.21 < p[1] < 0.03 and p[2] > BODY_Z - 0.01 for p in pts)


def near_hip(pts):
	return any(0.03 < abs(p[0]) < 0.14 and -0.27 < p[1] < 0.02 and p[2] < BODY_Z - 0.05 for p in pts)


def build_head(R, eye):
	head = Vector((0, -0.335, BODY_Z + 0.01))
	locks = []
	for i in range(46):  # face fluff, pointing out and back
		a, b = R.uniform(0, TAU), R.uniform(-0.2, 0.9)
		out = Vector((math.cos(a) * math.cos(b), -math.sin(b) * 0.6 - 0.2, math.sin(a) * math.cos(b))).normalized()
		root = head + Vector((out.x * 0.082, out.y * 0.072, out.z * 0.072))
		if root.y < head.y - 0.055 and abs(root.z - head.z - 0.015) < 0.045:
			continue  # (keep the eyes clear)
		locks.append(lock(R, root, out, Vector((0, 1, 0)) + out * 0.3, R.uniform(0.04, 0.06), 0.011))
	for sx in (-1, 1):  # the brows: shaggy ridges over the eyes
		locks.append(dict(pts=[(sx * 0.022, -0.41, BODY_Z + 0.068), (sx * 0.06, -0.407, BODY_Z + 0.076),
		                       (sx * 0.094, -0.38, BODY_Z + 0.062)], r0=0.015, r1=0.008, n=7))
	face = cw.merge(egg(head, 0.095, 0.085, 0.085), tubes(locks))  # (joined into body_core: one surface)
	# the eyes (one eye* material: the game flashes them and turns them red) in dark chitin rims
	eyes_, rims, hooks = [], [], []
	for sx in (-1, 1):
		E = Vector((sx * 0.052, -0.405, BODY_Z + 0.03))
		eyes_.append(ck.blob(tuple(E), (0.034, 0.028, 0.032), eye, seed=20 + sx, subsurf=1, jitter=0.03, detail=2))
		nE = Vector((sx * 0.45, -1, 0.1)).normalized()
		u = nE.cross(Vector((0, 0, 1))).normalized()
		v = u.cross(nE)
		ring = [E + nE * 0.006 + u * 0.035 * math.cos(TAU * k / 16) + v * 0.033 * math.sin(TAU * k / 16) for k in range(16)]
		rims.append(dict(pts=ring, r0=0.0055, r1=0.0055, n=6, closed=True))
		pts = ck.bezier((sx * 0.025, -0.4, BODY_Z - 0.045), (sx * 0.04, -0.47, BODY_Z - 0.085),
		                (sx * 0.008, -0.49, BODY_Z - 0.135), n=8)
		hooks.append(dict(pts=pts, r0=0.013, r1=0.0028, n=7))
	rim_s = stone("body_eyerim", 8, (0.15, 0.1, 0.1), CHITIN, tubes(rims), fur(8, 0.0008))
	bases = [h["pts"][0] for h in hooks]
	mouth = stone("body_mouth", 9, (0.12, 0.12, 0.12), CHITIN, tubes(hooks), rings_along(bases, 0.009))
	return face, [rim_s, mouth], eyes_


def wing_root(R):
	C = Vector((0.085, -0.09, WING_Z - 0.014))
	locks = []
	for i in range(14):
		a = R.uniform(-0.3, 1.3) * math.pi
		out = Vector((math.cos(a) * 0.6, 0, math.sin(a))).normalized()
		root = C + Vector((out.x * 0.035, R.uniform(-0.07, 0.07), out.z * 0.03))
		locks.append(lock(R, root, out, Vector((0.5, 1, 0)), R.uniform(0.04, 0.06), 0.012))
	return stone("rs_wingroot", 10, (0.1, 0.2, 0.1), FUR, cw.merge(egg(C, 0.04, 0.09, 0.035), tubes(locks)), fur(10))


def spike_specs(a, b, r_a, r_b, sx, n, length, seed):
	"""v0's two saw-tooth rows of hooked spikes (the back and inner edge of a leg piece)."""
	out = []
	d = (b - a).normalized()
	rows = []
	for want in (Vector((0, 1, 0)), Vector((-sx, 0.4, 0))):
		v = want - d * d.dot(want)
		rows.append(v.normalized())
	for i in range(n):
		t = 0.15 + 0.75 * i / max(1, n - 1)
		for k, side in enumerate(rows):
			if (i + k) % 2:
				continue
			r = r_a + (r_b - r_a) * t
			base = a.lerp(b, t) + side * r * 0.4
			ln = length * (0.75 + 0.5 * ((i * 7 + seed) % 5) / 4)
			tip = base + side * ln + d * ln * 0.45
			out.append(dict(pts=ck.bezier(base, base + side * ln * 0.7, tip, n=5), r0=0.0075, r1=0.0022, n=6))
	return out


def leg_stone(name, seed, hip, knee, foot, rt, rs, spikes, spur):
	"""One armoured leg: hip cap, thigh, knee cap, shin, wrist, two plate bands, spikes and a knee spur."""
	mid = hip.lerp(knee, 0.5) + Vector((0.008, 0, 0.012))
	specs = [dict(pts=[hip, mid, knee], r0=rt[0], r1=rt[1], n=9, rfun=lambda k: 1.0 + 0.12 * math.sin(math.pi * k)),
	         dict(pts=[knee, knee.lerp(foot, 0.5) + Vector((0, 0, -0.006)), foot], r0=rs[0], r1=rs[1], n=9)]
	for t in (0.35, 0.7):  # raised plate bands round the thigh
		c = hip.lerp(knee, t)
		dd = (knee - hip).normalized()
		rr = rt[0] + (rt[1] - rt[0]) * t
		specs.append(dict(pts=[c - dd * 0.007, c + dd * 0.007], r0=rr * 1.2, r1=rr * 1.16, n=10))
	specs += spikes
	dk = (knee - hip).normalized()
	a = knee + dk * 0.012 + Vector((0, 0.01, 0))
	specs.append(dict(pts=ck.bezier(a, a + dk * spur * 0.77 + Vector((0, 0.015, 0)), a + dk * spur + Vector((0, spur, 0.02)), n=7),
	                  r0=0.013 * spur / 0.065, r1=0.0025, n=7))
	b = cw.merge(tubes(specs), egg(hip + Vector((0.012, 0, -0.01)), rt[0] * 1.15, rt[0] * 1.15, rt[0] * 1.05, n=10, m=7),
	             egg(knee, rt[1] * 1.3, rt[1] * 1.25, rt[1] * 1.25, n=10, m=7),
	             egg(foot, rs[1] * 1.5, rs[1] * 1.5, rs[1] * 1.4, n=8, m=6))
	segs = [(hip, knee, rt[0], rt[1]), (knee, foot, rs[0], rs[1])]
	return stone(name, seed, (0.2, 0.2, 0.2), CHITIN, b, chitin(segs, seed), bevel=0.1, grain=0.5)


def build_legs():
	sx = 1
	out = {}
	hip = Vector((0.06, -0.22, BODY_Z - 0.08))
	knee = Vector((0.15, -0.2, BODY_Z - 0.18))
	foot = Vector((0.1, -0.07, BODY_Z - 0.26))
	sp = spike_specs(hip, knee, 0.027, 0.02, sx, 6, 0.042, 4) + spike_specs(knee, foot, 0.02, 0.013, sx, 7, 0.036, 6)
	out["grab"] = leg_stone("rs_grab", 21, hip, knee, foot, (0.027, 0.02), (0.02, 0.013), sp, 0.065)
	d = (foot - knee).normalized()
	sw = d.cross(Vector((0, 0, 1))).normalized()
	fangs = []
	for fs in (-1, 1):
		base = foot - d * 0.006 + sw * fs * 0.01
		fangs.append(dict(pts=ck.bezier(base, base + d * 0.05 + sw * fs * 0.03, base + d * 0.095 + sw * fs * 0.006 + Vector((0, 0, 0.012)), n=9),
		                  r0=0.0125, r1=0.0025, n=8))
	out["talon"] = stone("rs_talon", 22, (0.12, 0.12, 0.12), FANG, tubes(fangs), rings_along([f["pts"][0] for f in fangs]))
	backs, bfangs = [], []
	for j, y in ((1, -0.13), (2, -0.06)):
		hip = Vector((0.06, y, BODY_Z - 0.08))
		knee = Vector((0.155, y + 0.02, BODY_Z - 0.15))
		foot = Vector((0.12, y + 0.1 + 0.02 * j, BODY_Z - 0.22))
		sp = spike_specs(hip, knee, 0.021, 0.017, sx, 4, 0.032, j + sx) + spike_specs(knee, foot, 0.017, 0.011, sx, 5, 0.028, 2 * j + sx)
		backs.append(leg_stone(f"rs_leg{j}", 23 + j, hip, knee, foot, (0.021, 0.017), (0.017, 0.011), sp, 0.045))
		dw = (foot - knee).normalized()
		sw = dw.cross(Vector((0, 0, 1))).normalized()
		fl = []
		for fs in (-1, 1):
			base = foot - dw * 0.004 + sw * fs * 0.008
			fl.append(dict(pts=ck.bezier(base, base + dw * 0.035 + sw * fs * 0.02, base + dw * 0.065 + sw * fs * 0.004 + Vector((0, 0, -0.008)), n=8),
			               r0=0.0095, r1=0.0022, n=7))
		bfangs.append(stone(f"rs_legfang{j}", 26 + j, (0.1, 0.1, 0.1), FANG, tubes(fl), rings_along([f["pts"][0] for f in fl])))
	out["back"] = backs + bfangs
	return out


def build_antenna():
	"""Right antenna: a curved stalk with flat feather blades either side (twice v0's), base + tip piece."""
	sx = 1
	stalk = ck.bezier((sx * 0.03, -0.39, BODY_Z + 0.07), (sx * 0.08, -0.47, BODY_Z + 0.25), (sx * 0.2, -0.43, BODY_Z + 0.36), n=27)
	K = 14  # the knuckle (same place as v0's 7 of 13)
	dk = (stalk[K + 1] - stalk[K - 1]).normalized()

	def barbs(ks):
		out = []
		for k in ks:
			p = stalk[k]
			d = (stalk[k + 1] - stalk[k - 1]).normalized()
			across = d.cross(Vector((0, -1, 0.15))).normalized()
			leaf_n = d.cross(across).normalized()
			ln = 0.062 * math.sin(math.pi * (k / 26) ** 0.8) + 0.012
			for sgn in (-1, 1):
				q = p + across * sgn * ln + d * ln * 0.5
				out.append(dict(pts=[p, p.lerp(q, 0.5) + d * 0.006 - leaf_n * 0.004, q], r0=0.0058, r1=0.0026, n=5,
				                flat=0.5, up=leaf_n))
		return out

	def det(seed):
		fu0 = fur(seed, 0.0008)
		fu = lambda co, nrm: (lambda pl: (pl[0], pl[1] * 0.4 if pl[1] < 0.5 else pl[1]))(fu0(co, nrm))
		pts = [Vector(p) for p in stalk]

		def f(co, nrm):
			push, line = fu(co, nrm)
			d = min((co - p).length for p in pts)
			if d > 0.03:  # the barb tips smoulder faintly
				line = max(line, min(0.66, 0.4 + (d - 0.03) * 8))
			return push, line
		return f
	base = stone("rs_ant", 31, (0.2, 0.2, 0.3), WING,
	             cw.merge(tubes([dict(pts=stalk[:K + 1], r0=0.009, r1=0.0068, n=7)] + barbs(range(1, K + 1))),
	                      egg(stalk[K], 0.011, 0.011, 0.011, n=8, m=6)), det(31), bevel=0.1)
	tip = stone("rs_anttip", 32, (0.2, 0.2, 0.2), WING,
	            tubes([dict(pts=[stalk[K] + dk * 0.008] + stalk[K + 1:], r0=0.0062, r1=0.003, n=6)] + barbs(range(K + 1, 26))),
	            det(32), bevel=0.1)
	return base, tip, stalk, K


def build(out, preview=None):
	R = random.Random(1317)
	ck.reset()
	sk.setup(os.path.join(tempfile.gettempdir(), "soot_moth_bake"), gz=(0.38, 0.82), mirror=("rs_",))
	sk.PALS = tuple(p for p in sk.PALS if p["id"] < 7) + (FUR, WING, CHITIN)
	eye = ck.eye_mat(tuple(_lin((1.0, 0.82, 0.38))))  # (warm gold: what MonsterModel.set_angry gives back after the red)
	ember = ck.color("glow_ember", tuple(_lin((1.0, 0.36, 0.05))), rough=0.5, glow=1.1)

	face, head, eyes_ = build_head(R, eye)
	body = build_body(R, face)
	root = wing_root(R)
	legs = build_legs()
	ant, anttip, stalk, K = build_antenna()
	fore = wing_stone("rs_fore", v0.FORE, WING_Z, v0.FORE_SPOT, FORE_HOLES, (0.24, 0.55), 41)
	hind = wing_stone("rs_hind", v0.HIND, WING_Z - HIND_DROP, v0.HIND_SPOT, HIND_HOLES, (0.2, 0.4), 42)

	for tag, lows in (("glow_moth_body", body + head + [root]),
	                  ("glow_moth_legs", [legs["grab"], legs["talon"]] + legs["back"] + [ant, anttip]),
	                  ("glow_moth_wing", [fore, hind])):
		sk.bake_group(tag, lows, 2048)

	# glowing embers half sunk in the fur (they blaze in the dive with the rest)
	embers = []
	for i in range(8):
		t = R.uniform(0.05, 0.8)
		y, wdt, hgt, z = v0.body_shape(t)
		a = R.uniform(0.1, 0.9) * math.pi
		s = R.uniform(0.006, 0.009)
		embers.append(ck.blob((math.cos(a) * wdt * 1.0, y, z + math.sin(a) * hgt * 1.0), (s, s, s * 0.8), ember,
		                      seed=40 + i, subsurf=0, jitter=0.2, detail=1))

	# left side = mirrored copies; then the parts (same names and hinges as v0)
	right = [root, legs["grab"], legs["talon"], ant, anttip, fore, hind] + legs["back"]
	left = dict(zip([o.name for o in right], sk.mirror_copy(right, "_m")))
	for sd, sx in (("r", 1), ("l", -1)):
		pick = (lambda o: o) if sx == 1 else (lambda o: left[o.name])
		hip = Vector((sx * 0.06, -0.22, BODY_Z - 0.08))
		foot = Vector((sx * 0.1, -0.07, BODY_Z - 0.26))
		ck._parts["grab_" + sd] = hip
		ck._parts["talon_" + sd] = foot
		ck._parents["talon_" + sd] = "grab_" + sd
		pick(legs["grab"])["part"] = "grab_" + sd
		pick(legs["talon"])["part"] = "talon_" + sd
		s0, sK = stalk[0], stalk[K]
		ck._parts["antenna_" + sd] = Vector((sx * s0.x, s0.y, s0.z))
		ck._parts["antenna_tip_" + sd] = Vector((sx * sK.x, sK.y, sK.z))
		ck._parents["antenna_tip_" + sd] = "antenna_" + sd
		pick(ant)["part"] = "antenna_" + sd
		pick(anttip)["part"] = "antenna_tip_" + sd
	meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
	print("PIECES", len(meshes))
	bad = sk.shimmer_check([o for o in meshes if o not in eyes_ and o not in embers])
	for b_ in bad:
		print("SHIMMER", *b_)
	print("SHIMMER_COUNT", len(bad))
	# the wings: fore + hind + root joined per side, then cut in three like v0 (wing_ -> web_mid_ -> web_tip_)
	sides = {"r": [fore, hind, root], "l": [left[o.name] for o in (fore, hind, root)]}  # (names gone once the right is joined)
	for sd, sx in (("r", 1), ("l", -1)):
		whole = v0._apply_and_join(sides[sd], "wholewing_" + sd)
		# owner (Dec 10): "the wings need more bones": 6 pieces, each hanging on the one before. web_mid and web_tip keep
		# the game's joint spots (0.3 / 0.58), so the game still bends them there; the new ones (web_in/out/end) wait for the game swap.
		names = [w + "_" + sd for w in WING_BONES]
		ck._parts[names[0]] = Vector((sx * 0.09, -0.1, WING_Z))
		for i, c in enumerate(WING_CUTS):
			ck._parts[names[i + 1]] = Vector((sx * c, -0.1, v0.wing_z(c, WING_Z)))
			ck._parents[names[i + 1]] = names[i]
		v0.CUTS = WING_CUTS  # (the v0 cutter slices at v0.CUTS and works for any number of pieces)
		v0._cut_in_three(whole, sx, names)
	ck.save(out, preview)


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	out = args[0] if args else str(GAME / "assets" / "models" / "monsters" / (MODELS[0] + ".glb"))
	build(out, args[1] if len(args) > 1 else None)
