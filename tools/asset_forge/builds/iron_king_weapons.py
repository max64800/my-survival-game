# The Iron King's own weapons (F981 step 2, Claude, Nov 28, 2026): a one-handed warhammer, a round iron shield and an
# iron greataxe, hand-built from the kit like the dwarf's weapons (items_tools.py), in old dark iron with tarnished
# bronze bands. Same layout as items_tools.py, so they sit in his hands exactly where the dwarf's mace / shield /
# great axe sit (src/art/tool_models.gd): grip end at the origin, handle along +Z (Godot +Y), flat side facing -Y.
# They are not items (nobody can pick them up): src/combat/iron_king.gd swaps them in for the stand-in models.
#
#   blender --background --factory-startup --python tools/asset_forge/builds/iron_king_weapons.py -- [id ...]
#
# Writes assets/models/items/ironking_<warhammer|shield|greataxe>.glb (+ a preview in journey/3d/v2_hand_built/items/).
import math
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402

GAME = Path(__file__).resolve().parents[3]
OUT = GAME / "assets" / "models" / "items"
JOUR = GAME / "journey" / "3d" / "v2_hand_built" / "items"


def iron(v=None):
	return kit.tex_mat("iron", v or "dark")


def trim():
	return kit.tex_mat("bronze", "dark")  # (tarnished bronze bands, like his armour's trim)


def slab(axis, a0, a1, c0, c1, s0, s1, material, chip=0.004, seed=1):
	"""A block that changes size along one axis (blades, spikes), its corners nudged so it's never a perfect box.
	axis "x": x from a0 to a1, c = (y, z) centre, s = (thick y, tall z). axis "z": z from a0 to a1, c = (x, y), s = (x, y)."""
	def ring(a, c, s):
		u, v = s[0] / 2, s[1] / 2
		if axis == "x":
			return [(a, c[0] - u, c[1] - v), (a, c[0] + u, c[1] - v), (a, c[0] + u, c[1] + v), (a, c[0] - u, c[1] + v)]
		return [(c[0] - u, c[1] - v, a), (c[0] + u, c[1] - v, a), (c[0] + u, c[1] + v, a), (c[0] - u, c[1] + v, a)]
	v = ring(a0, c0, s0) + ring(a1, c1, s1)
	f = [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]
	if (axis == "x" and a1 < a0) or (axis == "z" and a1 < a0):
		f = [tuple(reversed(x)) for x in f]
	o = kit._mesh_obj("part", v, f, material, smooth=False)
	if chip:
		kit.roughen(o, amount=chip, cuts=1, seed=seed)
	mod = o.modifiers.new("bevel", "BEVEL")
	mod.width, mod.segments = 0.004, 1
	return o


def haft(length, r=0.026, grip=(0.03, 0.22)):
	"""A dark wooden haft, a little tapered, leather grip, iron end knob, an iron ring over the grip's top."""
	kit.cone(r, r * 0.86, length, (0, 0, length / 2), kit.tex_mat("wood", "dark"), verts=10, bevel=0.004)
	kit.rope_wrap((0, 0, 0), r + 0.003, grip[0], grip[1], 9, thick=0.008, material=kit.tex_mat("leather", "dark"))
	kit.ring(r + 0.005, 0.007, (0, 0, grip[1] + 0.012), trim(), seg=10)
	kit.cylinder(r + 0.01, 0.04, (0, 0, 0.02), iron(), verts=8, bevel=0.007)
	kit.cone(r + 0.004, 0.004, 0.035, (0, 0, -0.012), iron(), rot=(180, 0, 0), verts=8)  # (a short spike on the end)


def langets(z1, r, n=2, length=0.2):
	"""Iron strips down the haft under the head (they hold it on), each with two rivets."""
	for s in (-1, 1):
		kit.box((0.018, 0.007, length), (0, s * (r * 0.86 + 0.004), z1 - length / 2), iron("b"), bevel=0.002, wobble=0.001)
		for k in range(n):
			kit.rivet((0, s * (r * 0.86 + 0.009), z1 - 0.04 - k * (length - 0.07)), trim(), r=0.008)


def warhammer():
	# One hand. A heavy square-faced head on one side, a curved beak on the other (both the same length, so the haft
	# stays in the middle), a spike on top, bronze bands round the head, his hammer of old.
	z, r = 0.6, 0.027
	haft(0.64, r)
	langets(z - 0.07, r)
	kit.tbox("iron", (0.11, 0.1, 0.15), (0, 0, z), variant="dark", bevel=0.014)  # the eye block round the haft
	for zz in (z - 0.062, z + 0.062):
		kit.box((0.124, 0.114, 0.022), (0, 0, zz), trim(), bevel=0.005, wobble=0.002)
	# the face: a thick square, widening toward the striking end, with a chunky striking plate
	slab("x", 0.05, 0.15, (0, z), (0, z), (0.085, 0.11), (0.1, 0.13), iron(), seed=2)
	slab("x", 0.148, 0.18, (0, z), (0, z), (0.112, 0.142), (0.104, 0.134), iron("b"), chip=0.003, seed=3)
	for dy in (-1, 1):
		for dz in (-1, 1):
			kit.rivet((0.1, dy * 0.047, z + dz * 0.05), trim(), r=0.008)
	# the beak: tapering, bending down a little to a blunt point
	slab("x", -0.05, -0.13, (0, z), (0, z - 0.012), (0.075, 0.1), (0.04, 0.05), iron(), seed=4)
	slab("x", -0.128, -0.18, (0, z - 0.012), (0, z - 0.045), (0.042, 0.052), (0.008, 0.012), iron(), chip=0.002, seed=5)
	# the top spike (square, sharp)
	slab("z", z + 0.074, z + 0.2, (0, 0), (0, 0), (0.06, 0.06), (0.006, 0.006), iron(), chip=0.002, seed=6)
	kit.ring(0.036, 0.01, (0, 0, z + 0.082), trim(), seg=8)


def shield():
	# A big round iron shield: a dished face of iron plates (two rings of them round a big spiked boss), a tarnished
	# bronze rim, rivet rings, battle dents. Same size and back (grip + forearm loops) as the dwarf's round shield,
	# so his left arm holds it the same way.
	r, z = 0.36, 0.36
	face = kit.tcyl("iron", r - 0.02, 0.04, (0, 0, z), rot=(90, 0, 0), verts=28, variant="dark")
	kit.roughen(face, amount=0.004, cuts=1, seed=11)
	kit.ring(r - 0.012, 0.026, (0, 0, z), trim(), rot=(90, 0, 0), seg=30)
	# the outer ring of plates: eight curved iron segments with seams 1.2 cm apart (no shimmer), on the face
	for k in range(8):
		a0, a1 = 2 * math.pi * k / 8 + 0.03, 2 * math.pi * (k + 1) / 8 - 0.03
		v, f = [], []
		n = 5
		for i in range(n + 1):
			a = a0 + (a1 - a0) * i / n
			for rr in (0.17, r - 0.05):
				for yy in (-0.021, -0.034):
					v.append((math.cos(a) * rr, yy, z + math.sin(a) * rr))
		for i in range(n):
			b, c = i * 4, (i + 1) * 4
			f += [(b + 1, c + 1, c + 3, b + 3), (b, b + 2, c + 2, c), (b + 2, b + 3, c + 3, c + 2), (b, c, c + 1, b + 1)]
		f += [(0, 1, 3, 2), (n * 4 + 2, n * 4 + 3, n * 4 + 1, n * 4)]
		o = kit._mesh_obj("plate", v, f, iron("b" if k % 2 else "c"), smooth=False)
		kit.roughen(o, amount=0.003, cuts=1, seed=20 + k)
		kit.rivet((math.cos((a0 + a1) / 2) * (r - 0.07), -0.038, z + math.sin((a0 + a1) / 2) * (r - 0.07)), trim(), r=0.011)
		kit.rivet((math.cos((a0 + a1) / 2) * 0.19, -0.038, z + math.sin((a0 + a1) / 2) * 0.19), trim(), r=0.009)
	# the boss: a bronze-ringed iron dome with a thick square spike
	kit.ring(0.13, 0.016, (0, -0.03, z), trim(), rot=(90, 0, 0), seg=18)
	kit.cylinder(0.12, 0.03, (0, -0.036, z), iron(), rot=(90, 0, 0), verts=16, bevel=0.012)
	kit.gem((0, -0.06, z), (0.085, 0.04, 0.085), iron("b"), seed=12)
	o = slab("z", 0, 0.13, (0, 0), (0, 0), (0.05, 0.05), (0.006, 0.006), iron(), chip=0.002, seed=13)
	o.rotation_euler = (math.radians(90), 0, 0)  # (+Z turned to -Y: out of the face)
	o.location = (0, -0.085, z)
	shield_back(r, z)


def shield_back(r, z):
	"""The dwarf round shield's back (items_tools.shield_back): two battens, a grip near the rim, two forearm loops."""
	for dz in (0.11, -0.11):
		kit.box((0.58, 0.025, 0.06), (0, 0.033, z + dz), kit.tex_mat("wood", "dark"), bevel=0.006, wobble=0)
	gx = r * 0.62
	for dz in (-0.095, 0.095):
		kit.box((0.04, 0.095, 0.035), (gx, 0.069, z + dz), iron(), bevel=0.005, wobble=0)
	kit.cylinder(0.022, 0.24, (gx, 0.12, z), kit.tex_mat("wood", "b"), verts=8, bevel=0.003)
	kit.rope_wrap((gx, 0.12), 0.024, z - 0.08, z + 0.08, 9, thick=0.007, material=kit.tex_mat("leather", "dark"))
	for lx in (gx - 0.1, gx - 0.155):
		kit.ring(0.05, 0.008, (lx, 0.08, z + 0.055), kit.tex_mat("leather", "dark"), rot=(0, 90, 0), seg=16)
		kit.box((0.045, 0.012, 0.07), (lx, 0.03, z + 0.055), kit.tex_mat("leather", "a"), bevel=0.003, wobble=0)


def greataxe():
	# Two hands. A long haft and a big double-bit head: two wide bearded crescent blades, a bronze-banded eye, a top
	# spike. The edges are a lighter worn iron (sharpened), the faces dark.
	z, r = 1.22, 0.036
	haft(1.38, r, grip=(0.03, 0.42))
	kit.rope_wrap((0, 0, 0), r + 0.002, 0.64, 0.74, 4, thick=0.008, material=kit.tex_mat("leather", "dark"))
	langets(z - 0.1, r, length=0.24)
	kit.tbox("iron", (0.11, 0.08, 0.22), (0, 0, z), variant="dark", bevel=0.014)
	for zz in (z - 0.095, z + 0.095):
		kit.ring(0.05, 0.013, (0, 0, zz), trim(), seg=12)
	for s in (-1, 1):
		# the blade, in three slabs: neck, wide body, then the edge (taller than the body: the crescent's horns)
		slab("x", s * 0.05, s * 0.15, (0, z), (0, z - 0.01), (0.06, 0.16), (0.03, 0.26), iron(), seed=30 + s)
		slab("x", s * 0.148, s * 0.27, (0, z - 0.01), (0, z - 0.03), (0.03, 0.26), (0.014, 0.46), iron(), seed=32 + s)
		slab("x", s * 0.268, s * 0.31, (0, z - 0.03), (0, z - 0.03), (0.015, 0.47), (0.005, 0.42), iron("c"), chip=0.002, seed=34 + s)
		for dz in (-0.05, 0.05):
			kit.rivet((s * 0.1, -0.022, z + dz), trim(), r=0.009)
	slab("z", z + 0.11, z + 0.26, (0, 0), (0, 0), (0.05, 0.05), (0.006, 0.006), iron(), chip=0.002, seed=36)


BUILD = {"ironking_warhammer": warhammer, "ironking_shield": shield, "ironking_greataxe": greataxe}
ids = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ids = ids or list(BUILD)
OUT.mkdir(parents=True, exist_ok=True)
JOUR.mkdir(parents=True, exist_ok=True)
for item_id in ids:
	kit.reset()
	BUILD[item_id]()
	out = OUT / f"{item_id}.glb"
	kit.save(str(out), str(JOUR / f"{item_id}.png"))
	shutil.copy(out, JOUR / f"{item_id}.glb")
