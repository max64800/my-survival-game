# The copper and bronze weapons, rebuilt like the plate armour (F941, Claude, Dec 10, 2026). Owner, Nov 27: "we will
# need to do the same process for weapons", in the armour's own
# materials (copper_plate_armor.py): copper = the hammered copper picture with near-black matte edges and copper rivets;
# bronze = the hammered bronze picture with dark green patina edges, raised knot bands and knot medallions (real raised
# metal from the armour's height pictures, tools/art/heights). Round 2 (owner, Dec 10): sharp, longer, real-looking
# and darker; bronze gets its own finer designs, not a recolour (see "the weapons" below).
# Same layout and size as the old ones (items_tools.py), so hands and swings stay where they are: grip end at the
# origin, handle along +Z (Godot +Y), flat side facing -Y.
#   sword_copper sword_bronze mace_copper mace_bronze spear_copper spear_bronze shield_copper shield_bronze
#   axe_2h_copper axe_2h_bronze mace_2h_copper mace_2h_bronze crossbow_copper crossbow_bronze
#
#   blender --background --factory-startup --python tools/asset_forge/builds/metal_weapons.py -- [id ...] [game=1]
#
# Writes journey/3d/f941_weapons/<id>.glb + .png (the owner's review page); game=1 writes assets/models/items/ instead.
import math
import shutil
import sys
import tempfile
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402

GAME = Path(__file__).resolve().parents[3]
TEXD = GAME / "assets" / "textures" / "armor"
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = GAME / "assets" / "models" / "items" if "game=1" in ARGS else GAME / "journey" / "3d" / "f941_weapons"
TILE = 0.16  # metres one hammered picture covers (armour: 0.22; finer on small weapons, 0.22 read as scales)
KNOT_W, KNOT_LIFT, KNOT_DEPTH = 0.022, 0.002, 0.0035  # knot band width; cuts 2 mm off the metal (shimmer check: 1.5)
MED_LIFT, MED_DEPTH = 0.002, 0.0045


def _heights(name):
	img = bpy.data.images.load(str(GAME / "tools" / "art" / "heights" / f"{name}.png"))
	a = np.empty(len(img.pixels), np.float32)
	img.pixels.foreach_get(a)
	return a.reshape(img.size[1], img.size[0], 4)[::-1, :, 0].copy()  # (row 0 = top of the picture)


KNOT_H, MEDAL_H = _heights("bronze_knot_height"), _heights("bronze_medal_height")


def _hammered(metal):
	"""The armour's hammered picture, made the same way: copper 20% darker, a few patina specks in the deepest dents."""
	img = bpy.data.images.load(str(TEXD / f"{metal}_hammered_col.png"))
	px = np.empty(len(img.pixels), np.float32)
	img.pixels.foreach_get(px)
	px = px.reshape(-1, 4)
	px[:, :3] *= 0.3 if metal == "copper" else 0.32  # (owner Dec 10 "too bright", Dec 11 "darker, childish", "30% darker")
	lum = px[:, :3].mean(1)
	pat = (lum < np.percentile(lum, 5)) & (np.random.default_rng(14).random(len(lum)) < (0.55 if metal == "copper" else 0.3))
	px[pat, :3] = px[pat, :3] * 0.45 + np.array([0.09, 0.2, 0.14]) * 0.55
	_grime(px, img.size[0], 3, 0.35 if metal == "copper" else 0.7)  # (owner Dec 11: "more worn")
	img.pixels.foreach_set(px.ravel())
	out = Path(tempfile.gettempdir()) / f"f941_{metal}_hammered_col.png"
	img.filepath_raw, img.file_format = str(out), "PNG"
	img.save()
	return out


def _lowfreq(rng, n, size):
	"""Soft blotchy noise 0..1: an n x n random grid, smoothly stretched to size x size."""
	g = rng.random((n + 1, n + 1))
	t = np.linspace(0, n, size, endpoint=False)
	i, f = t.astype(int), t % 1
	f = f * f * (3 - 2 * f)
	a = g[i][:, i] * (1 - f)[None, :] + g[i][:, i + 1] * f[None, :]
	b = g[i + 1][:, i] * (1 - f)[None, :] + g[i + 1][:, i + 1] * f[None, :]
	return a * (1 - f)[:, None] + b * f[:, None]


def _grime(px, size, seed, patina):
	"""Wear on a picture (px: size*size x 4): dark dirt blotches, a few greenish stains, fine pits."""
	rng = np.random.default_rng(seed)
	dirt = (0.5 + 0.5 * _lowfreq(rng, 6, size) * 0.6 + 0.5 * _lowfreq(rng, 23, size) * 0.4).ravel()
	px[:, :3] *= np.clip(dirt, 0.45, 1.0)[:, None]
	stain = np.clip((_lowfreq(rng, 9, size).ravel() - 0.68) * 4, 0, 1)[:, None] * patina
	px[:, :3] = px[:, :3] * (1 - stain) + np.array([0.08, 0.15, 0.11]) * stain
	pits = rng.random(len(px)) < 0.004
	px[pits, :3] *= 0.35


def _blade_png(metal, bright=0.7, patina=0.15, tag="blade"):
	"""A ground blade picture: dark metal with long grind lines, light scratches, stains and pits. bright > 1 makes the
	freshly honed edge band."""
	size, rng = 1024, np.random.default_rng(41 if metal == "copper" else 42)
	base = np.array((0.42, 0.25, 0.16) if metal == "copper" else (0.44, 0.34, 0.19))
	streak = np.repeat(rng.random(size)[None, :], size, 0) * 0.12 + np.repeat(_lowfreq(rng, 40, size)[:1], size, 0) * 0.1
	img = np.ones((size, size, 4), np.float32)
	img[..., :3] = base * bright * (0.85 + streak - 0.11)[..., None]
	for _ in range(260):  # scratches: short thin bright lines
		x0, y0, ang, ln = rng.random() * size, rng.random() * size, rng.normal(0, 0.5), rng.integers(15, 120)
		t = np.arange(ln)
		xs, ys = ((x0 + t * np.cos(ang)) % size).astype(int), ((y0 + t * np.sin(ang)) % size).astype(int)
		img[ys, xs, :3] = np.minimum(img[ys, xs, :3] * 1.35, 1)
	px = img.reshape(-1, 4)
	_grime(px, size, 7, 0.0 if metal == "copper" else patina)  # (a big green camo read as "paper", owner Dec 11)
	im = bpy.data.images.new(f"f941_{metal}_{tag}_col", size, size)
	im.pixels.foreach_set(img.ravel())
	out = Path(tempfile.gettempdir()) / f"f941_{metal}_{tag}_col.png"
	im.filepath_raw, im.file_format = str(out), "PNG"
	im.save()
	return out


HAM = {m: _hammered(m) for m in ("copper", "bronze")}
BLADE = {m: _blade_png(m) for m in ("copper", "bronze")}
HONE = {m: _blade_png(m, 1.5, 0.0, "hone") for m in ("copper", "bronze")}


def _dark_png(path, f):
	"""A copy of a picture, f times as bright (owner Dec 11: every weapon darker)."""
	img = bpy.data.images.load(str(path))
	px = np.empty(len(img.pixels), np.float32)
	img.pixels.foreach_get(px)
	px = px.reshape(-1, 4)
	px[:, :3] *= f
	img.pixels.foreach_set(px.ravel())
	out = Path(tempfile.gettempdir()) / f"f941_dark_{Path(path).name}"
	img.filepath_raw, img.file_format = str(out), "PNG"
	img.save()
	return out


def sample(H, u, v):
	"""Bilinear height at picture coordinates u (wraps), v (0 = top row)."""
	h, w = H.shape
	x = (np.asarray(u, float) % 1.0) * w
	y = np.clip(np.asarray(v, float), 0, 1) * (h - 1)
	x0 = np.floor(x).astype(int) % w
	y0 = np.floor(y).astype(int)
	x1, y1 = (x0 + 1) % w, np.minimum(y0 + 1, h - 1)
	fx, fy = x - np.floor(x), y - y0
	return (H[y0, x0] * (1 - fx) + H[y0, x1] * fx) * (1 - fy) + (H[y1, x0] * (1 - fx) + H[y1, x1] * fx) * fy


def _mat(name, rgb, metal, rough, col=None, nrm=None, strength=1.0, tile=None):
	if name in kit._mats:
		return kit._mats[name]
	m = bpy.data.materials.new(name)
	m.use_nodes = True
	nt = m.node_tree
	b = nt.nodes["Principled BSDF"]
	b.inputs["Base Color"].default_value = (*rgb, 1)
	b.inputs["Metallic"].default_value = metal
	b.inputs["Roughness"].default_value = rough
	if col:
		t = nt.nodes.new("ShaderNodeTexImage")
		t.image = bpy.data.images.load(str(col), check_existing=True)
		nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
	if nrm:
		t = nt.nodes.new("ShaderNodeTexImage")
		t.image = bpy.data.images.load(str(nrm), check_existing=True)
		t.image.colorspace_settings.name = "Non-Color"
		nm = nt.nodes.new("ShaderNodeNormalMap")
		nm.inputs["Strength"].default_value = strength
		nt.links.new(t.outputs["Color"], nm.inputs["Color"])
		nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
	if tile:
		m["tile"] = tile  # (kit parts wrap it like paper on a box)
	kit._mats[name] = m
	return m


class Metal:
	"""One metal's materials (the armour's values): ham = the hammered body, edge = edges/bands, riv = rivets."""
	def __init__(self, m):
		self.name, self.bronze = m, m == "bronze"
		rgb = (0.86, 0.62, 0.32) if self.bronze else (0.75, 0.38, 0.2)
		self.ham = _mat(f"{m}_hammered", rgb, 0.7, 0.58, HAM[m], TEXD / f"{m}_hammered_nrm.png", 0.45, TILE)
		# blades: a worn ground-metal picture (owner Dec 11: plain colour "looks like plastic"), honed brighter at the edge
		self.blade = _mat(f"{m}_blade", rgb, 0.8, 0.5, BLADE[m], TEXD / f"{m}_hammered_nrm.png", 0.1, 0.5)
		self.hone = _mat(f"{m}_hone", rgb, 1.0, 0.32, HONE[m], TEXD / f"{m}_hammered_nrm.png", 0.05, 0.5)
		self.edge = (_mat("bronze_edge_patina", (0.012, 0.034, 0.022), 0.2, 0.85, tile=TILE) if self.bronze else
			_mat("copper_edge_dark", (0.035, 0.022, 0.015), 0.35, 0.8, tile=TILE))
		self.riv = (_mat("bronze_rivet", (0.02, 0.055, 0.036), 0.3, 0.7) if self.bronze else
			_mat("copper_rivet", (0.7, 0.3, 0.13), 0.72, 0.2))
		if self.bronze:
			self.knot = _mat("bronze_knot", (0.86, 0.62, 0.32), 0.7, 0.3, _dark_png(TEXD / "bronze_knot_col.png", 0.42), TEXD / "bronze_knot_nrm.png")
			self.medal = _mat("bronze_medal", (0.86, 0.62, 0.32), 0.7, 0.3, _dark_png(TEXD / "bronze_medal_col.png", 0.42), TEXD / "bronze_medal_nrm.png")


# ---------------------------------------------------------------- shape helpers

def mesh(name, V, F, mats, fmat=None, uv=None, closed=True, bevel=0.0, tile=TILE, smooth=False):
	"""A part from points and faces. mats: its materials; fmat: a material index per face; uv: one (u, v) per point
	(else wrapped like paper on a box). closed: a solid, its faces turned outward."""
	me = bpy.data.meshes.new(name)
	me.from_pydata([tuple(map(float, p)) for p in V], [], F)
	me.update()
	o = bpy.data.objects.new(name, me)
	bpy.context.collection.objects.link(o)
	for m in mats:
		me.materials.append(m)
	if fmat:
		for p, i in zip(me.polygons, fmat):
			p.material_index = i
	if closed:
		bm = bmesh.new()
		bm.from_mesh(me)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
		bm.to_mesh(me)
		bm.free()
	if uv is not None:
		lay = me.uv_layers.new(name="UVMap")
		for p in me.polygons:
			for li, vi in zip(p.loop_indices, p.vertices):
				lay.data[li].uv = tuple(map(float, uv[vi]))
	else:
		kit._uv_box(o, tile)
	for p in me.polygons:
		p.use_smooth = smooth
	if smooth:  # (round parts read round; corners sharper than 40 degrees stay crisp)
		me.set_sharp_from_angle(angle=math.radians(40))
	if bevel:
		b = o.modifiers.new("bevel", "BEVEL")
		b.width, b.segments, b.limit_method = bevel, 1, "ANGLE"
	return o


def loft(rings, mats, edge_faces=(), name="loft", smooth=True, tile=TILE, dark_rings=()):
	"""A solid through closed rings of points (same count each). edge_faces: side faces k (point k to k+1) that take
	material 1 (the sharpened edge); dark_rings: ring gaps i (ring i to i+1) that take material 1 all round."""
	n = len(rings[0])
	V = [p for r in rings for p in r]
	F, FM = [], []
	for i in range(len(rings) - 1):
		for k in range(n):
			a, b = i * n + k, i * n + (k + 1) % n
			F.append((a, b, b + n, a + n))
			FM.append(1 if k in edge_faces or i in dark_rings else 0)
	F += [tuple(range(n))[::-1], tuple(range((len(rings) - 1) * n, len(rings) * n))]
	FM += [0, 0]
	return mesh(name, V, F, mats, FM, tile=tile, smooth=smooth)


def lathe(prof, mats, c=(0, 0, 0), A=(0, 0, 1), U=(1, 0, 0), sides=16, sy=1.0, name="lathe", dark_rings=()):
	"""A round part turned from an outline prof = [(h, r), ...]: h along axis A from c, r out from it (sy squashes it
	into an oval). The outline runs from the axis back to the axis."""
	c, A, U = (np.array(v, float) for v in (c, A, U))
	V = np.cross(A, U)
	rings = []
	for h, r in prof:
		r = max(r, 0.0008)
		rings.append([tuple(c + h * A + r * math.cos(2 * math.pi * k / sides) * U + r * sy * math.sin(2 * math.pi * k / sides) * V)
			for k in range(sides)])
	return loft(rings, mats, (), name, dark_rings=dark_rings)


def ball(c, r, material, sides=14):
	return lathe([(-r * math.cos(a), r * math.sin(a)) for a in np.linspace(0, math.pi, 9)], [material], c, sides=sides, name="ball")


def sweep(pts, rads, mats, sides=14, up=(0, 1, 0), name="sweep"):
	"""A tube along a path: rads = (a, b) half-sizes per point: a across the path and up, b along up (an oval)."""
	P, up = np.array(pts, float), np.array(up, float)
	rings = []
	for i, p in enumerate(P):
		T = P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]
		T /= np.linalg.norm(T)
		N = up - np.dot(up, T) * T
		N /= np.linalg.norm(N)
		B = np.cross(T, N)
		a, b = rads[i]
		rings.append([tuple(p + math.cos(2 * math.pi * k / sides) * a * B + math.sin(2 * math.pi * k / sides) * b * N)
			for k in range(sides)])
	return loft(rings, mats, (), name)


def lens(u):
	return 1 - u ** 1.7


def ribbed(u):
	"""A thin leaf blade with a strong rounded spine down the middle (the bronze swords and spears)."""
	return 0.5 * (1 - u ** 1.4) + 0.5 * max(0.0, 1 - (u / 0.2) ** 2) ** 0.6


def blade_ring(w, t, te=0.0024, eb=0.007, prof=lens, fr=(1, 0.75, 0.5, 0.3, 0.16, 0.07)):
	"""A blade's cross-section (x = across, y = thickness): t thick in the middle, prof(u) shaping it (u = 0 in the
	middle, 1 at the edge), ground along each edge to a honed bevel eb wide and te thick: sharp (owner, Dec 10: "they're
	not sharp"), never a line (the shimmer check wants 1.5 mm)."""
	hw = w / 2
	eb = min(eb, hw * 0.4)
	xb = hw - eb
	xs = [xb * f for f in fr] + [0.0] + [-xb * f for f in reversed(fr)]
	top = [(x, max(te / 2 + 0.0004, t / 2 * prof(abs(x) / hw))) for x in xs]
	return [(hw, -te / 2), (hw, te / 2)] + top + [(-hw, te / 2), (-hw, -te / 2)] + [(x, -y) for x, y in reversed(top)]


def blade_z(M, stations, prof=lens, x0=0.0):
	"""A blade along +Z: stations (z, width, middle thickness). Its honed edges take the bright hone material."""
	rings = [[(x0 + x, y, z) for x, y in blade_ring(w, t, te=max(0.0018, min(0.0026, t * 0.6)), prof=prof)]
		for z, w, t in stations]
	m = (len(rings[0]) - 4) // 2
	return loft(rings, [M.blade, M.hone], (0, 1, m + 1, m + 2, m + 3, 2 * m + 3), "blade", tile=0.5)


def slab(axis, a0, a1, c0, c1, s0, s1, material, bevel=0.005):
	"""A block that changes size along one axis (as items_tools.fr). axis "x": c = (y, z), s = (thick y, tall z);
	axis "z": c = (x, y), s = (wide x, thick y)."""
	def ring(a, c, s):
		u, v = s[0] / 2, s[1] / 2
		if axis == "x":
			return [(a, c[0] - u, c[1] - v), (a, c[0] + u, c[1] - v), (a, c[0] + u, c[1] + v), (a, c[0] - u, c[1] + v)]
		return [(c[0] - u, c[1] - v, a), (c[0] + u, c[1] - v, a), (c[0] + u, c[1] + v, a), (c[0] - u, c[1] + v, a)]
	return mesh("slab", ring(a0, c0, s0) + ring(a1, c1, s1),
		[(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], [material], bevel=bevel)


def _relief(name, P, UV, nu, nv, mats, sink, want, wrap=False):
	"""A raised sheet (grid nv rows x nu columns, rows along v), solidified sink metres back into the part under it
	(its underside hidden inside; its rims take material 1, the edge colour). want: the way its first cell faces."""
	F = []
	for j in range(nv - 1):
		for i in range(nu - 1):
			a = j * nu + i
			F.append((a, a + 1, a + nu + 1, a + nu))
	if np.dot(np.cross(P[1] - P[0], P[nu] - P[0]), want) < 0:
		F = [f[::-1] for f in F]
	o = mesh(name, P, F, mats, uv=UV, closed=False)
	if wrap:  # (the seam's twin points join; UVs live on the corners, so the picture keeps its seam)
		bm = bmesh.new()
		bm.from_mesh(o.data)
		bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
		bm.to_mesh(o.data)
		bm.free()
	s = o.modifiers.new("solid", "SOLIDIFY")
	s.thickness, s.offset, s.material_offset_rim = sink, -1.0, 1
	return o


def knot_patch(M, c, U, V, N, length, width=KNOT_W):
	"""A flat raised knot band centred at c on a flat face (U along the band, V across, N out of the face)."""
	U, V, N, c = (np.array(a, float) for a in (U, V, N, c))
	if np.dot(np.cross(U, V), N) < 0:
		V = -V
	nu, nv = max(8, int(length / 0.0035)), 12
	s = np.linspace(-0.5, 0.5, nu)
	t = np.linspace(-0.5, 0.5, nv)
	k = max(1, round(length / (4 * width)))  # (one picture = 4 widths, whole repeats)
	u = (s + 0.5) * k
	v = t + 0.5
	h = sample(KNOT_H, u[None, :].repeat(nv, 0), v[:, None].repeat(nu, 1))
	P = c + s[None, :, None] * length * U + t[:, None, None] * width * V + (KNOT_LIFT + KNOT_DEPTH * h)[..., None] * N
	UV = np.stack(np.broadcast_arrays(u[None, :], 1 - v[:, None]), -1)
	return _relief("knot", P.reshape(-1, 3), UV.reshape(-1, 2), nu, nv, [M.knot, M.edge], KNOT_LIFT + 0.004, N)


def knot_ring(M, r, z, axis_xy=(0.0, 0.0), width=KNOT_W):
	"""A raised knot band round a round part of radius r (along +Z, centred at height z)."""
	k = max(1, round(2 * math.pi * r / (4 * width)))
	nu, nv = max(48, int(2 * math.pi * r / 0.0035)) + 1, 12
	a = np.linspace(0, 2 * math.pi, nu)
	t = np.linspace(-0.5, 0.5, nv)
	u, v = a / (2 * math.pi) * k, t + 0.5
	h = sample(KNOT_H, u[None, :].repeat(nv, 0), v[:, None].repeat(nu, 1))
	rr = r + KNOT_LIFT + KNOT_DEPTH * h
	P = np.stack([axis_xy[0] + np.cos(a)[None, :] * rr, axis_xy[1] + np.sin(a)[None, :] * rr,
		np.broadcast_to(z + t[:, None] * width, rr.shape)], -1)
	UV = np.stack(np.broadcast_arrays(u[None, :], 1 - v[:, None]), -1)
	return _relief("knotring", P.reshape(-1, 3), UV.reshape(-1, 2), nu, nv, [M.knot, M.edge], KNOT_LIFT + 0.004, (1, 0, 0), wrap=True)


def knot_annulus(M, c, U, V, N, r0, r1):
	"""A raised knot band laid flat in a ring between radii r0 and r1 (a shield face): U, V span the face, N out."""
	U, V, N, c = (np.array(a, float) for a in (U, V, N, c))
	rm, width = (r0 + r1) / 2, r1 - r0
	k = max(1, round(2 * math.pi * rm / (4 * width)))
	nu, nv = max(64, int(2 * math.pi * r1 / 0.0035)) + 1, 12
	a = np.linspace(0, 2 * math.pi, nu)
	t = np.linspace(0, 1, nv)
	u, v = a / (2 * math.pi) * k, t
	h = sample(KNOT_H, u[None, :].repeat(nv, 0), v[:, None].repeat(nu, 1))
	rad = r0 + t[:, None] * width
	P = (c + (rad * np.cos(a)[None, :])[..., None] * U + (rad * np.sin(a)[None, :])[..., None] * V
		+ (KNOT_LIFT + KNOT_DEPTH * h)[..., None] * N)
	UV = np.stack(np.broadcast_arrays(u[None, :], 1 - v[:, None]), -1)
	return _relief("knotannulus", P.reshape(-1, 3), UV.reshape(-1, 2), nu, nv, [M.knot, M.edge], KNOT_LIFT + 0.004, N, wrap=True)


def medallion(M, c, U, V, N, rad):
	"""A round knot medallion of radius rad on a flat face (copper gets a big domed rivet there instead)."""
	U, V, N, c = (np.array(a, float) for a in (U, V, N, c))
	if not M.bronze:
		kit.rivet(tuple(c + N * 0.002), M.riv, r=rad * 0.45)
		return
	if np.dot(np.cross(U, V), N) < 0:
		V = -V
	n = 23 if rad < 0.04 else 31  # (sample points: ~3 mm apart; finer only adds triangles)
	x = np.linspace(-1, 1, n)
	X, Y = np.meshgrid(x, x)
	R = np.hypot(X, Y)
	scale = np.where(R > 1, 1 / np.maximum(R, 1e-9), 1.0)  # (the square grid pulled in to a round disc)
	X, Y = X * scale, Y * scale
	uu, vv = 0.5 + 0.5 * X, 0.5 - 0.5 * Y
	h = sample(MEDAL_H, uu, vv)
	P = c + (X * rad)[..., None] * U + (Y * rad)[..., None] * V + (MED_LIFT + MED_DEPTH * h)[..., None] * N
	UV = np.stack([uu, 1 - vv], -1)
	return _relief("medal", P.reshape(-1, 3), UV.reshape(-1, 2), n, n, [M.medal, M.edge], MED_LIFT + 0.004, N)


def band(M, r, z, width=KNOT_W):
	"""A band round a round part: a raised knot band on bronze, a plain dark band on copper."""
	if M.bronze:
		knot_ring(M, r, z, width=width)
	else:
		kit.ring(r + 0.002, width * 0.32, (0, 0, z), M.edge, seg=16)


def handle(M, length, r=0.024, grip=(0.03, 0.2), langet=None):
	"""A dark wooden haft, a little tapered: leather grip, a metal ring over it, a metal end cap, langets under the head."""
	kit.cone(r, r * 0.85, length, (0, 0, length / 2), wood(), verts=10, bevel=0.004)
	kit.rope_wrap((0, 0, 0), r + 0.003, grip[0], grip[1], 8, thick=0.008, material=leather())
	kit.ring(r + 0.004, 0.008, (0, 0, grip[1] + 0.012), M.edge, seg=10)
	kit.cylinder(r + 0.01, 0.04, (0, 0, 0.02), M.ham, verts=8, bevel=0.008)
	kit.gem((0, 0, 0.0), (r + 0.006, r + 0.006, 0.014), M.edge, seed=3)
	if langet:
		rt = r * (1 - 0.15 * langet / length)  # (the haft's radius there)
		for s in (-1, 1):
			kit.box((0.022, 0.01, 0.18), (0, s * (rt + 0.003), langet - 0.09), M.ham, bevel=0.003, wobble=0)
			for dz in (0.04, 0.14):
				kit.rivet((0, s * (rt + 0.009), langet - dz), M.riv, r=0.008)


def collar(M, r, z0, z1, verts=16):
	"""A round metal collar (a band goes on it)."""
	kit.cylinder(r, z1 - z0, (0, 0, (z0 + z1) / 2), M.ham, verts=verts, bevel=0.003)
	band(M, r, (z0 + z1) / 2, width=min(KNOT_W, (z1 - z0) * 0.7))


# ---------------------------------------------------------------- the weapons
# Owner, Dec 10 (round 1): "not sharp ... too short ... too blocky ... too toyish, they don't look like real weapons ...
# the bronze doesn't have to be a recolor, it has to be a better, more sophisticated version". So: copper = plain
# working weapons; bronze = its own finer designs (leaf blades with a spine, crescent guards, knot work, studs).

def _darker(kind, f):
	m = kit.tex_mat(kind, "dark")
	if not m.get("f941_dark"):
		t = next(n for n in m.node_tree.nodes if n.type == "TEX_IMAGE")
		t.image = bpy.data.images.load(str(_dark_png(bpy.path.abspath(t.image.filepath), f)))
		m["f941_dark"] = 1
	return m


def wood():
	return _darker("wood", 0.35)


def leather():
	return _darker("leather", 0.45)


def flat_disc(M, c, A, r, half, sy=1.0, sides=28):
	"""A thick round plate (pommel, guard centre, boss) with flat faces, its edge rounded off."""
	return lathe([(-half, 0), (-half, r - 0.006), (-half + 0.005, r), (half - 0.005, r), (half, r - 0.006), (half, 0)],
		[M.ham], c, A, (1, 0, 0) if abs(A[0]) < 0.5 else (0, 1, 0), sides=sides, sy=sy, name="disc")


def sword_copper(M):
	"""A plain straight working sword: wheel pommel, a bar guard, a long lens-section blade honed on both edges."""
	kit.cone(0.021, 0.019, 0.19, (0, 0, 0.115), wood(), verts=10)
	kit.rope_wrap((0, 0, 0), 0.024, 0.05, 0.185, 11, thick=0.008, material=leather())
	flat_disc(M, (0, 0, 0.027), (0, 1, 0), 0.03, 0.016)
	for s in (-1, 1):
		kit.rivet((0, s * 0.017, 0.027), M.riv, r=0.008)
	lathe([(0.185, 0), (0.185, 0.024), (0.195, 0.027), (0.212, 0.027), (0.212, 0)], [M.ham], name="ferrule")
	kit.ring(0.0275, 0.0035, (0, 0, 0.2), M.edge, seg=16)
	u = np.linspace(-1, 1, 15)
	sweep([(x * 0.105, 0, 0.228 + 0.01 * x * x) for x in u], [(0.012 - 0.004 * x * x, 0.015 - 0.005 * x * x) for x in u], [M.ham], name="guard")
	for s in (-1, 1):
		ball((s * 0.105, 0, 0.238), 0.012, M.ham)
	blade_z(M, [(0.22, 0.058, 0.014), (0.27, 0.058, 0.014), (0.5, 0.054, 0.013), (0.75, 0.049, 0.011),
		(0.9, 0.042, 0.0095), (0.96, 0.028, 0.008), (0.99, 0.012, 0.005), (1.005, 0.002, 0.003)])


def sword_bronze(M):
	"""A leaf-shaped blade with a rounded spine, a crescent guard and pommel, knot collars, knot medallions."""
	kit.cone(0.021, 0.019, 0.17, (0, 0, 0.12), wood(), verts=10)
	kit.rope_wrap((0, 0, 0), 0.024, 0.065, 0.16, 9, thick=0.008, material=leather())
	for z0, z1 in ((0.035, 0.065), (0.16, 0.195)):
		lathe([(z0, 0), (z0, 0.027), (z1, 0.027), (z1, 0)], [M.ham], sides=20, name="collar")
		knot_ring(M, 0.027, (z0 + z1) / 2, width=0.02)
	u = np.linspace(-1, 1, 13)
	lathe([(-0.03, 0), (-0.026, 0.016), (-0.016, 0.029), (-0.006, 0.034), (0.006, 0.034), (0.016, 0.029), (0.026, 0.016),
		(0.034, 0)], [M.ham], c=(0, 0, 0.024), sides=20, name="pommel")
	knot_ring(M, 0.0346, 0.024, width=0.012)
	gz = 0.215
	sweep([(x * 0.1, 0, gz + 0.04 * x * x) for x in u], [(0.011 - 0.003 * x * x, 0.014 - 0.005 * x * x) for x in u], [M.ham], name="guard")
	for s in (-1, 1):
		ball((s * 0.1, 0, gz + 0.04), 0.012, M.ham)
	flat_disc(M, (0, 0, gz + 0.005), (0, 1, 0), 0.036, 0.016, sy=0.8)
	for s in (-1, 1):
		medallion(M, (0, s * 0.016, gz + 0.005), (1, 0, 0), (0, 0, 1), (0, s, 0), 0.021)
	blade_z(M, [(0.215, 0.044, 0.017), (0.27, 0.046, 0.017), (0.45, 0.052, 0.016), (0.66, 0.066, 0.015), (0.8, 0.062, 0.013),
		(0.9, 0.046, 0.011), (0.96, 0.026, 0.009), (0.992, 0.009, 0.006), (1.012, 0.002, 0.003)], prof=ribbed)


def flanges(M, n, z_r, root=0.026, t=0.006, phase=0.0):
	"""n mace flanges round the Z axis: z_r = (height, reach) down the outline; thick at the root, honed at the rim."""
	for k in range(n):
		a = 2 * math.pi * k / n + phase
		ca, sa = math.cos(a), math.sin(a)
		rings = []
		for zz, R in z_r:
			b = max(root + 0.003, R - 0.014)
			sec = [(root, -t), (b, -0.0042), (R, -0.0012), (R, 0.0012), (b, 0.0042), (root, t)]
			rings.append([(r * ca - w * sa, r * sa + w * ca, zz) for r, w in sec])
		loft(rings, [M.blade, M.hone], (1, 2, 3), "flange", tile=0.5)


def mace_copper(M):
	handle(M, 0.6, langet=0.45)
	lathe([(0.43, 0), (0.43, 0.03), (0.45, 0.036), (0.65, 0.036), (0.67, 0.03), (0.7, 0.014), (0.735, 0)], [M.ham], name="core")
	for zz in (0.455, 0.645):
		kit.ring(0.037, 0.004, (0, 0, zz), M.edge, seg=16)
	flanges(M, 7, [(0.46, 0.037), (0.49, 0.06), (0.55, 0.086), (0.6, 0.08), (0.635, 0.052), (0.648, 0.038)])


def mace_bronze(M):
	handle(M, 0.6, langet=0.45)
	lathe([(0.43, 0), (0.43, 0.034), (0.67, 0.034), (0.67, 0)], [M.ham], name="core")
	collar(M, 0.038, 0.425, 0.46)
	collar(M, 0.038, 0.655, 0.69)
	flanges(M, 8, [(0.462, 0.039), (0.48, 0.066), (0.5, 0.082), (0.525, 0.07), (0.555, 0.094), (0.6, 0.082),
		(0.635, 0.056), (0.652, 0.04)], t=0.0065)
	lathe([(0.685, 0), (0.685, 0.03), (0.7, 0.034), (0.72, 0.022), (0.735, 0.026), (0.79, 0.004), (0.8, 0)], [M.ham], name="spire")


def octa_x(x, h, c=0.32, z0=0.0):
	"""A square section with chamfered corners, across the X axis."""
	k = h * c
	return [(x, a, z0 + b) for a, b in ((h, -h + k), (h, h - k), (h - k, h), (-h + k, h), (-h, h - k), (-h, -h + k), (-h + k, -h), (h - k, -h))]


def maul_handle(M, z):
	handle(M, 1.3, r=0.032, grip=(0.03, 0.4), langet=1.14)
	kit.rope_wrap((0, 0, 0), 0.034, 0.6, 0.68, 4, thick=0.008, material=leather())


def mace_2h_copper(M):
	z = 1.22
	maul_handle(M, z)
	loft([octa_x(x, h, c=0.12, z0=z) for x, h in ((-0.2, 0.062), (-0.19, 0.072), (-0.17, 0.078), (-0.05, 0.073), (0.05, 0.073),
		(0.17, 0.078), (0.19, 0.072), (0.2, 0.062))], [M.ham], (), "maul_head")
	for s in (-1, 1):
		loft([octa_x(s * x, 0.081, c=0.12, z0=z) for x in (0.12, 0.15)], [M.edge], (), "band")
		for dy in (-1, 1):
			kit.rivet((s * 0.135, dy * 0.082, z), M.riv, r=0.009)
		kit.rivet((0, s * 0.074, z), M.riv, r=0.018)
	q = math.sqrt(0.5)
	lathe([(0.06, 0), (0.06, 0.035), (0.17, 0)], [M.ham], (0, 0, z), U=(q, q, 0), sides=4, name="spike")


def spike(M, c, d, r, h, sink=0.006, verts=4):
	"""A pyramid spike with its foot at c (sunk in by sink), pointing along d."""
	d = Vector(d).normalized()
	rot = Vector((0, 0, 1)).rotation_difference(d).to_euler()
	kit.cone(r, 0.0, h, tuple(Vector(c) + d * (h / 2 - sink)), M.ham, rot=[math.degrees(a) for a in rot], verts=verts, bevel=0)


def mace_2h_bronze(M):
	"""A square war maul (owner Dec 11): spikes on every long face, pyramid studs on both striking ends, square patina
	bands, a knot medallion in the middle of each side and a tall spike on top."""
	z, h = 1.22, 0.07
	maul_handle(M, z)
	loft([octa_x(x, hh, c=0.1, z0=z) for x, hh in ((-0.21, 0.074), (-0.19, 0.078), (-0.16, h), (0.16, h), (0.19, 0.078),
		(0.21, 0.074))], [M.ham], (), "maul_head")
	for s in (-1, 1):
		loft([octa_x(s * x, h + 0.004, c=0.1, z0=z) for x in (0.135, 0.158)], [M.edge], (), "band")
		for dx in (-0.09, 0.09):
			for dz in (-0.03, 0.03):
				spike(M, (dx, s * h, z + dz), (0, s, 0), 0.013, 0.05)
			spike(M, (dx, 0, z + s * h), (0, 0, s), 0.014, 0.05)
		for a in (-0.042, 0, 0.042):
			for b in (-0.042, 0, 0.042):
				spike(M, (s * 0.21, a, z + b), (s, 0, 0), 0.02, 0.024, sink=0.004)
		medallion(M, (0, s * h, z), (1, 0, 0), (0, 0, 1), (0, s, 0), 0.034)
	lathe([(0.065, 0), (0.065, 0.03), (0.085, 0.03), (0.1, 0.02), (0.2, 0)], [M.ham], (0, 0, z), sides=4, name="spike")


def axe_blade(M, s, dzs, root_f, R_f, z, t=0.011, x_eye=0.045, nicks=(), bev=0.01):
	"""An axe blade out along s*X, one cross-section per height dz from the root (in the eye or the neck) to the edge
	R. It is thickest at the eye and thins all the way out to a 2-3 mm honed edge, like a real wedge."""
	def half(x, R):
		return max(0.0032 if bev < 0.015 else 0.0045, t * (1 - (x - x_eye) / (R - x_eye)) ** 1.4)
	rings = []
	for dz in dzs:
		R = R_f(dz) - sum(dep * math.exp(-((dz - c) / 0.008) ** 2) for c, dep in nicks)  # worn nicks
		root = min(root_f(dz), R - 0.025)
		xs = [root + (R - bev - root) * f for f in (0, 0.33, 0.66, 1)]
		top = [(x, -half(x, R)) for x in xs] + [(R, -0.0011)]
		rings.append([(s * x, y, z + dz) for x, y in top + [(x, -y) for x, y in reversed(top)]])
	loft(rings, [M.blade, M.hone], (3, 4, 5), "axe_blade", tile=0.5)


def axe_blade_half(x, R, t=0.011, x_eye=0.045):
	return max(0.0032, t * (1 - (x - x_eye) / (R - x_eye)) ** 1.4)


def axe_handle(M):
	handle(M, 1.35, r=0.034, grip=(0.03, 0.4), langet=1.1)
	kit.rope_wrap((0, 0, 0), 0.036, 0.62, 0.7, 4, thick=0.008, material=leather())
	lathe([(1.1, 0), (1.1, 0.044), (1.115, 0.05), (1.285, 0.05), (1.3, 0.044), (1.3, 0)], [M.ham], name="eye")


def axe_2h_copper(M):
	"""A bearded working axe with a hammer back: a narrow neck that flares to a long curved edge."""
	z = 1.2
	axe_handle(M)
	for zz in (1.118, 1.282):
		kit.ring(0.05, 0.004, (0, 0, zz), M.edge, seg=16)
	R_f = lambda d: 0.25 - 1.1 * (d + 0.05) ** 2
	root_f = lambda d: 0.045 + (max(0.0, d - 0.045) / 0.065) ** 1.2 * 0.17 + (max(0.0, -0.035 - d) / 0.165) ** 0.7 * 0.17
	axe_blade(M, 1, np.linspace(-0.2, 0.11, 40), root_f, R_f, z, nicks=((-0.12, 0.006), (0.02, 0.004), (0.07, 0.007)))
	for dy in (-1, 1):
		for dz in (-0.012, 0.025):
			kit.rivet((0.065, dy * axe_blade_half(0.065, R_f(dz)), z + dz), M.riv, r=0.006)
	loft([octa_x(-x, h, z0=z) for x, h in ((0.03, 0.04), (0.08, 0.036), (0.105, 0.04), (0.115, 0.035))], [M.ham], (), "poll")


def axe_2h_bronze(M):
	"""A double crescent axe: two thin blades flaring from a narrow neck into horned, curved edges; knot bands round
	the eye, a knot medallion on each side of the eye."""
	z = 1.2
	axe_handle(M)
	knot_ring(M, 0.05, 1.125)
	knot_ring(M, 0.05, 1.275)
	R_f = lambda d: 0.2 + 0.04 * (1 - (d / 0.18) ** 2) + 0.018 * (abs(d) / 0.18) ** 6
	root_f = lambda d: 0.045 + (max(0.0, abs(d) - 0.04) / 0.14) ** 0.6 * 0.15
	for s in (-1, 1):
		axe_blade(M, s, np.linspace(-0.18, 0.18, 44), root_f, R_f, z, t=0.014, nicks=((s * 0.08, 0.006), (-s * 0.03, 0.004)), bev=0.026)
		for dz in (-0.015, 0.015):
			kit.rivet((s * 0.062, -axe_blade_half(0.062, R_f(dz), 0.014), z + dz), M.riv, r=0.006)
			kit.rivet((s * 0.062, axe_blade_half(0.062, R_f(dz), 0.014), z + dz), M.riv, r=0.006)
	lathe([(1.3, 0), (1.3, 0.03), (1.32, 0.032), (1.34, 0.02), (1.44, 0)], [M.ham], sides=8, name="spike")


def spear_shaft(M, pole=None):
	top = 1.19
	kit.cone(0.024, 0.024 - 0.005 * top / 1.26, top, (0, 0, top / 2), pole or wood(), verts=12)
	kit.rope_wrap((0, 0, 0), 0.026, 0.45, 0.68, 15, thick=0.0085, material=leather())
	kit.cone(0.022, 0.0, 0.07, (0, 0, -0.01), M.ham, rot=(180, 0, 0), verts=8)
	kit.ring(0.026, 0.008, (0, 0, 0.04), M.edge, seg=10)
	for s in (-1, 1):  # langets down the shaft
		kit.box((0.02, 0.009, 0.14), (0, s * 0.026, 1.07), M.ham, bevel=0.003, wobble=0)  # (crosses the socket: no shimmer)
		kit.rivet((0, s * 0.031, 1.03), M.riv, r=0.008)


def spear_copper(M):
	spear_shaft(M)
	lathe([(1.1, 0), (1.1, 0.028), (1.2, 0.025), (1.255, 0.016), (1.275, 0.01), (1.29, 0)], [M.ham], sides=14, name="socket")
	kit.ring(0.028, 0.004, (0, 0, 1.115), M.edge, seg=14)
	blade_z(M, [(1.24, 0.024, 0.014), (1.28, 0.05, 0.013), (1.33, 0.07, 0.012), (1.4, 0.064, 0.01), (1.47, 0.04, 0.008),
		(1.525, 0.016, 0.0055), (1.55, 0.002, 0.003)])


def spear_bronze(M):
	"""A long leaf blade with a spine, a tall socket with a knot band and two side loops."""
	spear_shaft(M, M.ham)  # a bronze pole, not wood
	for zz in (0.26, 0.74, 0.96):
		knot_ring(M, 0.0246 - 0.004 * zz, zz, width=0.018)
	lathe([(1.08, 0), (1.08, 0.026), (1.2, 0.021), (1.26, 0.014), (1.31, 0.009), (1.34, 0)], [M.ham], sides=16, name="socket")
	knot_ring(M, 0.0258, 1.1, width=0.018)
	for s in (-1, 1):
		kit.ring(0.012, 0.0035, (s * 0.03, 0, 1.16), M.ham, rot=(90, 0, 0), seg=10)
	blade_z(M, [(1.25, 0.03, 0.022), (1.3, 0.06, 0.02), (1.37, 0.082, 0.018), (1.45, 0.072, 0.015), (1.53, 0.042, 0.011),
		(1.585, 0.014, 0.007), (1.61, 0.002, 0.003)], prof=ribbed)


def _h(prof, r):
	"""The dome's height at radius r (prof = [(h, r), ...] from the rim inward)."""
	for (h0, r0), (h1, r1) in zip(prof, prof[1:]):
		if r1 <= r <= r0:
			return h0 + (h1 - h0) * (r0 - r) / (r0 - r1)
	return prof[-1][0]


def shield_face(M, prof, z):
	"""The wooden board, a metal dome on its face (facing -Y), a rolled dark rim."""
	kit.tcyl("wood", 0.32, 0.05, (0, 0, z), rot=(90, 0, 0), verts=24, variant="dark")
	lathe([(0.02, 0)] + prof, [M.ham], (0, 0, z), (0, -1, 0), (1, 0, 0), sides=40, name="dome")
	kit.ring(0.318, 0.016, (0, -0.028, z), M.edge, rot=(90, 0, 0), seg=40)


def rivet_ring(M, n, r, h, z, size):
	for k in range(n):
		a = 2 * math.pi * k / n
		kit.rivet((math.cos(a) * r, -h, z + math.sin(a) * r), M.riv, r=size)


def shield_copper(M):
	r, z = 0.34, 0.345
	prof = [(0.02, 0.315), (0.034, 0.315), (0.05, 0.26), (0.066, 0.18), (0.074, 0.1), (0.076, 0)]
	shield_face(M, prof, z)
	rivet_ring(M, 12, 0.27, _h(prof[1:], 0.27), z, 0.009)
	lathe([(0.06, 0), (0.06, 0.095), (0.078, 0.095), (0.078, 0.078), (0.09, 0.074), (0.11, 0.05), (0.118, 0.025), (0.12, 0)],
		[M.ham], (0, 0, z), (0, -1, 0), (1, 0, 0), sides=32, name="boss")
	rivet_ring(M, 8, 0.086, 0.079, z, 0.0055)
	shield_back(M, r, z)


def shield_bronze(M):
	"""A ribbed bronze dome: two raised rings with a row of studs between, a flat band of knot work, a tall boss
	with a knot medallion on its flat top."""
	r, z = 0.34, 0.345
	prof = [(0.02, 0.315), (0.034, 0.315), (0.045, 0.28), (0.056, 0.24), (0.063, 0.21), (0.066, 0.205), (0.066, 0.16),
		(0.07, 0.14), (0.076, 0.1), (0.078, 0)]
	shield_face(M, prof, z)
	for rr in (0.29, 0.25):
		kit.ring(rr, 0.006, (0, -_h(prof[1:], rr), z), M.ham, rot=(90, 0, 0), seg=48)
	rivet_ring(M, 24, 0.268, _h(prof[1:], 0.268), z, 0.006)
	knot_annulus(M, (0, -0.066, z), (1, 0, 0), (0, 0, 1), (0, -1, 0), 0.165, 0.2)
	lathe([(0.07, 0), (0.07, 0.085), (0.088, 0.085), (0.095, 0.07), (0.12, 0.05), (0.12, 0)], [M.ham], (0, 0, z),
		(0, -1, 0), (1, 0, 0), sides=32, name="boss")
	rivet_ring(M, 10, 0.078, 0.093, z, 0.005)
	medallion(M, (0, -0.12, z), (1, 0, 0), (0, 0, 1), (0, -1, 0), 0.045)
	shield_back(M, r, z)


def shield_back(M, r, z):
	"""The old shield's back, unchanged (items_tools.shield_back): the dwarf's fist and forearm fit it."""
	for dz in (0.11, -0.11):
		kit.box((0.56, 0.025, 0.06), (0, 0.036, z + dz), wood(), bevel=0.006, wobble=0)
	gx = r * 0.62
	for dz in (-0.095, 0.095):
		kit.box((0.04, 0.095, 0.035), (gx, 0.072, z + dz), M.ham, bevel=0.005, wobble=0)
	kit.cylinder(0.022, 0.24, (gx, 0.12, z), wood(), verts=8, bevel=0.003)
	kit.rope_wrap((gx, 0.12), 0.024, z - 0.08, z + 0.08, 9, thick=0.007, material=leather())
	for lx in (gx - 0.1, gx - 0.155):
		kit.ring(0.05, 0.008, (lx, 0.08, z + 0.055), leather(), rot=(0, 90, 0), seg=16)
		kit.box((0.045, 0.012, 0.07), (lx, 0.031, z + 0.055), leather(), bevel=0.003, wobble=0)
		for dz in (-0.025, 0.025):
			kit.rivet((lx, 0.039, z + 0.055 + dz), M.riv, r=0.007)


def rrect_z(z, w, h, y0=0.0, c=0.012):
	"""A rounded-off rectangle across the Z axis (the crossbow stock)."""
	a, b = w / 2, h / 2
	c = min(c, a * 0.45, b * 0.45)
	return [(x, y0 + y, z) for x, y in ((a, -b + c), (a, b - c), (a - c, b), (-a + c, b), (-a, b - c), (-a, -b + c), (-a + c, -b), (a - c, -b))]


def crossbow_base(M, recurve):
	dark = wood()
	loft([rrect_z(z, w, h, y0) for z, w, h, y0 in ((0.0, 0.07, 0.092, 0.014), (0.03, 0.08, 0.09, 0.012), (0.17, 0.062, 0.072, 0.006),
		(0.24, 0.05, 0.058, 0.0), (0.6, 0.048, 0.05, 0.0), (0.68, 0.04, 0.044, 0.0))], [dark], (), "stock", tile=0.3)
	kit.box((0.012, 0.012, 0.42), (0, -0.031, 0.42), kit.mat("charcoal", 0.2), bevel=0, wobble=0)
	loft([rrect_z(z, 0.072, 0.058) for z in (0.56, 0.69)], [M.ham], (), "nose")
	slab("z", 0.15, 0.36, (0, 0.04), (0, 0.035), (0.014, 0.014), (0.012, 0.012), M.ham, bevel=0.003)  # (the trigger)
	kit.ring(0.03, 0.006, (0, 0.04, 0.33), M.edge, rot=(90, 0, 90), seg=10)
	kit.cylinder(0.02, 0.07, (0, -0.03, 0.4), kit.mat("bone"), rot=(0, 90, 0), verts=10, bevel=0.003)
	for s in (-1, 1):
		kit.box((0.006, 0.046, 0.13), (s * 0.027, 0, 0.4), M.ham, bevel=0.002, wobble=0)
	# the bow: one tapering limb, bent back; the bronze one curls forward again at the tips
	u = np.linspace(-1, 1, 19)
	zc = [0.625 - 0.1 * x * x + (0.06 * max(0.0, abs(x) - 0.8) ** 2 / 0.04 if recurve else 0.0) for x in u]
	sweep([(x * 0.37, 0, zz) for x, zz in zip(u, zc)], [(0.026 - 0.012 * x * x, 0.014 - 0.005 * x * x) for x in u], [M.ham], name="prod")
	for s in (-1, 1):
		ball((s * 0.37, 0, zc[-1]), 0.012, M.edge)
		kit.rope((s * 0.365, 0.0, zc[-1]), (0, -0.03, 0.415), r=0.0055)
	kit.rope_wrap((0, 0.625), 0.045, -0.06, 0.06, 4, thick=0.009, axis="x")
	kit.ring(0.06, 0.012, (0, 0, 0.72), M.edge, rot=(90, 0, 0), seg=16)  # the stirrup


def crossbow_copper(M):
	crossbow_base(M, False)
	for s in (-1, 1):
		for dz in (-0.05, 0.05):
			kit.rivet((s * 0.03, 0, 0.4 + dz), M.riv, r=0.007)
		kit.rivet((s * 0.036, 0.0, 0.625), M.riv, r=0.009)


def crossbow_bronze(M):
	crossbow_base(M, True)
	for s in (-1, 1):
		knot_patch(M, (s * 0.03, 0, 0.4), (0, 0, 1), (0, 1, 0), (s, 0, 0), 0.11, 0.024)
		medallion(M, (s * 0.0362, 0.009, 0.09), (0, 0, 1), (0, 1, 0), (s, 0, 0), 0.022)
		medallion(M, (s * 0.036, 0.0, 0.625), (0, 0, 1), (0, 1, 0), (s, 0, 0), 0.02)


KINDS = {"sword": (sword_copper, sword_bronze), "mace": (mace_copper, mace_bronze), "spear": (spear_copper, spear_bronze),
	"shield": (shield_copper, shield_bronze), "axe_2h": (axe_2h_copper, axe_2h_bronze),
	"mace_2h": (mace_2h_copper, mace_2h_bronze), "crossbow": (crossbow_copper, crossbow_bronze)}
BUILD = {f"{k}_{m}": (fs[i], m) for k, fs in KINDS.items() for i, m in enumerate(("copper", "bronze"))}

ids = [a for a in ARGS if "=" not in a] or list(BUILD)
OUT.mkdir(parents=True, exist_ok=True)
for item_id in ids:
	kit.reset()
	f, m = BUILD[item_id]
	f(Metal(m))
	kit.save(str(OUT / f"{item_id}.glb"), str(OUT / f"{item_id}.png"), tex_size=1024)
	if "game=1" in ARGS:
		JOUR = GAME / "journey" / "3d" / "v2_hand_built" / "items"
		shutil.copy(OUT / f"{item_id}.glb", JOUR / f"{item_id}.glb")
		shutil.copy(OUT / f"{item_id}.png", JOUR / f"{item_id}.png")
