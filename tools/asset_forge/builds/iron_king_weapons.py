# The Iron King's own weapons (F981 step 2, Claude, Nov 28, 2026): a one-handed warhammer, a round iron shield and an
# iron greataxe, hand-built from the kit like the dwarf's weapons (items_tools.py), in old dark iron with tarnished
# bronze bands. Same layout as items_tools.py, so they sit in his hands exactly where the dwarf's mace / shield /
# great axe sit (src/art/tool_models.gd): grip end at the origin, handle along +Z (Godot +Y), flat side facing -Y.
# They are not items (nobody can pick them up): src/combat/iron_king.gd swaps them in for the stand-in models.
#
#   blender --background --factory-startup --python tools/asset_forge/builds/iron_king_weapons.py -- [id ...]
#
# Writes assets/models/items/ironking_<warhammer|shield|greataxe|sword>.glb (+ a preview in journey/3d/v2_hand_built/items/).
import math
import shutil

import bpy
from mathutils import Vector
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


def scale_all(k, move=(0.0, 0.0, 0.0)):
	"""Grows everything built so far k times round the origin, then moves it (each part keeps its shape)."""
	for o in bpy.data.objects:
		if o.type == "MESH":
			o.location = o.location * k + Vector(move)
			o.scale = o.scale * k


def warhammer():
	# One hand, but a boss's hammer (owner, Nov 28: "the hammer is tiny, make it VERY big"): about 2 m in the game,
	# taller than his chest. A long iron-banded haft, a huge square-faced head (a striking plate on one side, a
	# curved beak on the other, a spike on top), bronze bands round the head. The origin is where his hand holds
	# it, a quarter metre up from the butt (his hand sits 10 cm above the origin: tool_models' grip slide).
	# Nov 29 (owner's look at the 3D moves page): "the hammer bigger, a longer handle below the hand": the haft runs
	# half a metre past his fist now, and the whole hammer grows by a fifth (scale_all at the end).
	z0, top, r = -0.5, 1.58, 0.05
	L = top - z0
	kit.cone(r * 1.08, r * 0.9, L, (0, 0, z0 + L / 2), kit.tex_mat("wood", "dark"), verts=12, bevel=0.006)
	kit.rope_wrap((0, 0, 0), r * 1.08 + 0.004, z0 + 0.04, 0.42, 12, thick=0.013, material=kit.tex_mat("leather", "dark"))
	for zz in (0.46, 0.8, 1.1):  # (iron rings up the haft: it never looks like a plain stick)
		kit.ring(r + 0.006, 0.011, (0, 0, zz), trim(), seg=12)
	kit.cylinder(r + 0.02, 0.08, (0, 0, z0 + 0.04), iron(), verts=8, bevel=0.012)  # (the iron butt cap)
	kit.cone(r + 0.01, 0.006, 0.09, (0, 0, z0 - 0.04), iron(), rot=(180, 0, 0), verts=8)  # (and its short spike)
	z = 1.42
	langets(z - 0.15, r * 1.05, n=3, length=0.42)
	kit.tbox("iron", (0.25, 0.22, 0.36), (0, 0, z), variant="dark", bevel=0.026)  # the eye block round the haft
	for zz in (z - 0.15, z + 0.15):
		kit.box((0.27, 0.24, 0.045), (0, 0, zz), trim(), bevel=0.01, wobble=0.003)
	# the face: a thick block widening toward the striking end, with a chunky striking plate
	slab("x", 0.12, 0.37, (0, z), (0, z), (0.2, 0.27), (0.24, 0.31), iron(), chip=0.008, seed=2)
	slab("x", 0.365, 0.44, (0, z), (0, z), (0.27, 0.34), (0.25, 0.32), iron("b"), chip=0.006, seed=3)
	kit.box((0.05, 0.25, 0.045), (0.25, 0, z), trim(), bevel=0.008, wobble=0.003)  # (a bronze band round the face)
	for dy in (-1, 1):
		for dz in (-1, 1):
			kit.rivet((0.2, dy * 0.11, z + dz * 0.11), trim(), r=0.016)
	# the beak: tapering, bending down to a blunt point
	slab("x", -0.12, -0.3, (0, z), (0, z - 0.03), (0.17, 0.24), (0.09, 0.12), iron(), chip=0.006, seed=4)
	slab("x", -0.295, -0.44, (0, z - 0.03), (0, z - 0.11), (0.095, 0.125), (0.016, 0.024), iron(), chip=0.004, seed=5)
	# the top spike (square, sharp)
	slab("z", z + 0.17, z + 0.46, (0, 0), (0, 0), (0.13, 0.13), (0.012, 0.012), iron(), chip=0.004, seed=6)
	kit.ring(0.075, 0.02, (0, 0, z + 0.19), trim(), seg=10)
	kit.ring(r + 0.006, 0.011, (0, 0, -0.3), trim(), seg=12)  # (a ring on the long end below the hand too)
	scale_all(1.2)


def shield():
	# A big round iron shield (owner, Nov 28: "way too small, and it sits right in his hand"): 1.36 m across in the
	# game (half his height), a dished face of iron plates round a big spiked boss, a tarnished bronze rim, rivet
	# rings. Its back is made for HIS arm: the origin is the middle of a grip bar his hand closes round (the bar
	# runs across the hand, 15 cm behind the shield so his gauntlet never touches the plates), and a leather strap
	# round his forearm further down; the shield's middle sits over his forearm, not over his fist.
	r = 0.36
	face = kit.tcyl("iron", r - 0.02, 0.04, (0, 0, 0), rot=(90, 0, 0), verts=32, variant="dark")
	kit.roughen(face, amount=0.003, cuts=1, seed=11)
	kit.ring(r - 0.012, 0.026, (0, 0, 0), trim(), rot=(90, 0, 0), seg=32)
	# the outer ring of plates: eight curved iron segments with seams 1.2 cm apart (no shimmer), on the face
	for k in range(8):
		a0, a1 = 2 * math.pi * k / 8 + 0.03, 2 * math.pi * (k + 1) / 8 - 0.03
		v, f = [], []
		n = 6
		for i in range(n + 1):
			a = a0 + (a1 - a0) * i / n
			for rr in (0.17, r - 0.05):
				for yy in (-0.021, -0.034):
					v.append((math.cos(a) * rr, yy, math.sin(a) * rr))
		for i in range(n):
			b, c = i * 4, (i + 1) * 4
			f += [(b + 1, c + 1, c + 3, b + 3), (b, b + 2, c + 2, c), (b + 2, b + 3, c + 3, c + 2), (b, c, c + 1, b + 1)]
		f += [(0, 1, 3, 2), (n * 4 + 2, n * 4 + 3, n * 4 + 1, n * 4)]
		o = kit._mesh_obj("plate", v, f, iron("b" if k % 2 else "c"), smooth=False)
		kit.roughen(o, amount=0.003, cuts=1, seed=20 + k)
		kit.rivet((math.cos((a0 + a1) / 2) * (r - 0.07), -0.038, math.sin((a0 + a1) / 2) * (r - 0.07)), trim(), r=0.011)
		kit.rivet((math.cos((a0 + a1) / 2) * 0.19, -0.038, math.sin((a0 + a1) / 2) * 0.19), trim(), r=0.009)
	# the boss: a bronze-ringed iron dome with a thick square spike
	kit.ring(0.13, 0.016, (0, -0.03, 0), trim(), rot=(90, 0, 0), seg=18)
	kit.cylinder(0.12, 0.03, (0, -0.036, 0), iron(), rot=(90, 0, 0), verts=16, bevel=0.012)
	kit.gem((0, -0.06, 0), (0.085, 0.04, 0.085), iron("b"), seed=12)
	o = slab("z", 0, 0.13, (0, 0), (0, 0), (0.05, 0.05), (0.006, 0.006), iron(), chip=0.002, seed=13)
	o.rotation_euler = (math.radians(90), 0, 0)  # (+Z turned to -Y: out of the face)
	o.location = (0, -0.085, 0)
	# grown to his size, then slid so the grip bar is at the origin: the back 15 cm in front of it (-Y), and the
	# shield's middle 18 cm down his forearm (-Z: the hand's fingers point +Z)
	K, BACK, MID = 1.9, 0.26, -0.18  # (round 2, Nov 28: 15 cm still cut through his fist)
	scale_all(K, (0, -BACK - 0.02 * K, MID))
	yb = -BACK  # (the back face of the shield)
	wood, lea = kit.tex_mat("wood", "dark"), kit.tex_mat("leather", "dark")
	for dz in (0.2, -0.2):  # two battens across the back
		kit.box((1.1, 0.05, 0.1), (0, yb + 0.025, MID + dz), wood, bevel=0.01, wobble=0)
	# the grip bar (along X: across his fist) on two iron brackets standing on the upper batten's level
	kit.cylinder(0.035, 0.3, (0, 0, 0), wood, rot=(0, 90, 0), verts=10, bevel=0.004)
	kit.rope_wrap((0, 0), 0.037, -0.1, 0.1, 9, thick=0.01, axis="x", material=lea)
	for sx in (-1, 1):
		kit.box((0.05, BACK + 0.02, 0.07), (sx * 0.17, -BACK / 2 + 0.01, 0), iron(), bevel=0.008, wobble=0)
		kit.rivet((sx * 0.17, yb - 0.005, 0.0), trim(), r=0.02)
	# the forearm strap (a leather loop round his arm, its axis along the arm), riveted to the lower batten
	kit.ring(0.1, 0.014, (0, -0.07, MID - 0.17), lea, rot=(0, 0, 0), seg=20)
	kit.box((0.14, 0.03, 0.06), (0, yb + 0.02, MID - 0.17), kit.tex_mat("leather", "a"), bevel=0.006, wobble=0)
	for sx in (-1, 1):
		kit.rivet((sx * 0.05, yb + 0.04, MID - 0.17), trim(), r=0.014)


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
	# Nov 28: grown with the hammer. Nov 29 (owner): "the axe must be 2x bigger": twice that again.
	scale_all(2.5)


def sword():
	# Phase 3 (owner, Nov 29): "a one-handed sword, but quite large". A leather grip with an iron pommel, a heavy iron
	# cross-guard with bronze bands and knobbed ends, and a long blade with a raised middle ridge, lighter worn edges
	# and a strong point. Same layout as the dwarf's sword: grip end at the origin, blade along +Z, flat side -Y.
	# Nov 30 (owner's look at page v4): "he holds it at the very end of the grip; narrower and longer". Things held
	# keep their own size (his 2x fist is as long as the dwarf's grip is), so the grip is the dwarf sword's length
	# again (0.2 m: his fist covers it right up to the guard), and the blade is longer (1.75 m) and narrower (16 cm).
	r = 0.033
	kit.cone(r, r * 0.92, 0.22, (0, 0, 0.11), kit.tex_mat("wood", "dark"), verts=10, bevel=0.004)
	kit.rope_wrap((0, 0, 0), r + 0.003, 0.045, 0.205, 9, thick=0.009, material=kit.tex_mat("leather", "dark"))
	kit.gem((0, 0, 0.015), (0.085, 0.085, 0.07), iron(), seed=50)  # the pommel
	kit.ring(r + 0.007, 0.011, (0, 0, 0.05), trim(), seg=10)
	# the guard: a thick iron bar, a bronze band round its middle, knobs on its ends
	gz = 0.25
	slab("x", -0.3, 0.3, (0, gz), (0, gz), (0.09, 0.075), (0.09, 0.075), iron(), chip=0.007, seed=51)
	kit.box((0.14, 0.11, 0.1), (0, 0, gz), trim(), bevel=0.012, wobble=0.003)
	for sx in (-1, 1):
		kit.gem((sx * 0.315, 0, gz - 0.012), (0.085, 0.085, 0.085), iron("b"), seed=52 + sx)
		kit.rivet((sx * 0.17, -0.046, gz), trim(), r=0.014)
	# the blade: a little narrower toward the point, then the point
	z0, z1, z2 = gz + 0.035, 1.72, 2.07
	slab("z", z0, z1, (0, 0), (0, 0), (0.16, 0.05), (0.125, 0.04), iron(), chip=0.007, seed=55)
	slab("z", z1 - 0.01, z2, (0, 0), (0, 0), (0.127, 0.041), (0.014, 0.01), iron(), chip=0.004, seed=56)
	for sx in (-1, 1):  # the sharpened edges: lighter, thinner, along both sides
		slab("z", z0 + 0.03, z1, (sx * 0.074, 0), (sx * 0.058, 0), (0.022, 0.026), (0.018, 0.02), iron("c"), chip=0.002, seed=57 + sx)
	slab("z", z0 + 0.03, z1 + 0.2, (0, 0), (0, 0), (0.03, 0.066), (0.012, 0.046), iron("b"), chip=0.003, seed=60)  # the ridge
	kit.box((0.18, 0.07, 0.06), (0, 0, z0 + 0.02), trim(), bevel=0.012, wobble=0.003)  # (a bronze collar where it meets the guard)


BUILD = {"ironking_warhammer": warhammer, "ironking_shield": shield, "ironking_greataxe": greataxe, "ironking_sword": sword}
ids = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ids = ids or list(BUILD)
OUT.mkdir(parents=True, exist_ok=True)
JOUR.mkdir(parents=True, exist_ok=True)
for item_id in ids:
	kit.reset()
	BUILD[item_id]()
	out = OUT / f"{item_id}.glb"
	# (the hammer and the shield keep their authored origin: where his hand holds them)
	kit.save(str(out), str(JOUR / f"{item_id}.png"), recenter=item_id in ("ironking_greataxe", "ironking_sword"))
	shutil.copy(out, JOUR / f"{item_id}.glb")
