# The old dwarf waypost at the forks of the old path (F970 part 2, owner Nov 29: "one arm per way"). A chunky hewn post
# in a little stone cairn with a capstone, and one arrow board. The game copies the board once for each way the path
# goes (turned to point down it, each one ARM_STEP lower) and burns the place symbol of the nearest place you haven't
# found that way onto both of its faces (assets/icons/places, tinted in the beacon colour).
#
#   blender --background --factory-startup --python builds/waypost.py -- [out=<folder>] [pics=<folder>]
#
# Game axes: x across, y up, z = front. Origin bottom-centre (the post's foot).
# Parts: "post" (cairn, post, capstone), "arm" (one arrow board along +x at ARM_Y, its nail-peg).
# The board's faces are at z = +-ARM_FACE; the symbol's middle sits at x = ICON_X (= Signposts.ICON_X).
import math
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import dungeon_stonehold as D  # noqa: E402  (its save() and out/pics options; also loads the Stonehold kit)
import stonehold_v2 as S  # noqa: E402
import shack_v2 as SH  # noqa: E402  (sets K.S = "shack")

J = K.J
ARM_Y = 1.8        # = Signposts.ARM_Y (the top board's middle)
ARM_FACE = 0.025   # = Signposts.ARM_FACE
ICON_X = 0.36      # = Signposts.ICON_X
POST_R = 0.1


def names():
	return {o.name for o in bpy.data.objects if o.type == "MESH"}


def bark():
	return kit.tex_mat("shackbark", K.rng.choice(("v0", "v1", "v2", "v3")))


def plank():
	return kit.tex_mat("shackplank", K.rng.choice(("v1", "v3", "v5")))


def waypost():
	groups = {}
	before = names()
	# the cairn: seven chunky stones round the foot, a smaller ring on top (each one sits on the one below)
	for k in range(7):
		a = k * 0.898 + 0.2
		S.block((math.cos(a) * 0.2, 0.08, math.sin(a) * 0.2), (0.17 + J(0.02), 0.16, 0.15 + J(0.02)), cut=0.03, tilt=1.5, free="xyz")
	for k in range(4):
		a = k * 1.571 + 0.5
		S.block((math.cos(a) * 0.14, 0.205, math.sin(a) * 0.14), (0.12, 0.1, 0.11), cut=0.025, tilt=2.0, free="xyz")
	# the post: one tall hewn beam, bark left on its corners
	SH.real_log((0, 0.0, 0), (0, 2.02, 0), POST_R, "hewn", m=bark(), stub=False)
	# the capstone: a flat lumpy stone sat on top (keeps the rain-drip off the end grain, the old way)
	S.block((0, 2.05, 0), (0.27, 0.08, 0.25), cut=0.03, tilt=3.0, free="xyz")
	for o in [bpy.data.objects[n] for n in names() - before]:
		kit._uv_box(o, 0.6)
	groups["post"] = names() - before
	# one arrow board: a thick split plank from the post's side, an arrowhead diamond at its tip, pegged to the post
	before = names()
	K.blk((0.39, ARM_Y, 0), (0.62, 0.17, 2 * ARM_FACE), plank(), bevel=0.012)
	K.blk((0.70, ARM_Y, 0), (0.13, 0.13, 2 * ARM_FACE - 0.006), plank(), bevel=0.01, rz=45)
	SH.peg(0.13, ARM_Y + 0.045, ARM_FACE + 0.002, "z")
	SH.peg(0.13, ARM_Y - 0.045, -ARM_FACE - 0.002, "z", -1)
	for o in [bpy.data.objects[n] for n in names() - before]:
		kit._uv_box(o, 0.6)
	groups["arm"] = names() - before
	return groups


BUILDS = {"waypost": waypost}

if __name__ == "__main__":
	if "out" not in D.OPTS:
		D.OUT = K.GAME / "assets" / "models" / "decor"
	for name, fn in BUILDS.items():
		for o in list(bpy.data.objects):
			bpy.data.objects.remove(o, do_unlink=True)
		K.rng.seed(sum(map(ord, name)))
		kit.reset()
		groups = fn()
		parts = D.save(name, groups)
		if D.PICS:
			import cave_plants as cp
			D.PICS.mkdir(parents=True, exist_ok=True)
			cp.OUT = D.PICS
			cp.pictures(name, parts)
