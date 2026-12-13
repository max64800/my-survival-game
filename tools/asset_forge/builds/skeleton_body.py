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
from mathutils import Vector
from mathutils.bvhtree import BVHTree

import skeleton_gear as G

K = None  # (kaykit_miners itself, set in build())
BT = 1.8  # (round 2, owner: "way too thin"): every long bone this much thicker, like the concept's chunky bones
MIN_T = G.MIN_T

# our own paints (picture, tint, keep contrast, glow), added to kaykit_miners' PAINT
PAINTS = {
	"rust_helm": ("iron_b", (0.40, 0.23, 0.13), 0.8, 0.0),
	"boot_leather": ("leather_dark", (0.34, 0.21, 0.12), 0.8, 0.0),
	"boot_sole": ("leather_dark", (0.12, 0.10, 0.08), 0.6, 0.0),
	"strap_leather": ("leather_dark", (0.30, 0.20, 0.12), 0.75, 0.0),
	"wrap_cloth": ("sack_b", (0.36, 0.33, 0.27), 1.0, 0.0),
	"patch_cloth": ("sack_b", (0.22, 0.24, 0.27), 1.0, 0.0),
}
TILES = {"rust_helm": 0.4, "boot_leather": 0.35, "boot_sole": 0.35, "strap_leather": 0.35, "wrap_cloth": 0.3,
	"patch_cloth": 0.3}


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


def sheet(name, Pts, Out, thick, mat, closed=False):
	"""A cloth sheet: grid points Pts[j][i] (rows j down, columns i across) and the way out from the body at each,
	made solid by a second skin `thick` further out, with its edges closed."""
	J, I = len(Pts), len(Pts[0])
	bm = bmesh.new()
	inn = [[bm.verts.new(tuple(map(float, Pts[j][i]))) for i in range(I)] for j in range(J)]
	out = [[bm.verts.new(tuple(map(float, _v(Pts[j][i]) + _v(Out[j][i]) * thick))) for i in range(I)] for j in range(J)]
	ci = I if closed else I - 1
	for j in range(J - 1):
		for i in range(ci):
			i2 = (i + 1) % I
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
			q = abs((th - sd * self.EYE_TH) / 0.34) ** 3 + abs((t - self.EYE_T) / 0.3) ** 3
			if q < 1:
				d -= 0.062 * (1 - q) ** 0.55
			q = ((th - sd * 1.0) / 0.32) ** 2 + ((t + 0.5) / 0.2) ** 2  # cheeks swelling under the cheekbones
			if q < 1:
				d += 0.012 * (1 - q)
			q = ((th - sd * 1.42) / 0.3) ** 2 + ((t + 0.05) / 0.3) ** 2  # temples
			if q < 1:
				d -= 0.012 * (1 - q)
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
		e = 2.7  # (round 2: a squarish skull, not a ball)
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

def hand(arm, side, bone_mat, curl, seed, fist=False):
	"""Finger bones closed round a handle through the hand socket (the right hand holds the pick; the left closes as
	far as a claw). Metacarpals fan from the wrist to the knuckles; three bones in each finger, a thumb."""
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
	rh = 0.05 if curl > 3.5 else 0.058  # finger line round the handle
	if fist:  # (round 2: an empty hand curled round nothing looked like a hook) the fingers close onto the palm
		rh = 0.034
	k0 = 0.068  # (round 2, owner: "way too thin": big fists like the concept's)
	rng = random.Random(seed)
	offs = [-0.039, -0.013, 0.013, 0.039]
	for fi, o in enumerate(offs):
		ln = curl * (0.95 if fi in (0, 3) else 1.0) * rng.uniform(0.96, 1.03)
		P, R = [], []
		for s in np.linspace(0, 1, 10):
			a = ln * s
			r = k0 + (rh - k0) * smooth(s * 3)
			P.append(O + o * A * (1 - 0.15 * s) + r * (math.cos(a) * e1 + math.sin(a) * e2))
			w = 0.0148 * (1 - 0.3 * s) * (1 + 0.22 * (math.exp(-((s - 0.36) / 0.05) ** 2) + math.exp(-((s - 0.68) / 0.05) ** 2)))
			R.append((w, w * 0.85))
		R[0] = (R[0][0] * 1.25, R[0][1] * 1.25)  # the knuckle
		R[-1] = (R[-1][0] * 0.5, R[-1][1] * 0.5)
		parts.append(path_tube("finger", P, R, A, bone_mat, n=7, ex=2.4, seed=seed + fi))
		# its metacarpal: wrist to knuckle
		kp = P[0]
		parts.append(long_bone("metacarpal", wrist + A * o * 0.35 + e1 * 0.012, kp, 0.0115, bone_mat, knob=(1.4, 1.5),
			up=e1, n=6, seed=seed + 10 + fi, extra=0.3))
	# the thumb: from the wrist's inner side, round the other way over the fingers
	P, R = [], []
	t0 = wrist + A * -0.03 + e1 * 0.01
	for s in np.linspace(0, 1, 11):
		a = -0.6 * curl / 4.2 * s * 2.2
		r = 0.062 + (rh - 0.062) * s
		w = smooth(s * 2.5)
		P.append(t0 * (1 - w) + (O + A * (-0.045 + 0.025 * s) + r * (math.cos(a) * e1 + math.sin(a) * e2)) * w)
		w = 0.016 * (1 - 0.35 * s) * (1 + 0.2 * math.exp(-((s - 0.5) / 0.06) ** 2))
		R.append((w, w * 0.85))
	R[-1] = (R[-1][0] * 0.5, R[-1][1] * 0.5)
	parts.append(path_tube("thumb", P, R, A, bone_mat, n=8, ex=2.2, seed=seed + 30))
	return parts


# ---------------------------------------------------------------- the build

def build(arm, meshes, cfg, kmod):
	"""Throw the pack's meshes away and build the new body, helmet and beard round the same bones. Returns
	(body, helmet, beard)."""
	global K
	K = kmod
	for k, v in PAINTS.items():
		K.PAINT.setdefault(k, v)
		K.TILE.setdefault(k, TILES[k])
	floor = min(K.bounds([o])[0].z for o in meshes if "Leg" in o.name) if any("Leg" in o.name for o in meshes) else 0.0
	for o in meshes:
		bpy.data.objects.remove(o, do_unlink=True)
	rng = random.Random(1362)
	bone = K.paint_mat(cfg["paint"]["bone"], glow=cfg.get("ghost"))
	sock = K.socket_mat()
	cloth = K.paint_mat(cfg["paint"]["cloth"])
	patch = K.paint_mat("patch_cloth")
	strap = K.paint_mat("strap_leather")
	boot = K.paint_mat("boot_leather")
	sole = K.paint_mat("boot_sole")
	wrapm = K.paint_mat("wrap_cloth")
	rust = K.paint_mat("rust_helm")
	brass = K.paint_mat("brass_dark")
	iron, worn = G.iron_mats()
	parts = []  # (object, bone name, or a function point -> {bone: weight})

	def add(o, w):
		parts.append((o, w))
		return o

	ch, sp, hp, hd = (Frame(arm, b) for b in ("chest", "spine", "hips", "head"))

	# ---- the spine: lower back on the spine bone, the back on the chest, the neck blending from chest to head
	add(knobby("lumbar", [sp.P(0, -0.04, -0.055), sp.P(0, 0.2, -0.055), sp.P(0, np.linalg.norm(sp.t - sp.h) + 0.02, -0.06)],
		0.021 * BT, bone, bumps=5, depth=0.3, seed=1), "spine")
	col_lo, col_hi = -0.12, 0.22
	add(knobby("thoracic", [ch.P(0, col_lo, -0.07), ch.P(0, col_hi, -0.07)], 0.017 * BT, bone, bumps=9, depth=0.32, seed=2), "chest")
	for k in range(9):  # the spikes down the back
		u = col_lo + (col_hi - col_lo) * (k + 0.5) / 9
		add(path_tube("spike", [ch.P(0, u, -0.075), ch.P(0, u - 0.016, -0.108), ch.P(0, u - 0.03, -0.12)],
			[(0.008, 0.012), (0.006, 0.009), (MIN_T, MIN_T * 2)], ch.U, bone, n=6), "chest")
	# the skull: big (a dwarf's head), pushed forward over the ribs so the beard falls from the jaw (round 1: it floated)
	SK = 1.25
	rib_front = ch.P(0, 0.035, 0.012 + 0.097)[1]
	C = _v((0, rib_front + 0.107, 1.395 + 0.122 * (SK - 1)))
	skull = Skull(C, 0.104 * SK, 0.122 * SK, 0.122 * SK)
	neck_top = C + _v((0, 0.035, -0.075))
	neck_lo = ch.P(0, 0.2, -0.065)
	add(knobby("neck", [neck_lo, (neck_lo + neck_top) / 2 + _v((0, 0.01, 0)), neck_top], 0.016 * BT, bone, bumps=5, depth=0.35, seed=3),
		lambda p: {"head": smooth((p[2] - (neck_lo[2] + 0.02)) / max(neck_top[2] - neck_lo[2] - 0.03, 0.01)),
			"chest": 1 - smooth((p[2] - (neck_lo[2] + 0.02)) / max(neck_top[2] - neck_lo[2] - 0.03, 0.01))})

	# ---- the ribs: twelve, six a side, sloping down to the front; the top four meet the breastbone
	f0, drop = 0.012, 0.045
	RIBS = [(0.115, 0.104, 0.080, 3.0), (0.075, 0.127, 0.090, 3.0), (0.035, 0.142, 0.097, 3.0), (-0.005, 0.149, 0.100, 2.98),
		(-0.045, 0.147, 0.098, 2.45), (-0.085, 0.137, 0.092, 2.05)]
	stern = []
	for ri, (u0, W, D, ph1) in enumerate(RIBS):
		ph0 = 0.22
		for sx in (-1, 1):
			P, R = [], []
			for s in np.linspace(0, 1, 12):
				ph = ph0 + (ph1 - ph0) * s
				u = u0 - drop * ((ph - ph0) / (math.pi - ph0)) ** 1.6
				P.append(ch.P(sx * W * math.sin(ph), u, f0 - D * math.cos(ph)))
				w = 1.0 - 0.35 * (s > 0.93) - 0.25 * (s < 0.04)
				R.append((0.0105 * w, 0.0155 * w * (1.05 - 0.15 * s)))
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
			x = 0.065 + 0.125 * s
			W, D = 0.142, 0.097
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

	# ---- arms
	for side, sx in (("l", 1), ("r", -1)):
		ua, la, wr = (arm.data.bones[f"{b}.{side}"] for b in ("upperarm", "lowerarm", "wrist"))
		add(long_bone("humerus", ua.head_local, ua.tail_local, 0.019 * BT, bone, knob=(2.0, 1.95), up=(0, 0, 1), seed=40 + sx), "upperarm." + side)
		h, t = _v(la.head_local), _v(la.tail_local)
		for k, (off, r) in enumerate((((0, -0.016, 0.013), 0.0105 * BT), ((0, 0.016, -0.012), 0.0115 * BT))):
			add(long_bone("forearm", h + _v(off), t + _v(off), r, bone, knob=(1.75 - 0.2 * k, 1.5 + 0.25 * k), seed=42 + k + sx), "lowerarm." + side)
		add(path_tube("carpals", [_v(wr.head_local) - _v((sx * 0.01, 0, 0)), (_v(wr.head_local) + _v(wr.tail_local)) / 2, _v(wr.tail_local) + _v((sx * 0.008, 0, 0))],
			[(0.027, 0.033), (0.031, 0.038), (0.026, 0.033)], (0, 1, 0), bone, n=8, ex=2.6, jit=0.0015, seed=46 + sx), "wrist." + side)
		for o in hand(arm, side, bone, 4.2, 50 + 20 * (sx > 0), fist=side == "l"):
			add(o, "hand." + side)
		# cloth wraps round the forearm: a strip wound from the elbow to the wrist, a loose end hanging off
		L = np.linalg.norm(t - h)
		d = _n(t - h)
		e1 = _v((0, 0, 1))
		e2 = np.cross(d, e1)
		turns, P = 8.5, []  # (round 1: 6.5 turns with gaps looked like springs; now the band edges nearly meet)
		pitch = L * 0.68 / turns
		for s in np.linspace(0, 1, 120):
			ang = 2 * math.pi * turns * s
			rr = 0.049 * (1.0 - 0.1 * s) + 0.0025 * math.sin(7 * ang / turns)
			P.append(h + d * L * (0.2 + 0.68 * s) + rr * (math.cos(ang) * e1 + math.sin(ang) * e2))
		ends = [min(1, i / 5, (len(P) - 1 - i) / 5) for i in range(len(P))]
		add(path_tube("wrap", P, [(0.0055 * (0.5 + 0.5 * e), pitch * 0.46 * (0.5 + 0.5 * e)) for e in ends], d, wrapm, n=5, ex=3.0, tile=0.3), "lowerarm." + side)
		tail0 = P[-1]
		add(path_tube("wraptail", [tail0, tail0 + _v((0, -0.004, -0.03)), tail0 + _v((0, 0.002, -0.06)), tail0 + _v((0, -0.003, -0.085))],
			[(0.0025, 0.009), (0.0022, 0.0085), (0.002, 0.007), (MIN_T, 0.004)], d, wrapm, n=6, ex=3.0, tile=0.3), "lowerarm." + side)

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

	# ---- the skull, jaw, teeth and eyes (head)
	add(skull.build(bone, sock), "head")
	pupil = bpy.data.materials.get("pupil_light") or K.glow_mat("pupil_light", cfg["eyes"], cfg.get("eye_glow", 2.6) * 1.3)
	for sx in (-1, 1):
		th, t = sx * skull.EYE_TH, skull.EYE_T
		p_out = skull.point(th, t)
		inward = _n(skull.C + _v((0, 0, t * skull.H)) - p_out)
		# a black egg filling the deep eye hole, its front well under the rim so the bone's edge reads (round 2)
		depth_pt = p_out - inward * 0.008
		add(G.lathe("socket", [(-0.026, MIN_T), (-0.018, 0.032), (-0.004, 0.041), (0.01, 0.037), (0.018, 0.024), (0.024, MIN_T)],
			depth_pt, tuple(-inward), [sock], n=16), "head")
		# (round 2: the big white dots looked like toy eyes) a small cold light deep in the black
		c = depth_pt - inward * 0.0255
		add(G.lathe("pupil", [(-0.004, MIN_T), (-0.003, 0.0045), (0.0, 0.0056), (0.003, 0.0045), (0.004, MIN_T)], c, (0, 1, 0), [pupil], n=8), "head")
		# a heavy brow ridge over the eye, sloping down to the middle (an angry frown, like the concept)
		P = [skull.out(sx * a_, t_, h_) for a_, t_, h_ in ((1.05, -0.01, -0.004), (0.85, 0.08, 0.006), (0.5, 0.09, 0.01),
			(0.25, 0.02, 0.01), (0.1, -0.06, 0.005))]
		add(path_tube("brow", P, [(0.013, 0.012), (0.02, 0.016), (0.024, 0.018), (0.02, 0.016), (0.013, 0.012)], (0, 0, 1), bone,
			n=8, ex=2.4, jit=0.0012, seed=72 + sx), "head")
		# a cheekbone: from under the eye's outer corner, round the side to the ear hole
		P = [skull.out(sx * a_, t_, h_) for a_, t_, h_ in ((0.4, -0.48, -0.004), (0.72, -0.47, 0.012), (1.08, -0.4, 0.014),
			(1.45, -0.3, 0.008), (1.72, -0.24, -0.006))]
		add(path_tube("cheekbone", P, [(0.013, 0.014), (0.021, 0.019), (0.02, 0.017), (0.016, 0.014), (0.011, 0.01)], (0, 0, 1),
			bone, n=8, ex=2.4, jit=0.001, seed=74 + sx), "head")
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
			((0.98, 0.03), (1.12, 0.06), (1.22, 0.02))):
		P = [skull_pt(a_, t_, -0.0006) for a_, t_ in pts]
		R = [(0.0016, 0.0016)] + [(0.0026, 0.0026)] * (len(P) - 2) + [(0.0012, 0.0012)]
		add(path_tube("crack", P, R, (0, 0, 1), sock, n=5, ex=2.0), "head")
	for bname, s0, s1, ang0, r in (("upperarm.r", 0.3, 0.62, 1.0, 0.019 * BT * 0.93), ("upperleg.l", 0.35, 0.7, -2.2, 0.0175 * BT * 0.95),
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
		add(G.lathe("bootshaft", [(0.0, 0.05), (0.04, 0.06), (0.11, 0.063), (0.15, 0.066), (0.158, 0.074), (0.172, 0.077), (0.182, 0.072), (0.186, 0.062)],
			(x0, ank[1] + 0.012, z0 + 0.06), (0, 0, 1), [boot], n=14, ex=2.2, up=(0, -1, 0), tile=0.35, jit=0.0015, seed=80 + sx), "lowerleg." + side)
		ys = np.linspace(ank[1] + 0.07, _v(tb.head_local)[1] - 0.004, 9)
		P, R = [], []
		for i, y in enumerate(ys):
			s = i / (len(ys) - 1)
			P.append((x0, y, z0 + 0.087 - 0.02 * s))  # (bottom inside the sole: shimmer)
			R.append(((0.058 + 0.016 * s) * (0.55 if i == 0 else 1), (0.07 - 0.018 * s) * (0.6 if i == 0 else 1)))
		shoe = path_tube("shoe", P, R, (0, 0, 1), boot, n=14, ex=2.5, jit=0.0012, seed=82 + sx, tile=0.35)
		add(shoe, "foot." + side)
		ty0 = _v(tb.head_local)[1] + 0.01
		ys = np.linspace(ty0, ty0 - 0.125, 8)
		P, R = [], []
		for i, y in enumerate(ys):
			s = i / (len(ys) - 1)
			P.append((x0, y, z0 + 0.063 - 0.012 * s))
			k = math.sqrt(max(0.0, 1 - s ** 3.5))
			R.append((max(0.077 * k, MIN_T * 3), max(0.054 * k * (1 - 0.15 * s), MIN_T * 3)))
		add(path_tube("toecap", P, R, (0, 0, 1), boot, n=14, ex=2.6, jit=0.0012, seed=84 + sx, tile=0.35), "toes." + side)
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
	body_now = [o for o, _ in parts if not o.name.startswith(("humerus", "forearm", "carpals", "finger", "thumb", "metacarpal", "wrap"))]
	bvh = bvh_of(body_now)
	ul_l, ul_r = (_v(arm.data.bones["upperleg." + s].head_local) for s in "lr")
	k_l = _v(arm.data.bones["lowerleg.l"].head_local)
	z_top = ul_l[2] + 0.115
	z_bot = k_l[2] + 0.075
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
				p[2] -= rng.uniform(0.0, 0.05) + 0.03 * (i % 3 == 0)
			row.append(p)
			orow.append(d)
		Pts.append(row)
		Out.append(orow)
		prev = row
	skirt = sheet("skirt", Pts, Out, 0.011, cloth, closed=True)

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
	add(path_tube("belt", belt, [(0.006, 0.019)] * NI, (0, 0, 1), strap, n=6, ex=3.0, closed=True, tile=0.35), "hips")
	for i in range(2, NI - 1, 3):  # rivets along the belt (round 2)
		if abs(i - NI * 0.88) < 2:
			continue  # (the pouch hangs there)
		add(dome("beltrivet", belt[i] + Out[0][i] * 0.004, Out[0][i], [(-0.003, 0.0055), (0.002, 0.005), (0.0045, 0.003), (0.0055, MIN_T)], worn, n=8), "hips")
	bf = belt[0] + _v((0, -0.012, 0))
	add(path_tube("beltbuckle", [bf + _v((-0.022, 0, 0)), bf + _v((0.022, 0, 0))], [(0.022, 0.006), (0.022, 0.006)], (0, -1, 0), iron, n=8, ex=4.0), "hips")
	add(path_tube("beltpin", [bf + _v((0, -0.004, 0.016)), bf + _v((0, -0.009, 0.0)), bf + _v((0, -0.007, -0.016))],
		[(0.003, 0.003)] * 3, (0, -1, 0), worn, n=6), "hips")
	pi_ = int(NI * 0.88)  # front-left
	pc = belt[pi_] + Out[0][pi_] * 0.03 + _v((0, 0, -0.045))
	po = Out[0][pi_]
	add(path_tube("pouch", [pc + _v((0, 0, 0.045)), pc + _v((0, 0, 0.02)), pc + _v((0, 0, -0.03)), pc + _v((0, 0, -0.05))],
		[(0.036, 0.018), (0.042, 0.026), (0.044, 0.028), (0.034, 0.02)], po, strap, n=10, ex=3.0, jit=0.001, seed=90, tile=0.3), "hips")
	add(path_tube("pouchflap", [pc + _v((0, 0, 0.047)) + po * 0.006, pc + _v((0, 0, 0.02)) + po * 0.03, pc + po * 0.033],
		[(0.045, 0.004), (0.047, 0.004), (0.04, 0.003)], po, strap, n=6, ex=3.5, tile=0.3), "hips")
	add(dome("pouchstud", pc + po * 0.035, po, [(-0.002, 0.006), (0.003, 0.0055), (0.006, MIN_T)], worn, n=8), "hips")

	# the strap across the ribs: over the left shoulder, under the right arm, round the back
	a1 = _n(ch.X * 1.0 + ch.U * 0.8)
	c0 = ch.P(0, 0.035, f0)
	SP = []
	for k in range(48):
		ps = 2 * math.pi * k / 48
		p = c0 + a1 * 0.21 * math.cos(ps) + ch.F * 0.116 * math.sin(ps)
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

	# the cloak: round the neck, over the shoulders, down the back to the hips, open in front, patched and ragged
	cl_bvh = bvh_of([o for o, _ in parts if not o.name.startswith(("humerus", "forearm", "carpals", "finger", "thumb", "metacarpal", "wrap"))])
	NJ, NI = 12, 25
	thmax = math.radians(104)
	spine_pts = [ch.P(0, 0.2, -0.0), ch.P(0, 0.0, -0.0), sp.P(0, 0.1, 0.0), hp.P(0, 0.1, 0.0)]

	def axis_at(z):
		zs = [p[2] for p in spine_pts]
		for i in range(len(spine_pts) - 1):
			if zs[i + 1] <= z <= zs[i]:
				f = (z - zs[i + 1]) / max(zs[i] - zs[i + 1], 1e-6)
				return spine_pts[i + 1] + (spine_pts[i] - spine_pts[i + 1]) * f
		return spine_pts[0] if z > zs[0] else spine_pts[-1]
	Pts, Out = [], []
	hem = [rng.uniform(-0.05, 0.02) - 0.035 * (i % 2) for i in range(NI)]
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
				sr = (0.305, 0.14)  # over the shoulders
				x = math.sin(th) * (cr[0] + (sr[0] - cr[0]) * q)
				f = 0.0 - math.cos(th) * (cr[1] + (sr[1] - cr[1]) * q) + 0.01 * q
				u = 0.235 - 0.085 * q - 0.035 * q * abs(math.sin(th))
				p = ch.P(x, u, f)
			else:
				base = Pts[NS - 1][i]
				q = (j - NS + 1) / (NJ - NS)
				L = 0.12 + 0.36 * math.cos(th / thmax * math.pi / 2) ** 1.3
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
			row.append(p)
			d = p - c
			d[2] = 0.25 if j == 0 else 0.0  # (the collar's way out tilts up)
			orow.append(_n(d))
		Pts.append(row)
		Out.append(orow)
	add(sheet("cloak", Pts, Out, 0.012, cloth), "chest")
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
	tally = {}
	for o in objs:
		k = o.name.split(".")[0]
		tally[k] = tally.get(k, 0) + sum(len(p.vertices) - 2 for p in o.data.polygons)
	print("TRIS_BY_PART", sorted(tally.items(), key=lambda kv: -kv[1]))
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
	hm = helmet(skull, cfg, rust, brass, iron, worn)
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
	braid(b, cfg)
	K.skin_to(b, arm, "head")
	return body, hm, b


def braid(b, cfg):
	"""(Round 2, like the concept) a thick braid down the front of the beard's middle, tied off with a leather band and
	a tuft below. Lobes lean left and right in turn, each overlapping the next; all joined into the beard."""
	mat = b.data.materials[0]
	vs = [b.matrix_world @ v.co for v in b.data.vertices]
	zt, zb = max(v.z for v in vs), min(v.z for v in vs)
	L = zt - zb

	def front_at(z):  # the beard's front (lowest y) near the middle at height z
		ys = [v.y for v in vs if abs(v.x) < 0.03 and abs(v.z - z) < 0.02]
		return min(ys) if ys else None
	z0, z1 = zt - L * 0.36, zb - 0.035
	n = max(4, int((z0 - z1) / 0.03))
	parts = []
	yprev = front_at(z0)
	for k in range(n):
		zc = z0 - (z0 - z1) * (k + 0.5) / n
		fy = front_at(zc)
		y = (fy if fy is not None else yprev) + 0.006
		yprev = y - 0.006
		w = 0.024 * (1 - 0.35 * k / n)
		sd = 1 if k % 2 else -1
		a = _v((-sd * w * 0.9, y, zc + 0.018))
		c = _v((sd * w * 0.9, y - 0.004, zc - 0.016))
		m = (a + c) / 2 + _v((0, -0.006, 0))
		parts.append(path_tube("braid", [a, m, c], [(w * 0.45, w * 0.4), (w * 0.75, w * 0.62), (w * 0.45, w * 0.4)], (0, -1, 0), mat,
			n=8, ex=2.2, jit=0.0008, seed=200 + k))
	# the tie and the tuft
	zt_ = z1 + 0.004
	y = yprev + 0.006
	parts.append(G.lathe("braid_tie", [(-0.012, 0.016), (-0.009, 0.019), (0.009, 0.019), (0.012, 0.016)], _v((0, y + 0.004, zt_)), (0, 0, 1),
		[K.paint_mat("strap_leather")], n=10, up=(0, -1, 0)))
	for i, dx in enumerate((-0.012, 0.0, 0.012)):
		P = [_v((dx * 0.6, y + 0.004, zt_ - 0.006)), _v((dx * 1.2, y + 0.0, zt_ - 0.03)), _v((dx * 1.7, y - 0.004 * (i == 1), zt_ - 0.05 - 0.008 * (i == 1)))]
		parts.append(path_tube("tuft", P, [(0.009, 0.007), (0.007, 0.0055), (MIN_T, MIN_T)], (0, -1, 0), mat, n=6, ex=2.2, seed=220 + i))
	bpy.ops.object.select_all(action="DESELECT")
	for o in parts + [b]:
		o.select_set(True)
	bpy.context.view_layer.objects.active = b
	bpy.ops.object.join()


def helmet(skull, cfg, rust, brass, iron, worn):
	"""A rusty miner's helmet: a dome 1.6 cm off the skull all round, a wide brim at the brow, an iron band with rivets,
	and a lamp on the front (a brass housing, dead cracked glass on the Lost Miner)."""
	parts = []
	H, C = skull.H, skull.C
	t0 = 0.12  # (round 2: down on the brow like the concept's, so the face isn't a ball under a hat)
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
	o = tube("helm_dome", rings, rust, [v / 0.4 for v in s], 2 * math.pi * 0.14 / 0.4)
	parts.append(o)
	m0 = skull.m(0.0, t0)
	rx0, ry0 = skull.rx * m0 + 0.017 + 0.004 * t0, skull.ry * m0 + 0.021 + 0.004 * t0
	# the brim: wide, a little down in front and back
	BR = []
	for k, (dz, kx) in enumerate(((0.006, 0.97), (0.002, 1.3), (-0.004, 1.38), (-0.01, 1.36), (-0.012, 0.97))):
		BR.append((dz, kx))
	rings = []
	for dz, kx in BR:
		ring = []
		for i in range(32):
			a = 2 * math.pi * i / 32
			droop = -0.012 * abs(math.cos(a)) * (kx > 1.1)
			ring.append(C + _v((math.sin(a) * rx0 * kx, -math.cos(a) * ry0 * kx - 0.004, t0 * H + dz + droop)))
		rings.append(ring)
	parts.append(tube("helm_brim", rings, rust, [0, 0.05, 0.1, 0.15, 0.2], 2 * math.pi * 0.17 / 0.4))
	# the iron band round the dome above the brim, with rivets
	bz = t0 + 0.13
	m = skull.m(0.0, bz)
	bx, by = skull.rx * m + 0.017 + 0.004 * bz, skull.ry * m + 0.021 + 0.004 * bz
	rings = []
	for dz, g in ((-0.016, -0.009), (-0.014, 0.007), (0.014, 0.007), (0.016, -0.009)):  # (edges sunk into the dome: shimmer)
		rings.append([C + _v((math.sin(a) * (bx + g), -math.cos(a) * (by + g) - 0.004, bz * H + dz)) for a in np.linspace(0, 2 * math.pi, 28, endpoint=False)])
	parts.append(tube("helm_band", rings, iron, [0, 0.03, 0.06, 0.09], 2 * math.pi * 0.14 / 0.4, closed=False))
	for a in np.linspace(0, 2 * math.pi, 10, endpoint=False):
		if abs(math.cos(a)) > 0.95 and math.cos(a) > 0:
			continue  # (the lamp sits there)
		d = _v((math.sin(a) * by, -math.cos(a) * bx, 0))
		c = C + _v((math.sin(a) * (bx + 0.005), -math.cos(a) * (by + 0.005) - 0.004, bz * H))
		parts.append(dome("helm_rivet", c, _n(_v((math.sin(a) / bx, -math.cos(a) / by, 0))), [(-0.003, 0.006), (0.002, 0.0058), (0.005, 0.0035), (0.006, MIN_T)], worn, n=8))
	# the lamp: a bracket plate, a brass pot, its glass
	lz = C[2] + (bz + 0.05) * H + 0.035
	ly = C[1] - (skull.ry * skull.m(0, (lz - C[2]) / H) + 0.021)
	pc = _v((0, ly, lz))
	parts.append(path_tube("lamp_plate", [pc + _v((0, 0.012, -0.04)), pc + _v((0, 0.004, -0.005)), pc + _v((0, 0.006, 0.025))],
		[(0.018, 0.004), (0.02, 0.004), (0.016, 0.004)], (0, -1, 0), iron, n=6, ex=3.5, tile=0.2))
	parts.append(G.lathe("lamp_pot", [(-0.012, 0.022), (0.0, 0.03), (0.022, 0.032), (0.03, 0.035), (0.036, 0.034), (0.038, 0.028)],
		pc, (0, -1, 0), [brass], n=14, up=(0, 0, 1), tile=0.2, jit=0.0008, seed=5))
	lit = cfg.get("lamp_lit")
	gm = K.glow_mat("glow_lamp", (1.0, 0.75, 0.35), 4.0) if lit else (bpy.data.materials.get("lamp_dead") or K.glow_mat("lamp_dead", (0.42, 0.47, 0.5), 0.0))
	parts.append(G.lathe("lamp_glass", [(0.033, 0.028), (0.037, 0.026), (0.039, 0.016), (0.0395, MIN_T)], pc, (0, -1, 0), [gm], n=14, up=(0, 0, 1), tile=0.2))
	bpy.ops.object.select_all(action="DESELECT")
	for o in parts:
		o.select_set(True)
	bpy.context.view_layer.objects.active = parts[0]
	bpy.ops.object.join()
	o = bpy.context.object
	o.name = "helmet"
	return o
