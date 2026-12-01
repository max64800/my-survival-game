# The great press (F984, Nov 30: The Hammerfall Works, build step 3; sheet docs/art/dungeon-model-sheets/trap_press.md).
# No concept picture (ChatGPT refused this one, Nov 20): a giant screw press in the forge traps' own parts (hewn logs,
# chisel-cut stones, dark iron; dungeon_forge_traps.py / dungeon_rootwood.py), so it matches the other traps.
#
#   blender --background --factory-startup --python builds/dungeon_press.py -- <out_dir> [grey=1]
#
# Axes like the mine set: x across, y up, z = front. Origin bottom-centre, on the floor top (y = 0). Built in its
# rest pose (the platen up). The Press Hall is 8 m tall: its ceiling sits 7.75 m over the floor top.
#   trap_press   a 4 x 4 m timber frame (four hewn posts on stone footings, a log ring on top, a head of two logs
#                round an iron nut in the middle) over a stone bed whose middle slabs are sunk and cracked (the dented
#                floor: the clue). A thick wooden screw runs down through the nut onto an iron-banded platen
#                (3 x 3 m, 0.5 m thick) hanging PRESS_DROP m over the bed. A capstan (two crossed bars) on the screw.
#                In front of the bed and behind it an iron plate on the floor, an iron rod from it to the bed: the
#                bait plates. Parts: "frame" (stays: footings, posts, logs, nut, bed, plates), "screw" (turns round y
#                and drops with the platen), "platen" (drops PRESS_DROP m). The game: MineTraps "press".
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import shack_v2 as S  # noqa: E402
import dungeon_rootwood as R  # noqa: E402  (meshes, chisel_slab, save_parts, pictures; same OUT/ONLY/GREY)
import dungeon_forge_traps as F  # noqa: E402  (iron, rivet)

J, T = K.J, K.T
meshes = R.meshes
iron, rivet = F.iron, F.rivet

BED_TOP = 0.12        # the stone bed's top (the platen lands 1 cm over it)
PRESS_DROP = 2.2      # how far the platen falls (MineTraps.PRESS_DROP)
PL_HALF = 1.5         # the platen's half width (MineTraps.PRESS_HALF)
PL_T = 0.5
PL_BOT = BED_TOP + 0.01 + PRESS_DROP   # its bottom, up
POST = 1.85           # the posts' middles, out from the middle (x and z)
POST_R = 0.2
RING_Y, RING_R = 4.75, 0.17     # the log ring along z (on the posts), the x logs on top of it
HEAD_Y, HEAD_Z, HEAD_R = 5.04, 0.37, 0.15
SCREW_R, THREAD = 0.16, 0.202   # the screw's core and its thread's outer edge
NUT = 0.207           # the nut's faces, out from the screw's middle (5 mm off the thread: touching, never inside)
SCREW_TOP = 7.3
HUB_Y = 3.2
PLATE_Z = 2.45        # the bait plates' middles, in front and behind (MineTraps.PRESS_PLATE_Z)


def trap_press():
	f0 = meshes()
	# --- the stone bed: 3 x 3 chisel-cut slabs; the middle one and two more sunk and cracked (the dents)
	step = 3.3 / 3
	sunk = {(1, 1): 0.045, (0, 1): 0.025, (1, 2): 0.03}
	for ix in range(3):
		for iz in range(3):
			cx, cz = -1.65 + step * (ix + 0.5), -1.65 + step * (iz + 0.5)
			d = sunk.get((ix, iz), 0.0)
			if (ix, iz) == (1, 1):   # cracked in two, each half tipped into the dent
				R.chisel_slab(cx - step / 4, cz, step / 2 - 0.012, step - 0.012, 0.004, BED_TOP - d, tilt=(0.03, 0.0))
				R.chisel_slab(cx + step / 4, cz, step / 2 - 0.012, step - 0.012, 0.004, BED_TOP - d, tilt=(-0.03, 0.01))
			else:
				R.chisel_slab(cx, cz, step - 0.012, step - 0.012, 0.004, BED_TOP - d,
					tilt=(J(0.01), J(0.01)) if d == 0 else (0.02, -0.015))
	# a flattened iron helmet and squashed bones in the dent (what the press caught last)
	o = K.blk((0.18, BED_TOP - 0.045 + 0.012, -0.12), (0.42, 0.024, 0.36), T("iron", "dark"), bevel=0.008, ry=23)
	o["role"] = "iron"
	for k in range(4):
		S.boulder((-0.3 + 0.17 * k + J(0.03), BED_TOP - 0.045 + 0.008, 0.2 + J(0.06)), 0.09, 0.012, 0.035,
			m=kit.mat("bone", 0.05, rough=0.8), floor=BED_TOP - 0.045)["role"] = "bone"
	# --- footings and posts, each banded in iron
	for sx in (-1, 1):
		for sz in (-1, 1):
			x, z = sx * POST, sz * POST
			R.chisel_slab(x, z, 0.62, 0.62, 0.0, 0.3, tilt=(J(0.01), J(0.01)))
			S.hewn((x, 0.29, z), (x + J(0.008), RING_Y + RING_R * 0.6, z + J(0.008)), POST_R)
			for y in (0.9, 2.6, 4.25):
				kit.ring(0.214, 0.022, K.G((x, y, z)), T("iron", "dark"), seg=16)
	# --- the log ring on top (along z on the posts, along x on top of those), the head logs, the nut
	for sx in (-1, 1):
		S.hewn((sx * POST, RING_Y, -2.05), (sx * POST + J(0.006), RING_Y, 2.05), RING_R)
	for sz in (-1, 1):
		S.hewn((-2.05, HEAD_Y, sz * POST), (2.05, HEAD_Y + J(0.006), sz * POST), RING_R)
		S.hewn((-1.98, HEAD_Y, sz * HEAD_Z), (1.98, HEAD_Y + J(0.006), sz * HEAD_Z), HEAD_R)
	for sx in (-1, 1):   # the nut: two iron blocks between the head logs, either side of the screw, strapped over
		w = HEAD_Z - HEAD_R + 0.03 - NUT
		iron((sx * (NUT + w / 2), HEAD_Y, 0.0), (w, 0.34, 2 * (HEAD_Z - HEAD_R) + 0.02), "dark", bevel=0.004)
		iron((sx * (NUT + 0.07), HEAD_Y + HEAD_R + 0.014, 0.0), (0.1, 0.028, 2 * HEAD_Z + 0.3), "a", bevel=0.004)
		for z in (-HEAD_Z - 0.1, HEAD_Z + 0.1):
			rivet((sx * (NUT + 0.07), HEAD_Y + HEAD_R + 0.03, z), 0.016)
	# --- the bait plates (front and back) and the iron rod from each to the bed
	for sz in (-1, 1):
		z = sz * PLATE_Z
		R.chisel_slab(0.0, z, 0.98, 0.98, 0.0, 0.03)
		iron((0.0, 0.05, z), (0.76, 0.04, 0.76), "b", bevel=0.006)
		for gx in (-0.19, 0.19):   # two grooves cut across it (it reads as a plate, not a tile)
			iron((gx, 0.072, z), (0.03, 0.006, 0.7), "dark", bevel=0.001)
		for cx in (-0.32, 0.32):
			for cz in (-0.32, 0.32):
				rivet((cx, 0.075, z + cz), 0.018)
		iron((0.0, 0.035, sz * (1.65 + (PLATE_Z - 0.49 - 1.65) / 2 + 0.02)), (0.07, 0.03, PLATE_Z - 0.49 - 1.65 + 0.06), "dark")
	frame = meshes() - f0

	# --- the screw: a wooden core with a wooden thread up it, an iron cap, the capstan's hub and two crossed bars
	s0 = meshes()
	kit.cylinder(SCREW_R, SCREW_TOP - (PL_BOT + PL_T + 0.01), K.G((0, (SCREW_TOP + PL_BOT + PL_T + 0.01) / 2, 0)),
		T("wood", "dark"), verts=14, bevel=0.01)
	y = HUB_Y + 0.4
	k = 0
	while y < SCREW_TOP - 0.12:
		kit.ring(THREAD - 0.022, 0.022, K.G((0, y, 0)), T("wood", "dark"), rot=(7, 0, k * 40), seg=16)
		y += 0.17
		k += 1
	kit.ring(SCREW_R + 0.012, 0.02, K.G((0, SCREW_TOP - 0.05, 0)), T("iron", "dark"), seg=16)
	kit.cylinder(0.27, 0.42, K.G((0, HUB_Y, 0)), T("iron", "dark"), verts=12, bevel=0.012)
	for a, yy in ((0, HUB_Y + 0.08), (90, HUB_Y - 0.08)):
		r = math.radians(a)
		dx, dz = math.cos(r) * 1.2, math.sin(r) * 1.2
		S.hewn((-dx, yy, -dz), (dx, yy + J(0.004), dz), 0.065)
		for s_ in (-1, 1):   # iron shoes on the bar ends (where the old smiths pushed)
			iron((s_ * dx * 0.96, yy, s_ * dz * 0.96), (0.16, 0.15, 0.16), "dark", bevel=0.01, ry=a)
	screw = meshes() - s0

	# --- the platen: a timber core plated in iron underneath, banded round, crossed straps and a collar on top
	p0 = meshes()
	mid = PL_BOT + PL_T / 2
	K.blk((0, mid + 0.02, 0), (2 * PL_HALF - 0.06, PL_T - 0.1, 2 * PL_HALF - 0.06), T("wood", "dark"), bevel=0.02)
	iron((0, PL_BOT + 0.03, 0), (2 * PL_HALF, 0.06, 2 * PL_HALF), "dark", bevel=0.01)
	top = PL_BOT + PL_T - 0.04
	iron((0, top + 0.02, 0), (0.62, 0.04, 0.62), "a", bevel=0.006)
	for sz in (-1, 1):
		iron((0, mid + 0.02, sz * (PL_HALF - 0.022)), (2 * PL_HALF - 0.02, 0.14, 0.03), "b", bevel=0.004)
		iron((sz * (PL_HALF - 0.022), mid + 0.02, 0), (0.03, 0.14, 2 * PL_HALF - 0.1), "b", bevel=0.004)
		for k in range(7):
			a = -PL_HALF + 0.25 + k * (2 * PL_HALF - 0.5) / 6
			rivet((a, mid + 0.02, sz * (PL_HALF - 0.005)), 0.018)
			rivet((sz * (PL_HALF - 0.005), mid + 0.02, a), 0.018)
	for a in (0, 90):   # the straps from the collar plate out to the edges
		for s_ in (-1, 1):
			c = s_ * (0.31 + (PL_HALF - 0.31) / 2)
			cx, cz = (c, 0.0) if a == 0 else (0.0, c)
			sx, sz = ((PL_HALF - 0.31), 0.14) if a == 0 else (0.14, (PL_HALF - 0.31))
			iron((cx, top + 0.012, cz), (sx, 0.024, sz), "b", bevel=0.004)
	kit.ring(SCREW_R + 0.05, 0.035, K.G((0, top + 0.07, 0)), T("iron", "dark"), seg=16)   # the collar round the screw
	platen = meshes() - p0
	return {"frame": frame, "screw": screw, "platen": platen}


BUILDS = {"trap_press": trap_press}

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
