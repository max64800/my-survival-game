# The skeleton miners' whole body, hand-built (F1362, Claude, Dec 13, 2026). Owner, Dec 11 and Dec 13: "rebuild the
# whole skeleton miner, the body is too blocky and not as good as our other monsters"; "redoing all of the skeletons has
# to be a priority". The KayKit pack's toy tubes are thrown away; only its bones (and so its 24 moves) are kept. Every
# piece here is built by script along the pack's bone lines and skinned to one bone (the cloth blends between two):
#   a real skull (dome, cheekbones, deep black eye sockets with a small cold light in each, nose hole, teeth) and a
#   separate lower jaw; neck, back and lower-back vertebrae with their back spikes; twelve ribs and a breastbone;
#   collarbones and shoulder blades; a pelvis; knobby arm and leg bones (two in each forearm and shin), kneecaps,
#   finger bones closed round the pick's handle;
#   the concept's clothes (assets/concepts/creatures/new_enemies/lost_miner_v1.png, the owner picked the right one):
#   a patched, ragged cloak over the shoulders, a leather strap across the ribs with an iron buckle, a ragged skirt
#   under a belt with a pouch, cloth wraps round the forearms, big riveted boots, and a rusty helmet with a lamp.
# The beard and the pick stay skeleton_gear.py's (F1343, OK'd). Used by kaykit_miners.py when a creature has
# new_body=True; not run on its own. Rest pose space: front = -Y, up = +Z, metres, before the rig is scaled.
import math
import random

import bmesh
import bpy
import numpy as np
import works_regalia
from mathutils import Vector
from mathutils.bvhtree import BVHTree

import skeleton_gear as G

K = None  # (kaykit_miners itself, set in build())
BT = 1.8  # (round 2, owner: "way too thin"): every long bone this much thicker, like the concept's chunky bones
MIN_T = G.MIN_T

# our own paints (picture, tint, keep contrast, glow), added to kaykit_miners' PAINT
PAINTS = {
	"rust_helm": ("iron_b", (0.31, 0.18, 0.10), 0.85, 0.0),  # (round 4: all darker)
	"boot_leather": ("leather_dark", (0.17, 0.115, 0.08), 1.0, 0.0),  # (round 10: older, darker, dustier)
	"boot_sole": ("leather_dark", (0.09, 0.075, 0.06), 0.8, 0.0),
	"strap_leather": ("leather_dark", (0.22, 0.15, 0.10), 0.75, 0.0),
	"wrap_cloth": ("sack_b", (0.27, 0.25, 0.21), 1.0, 0.0),
	"patch_cloth": ("sack_b", (0.22, 0.17, 0.12), 1.0, 0.0),
	"char_bone": ("limestone_b", (0.075, 0.064, 0.055), 0.8, 0.0),  # (round 5, owner: "some bones blackened")
	"foot_rag": ("sack_b", (0.21, 0.19, 0.15), 1.0, 0.0),  # (the Tunnel Rat's foot and arm wraps: dirtier)
	"cap_band": ("sack_b", (0.15, 0.12, 0.09), 1.0, 0.0),
	"candle_wax": ("limestone_b", (0.50, 0.44, 0.30), 0.5, 0.0),
	"cap_wool": ("sack_b", (0.23, 0.085, 0.065), 1.0, 0.0),  # (a faded, dirty red)
	"brass_capt": ("bronze_b", (0.56, 0.41, 0.18), 0.85, 0.0),  # (the Vault Captain's brass, F1362)
	"brass_verd": ("bronze_b", (0.47, 0.37, 0.17), 0.9, 0.0),  # (... gone green: kaykit_miners.verdigris)
}
TILES = {"rust_helm": 0.4, "boot_leather": 0.35, "boot_sole": 0.35, "strap_leather": 0.35, "wrap_cloth": 0.3,
	"patch_cloth": 0.3, "char_bone": 0.7, "foot_rag": 0.3, "cap_band": 0.3, "candle_wax": 0.5, "cap_wool": 0.3,
	"brass_capt": 0.3, "brass_verd": 0.3}


def _v(p):
	return np.asarray(p, float)


def _n(p):
	p = _v(p)
	return p / max(np.linalg.norm(p), 1e-9)


def smooth(t):
	t = min(1.0, max(0.0, t))
	return t * t * (3 - 2 * t)


class Frame:
	"""A bone's own directions: U along the bone, X to the creature's left (+X), F forward."""

	def __init__(self, arm, bone):
		b = arm.data.bones[bone]
		self.h, self.t = _v(b.head_local), _v(b.tail_local)
		self.U = _n(self.t - self.h)
		X = _v((1, 0, 0))
		self.X = _n(X - self.U * np.dot(X, self.U))
		self.F = np.cross(self.X, self.U)

	def P(self, x, u, f):
		return self.h + x * self.X + u * self.U + f * self.F


# ---------------------------------------------------------------- mesh helpers

def tube(name, rings, mat, v_of_ring, u_scale, closed=False, caps=True, smooth_=True):
	"""Like skeleton_gear.solid, one material; closed=True joins the last ring back to the first (a loop, no caps)."""
	n = len(rings[0])
	bm = bmesh.new()
	vs = [[bm.verts.new(tuple(map(float, p))) for p in r] for r in rings]
	uv = bm.loops.layers.uv.new("UVMap")
	cnt = len(rings) if closed else len(rings) - 1
	for i in range(cnt):
		i2 = (i + 1) % len(rings)
		v0, v1 = v_of_ring[i], (v_of_ring[i2] if i2 else v_of_ring[-1] + (v_of_ring[1] - v_of_ring[0]))
		for k in range(n):
			k2 = (k + 1) % n
			f = bm.faces.new((vs[i][k], vs[i][k2], vs[i2][k2], vs[i2][k]))
			f.smooth = smooth_
			for lp, (kk, vv) in zip(f.loops, ((k, v0), (k + 1, v0), (k + 1, v1), (k, v1))):
				lp[uv].uv = (kk / n * u_scale, vv)
	if caps and not closed:
		for i, rev in ((0, True), (len(rings) - 1, False)):
			f = bm.faces.new(vs[i][::-1] if rev else vs[i])
			f.smooth = False
			for lp in f.loops:
				lp[uv].uv = (0.5, v_of_ring[i])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	me = bpy.data.meshes.new(name)
	bm.to_mesh(me)
	bm.free()
	me.materials.append(mat)
	if smooth_:
		me.set_sharp_from_angle(angle=math.radians(55))
	o = bpy.data.objects.new(name, me)
	bpy.context.collection.objects.link(o)
	return o


def path_tube(name, P, R, up, mat, n=10, ex=2.0, jit=0.0, seed=0, tile=0.7, closed=False):
	"""A bony or cloth part along points P, R[i] = (a, b) half-sizes (b along `up`)."""
	P = [_v(p) for p in P]
	if closed:  # (the ring at each end must face along the loop)
		rng = random.Random(seed)
		rings = []
		for i in range(len(P)):
			T = P[(i + 1) % len(P)] - P[i - 1]
			rings.append(G._ring(P[i], T, up, R[i][0], R[i][1], n, ex, jit=jit, rng=rng))
		s = [0.0]
		for i in range(1, len(P)):
			s.append(s[-1] + float(np.linalg.norm(P[i] - P[i - 1])))
	else:
		rings, s = G.sweep(P, R, up, n, ex, jit=jit, seed=seed)
	r = max(max(a, b) for a, b in R)
	return tube(name, rings, mat, [v / tile for v in s], 2 * math.pi * r / tile, closed=closed)


def long_bone(name, h, t, r, mat, knob=(1.7, 1.7), flat=0.85, up=(0, 0, 1), n=10, seed=0, extra=0.5):
	"""A long bone from joint h to joint t: thin in the middle, swelling into knobby ends that reach a little past the
	joints (so the bones of two limbs always touch), rounded off at the tips."""
	h, t = _v(h), _v(t)
	d = _n(t - h)
	p0, p1 = h - d * r * knob[0] * extra, t + d * r * knob[1] * extra
	ss = [0.0, 0.025, 0.06, 0.11, 0.18, 0.3, 0.42, 0.55, 0.68, 0.8, 0.88, 0.935, 0.97, 1.0]
	rng = random.Random(seed)
	P, R = [], []
	for s in ss:
		w = 1 + (knob[0] - 1) * math.exp(-(s / 0.11) ** 2) + (knob[1] - 1) * math.exp(-((1 - s) / 0.11) ** 2)
		w *= 1 - 0.08 * math.sin(math.pi * s)
		if s in (0.0, 1.0):
			w *= 0.45
		elif s in (0.025, 0.97):
			w *= 0.8
		w *= rng.uniform(0.97, 1.03)
		P.append(p0 + (p1 - p0) * s)
		R.append((r * w, r * w * flat))
	return path_tube(name, P, R, up, mat, n=n, ex=2.2, jit=0.0008, seed=seed)


def knobby(name, P, r, mat, up=(0, -1, 0), bumps=6, depth=0.25, n=10, seed=0, taper=None):
	"""A row of vertebrae: one tube along P, swelling into a bump at each vertebra."""
	P = [_v(p) for p in P]
	L = [0.0]
	for i in range(1, len(P)):
		L.append(L[-1] + float(np.linalg.norm(P[i] - P[i - 1])))
	tot = L[-1]
	steps = max(bumps * 4, 8)
	Q, R = [], []
	for k in range(steps + 1):
		s = k / steps
		d = s * tot
		i = min(max(np.searchsorted(L, d) - 1, 0), len(P) - 2)
		f = (d - L[i]) / max(L[i + 1] - L[i], 1e-9)
		Q.append(P[i] + (P[i + 1] - P[i]) * f)
		w = 1 + depth * math.sin(math.pi * bumps * s) ** 2
		if taper:
			w *= taper(s)
		if k in (0, steps):
			w *= 0.5
		R.append((r * w, r * w * 0.9))
	return path_tube(name, Q, R, up, mat, n=n, ex=2.4, jit=0.0006, seed=seed)


def sheet(name, Pts, Out, thick, mat, closed=False, skip=()):
	"""A cloth sheet: grid points Pts[j][i] (rows j down, columns i across) and the way out from the body at each,
	made solid by a second skin `thick` further out, with its edges closed. `skip` = cells (j, i) torn out: holes,
	their edges closed too (round 4, owner: "better clothes")."""
	skip = set(skip)
	J, I = len(Pts), len(Pts[0])
	bm = bmesh.new()
	inn = [[bm.verts.new(tuple(map(float, Pts[j][i]))) for i in range(I)] for j in range(J)]
	out = [[bm.verts.new(tuple(map(float, _v(Pts[j][i]) + _v(Out[j][i]) * thick))) for i in range(I)] for j in range(J)]
	ci = I if closed else I - 1
	for j in range(J - 1):
		for i in range(ci):
			i2 = (i + 1) % I
			if (j, i) in skip:
				for nb, a, b in (((j - 1, i), (j, i), (j, i2)), ((j + 1, i), (j + 1, i), (j + 1, i2)),
						((j, (i - 1) % I), (j, i), (j + 1, i)), ((j, i2), (j, i2), (j + 1, i2))):
					if nb not in skip:
						bm.faces.new((inn[a[0]][a[1]], inn[b[0]][b[1]], out[b[0]][b[1]], out[a[0]][a[1]]))
				continue
			bm.faces.new((out[j][i], out[j][i2], out[j + 1][i2], out[j + 1][i]))
			bm.faces.new((inn[j][i], inn[j + 1][i], inn[j + 1][i2], inn[j][i2]))
	for i in range(ci):  # top and bottom edges
		i2 = (i + 1) % I
		for j in (0, J - 1):
			bm.faces.new((inn[j][i], inn[j][i2], out[j][i2], out[j][i]))
	if not closed:
		for j in range(J - 1):
			for i in (0, I - 1):
				bm.faces.new((inn[j][i], out[j][i], out[j + 1][i], inn[j + 1][i]))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	for f in bm.faces:
		f.smooth = True
	me = bpy.data.meshes.new(name)
	bm.to_mesh(me)
	bm.free()
	me.materials.append(mat)
	me.set_sharp_from_angle(angle=math.radians(60))
	o = bpy.data.objects.new(name, me)
	bpy.context.collection.objects.link(o)
	K.uv_box(o, None)
	return o


def dome(name, c, A, prof, mat, n=10, up=(0, 0, 1)):
	"""A little round knob (rivet, stud) along axis A from c: prof = [(h, r), ...]."""
	return G.lathe(name, prof, c, A, [mat], n=n, up=up, tile=0.1)


def bvh_of(objs):
	vs, fs = [], []
	for o in objs:
		n = len(vs)
		vs += [o.matrix_world @ v.co for v in o.data.vertices]
		fs += [[n + i for i in f.vertices] for f in o.data.polygons]
	return BVHTree.FromPolygons(vs, fs)


def push_out(p, center, bvh, clear):
	"""Move p straight away from `center` until it is `clear` off the body's outside (ray from far outside in)."""
	p, c = _v(p), _v(center)
	d = p - c
	r = np.linalg.norm(d)
	if r < 1e-6:
		return p
	d /= r
	hit = bvh.ray_cast(Vector(c + d * 1.5), Vector(-d), 1.5)
	if hit[0] is None:
		return p
	rb = float(np.linalg.norm(_v(hit[0]) - c))
	return c + d * max(r, rb + clear)


def tear_hole(o, target, r, seed, sock_mat, depth=0.007):
	"""(Round 4, owner: "boots with holes") tear a ragged hole in a part near `target`: cut the faces there finer,
	throw away the ones inside a jagged edge, turn the torn edge inward so the leather shows its thickness, and put a
	dark lens 1.6 cm behind so the hole reads black. Returns (hole centre, its outward normal, the dark lens)."""
	rng = random.Random(seed)
	bm = bmesh.new()
	bm.from_mesh(o.data)
	bm.faces.ensure_lookup_table()
	tree = BVHTree.FromBMesh(bm)
	loc, nrm, _, _ = tree.find_nearest(Vector(tuple(map(float, target))))
	c, n = _v(loc), _n(_v(nrm))
	near = [f for f in bm.faces if np.linalg.norm(_v(f.calc_center_median()) - c) < r * 2.6]
	edges = list({e for f in near for e in f.edges})
	bmesh.ops.subdivide_edges(bm, edges=edges, cuts=3, use_grid_fill=True)
	t1 = _n(np.cross(n, _v((0, 0, 1)) if abs(n[2]) < 0.9 else _v((1, 0, 0))))
	t2 = np.cross(n, t1)
	jag = [rng.uniform(0.7, 1.25) for _ in range(9)]

	def rad(q):
		a = math.atan2(np.dot(q, t2), np.dot(q, t1)) % (2 * math.pi) / (2 * math.pi) * 9
		i = int(a)
		f = a - i
		return r * (jag[i % 9] * (1 - f) + jag[(i + 1) % 9] * f)
	gone = []
	for f in bm.faces:
		q = _v(f.calc_center_median()) - c
		if np.dot(_v(f.normal), n) > 0.2 and abs(np.dot(q, n)) < r and np.linalg.norm(q - n * np.dot(q, n)) < rad(q):
			gone.append(f)
	bmesh.ops.delete(bm, geom=gone, context="FACES_ONLY")
	for v in [v for v in bm.verts if not v.link_faces]:
		bm.verts.remove(v)
	rim = [e for e in bm.edges if e.is_boundary]
	ext = bmesh.ops.extrude_edge_only(bm, edges=rim)
	for v in [g for g in ext["geom"] if isinstance(g, bmesh.types.BMVert)]:
		q = _v(v.co) - c
		v.co = Vector(tuple(map(float, _v(v.co) - n * depth - (q - n * np.dot(q, n)) * 0.12)))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	bm.to_mesh(o.data)
	bm.free()
	R = r * 1.45
	lens = G.lathe(o.name + "_hole", [(-0.004, MIN_T), (-0.003, R * 0.75), (0.0, R), (0.003, R * 0.75), (0.004, MIN_T)],
		c - n * 0.02, tuple(n), [sock_mat], n=10, up=tuple(t1), tile=0.1)
	return c, n, lens


# ---------------------------------------------------------------- the skull

class Skull:
	"""The skull as a stack of rings round the head: a superellipse dome on top; below the middle the face stays flat
	and forward (cheekbones, upper teeth) while the back of the head rounds in to the neck. Pits pushed in for the eyes
	and the nose (painted black inside)."""
	NZ, NA = 40, 60
	EYE_TH, EYE_T = 0.47, -0.16  # each eye hole's middle (angle, height)

	def __init__(self, C, rx, ry, H):
		self.C, self.rx, self.ry, self.H = _v(C), rx, ry, H

	def m(self, th, t):
		"""How far out (0..1) the skull is at angle th (0 = the face) and height t (-1 = bottom, 1 = top)."""
		if t >= 0:
			return (1 - t ** 2.4) ** (1 / 2.4)
		wf = max(0.0, math.cos(th)) ** 1.5
		e = 2.2 + 3.2 * wf
		k = 1.0 - 0.1 * wf
		return max(0.26, (1 - abs(t * k) ** e) ** (1 / e))

	def bump(self, th, t):
		"""In (-) and out (+) of the skull's surface: eye sockets, nose hole, brow, cheekbones, temples."""
		th = (th + math.pi) % (2 * math.pi) - math.pi  # (round 2: angles past pi missed the left eye, brow and cheek)
		d = 0.0
		for sd in (-1, 1):
			# (round 2, owner: "his face looks just like a sphere with two other spheres") deep, rounded-square eye holes
			# (round 4, owner: "bring back the old in-game eyes"): angry, slanted, the inner top corner pulled down
			dth = th - sd * self.EYE_TH
			dt_ = t - self.EYE_T - 0.3 * sd * dth
			q = abs(dth / 0.29) ** 2.6 + abs(dt_ / 0.22) ** 2.6  # (4b: smaller, 0.36/0.28 read as goggles)
			# (round 5, owner: "eyes like craters"): a bowl with a rough, raised rim knocked out of the bone
			ph = math.atan2(dt_ / 0.22, dth / 0.29)
			q *= 1 + 0.13 * math.sin(5 * ph + 1.3 * sd) + 0.08 * math.sin(9 * ph + 2.0)
			if q < 1:
				d -= 0.044 * (1 - q) ** 0.55  # (round 4b: 0.062 was so deep the splat paint smeared down the walls as black bars)
			elif q < 1.7:
				d += 0.0065 * math.sin(math.pi * (q - 1) / 0.7) * (0.75 + 0.25 * math.sin(7 * ph + sd))
			q = ((th - sd * 1.0) / 0.32) ** 2 + ((t + 0.5) / 0.2) ** 2  # cheeks swelling under the cheekbones
			if q < 1:
				d += 0.005 * (1 - q)
			# (round 5, owner: "the cheekbones are far too big, they look like big eyebrows: blend them into the skull"):
			# no laid-on bar any more, a low ridge in the skull itself from under the eye round to the ear hole
			a_ = th * sd
			if 0.35 < a_ < 1.8:
				tc = -0.5 + 0.24 * (a_ - 0.4) / 1.3
				w_ = smooth((a_ - 0.35) / 0.3) * smooth((1.8 - a_) / 0.35)
				d += 0.0075 * w_ * math.exp(-((t - tc) / 0.09) ** 2)
			q = ((th - sd * 1.42) / 0.34) ** 2 + ((t + 0.1) / 0.42) ** 2  # temples (round 4: deeper, so the sides read flat)
			if q < 1:
				d -= 0.02 * (1 - q)
		# the nose hole: an upside-down heart, wide at the bottom with a notch at the top
		hw = 0.05 + 0.12 * smooth((-0.36 - t) / 0.3)
		ath = abs(th)
		if -0.8 < t < -0.34 and ath < hw:
			k = 1 - (ath / hw) ** 2
			if t > -0.5:  # the notch: the two lobes part at the top
				k *= smooth(abs(th) / 0.03) * 0.5 + 0.5
			d -= 0.04 * k * math.sin(math.pi * (t + 0.8) / 0.46) ** 0.5
		return d

	def base(self, th, t):
		"""The skull's surface before its pits and bumps: (point, way out)."""
		m = self.m(th, t)
		wf = max(0.0, math.cos(th)) * max(0.0, -t)
		rx = self.rx * (1 - 0.22 * wf)  # the face is narrower than the brain case
		s, c = math.sin(th), math.cos(th)
		e = 3.8  # (round 2: a squarish skull, not a ball; round 4, owner: "the face reads round on the sides": squarer)
		sx, cy = math.copysign(abs(s) ** (2 / e), s), math.copysign(abs(c) ** (2 / e), c)
		x, y = rx * m * sx, -self.ry * m * cy
		p = self.C + _v((x, y, t * self.H))
		nrm = _n((x / max(rx, 1e-6) ** 2, y / self.ry ** 2, 0.0))
		return p, nrm

	def point(self, th, t):
		p, nrm = self.base(th, t)
		return p + nrm * self.bump(th, t)

	def out(self, th, t, h):
		"""A point h off the skull's plain surface (for the brow ridges and cheekbones laid over it)."""
		p, nrm = self.base(th, t)
		return p + nrm * h

	def build(self, bone_mat, socket_mat):
		ts = np.linspace(-1.0, 0.985, self.NZ)
		rings = [[self.point(2 * math.pi * k / self.NA, t) for k in range(self.NA)] for t in ts]
		bm = bmesh.new()
		vs = [[bm.verts.new(tuple(map(float, p))) for p in r] for r in rings]
		uv = bm.loops.layers.uv.new("UVMap")
		us = 2 * math.pi * self.rx / 0.7
		for i in range(self.NZ - 1):
			for k in range(self.NA):
				k2 = (k + 1) % self.NA
				f = bm.faces.new((vs[i][k], vs[i][k2], vs[i + 1][k2], vs[i + 1][k]))
				th = 2 * math.pi * (k + 0.5) / self.NA
				th = th - 2 * math.pi if th > math.pi else th
				f.material_index = 1 if self.bump(th, (ts[i] + ts[i + 1]) / 2) < -0.018 and abs(th) < 0.2 else 0  # (only the nose hole: round 2 eye holes were jagged black steps)
				f.smooth = True
				for lp, (kk, ii) in zip(f.loops, ((k, i), (k + 1, i), (k + 1, i + 1), (k, i + 1))):
					lp[uv].uv = (kk / self.NA * us, ts[ii] * self.H / 0.7)
		for i, rev in ((0, True), (self.NZ - 1, False)):
			f = bm.faces.new(vs[i][::-1] if rev else vs[i])
			for lp in f.loops:
				lp[uv].uv = (lp.vert.co.x / 0.7, lp.vert.co.y / 0.7)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		me = bpy.data.meshes.new("skull")
		bm.to_mesh(me)
		bm.free()
		me.materials.append(bone_mat)
		me.materials.append(socket_mat)
		me.set_sharp_from_angle(angle=math.radians(70))
		o = bpy.data.objects.new("skull", me)
		bpy.context.collection.objects.link(o)
		return o


# ---------------------------------------------------------------- the hands

def hand(arm, side, bone_mat, curl, seed, claw_mat=None):
	"""Finger bones closed round a handle through the hand socket (the right hand holds the pick, the left the lantern's
	handle). Metacarpals fan from the wrist to the knuckles; three bones in each finger ending in a hooked claw, a thumb.
	(Round 4, owner: "better hands and claws": chunkier bones, big knuckles, a claw on every finger.)"""
	sx = 1 if side == "l" else -1
	parts = []
	hb = arm.data.bones["hand." + side]
	sl = arm.data.bones["handslot." + side]
	O = _v(sl.head_local)
	A = _n(_v(sl.tail_local) - O)
	wrist = _v(hb.head_local)
	kn = _v(hb.tail_local)
	e1 = kn - O
	e1 = _n(e1 - A * np.dot(e1, A))  # from the handle toward the knuckles
	out = _v((sx, 0, 0))
	e2 = _n(out - A * np.dot(out, A) - e1 * np.dot(out, e1))  # the way the fingers first curl (outward)
	rh = 0.056  # finger line round the handle
	k0 = 0.074
	rng = random.Random(seed)
	offs = [-0.045, -0.015, 0.015, 0.045]
	cm = claw_mat or bone_mat
	for fi, o in enumerate(offs):
		ln = curl * (0.95 if fi in (0, 3) else 1.0) * rng.uniform(0.96, 1.03)
		P, R = [], []
		for s in np.linspace(0, 1, 12):
			a = ln * s
			r = k0 + (rh - k0) * smooth(s * 3)
			P.append(O + o * A * (1 - 0.15 * s) + r * (math.cos(a) * e1 + math.sin(a) * e2))
			# three bones: swelling at each knuckle, a little thinner toward the tip
			w = 0.0185 * (1 - 0.25 * s) * (1 + 0.3 * (math.exp(-((s - 0.34) / 0.05) ** 2) + math.exp(-((s - 0.67) / 0.05) ** 2)))
			R.append((w, w * 0.88))
		R[0] = (R[0][0] * 1.35, R[0][1] * 1.35)  # the big knuckle
		R[-1] = (R[-1][0] * 0.8, R[-1][1] * 0.8)
		parts.append(path_tube("finger", P, R, A, bone_mat, n=8, ex=2.4, seed=seed + fi))
		# the claw: a hooked point carrying on round the curl, a little inward
		C_ = []
		for s in np.linspace(0, 1, 5):
			a = ln + 0.55 * s
			r = rh - 0.012 * s * s
			C_.append(O + o * A * 0.85 + r * (math.cos(a) * e1 + math.sin(a) * e2))
		parts.append(path_tube("claw", C_, [(R[-1][0] * 0.95, R[-1][1] * 0.95), (0.0105, 0.009), (0.0075, 0.0065), (0.0042, 0.0036),
			(MIN_T, MIN_T)], A, cm, n=7, ex=2.0, seed=seed + 40 + fi))
		# its metacarpal: wrist to knuckle
		kp = P[0]
		parts.append(long_bone("metacarpal", wrist + A * o * 0.35 + e1 * 0.012, kp, 0.0145, bone_mat, knob=(1.4, 1.5),
			up=e1, n=7, seed=seed + 10 + fi, extra=0.3))
	# the thumb: from the wrist's inner side, round the other way over the fingers, a claw on it too
	P, R = [], []
	t0 = wrist + A * -0.034 + e1 * 0.01
	for s in np.linspace(0, 1, 11):
		a = -0.6 * curl / 4.2 * s * 2.2
		r = 0.066 + (rh - 0.066) * s
		w = smooth(s * 2.5)
		P.append(t0 * (1 - w) + (O + A * (-0.052 + 0.025 * s) + r * (math.cos(a) * e1 + math.sin(a) * e2)) * w)
		w = 0.02 * (1 - 0.3 * s) * (1 + 0.25 * math.exp(-((s - 0.5) / 0.06) ** 2))
		R.append((w, w * 0.88))
	parts.append(path_tube("thumb", P, R, A, bone_mat, n=8, ex=2.2, seed=seed + 30))
	d = _n(P[-1] - P[-2])
	parts.append(path_tube("claw", [P[-1], P[-1] + d * 0.012 + e1 * -0.002, P[-1] + d * 0.022 + e1 * -0.006],
		[(R[-1][0] * 0.95, R[-1][1] * 0.95), (0.007, 0.006), (MIN_T, MIN_T)], A, cm, n=7, ex=2.0, seed=seed + 35))
	return parts


LANTERN_SCALE = 1.55


def damage_bone(o, rng, char):
	"""(Round 5) chips knocked off a bone (each a flat, slightly tilted cut through its surface), and now and then a
	scorched black patch with a ragged edge."""
	me = o.data
	vs = me.vertices
	if len(vs) < 24:
		return
	lo = np.min([v.co[:] for v in vs], axis=0)
	hi = np.max([v.co[:] for v in vs], axis=0)
	size = float(np.max(hi - lo))
	n_chips = 0 if size < 0.035 else (1 if size < 0.12 else 2 + (rng.random() < 0.5))
	for _ in range(n_chips):
		v0 = vs[rng.randrange(len(vs))]
		c, n = _v(v0.co), _n(_v(v0.normal))
		r = rng.uniform(0.012, 0.022)
		depth = r * rng.uniform(0.3, 0.5)
		n2 = _n(n + _v([rng.uniform(-0.35, 0.35) for _ in range(3)]))
		pc = c - n * depth
		for v in vs:
			p = _v(v.co)
			dist = float(np.linalg.norm(p - c))
			if dist < r * 1.6:
				sd = float(np.dot(p - pc, n2))
				if sd > 0:
					fall = 1.0 if dist < r else 1 - smooth((dist - r) / (0.6 * r))
					v.co = Vector(tuple(map(float, p - n2 * sd * fall)))
	if rng.random() < 0.45:
		if char.name not in [m.name for m in me.materials]:
			me.materials.append(char)
		ci = [m.name for m in me.materials].index(char.name)
		c = _v(vs[rng.randrange(len(vs))].co)
		rc = rng.uniform(0.025, 0.045)
		for f in me.polygons:
			if np.linalg.norm(_v(f.center) - c) < rc * rng.uniform(0.7, 1.15):
				f.material_index = ci


def surface_crack(o, h, t, s0, s1, ang0, seed, mat, ring=False):
	"""(Round 10) a thin black split lying exactly on a bone's own surface (found by rays from outside, so it works
	on any bone shape): along the bone in a zigzag, or (ring) part-way round it like a snap line."""
	bvh = bvh_of([o])
	h, t = _v(h), _v(t)
	d = _n(t - h)
	ax = min(((1, 0, 0), (0, 1, 0), (0, 0, 1)), key=lambda a: abs(float(np.dot(d, a))))
	e1 = _n(np.cross(d, ax))
	e2 = np.cross(d, e1)
	rng = random.Random(seed)
	P, out0 = [], None
	for i in range(7):
		u = i / 6
		if ring:
			s_, a_ = s0 + rng.uniform(-0.012, 0.012), ang0 + s1 * u
		else:
			s_, a_ = s0 + (s1 - s0) * u, ang0 + rng.uniform(-0.3, 0.3)
		dv = math.cos(a_) * e1 + math.sin(a_) * e2
		c = h + (t - h) * s_
		hit = bvh.ray_cast(Vector(c + dv * 0.2), Vector(-dv), 0.3)
		if hit[0] is None:
			continue
		P.append(_v(hit[0]) - dv * 0.0006)
		out0 = dv if out0 is None else out0
	if len(P) < 3:
		return None
	R = [(0.0013, 0.0013)] + [(0.0024, 0.0024)] * (len(P) - 2) + [(0.0011, 0.0011)]
	return path_tube("crack", P, R, d if ring else out0, mat, n=5, ex=2.0)


def lantern(arm, side, iron, brass, glass, wood):
	"""(Round 4, owner: "the LEFT HAND holds a lantern") an old miner's lantern held by its iron hoop: the hoop's top runs
	through the fist (along the hand socket), its two ends come down to a brass cap; under it a frame of four iron posts
	round dim, cold glass, on a heavy base. Built hanging straight down in the Idle pose (so it hangs right when he
	stands), then turned back into the rest pose with the hand."""
	sl = arm.data.bones["handslot." + side]
	act = bpy.data.actions.get("Idle")
	ad = arm.animation_data
	prev = ad.action if ad else None
	if act and ad:
		ad.action = act
	bpy.context.scene.frame_set(0)
	bpy.context.view_layer.update()
	M_pose = arm.pose.bones["handslot." + side].matrix.copy()
	if ad:
		ad.action = prev
	bpy.context.scene.frame_set(0)
	R = sl.matrix_local.to_3x3() @ M_pose.to_3x3().inverted()  # pose space -> rest space (about the socket)
	O = _v(sl.head_local)
	A = _n(_v(sl.tail_local) - O)
	D = _n(_v(R @ Vector((0, 0, -1))))  # 'straight down' while he stands
	D = _n(D - A * np.dot(D, A))  # (square to the hoop's top)
	S = _n(np.cross(A, D))
	parts = []
	hr = 0.048  # the hoop: from the cap's rim, up round through the fist and down to the rim on the other side
	top = O + D * (hr + 0.004)
	P = [O - A * hr + D * (hr + 0.046)]
	P += [O + A * hr * math.sin(ph) + D * hr * (1 - math.cos(ph)) for ph in np.linspace(-math.pi / 2, math.pi / 2, 13)]
	P += [O + A * hr + D * (hr + 0.046)]
	parts.append(path_tube("lantern_hoop", P, [(0.0055, 0.0055)] * len(P), S, iron, n=6, ex=2.0, tile=0.2))
	# a worn wooden grip on the hoop's top, what the fingers close round
	parts.append(G.lathe("lantern_grip", [(-0.05, 0.022), (-0.044, 0.033), (0.0, 0.036), (0.044, 0.033), (0.05, 0.022)],
		O, tuple(A), [wood], n=8, up=tuple(D), tile=0.2, jit=0.0012, seed=13))
	# the cap: a squat brass roof with a rim, and the lugs the hoop hangs from
	parts.append(G.lathe("lantern_cap", [(-0.006, 0.02), (0.006, 0.03), (0.022, 0.05 - 0.004), (0.034, 0.05), (0.042, 0.05), (0.05, 0.044)],
		top, tuple(D), [brass], n=8, up=tuple(A), tile=0.2, jit=0.0008, seed=11))
	for sg in (-1, 1):
		parts.append(dome("lantern_lug", top + A * sg * 0.046 + D * 0.04, tuple(A * sg), [(-0.008, 0.009), (0.0, 0.01), (0.006, 0.006), (0.008, MIN_T)], iron, n=8))
	g0 = top + D * 0.044  # the glass and its posts
	parts.append(G.lathe("lantern_glass", [(0.0, 0.028), (0.008, 0.035), (0.05, 0.036), (0.084, 0.033), (0.09, 0.026)],
		g0, tuple(D), [glass], n=8, up=tuple(A), tile=0.2))
	for k in range(4):
		a = math.pi / 4 + k * math.pi / 2
		q = A * math.cos(a) + S * math.sin(a)
		parts.append(path_tube("lantern_post", [g0 + q * 0.04 - D * 0.004, g0 + q * 0.043 + D * 0.045, g0 + q * 0.04 + D * 0.094],
			[(0.0065, 0.0065), (0.0075, 0.0075), (0.0065, 0.0065)], D, iron, n=6, ex=2.2, tile=0.2))
	b0 = g0 + D * 0.088  # the heavy base
	parts.append(G.lathe("lantern_base", [(-0.002, 0.03), (0.0, 0.048), (0.012, 0.052), (0.022, 0.05), (0.028, 0.04), (0.03, MIN_T)],
		b0, tuple(D), [brass], n=8, up=tuple(A), tile=0.2, jit=0.0008, seed=12))
	# (round 5, owner: "the lantern definitely bigger") everything but the grip in his fist grows about the fist
	for o in parts:
		if o.name.startswith("lantern_grip"):
			continue
		mw = o.matrix_world
		mi = mw.inverted()
		for v in o.data.vertices:
			w = _v(mw @ v.co)
			v.co = mi @ Vector(tuple(map(float, O + (w - O) * LANTERN_SCALE)))
	return parts



# ---------------------------------------------------------------- the build

def build(arm, meshes, cfg, kmod, name="lost_miner"):
	"""Throw the pack's meshes away and build the new body, helmet and beard round the same bones. Returns
	(body, helmet, beard)."""
	global K, BT
	K = kmod
	# F1362, the Tunnel Rat ("rat" outfit): the same bones and old cracked arms, but scrawnier, a bigger skull, an empty
	# clawed left hand, and his own gear: a floppy cap with a dead candle, a short ragged cape, a rag skirt on a rope
	# belt with a sack, bare bony feet in rag wraps. Everything without `rat` is the Lost Miner, unchanged.
	rat = cfg.get("outfit") == "rat"
	# F1362, the Foreman ("foreman" outfit): the Lost Miner's bones made for a big boss: thicker, a broader rib cage
	# (his chest bone is scaled wider in kaykit_miners), no lantern (both hands on the pick), leather bracers, a wide
	# belt with a key ring and a chain, iron shoulder plates, a horned and crested helmet, three braids with brass rings.
	# F1362, the Vault Captain ("captain" outfit): the Foreman's big bones in a knight's old brass armour, dented and
	# gone green: a breastplate, layered shoulder plates, arm guards, hip plates, shin guards and knee caps; a crested
	# helmet with a nose guard and cheek guards; no lantern (axe and shield), no strap across the ribs, no pouch.
	works = cfg.get("works")
	capt = cfg.get("outfit") == "captain"
	boss = cfg.get("outfit") in ("foreman", "captain")
	BT = 1.5 if rat else 2.0 if boss else 1.8
	WX, WU, WF = cfg.get("rib_k", (1.0, 1.0, 1.0))  # the rib cage: wider, taller, deeper
	for k, v in PAINTS.items():
		K.PAINT.setdefault(k, v)
		K.TILE.setdefault(k, TILES[k])
	floor = min(K.bounds([o])[0].z for o in meshes if "Leg" in o.name) if any("Leg" in o.name for o in meshes) else 0.0
	for o in meshes:
		bpy.data.objects.remove(o, do_unlink=True)
	rng = random.Random(1362)
	bone = K.paint_mat(cfg["paint"]["bone"], glow=cfg.get("ghost"))
	sock = K.socket_mat()
	# F1362 round 10 (owner: "the bones on the arms more brittle, with cracks, and darker... very old, dusty, creepy")
	bone_old = K.paint_mat(cfg["paint"]["bone"] + "_old", glow=cfg.get("ghost"))
	char = K.paint_mat("char_bone")
	arm_rng = random.Random(1362)

	def old_arm_bone(o, w, h, t, n_long, n_ring):  # chipped twice over, then split: long cracks and snap lines
		add(o, w)
		for _ in range(2):
			damage_bone(o, arm_rng, char)
		for k in range(n_long):
			s0 = arm_rng.uniform(0.14, 0.5)
			c = surface_crack(o, h, t, s0, s0 + arm_rng.uniform(0.25, 0.4), arm_rng.uniform(0, 6.28), arm_rng.randrange(9999), sock)
			if c:
				c.name = "forearm_crack"  # (an arm name, so the cloak doesn't drape over it)
				add(c, w)
		for k in range(n_ring):
			c = surface_crack(o, h, t, arm_rng.uniform(0.2, 0.8), arm_rng.uniform(1.6, 3.0), arm_rng.uniform(0, 6.28), arm_rng.randrange(9999), sock, ring=True)
			if c:
				c.name = "forearm_crack"  # (an arm name, so the cloak doesn't drape over it)
				add(c, w)
		return o
	cloth = K.paint_mat(cfg["paint"]["cloth"])
	patch = K.paint_mat("patch_cloth")
	strap = K.paint_mat("strap_leather")
	boot = K.paint_mat("boot_leather")
	sole = K.paint_mat("boot_sole")
	wrapm = K.paint_mat("wrap_cloth")
	ragm = K.paint_mat("foot_rag")
	twine = K.paint_mat("twine")
	rust = K.paint_mat("rust_helm")
	brass = K.paint_mat("brass_dark")
	iron, worn = G.iron_mats()
	pb, pv = (K.paint_mat("brass_capt"), K.paint_mat("brass_verd")) if capt else (None, None)
	if works:
		pv, brass, cloth = (K.paint_mat(tag) for tag in works_regalia.OUTFITS[works][:3])
		pb = K.paint_mat("brass_capt")

	parts = []  # (object, bone name, or a function point -> {bone: weight})

	def add(o, w):
		parts.append((o, w))
		return o

	ch, sp, hp, hd = (Frame(arm, b) for b in ("chest", "spine", "hips", "head"))

	# ---- the spine: lower back on the spine bone, the back on the chest, the neck blending from chest to head
	add(knobby("lumbar", [sp.P(0, -0.04, -0.055), sp.P(0, 0.2, -0.055), sp.P(0, np.linalg.norm(sp.t - sp.h) + 0.02, -0.06)],
		0.021 * BT, bone, bumps=5, depth=0.3, seed=1), "spine")
	col_lo, col_hi = -0.12, 0.22 * WU
	add(knobby("thoracic", [ch.P(0, col_lo, -0.07), ch.P(0, col_hi, -0.07)], 0.017 * BT, bone, bumps=9, depth=0.32, seed=2), "chest")
	for k in range(9):  # the spikes down the back
		u = col_lo + (col_hi - col_lo) * (k + 0.5) / 9
		add(path_tube("spike", [ch.P(0, u, -0.075), ch.P(0, u - 0.016, -0.108), ch.P(0, u - 0.03, -0.12)],
			[(0.008, 0.012), (0.006, 0.009), (MIN_T, MIN_T * 2)], ch.U, bone, n=6), "chest")
	# the skull: big (a dwarf's head), pushed forward over the ribs so the beard falls from the jaw (round 1: it floated)
	SK = 1.34 if rat else 1.25
	rib_front = ch.P(0, 0.035, 0.012 + 0.097)[1]
	C = _v((0, rib_front + 0.107, 1.395 + 0.122 * (SK - 1)))
	if rat or boss:  # (his hunch moves the head bone: the skull sits on it the way the Lost Miner's does on his)
		C = hd.h + _v((0, RAT_SKULL[0], RAT_SKULL[1] + 0.122 * (SK - 1)))
	print("BODY skull middle", [round(float(x), 3) for x in C], "head bone", [round(float(x), 3) for x in hd.h], "rib front", round(float(rib_front), 3))
	skull = Skull(C, 0.104 * SK, 0.122 * SK, 0.122 * SK)
	neck_top = C + _v((0, 0.035, -0.075))
	neck_lo = ch.P(0, 0.2 * WU, -0.065)
	add(knobby("neck", [neck_lo, (neck_lo + neck_top) / 2 + _v((0, 0.01, 0)), neck_top], 0.016 * BT, bone, bumps=5, depth=0.35, seed=3),
		lambda p: {"head": smooth((p[2] - (neck_lo[2] + 0.02)) / max(neck_top[2] - neck_lo[2] - 0.03, 0.01)),
			"chest": 1 - smooth((p[2] - (neck_lo[2] + 0.02)) / max(neck_top[2] - neck_lo[2] - 0.03, 0.01))})

	# ---- the ribs: twelve, six a side, sloping down to the front; the top four meet the breastbone
	f0, drop = 0.012, 0.045
	RIBS = [(0.115, 0.104, 0.080, 3.0), (0.075, 0.127, 0.090, 3.0), (0.035, 0.142, 0.097, 3.0), (-0.005, 0.149, 0.100, 2.98),
		(-0.045, 0.147, 0.098, 2.45), (-0.085, 0.137, 0.092, 2.05)]
	stern = []
	for ri, (u0, W, D, ph1) in enumerate(RIBS):
		u0, W, D = u0 * WU + 0.115 * (WU - 1) * 0.5, W * WX, D * WF
		ph0 = 0.22
		for sx in (-1, 1):
			P, R = [], []
			# (round 5, owner: "broken bits"): his left 3rd rib snapped in two, his right 6th a short broken stub
			s_end = 0.55 if (ri, sx) == (5, -1) else 1.0
			for s in np.linspace(0, s_end, 12):
				ph = ph0 + (ph1 - ph0) * s
				u = u0 - drop * ((ph - ph0) / (math.pi - ph0)) ** 1.6
				P.append(ch.P(sx * W * math.sin(ph), u, f0 - D * math.cos(ph)))
				w = 1.0 - 0.35 * (s > 0.93) - 0.25 * (s < 0.04)
				R.append((0.0105 * w, 0.0155 * w * (1.05 - 0.15 * s)))
			if (ri, sx) == (2, 1):  # snapped: a 1.5 cm gap, the two ends thinner and ragged
				k0, k1 = 5, 7
				add(path_tube("rib", P[:k0 + 1], R[:k0] + [(R[k0][0] * 0.6, R[k0][1] * 0.6)], ch.U, bone, n=6, ex=2.6, jit=0.0012, seed=ri * 2 + 1), "chest")
				add(path_tube("rib", P[k1:], [(R[k1][0] * 0.6, R[k1][1] * 0.6)] + R[k1 + 1:], ch.U, bone, n=6, ex=2.6, jit=0.0012, seed=ri * 2 + 7), "chest")
				continue
			if s_end < 1:
				R[-1] = (R[-1][0] * 0.55, R[-1][1] * 0.55)
			add(path_tube("rib", P, R, ch.U, bone, n=6, ex=2.6, jit=0.0005, seed=ri * 2 + (sx > 0)), "chest")
		if ri < 4:
			ph = ph1
			stern.append(ch.P(0, u0 - drop * ((ph - ph0) / (math.pi - ph0)) ** 1.6, f0 + D * 0.99 + 0.006))
	top, bot = stern[0], stern[-1]
	stern = [top + ch.U * 0.022] + stern + [bot - ch.U * 0.03]
	add(path_tube("sternum", stern, [(0.016, 0.008), (0.022, 0.01), (0.021, 0.01), (0.02, 0.01), (0.016, 0.009), (0.007, 0.005)],
		ch.F, bone, n=8, ex=2.6, seed=7), "chest")
	chest_front = min(p[1] for p in stern)
	# collarbones (from the top of the breastbone to the shoulder) and shoulder blades (on the back of the ribs)
	for sx in (-1, 1):
		sh = _v(arm.data.bones["upperarm." + ("l" if sx > 0 else "r")].head_local)
		a = top + ch.U * 0.012 + ch.X * sx * 0.012
		add(path_tube("collarbone", [a, a + ch.X * sx * 0.06 + ch.U * 0.012 + ch.F * -0.004,
			sh + ch.X * -sx * 0.07 + ch.U * 0.03 + ch.F * 0.03, sh + ch.U * 0.025 + ch.F * 0.01],
			[(0.013, 0.013), (0.0135, 0.0115), (0.013, 0.012), (0.017, 0.015)], ch.U, bone, n=8, seed=20 + sx), "chest")
		P, R = [], []
		for s in np.linspace(0, 1, 9):
			x = (0.065 + 0.125 * s) * WX
			W, D = 0.142 * WX, 0.097 * WF
			fb = f0 - D * math.sqrt(max(0.0, 1 - (min(x, W * 0.97) / W) ** 2)) - 0.009
			P.append(ch.P(sx * x, 0.09 - 0.03 * s + 0.035 * s * s, fb))
			R.append((0.008, (0.055 * (1 - s) ** 0.8 + 0.016 * s) * (0.6 + 0.4 * math.sin(math.pi * min(1, s * 1.6 + 0.15)))))
		add(path_tube("shoulderblade", P, R, ch.U, bone, n=8, ex=2.8, jit=0.0008, seed=24 + sx), "chest")

	# ---- the pelvis on the hips bone
	for sx in (-1, 1):
		lx = arm.data.bones["upperleg." + ("l" if sx > 0 else "r")].head_local
		sk = _v((sx * 0.128, lx[1] - 0.004, lx[2] + 0.02))  # the hip socket
		add(path_tube("hipbone", [sk, sk + _v((sx * 0.022, 0.006, 0.05)), sk + _v((sx * 0.04, 0.008, 0.085)), sk + _v((sx * 0.046, 0.012, 0.112))],
			[(0.03, 0.032), (0.017, 0.046), (0.016, 0.058), (0.012, 0.043)], (0, 1, 0), bone, n=10, ex=2.4, jit=0.001, seed=30 + sx), "hips")
		add(path_tube("hipback", [sk + _v((sx * 0.03, 0.05, 0.11)), _v((sx * 0.06, 0.085, sk[2] + 0.1)), _v((sx * 0.02, 0.08, sk[2] + 0.085))],
			[(0.019, 0.025), (0.018, 0.025), (0.016, 0.022)], (0, 0, 1), bone, n=8, seed=32 + sx), "hips")
		add(path_tube("pubis", [sk + _v((0, -0.012, -0.01)), _v((sx * 0.1, 0.035, sk[2] - 0.07)), _v((sx * 0.06, 0.03, sk[2] - 0.1)),
			_v((sx * 0.035, -0.035, sk[2] - 0.085)), _v((sx * 0.009, -0.055, sk[2] - 0.055))],
			[(0.026, 0.026), (0.02, 0.02), (0.018, 0.018), (0.017, 0.017), (0.016, 0.016)], (0, 0, 1), bone, n=8, seed=34 + sx), "hips")
		add(dome("socketrim", sk + _v((sx * -0.004, 0, 0)), (sx, 0, 0), [(-0.01, 0.034), (0.004, 0.044), (0.016, 0.04), (0.024, 0.024)], bone, n=10), "hips")
	sym_z = arm.data.bones["upperleg.l"].head_local[2] + 0.02 - 0.055
	add(path_tube("symphysis", [(0, -0.05, sym_z + 0.018), (0, -0.056, sym_z), (0, -0.052, sym_z - 0.02)],
		[(0.019, 0.016), (0.022, 0.017), (0.016, 0.013)], (0, 1, 0), bone, n=8), "hips")
	sz = arm.data.bones["upperleg.l"].head_local[2]
	add(path_tube("sacrum", [(0, 0.06, sz + 0.13), (0, 0.075, sz + 0.07), (0, 0.072, sz + 0.0), (0, 0.055, sz - 0.05)],
		[(0.05, 0.02), (0.045, 0.019), (0.03, 0.016), (0.01, 0.008)], (0, 1, 0), bone, n=10, ex=2.6, seed=36), "hips")

	# ---- arms (round 4, owner: "chunkier arms, better hands and claws, the left hand holds a lantern, the wraps stick out")
	lamp_glass = K.glow_mat("glow_lantern", (0.62, 0.8, 0.68), 1.6)
	wood = K.paint_mat("oak_dark")
	for side, sx in (("l", 1), ("r", -1)):
		ua, la, wr = (arm.data.bones[f"{b}.{side}"] for b in ("upperarm", "lowerarm", "wrist"))
		old_arm_bone(long_bone("humerus", ua.head_local, ua.tail_local, 0.025 * BT, bone_old, knob=(1.85, 1.85), up=(0, 0, 1), seed=40 + sx),
			"upperarm." + side, ua.head_local, ua.tail_local, 3, 2)
		h, t = _v(la.head_local), _v(la.tail_local)
		for k, (off, r) in enumerate((((0, -0.019, 0.014), 0.0135 * BT), ((0, 0.019, -0.013), 0.0148 * BT))):
			old_arm_bone(long_bone("forearm", h + _v(off), t + _v(off), r, bone_old, knob=(1.7 - 0.2 * k, 1.5 + 0.25 * k), seed=42 + k + sx),
				"lowerarm." + side, h + _v(off), t + _v(off), 2, 1)
		add(path_tube("carpals", [_v(wr.head_local) - _v((sx * 0.012, 0, 0)), (_v(wr.head_local) + _v(wr.tail_local)) / 2, _v(wr.tail_local) + _v((sx * 0.01, 0, 0))],
			[(0.033, 0.039), (0.037, 0.044), (0.032, 0.039)], (0, 1, 0), bone_old, n=8, ex=2.6, jit=0.0015, seed=46 + sx), "wrist." + side)
		for o in hand(arm, side, bone_old, 1.5 if rat and side == "l" else 4.2, 50 + 20 * (sx > 0)):
			add(o, "hand." + side)
		if rat and side == "l":
			continue  # (his left hand is empty, the claws open; only the shovel arm is wrapped)
		if boss:  # a leather bracer on each forearm: a stiff cuff, an iron band at each end, rivets down its outside
			h, t = _v(la.head_local), _v(la.tail_local)
			L = np.linalg.norm(t - h)
			d = _n(t - h)
			br = 0.034 * BT
			add(G.lathe("bracer", [(L * 0.24, br * 0.9), (L * 0.27, br * 1.06), (L * 0.5, br * 1.0), (L * 0.76, br * 0.9), (L * 0.8, br * 0.78)],
				h, tuple(d), [pv if capt else strap], n=12, ex=2.3, up=(0, 0, 1), tile=0.35, jit=0.0012, seed=44 + sx), "lowerarm." + side)
			for f_, k_ in ((0.31, 1.045), (0.7, 0.93)):
				add(G.lathe("bracer_band", [(-0.012, br * k_ - 0.004), (-0.009, br * k_ + 0.0065), (0.009, br * k_ + 0.0065), (0.012, br * k_ - 0.004)],
					h + d * L * f_, tuple(d), [brass if capt else iron], n=12, ex=2.3, up=(0, 0, 1), tile=0.2, jit=0.0008, seed=47 + sx), "lowerarm." + side)
			out_ = _n(np.cross(d, np.cross(_v((sx, 0, 0)), d)))
			for f_ in (0.4, 0.5, 0.6):
				rr_ = br * (1.03 - 0.25 * (f_ - 0.4))
				add(dome("bracer_rivet", h + d * L * f_ + out_ * (rr_ + 0.002), tuple(out_), [(-0.004, 0.007), (0.002, 0.0065), (0.005, 0.004), (0.0062, MIN_T)], worn, n=8), "lowerarm." + side)
			if capt:  # a brass guard round the upper arm too, with a rolled rim at each end
				h, t = _v(ua.head_local), _v(ua.tail_local)
				L, d = np.linalg.norm(t - h), _n(t - h)
				ur = 0.034 * BT
				add(G.lathe("bracer_upper", [(L * 0.3, ur * 0.86), (L * 0.33, ur * 1.04), (L * 0.55, ur * 1.0), (L * 0.72, ur * 0.96), (L * 0.75, ur * 0.8)],
					h, tuple(d), [pv], n=12, ex=2.3, up=(0, 0, 1), tile=0.35, jit=0.0012, seed=48 + sx), "upperarm." + side)
				for f_, k_ in ((0.345, 1.04), (0.705, 0.97)):
					add(G.lathe("bracer_band", [(-0.01, ur * k_ - 0.004), (-0.007, ur * k_ + 0.006), (0.007, ur * k_ + 0.006), (0.01, ur * k_ - 0.004)],
						h + d * L * f_, tuple(d), [brass], n=12, ex=2.3, up=(0, 0, 1), tile=0.2, jit=0.0008, seed=49 + sx), "upperarm." + side)
			continue
		if side == "l":
			for o in lantern(arm, side, iron, brass, lamp_glass, wood):
				add(o, "hand." + side)
		# cloth wraps round the forearm: one flat bandage wound tight from the elbow to the wrist, the end tucked in
		# (round 3 wobbled out and hung a loose tail: "the ropes stick out")
		L = np.linalg.norm(t - h)
		d = _n(t - h)
		e1 = _v((0, 0, 1))
		e2 = np.cross(d, e1)
		turns, P = 7.0, []
		pitch = L * 0.64 / turns
		for s_ in np.linspace(0, 1, 110):
			ang = 2 * math.pi * turns * s_
			rr = (0.0505 - 0.015 * (1.8 - BT)) * (1.0 - 0.08 * s_)
			P.append(h + d * L * (0.2 + 0.64 * s_) + rr * (math.cos(ang) * e1 + math.sin(ang) * e2))
		ends = [min(1, i / 4, (len(P) - 1 - i) / 4) for i in range(len(P))]
		add(path_tube("wrap", P, [(0.0036 * (0.6 + 0.4 * e), pitch * 0.5 * (0.4 + 0.6 * e)) for e in ends], d, ragm if rat else wrapm, n=6, ex=3.4, tile=0.3), "lowerarm." + side)

	# ---- legs
	for side, sx in (("l", 1), ("r", -1)):
		ul, ll = arm.data.bones["upperleg." + side], arm.data.bones["lowerleg." + side]
		h, t = _v(ul.head_local), _v(ul.tail_local)
		ball = _v((sx * 0.138, h[1] - 0.004, h[2] + 0.02))
		troch = h + _v((sx * 0.022, 0.004, -0.012))
		P = [ball, (ball + troch) / 2, troch, h + (t - h) * 0.25, h + (t - h) * 0.55, h + (t - h) * 0.85, t + _v((0, 0.003, -0.012))]
		R = [(r * BT, q * BT) for r, q in ((0.024, 0.024), (0.015, 0.014), (0.026, 0.022), (0.019, 0.017), (0.0175, 0.016), (0.024, 0.02), (0.032, 0.024))]
		add(path_tube("femur", P, R, (0, -1, 0), bone, n=10, ex=2.2, jit=0.0008, seed=60 + sx), "upperleg." + side)
		h2, t2 = _v(ll.head_local), _v(ll.tail_local)
		add(long_bone("tibia", h2 + _v((0, -0.004, 0)), t2, 0.019 * BT, bone, knob=(1.8, 1.5), up=(0, -1, 0), seed=62 + sx), "lowerleg." + side)
		add(long_bone("fibula", h2 + _v((sx * 0.03, 0.016, -0.02)), t2 + _v((sx * 0.03, 0.012, 0)), 0.0085 * BT, bone, knob=(1.5, 1.6), up=(0, -1, 0), seed=64 + sx), "lowerleg." + side)
		add(path_tube("kneecap", [h2 + _v((0, -0.044, 0.026)), h2 + _v((0, -0.05, 0.0)), h2 + _v((0, -0.044, -0.024))],
			[(0.02, 0.011), (0.024, 0.014), (0.016, 0.009)], (0, -1, 0), bone, n=8), "lowerleg." + side)
		if capt:  # a brass shin guard round the shin bones, a knee cap over the knee
			L2, d2 = np.linalg.norm(t2 - h2), _n(t2 - h2)
			gc = h2 + _v((sx * 0.014, -0.006, 0))
			add(G.lathe("plate_greave", [(L2 * 0.2, 0.05), (L2 * 0.23, 0.066), (L2 * 0.45, 0.064), (L2 * 0.7, 0.056), (L2 * 0.76, 0.06), (L2 * 0.79, 0.048)],
				gc, tuple(d2), [pv], n=12, ex=2.4, up=(0, -1, 0), tile=0.35, jit=0.0014, seed=66 + sx), "lowerleg." + side)
			add(path_tube("plate_greaveridge", [gc + d2 * L2 * f_ + _v((0, -0.064 - 0.006 * (1 - f_), 0)) for f_ in (0.25, 0.45, 0.65, 0.74)],
				[(0.008, 0.006)] * 4, (0, -1, 0), brass, n=6, ex=2.4, tile=0.3), "lowerleg." + side)
			kc = h2 + _v((0, -0.058, 0.004))
			add(G.lathe("kneeplate", [(-0.026, MIN_T), (-0.024, 0.052), (-0.004, 0.054), (0.012, 0.044), (0.022, 0.024), (0.026, MIN_T)],
				kc, (0, -1, 0), [pb], n=14, ex=2.2, up=(0, 0, 1), tile=0.3, jit=0.0012, seed=68 + sx), "lowerleg." + side)
			add(dome("kneerivet", kc + _v((0, -0.027, 0)), (0, -1, 0), [(-0.004, 0.009), (0.002, 0.0085), (0.006, 0.005), (0.0075, MIN_T)], worn, n=8), "lowerleg." + side)

	# ---- the skull, jaw, teeth and eyes (head)
	skull_o = add(skull.build(bone, sock), "head")
	sockets = []
	for sx in (-1, 1):
		th, t = sx * skull.EYE_TH, skull.EYE_T
		p_out = skull.point(th, t)
		inward = _n(skull.C + _v((0, 0, t * skull.H)) - p_out)
		# a black egg filling the deep eye hole, its front well under the rim so the bone's edge reads (round 2)
		depth_pt = p_out - inward * 0.008
		sockets.append(add(G.lathe("socket", [(-0.02, MIN_T), (-0.014, 0.025), (-0.003, 0.032), (0.008, 0.029), (0.014, 0.019), (0.019, MIN_T)],
			depth_pt - inward * 0.012, tuple(-inward), [sock], n=16), "head"))
		# (round 4, owner: "bring back the old in-game eyes with the dark splats"): no lights in them any more (round 2's
		# white dots read as toy eyes); the holes are painted pitch black with jagged dark splats round them (crack_skull)
		# a heavy brow ridge over the eye, sloping down to the middle (an angry frown, like the concept)
		P = [skull.out(sx * a_, t_, h_) for a_, t_, h_ in ((1.05, -0.01, -0.004), (0.85, 0.08, 0.006), (0.5, 0.09, 0.01),
			(0.25, 0.02, 0.01), (0.1, -0.06, 0.005))]
		add(path_tube("brow", P, [(0.013, 0.012), (0.02, 0.016), (0.024, 0.018), (0.02, 0.016), (0.013, 0.012)], (0, 0, 1), bone,
			n=8, ex=2.4, jit=0.0012, seed=72 + sx), "head")
		# (the cheekbones are in the skull's own surface now: Skull.bump, round 5)
	# the old in-game face paint (kaykit_miners.crack_skull): cracks, pick scratches and a dark splat round each eye
	eye_deg = math.degrees(skull.EYE_TH)
	K.crack_skull(skull_o, sockets[0], cfg, name, skull.C[2] + 0.3 * skull.H,
		extra=[("e", eye_deg, 0.034, 0, 0, 0.8), ("e", -eye_deg, 0.034, 0, 0, 0.8)])
	zb = skull.C[2] - skull.H  # the skull's bottom (upper teeth)
	for i in range(7):  # upper teeth: big, square, a little uneven (round 2: they were pegs)
		th = -0.58 + 1.16 * i / 6
		p = skull.point(th, -1.0)
		q = skull.C + (p - skull.C) * 0.9
		q[2] = zb + rng.uniform(-0.002, 0.002)
		add(G.lathe("tooth", [(0.006, 0.009), (-0.006, 0.0095), (-0.016, 0.0085), (-0.022, 0.005), (-0.024, MIN_T)], q, (0, 0, 1),
			[bone], n=6, up=(0, 1, 0), jit=0.0008, seed=90 + i), "head")
	def jxy(th):
		p = skull.point(th, -0.85)
		return skull.C + (p - skull.C) * _v((0.95, 0.95, 0.0))

	# the lower jaw: a horseshoe from below the ears round to the chin, teeth on top
	P, R = [], []
	for s in np.linspace(-1, 1, 21):
		th = s * 1.5
		q = jxy(th)
		chin = 1 - abs(s) ** 1.6
		q[2] = zb - 0.026 - 0.03 * chin
		if abs(s) > 0.85:  # rising to the skull below the ears
			q[2] += (abs(s) - 0.85) / 0.15 * 0.07
		P.append(q)
		R.append((0.013 + 0.004 * chin, 0.022 + 0.005 * chin))
	jaw = add(path_tube("jaw", P, R, (0, 0, 1), bone, n=8, ex=2.6, jit=0.0008, seed=70), "head")
	for i in range(8):
		th = -0.6 + 1.2 * i / 7
		q = skull.C + (jxy(th) - skull.C) * _v((0.95, 0.95, 0.0))
		q[2] = zb - 0.026 - 0.03 * (1 - abs(th / 1.5) ** 1.6) + 0.02
		add(G.lathe("tooth", [(-0.004, 0.0085), (0.006, 0.008), (0.012, 0.005), (0.015, MIN_T)], q, (0, 0, 1), [bone], n=6, up=(0, 1, 0)), "head")

	# ---- cracks (round 2, owner: "very few details"): thin dark splits sunk into the old bone
	def skull_pt(th, t, h):
		p, nrm = skull.base(th, t)
		return skull.point(th, t) + nrm * h
	for pts in (((0.88, 0.1), (0.98, 0.03), (0.95, -0.05), (1.1, -0.11), (1.2, -0.2), (1.32, -0.24)),
			((-1.25, 0.1), (-1.36, 0.02), (-1.31, -0.07), (-1.46, -0.15), (-1.52, -0.24)),
			((0.98, 0.03), (1.12, 0.06), (1.22, 0.02)),
			# (round 5, owner: "much more damage on the bones") from his right eye down the cheek; up his left brow
			((-0.74, -0.3), (-0.8, -0.4), (-0.74, -0.5), (-0.82, -0.62), (-0.78, -0.72)),
			((0.22, 0.04), (0.3, 0.12), (0.24, 0.2), (0.32, 0.27)),
			((-1.62, -0.05), (-1.7, -0.14), (-1.64, -0.25), (-1.75, -0.34))):
		P = [skull_pt(a_, t_, -0.0006) for a_, t_ in pts]
		R = [(0.0016, 0.0016)] + [(0.0026, 0.0026)] * (len(P) - 2) + [(0.0012, 0.0012)]
		add(path_tube("crack", P, R, (0, 0, 1), sock, n=5, ex=2.0), "head")
	for bname, s0, s1, ang0, r in (("upperleg.l", 0.35, 0.7, -2.2, 0.0175 * BT * 0.95),
			("lowerleg.r", 0.3, 0.55, 0.6, 0.019 * BT * 0.93)):
		bb = arm.data.bones[bname]
		h, t = _v(bb.head_local), _v(bb.tail_local)
		d = _n(t - h)
		e1 = _n(np.cross(d, (1, 0, 0)))
		e2 = np.cross(d, e1)
		P = []
		for i, s_ in enumerate(np.linspace(s0, s1, 6)):
			a_ = ang0 + 0.25 * (i % 2) - 0.12
			P.append(h + (t - h) * s_ + (r - 0.0006) * (math.cos(a_) * e1 + math.sin(a_) * e2))
		R = [(0.0014, 0.0014)] + [(0.0024, 0.0024)] * 4 + [(0.0012, 0.0012)]
		add(path_tube("crack", P, R, d, sock, n=5, ex=2.0), bname)

	# ---- boots: a leather shaft round the shin, the shoe on the foot, the toe cap on the toes, a thick sole, a strap
	for side, sx in (("l", 1), ("r", -1)):
		fb, tb = arm.data.bones["foot." + side], arm.data.bones["toes." + side]
		ank = _v(fb.head_local)
		x0 = ank[0]
		z0 = floor
		if rat:
			rat_foot(add, side, sx, ank, _v(tb.head_local), z0, bone, ragm)
			continue
		add(G.lathe("bootshaft", [(0.0, 0.05), (0.04, 0.06), (0.11, 0.063), (0.15, 0.066), (0.158, 0.074), (0.172, 0.077), (0.182, 0.072), (0.186, 0.062)],
			(x0, ank[1] + 0.012, z0 + 0.06), (0, 0, 1), [boot], n=14, ex=2.2, up=(0, -1, 0), tile=0.35, jit=0.0015, seed=80 + sx), "lowerleg." + side)
		if side == "r":  # a ragged hole worn through the right boot's outer side, the shin bone showing in it
			shaft = parts[-1][0]
			hc, hn, lens = tear_hole(shaft, (x0 - 0.07, ank[1] - 0.02, z0 + 0.15), 0.021, 91, sock)
			add(lens, "lowerleg." + side)
		ys = np.linspace(ank[1] + 0.07, _v(tb.head_local)[1] - 0.004, 9)
		P, R = [], []
		for i, y in enumerate(ys):
			s = i / (len(ys) - 1)
			P.append((x0, y, z0 + 0.087 - 0.02 * s))  # (bottom inside the sole: shimmer)
			R.append(((0.058 + 0.016 * s) * (0.55 if i == 0 else 1), (0.07 - 0.018 * s) * (0.6 if i == 0 else 1)))
		shoe = path_tube("shoe", P, R, (0, 0, 1), boot, n=14, ex=2.5, jit=0.0012, seed=82 + sx, tile=0.35)
		add(shoe, "foot." + side)
		# (round 5, owner: "more rips and holes in the boots") the shoe split on its outer side, the left shaft worn through
		hc, hn, lens = tear_hole(shoe, (x0 + sx * 0.08, ys[4], z0 + 0.075), 0.016, 97 + sx, sock)
		add(lens, "foot." + side)
		# (round 10, owner: "boots with holes, older too") the shoe's inner side split as well, the left shin and right heel worn through
		hc, hn, lens = tear_hole(shoe, (x0 - sx * 0.08, ys[2], z0 + 0.08), 0.014, 101 + sx, sock)
		add(lens, "foot." + side)
		shaft_ = next(o for o, _ in reversed(parts) if o.name.startswith("bootshaft"))
		hc, hn, lens = tear_hole(shaft_, (x0, ank[1] + 0.012 + (-0.07 if side == "l" else 0.07), z0 + (0.2 if side == "l" else 0.13)), 0.018, 104 + sx, sock)
		add(lens, "lowerleg." + side)
		if side == "l":
			hc, hn, lens = tear_hole(next(o for o, _ in reversed(parts) if o.name.startswith("bootshaft")), (x0 + 0.07, ank[1] + 0.03, z0 + 0.12), 0.017, 95, sock)
			add(lens, "lowerleg." + side)
		ty0 = _v(tb.head_local)[1] + 0.01
		ys = np.linspace(ty0, ty0 - 0.125, 8)
		P, R = [], []
		for i, y in enumerate(ys):
			s = i / (len(ys) - 1)
			P.append((x0, y, z0 + 0.063 - 0.012 * s))
			k = math.sqrt(max(0.0, 1 - s ** 3.5))
			R.append((max(0.077 * k, MIN_T * 3), max(0.054 * k * (1 - 0.15 * s), MIN_T * 3)))
		toecap = add(path_tube("toecap", P, R, (0, 0, 1), boot, n=14, ex=2.6, jit=0.0012, seed=84 + sx, tile=0.35), "toes." + side)
		if side == "r":  # (round 5) the right toe cap torn too
			hc, hn, lens = tear_hole(toecap, (x0 - 0.04, ty0 - 0.05, z0 + 0.1), 0.019, 96, sock)
			add(lens, "toes." + side)
		if side == "l":  # the left toe cap worn through, two toe bones poking out of it
			hc, hn, lens = tear_hole(toecap, (x0 + 0.03, ty0 - 0.07, z0 + 0.11), 0.024, 92, sock)
			add(lens, "toes." + side)
			for k, dx in enumerate((-0.011, 0.012)):
				tc = hc - hn * 0.006 + _v((dx, 0, 0))
				add(long_bone("toebone", tc + _v((0, 0.022, 0.004)), tc + _v((0, -0.012, -0.002)), 0.0085, bone, knob=(1.5, 1.6), up=tuple(hn), n=7, seed=93 + k), "toes." + side)
		# soles: heel to ball (foot), ball to tip (toes), squared off
		yb = _v(tb.head_local)[1]
		add(path_tube("sole", [(x0, ank[1] + 0.09, z0 + 0.021), (x0, ank[1] + 0.03, z0 + 0.021), (x0, yb + 0.02, z0 + 0.021)],
			[(0.05, 0.021), (0.066, 0.021), (0.072, 0.021)], (0, 0, 1), sole, n=12, ex=4.0, seed=86 + sx, tile=0.35), "foot." + side)
		add(path_tube("sole", [(x0, yb + 0.012, z0 + 0.0215), (x0, yb - 0.06, z0 + 0.0215), (x0, yb - 0.112, z0 + 0.0215), (x0, yb - 0.128, z0 + 0.0215)],
			[(0.08, 0.0215), (0.08, 0.0215), (0.06, 0.0215), (0.03, 0.017)], (0, 0, 1), sole, n=12, ex=4.0, seed=88 + sx, tile=0.35), "toes." + side)
		# the strap over the instep with its buckle, and rivets round the toe cap
		ym = ank[1] - 0.03
		rr = [_v((x0, ym, z0 + 0.07)) + _v((math.sin(a) * 0.072, 0, math.cos(a) * 0.075)) for a in np.linspace(-1.9, 1.9, 9)]
		add(path_tube("bootstrap", rr, [(0.004, 0.012)] * len(rr), (0, 1, 0), strap, n=6, ex=3.0, tile=0.3), "foot." + side)
		bk = rr[len(rr) // 2 + sx * 2]
		add(path_tube("buckle", [bk + _v((0, -0.016, 0.0)), bk + _v((0, 0.016, 0.0))], [(0.006, 0.016), (0.006, 0.016)],
			(0, 0, 1), iron, n=6, ex=4.0), "foot." + side)
		for a in np.linspace(-1.2, 1.2, 5):
			c = _v((x0 + math.sin(a) * 0.075, ty0 - 0.035, z0 + 0.05 + math.cos(a) * 0.05))
			add(dome("rivet", c, (math.sin(a), -0.3, math.cos(a)), [(-0.003, 0.0065), (0.002, 0.006), (0.0045, 0.0035), (0.0055, MIN_T)], worn, n=8), "toes." + side)

	# ---- clothes: the skirt and belt, the strap across the ribs, then the cloak over everything
	body_now = [o for o, _ in parts if not o.name.startswith(("humerus", "forearm", "carpals", "finger", "thumb", "metacarpal", "wrap", "claw", "lantern", "bracer", "shoulderplate", "plate"))]
	bvh = bvh_of(body_now)
	ul_l, ul_r = (_v(arm.data.bones["upperleg." + s].head_local) for s in "lr")
	k_l = _v(arm.data.bones["lowerleg.l"].head_local)
	z_top = ul_l[2] + 0.115
	z_bot = k_l[2] + (0.15 if rat else 0.075)  # (the Rat's: a short rag)
	NJ, NI = 9, 36
	Pts, Out = [], []
	prev = None
	for j in range(NJ):
		t = j / (NJ - 1)
		z = z_top + (z_bot - z_top) * t
		row, orow = [], []
		for i in range(NI):
			th = 2 * math.pi * i / NI
			d = _v((math.sin(th), -math.cos(th), 0.0))
			c = _v((0, 0.01, z))
			p = c + d * _v((0.15 + 0.06 * t, 0.115 + 0.04 * t, 0)) * 1.0
			p = push_out(p, c, bvh, 0.024)
			if prev is not None:  # the cloth falls, it never goes back in
				pr = prev[i] - _v((0, 0, prev[i][2] - z))
				if np.linalg.norm(pr[:2] - c[:2]) > np.linalg.norm(p[:2] - c[:2]):
					p = _v((pr[0], pr[1], z))
			if j == NJ - 1:  # the ragged hem: tatters of different lengths
				p[2] -= rng.uniform(0.0, 0.06) + 0.05 * (i % 3 == 0)
			if j > 1:  # (round 4) soft folds hanging down, only ever outward
				p = p + d * 0.014 * t * (0.5 + 0.5 * math.sin(i * 2 * math.pi * 7 / NI + 0.7))
			row.append(p)
			orow.append(d)
		Pts.append(row)
		Out.append(orow)
		prev = row
	SKIRT_SKIP = [(5, 30), (6, 30), (6, 31), (4, 12),
		(2, 5), (5, 8), (6, 8), (6, 9), (3, 20), (5, 22), (6, 23), (5, 16), (6, 2), (4, 26), (6, 33)]  # (round 5: more rips; never the last row of cells, it doubles the hem)
	if rat:  # in tatters: long slits up from the hem, holes
		SKIRT_SKIP = [(6, 4), (5, 4), (4, 4), (6, 5), (6, 13), (5, 13), (4, 14), (3, 14), (6, 21), (5, 21), (6, 22), (4, 27), (5, 27), (6, 27),
			(6, 28), (3, 8), (2, 31), (3, 31), (6, 33), (5, 34), (4, 18), (6, 9), (6, 17)]
	skirt = sheet("skirt", Pts, Out, 0.011, cloth, closed=True, skip=SKIRT_SKIP)

	def skirt_w(p, top=z_top, bot=z_bot):
		t = max(0.0, min(1.0, (top - p[2]) / (top - bot)))
		leg = 0.8 * t * t
		side = smooth((p[0] - ul_r[0]) / (ul_l[0] - ul_r[0]))
		return {"hips": 1 - leg, "upperleg.l": leg * side, "upperleg.r": leg * (1 - side)}
	add(skirt, skirt_w)
	# the belt over the skirt's top, a buckle in front, the pouch hanging at his left
	belt = []
	for i in range(NI):
		p = Pts[1][i] * 0.5 + Pts[0][i] * 0.5
		belt.append(p + Out[0][i] * 0.017)
	if rat:
		rat_belt(add, belt, Pts, Out, NI, twine, ragm)
	else:
		add(path_tube("belt", belt, [(0.007, 0.027) if boss else (0.006, 0.019)] * NI, (0, 0, 1), strap, n=6, ex=3.0, closed=True, tile=0.35), "hips")
	if boss:
		boss_belt(add, belt, Out[0], NI, iron, worn, brass)
	for i in ([] if rat else range(2, NI - 1, 3)):  # rivets along the belt (round 2)
		if abs(i - NI * 0.88) < 2:
			continue  # (the pouch hangs there)
		add(dome("beltrivet", belt[i] + Out[0][i] * 0.004, Out[0][i], [(-0.003, 0.0055), (0.002, 0.005), (0.0045, 0.003), (0.0055, MIN_T)], worn, n=8), "hips")
	bf = belt[0] + _v((0, -0.012, 0))
	if not rat:
		bk_ = 1.45 if boss else 1.0  # (the Foreman's: a big brass plate)
		add(path_tube("beltbuckle", [bf + _v((-0.022 * bk_, 0, 0)), bf + _v((0.022 * bk_, 0, 0))], [(0.022 * bk_, 0.006), (0.022 * bk_, 0.006)], (0, -1, 0), brass if boss else iron, n=8, ex=4.0), "hips")
		add(path_tube("beltpin", [bf + _v((0, -0.004, 0.016)), bf + _v((0, -0.009, 0.0)), bf + _v((0, -0.007, -0.016))],
			[(0.003, 0.003)] * 3, (0, -1, 0), worn, n=6), "hips")
	if not rat and not capt:  # (the Captain: hip plates there instead)
		pi_ = int(NI * 0.88)  # front-left
		pc = belt[pi_] + Out[0][pi_] * 0.03 + _v((0, 0, -0.045))
		po = Out[0][pi_]
		add(path_tube("pouch", [pc + _v((0, 0, 0.045)), pc + _v((0, 0, 0.02)), pc + _v((0, 0, -0.03)), pc + _v((0, 0, -0.05))],
			[(0.036, 0.018), (0.042, 0.026), (0.044, 0.028), (0.034, 0.02)], po, strap, n=10, ex=3.0, jit=0.001, seed=90, tile=0.3), "hips")
		add(path_tube("pouchflap", [pc + _v((0, 0, 0.047)) + po * 0.006, pc + _v((0, 0, 0.02)) + po * 0.03, pc + po * 0.033],
			[(0.045, 0.004), (0.047, 0.004), (0.04, 0.003)], po, strap, n=6, ex=3.5, tile=0.3), "hips")
		add(dome("pouchstud", pc + po * 0.035, po, [(-0.002, 0.006), (0.003, 0.0055), (0.006, MIN_T)], worn, n=8), "hips")

	if works:
		works_regalia.apron(K, add, Pts, Out, skirt_w, works, pv, brass, cloth, strap)
	if capt and works not in ("forge_foreman", "smeltwarden"):
		captain_tassets(add, Pts, Out, z_top, z_bot, skirt_w, pv, brass, worn, 4 if works else 1)
	# the strap across the ribs: over the left shoulder, under the right arm, round the back
	if not rat and not capt:
		a1 = _n(ch.X * 1.0 + ch.U * 0.8)
		c0 = ch.P(0, 0.035, f0)
		SP = []
		for k in range(48):
			ps = 2 * math.pi * k / 48
			p = c0 + a1 * 0.21 * WX * math.cos(ps) + ch.F * 0.116 * WF * math.sin(ps)
			u = np.dot(p - ch.h, ch.U)
			p = push_out(p, ch.h + ch.U * u + ch.F * f0, bvh, 0.012)
			SP.append(p)
		nrm = np.cross(a1, ch.F)
		add(path_tube("chest_strap", SP, [(0.0055, 0.019)] * 48, nrm, strap, n=6, ex=3.0, closed=True, tile=0.35), "chest")
		for k in list(range(2, 10, 3)) + list(range(16, 46, 4)):  # rivets down the strap (round 2)
			so = _n(SP[k] - (ch.h + ch.U * np.dot(SP[k] - ch.h, ch.U) + ch.F * f0))
			add(dome("straprivet", SP[k] + so * 0.0035, so, [(-0.003, 0.0052), (0.002, 0.0048), (0.0045, 0.003), (0.0055, MIN_T)], worn, n=8), "chest")
		bq = SP[12]  # the buckle on the front
		bd = _n(SP[13] - SP[11])
		bo = _n(bq - (ch.h + ch.U * np.dot(bq - ch.h, ch.U) + ch.F * f0))
		frame = [bq + bo * 0.007 + bd * a + nrm * b for a, b in ((0.02, 0.026), (-0.02, 0.026), (-0.02, -0.026), (0.02, -0.026))]
		ring = []
		for i in range(4):
			for s in (0.15, 0.5, 0.85):
				ring.append(frame[i] * (1 - s) + frame[(i + 1) % 4] * s)
		add(path_tube("strapbuckle", ring, [(0.004, 0.004)] * len(ring), bo, iron, n=6, closed=True), "chest")

	if capt:  # the breastplate goes on before the cloak, so the cloak drapes over its sides
		chest_front = min(chest_front, captain_cuirass(add, arm, ch, sp, parts, z_top, pv, pb, brass, worn, WX, WF, works) - 0.004)
	# the cloak: round the neck, over the shoulders, down the back to the hips, open in front, patched and ragged
	cl_bvh = bvh_of([o for o, _ in parts if not o.name.startswith(("humerus", "forearm", "carpals", "finger", "thumb", "metacarpal", "wrap", "claw", "lantern", "bracer", "shoulderplate", "plate"))])  # (Foreman: his bracers pulled the cloak out to his wrists)
	NJ, NI = 12, 25
	thmax = math.radians(104)
	spine_pts = [ch.P(0, 0.2 * WU, -0.0), ch.P(0, 0.0, -0.0), sp.P(0, 0.1, 0.0), hp.P(0, 0.1, 0.0)]

	def axis_at(z):
		zs = [p[2] for p in spine_pts]
		for i in range(len(spine_pts) - 1):
			if zs[i + 1] <= z <= zs[i]:
				f = (z - zs[i + 1]) / max(zs[i] - zs[i + 1], 1e-6)
				return spine_pts[i + 1] + (spine_pts[i] - spine_pts[i + 1]) * f
		return spine_pts[0] if z > zs[0] else spine_pts[-1]
	Pts, Out = [], []
	hem = [rng.uniform(-0.06, 0.02) - 0.06 * (i % 3 == 1) - 0.02 * (i % 2) for i in range(NI)]  # (round 4: deeper tatters)
	def rad(p):  # how far a point sits out from the body's middle line (top view)
		c = axis_at(p[2])
		return math.hypot(p[0], p[1] - c[1])
	NS = 4  # rows round the collar and over the shoulders, then the hanging rows
	for j in range(NJ):
		row, orow = [], []
		for i in range(NI):
			th = -thmax + 2 * thmax * i / (NI - 1)
			if j < NS:
				q = j / (NS - 1)
				cr = (0.085, 0.078)  # collar (x, f) half-sizes round the neck
				sr = (0.305 * WX, 0.14 * WF)  # over the shoulders
				x = math.sin(th) * (cr[0] + (sr[0] - cr[0]) * q)
				f = 0.0 - math.cos(th) * (cr[1] + (sr[1] - cr[1]) * q) + 0.01 * q
				u = 0.235 * WU - 0.085 * q - 0.035 * q * abs(math.sin(th))
				p = ch.P(x, u, f)
			else:
				base = Pts[NS - 1][i]
				q = (j - NS + 1) / (NJ - NS)
				L = 0.12 + 0.36 * math.cos(th / thmax * math.pi / 2) ** 1.3
				if rat:  # (a short ragged shoulder cape)
					L = 0.06 + 0.15 * math.cos(th / thmax * math.pi / 2) ** 1.3
				L += hem[i] * q ** 3
				p = base + _v((0, 0, -L * q))
				c0 = axis_at(p[2])
				# (round 1: it kept the shoulders' width all the way down, a turtle shell): it falls in to hang on the back
				p[0] *= 1 - 0.3 * smooth(q * 1.6)
				p[1] = c0[1] + (p[1] - c0[1]) * (1 - 0.3 * smooth(q * 1.6))
			c = axis_at(p[2])
			c = _v((0, c[1], p[2]))
			if j > 0:
				p = push_out(p, c, cl_bvh, 0.022)
			if j >= NS:  # (round 4) heavy folds down the back, only ever outward so nothing pokes through
				q = (j - NS + 1) / (NJ - NS)
				dd = p - c
				dd[2] = 0
				p = p + _n(dd) * 0.022 * q ** 0.8 * (0.5 + 0.5 * math.sin(th * 9.5 + 0.4))
			row.append(p)
			d = p - c
			d[2] = 0.25 if j == 0 else 0.0  # (the collar's way out tilts up)
			orow.append(_n(d))
		Pts.append(row)
		Out.append(orow)
	CLOAK_SKIP = [(7, 7), (8, 7), (8, 8), (9, 16), (6, 19),
		(5, 3), (9, 4), (9, 5), (9, 11), (4, 12), (9, 20), (9, 21), (7, 22), (5, 9), (8, 13), (9, 1)]  # (round 5: more rips; not row 10, the hem)
	if rat:
		CLOAK_SKIP = [(9, 3), (9, 4), (8, 4), (7, 4), (9, 9), (9, 10), (8, 10), (7, 10), (6, 10), (9, 15), (9, 16), (8, 16), (8, 20), (9, 20),
			(9, 21), (6, 6), (7, 18), (9, 22), (5, 13), (9, 1), (8, 1)]
	add(sheet("cloak", Pts, Out, 0.012, cloth, skip=CLOAK_SKIP), "chest")
	# a patch on the left shoulder's back, sewn on with big stitches
	PJ = [3, 4, 5, 6]
	PI = [int(NI * 0.66) + k for k in range(4)]
	pp = [[Pts[j][i] + Out[j][i] * 0.019 for i in PI] for j in PJ]
	po_ = [[Out[j][i] for i in PI] for j in PJ]
	add(sheet("patch", pp, po_, 0.004, patch), "chest")
	for k in range(len(PI) - 1):
		for j in (0, len(PJ) - 1):
			a = pp[j][k] * 0.5 + pp[j][k + 1] * 0.5 + po_[j][k] * 0.005
			add(path_tube("stitch", [a - po_[j][k] * 0.004 + _v((0, 0, 0.006)), a + po_[j][k] * 0.002, a - po_[j][k] * 0.004 + _v((0, 0, -0.006))],
				[(0.0018, 0.0018)] * 3, po_[j][k], strap, n=5), "chest")

	if boss:
		for side, sx in (("l", 1), ("r", -1)):
			if works:
				spike = works in ("bell_ringer", "master_of_works") or (works == "forge_foreman" and sx < 0)
				lames = 2 if works in ("bell_ringer", "master_of_works") else int(sx < 0)
				shoulder_plate(add, _v(arm.data.bones["upperarm." + side].head_local), side, sx, pv, brass, worn, BT, spike=spike, lames=lames, rim_clearance=.013 if works=="master_of_works" else .006)
			elif capt:  # green-stained brass, no spike, two lames hanging under it
				shoulder_plate(add, _v(arm.data.bones["upperarm." + side].head_local), side, sx, pv, brass, worn, BT, spike=False, lames=2)
			else:
				shoulder_plate(add, _v(arm.data.bones["upperarm." + side].head_local), side, sx, rust, iron, worn, BT)
	# ---- (round 5, owner: "much more damage on the bones, they look too perfect: chipped, broken, some blackened")
	drng = random.Random(5362)
	for o, _ in parts:
		if not o.data.materials or o.data.materials[0] not in (bone, bone_old) or o.name.startswith(("tooth", "skull", "humerus", "forearm")):
			continue
		damage_bone(o, drng, char)

	# ---- join everything into one body (each piece keeps its bone weights)
	objs = []
	for o, w in parts:
		if isinstance(w, str):
			g = o.vertex_groups.new(name=w)
			g.add(range(len(o.data.vertices)), 1.0, "REPLACE")
		else:
			gs = {}
			for v in o.data.vertices:
				for b, x in w(o.matrix_world @ v.co).items():
					if b not in gs:
						gs[b] = o.vertex_groups.get(b) or o.vertex_groups.new(name=b)
					gs[b].add([v.index], max(0.0, x), "REPLACE")
		objs.append(o)
	jaw_lo, jaw_hi = K.bounds([jaw])
	bpy.ops.object.select_all(action="DESELECT")
	for o in objs:
		o.select_set(True)
	bpy.context.view_layer.objects.active = objs[0]
	bpy.ops.object.join()
	body = bpy.context.object
	body.name = "skeleton_body"
	body.data.name = "skeleton_body"
	m = body.modifiers.new("Armature", "ARMATURE")
	m.object = arm
	body.parent = arm
	body.matrix_parent_inverse = arm.matrix_world.inverted()

	# ---- the rusty helmet with its lamp (head)
	hm = cap(skull, K.paint_mat("cap_wool"), K.paint_mat("cap_band"), K.paint_mat("candle_wax"), worn, sock) if rat else helmet(skull, cfg, rust, brass, iron, worn, boss=boss, horn=bone_old,
		knight=dict(plate=pv, bright=pb, plume=cloth) if capt else None)
	K.skin_to(hm, arm, "head")
	# ---- the beard (skeleton_gear's, F1343). Round 2 (owner: "his beard should be further up, near his nose"): the
	# moustache starts right under the nose hole and covers the mouth, like the concept's
	k = K.HK
	width = cfg["beard_w"] * (0.5 + 0.5 * k)
	nose_z = skull.C[2] - 0.8 * skull.H
	face_y = skull.point(0.0, -0.85)[1]
	top = nose_z - 0.008 - 0.05 * width
	front = face_y - 0.006 + 0.03 * width
	jl = jaw_lo.copy()
	jl.z, jl.y = top - 0.14 * k, front - 0.06 * k
	b = K.beard(jl, jaw_hi, min(chest_front, front + 0.03), cfg)
	if boss:  # three braids, each bound with brass rings
		braid(b, cfg, xs=(0.0, -cfg.get("braid_x", 0.075), cfg.get("braid_x", 0.075)), ring=brass)
	elif not rat:  # (the Rat's beard: short and scruffy, no braid)
		braid(b, cfg)
	K.skin_to(b, arm, "head")
	return body, hm, b

def chain_links(name, pts, mat, major=0.017, wire=0.0042):
	"""A chain along a path: oval links, each through the next and turned a quarter (like the crusher's chains)."""
	pts = [_v(p) for p in pts]
	seg = [float(np.linalg.norm(pts[i + 1] - pts[i])) for i in range(len(pts) - 1)]
	total = sum(seg)
	step = 2 * (major - wire) - 0.003
	n = max(2, int(round(total / step)))

	def at(dist):
		for i, L in enumerate(seg):
			if dist <= L or i == len(seg) - 1:
				f = min(1.0, dist / max(L, 1e-6))
				return pts[i] + (pts[i + 1] - pts[i]) * f, _n(pts[i + 1] - pts[i])
			dist -= L
	out = []
	for k in range(n):
		c, T = at(total * (k + 0.5) / n)
		side = _n(np.cross(T, _v((0, 0, 1)))) if abs(T[2]) < 0.95 else _v((1, 0, 0))
		upv = np.cross(side, T)
		N = side if k % 2 else upv
		ring = [c + T * major * math.cos(a) + N * major * 0.6 * math.sin(a) for a in np.linspace(0, 2 * math.pi, 10, endpoint=False)]
		out.append(path_tube(name, ring, [(wire, wire)] * 10, tuple(np.cross(T, N)), mat, n=5, ex=2.0, tile=0.1, closed=True))
	return out


def boss_belt(add, belt, Out, NI, iron, worn, brass):
	"""The Foreman's belt gear (F1362): a ring of three big keys at his hip, and a chain looped along the belt from
	two iron staples (the foreman held the keys to every gate in the mine)."""
	i0 = int(NI * 0.13)
	o = Out[i0]
	top = belt[i0] + o * 0.012 + _v((0, 0, -0.012))
	rc = top + _v((0, 0, -0.034)) + o * 0.008
	tng = _n(np.cross(o, _v((0, 0, 1))))
	add(path_tube("keystaple", [belt[i0] + o * 0.002 + _v((0, 0, 0.012)), belt[i0] + o * 0.018, top + o * 0.004, belt[i0] + o * 0.002 + _v((0, 0, -0.02))],
		[(0.004, 0.004)] * 4, tuple(tng), iron, n=6, tile=0.1), "hips")
	ring = [rc + tng * 0.034 * math.cos(a) + _v((0, 0, 0.034 * math.sin(a))) for a in np.linspace(0, 2 * math.pi, 16, endpoint=False)]
	add(path_tube("keyring", ring, [(0.0042, 0.0042)] * 16, tuple(o), worn, n=6, tile=0.1, closed=True), "hips")
	for k, (ang, ln, m) in enumerate(((-2.05, 0.095, brass), (-1.57, 0.12, worn), (-1.1, 0.085, iron))):
		hang = rc + tng * 0.034 * math.cos(ang) + _v((0, 0, 0.034 * math.sin(ang))) + o * (0.006 + 0.007 * k)
		dn = _n(_v((0, 0, -1)) + tng * 0.35 * math.cos(ang))
		bow = [hang - dn * 0.004 + dn * 0.015 * (1 - math.cos(a)) + tng * 0.015 * math.sin(a) for a in np.linspace(0, 2 * math.pi, 10, endpoint=False)]
		add(path_tube("keybow", bow, [(0.0036, 0.0036)] * 10, tuple(o), m, n=5, tile=0.1, closed=True), "hips")
		a0 = hang + dn * 0.024
		add(path_tube("keyshaft", [a0, a0 + dn * ln * 0.5, a0 + dn * ln], [(0.0042, 0.0042)] * 3, tuple(o), m, n=6, tile=0.1), "hips")
		for f_ in (0.74, 0.93):  # the bit: two teeth
			q = a0 + dn * ln * f_
			add(path_tube("keybit", [q - tng * 0.002, q + tng * 0.018], [(0.0026, 0.0075), (0.0026, 0.0075)], tuple(dn), m, n=4, ex=4.0, tile=0.1), "hips")
	# the chain: from a staple at his left hip, sagging along the skirt, to a staple at the back
	ia, ib = int(NI * 0.27), int(NI * 0.47)
	pts = []
	for s in np.linspace(0, 1, 13):
		f = ia + (ib - ia) * s
		k0 = int(f)
		p = belt[k0] * (1 - (f - k0)) + belt[min(k0 + 1, NI - 1)] * (f - k0)
		oo = _n(Out[k0] * (1 - (f - k0)) + Out[min(k0 + 1, NI - 1)] * (f - k0))
		sag = math.sin(math.pi * s) ** 0.8
		pts.append(p + oo * (0.02 + 0.03 * sag) + _v((0, 0, -0.012 - 0.1 * sag)))
	for o_ in chain_links("beltchain", pts, iron):
		add(o_, "hips")
	for i_ in (ia, ib):
		add(dome("chainstaple", belt[i_] + Out[i_] * 0.004, tuple(Out[i_]), [(-0.004, 0.012), (0.004, 0.0115), (0.012, 0.008), (0.02, 0.0075), (0.024, MIN_T)], worn, n=8), "hips")


def shoulder_plate(add, sh, side, sx, plate, iron, worn, BT, spike=True, lames=0, rim_clearance=.006):
	"""The Foreman's shoulder plate (F1362): a thick hammered iron bowl over the shoulder, hollow underneath (the player
	looks up at him), an iron rim, rivets, a blunt spike on top. It rides half with the chest, half with the upper arm."""
	A = _n(_v((sx * 0.62, 0.0, 0.78)))
	e1 = _v((0.0, 1.0, 0.0))
	e2 = np.cross(A, e1)
	c = sh + A * 0.012 * BT
	ra, rb = 0.074 * BT, 0.066 * BT  # front-back, across
	PROF = ((-0.012, 1.02), (0.012, 1.0), (0.04, 0.92), (0.068, 0.76), (0.09, 0.52), (0.103, 0.24))
	NI = 20
	Pts, Out = [], []
	rng = random.Random(77 + sx)
	for h_, k_ in PROF:
		row, orow = [], []
		for i in range(NI):
			a = 2 * math.pi * i / NI
			wob = 1 + 0.025 * math.sin(3 * a + sx) + rng.uniform(-0.012, 0.012)
			p = c + A * h_ * BT * 0.55 + (e1 * ra * math.cos(a) + e2 * rb * math.sin(a)) * k_ * wob
			row.append(p)
			orow.append(_n(p - (c - A * 0.03)))
		Pts.append(row)
		Out.append(orow)
	w = {"chest": 0.5, "upperarm." + side: 0.5}
	wf = lambda p: w
	add(sheet("shoulderplate", Pts, Out, 0.009, plate, closed=True), wf)
	top = c + A * PROF[-1][0] * BT * 0.55
	if spike:
		add(G.lathe("platespike", [(-0.016, 0.042), (0.004, 0.046), (0.014, 0.032), (0.042, 0.016), (0.07, MIN_T)], top, tuple(A), [iron], n=8, ex=2.0, up=(0, 1, 0), tile=0.2, jit=0.001, seed=5 + sx), wf)
	rim = [Pts[0][i] * 0.5 + Pts[1][i] * 0.5 + Out[0][i] * rim_clearance for i in range(NI)]
	add(path_tube("platerim", rim, [(0.0075, 0.012)] * NI, tuple(A), iron, n=6, ex=2.6, jit=0.0006, seed=9, tile=0.2, closed=True), wf)
	for i in range(1, NI, 4):
		q = Pts[2][i] + Out[2][i] * 0.011
		add(dome("platerivet", q, tuple(Out[2][i]), [(-0.004, 0.0085), (0.002, 0.008), (0.006, 0.005), (0.0075, MIN_T)], worn, n=8), wf)
	# (the Vault Captain's, F1362) lames: curved strips hanging down the outside of the arm under the bowl, each one a
	# little lower and 1 cm further out than the last, so they overlap like roof tiles and never touch flat
	base = c + A * PROF[0][0] * BT * 0.55
	for k in range(1, lames + 1):
		Pl, Ol = [], []
		for q in (0.0, 1.0):
			row, orow = [], []
			for i in range(13):
				a = -math.pi / 2 + math.radians(-92 + 184 * i / 12)
				kk = 1.02 + (0.019 * k + 0.012 * q) / ra
				ring = (e1 * ra * math.cos(a) + e2 * rb * math.sin(a))
				p = base + ring * kk - _v((0, 0, 0.026 * k + 0.036 * q))
				row.append(p)
				orow.append(_n(ring))
			Pl.append(row)
			Ol.append(orow)
		add(sheet("shoulderplate_lame", Pl, Ol, 0.007, plate), wf)
		if k == 1:  # two inner straps the lames hang from (like real armour's leathers): from inside the bowl's
			# edge down behind every lame, following the tiles' slope so each lame's top edge rests on them
			for i in (3, 9):
				a = -math.pi / 2 + math.radians(-92 + 184 * i / 12)
				ring = (e1 * ra * math.cos(a) + e2 * rb * math.sin(a))
				sp = []
				for d in np.linspace(-0.012, 0.026 * lames + 0.03, 6):
					off = 0.019 * max(d, 0.0) / 0.026 * (1.0 if d < 0.026 * lames else 0.0) + (0.019 * lames + 0.012 * (d - 0.026 * lames) / 0.036 if d >= 0.026 * lames else 0.0)
					sp.append(base + ring * (1.02 + (off - 0.005) / ra) - _v((0, 0, d)))
				add(path_tube("lame_strap", sp, [(0.012, 0.0045)] * len(sp), tuple(_n(ring)), plate, n=6, ex=3.0, jit=0.0004, seed=11 + i, tile=0.2), wf)
		for i in (3, 6, 9):
			add(dome("platerivet", Pl[0][i] * 0.6 + Pl[1][i] * 0.4 + Ol[0][i] * 0.008, tuple(Ol[0][i]), [(-0.003, 0.007), (0.002, 0.0065), (0.005, 0.004), (0.006, MIN_T)], worn, n=8), wf)


def captain_tassets(add, Pts, Out, z_top, z_bot, skirt_w, plate, rim, worn, front=1):
	"""The Vault Captain's hip plates (F1362): three brass strips over each front thigh, hanging from the belt over the
	skirt, each lower one 1 cm further out (like roof tiles), riveted at the top. They ride with the skirt."""
	NJ, NI = len(Pts), len(Pts[0])

	def at(t, i):  # the skirt's point (and its height) a fraction t down, column i
		f = t * (NJ - 1)
		j = min(int(f), NJ - 2)
		w = f - j
		return Pts[j][i] * (1 - w) + Pts[j + 1][i] * w
	for cols in (range(front, 8), range(NI - 7, NI - front + 1)):
		cols = list(cols)
		# how far out the skirt reaches there (the most of each column and its neighbours, over all the rows used)
		far = {}
		for i in cols:
			far[i] = max(math.hypot(at(t, i2 % NI)[0], at(t, i2 % NI)[1] - 0.01) for t in np.linspace(0.05, 0.75, 8) for i2 in (i - 1, i, i + 1))
		for k in range(3):
			Pl, Ol = [], []
			for q in np.linspace(0, 1, 3):
				t = 0.07 + 0.19 * k + 0.27 * q
				z = z_top + (z_bot - z_top) * t
				row, orow = [], []
				for i in cols:
					d = Out[0][i]
					p = _v((0, 0.01, z)) + d * (far[i] + 0.014 + 0.016 * k + 0.01 * q)
					row.append(p)
					orow.append(d)
				Pl.append(row)
				Ol.append(orow)
			add(sheet("plate_tasset", Pl, Ol, 0.006, plate), skirt_w)
			add(path_tube("plate_tassetrim", [Pl[-1][j] + Ol[-1][j] * 0.003 for j in range(len(cols))], [(0.0045, 0.006)] * len(cols), (0, 0, 1), rim, n=6, ex=2.4, tile=0.3), skirt_w)
			for j in (1, len(cols) - 2):
				add(dome("plate_rivet", Pl[0][j] * 0.7 + Pl[1][j] * 0.3 + Ol[0][j] * 0.007, tuple(Ol[0][j]), [(-0.003, 0.006), (0.002, 0.0056), (0.0045, 0.0034), (0.0055, MIN_T)], worn, n=8), skirt_w)


def captain_cuirass(add, arm, ch, sp, parts, z_top, plate, bright, rim, worn, WX, WF, works=None):
	"""The Vault Captain's breastplate (F1362): one hammered brass plate over the front of his ribs, from under the
	collarbones down over the belt, narrow at the top (clear of the arms), wrapping round to his sides lower down,
	a ridge down the middle, the bottom flaring out, rolled rims, rivets, dents. Returns its front (lowest y)."""
	body = [o for o, _ in parts if not o.name.startswith(("humerus", "forearm", "carpals", "finger", "thumb", "metacarpal", "wrap", "claw", "bracer", "shoulderplate", "plate", "knee", "tibia", "fibula", "femur"))]
	bvh = bvh_of(body)
	zt, zb = ch.P(0, 0.17, 0)[2], z_top - 0.012
	cy = ch.h[1]
	NJ, NI = 11, 21
	R = []
	for j in range(NJ):
		q = j / (NJ - 1)
		z = zt + (zb - zt) * q
		thr = math.radians(62 + 40 * smooth(q * 2.2))
		c = _v((0, cy, z))
		row = []
		for i in range(NI):
			th = -thr + 2 * thr * i / (NI - 1)
			d = _v((math.sin(th), -math.cos(th), 0))
			p = c + d * _v((0.16 * WX * (1 - 0.12 * q), 0.125 * WF * (1 - 0.1 * q), 0))
			p = push_out(p, c, bvh, 0.022)
			row.append((th, float(np.linalg.norm((p - c)[:2]))))
		R.append(row)
	# smooth it: each point as far out as its neighbours reach, then softened (no dips between the ribs)
	r = np.array([[x for _, x in row] for row in R])
	pad = np.pad(r, 1, mode="edge")
	big = np.max([pad[1 + dj:1 + dj + NJ, 1 + di:1 + di + NI] for dj in (-1, 0, 1) for di in (-1, 0, 1)], axis=0)
	sm = big.copy()
	sm[1:-1, 1:-1] = (big[1:-1, 1:-1] * 4 + big[:-2, 1:-1] + big[2:, 1:-1] + big[1:-1, :-2] + big[1:-1, 2:]) / 8
	sm = np.maximum(sm, r)
	rng = random.Random(1362)
	dents = [(rng.uniform(-0.8, 0.8), rng.uniform(0.2, 0.85)) for _ in range(5)]
	Pts, Out = [], []
	for j in range(NJ):
		q = j / (NJ - 1)
		z = zt + (zb - zt) * q
		row, orow = [], []
		for i in range(NI):
			th = R[j][i][0]
			d = _v((math.sin(th), -math.cos(th), 0))
			rr = sm[j][i] * (1 + 0.05 * math.exp(-(th / 0.28) ** 2) * math.sin(math.pi * min(1.0, q * 1.25))) + 0.014 * max(0.0, (q - 0.75) / 0.25) ** 1.5
			for dth, dq in dents:  # (never deeper than 8 mm: it sits 2.2 cm off the bones)
				rr -= 0.008 * math.exp(-((th - dth) / 0.18) ** 2 - ((q - dq) / 0.1) ** 2)
			row.append(_v((0, cy, z)) + d * rr)
			orow.append(_n(d + _v((0, 0, 0.35 if j == 0 else 0.0))))
		Pts.append(row)
		Out.append(orow)
	zc = ch.h[2]
	zs_ = sp.h[2]
	w = lambda p: {"chest": smooth((p[2] - zs_) / max(zc - zs_, 0.01)), "spine": 1 - smooth((p[2] - zs_) / max(zc - zs_, 0.01))}
	add(sheet("cuirass", Pts, Out, 0.009, plate), w)
	if works:
		works_regalia.gorget(add, Pts, Out, works, w, rim, worn)
	# the ridge down the middle, the rolled rims round its edges, rivets down both sides and along the bottom
	mid = NI // 2
	add(path_tube("cuirass_ridge", [Pts[j][mid] + Out[j][mid] * 0.009 for j in range(1, NJ - 1)], [(0.006, 0.0045)] * (NJ - 2), (0, -1, 0), bright, n=6, ex=2.4, tile=0.3), w)
	edge = [Pts[0][i] for i in range(NI)]
	add(path_tube("cuirass_rim", [p + Out[0][i] * 0.005 + _v((0, 0, 0.002)) for i, p in enumerate(edge)], [(0.008, 0.008)] * NI, (0, 0, 1), rim, n=7, ex=2.2, jit=0.0006, seed=81, tile=0.3), w)
	edge = [Pts[-1][i] for i in range(NI)]
	add(path_tube("cuirass_rim", [p + Out[-1][i] * 0.005 - _v((0, 0, 0.002)) for i, p in enumerate(edge)], [(0.008, 0.008)] * NI, (0, 0, 1), rim, n=7, ex=2.2, jit=0.0006, seed=82, tile=0.3), w)
	for i in (0, NI - 1):
		add(path_tube("cuirass_rim", [Pts[j][i] + Out[j][i] * 0.005 for j in range(NJ)], [(0.007, 0.007)] * NJ, (0, 0, 1), rim, n=7, ex=2.2, jit=0.0006, seed=83 + i, tile=0.3), w)
		for j in range(2, NJ - 1, 2):
			k = 1 if i == 0 else NI - 2
			add(dome("cuirass_rivet", Pts[j][k] + Out[j][k] * 0.011, tuple(Out[j][k]), [(-0.003, 0.0065), (0.002, 0.006), (0.0048, 0.0036), (0.0058, MIN_T)], worn, n=8), w)
	for i in range(3, NI - 2, 3):
		add(dome("cuirass_rivet", Pts[-2][i] + Out[-2][i] * 0.011, tuple(Out[-2][i]), [(-0.003, 0.0065), (0.002, 0.006), (0.0048, 0.0036), (0.0058, MIN_T)], worn, n=8), w)
	return min(p[1] for row in Pts for p in row)


RAT_SKULL = (0.0, 0.154)  # where the Rat's skull middle sits from his head bone (forward, up): measured off the Lost Miner


def rat_foot(add, side, sx, ank, toe, z0, bone, ragm):
	"""The Tunnel Rat's bare foot (F1362): a heel bone, the ankle lump, four long foot bones fanning out to clawed
	toes, and dirty rag wound round the ankle and the instep with a loose end."""
	x0, ty = ank[0], toe[1]
	fo, to, lo = "foot." + side, "toes." + side, "lowerleg." + side
	mid = _v((x0, (ank[1] + ty) / 2, z0 + 0.05))
	# (first try: a long bone here stuck out behind like a spur)
	add(path_tube("heelbone", [ank + _v((0, 0.004, -0.03)), _v((x0, ank[1] + 0.026, z0 + 0.05)), _v((x0, ank[1] + 0.04, z0 + 0.03))],
		[(0.021, 0.022), (0.023, 0.026), (0.019, 0.023)], (0, 1, 0), bone, n=9, ex=2.4, jit=0.0015, seed=70 + sx, tile=0.3), fo)
	add(path_tube("tarsals", [ank + _v((0, 0.012, -0.012)), (ank + mid) / 2 + _v((0, 0, -0.008)), mid + _v((0, -0.005, 0))],
		[(0.03, 0.026), (0.036, 0.026), (0.04, 0.02)], (0, 0, 1), bone, n=10, ex=2.4, jit=0.002, seed=72 + sx, tile=0.3), fo)
	for k, fx in enumerate((-1.5, -0.5, 0.5, 1.5)):
		dx = fx * 0.021
		a = mid + _v((dx * 0.75, 0.0, -0.006))
		b = _v((x0 + dx * 1.3, ty - 0.005, z0 + 0.02))
		add(long_bone("metatarsal", a, b, 0.0058 * BT, bone, knob=(1.5, 1.7), up=(0, 0, 1), n=7, seed=74 + k + sx), fo)
		c = b + _v((dx * 0.14, -0.036 - 0.007 * (1.5 - abs(fx)), -0.004))
		add(long_bone("toebone", b, c, 0.0052 * BT, bone, knob=(1.6, 1.4), up=(0, 0, 1), n=7, seed=80 + k + sx), to)
		d = c + _v((dx * 0.06, -0.032, -0.007))
		add(path_tube("toeclaw", [c, (c + d) / 2 + _v((0, 0, 0.005)), d], [(0.0062, 0.0066), (0.0046, 0.005), (MIN_T * 1.5, MIN_T * 1.5)],
			(0, 0, 1), bone, n=6, tile=0.2), to)
	# rag wound round the ankle, 2.6 turns
	N = 32
	P, R = [], []
	cen = _v((x0 + sx * 0.01, ank[1] + 0.004, 0))
	for k in range(N):
		s_ = k / (N - 1)
		a_ = s_ * 2 * math.pi * 2.6 + 1.3 * sx
		wob = 1 + 0.06 * math.sin(a_ * 2.3 + sx)
		P.append(cen + _v((math.cos(a_) * 0.057 * wob, math.sin(a_) * 0.053 * wob, ank[2] - 0.03 + 0.105 * s_)))
		e = min(1.0, 0.4 + 0.3 * k, 0.4 + 0.3 * (N - 1 - k))
		R.append((0.0042 * e, 0.018 * e))
	add(path_tube("footwrap", P, R, (0, 0, 1), ragm, n=6, ex=3.4, jit=0.0008, seed=90 + sx, tile=0.3), lo)
	e_ = P[-2]
	out = _n(_v((e_[0] - cen[0], e_[1] - cen[1], 0)))
	side_ = np.cross(_v((0, 0, 1)), out)
	add(path_tube("ragtail", [e_, e_ + out * 0.014 + _v((0, 0, -0.022)), e_ + out * 0.02 + _v((0, 0, -0.05)), e_ + out * 0.017 + _v((0, 0, -0.068))],
		[(0.0036, 0.015), (0.0032, 0.014), (0.0028, 0.011), (0.002, 0.005)], tuple(side_), ragm, n=6, ex=3.4, tile=0.3), lo)
	# and round the instep, 1.8 turns
	N = 24
	P, R = [], []
	c0, c1 = ank + _v((0, 0.0, -0.035)), mid + _v((0, -0.012, 0.0))
	for k in range(N):
		s_ = k / (N - 1)
		a_ = s_ * 2 * math.pi * 1.8 + 0.7
		c = c0 + (c1 - c0) * s_
		P.append(c + _v((math.cos(a_) * 0.05, 0, math.sin(a_) * (0.04 - 0.004 * s_))))
		e = min(1.0, 0.4 + 0.3 * k, 0.4 + 0.3 * (N - 1 - k))
		R.append((0.0042 * e, 0.019 * e))
	add(path_tube("footwrap", P, R, tuple(_n(c1 - c0)), ragm, n=6, ex=3.4, jit=0.0008, seed=94 + sx, tile=0.3), fo)


def rat_belt(add, belt, Pts, Out, NI, twine, ragm):
	"""The Tunnel Rat's belt (F1362): old rope wound twice round the rag skirt, knotted in front with two frayed ends
	hanging, and a little cloth sack tied on at his left."""
	for dz, g, seed in ((0.006, 0.003, 1), (-0.009, 0.006, 2)):
		P = [belt[i] + Out[0][i] * (g + 0.002 * math.sin(i * 1.7 + seed)) + _v((0, 0, dz + 0.004 * math.sin(i * 0.9 + 2 * seed))) for i in range(NI)]
		add(path_tube("rope", P, [(0.0078, 0.0078)] * NI, (0, 0, 1), twine, n=7, ex=2.0, jit=0.0006, seed=40 + seed, closed=True, tile=0.25), "hips")
	kc = belt[0] + Out[0][0] * 0.012
	add(dome("ropeknot", kc - Out[0][0] * 0.01, tuple(Out[0][0]), [(0.0, 0.013), (0.008, 0.019), (0.018, 0.017), (0.025, 0.009), (0.027, MIN_T)], twine, n=9), "hips")
	for col, ln, seed in ((1, 3, 5), (NI - 1, 4, 6)):
		P = [kc + Out[0][0] * 0.012]
		for j in range(1, ln + 1):
			P.append(Pts[j][col] + Out[j][col] * (0.026 + 0.004 * j))
		R = [(0.0068, 0.0068)] * (len(P) - 1) + [(0.0095, 0.0095)]  # (the end frayed fat)
		add(path_tube("rope_end", P, R, tuple(Out[0][0]), twine, n=7, ex=2.0, jit=0.0008, seed=44 + seed, tile=0.25), "hips")
	pi_ = int(NI * 0.88)
	po = Out[0][pi_]
	top = belt[pi_] + po * 0.05 + _v((0, 0, 0.012))
	add(path_tube("sack_tie", [belt[pi_] + po * 0.004, top + _v((0, 0, -0.004))], [(0.0055, 0.0055)] * 2, (0, 0, 1), twine, n=6, tile=0.25), "hips")
	add(G.lathe("sack", [(-0.008, 0.016), (0.0, 0.009), (0.008, 0.011), (0.022, 0.03), (0.05, 0.04), (0.076, 0.035), (0.09, 0.02), (0.094, MIN_T)],
		top, (0, 0, -1), [ragm], n=10, ex=2.3, up=tuple(po), tile=0.3, jit=0.0022, seed=47), "hips")


def cap(skull, wool, band, wax, worn, dark):
	"""The Tunnel Rat's cap (F1362): old wool pulled down to the brow, 1.5 cm off the skull, its top slumped over the
	back of his head, a darker turned-up cuff, moth holes, two crude seams, and a burnt-down candle stub in an iron
	cup on the front (how the poorest miners lit their way)."""
	parts = []
	H, C = skull.H, skull.C
	t0 = 0.14  # (first try 0.33: perched on top like a party hat)
	GAP = 0.024  # (round 2, owner: "his hat needs to be a lot bigger, I can still see the back of his head": was 0.016)
	TT = 0.8  # the wool leaves the skull here and slumps over backwards
	BACK = 0.9  # (0.4 still showed the back of his skull) the rim hangs this far (in skull heights) below the skull's middle at the back: the back of his head is covered

	def drop(y, t):  # how far a point at depth y sinks: nothing at the brow, all of it at the back, fading out up the dome
		b = max(0.0, min(1.0, (y - C[1] + 0.6 * skull.ry) / (1.6 * skull.ry)))
		f = max(0.0, min(1.0, 1.0 - (t - t0) / (0.62 - t0)))
		return (t0 + BACK) * H * b * b * (3 - 2 * b) * f * f * (3 - 2 * f)

	def rad(t, out=0.0):
		m = skull.m(0.0, max(t, 0.0)) if t > 0 else 1.0
		return skull.rx * m + GAP + out, skull.ry * m + GAP + 0.004 + out
	def sink(q, t):  # drop a point, then push it out so it still clears the skull, which is wider lower down
		# (round 2, first try: only dropped: his skull poked through the cap's back in two pale ovals)
		d = drop(q[1], t)
		if d <= 0.0:
			return q
		q = np.array(q, dtype=float)
		q[2] -= d
		rx2, ry2 = rad((q[2] - C[2]) / H)
		dx, dy = q[0] - C[0], q[1] - C[1] + 0.004
		e = math.hypot(dx / rx2, dy / ry2)
		need = 1.0 + 0.14 * min(1.0, d / (0.06 * H))  # (second try, need 1.0: the skull's corners still showed: it is squarer than an egg)
		if 1e-6 < e < need:
			q[0], q[1] = C[0] + dx * need / e, C[1] - 0.004 + dy * need / e
		return q
	P, R = [], []
	for t in np.linspace(t0 - 0.005, TT, 10):
		rx, ry = rad(t)
		P.append(C + _v((0, -0.004 + 0.012 * max(0.0, t - 0.6), t * H + 0.012 * t)))
		R.append((ry, rx))  # (up = his left here, so the path may bend over backwards)
	rx, ry = rad(TT)
	# (first try: the dome closed to a point, then the tail grew out of it: a little hook)
	# (round 2: a fatter, longer bag that hangs down behind his head)
	for dy, dz, k in ((0.018, 0.045, 0.93), (0.058, 0.08, 0.84), (0.108, 0.088, 0.72), (0.156, 0.06, 0.6), (0.19, 0.008, 0.47), (0.208, -0.05, 0.33), (0.214, -0.1, 0.17)):
		P.append(C + _v((0, dy, TT * H + dz)))
		R.append((ry * k, rx * k))
	rings, s = G.sweep(P, R, (1, 0, 0), n=28, ex=2.1, jit=0.0026, seed=1363)
	for i, t in enumerate(np.linspace(t0 - 0.005, TT, 10)):
		for k in range(len(rings[i])):
			rings[i][k] = sink(np.array(rings[i][k], dtype=float), t)
	o = tube("cap_dome", rings, wool, [v / 0.4 for v in s], 2 * math.pi * 0.14 / 0.4)
	for ha, ht, hr_, seed in ((math.radians(70), 0.62, 0.014, 411), (math.radians(-48), 0.72, 0.012, 413)):  # (round 2: no hole at the back, smaller ones: the owner still saw his skull)
		tgt = C + _v((math.sin(ha) * skull.rx * 1.2, -math.cos(ha) * skull.ry * 1.2, ht * H))
		_, _, lens_ = tear_hole(o, tgt, hr_, seed, dark, depth=0.006)
		bpy.data.objects.remove(lens_, do_unlink=True)  # (the skull shows through)
	parts.append(o)

	def pt(a, t, out=0.0):
		rx, ry = rad(t, out)
		q = C + _v((math.sin(a) * rx, -math.cos(a) * ry - 0.004 + 0.012 * max(0.0, t - 0.6), t * H + 0.012 * t))
		return sink(q, t)
	# the cuff: turned up, thick, uneven, sagging at his left ear
	NB = 36
	ring = []
	for i in range(NB):
		a = 2 * math.pi * i / NB
		sag = -0.012 * math.exp(-((a - 1.6) / 0.5) ** 2) + 0.004 * math.sin(3 * a + 0.5)
		ring.append(pt(a, t0 + 0.02, 0.003) + _v((0, 0, sag)))
	parts.append(path_tube("cap_cuff", ring, [(0.0075, 0.03 + 0.004 * math.sin(i * 1.3)) for i in range(NB)], (0, 0, 1), band, n=8, ex=3.2, jit=0.0012, seed=320, tile=0.3, closed=True))
	for a in (math.radians(140), math.radians(250)):  # two crude seams up the back
		ts_ = np.linspace(t0 + 0.042 / H + 0.02, TT - 0.02, 8)
		parts.append(path_tube("cap_seam", [pt(a + 0.05 * math.sin(7 * t), t, 0.001) for t in ts_], [(0.0045, 0.0035)] * len(ts_), (0, 0, 1), band,
			n=6, ex=2.4, jit=0.0006, seed=330, tile=0.3))
	# the candle stub: an iron plate up from the cuff, a cup, the wax burnt down and run over, a black wick
	KS = 1.7
	pc = pt(0.0, t0 + 0.02 + 0.03 / H, 0.006)
	A = _n(_v((0.06, -0.2, 1.0)))
	cup = pc + _v((0, -0.022 * KS, 0.004))
	parts.append(path_tube("candle_plate", [pc + _v((0, 0.01, -0.03)), pc + _v((0, 0.003, 0.0)), cup + _v((0, 0.004, 0.0))],
		[(0.016, 0.0045), (0.017, 0.0045), (0.014, 0.0045)], (0, -1, 0), worn, n=6, ex=3.5, tile=0.2))
	parts.append(G.lathe("candle_cup", [(-0.006 * KS, 0.008 * KS), (0.0, 0.017 * KS), (0.012 * KS, 0.021 * KS), (0.016 * KS, 0.022 * KS), (0.017 * KS, 0.016 * KS)],
		cup, tuple(A), [worn], n=10, up=(1, 0, 0), tile=0.2, jit=0.0009, seed=7))
	parts.append(G.lathe("candle", [(0.004 * KS, 0.0145 * KS), (0.02 * KS, 0.0135 * KS), (0.04 * KS, 0.013 * KS), (0.049 * KS, 0.0115 * KS), (0.052 * KS, 0.006 * KS), (0.053 * KS, MIN_T)],
		cup, tuple(A), [wax], n=10, up=(1, 0, 0), tile=0.2, jit=0.0012, seed=8))
	parts.append(path_tube("wick", [cup + A * 0.05 * KS, cup + A * 0.058 * KS + _v((0.003, 0, 0)), cup + A * 0.066 * KS + _v((0.008, 0, 0))],
		[(0.003, 0.003), (0.0027, 0.0027), (0.0018, 0.0018)], (0, -1, 0), dark, n=5, tile=0.1))
	e1 = _n(np.cross(A, _v((0, 1, 0))))
	e2 = np.cross(A, e1)
	for a, ln in ((0.4, 0.04), (2.3, 0.028), (4.4, 0.047), (5.5, 0.02)):  # wax run down the side, a blob at each end
		d = math.cos(a) * e1 + math.sin(a) * e2
		top = cup + A * 0.05 * KS + d * 0.011 * KS
		parts.append(path_tube("wax_drip", [top, top - A * ln * 0.5 * KS + d * 0.005, top - A * ln * KS + d * 0.006],
			[(0.0058, 0.0058), (0.0055, 0.0055), (0.0085, 0.0085)], tuple(d), wax, n=6, tile=0.1))
	bpy.ops.object.select_all(action="DESELECT")
	for q in parts:
		q.select_set(True)
	bpy.context.view_layer.objects.active = parts[0]
	bpy.ops.object.join()
	o = bpy.context.object
	o.name = "helmet"
	return o


def braid(b, cfg, xs=(0.0,), ring=None):
	"""(Round 2, like the concept) a thick braid down the front of the beard's middle, tied off with a leather band and
	a tuft below. Lobes lean left and right in turn, each overlapping the next; all joined into the beard."""
	mat = b.data.materials[0]
	vs = [b.matrix_world @ v.co for v in b.data.vertices]
	zt, zb = max(v.z for v in vs), min(v.z for v in vs)
	L = zt - zb

	X0 = [0.0]

	def front_at(z):  # the beard's front (lowest y) near the middle at height z
		ys = [v.y for v in vs if abs(v.x - X0[0]) < 0.03 and abs(v.z - z) < 0.02]
		return min(ys) if ys else None
	# (round 4, owner: "redo the braid, it's a thin zigzag"): fat teardrop lumps leaning 35 degrees left and right in
	# turn, each overlapping the next like a real three-strand plait, standing out in front of the beard
	parts = []
	for bi, x0 in enumerate(xs):  # (the Foreman: a braid in the middle and a shorter one each side)
		X0[0] = x0
		z0, z1 = zt - L * 0.34, (zb - 0.04) if bi == 0 else zb + L * 0.3
		n = max(4, int((z0 - z1) / 0.028))
		yprev = front_at(z0)
		for k in range(n):
			zc = z0 - (z0 - z1) * (k + 0.5) / n
			fy = front_at(zc)
			y = (fy if fy is not None else yprev) - 0.006
			yprev = y + 0.006
			sc = 1 - 0.3 * k / n
			sd = 1 if k % 2 else -1
			dr = _v((-sd * math.sin(math.radians(35)), 0, -math.cos(math.radians(35))))
			cen = _v((x0 + sd * 0.009 * sc, y, zc))
			ln = 0.05 * sc
			P = [cen + dr * ln * (f - 0.5) + _v((0, 0.003 * (abs(f - 0.5) * 2) ** 2, 0)) for f in (0.0, 0.18, 0.45, 0.75, 1.0)]
			R = [(r * sc, r * 0.78 * sc) for r in (0.006, 0.014, 0.0175, 0.012, 0.004)]
			parts.append(path_tube("braid", P, R, (0, -1, 0), mat, n=9, ex=2.1, jit=0.001, seed=200 + k + 40 * bi))
		# the tie and the tuft
		zt_ = z1 + 0.004
		y = yprev + 0.006
		parts.append(G.lathe("braid_tie", [(-0.013, 0.017), (-0.01, 0.021 + 0.003 * bool(ring)), (0.01, 0.021 + 0.003 * bool(ring)), (0.013, 0.017)], _v((x0, y + 0.004, zt_)), (0, 0, 1),
			[ring or K.paint_mat("strap_leather")], n=10, up=(0, -1, 0)))
		if ring:  # a second brass ring binding the braid halfway down
			zr = z0 - (z0 - z1) * (0.42 if bi == 0 else 0.5)
			fy = front_at(zr)
			parts.append(G.lathe("braid_ring", [(-0.011, 0.02), (-0.008, 0.026), (0.008, 0.026), (0.011, 0.02)], _v((x0, (fy if fy is not None else y) + 0.002, zr)), (0, 0, 1),
				[ring], n=10, up=(0, -1, 0)))
		for i, dx in enumerate((-0.012, 0.0, 0.012)):
			P = [_v((x0 + dx * 0.6, y + 0.004, zt_ - 0.006)), _v((x0 + dx * 1.2, y + 0.0, zt_ - 0.03)), _v((x0 + dx * 1.7, y - 0.004 * (i == 1), zt_ - 0.05 - 0.008 * (i == 1)))]
			parts.append(path_tube("tuft", P, [(0.011, 0.008), (0.009, 0.0065), (MIN_T, MIN_T)], (0, -1, 0), mat, n=6, ex=2.2, seed=220 + i + 10 * bi))
	bpy.ops.object.select_all(action="DESELECT")
	for o in parts + [b]:
		o.select_set(True)
	bpy.context.view_layer.objects.active = b
	bpy.ops.object.join()


def knight_helm(parts, skull, dome_pt, cp, cr_, t0, rx0, ry0, bz, knight, brass, worn):
	"""The Vault Captain's helmet extras (F1362, owner: "bigger, scarier helmet: tall crest, nose guard, cheek guards"):
	a red horsehair plume riding the crest and falling down his back, a nose guard from the band down over the nose
	hole, and a cheek guard each side hanging from the brim, all clear of the eyes and the moustache."""
	H, C = skull.H, skull.C
	plate, bright = knight["plate"], knight["bright"]
	# the plume: over the crest's top edge (1 cm clear), then on down the back past the neck plate
	up_ = [_n(cp[min(i + 1, len(cp) - 1)] - cp[max(i - 1, 0)]) for i in range(len(cp))]
	PL = []
	for i in range(1, len(cp)):
		out = _n(cp[i] - (C + _v((0, -0.004, 0.2 * H))))
		PL.append(cp[i] + out * (cr_[i][0] + 0.024))
	back = PL[-1]
	for k in range(1, 5):
		PL.append(back + _v((0, 0.022 * k, -0.045 * k - 0.004 * k * k)))
	RP = [(0.016 + 0.012 * min(1.0, i / 3), 0.016) for i in range(len(PL))]
	RP[-1] = (0.008, 0.008)
	parts.append(path_tube("helm_plume", PL, RP, (1, 0, 0), knight["plume"], n=8, ex=2.0, jit=0.003, seed=345, tile=0.3))
	# the nose guard: a brass bar from the band, over the brim's front, down the face to just over the nose hole
	NP = [dome_pt(0.0, bz + 0.02, 0.016), C + _v((0, -(ry0 * 1.11) - 0.012, t0 * H - 0.004))]
	for t, h in ((0.12, 0.034), (-0.15, 0.03), (-0.45, 0.026), (-0.68, 0.022)):
		NP.append(skull.out(0.0, t, h))
	parts.append(path_tube("helm_nasal", NP, [(0.016, 0.007), (0.017, 0.007), (0.017, 0.007), (0.015, 0.007), (0.016, 0.007), (0.019, 0.006)],
		(0, 1, 0), plate, n=8, ex=2.6, jit=0.0008, seed=346, tile=0.3))
	parts.append(dome("helm_rivet", NP[0] + _v((0, -0.008, 0)), (0, -1, 0), [(-0.003, 0.007), (0.002, 0.0066), (0.005, 0.004), (0.006, MIN_T)], worn, n=8))
	# the cheek guards: a curved plate each side, from inside the brim down to the jaw line, kept 1 cm+ outside the
	# neck plate where they pass it
	for sx in (-1, 1):
		Pc, Oc = [], []
		for j in range(6):
			q = j / 5
			t = (t0 - 0.06) + (-0.7 - (t0 - 0.06)) * q
			row, orow = [], []
			for i in range(7):
				a = sx * math.radians(62 + 30 * i / 6 - 6 * q)
				p = skull.out(a, t, 0.046 + 0.03 * q ** 1.3)
				row.append(p)
				orow.append(_n(_v((math.sin(a), -math.cos(a), -0.15 * q))))
			Pc.append(row)
			Oc.append(orow)
		if sx < 0:  # (the sheet's faces: keep them turned out on both sides)
			Pc, Oc = [r[::-1] for r in Pc], [r[::-1] for r in Oc]
		parts.append(sheet("helm_cheek", Pc, Oc, 0.007, plate))
		parts.append(path_tube("helm_cheekrim", [Pc[j][0 if sx > 0 else -1] + Oc[j][0 if sx > 0 else -1] * 0.004 for j in range(6)], [(0.006, 0.006)] * 6, (0, 0, 1), brass, n=6, tile=0.3))
		for j, i in ((2, 3), (4, 3)):
			parts.append(dome("helm_rivet", Pc[j][i] + Oc[j][i] * 0.009, tuple(Oc[j][i]), [(-0.003, 0.006), (0.002, 0.0058), (0.005, 0.0035), (0.006, MIN_T)], worn, n=8))


def helmet(skull, cfg, rust, brass, iron, worn, boss=False, horn=None, knight=None):
	"""A rusty miner's helmet: a dome 1.6 cm off the skull all round, a wide brim at the brow, an iron band with rivets,
	and a lamp on the front (a brass housing, dead cracked glass on the Lost Miner)."""
	parts = []
	H, C = skull.H, skull.C
	# F1362, the Foreman's (boss): the same hammered dome in dark iron, less battered, a narrow brim, a neck plate that
	# covers the back of his head, an iron crest over the crown, a horn each side, a brass badge where the lamp was
	# F1362, the Vault Captain's (knight = its paints): the Foreman's helmet in green-stained brass, a tall brass crest
	# with a red plume, a nose guard and cheek guards, the neck plate; no horns, no badge
	dome_mat = knight["plate"] if knight else iron if boss else rust
	t0 = 0.3  # (round 2: down on the brow; round 4b: up again, the brim hid the eyes)
	ts = np.linspace(t0 - 0.005, 0.985, 12)
	P, R = [], []
	for t in ts:
		m = skull.m(0.0, max(t, 0.0)) if t > 0 else 1.0
		gap = 0.017 + 0.004 * t
		P.append(C + _v((0, -0.004, t * H + 0.01 * t)))
		R.append((skull.rx * m + gap, skull.ry * m + gap + 0.004))
	P.append(C + _v((0, -0.004, H * 1.0 + 0.031)))
	R.append((0.03, 0.033))
	rings, s = G.sweep(P, R, (0, 1, 0), n=28, ex=2.15, jit=0.0018, seed=1362)
	o = tube("helm_dome", rings, dome_mat, [v / 0.4 for v in s], 2 * math.pi * 0.14 / 0.4)
	# (round 4, owner: "the helmet needs a lot of work") knocks and dents, between the seams
	# (round 5, owner: "the helmet much more damaged") deeper, and three more (each <= 1 cm: the skull is 1.7 cm under)
	for da, dt, dd in ((math.radians(122), 0.55, 0.01), (math.radians(-58), 0.42, 0.009), (math.radians(198), 0.7, 0.008),
			(math.radians(180), 0.45, 0.01), (math.radians(60), 0.47, 0.009), (math.radians(240), 0.8, 0.008)):
		dc = C + _v((math.sin(da) * skull.rx, -math.cos(da) * skull.ry, dt * H))
		for v in o.data.vertices:
			q = _v(v.co) - dc
			dist = float(np.linalg.norm(q))
			if dist < 0.06:
				rr = _v(v.co) - C
				rr[2] = 0
				v.co = Vector(tuple(map(float, _v(v.co) - _n(rr) * dd * math.exp(-(dist / 0.024) ** 2))))
	# (round 5) rusted right through in two places (the skull shows through; no dark lens: it would sit on the skull)
	for ha, ht, hr_, seed in (() if boss else ((math.radians(62), 0.66, 0.022, 401), (math.radians(238), 0.5, 0.022, 402), (math.radians(-62), 0.68, 0.019, 403))):
		tgt = C + _v((math.sin(ha) * skull.rx * 1.2, -math.cos(ha) * skull.ry * 1.2, ht * H))
		_, _, lens_ = tear_hole(o, tgt, hr_, seed, worn, depth=0.006)
		bpy.data.objects.remove(lens_, do_unlink=True)  # (its lens floated inside the dome: model check FLOAT)
	parts.append(o)
	# six hammered panels: raised seams from the brim to the crown, riveted along their length
	def dome_pt(a, t, out=0.0):
		m = skull.m(0.0, max(t, 0.0)) if t > 0 else 1.0
		gap = 0.017 + 0.004 * t + out
		return C + _v((math.sin(a) * (skull.rx * m + gap), -math.cos(a) * (skull.ry * m + gap + 0.004) - 0.004, t * H + 0.01 * t))
	for k in range(6):
		a = math.radians(30 + 60 * k)
		ts_ = np.linspace(t0 + 0.062 / H, 0.93, 9)  # (from just above the iron band: under it they shimmered)
		parts.append(path_tube("helm_seam", [dome_pt(a, t, 0.002) for t in ts_], [(0.0065, 0.0042)] * len(ts_), (0, 0, 1), dome_mat,
			n=6, ex=2.6, jit=0.0006, seed=300 + k, tile=0.4))
		for t in (0.42, 0.62, 0.8):
			if not boss and (k, t) in ((1, 0.62), (4, 0.42), (5, 0.8)):
				continue  # (round 5) rivets rusted away
			c = dome_pt(a, t, 0.006)
			parts.append(dome("helm_rivet", c, tuple(_n(c - C - _v((0, 0, t * H * 0.6)))), [(-0.003, 0.0055), (0.002, 0.0052), (0.0045, 0.003), (0.0055, MIN_T)], worn, n=8))
	m0 = skull.m(0.0, t0)
	rx0, ry0 = skull.rx * m0 + 0.017 + 0.004 * t0, skull.ry * m0 + 0.021 + 0.004 * t0
	# the brim: wide, thick, hammered uneven; bent down on his left (a fall?), turned up a little on his right; a rolled lip
	def wob(a):
		return 0.035 * math.sin(3 * a + 1.0) + 0.022 * math.sin(5 * a + 2.0)

	def bend(a):
		return -0.048 * math.exp(-((a - 1.75) / 0.55) ** 2) + 0.016 * math.exp(-((a - 4.55) / 0.5) ** 2)  # (round 5: bent twice as far)

	def bite(a):  # (round 5) a ragged chunk broken out of the brim at his front right
		return (math.exp(-((a - 5.62) / 0.3) ** 2) * (1 + 0.3 * math.sin(23 * a))
			+ 0.7 * math.exp(-((a - 2.5) / 0.18) ** 2) * (1 + 0.4 * math.sin(31 * a)))  # (and a smaller one at his back left)
	BR = ((0.008, 0.97), (0.004, 1.3), (-0.004, 1.4), (-0.014, 1.38), (-0.016, 0.97))
	if boss:  # a narrow, heavy brim, only a little out of true
		BR = ((0.008, 0.97), (0.004, 1.15), (-0.004, 1.2), (-0.014, 1.19), (-0.016, 0.97))
		if knight:  # (narrower still: a rim, so the cheek guards and nose guard hang right under it)
			BR = ((0.008, 0.97), (0.004, 1.08), (-0.004, 1.11), (-0.014, 1.1), (-0.016, 0.97))
		wob0, bend0, bite0 = wob, bend, bite
		wob = lambda a: 0.4 * wob0(a)
		bend = lambda a: 0.25 * bend0(a)
		bite = lambda a: 0.0
	NB = 40
	rings = []
	for dz, kx in BR:
		ring = []
		for i in range(NB):
			a = 2 * math.pi * i / NB
			e = (kx - 0.97) / 0.43
			k_ = kx + wob(a) * e - (kx - 0.97) * min(0.92, 0.95 * bite(a))
			droop = (-0.012 * abs(math.cos(a)) + bend(a)) * e
			ring.append(C + _v((math.sin(a) * rx0 * k_, -math.cos(a) * ry0 * k_ - 0.004, t0 * H + dz + droop)))
		rings.append(ring)
	parts.append(tube("helm_brim", rings, dome_mat, [0, 0.05, 0.1, 0.15, 0.2], 2 * math.pi * 0.17 / 0.4))
	lip = [(rings[2][i] + rings[3][i]) / 2 for i in range(NB)]
	parts.append(path_tube("helm_lip", lip, [(0.0085, 0.0085)] * NB, (0, 0, 1), dome_mat, n=7, ex=2.0, jit=0.0008, seed=310, tile=0.4, closed=True))
	# the iron band round the dome above the brim, with rivets
	bz = t0 + 0.036 / H  # (its bottom 1.2 cm over the brim top; t0 + 0.13 put them level: shimmer)
	m = skull.m(0.0, bz)
	bx, by = skull.rx * m + 0.017 + 0.004 * bz, skull.ry * m + 0.021 + 0.004 * bz
	rings = []
	for dz, g in ((-0.016, -0.009), (-0.014, 0.01), (0.014, 0.01), (0.016, -0.009)):  # (edges sunk into the dome: shimmer)
		rings.append([C + _v((math.sin(a) * (bx + g), -math.cos(a) * (by + g) - 0.004, bz * H + dz)) for a in np.linspace(0, 2 * math.pi, 28, endpoint=False)])
	parts.append(tube("helm_band", rings, brass if boss else iron, [0, 0.03, 0.06, 0.09], 2 * math.pi * 0.14 / 0.4, closed=False))
	for a in np.linspace(0, 2 * math.pi, 10, endpoint=False):
		if abs(math.cos(a)) > 0.95 and math.cos(a) > 0:
			continue  # (the lamp sits there)
		if not boss and (abs(a - 2 * math.pi * 3 / 10) < 0.01 or abs(a - 2 * math.pi * 7 / 10) < 0.01):
			continue  # (round 5) rusted away
		d = _v((math.sin(a) * by, -math.cos(a) * bx, 0))
		c = C + _v((math.sin(a) * (bx + 0.008), -math.cos(a) * (by + 0.008) - 0.004, bz * H))
		parts.append(dome("helm_rivet", c, _n(_v((math.sin(a) / bx, -math.cos(a) / by, 0))), [(-0.003, 0.006), (0.002, 0.0058), (0.005, 0.0035), (0.006, MIN_T)], worn, n=8))
	# the lamp: a bracket plate, a brass pot, its glass
	lz = C[2] + (bz + 0.05) * H + 0.035
	ly = C[1] - (skull.ry * skull.m(0, (lz - C[2]) / H) + 0.021)
	pc = _v((0, ly, lz))
	if boss:
		# the badge: an eight-sided brass plate with a raised middle, riveted to the band's front
		if not knight:
			parts.append(G.lathe("helm_badge", [(-0.008, 0.03), (0.004, 0.036), (0.009, 0.034), (0.012, 0.02), (0.018, 0.017), (0.021, MIN_T)],
			pc + _v((0, 0.006, -0.012)), (0, -1, 0), [brass], n=8, ex=2.0, up=(0, 0, 1), tile=0.2, jit=0.0006, seed=5))
		# the neck plate: from the brim down round the back of his head, flaring out so the skull never shows
		NJ_, NI_ = 6, 17
		Pn, On = [], []
		for j in range(NJ_):
			q = j / (NJ_ - 1)
			t = t0 - 0.03 - 1.15 * q  # (first try 0.62: the skull's back still showed under it)
			row, orow = [], []
			for i in range(NI_):
				a = math.radians(82 + 196 * i / (NI_ - 1))
				edge = 1 - abs(2 * i / (NI_ - 1) - 1) ** 6  # (the two ends hang a little shorter)
				p = dome_pt(a, t0 - 0.03, 0.006 + 0.04 * q ** 1.3) + _v((0, 0, (t - (t0 - 0.03)) * H * (0.8 + 0.2 * edge)))
				row.append(p)
				orow.append(_n(_v((math.sin(a), -math.cos(a), -0.25 * q))))
			Pn.append(row)
			On.append(orow)
		had = "tile" in dome_mat
		if not had:
			dome_mat["tile"] = 0.3  # (the forged iron has no picture size of its own; only for this sheet's flat wrap)
		parts.append(sheet("helm_neck", Pn, On, 0.008, dome_mat))
		if not had:
			del dome_mat["tile"]
		for j in (2, 4):  # two riveted bands across it
			parts.append(path_tube("helm_neckband", [Pn[j][i] + On[j][i] * 0.0085 for i in range(NI_)], [(0.004, 0.011)] * NI_, (0, 0, 1), brass if j == 4 else dome_mat,
				n=6, ex=3.0, tile=0.3))
		for i in range(1, NI_ - 1, 3):
			parts.append(dome("helm_rivet", Pn[4][i] + On[4][i] * 0.013, tuple(On[4][i]), [(-0.003, 0.006), (0.002, 0.0058), (0.005, 0.0035), (0.006, MIN_T)], worn, n=8))
		# the crest: a thick iron comb from the brow over the crown to the back, notched like a saw
		cp = [dome_pt(0.0, t, 0.006) for t in np.linspace(0.5, 0.93, 6)] + [C + _v((0, -0.004, H + 0.036))] + [dome_pt(math.pi, t, 0.006) for t in np.linspace(0.93, 0.42, 7)]
		cr_ = []
		for i in range(len(cp)):
			e = min(1.0, i / 1.5, (len(cp) - 1 - i) / 1.5)
			cr_.append(((0.016 + 0.014 * e + 0.006 * (i % 2)) , 0.0085) if not knight else (0.02 + 0.03 * e, 0.0095))
		parts.append(path_tube("helm_crest", cp, cr_, (1, 0, 0), knight["bright"] if knight else iron, n=8, ex=3.2, jit=0.0008, seed=340, tile=0.3))
		if cfg.get("works"):
			parts.extend(works_regalia.crown(cfg["works"], skull, dome_pt, cp, brass, dome_mat, worn))
		elif knight:
			knight_helm(parts, skull, dome_pt, cp, cr_, t0, rx0, ry0, bz, knight, brass, worn)
		# the horns: out of an iron collar on each side, sweeping out and up, ridged, the tips chipped off blunt
		for sx in (() if knight else (-1, 1)):
			base = dome_pt(sx * math.radians(90), 0.56, 0.0)
			o_, u_, f_ = _v((sx, 0, 0)), _v((0, 0, 1)), _v((0, -1, 0))
			hp_ = [base - o_ * 0.02, base + o_ * 0.03 + u_ * 0.002, base + o_ * 0.085 + u_ * 0.02 + f_ * 0.004, base + o_ * 0.128 + u_ * 0.06 + f_ * 0.012,
				base + o_ * 0.15 + u_ * 0.11 + f_ * 0.024, base + o_ * 0.152 + u_ * 0.155 + f_ * 0.038]
			hr_ = [(0.034, 0.036), (0.033, 0.035), (0.029, 0.031), (0.023, 0.025), (0.015, 0.016), (0.0055, 0.006)]
			parts.append(path_tube("helm_horn", hp_, hr_, (0, 1, 0), horn, n=10, ex=2.2, jit=0.0014, seed=350 + sx, tile=0.3))
			for k_, f2 in enumerate((0.32, 0.5, 0.68)):  # growth ridges
				i_ = 1 + k_
				cpt = hp_[i_] * 0.5 + hp_[i_ + 1] * 0.5
				rr = (hr_[i_][0] + hr_[i_ + 1][0]) / 2 + 0.0015
				parts.append(G.lathe("helm_hornridge", [(-0.006, rr - 0.004), (-0.003, rr + 0.002), (0.003, rr + 0.002), (0.006, rr - 0.004)], cpt, tuple(_n(hp_[i_ + 1] - hp_[i_])),
					[horn], n=10, up=(0, 1, 0), tile=0.2))
			parts.append(G.lathe("helm_horncollar", [(-0.012, 0.036), (-0.004, 0.045), (0.012, 0.046), (0.02, 0.037)], base + o_ * 0.004, tuple(o_), [brass], n=10, up=(0, 1, 0), tile=0.2, jit=0.0008, seed=360 + sx))
	else:
		parts.append(path_tube("lamp_plate", [pc + _v((0, 0.012, -0.04)), pc + _v((0, 0.004, -0.005)), pc + _v((0, 0.006, 0.025))],
			[(0.018, 0.004), (0.02, 0.004), (0.016, 0.004)], (0, -1, 0), iron, n=6, ex=3.5, tile=0.2))
		# (round 4: bigger, a fat brass ring round dark glass, an iron bracket arching over it)
		parts.append(G.lathe("lamp_pot", [(-0.012, 0.026), (0.0, 0.036), (0.024, 0.038), (0.032, 0.04)],
			pc, (0, -1, 0), [brass], n=14, up=(0, 0, 1), tile=0.2, jit=0.0008, seed=5))
		ring = [pc + _v((math.sin(f) * 0.043, -0.036, math.cos(f) * 0.043)) for f in np.linspace(0, 2 * math.pi, 18, endpoint=False)]
		parts.append(path_tube("lamp_ring", ring, [(0.0085, 0.009)] * len(ring), (0, -1, 0), brass, n=8, ex=2.2, jit=0.0008, seed=6, tile=0.2, closed=True))
		lit = cfg.get("lamp_lit")
		gm = K.glow_mat("glow_lamp", (1.0, 0.75, 0.35), 4.0) if lit else (bpy.data.materials.get("lamp_dark") or K.glow_mat("lamp_dark", (0.13, 0.15, 0.13), 0.0))
		parts.append(G.lathe("lamp_glass", [(0.026, 0.037), (0.036, 0.035), (0.044, 0.024), (0.048, MIN_T)], pc, (0, -1, 0), [gm], n=14, up=(0, 0, 1), tile=0.2))
		arc = [pc + _v((math.sin(f) * 0.042, -0.012, math.cos(f) * 0.042)) for f in np.linspace(-1.9, 1.9, 9)]
		arc = [arc[0] + _v((0, 0.026, -0.004))] + arc + [arc[-1] + _v((0, 0.026, -0.004))]
		parts.append(path_tube("lamp_bracket", arc, [(0.0045, 0.008)] * len(arc), (0, -1, 0), iron, n=6, ex=3.0, tile=0.2))
	bpy.ops.object.select_all(action="DESELECT")
	for o in parts:
		o.select_set(True)
	bpy.context.view_layer.objects.active = parts[0]
	bpy.ops.object.join()
	o = bpy.context.object
	o.name = "helmet"
	return o


def vault_shield(kmod):
	"""The Vault Captain's round shield (F1362, Dec 13, owner: "the shield looks like a vault door, round brass with
	rivets and a lock in the middle, like the vault he guards"). In the left forearm's own space (as kaykit_miners
	.shield()): x = across, y = along the arm, z = out from the arm. A thick domed door in green-stained brass, a heavy
	rim, a ring of bolts, an inner ring, two hinges on one side and three locking bars on the other, and in the middle
	a six-spoked lock wheel with a hub. Dented. Two leather straps behind. Makes the parts (kaykit_miners joins them)."""
	global K
	K = kmod
	pv, pb, dk = K.paint_mat("brass_verd"), K.paint_mat("brass_capt"), K.paint_mat("brass_dark")
	strap = K.paint_mat("leather_vault")
	iron, worn = G.iron_mats()
	c0 = _v((0.0, 0.04, 0.125))
	Z = _v((0, 0, 1))

	def face(r):  # the door's front height at radius r
		prof = DOOR
		for (h0, r0), (h1, r1) in zip(prof[1:], prof[2:]):
			if r1 <= r <= r0:
				return h0 + (h1 - h0) * (r0 - r) / max(r0 - r1, 1e-6)
		return prof[-1][0]
	DOOR = [(-0.008, MIN_T), (-0.004, 0.3), (0.0, 0.385), (0.012, 0.418), (0.038, 0.42), (0.05, 0.4), (0.057, 0.33), (0.062, 0.2), (0.064, MIN_T)]
	door = G.lathe("shield_door", DOOR, c0, (0, 0, 1), [pv], n=40, ex=2.0, up=(0, 1, 0), tile=0.3, jit=0.0025, seed=1)
	rng = random.Random(975)
	for _ in range(5):  # dents in the face (each under 7 mm)
		a, rr = rng.uniform(0, 6.28), rng.uniform(0.1, 0.36)
		dc = c0 + _v((math.cos(a) * rr, math.sin(a) * rr, 0))
		for v in door.data.vertices:
			q = _v(v.co)
			if q[2] - c0[2] > 0.03:
				dd = float(np.linalg.norm((q - dc)[:2]))
				v.co.z -= 0.007 * math.exp(-(dd / 0.05) ** 2)

	def ring_pts(r, h, n=40):
		return [c0 + _v((math.cos(a) * r, math.sin(a) * r, h)) for a in np.linspace(0, 2 * math.pi, n, endpoint=False)]
	path_tube("shield_rim", ring_pts(0.424, 0.03), [(0.024, 0.024)] * 40, (0, 0, 1), dk, n=8, ex=2.3, jit=0.0012, seed=2, tile=0.3, closed=True)
	path_tube("shield_innerring", ring_pts(0.27, face(0.27) + 0.002), [(0.012, 0.01)] * 40, (0, 0, 1), dk, n=7, ex=2.4, jit=0.0008, seed=3, tile=0.3, closed=True)
	for k in range(16):  # the ring of bolts
		a = 2 * math.pi * (k + 0.5) / 16
		p = c0 + _v((math.cos(a) * 0.35, math.sin(a) * 0.35, face(0.35) - 0.002))
		dome("shield_bolt", p, (0, 0, 1), [(-0.004, 0.017), (0.004, 0.016), (0.011, 0.01), (0.014, MIN_T)], worn, n=8)
	# two hinges on the left (-x): a strap over the rim, a knuckle round a pin
	for y in (-0.16, 0.2):
		x0, x1 = -0.25, -0.47
		path_tube("shield_hinge", [c0 + _v((x0, y, face(0.25) + 0.004)), c0 + _v((-0.36, y, face(0.36) + 0.006)), c0 + _v((-0.43, y, 0.058)), c0 + _v((x1, y, 0.03))],
			[(0.03, 0.007), (0.034, 0.008), (0.034, 0.008), (0.03, 0.008)], (0, 0, 1), dk, n=6, ex=3.0, tile=0.3)
		G.lathe("shield_knuckle", [(-0.05, 0.016), (-0.044, 0.022), (0.044, 0.022), (0.05, 0.016)], c0 + _v((x1, y, 0.03)), (0, 1, 0), [dk], n=10, ex=2.2, up=(1, 0, 0), tile=0.2, jit=0.0008, seed=4)
		for xx in (-0.29, -0.4):
			dome("shield_bolt", c0 + _v((xx, y, face(abs(xx)) + 0.01)), (0, 0, 1), [(-0.003, 0.009), (0.003, 0.0085), (0.007, 0.005), (0.009, MIN_T)], worn, n=8)
	# three locking bars sliding out on the right (+x), as if the door could bolt shut
	for y in (-0.13, 0.0, 0.13):
		G.lathe("shield_lockbar", [(-0.012, MIN_T), (-0.01, 0.018), (0.07, 0.018), (0.078, 0.014), (0.082, MIN_T)], c0 + _v((0.39, y, 0.028)), (1, 0, 0), [worn], n=10, ex=2.2, up=(0, 0, 1), tile=0.2, jit=0.0008, seed=5)
		path_tube("shield_lockguide", [c0 + _v((0.33, y, face(0.33) + 0.003)), c0 + _v((0.4, y, 0.056))], [(0.03, 0.009), (0.03, 0.009)], (0, 0, 1), dk, n=6, ex=3.0, tile=0.3)
	# the lock wheel: a hub, six spokes ending in round handles, a ring through the spokes
	hz = face(0.0)
	G.lathe("shield_hub", [(-0.004, 0.075), (0.012, 0.078), (0.03, 0.06), (0.046, 0.034), (0.052, MIN_T)], c0 + Z * hz, (0, 0, 1), [pb], n=16, ex=2.0, up=(0, 1, 0), tile=0.2, jit=0.001, seed=6)
	wz = hz + 0.036
	for k in range(6):
		a = 2 * math.pi * k / 6 + 0.26
		d = _v((math.cos(a), math.sin(a), 0))
		path_tube("shield_spoke", [c0 + Z * (hz + 0.03) + d * 0.04, c0 + Z * wz + d * 0.12, c0 + Z * wz + d * 0.2], [(0.011, 0.011), (0.01, 0.01), (0.009, 0.009)], (0, 0, 1), pb, n=8, ex=2.0, tile=0.3)
		G.lathe("shield_handle", [(-0.012, MIN_T), (-0.008, 0.017), (0.012, 0.02), (0.026, 0.015), (0.034, MIN_T)], c0 + Z * wz + d * 0.195, tuple(d), [pb], n=10, ex=2.0, up=(0, 0, 1), tile=0.2, jit=0.0008, seed=7 + k)
	path_tube("shield_wheel", ring_pts(0.135, wz, 30), [(0.013, 0.013)] * 30, (0, 0, 1), pb, n=8, ex=2.0, jit=0.0008, seed=8, tile=0.3, closed=True)
	# a keyhole plate under the wheel, its slot black
	kp = c0 + _v((0, -0.22, face(0.22) + 0.002))
	G.lathe("shield_keyplate", [(-0.004, 0.034), (0.004, 0.036), (0.008, 0.03), (0.01, MIN_T)], kp, (0, 0, 1), [dk], n=12, ex=2.0, up=(0, 1, 0), tile=0.2, jit=0.0006, seed=9)
	path_tube("shield_keyhole", [kp + _v((0, 0.012, 0.0095)), kp + _v((0, -0.014, 0.0095))], [(0.0045, 0.0025), (0.0045, 0.0025)], (0, 0, 1), K.socket_mat(), n=6)
	dome("shield_keyhole", kp + _v((0, 0.014, 0.008)), (0, 0, 1), [(-0.002, 0.008), (0.002, 0.0075), (0.0035, MIN_T)], K.socket_mat(), n=10)
	# two leather straps behind, round the forearm (into the door's back by 5 mm)
	for y in (-0.08, 0.13):
		path_tube("shield_strap", [c0 + _v((-0.1, y, -0.035)), c0 + _v((0.0, y, -0.05)), c0 + _v((0.1, y, -0.035))], [(0.026, 0.04)] * 3, (0, 0, 1), strap, n=8, ex=3.0, tile=0.3)
