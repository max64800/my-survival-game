# Cinderhold Foundry's star traps (F988 build step 2, Dec 3): the models the dungeon adds to the forge traps
# (dungeon_forge_traps.py: the swinging crucible is reused from there). Same parts and paintings (iron, wood, links).
# Plan: docs/design/zone1-dungeons/2026-11-30-cinderhold-decisions.md ("Star traps").
#
#   blender --background --factory-startup --python builds/dungeon_cinderhold_traps.py -- <out_dir> [only=...] [grey=1]
#
# Axes like the mine set: x across, y up, z = front. Origin bottom-centre, on the floor top (y = 0) unless told.
#   cinder_girder        an iron I-beam 11.98 m long along z (the First Bridge has no ceiling: the swinging crucibles
#                        hang from it, its ends meet the two rooms' ceilings). Origin = the girder's underside middle.
#   mould_lid            a heavy iron lid over a casting mould: four riveted plates on crossed straps, a lifting ring;
#                        1.98 m square, its top 0.24 m up (it lies flush with the brick floor). One part: "model"
#   mould_lid_cracked    the same lid split and sagging, molten metal glowing through its cracks (the clue). Stand on
#                        it and it breaks (DungeonBuild "floor"). One part: "model"
#   trap_chain_drop      the Chain Bridge's dropping section: an iron-banded plank deck 3.96 x 3.98 m, hinged at its
#                        back bottom edge (origin; placed 1 cm over the floor piece's bottom, its top flush; along +z), a cracked
#                        iron plate at its front end. Two iron posts behind the hinge, a chain from each post's top to
#                        the deck's front corners (the game swings the deck down round x and re-aims the chains).
#                        Parts: "deck", "frame" (posts, hinge pins), "chain_l", "chain_r"
#   trap_ash_fold        the Ash Stair's east half (F988 step 2, owner Dec 4: "folds into a slide"): 20 iron steps (0.5 m
#                        up, 0.5 m deep) from z +5 (y 0) up to z -5 (y 10), each a riveted plate hinged at its back top
#                        edge, ash lying on them; a sloped iron bed under them between two side beams. The game tips every
#                        step 45 degrees round its hinge (front down): they lie flat on the bed, a slide. 1.68 m wide.
#                        Parts: "ramp" (bed, beams, hinge pins), "tread_00".."tread_19" (step i: top at 0.5 (i + 1),
#                        hinge at z = 4.5 - 0.5 i)
#   trap_chest_spikes_brick  the brick dungeons' spike chest (F1282, F1291, owner Dec 8: the wooden platform was "far
#                        too obvious"): no floor of its own, it lies on the room's own brick floor (origin = the floor
#                        top). 2 x 4 m like dungeon_mine.trap_chest_spikes (the chest's square z = -1, the square you
#                        stand on z = +1), the same 28 spike holes, but only small sooty iron rings with a dark hole,
#                        1.5 cm over the bricks, half hidden under coal dust and ash. Parts "floor" (rings, dust) and
#                        "spikes" (built up, tips 0.62 m over the floor; the game hides them 0.62 m down, slams them up)
#   trap_slag_barrel     the Ash Stair's rolling slag drum (F1283, owner Dec 8: instead of the folding steps): a long
#                        iron drum lying on its side along x (3.0 m: it fills the stair's width, so you hide in a side
#                        niche or jump it), four hoops, both ends crusted with slag glowing in its cracks. Its hoops
#                        touch the floor; origin = that bottom line's middle (it rolls round its middle, DRUM_R up).
#                        One part: "model"
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import shack_v2 as S  # noqa: E402
import dungeon_rootwood as R  # noqa: E402  (meshes, save_parts, pictures; same OUT/ONLY/GREY)
import dungeon_forge_traps as F  # noqa: E402  (iron, rivet, chain_line)
import dungeon_junk as DJ  # noqa: E402  (ASH: the ash painting)

J, T = K.J, K.T
meshes = R.meshes
iron, rivet = F.iron, F.rivet

GIRDER_LEN = 11.98
LID = 1.98            # a lid's width (1 cm inside its 2 m cell each side: no shimmer with the floor pieces)
LID_TOP = 0.24
DECK_W, DECK_L, DECK_T = 3.96, 3.98, 0.24
POST_X, POST_Z, POST_H = 1.8, -0.3, 2.3
FY = 0.25             # the bridge floor's top over the deck's origin (the deck lies flush in it; posts and pins stand on it)
CHAIN_FRONT = 3.85    # where the chains hold the deck (z), at its front corners (x = +-POST_X)


def cinder_girder():
	"""An I-beam along z, its underside at y 0: top and bottom flanges, a web, rivets, two end plates."""
	L = GIRDER_LEN
	d, w = 0.26, 0.3
	iron((0, d - 0.026, 0), (w, 0.052, L), "dark")
	iron((0, 0.026, 0), (w - 0.02, 0.052, L - 0.02), "dark")
	iron((0, d / 2, 0), (0.07, d - 0.1, L - 0.04), "a")
	for k in range(int(L / 0.45)):
		z = -L / 2 + 0.3 + k * 0.45
		for sx in (-1, 1):
			rivet((sx * 0.06, 0.052 + 0.012, z), 0.016)
	for sz in (-1, 1):   # stiffening plates every 1.5 m, and at the ends
		for k in range(9):
			z = -L / 2 + 0.5 + k * 1.37
			iron((0.075 * sz, d / 2, z), (0.08, d - 0.11, 0.03), "b", bevel=0.004)


def _lid_plate(cx, cz, sx, sz, top, tilt=(0.0, 0.0), v=None):
	# F1285 (owner, Dec 8: the black breaking floor "doesn't match"): warm rusty plates, not black iron, so the lids
	# sit in the red brick floor like the rest of the foundry.
	o = K.blk((cx, top - 0.06, cz), (sx, 0.12, sz), T("rust", v), bevel=0.012, rx=tilt[0], rz=tilt[1])
	o["role"] = "iron"
	return o


def mould_lid(cracked=False):
	h = LID / 2
	top = LID_TOP
	# the rim frame underneath (a hand's depth of thick iron round the edge), cut in four bars
	for s in (-1, 1):
		K.blk((0, 0.06, s * (h - 0.07)), (LID - 0.02, 0.12, 0.14), T("rust", "dark"), bevel=0.01)
		K.blk((s * (h - 0.07), 0.06, 0), (0.14, 0.12, LID - 0.3), T("rust", "dark"), bevel=0.01)
	gap = 0.07 if cracked else 0.02
	q = (LID - 0.04 - gap) / 2
	rng = K.rng
	for i, sx in enumerate((-1, 1)):
		for j, sz in enumerate((-1, 1)):
			cx, cz = sx * (gap / 2 + q / 2), sz * (gap / 2 + q / 2)
			tilt = (0.0, 0.0)
			sag = 0.0
			if cracked and (i + j) % 2 == 0:   # two plates have sunk and tipped toward the middle
				tilt = (sz * rng.uniform(1.5, 2.6), -sx * rng.uniform(1.5, 2.6))
				sag = rng.uniform(0.02, 0.035)
			_lid_plate(cx + J(0.004), cz + J(0.004), q - 0.01, q - 0.01, top - sag, tilt)
			for a in ((-1, 1) if sag == 0.0 else ()):   # rivets round each plate (the sunk ones' have popped out)
				for b in (-1, 1):
					rivet((cx + a * (q / 2 - 0.08), top - sag + 0.008, cz + b * (q / 2 - 0.08)), 0.02)
	# crossed straps over the joints, bolted (the cracked lid's are snapped in the middle)
	if cracked:
		for s in (-1, 1):
			iron((s * 0.52, top + 0.012, 0), (0.6, 0.03, 0.12), "b", bevel=0.005, ry=s * 6.0)
			iron((0, top + 0.012, s * 0.52), (0.12, 0.03, 0.6), "b", bevel=0.005, ry=-s * 5.0)
	else:
		iron((0, top + 0.012, 0), (LID - 0.14, 0.03, 0.13), "b", bevel=0.005)
		iron((0, top + 0.033, 0), (0.13, 0.03, LID - 0.14), "b", bevel=0.005)
		for k in (-0.7, -0.35, 0.35, 0.7):
			rivet((k, top + 0.03, 0), 0.02)
			rivet((0, top + 0.052, k), 0.02)
	# the lifting ring on its boss (one corner plate)
	boss = (0.5, 0.5)
	kit.cylinder(0.07, 0.04, K.G((boss[0], top + 0.02, boss[1])), T("iron", "dark"), verts=10)
	kit.ring(0.09, 0.02, K.G((boss[0] + 0.07, top + 0.06, boss[1])), T("iron", "dark"), rot=(0, 0, 0), seg=14)
	if not cracked:
		return
	# molten metal glowing up through the cracks: a hot bed just under the plates, and glowing slivers in the gaps
	hot = kit.mat("fire", 0.0, rough=0.4, glow=1.3)   # (F1285: fire_core at 3.0 bloomed white: orange-red now)
	bed = K.blk((0, top - 0.17, 0), (LID - 0.32, 0.04, LID - 0.32), hot, bevel=0.004)
	bed["role"] = "glow"
	for s in (-1, 1):
		g = K.blk((0, top - 0.035, s * 0.45 + J(0.02)), (0.05, 0.05, 0.5), hot, bevel=0.004, ry=J(8.0))
		g["role"] = "glow"
		g = K.blk((s * 0.45 + J(0.02), top - 0.035, 0), (0.5, 0.05, 0.05), hot, bevel=0.004, ry=J(8.0))
		g["role"] = "glow"
	for (x, z, a) in ((-0.42, -0.3, 30.0), (0.35, 0.42, -50.0), (0.48, -0.5, 70.0)):   # hairline cracks across plates
		g = K.blk((x, top - 0.004, z), (0.32, 0.014, 0.018), hot, bevel=0.002, ry=a)
		g["role"] = "glow"
	for (x, z, s) in ((-0.55, 0.6, 0.1), (0.2, -0.7, 0.08)):   # cold splashes of metal (soot-dark) on top
		S.boulder((x, top + 0.008, z), s, 0.01, s * 0.8, m=T("rust", "dark"), floor=top + 0.002)


def mould_lid_cracked():
	mould_lid(True)


def trap_chain_drop():
	d0 = meshes()
	# the deck, lying along +z from its hinge (z 0) to its front (z DECK_L): planks across, iron bands along
	n = 9
	pw = DECK_L / n
	for i in range(n):
		z = pw * (i + 0.5)
		if z > DECK_L - 0.95:
			continue   # (the cracked plate's place)
		L = DECK_W - K.rng.uniform(0.0, 0.06)
		o = K.blk((J(0.02), DECK_T - 0.06, z), (L, 0.12, pw - 0.025), T("wood"), bevel=0.012, ry=J(0.6))
		o["role"] = "board"
	for x in (-1.5, 0.0, 1.5):   # joists under the planks
		o = K.blk((x, 0.07, (DECK_L - 0.9) / 2 + 0.02), (0.18, 0.12, DECK_L - 0.92), T("wood", "dark"), bevel=0.012)
		o["role"] = "board"
	for x in (-1.85, -0.75, 0.75, 1.85):   # iron bands along the planks, bolted
		iron((x, DECK_T + 0.01, (DECK_L - 0.95) / 2), (0.1, 0.022, DECK_L - 1.0), "dark", bevel=0.004)
		for k in range(6):
			rivet((x, DECK_T + 0.024, 0.2 + k * 0.55), 0.016)
	# the cracked iron plate at its front: two halves, the crack between them a dark split, one half sagging
	for s in (-1, 1):
		iron((s * 0.995, DECK_T - 0.07 - (0.015 if s > 0 else 0.0), DECK_L - 0.47), (1.95, 0.14, 0.9), "a", bevel=0.01,
			rz=(1.2 if s > 0 else 0.0))
		for k in (-0.6, 0.6):
			rivet((s * 0.995 + k, DECK_T + 0.008 - (0.03 if s > 0 else 0.0), DECK_L - 0.12), 0.02)
	iron((0, 0.07, DECK_L - 0.47), (DECK_W - 0.06, 0.1, 0.8), "dark", bevel=0.01)   # its frame underneath
	for (x, a) in ((-0.3, 20.0), (0.45, -35.0)):   # hairline cracks running off the split
		K.blk((x, DECK_T - 0.003 - (0.016 if x > 0 else 0.0), DECK_L - 0.45), (0.5, 0.012, 0.02), kit.mat("charcoal", 0.0, rough=0.9), bevel=0.002, ry=a)
	for s in (-1, 1):   # the chains' eyes at the front corners, the hinge straps at the back
		kit.ring(0.06, 0.018, K.G((s * POST_X, DECK_T + 0.05, CHAIN_FRONT)), T("iron", "dark"), rot=(0, 0, 90), seg=12)
	for x in (-1.4, 0.0, 1.4):
		iron((x, DECK_T + 0.008, 0.2), (0.09, 0.016, 0.36), "dark", bevel=0.003)
		for zz in (0.08, 0.3):
			rivet((x, DECK_T + 0.018, zz), 0.012)
	deck = meshes() - d0
	f0 = meshes()
	for x in (-1.4, 0.0, 1.4):   # the hinge pins (on the bridge's floor, behind the deck)
		kit.cylinder(0.04, 0.34, K.G((x, FY + 0.035, 0.0)), T("iron", "b"), rot=(0, 90, 0), verts=10)   # (on the deck's back edge)
		for s in (-1, 1):
			iron((x + s * 0.2, FY + 0.06, -0.05), (0.06, 0.1, 0.12), "dark")   # (5 mm over the floor: no face on the foot plates')
	for s in (-1, 1):   # two iron posts with a pulley head; a foot plate bolted to the floor
		x = s * POST_X
		iron((x, FY + 0.03, POST_Z), (0.42, 0.06, 0.42), "dark", bevel=0.01)
		for a in (-1, 1):
			for b in (-1, 1):
				rivet((x + a * 0.15, FY + 0.064, POST_Z + b * 0.15), 0.018)
		kit.taper(0.26, 0.26, 0.2, 0.2, POST_H - 0.25, K.G((x, FY + 0.06, POST_Z)), T("iron", "a"))
		iron((x, FY + POST_H - 0.12, POST_Z), (0.3, 0.2, 0.3), "dark", bevel=0.012)
		kit.cylinder(0.11, 0.08, K.G((x, FY + POST_H + 0.02, POST_Z + 0.06)), T("iron", "b"), rot=(0, 90, 0), verts=14)
	frame = meshes() - f0
	parts = {"deck": deck, "frame": frame}
	for s, nm in ((-1, "chain_l"), (1, "chain_r")):
		c0 = meshes()
		top = Vector((s * POST_X, FY + POST_H + 0.02, POST_Z + 0.06))
		eye = Vector((s * POST_X, DECK_T + 0.05, CHAIN_FRONT))
		dv = (eye - top).normalized()
		F.chain_line(top + dv * 0.1, eye + dv * 0.03, major=0.055, minor=0.016)
		parts[nm] = meshes() - c0
	return parts


FOLD_N, FOLD_HALF = 20, 0.74   # the steps; a step's half width (the beams' inner faces at +-0.76)
SQ2 = math.sqrt(2.0)


def _slope_box(z0, z1, off, thick, x, w, m):
	"""A box lying along the stair's slope (y = 5 - z) from z0 to z1 (z0 < z1): its middle `off` m (straight out from
	the slope, up = +) off the line, `thick` thick that way, w wide (x)."""
	zc = (z0 + z1) / 2
	c = (x, 5.0 - zc + off * SQ2, zc)
	return K.blk(c, (w, thick, (z1 - z0) * SQ2), m, bevel=0.012, rx=45.0)


def trap_ash_fold():
	ash = DJ.ASH
	r0 = meshes()
	# the bed: dark iron 13 cm under the slope (a folded step's 12 cm plate lies on it with 1 cm to spare), ash drifts on it
	_slope_box(-5.0, 4.72, -0.21, 0.16, 0.0, 2 * 0.81, T("iron", "dark"))
	for k in range(7):
		z = -4.2 + k * 1.35 + J(0.15)
		x = K.rng.uniform(-0.45, 0.45)
		o = K.blk((x, 5.0 - z - 0.13 * SQ2 + 0.012 * SQ2, z), (K.rng.uniform(0.3, 0.6), 0.02, K.rng.uniform(0.3, 0.5)), ash(),
			bevel=0.006, rx=45.0, ry=J(10.0))
		o["role"] = "ash"
	# the two side beams: a hand over the steps' noses, riveted plates along them
	for sx in (-1, 1):
		x = sx * 0.80
		_slope_box(-5.0, 4.72, 0.141, 0.78, x, 0.08, T("iron", "a"))
		for k in range(9):
			z = -4.4 + k * 1.1
			rivet((x + sx * 0.042, 5.0 - z + 0.45, z), 0.022)
			rivet((x + sx * 0.042, 5.0 - z - 0.1, z), 0.022)
	# the hinge pins: from each beam into each step's back edge (1 cm off it)
	for i in range(FOLD_N):
		zb, top = 4.5 - 0.5 * i, 0.5 * (i + 1)
		for sx in (-1, 1):
			kit.cylinder(0.03, 0.06, K.G((sx * (FOLD_HALF + 0.035), top - 0.06, zb + 0.03)), T("iron", "b"), rot=(0, 90, 0), verts=8)
	parts = {"ramp": meshes() - r0}
	# the steps: riveted plates, three grip bars across, ash on most of them
	for i in range(FOLD_N):
		t0 = meshes()
		zb, top = 4.5 - 0.5 * i, 0.5 * (i + 1)
		D = 0.69
		iron((J(0.004), top - 0.06, zb + D / 2), (2 * FOLD_HALF, 0.12, D), "a" if i % 3 else "b", bevel=0.012)
		for k in (0.16, 0.35, 0.54):
			iron((0, top + 0.009, zb + k), (2 * FOLD_HALF - 0.2, 0.02, 0.05), "dark", bevel=0.004)
		for a in (-1, 1):
			for b in (0.07, D - 0.07):
				rivet((a * (FOLD_HALF - 0.07), top + 0.004, zb + b), 0.018)
		if i % 4 != 3:
			o = K.blk((K.rng.uniform(-0.4, 0.4), top + 0.026, zb + K.rng.uniform(0.25, 0.45)),
				(K.rng.uniform(0.35, 0.7), 0.018, K.rng.uniform(0.18, 0.3)), ash(), bevel=0.006, ry=J(14.0))
			o["role"] = "ash"
		parts["tread_%02d" % i] = meshes() - t0
	return parts


SPIKE_HOLE = 0.042   # = dungeon_mine.SPIKE_HOLE


def poison_point(r, x, y0, z, metal):
	"""F1386 (owner, Dec 13): a spike's 0.62 m point, forged iron with its last 12 cm smeared green (the same poison as
	the spear walls, F1232): two cones end to end with one outline, so nothing sticks out."""
	rm = r + (0.003 - r) * (0.50 / 0.62)
	kit.cone(r, rm, 0.50, K.G((x, y0 + 0.25, z)), metal, verts=10, bevel=0.0)
	kit.cone(rm, 0.003, 0.12, K.G((x, y0 + 0.56, z)), kit.mat("poison", 0.0, rough=0.45, glow=0.35), verts=10, bevel=0.0)



def trap_chest_spikes_brick():
	floor0 = meshes()
	chest_sq = []
	for k in range(12):  # round the chest (its 0.9 x 0.6 m spot stays clear)
		a = k * math.tau / 12 + math.radians(15)
		chest_sq.append((0.8 * math.cos(a), 0.8 * math.sin(a)))
	stand_sq = [(x, z) for x in (-0.72, -0.24, 0.24, 0.72) for z in (-0.72, -0.24, 0.24, 0.72)]
	holes = [(hx, -1.0 + hz) for hx, hz in chest_sq] + [(hx, 1.0 + hz) for hx, hz in stand_sq]
	soot = kit.mat("charcoal", 0.05, rough=0.95)
	for hx, hz in holes:
		# the hole: a black disc, a thin sooty iron ring round it (both 1.5 cm over the bricks: no shimmer)
		kit.cylinder(SPIKE_HOLE, 0.006, K.G((hx, 0.018, hz)), kit.mat("charcoal", -0.1, rough=1.0), verts=12, bevel=0.0)
		kit.ring(SPIKE_HOLE + 0.01, 0.007, K.G((hx, 0.024, hz)), T("rust", "dark"), rot=(0, 0, 0), seg=12)
	# coal dust and ash drifted over the floor (a foundry's dirt, nothing like a trap), some over the rings
	ash = DJ.ASH
	for k in range(9):
		x, z = K.rng.uniform(-0.75, 0.75), K.rng.uniform(-1.85, 1.85)
		if abs(z + 1.0) < 0.4 and abs(x) < 0.5:
			continue   # (the chest's own spot stays clear)
		o = K.blk((x, 0.034 + 0.004 * (k % 3), z), (K.rng.uniform(0.3, 0.6), 0.012, K.rng.uniform(0.2, 0.45)),
			soot if k % 2 else ash(), bevel=0.005, ry=K.rng.uniform(0.0, 180.0))
		o["role"] = "ash"
	floor = meshes() - floor0
	before = meshes()
	for hx, hz in holes:  # rusty spikes, up (tip 0.62 m over the floor); hidden, their tips wait just under the rings
		kit.cylinder(SPIKE_HOLE - 0.006, 0.3, K.G((hx, -0.15, hz)), T("rust", "dark"), verts=10, bevel=0.003)
		poison_point(SPIKE_HOLE - 0.006, hx, -0.002, hz, T("iron", "a"))
	spikes = meshes() - before
	return {"floor": floor, "spikes": spikes}


DRUM_R, DRUM_L = 0.435, 3.0   # the hoops' outside radius (they touch the floor) and the drum's length


def trap_slag_barrel():
	y = DRUM_R
	body = 0.4
	# the drum: a 9-sided iron barrel (nothing perfectly round), a little fatter in the middle, four hoops round it
	kit.cylinder(body, DRUM_L, K.G((0, y, 0)), T("iron", "dark"), rot=(0, 90, 0), verts=11, bevel=0.02)
	kit.cylinder(body + 0.012, DRUM_L * 0.6, K.G((0, y, 0)), T("rust", "dark"), rot=(0, 90, 0), verts=11, bevel=0.02)
	for x in (-1.32, -0.45, 0.45, 1.32):
		kit.ring(DRUM_R - 0.03, 0.03, K.G((x + J(0.03), y, 0)), T("iron", "a"), rot=(0, 90, 0), seg=14)
	for s in (-1, 1):
		ex = s * DRUM_L / 2
		kit.ring(body - 0.01, 0.035, K.G((ex - s * 0.02, y, 0)), T("iron", "b"), rot=(0, 90, 0), seg=14)   # the rim
		# the slag crust over its open end: a lumpy dark lid, sunk a little into the rim, glowing in its cracks
		kit.cylinder(body - 0.05, 0.07, K.G((ex - s * 0.01, y, 0)), T("rust", "dark"), rot=(0, 90, 0),
			verts=9, bevel=0.015)
		for k in range(5):
			a = k * math.tau / 5 + J(0.4)
			r = K.rng.uniform(0.08, 0.22)
			K.blk((ex + s * 0.04, y + r * math.sin(a), r * math.cos(a)), (0.08, K.rng.uniform(0.1, 0.17), K.rng.uniform(0.1, 0.17)),
				T("iron", "dark"), bevel=0.02, rx=K.rng.uniform(0, 90), ry=J(20.0))
		hot = kit.mat("fire", 0.0, rough=0.4, glow=1.3)
		for k in range(3):
			a = k * math.tau / 3 + 0.5 + J(0.3)
			K.blk((ex + s * 0.031, y + 0.12 * math.sin(a), 0.12 * math.cos(a)), (0.012, 0.03, 0.2), hot, bevel=0.004,
				rx=math.degrees(a) + J(15.0))
	# slag dribbled down its side, and a few dents (it has rolled down this stair a thousand times)
	for k in range(6):
		x = K.rng.uniform(-1.2, 1.2)
		a = K.rng.uniform(0.0, math.tau)
		K.blk((x, y + (body + 0.005) * math.sin(a), (body + 0.005) * math.cos(a)), (K.rng.uniform(0.12, 0.3), 0.03, 0.08),
			T("rust", "dark"), bevel=0.01, rx=90.0 - math.degrees(a))
	return {"model": meshes()}


BUILDS = {"cinder_girder": cinder_girder, "mould_lid": mould_lid, "mould_lid_cracked": mould_lid_cracked,
	"trap_chain_drop": trap_chain_drop, "trap_ash_fold": trap_ash_fold,
	"trap_chest_spikes_brick": trap_chest_spikes_brick, "trap_slag_barrel": trap_slag_barrel}

if __name__ == "__main__":
	for name, fn in BUILDS.items():
		if R.ONLY and name not in R.ONLY:
			continue
		K.rng.seed(sum(map(ord, name)))
		kit.reset()
		groups = fn()
		if R.GREY:
			S.make_grey()
		else:
			S.paint3()
		parts = R.save_parts(name, groups)
		R.pictures(name, parts)
