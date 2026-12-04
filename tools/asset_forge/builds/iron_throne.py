# The Iron King's throne (F988 build step 3, owner Dec 4): a chunky dark-iron throne with a spiky back like his crown
# and a red cushion, on three brick steps, with two cold braziers on the floor in front (they flare green when he wakes:
# the game adds the light, IronKingRig._light_braziers). Same parts and paintings as the Cinderhold traps.
#
#   blender --background --factory-startup --python builds/iron_throne.py -- <out_dir> [grey=1]
#
# Axes like the mine set: x across, y up, z = front (the throne faces +z). Origin = the floor under the dais's middle.
#   Steps (brick under a basalt tread, 0.25 m each): step 1 x +-2.2, z -1.6..1.9; step 2 x +-1.9, z -1.6..1.3;
#   step 3 x +-1.6, z -1.6..0.7 (its top at 0.75 m). The seat: cushion top 1.70 m, centred at z -0.5.
#   The back's spikes reach ~4.0 m. Braziers: x +-2.8, z 1.4, their bowls' coals ~1.22 m up.
# IronKingRig keeps these numbers (SEAT_BACK, SEAT_UP, DAIS_UP, BRAZIER); dungeon_build.gd BOXES["iron_throne"] too.
import math
import sys

from mathutils import Vector
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import shack_v2 as S  # noqa: E402
import dungeon_rootwood as R  # noqa: E402  (save_parts, pictures; same OUT/GREY)
import dungeon_forge_traps as F  # noqa: E402  (iron, rivet)

J, T = K.J, K.T
iron, rivet = F.iron, F.rivet

STEP_H = 0.25
STEPS = [(2.2, 1.9), (1.9, 1.3), (1.6, 0.7)]  # (half width, front z) of each step
BACK = -1.6
SEAT_Z = -0.5
SEAT_TOP = 1.70
BRAZ = (2.8, 1.4)


def _bricks_along(axis, a0, a1, fixed, y0, y1, depth=0.1):
	"""One course of bricks along x (front) or z (a side), 2.5 cm apart, each its own painting."""
	a = a0
	while a < a1 - 0.1:
		L = min(K.rng.uniform(0.3, 0.42), a1 - a)
		c = a + L / 2
		v = K.rng.choice("abc")
		if axis == "x":
			K.blk((c, (y0 + y1) / 2 + J(0.004), fixed), (L - 0.025, y1 - y0, depth), T("brick", v), bevel=0.012, ry=J(1.0))
		else:
			K.blk((fixed, (y0 + y1) / 2 + J(0.004), c), (depth, y1 - y0, L - 0.025), T("brick", v), bevel=0.012, ry=J(1.0))
		a += L


def dais():
	for k, (hw, zf) in enumerate(STEPS):
		y0 = STEP_H * k
		bot = max(0.0, y0 - 0.1)  # (each core sinks into the one below: no faces touching)
		back = BACK + 0.03 * k     # (and their backs 3 cm apart: no shimmer)
		top = y0 + STEP_H - 0.05   # under the tread
		K.blk((0, (bot + top) / 2, (back + zf) / 2), (hw * 2, top - bot, zf - back), T("brick", "dark"), bevel=0.01)
		# a course of bricks round the front and both sides (they stand 5 cm proud of the dark mortar core)
		_bricks_along("x", -hw + 0.02, hw - 0.02, zf, y0 + 0.012, top - 0.02)
		for s in (-1, 1):
			_bricks_along("z", back + 0.05, zf - 0.08, s * hw, y0 + 0.012, top - 0.02)
		# the tread: a basalt slab, 4 cm over the bricks, cut in three
		t0 = (STEPS[k + 1][1] - 0.15) if k < 2 else back + 0.02
		w = (hw * 2 + 0.08) / 3
		for i in range(3):
			x = -hw - 0.04 + w * (i + 0.5)
			K.blk((x, top + 0.025 + J(0.003), (t0 + zf + 0.05) / 2), (w - 0.02, 0.05, zf + 0.05 - t0), T("basalt"), bevel=0.01)


def throne():
	y = STEP_H * 3
	z0, z1 = -1.1, 0.05  # the seat block (back sinks into the back plate)
	# four chunky feet, then the seat box on them, its front a riveted plate
	for sx in (-1, 1):
		for sz in (z0 + 0.15, z1 - 0.15):
			iron((sx * 0.62, y + 0.09, sz), (0.26, 0.24, 0.26), "dark", bevel=0.02)
	iron((0, y + 0.47, (z0 + z1) / 2), (1.5, 0.6, z1 - z0), "b", bevel=0.03)
	iron((0, y + 0.47, z1 + 0.02), (1.3, 0.48, 0.06), "dark", bevel=0.012)
	for x in (-0.55, 0.55):
		for yy in (y + 0.3, y + 0.64):
			rivet((x, yy, z1 + 0.055), 0.03)
	# the red cushion (its top at SEAT_TOP), a fat soft slab
	cush = K.blk((0, SEAT_TOP - 0.09, (z0 + z1) / 2 + 0.04), (1.24, 0.2, 0.98), T("bannercloth"), bevel=0.06)
	kit.soft(cush, 1)
	# arms: thick iron bars with a round knob on the front end
	for s in (-1, 1):
		iron((s * 0.82, y + 1.05, (z0 + z1) / 2), (0.24, 0.62, z1 - z0 + 0.02), "a", bevel=0.03)
		iron((s * 0.82, y + 1.39, (z0 + z1) / 2 + 0.03), (0.32, 0.1, z1 - z0 + 0.12), "dark", bevel=0.02)
		kit.rivet(K.G((s * 0.82, y + 1.4, z1 + 0.1)), T("iron", "dark"), r=0.09)
	# the back: a tall upright iron plate, crossed straps, a red panel he leans on
	bz = -1.18
	iron((0, 2.65, bz), (1.7, 2.1, 0.2), "b", bevel=0.03)
	for x in (-0.62, 0.62):
		iron((x, 2.65, bz + 0.11), (0.14, 2.0, 0.08), "dark", bevel=0.01)
	iron((0, 3.42, bz + 0.125), (1.6, 0.14, 0.08), "dark", bevel=0.01)
	back_pad = K.blk((0, 2.3, bz + 0.14), (1.0, 1.0, 0.1), T("bannercloth", "dark"), bevel=0.04)
	kit.soft(back_pad, 1)
	for x in (-0.62, 0.62):
		for yy in (1.95, 2.6, 3.25):
			rivet((x, yy, bz + 0.15), 0.035)
	# the crown on top: five iron spikes like his own crown (the middle one tallest), on a thick band
	top = 3.68
	iron((0, top - 0.06, bz - 0.02), (1.86, 0.22, 0.32), "dark", bevel=0.03)
	for i, (x, h) in enumerate(((-0.75, 0.42), (-0.38, 0.62), (0.0, 0.86), (0.38, 0.62), (0.75, 0.42))):
		kit.cone(0.13, 0.015, h, K.G((x, top + 0.03 + h / 2, bz - 0.02)), T("iron", "a" if i % 2 else "c"),
			rot=(0, J(4.0), 45), verts=4, bevel=0.008)
	kit.gem(K.G((0, top - 0.06, bz + 0.15)), (0.12, 0.05, 0.1), T("iron", "c"), seed=7)


def brazier(sx):
	x, z = sx * BRAZ[0], BRAZ[1]
	# three iron legs leaning in to the bowl, standing on little feet
	for k in range(3):
		a = math.radians(90 + 120 * k)
		fx, fz = x + math.cos(a) * 0.42, z + math.sin(a) * 0.42
		tx, tz = x + math.cos(a) * 0.2, z + math.sin(a) * 0.2
		a0, a1 = Vector(K.G((fx, 0.0, fz))), Vector(K.G((tx, 1.0, tz)))
		leg = kit.cone(0.045, 0.035, (a1 - a0).length, (0, 0, 0), T("iron", "dark"), verts=6)
		leg.rotation_mode = "QUATERNION"
		leg.rotation_quaternion = (a1 - a0).to_track_quat("Z", "Y")
		leg.location = (a0 + a1) / 2
		kit.rivet(K.G((fx, 0.03, fz)), T("iron", "dark"), r=0.06)
	# the bowl: wide at the top, with a thick rim, cold coals heaped in it (they glow green in the game when he wakes)
	kit.cone(0.2, 0.4, 0.3, K.G((x, 1.07, z)), T("iron", "b"), verts=10, bevel=0.01)
	kit.ring(0.4, 0.035, K.G((x, 1.22, z)), T("iron", "dark"), seg=14)
	for k in range(5):
		a = 2 * math.pi * k / 5 + J(0.3)
		S.boulder((x + math.cos(a) * 0.17, 1.17, z + math.sin(a) * 0.17), 0.13, 0.08, 0.12, m=kit.mat("charcoal", 0.1, rough=0.95), floor=1.14 + 0.012 * k)
	S.boulder((x, 1.2, z), 0.17, 0.1, 0.16, m=kit.mat("charcoal", -0.05, rough=0.95), floor=1.17)


def iron_throne():
	dais()
	throne()
	for s in (-1, 1):
		brazier(s)


if __name__ == "__main__":
	name = "iron_throne"
	K.rng.seed(sum(map(ord, name)))
	kit.reset()
	iron_throne()
	if R.GREY:
		S.make_grey()
	else:
		S.paint3()
	parts = R.save_parts(name)
	R.pictures(name, parts)
