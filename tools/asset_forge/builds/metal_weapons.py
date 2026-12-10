# The copper and bronze weapons, rebuilt like the plate armour (F941, Claude, Dec 10, 2026). Owner, Nov 27: "we will
# need to do the same process for weapons": ONE shape per weapon kind, then each metal made from it, in the armour's own
# materials (copper_plate_armor.py): copper = the hammered copper picture with near-black matte edges and copper rivets;
# bronze = the hammered bronze picture with dark green patina edges, raised knot bands and knot medallions (real raised
# metal from the armour's height pictures, tools/art/heights). Chunky and thick: blades are lozenge-shaped (a raised
# middle ridge, 2-3 cm thick) with a sharpened bevel along each edge, so nothing reads as a line from the side.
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
	px[:, :3] *= 0.8 if metal == "copper" else 1.0
	lum = px[:, :3].mean(1)
	pat = (lum < np.percentile(lum, 5)) & (np.random.default_rng(14).random(len(lum)) < (0.55 if metal == "copper" else 0.3))
	px[pat, :3] = px[pat, :3] * 0.45 + np.array([0.09, 0.2, 0.14]) * 0.55
	img.pixels.foreach_set(px.ravel())
	out = Path(tempfile.gettempdir()) / f"f941_{metal}_hammered_col.png"
	img.filepath_raw, img.file_format = str(out), "PNG"
	img.save()
	return out


HAM = {m: _hammered(m) for m in ("copper", "bronze")}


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
		self.ham = _mat(f"{m}_hammered", rgb, 0.72, 0.24, HAM[m], TEXD / f"{m}_hammered_nrm.png", 0.55, TILE)
		self.edge = (_mat("bronze_edge_patina", (0.012, 0.034, 0.022), 0.2, 0.85, tile=TILE) if self.bronze else
			_mat("copper_edge_dark", (0.035, 0.022, 0.015), 0.35, 0.8, tile=TILE))
		self.riv = (_mat("bronze_rivet", (0.02, 0.055, 0.036), 0.3, 0.7) if self.bronze else
			_mat("copper_rivet", (0.7, 0.3, 0.13), 0.72, 0.2))
		if self.bronze:
			self.knot = _mat("bronze_knot", (0.86, 0.62, 0.32), 0.7, 0.3, TEXD / "bronze_knot_col.png", TEXD / "bronze_knot_nrm.png")
			self.medal = _mat("bronze_medal", (0.86, 0.62, 0.32), 0.7, 0.3, TEXD / "bronze_medal_col.png", TEXD / "bronze_medal_nrm.png")


# ---------------------------------------------------------------- shape helpers

def mesh(name, V, F, mats, fmat=None, uv=None, closed=True, bevel=0.0):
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
		kit._uv_box(o, TILE)
	for p in me.polygons:
		p.use_smooth = False
	if bevel:
		b = o.modifiers.new("bevel", "BEVEL")
		b.width, b.segments, b.limit_method = bevel, 1, "ANGLE"
	return o


def loft(rings, mats, edge_faces=(), name="loft"):
	"""A solid through closed rings of points (same count each). edge_faces: side faces k (point k to k+1) that take
	material 1 (the sharpened edge)."""
	n = len(rings[0])
	V = [p for r in rings for p in r]
	F, FM = [], []
	for i in range(len(rings) - 1):
		for k in range(n):
			a, b = i * n + k, i * n + (k + 1) % n
			F.append((a, b, b + n, a + n))
			FM.append(1 if k in edge_faces else 0)
	F += [tuple(range(n))[::-1], tuple(range((len(rings) - 1) * n, len(rings) * n))]
	FM += [0, 0]
	return mesh(name, V, F, mats, FM)


def blade_ring(w, t, te=0.007, eb=0.012):
	"""A blade's cross-section (x = across, y = thickness): a lozenge with a raised middle ridge t thick, a bevel eb wide
	along each edge, the edge itself te thick (sharp but never a line). Faces 9, 0, 1 and 4, 5, 6 are the edges."""
	hw = w / 2
	eb = min(eb, hw * 0.45)
	hb = hw - eb
	yb = (te / 2 + (t / 2 - te / 2) * eb / hw) * 1.12  # (the bevel line sits a little proud: a real sharpening facet)
	return [(hw, -te / 2), (hw, te / 2), (hb, yb), (0, t / 2), (-hb, yb), (-hw, te / 2), (-hw, -te / 2), (-hb, -yb), (0, -t / 2), (hb, -yb)]


BLADE_EDGES = (9, 0, 1, 4, 5, 6)


def blade_z(M, stations, x0=0.0):
	"""A blade along +Z: stations (z, width, ridge thickness)."""
	rings = [[(x0 + x, y, z) for x, y in blade_ring(w, t, te=min(0.007, t * 0.6))] for z, w, t in stations]
	return loft(rings, [M.ham, M.edge], BLADE_EDGES, "blade")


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
	kit.cone(r, r * 0.85, length, (0, 0, length / 2), kit.tex_mat("wood", "dark"), verts=10, bevel=0.004)
	kit.rope_wrap((0, 0, 0), r + 0.003, grip[0], grip[1], 8, thick=0.008, material=kit.tex_mat("leather", "dark"))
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

def sword(M):
	# grip, pommel disc (medallions on both faces), a metal ferrule under the guard
	kit.cone(0.023, 0.021, 0.17, (0, 0, 0.11), kit.tex_mat("wood", "dark"), verts=8)
	kit.rope_wrap((0, 0, 0), 0.026, 0.05, 0.172, 10, thick=0.009, material=kit.tex_mat("leather", "dark"))
	kit.cylinder(0.03, 0.032, (0, 0, 0.03), M.ham, rot=(90, 0, 0), verts=14, bevel=0.006)
	kit.ring(0.029, 0.007, (0, 0, 0.03), M.edge, rot=(90, 0, 0), seg=18)
	for s in (-1, 1):
		medallion(M, (0, s * 0.016, 0.03), (1, 0, 0), (0, 0, 1), (0, s, 0), 0.02)
	collar(M, 0.028, 0.165, 0.19)
	# guard: a thick bar flaring to blunt knobbed ends, a medallion on its middle block
	gz = 0.205
	kit.box((0.075, 0.052, 0.05), (0, 0, gz), M.ham, bevel=0.008, wobble=0.002)
	for s in (-1, 1):
		slab("x", s * 0.03, s * 0.115, (0, gz), (0, gz + 0.006), (0.04, 0.036), (0.05, 0.05), M.ham, bevel=0.006)
		kit.gem((s * 0.12, 0, gz + 0.006), (0.034, 0.04, 0.04), M.edge, seed=4 + s)
		medallion(M, (0, s * 0.026, gz), (1, 0, 0), (0, 0, 1), (0, s, 0), 0.019)
	# ricasso (a thick square-edged root), then the lozenge blade to a strong point
	slab("z", gz + 0.02, 0.275, (0, 0), (0, 0), (0.078, 0.038), (0.074, 0.036), M.ham, bevel=0.004)
	blade_z(M, [(0.27, 0.074, 0.032), (0.45, 0.07, 0.03), (0.62, 0.064, 0.026), (0.7, 0.046, 0.021),
		(0.755, 0.02, 0.013), (0.78, 0.003, 0.004)])


def mace(M):
	z = 0.56
	handle(M, 0.6, langet=0.45)
	collar(M, 0.036, 0.445, 0.485)
	kit.cylinder(0.046, 0.15, (0, 0, z), M.ham, verts=8, bevel=0.008)
	collar(M, 0.042, 0.628, 0.655)
	# six thick flanges, their outer bevel dark (sharpened), each a wedge from the core
	for k in range(6):
		a = 2 * math.pi * k / 6 + math.pi / 6
		ca, sa = math.cos(a), math.sin(a)
		rings = []
		for zz, R in ((z - 0.085, 0.07), (z - 0.06, 0.098), (z + 0.06, 0.098), (z + 0.085, 0.07)):
			sec = [(0.03, -0.013), (R - 0.022, -0.009), (R, -0.0035), (R, 0.0035), (R - 0.022, 0.009), (0.03, 0.013)]
			rings.append([(r * ca - t * sa, r * sa + t * ca, zz) for r, t in sec])
		loft(rings, [M.ham, M.edge], (1, 2, 3), "flange")
	slab("z", 0.65, 0.74, (0, 0), (0, 0), (0.05, 0.05), (0.006, 0.006), M.ham, bevel=0.003)  # (square top spike)


def great_maul(M):
	z = 1.22
	handle(M, 1.3, r=0.032, grip=(0.03, 0.4), langet=1.14)
	kit.rope_wrap((0, 0, 0), 0.034, 0.6, 0.68, 4, thick=0.008, material=kit.tex_mat("leather", "dark"))
	slab("x", -0.18, 0.18, (0, z), (0, z), (0.16, 0.16), (0.16, 0.16), M.ham, bevel=0.018)
	for s in (-1, 1):
		# dark striking faces, a little narrower (chamfered), and a band round the head near each end
		slab("x", s * 0.17, s * 0.215, (0, z), (0, z), (0.17, 0.17), (0.135, 0.135), M.edge, bevel=0.01)
		bx = s * 0.12
		if M.bronze:
			for N, V in (((0, 1, 0), (0, 0, 1)), ((0, -1, 0), (0, 0, 1)), ((0, 0, 1), (0, 1, 0)), ((0, 0, -1), (0, 1, 0))):
				c = np.array((bx, 0, z)) + np.array(N) * 0.08
				knot_patch(M, c, V, (1, 0, 0), N, 0.13, 0.03)
			medallion(M, (0, s * 0.08, z), (1, 0, 0), (0, 0, 1), (0, s, 0), 0.045)
		else:
			kit.box((0.03, 0.172, 0.172), (bx, 0, z), M.edge, bevel=0.006, wobble=0)
			for dy in (-1, 1):
				kit.rivet((bx, dy * 0.088, z), M.riv, r=0.011)
			medallion(M, (0, s * 0.08, z), (1, 0, 0), (0, 0, 1), (0, s, 0), 0.045)
	slab("z", z + 0.075, z + 0.17, (0, 0), (0, 0), (0.06, 0.06), (0.008, 0.008), M.ham, bevel=0.003)


def great_axe(M):
	z = 1.2
	handle(M, 1.35, r=0.034, grip=(0.03, 0.4), langet=1.1)
	kit.rope_wrap((0, 0, 0), 0.036, 0.62, 0.7, 4, thick=0.008, material=kit.tex_mat("leather", "dark"))
	collar(M, 0.04, 1.07, 1.1)
	kit.box((0.1, 0.07, 0.2), (0, 0, z), M.ham, bevel=0.012, wobble=0.002)  # the eye block
	for s in (-1, 1):
		# the crescent blade: a flat 4 cm thick body, then a bevel to a dark sharpened edge; its back curves in to
		# a narrow neck, its horns reach up and down
		rings = []
		for dz in (-0.19, -0.13, -0.06, 0.0, 0.06, 0.13, 0.19):
			e = abs(dz) / 0.19
			root = 0.045 + max(0.0, abs(dz) - 0.06) * 0.95
			R = 0.245 + 0.05 * (1 - e * e)  # (round 1: 2 cm of curve read as a box)
			t = 0.02 if e < 0.7 else 0.015
			sec = [(root, -t), (0.17, -t), (R - 0.035, -0.011), (R, -0.0035), (R, 0.0035), (R - 0.035, 0.011), (0.17, t), (root, t)]
			if root > 0.15:
				sec[0], sec[7] = (min(root, 0.16), -t), (min(root, 0.16), t)
			rings.append([(s * x, y, z + dz) for x, y in sec])
		loft(rings, [M.ham, M.edge], (2, 3, 4), "axe_blade")
		medallion(M, (s * 0.1, -0.02, z), (s, 0, 0), (0, 0, 1), (0, -1, 0), 0.032)
		medallion(M, (s * 0.1, 0.02, z), (s, 0, 0), (0, 0, 1), (0, 1, 0), 0.032)
	slab("z", z + 0.095, z + 0.24, (0, 0), (0, 0), (0.05, 0.05), (0.006, 0.006), M.ham, bevel=0.003)


def spear(M):
	top = 1.19
	kit.cone(0.024, 0.024 - 0.005 * top / 1.26, top, (0, 0, top / 2), kit.tex_mat("wood", "dark"), verts=10)
	kit.rope_wrap((0, 0, 0), 0.026, 0.45, 0.68, 15, thick=0.0085, material=kit.tex_mat("leather", "dark"))
	kit.cone(0.022, 0.0, 0.07, (0, 0, -0.01), M.ham, rot=(180, 0, 0), verts=6)
	kit.ring(0.026, 0.008, (0, 0, 0.04), M.edge, seg=10)
	for s in (-1, 1):  # langets down the shaft
		kit.box((0.02, 0.009, 0.14), (0, s * 0.023, 1.07), M.ham, bevel=0.003, wobble=0)
		kit.rivet((0, s * 0.029, 1.03), M.riv, r=0.008)
	kit.cylinder(0.027, 0.1, (0, 0, 1.17), M.ham, verts=12, bevel=0.004)  # the socket
	band(M, 0.027, 1.16)
	kit.cone(0.026, 0.016, 0.05, (0, 0, 1.235), M.ham, verts=12, bevel=0.003)
	blade_z(M, [(1.24, 0.03, 0.026), (1.29, 0.088, 0.03), (1.34, 0.082, 0.028), (1.41, 0.044, 0.021),
		(1.455, 0.012, 0.01), (1.47, 0.003, 0.004)])


def shield(M):
	r, z = 0.34, 0.345
	kit.tcyl("wood", r - 0.02, 0.05, (0, 0, z), rot=(90, 0, 0), verts=24, variant="dark")
	kit.cylinder(r - 0.035, 0.02, (0, -0.03, z), M.ham, rot=(90, 0, 0), verts=32, bevel=0.004)  # the metal face
	kit.ring(r - 0.012, 0.028, (0, 0, z), M.edge, rot=(90, 0, 0), seg=32)  # the thick dark rim
	if M.bronze:
		knot_annulus(M, (0, -0.04, z), (1, 0, 0), (0, 0, 1), (0, -1, 0), 0.2, 0.235)
	else:
		kit.ring(0.215, 0.009, (0, -0.04, z), M.edge, rot=(90, 0, 0), seg=32)
	for k in range(12):
		a = 2 * math.pi * k / 12
		kit.rivet((math.cos(a) * 0.27, -0.042, z + math.sin(a) * 0.27), M.riv, r=0.011)
	kit.cylinder(0.088, 0.03, (0, -0.052, z), M.ham, rot=(90, 0, 0), verts=20, bevel=0.008)  # the boss
	kit.ring(0.088, 0.01, (0, -0.052, z), M.edge, rot=(90, 0, 0), seg=20)
	medallion(M, (0, -0.067, z), (1, 0, 0), (0, 0, 1), (0, -1, 0), 0.07)
	shield_back(M, r, z)


def shield_back(M, r, z):
	"""The old shield's back, unchanged (items_tools.shield_back): the dwarf's fist and forearm fit it."""
	for dz in (0.11, -0.11):
		kit.box((0.56, 0.025, 0.06), (0, 0.036, z + dz), kit.tex_mat("wood", "dark"), bevel=0.006, wobble=0)
	gx = r * 0.62
	for dz in (-0.095, 0.095):
		kit.box((0.04, 0.095, 0.035), (gx, 0.072, z + dz), M.ham, bevel=0.005, wobble=0)
	kit.cylinder(0.022, 0.24, (gx, 0.12, z), kit.tex_mat("wood", "b"), verts=8, bevel=0.003)
	kit.rope_wrap((gx, 0.12), 0.024, z - 0.08, z + 0.08, 9, thick=0.007, material=kit.tex_mat("leather", "dark"))
	for lx in (gx - 0.1, gx - 0.155):
		kit.ring(0.05, 0.008, (lx, 0.08, z + 0.055), kit.tex_mat("leather", "dark"), rot=(0, 90, 0), seg=16)
		kit.box((0.045, 0.012, 0.07), (lx, 0.031, z + 0.055), kit.tex_mat("leather", "a"), bevel=0.003, wobble=0)
		for dz in (-0.025, 0.025):
			kit.rivet((lx, 0.039, z + 0.055 + dz), M.riv, r=0.007)


def crossbow(M):
	wood, dark = kit.tex_mat("wood", "b"), kit.tex_mat("wood", "dark")
	slab("z", 0.0, 0.2, (0, 0.01), (0, 0.0), (0.09, 0.09), (0.06, 0.06), dark, bevel=0.012)
	slab("z", 0.2, 0.64, (0, 0.0), (0, 0.0), (0.06, 0.06), (0.05, 0.05), wood, bevel=0.01)
	kit.box((0.012, 0.012, 0.42), (0, -0.031, 0.42), kit.mat("charcoal", 0.2), bevel=0, wobble=0)
	kit.box((0.068, 0.024, 0.14), (0, 0, 0.62), M.ham, bevel=0.004, wobble=0)
	# metal side plates on the stock (knot bands on bronze, rivets on copper)
	for s in (-1, 1):
		kit.box((0.01, 0.046, 0.13), (s * 0.03, 0, 0.4), M.ham, bevel=0.003, wobble=0)
		if M.bronze:
			knot_patch(M, (s * 0.035, 0, 0.4), (0, 0, 1), (0, 1, 0), (s, 0, 0), 0.11, 0.024)
		else:
			for dz in (-0.05, 0.05):
				kit.rivet((s * 0.035, 0, 0.4 + dz), M.riv, r=0.008)
	slab("z", 0.15, 0.36, (0, 0.04), (0, 0.035), (0.014, 0.014), (0.012, 0.012), M.ham, bevel=0.003)  # (the trigger)
	kit.ring(0.03, 0.006, (0, 0.04, 0.33), M.edge, rot=(90, 0, 90), seg=10)
	kit.cylinder(0.02, 0.07, (0, -0.03, 0.4), kit.mat("bone"), rot=(0, 90, 0), verts=10, bevel=0.003)
	# the bow: thick metal arms bent back at the tips, the tips dark
	for s in (-1, 1):
		slab("x", s * 0.03, s * 0.2, (0, 0.62), (0.0, 0.58), (0.055, 0.055), (0.04, 0.04), M.ham)
		slab("x", s * 0.2, s * 0.33, (0, 0.58), (0.03, 0.52), (0.04, 0.04), (0.026, 0.026), M.ham)
		slab("x", s * 0.33, s * 0.37, (0.03, 0.52), (0.0, 0.53), (0.026, 0.026), (0.02, 0.02), M.edge)
	kit.rope_wrap((0, 0.62), 0.045, -0.06, 0.06, 4, thick=0.009, axis="x")
	for s in (-1, 1):
		kit.rope((s * 0.365, 0.0, 0.53), (0, -0.03, 0.415), r=0.0055)
		kit.ring(0.014, 0.004, (s * 0.355, 0.0, 0.53), kit.tex_mat("rope"), rot=(0, 90, 0), seg=8)
	kit.ring(0.06, 0.012, (0, 0, 0.71), M.edge, rot=(90, 0, 0), seg=14)  # the stirrup
	for s in (-1, 1):
		kit.rivet((s * 0.05, -0.03, 0.62), M.riv, r=0.01)


KINDS = {"sword": sword, "mace": mace, "spear": spear, "shield": shield, "axe_2h": great_axe,
	"mace_2h": great_maul, "crossbow": crossbow}
BUILD = {f"{k}_{m}": (f, m) for k, f in KINDS.items() for m in ("copper", "bronze")}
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
