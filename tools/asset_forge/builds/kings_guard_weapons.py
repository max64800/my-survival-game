# The King's Guard's weapons (F985, Claude, Nov 29, 2026): five old rusted iron weapons, hand-built from the kit like
# the dwarf's own (items_tools.py) and in the same layout and size, so each sits in a guard's hand exactly where our
# dwarf's bronze one sits: grip end at the origin, handle along +Z (Godot +Y), flat side facing -Y.
# Concept: assets/concepts/kings_guard/kings_guard_v1.png. They are not items: src/combat/kings_guard.gd swaps them in
# for the stand-in models (mace_bronze, shield_bronze, sword_bronze, axe_2h_bronze, spear_bronze).
#   mace      a spiked iron ball on a dark haft, one spike snapped
#   shield    a round iron shield, cracked, a big bite broken out of its rim
#   sword     a notched, pitted blade, the tip broken off square
#   greataxe  a wide bearded blade, chips knocked out of the edge, a back spike
#   spear     a leaf head bent sideways on its socket, a torn red banner with a gold knot under it
#
#   blender --background --factory-startup --python tools/asset_forge/builds/kings_guard_weapons.py -- [id ...]
#
# Writes assets/models/items/kingsguard_<id>.glb (+ a preview in journey/3d/v2_hand_built/items/).
import math
import shutil
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402

GAME = Path(__file__).resolve().parents[3]
OUT = GAME / "assets" / "models" / "items"
JOUR = GAME / "journey" / "3d" / "v2_hand_built" / "items"
GT = GAME / "assets" / "textures" / "kings_guard"


def _pic_mat(key, path, tile, rough=0.85, metal=0.1):
	if key in kit._mats:
		return kit._mats[key]
	m = bpy.data.materials.new(f"{key[0]}_{key[1]}")
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Roughness"].default_value = rough
	b.inputs["Metallic"].default_value = metal
	t = m.node_tree.nodes.new("ShaderNodeTexImage")
	t.image = bpy.data.images.load(str(path), check_existing=True)
	m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
	m["tile"] = tile
	kit._mats[key] = m
	return m


def rust(v="a"):
	"""The guards' rusted iron: the armour's own picture (a), flaking rust (b)."""
	return _pic_mat(("rust", v), GT / ("guard_rust_col.png" if v == "b" else "guard_iron_col.png"), 0.35)


def trim():
	return kit.tex_mat("bronze", "dark")


def old_wood():
	return kit.tex_mat("greywood", "dark")  # (grey, dried-out wood: thousands of years old)


def prism(outline, y0, y1, material, chip=0.003, seed=1, bevel=0.003):
	"""A flat plate from an outline in the XZ plane (x, z points, counter-clockwise), from y0 to y1."""
	n = len(outline)
	v = [(x, y0, z) for x, z in outline] + [(x, y1, z) for x, z in outline]
	f = [tuple(range(n))[::-1], tuple(range(n, 2 * n))]
	for i in range(n):
		j = (i + 1) % n
		f.append((i, j, n + j, n + i))
	o = kit._mesh_obj("plate", v, f, material, smooth=False)
	if chip:
		kit.roughen(o, amount=chip, cuts=1, seed=seed)
	if bevel:
		mod = o.modifiers.new("bevel", "BEVEL")
		mod.width, mod.segments = bevel, 1
		mod.limit_method = "ANGLE"
	return o


def notched(edge, notches, depth):
	"""Points along an edge line with V-chips knocked out (notches: positions 0..1 along it)."""
	(x0, z0), (x1, z1) = edge
	nx, nz = (z1 - z0), -(x1 - x0)
	L = math.hypot(nx, nz)
	nx, nz = nx / L, nz / L  # (points into the blade for a counter-clockwise outline)
	pts = []
	for t in sorted(notches):
		for dt, d in ((-0.035, 0), (0, depth), (0.03, 0)):
			s = t + dt
			pts.append((x0 + (x1 - x0) * s - nx * d, z0 + (z1 - z0) * s - nz * d))
	return pts


def haft(length, r=0.024, grip=(0.03, 0.2)):
	"""The dwarf's handle shape, in dried grey wood, the leather grip gone dark, an iron end knob."""
	kit.cone(r, r * 0.85, length, (0, 0, length / 2), old_wood(), verts=10, bevel=0.004)
	kit.rope_wrap((0, 0, 0), r + 0.003, grip[0], grip[1], 8, thick=0.008, material=kit.tex_mat("leather", "dark"))
	kit.cylinder(r + 0.008, 0.035, (0, 0, 0.012), rust(), verts=8, bevel=0.006)


# ---------------------------------------------------------------- the five weapons
def mace():
	z = 0.56
	haft(0.6)
	for s in (-1, 1):  # (iron strips holding the head on)
		kit.box((0.016, 0.007, 0.16), (0, s * 0.025, z - 0.12), rust(), bevel=0.002, wobble=0.001)
	kit.ring(0.03, 0.009, (0, 0, z - 0.075), trim(), seg=10)
	kit.gem((0, 0, z), (0.075, 0.075, 0.08), rust(), seed=5)
	spikes = []
	for k in range(8):
		a = 2 * math.pi * k / 8 + 0.2
		el = 0.45 if k % 2 else -0.3
		d = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
		spikes.append(d)
	spikes.append(Vector((0, 0, 1)))
	for i, d in enumerate(spikes):
		h = 0.032 if i == 3 else 0.075  # (one snapped short)
		base = Vector((0, 0, z)) + d * 0.058
		c = base + d * h / 2
		rot = d.to_track_quat("Z", "Y").to_euler()
		kit.cone(0.02, 0.006 if i == 3 else 0.0, h, tuple(c), rust("b" if i % 3 == 0 else "a"),
			rot=tuple(math.degrees(r) for r in rot), verts=6)


def shield():
	r, z = 0.34, 0.345
	bite0, bite1 = math.radians(18), math.radians(62)  # (the piece broken out of the upper right)

	def in_bite(a):
		return bite0 < (a % (2 * math.pi)) < bite1
	# the board: iron, its outline round with a jagged bite
	pts = []
	n = 48
	for i in range(n):
		a = 2 * math.pi * i / n
		rr = r - 0.02
		if in_bite(a):
			t = (a - bite0) / (bite1 - bite0)
			rr = 0.2 + 0.05 * math.sin(t * 17) + 0.03 * math.sin(t * 41)
		pts.append((math.cos(a) * rr, z + math.sin(a) * rr))
	prism(pts, 0.025, -0.025, rust(), chip=0.003, seed=11)
	# a crack running in from the bite: a dark groove line of small sunk blocks (2 mm into the face)
	cr = [(0.2, 0.12), (0.15, 0.08), (0.12, 0.03), (0.06, 0.0)]
	for (x0, z0), (x1, z1) in zip(cr, cr[1:]):
		L = math.hypot(x1 - x0, z1 - z0)
		kit.box((L, 0.01, 0.008), ((x0 + x1) / 2, -0.024, z + (z0 + z1) / 2), kit.tex_mat("iron", "dark"),
			bevel=0.001, wobble=0, rot=(0, -math.degrees(math.atan2(z1 - z0, x1 - x0)), 0))
	# the rim: short bronze segments round the edge, missing along the bite (their ends torn)
	seg = 28
	for k in range(seg):
		a0, a1 = 2 * math.pi * k / seg, 2 * math.pi * (k + 1) / seg
		am = (a0 + a1) / 2
		if in_bite(a0) or in_bite(a1):
			continue
		L = 2 * math.sin((a1 - a0) / 2) * (r - 0.01) + 0.004
		kit.box((L, 0.06, 0.03), (math.cos(am) * (r - 0.012), 0, z + math.sin(am) * (r - 0.012)), trim(), bevel=0.006,
			wobble=0.002, rot=(0, -math.degrees(am) - 90, 0))
	kit.cylinder(0.08, 0.03, (0, -0.035, z), rust("b"), rot=(90, 0, 0), verts=14, bevel=0.01)
	kit.gem((0, -0.058, z), (0.055, 0.03, 0.055), rust(), seed=7)
	for k in range(10):
		a = 2 * math.pi * k / 10 + 0.1
		if not in_bite(a):
			kit.rivet((math.cos(a) * (r - 0.05), -0.03, z + math.sin(a) * (r - 0.05)), rust("b"), r=0.012)
	# the back: like the dwarf's (items_tools.shield_back), so his arm goes through the same straps
	# (the top bar broke off with the bite: it ends short of the broken edge; at full length its end sat right on
	# the edge and flickered, model check SHIMMER)
	for dz, x1 in ((0.11, 0.1), (-0.11, 0.23)):
		kit.box((x1 + 0.27, 0.025, 0.06), ((x1 - 0.27) / 2, 0.036, z + dz), old_wood(), bevel=0.006, wobble=0)
	gx = r * 0.62
	for dz in (-0.095, 0.095):
		kit.box((0.04, 0.095, 0.035), (gx, 0.072, z + dz), rust(), bevel=0.005, wobble=0)
	kit.cylinder(0.022, 0.24, (gx, 0.12, z), old_wood(), verts=8, bevel=0.003)
	kit.rope_wrap((gx, 0.12), 0.024, z - 0.08, z + 0.08, 9, thick=0.007, material=kit.tex_mat("leather", "dark"))
	lea = kit.tex_mat("leather", "dark")
	for lx in (0.03, 0.125):
		kit.ring(0.045, 0.01, (lx, 0.08, z + 0.055), lea, rot=(0, 90, 0), seg=14)
		kit.box((0.04, 0.03, 0.05), (lx, 0.035, z + 0.055 - 0.045), lea, bevel=0.004, wobble=0)


def sword():
	kit.cone(0.022, 0.02, 0.17, (0, 0, 0.1), old_wood(), verts=8)
	kit.rope_wrap((0, 0, 0), 0.025, 0.03, 0.175, 10, thick=0.0085, material=kit.tex_mat("leather", "dark"))
	kit.gem((0, 0, 0.02), (0.035, 0.035, 0.03), rust("b"), seed=2)
	kit.box((0.22, 0.05, 0.035), (0, 0, 0.19), rust(), bevel=0.01, wobble=0.004)
	for s in (-1, 1):
		kit.gem((s * 0.11, 0, 0.19), (0.02, 0.02, 0.02), trim(), seed=4)
	# the blade: notched on both edges, the tip broken off square-ish
	zb, zt = 0.2, 0.69
	right = notched(((0.04, zb), (0.03, zt - 0.04)), (0.25, 0.48, 0.8), 0.012)
	left = notched(((-0.03, zt - 0.05), (-0.04, zb)), (0.15, 0.55), 0.014)
	tip = [(0.022, zt), (0.006, zt + 0.015), (-0.012, zt + 0.004), (-0.026, zt - 0.02)]
	outline = [(-0.04, zb), (0.04, zb)] + right + [(0.03, zt - 0.04)] + tip + [(-0.03, zt - 0.05)] + left
	prism(outline, -0.008, 0.008, rust(), chip=0.002, seed=14)
	# the fuller (the groove down the middle), dark, sunk a little
	kit.box((0.012, 0.004, 0.36), (0, -0.0075, 0.4), kit.tex_mat("iron", "dark"), bevel=0, wobble=0.001)


def greataxe():
	z = 1.2
	haft(1.35, r=0.034, grip=(0.03, 0.4))
	kit.rope_wrap((0, 0, 0), 0.036, 0.62, 0.7, 4, thick=0.008, material=kit.tex_mat("leather", "dark"))
	kit.tbox("rust", (0.1, 0.075, 0.2), (0, 0, z), variant="a", bevel=0.014)
	for zz in (z - 0.1, z + 0.1):
		kit.ring(0.045, 0.013, (0, 0, zz), trim(), seg=12)
	# the blade: one wide bearded crescent (+X), chips in the edge
	edge = notched(((0.3, z - 0.24), (0.31, z + 0.2)), (0.2, 0.42, 0.7), 0.03)
	outline = [(0.045, z - 0.06), (0.14, z - 0.1), (0.24, z - 0.2), (0.3, z - 0.24)] + edge + \
		[(0.31, z + 0.2), (0.24, z + 0.15), (0.14, z + 0.07), (0.045, z + 0.06)]
	prism(outline, -0.012, 0.012, rust(), chip=0.003, seed=30)
	# a back spike (-X), its tip rusted through
	prism([(-0.045, z - 0.04), (-0.16, z - 0.01), (-0.2, z + 0.01), (-0.16, z + 0.02), (-0.045, z + 0.045)],
		-0.012, 0.012, rust("b"), chip=0.002, seed=31)
	for dz in (-0.04, 0.04):
		kit.rivet((0.09, -0.016, z + dz), trim(), r=0.009)
	kit.cone(0.03, 0.0, 0.1, (0, 0, z + 0.15), rust(), verts=6)


def spear():
	top = 1.19
	kit.cone(0.024, 0.024 - 0.005 * top / 1.26, top, (0, 0, top / 2), old_wood(), verts=10)
	kit.rope_wrap((0, 0, 0), 0.026, 0.45, 0.68, 15, thick=0.0085, material=kit.tex_mat("leather", "dark"))
	kit.cone(0.02, 0.0, 0.07, (0, 0, -0.01), rust(), rot=(180, 0, 0), verts=6)
	kit.ring(0.026, 0.008, (0, 0, 0.04), rust(), seg=10)
	kit.cone(0.026, 0.02, 0.1, (0, 0, 1.2), rust(), verts=8)  # (the socket)
	# the head, bent 14 degrees sideways at the socket (a blow, long ago)
	head = [prism([(-0.013, 1.245), (0.013, 1.245), (0.042, 1.3), (0.03, 1.37), (0.004, 1.45), (-0.026, 1.37),
		(-0.04, 1.33), (-0.03, 1.31), (-0.042, 1.295)], -0.009, 0.009, rust(), chip=0.002, seed=40)]
	head.append(kit.box((0.012, 0.004, 0.15), (0, -0.0085, 1.33), kit.tex_mat("iron", "dark"), bevel=0, wobble=0.001))
	pivot = Vector((0, 0, 1.25))
	for o in head:
		o.location = pivot + (o.location - pivot)
		o.rotation_euler = (0, math.radians(14), 0)
		o.location = pivot + Vector((math.sin(math.radians(14)) * (o.location.z - pivot.z), 0, 0)) + \
			Vector((o.location.x, o.location.y, o.location.z - pivot.z)) * 1.0
		o.location.z = pivot.z + (o.location.z - pivot.z) * math.cos(math.radians(14))
	# the banner: a crossbar under the head and a torn red cloth hanging from it, a gold knot in the middle
	zb = 1.13
	kit.cylinder(0.009, 0.24, (0.11, 0, zb), old_wood(), rot=(0, 90, 0), verts=6, bevel=0.002)
	for x in (0.02, 0.2):
		kit.ring(0.012, 0.004, (x + 0.005, 0, zb), kit.tex_mat("rope"), rot=(0, 90, 0), seg=8)
	cloth = _pic_mat(("rag", "a"), GT / "guard_banner_col.png", 0.6, rough=0.95, metal=0.0)
	pts = [(0.02, zb - 0.012), (0.03, zb - 0.2), (0.05, zb - 0.27), (0.07, zb - 0.22), (0.09, zb - 0.33),
		(0.12, zb - 0.25), (0.15, zb - 0.3), (0.17, zb - 0.18), (0.19, zb - 0.22), (0.21, zb - 0.012)]
	prism(pts, -0.003, 0.003, cloth, chip=0.002, seed=41, bevel=0)
	kit.gem((0.115, -0.006, zb - 0.09), (0.03, 0.012, 0.03), kit.tex_mat("bronze", "a"), seed=42)


HANDLE_AT_ORIGIN = ("kingsguard_greataxe", "kingsguard_spear")  ## one-sided heads: origin on the handle, not mid-outline
BUILD = {"kingsguard_mace": mace, "kingsguard_shield": shield, "kingsguard_sword": sword,
	"kingsguard_greataxe": greataxe, "kingsguard_spear": spear}
ids = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ids = ids or list(BUILD)
OUT.mkdir(parents=True, exist_ok=True)
JOUR.mkdir(parents=True, exist_ok=True)
for item_id in ids:
	kit.reset()
	BUILD[item_id]()
	out = OUT / f"{item_id}.glb"
	# (bottom-centre origin, like the dwarf's own weapons: the game puts these exactly where the stand-in sat)
	if item_id in HANDLE_AT_ORIGIN:
		# (round 5, owner Nov 30: guard 4's spear "leaves his hand and floats in front of him". Centring the whole
		# outline put the banner's and the blade's side into the middle: the handle sat 10 cm (spear) and 6 cm (axe)
		# beside his palm in every move. The handle stays where it was built, on the line through the origin.)
		low = min((o.matrix_world @ Vector(c)).z for o in bpy.context.scene.objects if o.type == "MESH"
			for c in o.bound_box)
		for o in bpy.context.scene.objects:
			if o.parent is None:
				o.location.z -= low
		kit.save(str(out), str(JOUR / f"{item_id}.png"), recenter=False)
	else:
		kit.save(str(out), str(JOUR / f"{item_id}.png"))
	shutil.copy(out, JOUR / f"{item_id}.glb")
	print("KGW", item_id, "->", out.relative_to(GAME))
