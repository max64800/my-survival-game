# The skeleton miners' picks and beards, hand-built again (F1343, Claude, Dec 11, 2026). Owner, Dec 11 (Pell's Dig):
# the picks and beards still look blocky; F616 (Nov 22) only slimmed the bodies. Same way as the F941 metal weapons
# (builds/metal_weapons.py): shapes swept along curved paths (no stacked boxes), the plate armour's hammered iron
# picture made dark, rusty and worn, bright worn tips, nicks in the chisel edge; an oak haft with a slight bend, a
# leather wrap and a swollen butt. The beard: a solid mass under the jaw with wavy locks over it, each lock tapering to a
# point with strand grooves along it, painted with a strand picture (dark at the roots, lighter to the tips), and a
# droopy moustache.
# Used by builds/kaykit_miners.py (pick(), beard()); not run on its own. The gear is built in the miners' own layout:
#   pick: grip at 0, handle along +Y, head across Z (kaykit_miners turns it so the point leads the swing).
#   beard: the body's rest space, front = -Y, up = +Z.
import math
import random
from pathlib import Path

import bmesh
import bpy
import numpy as np

GAME = Path(__file__).resolve().parents[3]
TEXD = GAME / "assets" / "textures" / "armor"
TEX_OUT = [None]  # (kaykit_miners sets the folder its pictures are saved in)
_mats = {}
MIN_T = 0.0018  # thinnest tip or edge (the shimmer check wants 1.5 mm, never a line)


# ---------------------------------------------------------------- pictures

def _lowfreq(rng, n, size):
	"""Soft blotchy noise 0..1: an n x n random grid, smoothly stretched to size x size (from metal_weapons.py)."""
	g = rng.random((n + 1, n + 1))
	t = np.linspace(0, n, size, endpoint=False)
	i, f = t.astype(int), t % 1
	f = f * f * (3 - 2 * f)
	a = g[i][:, i] * (1 - f)[None, :] + g[i][:, i + 1] * f[None, :]
	b = g[i + 1][:, i] * (1 - f)[None, :] + g[i + 1][:, i + 1] * f[None, :]
	return a * (1 - f)[:, None] + b * f[:, None]


def _save(name, img):
	h, w = img.shape[:2]
	im = bpy.data.images.new(name, w, h)
	im.pixels.foreach_set(np.ascontiguousarray(img, np.float32).ravel())
	im.filepath_raw = str(Path(TEX_OUT[0]) / f"{name}.png")
	im.file_format = "PNG"
	im.save()
	return im


def _iron_png(tag, bright, rust):
	"""The plate armour's hammered iron picture (assets/textures/armor/iron_hammered_col.png), made dark and old: dirt
	blotches, rust in the low spots, fine pits. bright > 1 = the worn tips."""
	src = bpy.data.images.load(str(TEXD / "iron_hammered_col.png"), check_existing=True)
	w, h = src.size
	px = np.empty(w * h * 4, np.float32)
	src.pixels.foreach_get(px)
	img = px.reshape(h, w, 4).copy()
	rng = np.random.default_rng(1343)
	lum = img[..., :3].mean(2)
	img[..., :3] *= 0.55 * bright
	dirt = 0.55 + 0.45 * (0.6 * _lowfreq(rng, 6, w) + 0.4 * _lowfreq(rng, 21, w))
	img[..., :3] *= np.clip(dirt, 0.45, 1.0)[..., None][:h, :w]
	r = np.clip((_lowfreq(rng, 9, w)[:h, :w] - 0.55) * 3.5, 0, 1) * rust
	r = np.maximum(r, (lum < np.percentile(lum, 12)) * rust * 0.7)
	img[..., :3] = img[..., :3] * (1 - r[..., None]) + np.array([0.20, 0.085, 0.035]) * r[..., None]
	pits = rng.random((h, w)) < 0.004
	img[pits, :3] *= 0.35
	img[..., 3] = 1
	return _save(f"gear_iron_{tag}", img)


def _strand_png(tag, rgb, grooves, old=False):
	"""A beard's paint: long strands along v (0 = the root, dark; 1 = the tip, lighter), clumps, `grooves` dark lines
	round u that sit in the locks' grooves (painted-in shadow, like the workbench)."""
	size = 512
	rng = np.random.default_rng(abs(hash(tag)) % 2 ** 32)
	u = np.linspace(0, 1, size, endpoint=False)
	v = np.linspace(0, 1, size)[:, None]
	fine = rng.random(size)
	fine = (fine + np.roll(fine, 1) + np.roll(fine, -1)) / 3
	strands = 0.82 + 0.32 * fine[None, :] + 0.18 * (_lowfreq(rng, 14, size)[:1] - 0.5)
	wobble = _lowfreq(rng, 5, size) * 0.08  # strands wander a little along the lock
	shift = (wobble * size).astype(int)
	strands = np.take_along_axis(np.repeat(strands, size, 0), (np.arange(size)[None, :] + shift) % size, 1)
	groove = 0.78 + 0.22 * (0.5 + 0.5 * np.cos(grooves * 2 * np.pi * u))[None, :] ** 0.6
	root = 0.55 + 0.6 * np.clip(v / 0.35, 0, 1) ** 0.8 + 0.12 * np.clip((v - 0.75) / 0.25, 0, 1)
	f = strands * groove * root * (0.85 + 0.3 * _lowfreq(rng, 4, size))
	img = np.ones((size, size, 4), np.float32)
	img[..., :3] = np.clip(np.array(rgb)[None, None, :] * f[..., None], 0, 1)
	if old:  # (F1362 round 10, owner: "his beard old and scruffy too") dirty: matted dark strands, yellow-brown stains, dusty dark tips
		mat_ = np.clip((_lowfreq(rng, 22, size)[:1] - 0.56) / 0.12, 0, 1) * (0.5 + 0.5 * _lowfreq(rng, 3, size))
		img[..., :3] *= (1 - 0.5 * mat_)[..., None]
		stain = np.clip((_lowfreq(rng, 5, size) - 0.48) / 0.2, 0, 1)[..., None]
		img[..., :3] *= 1 - stain * (1 - np.array((0.80, 0.64, 0.42), np.float32))
		tips = (np.clip((v - 0.6) / 0.4, 0, 1) ** 1.5 * (0.6 + 0.8 * _lowfreq(rng, 6, size)))[..., None]
		img[..., :3] *= 1 - np.clip(tips, 0, 1) * (1 - np.array((0.55, 0.47, 0.38), np.float32))
		img[..., :3] *= 0.86
	return _save(f"gear_beard_{tag}", img)


def _mat(name, image, metal, rough):
	m = bpy.data.materials.get(name)  # (kaykit_miners empties the scene between creatures: build them again then)
	if m:
		return m
	m = bpy.data.materials.new(name)
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	t = m.node_tree.nodes.new("ShaderNodeTexImage")
	t.image = image
	m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
	b.inputs["Metallic"].default_value = metal
	b.inputs["Roughness"].default_value = rough
	_mats[name] = True
	return m


def iron_mats():
	if not bpy.data.materials.get("gear_iron"):
		_mat("gear_iron", _iron_png("dark", 1.0, 0.55), 0.55, 0.62)
		_mat("gear_iron_worn", _iron_png("worn", 1.9, 0.1), 0.75, 0.38)
	return bpy.data.materials["gear_iron"], bpy.data.materials["gear_iron_worn"]


# ---------------------------------------------------------------- shape helpers

def _ring(c, T, up, a, b, n, ex=2.0, grooves=0, gdepth=0.0, jit=0.0, rng=None):
	"""A cross-section round point c, facing T: a superellipse a across and b along `up` (ex 2 = an oval, higher =
	squarer), with `grooves` shallow grooves round it, each point nudged up to jit (hand-made wobble)."""
	T = np.asarray(T, float) / np.linalg.norm(T)
	N = np.asarray(up, float) - np.dot(up, T) * T
	if np.linalg.norm(N) < 1e-6:  # `up` runs along the part: any square-on direction will do
		alt = np.array((1.0, 0, 0)) if abs(T[0]) < 0.9 else np.array((0, 1.0, 0))
		N = alt - np.dot(alt, T) * T
	N /= np.linalg.norm(N)
	B = np.cross(T, N)
	pts = []
	for k in range(n):
		th = 2 * math.pi * k / n
		cs, sn = math.cos(th), math.sin(th)
		x = math.copysign(abs(cs) ** (2 / ex), cs)
		y = math.copysign(abs(sn) ** (2 / ex), sn)
		g = 1.0 - gdepth * (0.5 - 0.5 * math.cos(grooves * th)) if grooves else 1.0
		j = (1 + rng.uniform(-jit, jit) / max(min(a, b), 1e-4)) if jit else 1.0
		pts.append(np.asarray(c) + B * (x * a * g * j) + N * (y * b * g * j))
	return pts


def sweep(P, rads, up, n=12, ex=2.0, grooves=0, gdepth=0.0, jit=0.0, seed=0):
	"""Rings along a path P (points), rads[i] = (a, b) half-sizes. Returns the rings and the length to each ring."""
	P = np.asarray(P, float)
	rng = random.Random(seed)
	rings, s = [], [0.0]
	for i in range(len(P)):
		T = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]
		a, b = rads[i]
		rings.append(_ring(P[i], T, up, a, b, n, ex, grooves, gdepth, jit, rng))
		if i:
			s.append(s[-1] + float(np.linalg.norm(P[i] - P[i - 1])))
	return rings, s


def solid(name, rings, mats, v_of_ring, u_scale=1.0, fmat=None, smooth=True, caps=True):
	"""A closed part through rings (same point count). UV: u round the ring (0..u_scale), v = v_of_ring[i];
	fmat(i, k) picks the material of the side face from ring i to i+1, point k."""
	n = len(rings[0])
	bm = bmesh.new()
	vs = [[bm.verts.new(tuple(map(float, p))) for p in r] for r in rings]
	uv = bm.loops.layers.uv.new("UVMap")
	faces = []
	for i in range(len(rings) - 1):
		for k in range(n):
			k2 = (k + 1) % n
			f = bm.faces.new((vs[i][k], vs[i][k2], vs[i + 1][k2], vs[i + 1][k]))
			f.material_index = fmat(i, k) if fmat else 0
			f.smooth = smooth
			uvs = ((k, i), (k + 1, i), (k + 1, i + 1), (k, i + 1))
			for lp, (kk, ii) in zip(f.loops, uvs):
				lp[uv].uv = (kk / n * u_scale, v_of_ring[ii])
			faces.append(f)
	if caps:
		for i, rev in ((0, True), (len(rings) - 1, False)):
			ring = vs[i][::-1] if rev else vs[i]
			f = bm.faces.new(ring)
			f.material_index = fmat(max(0, i - 1), 0) if fmat else 0
			f.smooth = False
			for lp in f.loops:
				lp[uv].uv = (0.5 + 0.0 * lp.vert.co.x, v_of_ring[i])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	me = bpy.data.meshes.new(name)
	bm.to_mesh(me)
	bm.free()
	for m in mats:
		me.materials.append(m)
	if smooth:
		me.set_sharp_from_angle(angle=math.radians(50))
	o = bpy.data.objects.new(name, me)
	bpy.context.collection.objects.link(o)
	return o


def lathe(name, prof, c, A, mats, n=12, ex=2.0, up=(1, 0, 0), tile=0.2, jit=0.0, seed=0, fmat=None):
	"""A round part along axis A from c: prof = [(h, r), ...]."""
	A = np.asarray(A, float)
	P = [np.asarray(c) + h * A for h, _ in prof]
	rings, s = sweep(P, [(max(r, MIN_T), max(r, MIN_T)) for _, r in prof], up, n, ex, jit=jit, seed=seed)
	rings = [[np.asarray(c) + h * A + (p - (np.asarray(c) + h * A)) for p in r] for r, (h, _) in zip(rings, prof)]
	return solid(name, rings, mats, [h / tile for h, _ in prof], 2 * math.pi * max(r for _, r in prof) / tile, fmat)


# ---------------------------------------------------------------- the pick

def pick(kind, wood, leather):
	"""The Lost Miner's pickaxe (a point and a chisel) or the Foreman's heavy two-point pick. Returns the parts."""
	# F1362, the Foreman's "boss_pick": longer and thicker still, ONE long heavy point; the other end a square hammer
	# block (he breaks rock and bones with it), an iron spike on top, an iron-shod butt with a spike
	boss = kind == "boss_pick"
	big = kind in ("big_pick", "boss_pick")
	iron, worn = iron_mats()
	L = 1.5 if boss else 1.35 if big else 1.0
	r = 0.052 if boss else 0.05 if big else 0.036
	hy = L - 0.25
	parts = []
	# the haft: oak, a little bent, a swollen butt, thicker under the head; its top shows through the eye with a wedge
	y0, y1 = -0.2, hy + (0.084 if big else 0.067)  # (the top just shows through the eye)
	ys = np.linspace(y0, y1, 22)
	P, R = [], []
	for y in ys:
		s = (y - y0) / (y1 - y0)
		P.append((0.012 * math.sin(math.pi * s) * (1.3 if big else 1.0), y, 0.006 * math.sin(2 * math.pi * s)))
		rr = r * (0.9 + 0.16 * s ** 1.5)
		if y < y0 + 0.05:  # the butt knob (rounded off at the very end)
			q = (y - y0) / 0.05
			rr = r * (0.85 + 0.45 * math.sin(math.pi * (0.25 + 0.75 * q)) ** 0.7) if q < 1 else rr
		R.append((rr, rr * 0.88))
	R[0] = (r * 0.55, r * 0.5)
	rings, s = sweep(P, R, (0, 0, 1), n=10, ex=2.4, jit=0.0012, seed=11)
	parts.append(solid("haft", rings, [wood], [v / 0.5 for v in s], 2 * math.pi * r / 0.5))
	# the leather wrap: a flat strap wound round the grip, its ends tucked into the wood
	turns, gy0, gy1 = 6 if big else 5, y0 + 0.07, y0 + (0.36 if big else 0.3)
	H = []
	for t in np.linspace(0, 1, 140):
		y = gy0 + (gy1 - gy0) * t
		s = (y - y0) / (y1 - y0)
		ang = 2 * math.pi * turns * t
		# follow the haft's squarish (superellipse) outline so the strap never lies flush in its skin (shimmer)
		se = (abs(math.cos(ang)) ** 2.4 + abs(math.sin(ang)) ** 2.4) ** (-1 / 2.4)
		rad = r * (0.9 + 0.16 * s ** 1.5) * se + 0.0012
		cx = 0.012 * math.sin(math.pi * s) * (1.3 if big else 1.0)
		cz = 0.006 * math.sin(2 * math.pi * s)
		H.append((cx + rad * math.cos(ang), y, cz + rad * 0.88 * math.sin(ang)))
	ends = [min(1, i / 6, (len(H) - 1 - i) / 6) for i in range(len(H))]
	rings, s = sweep(H, [(0.0045 * (0.4 + 0.6 * e), 0.017 * (0.5 + 0.5 * e)) for e in ends], (0, 1, 0), n=8, ex=3.0)
	parts.append(solid("wrap", rings, [leather], [v / 0.3 for v in s], 0.3))
	# two iron bands under the head (fat rings sunk into the haft)
	for k, y in enumerate((hy - 0.1, hy - 0.155)):
		rr = r * (0.9 + 0.16 * ((y - y0) / (y1 - y0)) ** 1.5)
		parts.append(lathe("band", [(-0.011, rr * 0.9), (-0.008, rr * 1.07), (0.008, rr * 1.07), (0.011, rr * 0.9)],
			(0.012 * math.sin(math.pi * (y - y0) / (y1 - y0)), y, 0), (0, 1, 0), [iron], n=12, ex=2.6, jit=0.001, seed=k))
	# the eye: a forged collar round the haft, lipped top and bottom
	eh = 0.075 if big else 0.06
	er = r * 1.55
	parts.append(lathe("eye", [(-eh, er * 0.88), (-eh * 0.8, er * 1.06), (-eh * 0.4, er * 0.97), (eh * 0.4, er * 0.97),
		(eh * 0.8, er * 1.06), (eh, er * 0.88)], (0.012 * math.sin(math.pi * (hy - y0) / (y1 - y0)), hy, 0), (0, 1, 0),
		[iron], n=12, ex=3.0, jit=0.0012, seed=3))
	parts[-1].scale = (1.0, 1.0, 1.22)  # (longer along the head than across it)
	# the wedge: an iron sliver across the haft's top
	wy = y1 - 0.006
	wr = r * 1.02
	if boss:  # the top spike (four-sided, over the haft's end) and the iron shoe and spike on the butt
		parts.append(lathe("topspike", [(-0.03, r * 1.12), (-0.012, r * 1.2), (0.0, r * 1.0), (0.05, r * 0.55), (0.1, r * 0.24), (0.125, MIN_T)],
			(0.0, y1, 0), (0, 1, 0), [iron, worn], n=8, ex=2.6, jit=0.001, seed=21, fmat=lambda i, k: 1 if i >= 3 else 0))
		parts.append(lathe("buttshoe", [(-0.075, r * 1.34), (-0.06, r * 1.52), (-0.02, r * 1.5), (0.0, r * 1.3), (0.02, r * 0.75), (0.055, r * 0.3), (0.075, MIN_T)],
			(0.0, y0, 0), (0, -1, 0), [iron, worn], n=10, ex=2.4, jit=0.001, seed=22, fmat=lambda i, k: 1 if i >= 4 else 0))
	else:
		parts.append(lathe("wedge", [(-0.004, MIN_T), (-0.003, wr * 0.9), (0.006, wr), (0.009, wr * 0.6)],
			(0.012 * math.sin(math.pi * (wy - y0) / (y1 - y0)) * 0.3, wy, 0), (0, 1, 0), [iron], n=8, ex=4.0))
		parts[-1].scale = (0.18, 1.0, 1.0)
	# the head: one forged bar curving down to its two ends (the Lost Miner's: a point and a chisel; the Foreman's two
	# heavy points), thickest at the eye, hammered (wobbly), the ends worn bright
	span = 0.66 if boss else 0.6 if big else 0.4
	curve = 0.24 if big else 0.2
	ma, mb = (0.05, 0.066) if boss else (0.042, 0.058) if big else (0.032, 0.044)  # half thickness (across the swing), half height at the eye
	span_n = 0.25 if boss else span  # (the hammer end is short)
	zs = np.concatenate([-span_n * (1 - np.linspace(0, 1, 13) ** 1.2), span * np.linspace(0, 1, 13)[1:] ** 1.2])
	P, R, T = [], [], []
	for z in zs:
		side = 1 if z > 0 else -1
		t = abs(z) / (span_n if side < 0 else span)
		hammer = boss and side < 0
		P.append((0.0, hy + 0.012 - (0.0 if hammer else curve * t ** 1.8 * span), z))
		chisel = not big and side < 0
		if hammer:  # a square block: a waist, then a wider beaten face
			k_ = 0.86 + 0.14 * abs(math.cos(math.pi * min(1.0, t / 0.72))) + 0.3 * max(0.0, (t - 0.72) / 0.28) ** 0.6
			a, b = ma * 1.05 * k_, mb * 0.9 * k_
		elif chisel:  # flattens out into a wide thin chisel
			a = ma * (1 - 0.55 * t) + 0.012 * t ** 3
			b = mb * (1 - t) ** 0.85 + MIN_T * t
		else:  # tapers to a four-sided point
			taper = (1 - t) ** (0.75 if big else 0.85)
			a = ma * taper * (1.0 + 0.15 * (t < 0.15)) + MIN_T * t
			b = mb * taper + MIN_T * t
		if t < 0.12:  # swells round the eye
			a, b = a * 1.12, b * 1.05
		R.append((a, b))
		T.append(t)
	rings, s = sweep(P, R, (0, 1, 0), n=8, ex=2.8, jit=0.0018, seed=7 if big else 5)
	if not big:  # nicks in the chisel edge: a few edge points pushed back
		rng = random.Random(1343)
		for i in range(2):
			for k in range(8):
				if rng.random() < 0.45:
					rings[i][k] = rings[i][k] + np.array((0, 0, rng.uniform(0.004, 0.009)))
	parts.append(solid("head", rings, [iron, worn], [v / 0.2 for v in s], 0.3,
		fmat=lambda i, k: 1 if max(T[i], T[min(i + 1, len(T) - 1)]) > 0.78 or (k in (1, 2) and T[i] > 0.55) else 0))
	if boss:  # a third iron band, lower on the haft
		y = hy - 0.36
		rr = r * (0.9 + 0.16 * ((y - y0) / (y1 - y0)) ** 1.5)
		parts.append(lathe("band", [(-0.014, rr * 0.9), (-0.01, rr * 1.09), (0.01, rr * 1.09), (0.014, rr * 0.9)],
			(0.012 * 1.3 * math.sin(math.pi * (y - y0) / (y1 - y0)), y, 0), (0, 1, 0), [iron], n=12, ex=2.6, jit=0.001, seed=9))
	if big:  # iron straps (langets) down the haft's front and back, with domed rivets
		for sd in (-1, 1):
			pts = [(0.012 * math.sin(math.pi * (y - y0) / (y1 - y0)) + sd * r * 0.93, y, 0)
				for y in np.linspace(hy - 0.3, hy - eh * 0.5, 8)]
			rings, s = sweep(pts, [(0.004 + 0.002 * (i == 0), 0.016 - 0.006 * (i == 0)) for i in range(8)], (0, 0, 1), n=8, ex=3.5, jit=0.0006)
			parts.append(solid("langet", rings, [iron], [v / 0.2 for v in s], 0.2))
			for y in (hy - 0.27, hy - 0.17):
				parts.append(lathe("rivet", [(-0.003, 0.007), (0.002, 0.0065), (0.005, 0.004), (0.006, MIN_T)],
					(pts[0][0] + sd * 0.002, y, 0), (sd, 0, 0), [worn], n=8, up=(0, 1, 0)))
	return parts


# ---------------------------------------------------------------- the Vault Captain's battle axe

def battle_axe(wood, leather, brass):
	"""F1362 (Dec 13, owner: "new axe + new shield"): the Vault Captain's one-handed battle axe. A short oak haft, a
	leather grip bound with brass wire, an iron knob on the butt; a forged eye with straps down the haft; a bearded
	blade on one side (head along +Z, like the picks), its crescent edge worn bright and nicked; a short spike behind.
	No glow anywhere. Returns the parts."""
	iron, worn = iron_mats()
	L, r = 0.98, 0.034
	hy = L - 0.2
	y0, y1 = -0.2, hy + 0.062
	parts = []

	def cx(y):  # the haft's slight bend
		return 0.008 * math.sin(math.pi * (y - y0) / (y1 - y0))

	def rad(y):
		return r * (0.92 + 0.14 * ((y - y0) / (y1 - y0)) ** 1.5)
	ys = np.linspace(y0, y1, 20)
	rings, s = sweep([(cx(y), y, 0.0) for y in ys], [(rad(y), rad(y) * 0.86) for y in ys], (0, 0, 1), n=10, ex=2.4, jit=0.0012, seed=31)
	parts.append(solid("haft", rings, [wood], [v / 0.5 for v in s], 2 * math.pi * r / 0.5))
	# the grip: a leather sleeve 4 mm proud of the oak, three rings of brass wire round it
	g0, g1 = y0 + 0.05, y0 + 0.31
	rr = rad(g0)
	parts.append(lathe("grip", [(-0.004, rr * 0.9), (0.006, rr * 1.13), (g1 - g0 - 0.006, rr * 1.15), (g1 - g0 + 0.004, rr * 0.9)],
		(cx(g0), g0, 0), (0, 1, 0), [leather], n=10, ex=2.4, jit=0.0012, seed=32, tile=0.3))
	for y in (g0 + 0.03, g0 + 0.13, g0 + 0.23):
		parts.append(lathe("gripwire", [(-0.005, rr * 1.08), (-0.003, rr * 1.24), (0.003, rr * 1.24), (0.005, rr * 1.08)],
			(cx(y), y, 0), (0, 1, 0), [brass], n=10, ex=2.2, jit=0.0008, seed=int(y * 100)))
	# the butt: a heavy iron knob
	parts.append(lathe("pommel", [(-0.014, r * 0.85), (0.0, r * 1.38), (0.024, r * 1.42), (0.044, r * 0.95), (0.056, MIN_T)],
		(0.0, y0 + 0.012, 0), (0, -1, 0), [iron, worn], n=10, ex=2.6, jit=0.001, seed=34, fmat=lambda i, k: 1 if i >= 2 else 0))
	# the eye: a forged collar round the haft, lipped top and bottom, longer along the head than across it
	eh, er = 0.062, r * 1.62
	parts.append(lathe("eye", [(-eh, er * 0.88), (-eh * 0.8, er * 1.06), (-eh * 0.4, er * 0.97), (eh * 0.4, er * 0.97),
		(eh * 0.8, er * 1.06), (eh, er * 0.88)], (cx(hy), hy, 0), (0, 1, 0), [iron], n=12, ex=3.0, jit=0.0012, seed=35))
	parts[-1].scale = (1.0, 1.0, 1.25)
	parts.append(lathe("topcap", [(-0.018, rad(y1) * 1.12), (0.0, rad(y1) * 1.18), (0.018, rad(y1) * 0.8), (0.034, MIN_T)],
		(cx(y1), y1 - 0.004, 0), (0, 1, 0), [iron], n=8, ex=2.6, jit=0.0008, seed=36))
	# iron straps down the haft's two sides under the eye, two rivets each
	for sd in (-1, 1):
		pts = [(cx(y) + sd * rad(y) * 0.93, y, 0) for y in np.linspace(hy - 0.24, hy - eh * 0.5, 8)]
		rings, s = sweep(pts, [(0.004 + 0.002 * (i == 0), 0.015 - 0.005 * (i == 0)) for i in range(8)], (0, 0, 1), n=8, ex=3.5, jit=0.0006)
		parts.append(solid("langet", rings, [iron], [v / 0.2 for v in s], 0.2))
		for y in (hy - 0.21, hy - 0.13):
			parts.append(lathe("rivet", [(-0.003, 0.0065), (0.002, 0.006), (0.0045, 0.0038), (0.0055, MIN_T)],
				(pts[0][0] + sd * 0.002, y, 0), (sd, 0, 0), [brass], n=8, up=(0, 1, 0)))
	# the blade (+Z): thick at the eye, flaring tall and thin, its lower horn (the beard) hanging down; the edge bowed
	# out in a crescent, worn bright, with a few nicks
	BL = 0.27
	zs = np.linspace(0.0, BL, 15)
	P, R, T = [], [], []
	for z in zs:
		t = z / BL
		P.append((0.0, hy + 0.008 + 0.012 * t - 0.05 * t ** 2, z))
		a = 0.03 * (1 - t) ** 0.9 + MIN_T * 1.4
		b = 0.05 + 0.125 * t ** 1.6
		if t < 0.12:
			a, b = a * 1.15, b * 1.05
		R.append((a, b))
		T.append(t)
	rings, s = sweep(P, R, (0, 1, 0), n=12, ex=3.0, jit=0.0015, seed=37)
	rng = random.Random(1362)
	for i, t in enumerate(T):
		if t > 0.5:
			for k in range(len(rings[i])):
				yr = (rings[i][k][1] - P[i][1]) / R[i][1]
				rings[i][k] = rings[i][k] + np.array((0, 0, 0.055 * ((t - 0.5) / 0.5) ** 1.5 * (1 - min(1.0, yr * yr))))
	for k in range(len(rings[-1])):  # nicks in the edge
		if rng.random() < 0.3:
			for i in (-1, -2):
				rings[i][k] = rings[i][k] - np.array((0, 0, rng.uniform(0.004, 0.008)))
	parts.append(solid("blade", rings, [iron, worn], [v / 0.2 for v in s], 0.3,
		fmat=lambda i, k: 1 if T[min(i + 1, len(T) - 1)] > 0.84 else 0))
	# two brass rivets through the blade near the eye (one dome each face)
	for sd in (-1, 1):
		i = 3
		parts.append(lathe("bladerivet", [(-0.003, 0.009), (0.002, 0.0085), (0.006, 0.005), (0.0075, MIN_T)],
			(sd * (R[i][0] * 0.97), P[i][1], zs[i]), (sd, 0, 0), [brass], n=8, up=(0, 1, 0)))
	# the back spike (-Z): short, four-sided, curving a little down
	zs = np.linspace(0.0, -0.13, 9)
	P, R = [], []
	for z in zs:
		t = -z / 0.13
		P.append((0.0, hy + 0.01 - 0.03 * t ** 2, z))
		R.append((0.026 * (1 - t) ** 0.8 + MIN_T, 0.034 * (1 - t) ** 0.8 + MIN_T))
	rings, s = sweep(P, R, (0, 1, 0), n=8, ex=2.6, jit=0.0012, seed=38)
	parts.append(solid("spike", rings, [iron, worn], [v / 0.2 for v in s], 0.3, fmat=lambda i, k: 1 if i >= 6 else 0))
	return parts


# ---------------------------------------------------------------- the shovel

def shovel_z(x, y):
	"""The Tunnel Rat's shovel blade: how far its middle sheet sits off the handle's line at (x, y): dished across,
	scooped forward toward the tip."""
	t = max(0.0, min(1.0, (y - 0.74) / 0.36))
	fade = min(1.0, t * 3.0)
	fade = fade * fade * (3 - 2 * fade)
	return -0.024 * (1 - min(1.0, abs(x) / 0.135) ** 2) * fade + 0.03 * t * t


def shovel(wood, twine, goo=None):
	"""The Tunnel Rat's little shovel (F1362, owner: "improve his small body and shovel"): a crooked oak handle with a
	knot in it, a cross grip lashed on at the butt, twine round the grip, an iron socket held by two riveted straps, and
	a dished spade blade, chipped along its edge with a bite out of one side. goo = the Bone Rot's glowing poison slime
	(F1107) smeared on the blade's end. Along +Y, the hand at 0, the blade's faces look along +Z and -Z. Returns the parts."""
	iron, worn = iron_mats()
	rng = random.Random(1362)
	r = 0.027
	y0, y1 = -0.2, 0.74
	parts = []

	def cx(y):
		s = (y - y0) / (y1 - y0)
		return 0.014 * math.sin(math.pi * s) - 0.006 * math.sin(3 * math.pi * s)

	def cz(y):
		return 0.007 * math.sin(2 * math.pi * (y - y0) / (y1 - y0))

	def rad(y):
		s = (y - y0) / (y1 - y0)
		return r * (1.0 + 0.1 * s + 0.32 * math.exp(-((s - 0.47) / 0.035) ** 2))  # (the knot)
	ys = np.linspace(y0, y1, 26)
	rings, s = sweep([(cx(y), y, cz(y)) for y in ys], [(rad(y), rad(y) * 0.88) for y in ys], (0, 0, 1), n=10, ex=2.4, jit=0.0012, seed=21)
	parts.append(solid("haft", rings, [wood], [v / 0.5 for v in s], 2 * math.pi * r / 0.5))
	# the cross grip: a short bar across the butt, bowed, fat at both ends; the handle's end sits inside it
	xs = np.linspace(-0.095, 0.095, 11)
	P = [(x + cx(y0), y0 + 0.004 - 0.018 * (x / 0.095) ** 2, cz(y0)) for x in xs]
	R = [(0.024 * (0.8 + 0.3 * abs(x / 0.095) ** 2) * (0.6 if abs(x) > 0.09 else 1), 0.022 * (0.8 + 0.3 * abs(x / 0.095) ** 2) * (0.6 if abs(x) > 0.09 else 1)) for x in xs]
	rings, s = sweep(P, R, (0, 0, 1), n=9, ex=2.4, jit=0.0012, seed=22)
	parts.append(solid("grip_bar", rings, [wood], [v / 0.5 for v in s], 2 * math.pi * 0.024 / 0.5))
	# twine: a flat band wound round the handle where the hand holds it, and a tight lashing under the cross grip
	for gy0, gy1, turns, w in ((-0.1, 0.12, 7, 0.0145), (-0.172, -0.13, 3, 0.008)):
		H = []
		for t in np.linspace(0, 1, 110):
			y = gy0 + (gy1 - gy0) * t
			ang = 2 * math.pi * turns * t
			se = (abs(math.cos(ang)) ** 2.4 + abs(math.sin(ang)) ** 2.4) ** (-1 / 2.4)
			rr = rad(y) * se + 0.0012
			H.append((cx(y) + rr * math.cos(ang), y, cz(y) + rr * 0.88 * math.sin(ang)))
		ends = [min(1, i / 6, (len(H) - 1 - i) / 6) for i in range(len(H))]
		rings, s = sweep(H, [(0.004 * (0.4 + 0.6 * e), w * (0.5 + 0.5 * e)) for e in ends], (0, 1, 0), n=8, ex=3.0)
		parts.append(solid("wrap", rings, [twine], [v / 0.3 for v in s], 0.3))
	# the iron socket: a sleeve round the handle's top, flattening out into the blade's neck
	sy = np.linspace(0.6, 0.8, 9)
	P, R = [], []
	for y in sy:
		t = (y - 0.6) / 0.2
		P.append((cx(min(y, y1)) * (1 - t), y, cz(min(y, y1)) * (1 - t) + shovel_z(0, y)))
		R.append((rad(min(y, y1)) * 1.3 * (1 + 0.5 * t ** 2), rad(min(y, y1)) * 1.3 * (1 - 0.62 * t ** 1.5)))
	R[0] = (R[0][0] * 0.9, R[0][1] * 0.9)
	rings, s = sweep(P, R, (0, 0, 1), n=10, ex=2.6, jit=0.001, seed=23)
	parts.append(solid("socket", rings, [iron], [v / 0.2 for v in s], 0.3))
	parts.append(lathe("socket_lip", [(-0.008, rad(0.6) * 1.2), (-0.005, rad(0.6) * 1.46), (0.005, rad(0.6) * 1.46), (0.008, rad(0.6) * 1.2)],
		(cx(0.6), 0.6, cz(0.6)), (0, 1, 0), [iron], n=10, ex=2.6, jit=0.001, seed=24))
	# two straps down the handle's front and back, a domed rivet in each
	for sd in (-1, 1):
		pts = [(cx(y), y, cz(y) + sd * rad(y) * 0.88 * 0.95) for y in np.linspace(0.46, 0.61, 7)]
		rings, s = sweep(pts, [(0.012 - 0.005 * (i == 0), 0.004 + 0.001 * (i == 0)) for i in range(7)], (0, 0, 1), n=8, ex=3.5, jit=0.0006)
		parts.append(solid("langet", rings, [iron], [v / 0.2 for v in s], 0.2))
		for y in (0.49, 0.56):
			parts.append(lathe("rivet", [(-0.003, 0.007), (0.002, 0.0065), (0.005, 0.004), (0.006, MIN_T)],
				(cx(y), y, cz(y) + sd * (rad(y) * 0.88 * 0.95 + 0.003)), (0, 0, sd), [worn], n=8, up=(0, 1, 0)))
	# the blade: narrow at the neck, square shoulders (turned-over steps for the boot), rounding to a blunt worn point
	by = np.concatenate([np.linspace(0.75, 0.82, 5), np.linspace(0.85, 1.0, 9), np.linspace(1.02, 1.1, 7)])
	P, R, T = [], [], []
	for y in by:
		t = (y - 0.75) / 0.35
		if y < 0.82:
			q = (y - 0.75) / 0.07
			a = 0.04 + 0.095 * (q * q * (3 - 2 * q))
		else:
			q = max(0.0, (y - 0.94) / 0.16)
			a = 0.135 * math.sqrt(max(0.0, 1 - q ** 2.4)) + 0.004
		a *= 1 - 0.07 * rng.random() * (t > 0.55)  # (a ragged outline toward the tip)
		b = 0.0095 * (1 - 0.6 * t ** 2) + 0.0015
		P.append((0.0, y, 0.0))
		R.append((a, b))
		T.append(t)
	rings, s = sweep(P, R, (0, 0, 1), n=18, ex=4.0, jit=0.0012, seed=25)
	for i, ring in enumerate(rings):  # dish it, knock a bite out of one side and nicks out of the tip
		for k in range(len(ring)):
			x, y, z = ring[k]
			bite = 0.045 * math.exp(-((y - 0.955) / 0.022) ** 2) * (x > 0.05) + 0.02 * math.exp(-((y - 0.89) / 0.012) ** 2) * (x < -0.07)
			x -= math.copysign(bite, x) * min(1.0, abs(x) / 0.1)
			if T[i] > 0.86 and rng.random() < 0.5:
				y -= rng.uniform(0.004, 0.012)
			ring[k] = np.array((x, y, z + shovel_z(x, y)))
	parts.append(solid("blade", rings, [iron, worn], [v / 0.2 for v in s], 0.3,
		fmat=lambda i, k: 1 if T[min(i + 1, len(T) - 1)] > 0.8 or (T[i] > 0.3 and k % 9 in (0, 8)) else 0))
	# the shoulders' turned-over steps: a fat rolled lip along each top edge
	for sd in (-1, 1):
		pts = [(sd * x, 0.822, shovel_z(x, 0.822)) for x in np.linspace(0.05, 0.128, 5)]
		rings, s = sweep(pts, [(0.009, 0.009)] * 4 + [(0.006, 0.006)], (0, 0, 1), n=7, ex=2.2, jit=0.0008, seed=26)
		parts.append(solid("step", rings, [iron], [v / 0.2 for v in s], 0.2))
	if goo is not None:
		# F1107 (owner, Dec 2): the Bone Rots poison you: glowing green slime on both faces, thick at the cutting edge,
		# drips running back down the blade (blobs sunk half into the iron: no flicker)
		grng = random.Random(1107)

		def face(x, y, sd):
			t = (y - 0.75) / 0.35
			return shovel_z(x, y) + sd * (0.0095 * (1 - 0.6 * t ** 2) + 0.0015)

		def blob(loc, scale):
			bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=loc)
			o = bpy.context.active_object
			o.scale = scale
			o.data.materials.append(goo)
			bpy.ops.object.shade_smooth()
			o.name = "goo"
			parts.append(o)
		for sd in (1, -1):
			for k in range(6):  # the edge band
				x = -0.085 + 0.034 * k + grng.uniform(-0.01, 0.01)
				rr = grng.uniform(0.02, 0.03)
				y = 1.085 - 0.9 * abs(x) ** 1.6 * 3.0 - grng.uniform(0.012, 0.03)
				blob((x, y, face(x, y, sd) + sd * rr * 0.06), (rr * 1.3, rr, rr * 0.42))
			for x in ((-0.07, 0.0, 0.065) if sd > 0 else (-0.035, 0.045)):  # drips: long thin runs, a fat drop at the end
				ln = grng.uniform(0.08, 0.15)
				ym = 1.035 - ln / 2
				blob((x, ym, face(x, ym, sd) + sd * 0.001), (0.01, ln / 2, 0.0065))
				ye = 1.035 - ln
				blob((x, ye, face(x, ye, sd) + sd * 0.002), (0.018, 0.022, 0.01))
	return parts


# ---------------------------------------------------------------- the beard

def beard(jaw_lo, front, top, width, length, k, rgb, tag, tache_in=0.0, seed=0, old=False):
	"""A dwarf beard in the body's rest space (front -Y, up +Z): a solid mass under the jaw, wavy tapering locks over
	it (longest in the middle), and a droopy moustache resting on its top. Returns the parts."""
	if old:
		tag += "_old"
	m = bpy.data.materials.get(f"gear_beard_{tag}") or _mat(f"gear_beard_{tag}", _strand_png(tag, rgb, 4, old), 0.0, 0.9)
	rng = random.Random(seed)
	scruff = random.Random(seed + 77)  # (its own dice, so the other miners' beards stay as they are)
	parts = []
	# the mass: from under the jaw down a third of the beard, its front rounding over the chest
	back = jaw_lo.y + 0.17 * k
	P, R = [], []
	for i, s in enumerate(np.linspace(0, 1, 8)):
		z = top + 0.03 * k - s * length * 0.5
		d = (back - front) * (1 - 0.45 * s) / 2 + 0.006
		P.append((0.0, front + d - 0.004 * k, z))
		R.append((width * 0.5 * (1 - 0.3 * s ** 1.4) + 0.002, d))
	R[0] = (R[0][0] * 0.7, R[0][1] * 0.6)
	R[-1] = (R[-1][0] * 0.55, R[-1][1] * 0.5)
	rings, s = sweep(P, R, (0, -1, 0), n=20, ex=2.2, grooves=4, gdepth=0.05, jit=0.0015, seed=seed)
	parts.append(solid("beard_mass", rings, [m], [0.1 + 0.4 * v / max(s) for v in s], 1.0))
	# the locks, two rows, each lock at its own depth (no two surfaces in one place). The back row: long wavy locks that
	# gather and twist into three clumps (the middle one longest). The front row: short locks over the roots, curling out.
	n = 7 if width < 0.5 else 9
	rows = [(n, 1.0, 0.0), (n - 2, 0.42, -0.022 * width / 0.45)]
	for row, (cnt, lfac, dy) in enumerate(rows):
		lw = width / cnt * (1.3 if row == 0 else 1.15)
		for i in range(cnt):
			t = i / (cnt - 1) - 0.5
			clump = -1 if t < -0.17 else 1 if t > 0.17 else 0
			ln = length * lfac * ((1.0 if clump == 0 else 0.8) - 0.12 * abs(t)) * rng.uniform(0.88, 1.04)
			if old and row == 0 and clump != 0:  # uneven, broken-off side locks (only ever shorter; the middle clump and the short front row stay: changed, they met each other, shimmer)
				ln *= scruff.uniform(0.6, 1.0)
			x0 = t * width * (0.86 if row == 0 else 0.78)
			# (a clump stays a little spread: two locks gathering to one point met tip to tip, shimmer)
			xt = clump * width * 0.3 + t * width * 0.14 if row == 0 else x0 * 1.35
			z0 = top - (0.0 if row == 0 else 0.012) - abs(t) * 0.05 * width
			y0 = front + 0.012 + 0.007 * (i % 2) + dy - 0.006 * (1 - 2 * abs(t))
			ph = rng.uniform(0, math.pi * 2)
			amp = width * (0.05 if row == 0 else 0.03) * (1.2 if old and clump != 0 else 1.0)
			P, R = [], []
			for s_ in np.linspace(0, 1, 14):
				gather = s_ ** 1.4
				x = x0 + (xt - x0) * gather + amp * math.sin(2.2 * math.pi * s_ + ph) * math.sin(math.pi * s_)
				if row == 1:
					x += math.copysign(1, t or 1) * width * 0.06 * s_ ** 3  # curls out
				y = y0 - width * (0.06 * min(1.0, s_ * 2.5) * (1 if row == 0 else 0.6) + 0.1 * s_ ** 1.5)  # (forward all the way down: the hunched Rat's tips went into his poncho)
				P.append((x, y, z0 - ln * s_))
				taper = (1 - s_ ** 2.4) * (1 + 0.15 * math.sin(math.pi * s_))
				R.append((lw * 0.5 * taper + MIN_T, lw * 0.3 * taper + MIN_T))
			rings, sl = sweep(P, R, (0, -1, 0), n=10, ex=2.2, grooves=4, gdepth=0.16, jit=0.001, seed=seed + i + 20 * row)
			parts.append(solid("beard_lock", rings, [m], [v / max(sl) for v in sl], 1.0))
	# the moustache: two thick locks from under the nose, out and drooping down past the mouth onto the beard
	mw = width * 0.5
	for sd in (-1, 1):
		P, R = [], []
		for s_ in np.linspace(0, 1, 12):
			x = sd * (0.01 + mw * math.sin(math.pi / 2 * min(1, s_ * 1.3)))
			z = top + 0.05 * width - 0.45 * width * s_ ** 2.0
			y = front - 0.03 * width + tache_in - 0.04 * width * math.sin(math.pi * s_)
			# the two halves overlap under the nose: one sits a little in front and higher, so their skins never meet (shimmer)
			y -= 0.006 * (1 + sd) * (1 - s_)
			z += 0.004 * (1 + sd) * (1 - s_)
			P.append((x, y, z))
			taper = (1 - s_ ** 2.0) * (0.75 + 0.25 * math.sin(math.pi * min(1, s_ + 0.3)))
			R.append((0.085 * width * taper + MIN_T, 0.06 * width * taper + MIN_T))
		rings, sl = sweep(P, R, (0, -1, 0), n=10, ex=2.2, grooves=4, gdepth=0.14, jit=0.0008, seed=seed + 40 + sd)
		parts.append(solid("moustache", rings, [m], [0.1 + 0.9 * v / max(sl) for v in sl], 1.0))
	return parts
