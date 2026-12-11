# More broken-wall versions (owner, Dec 8, F1229: "we only have a broken wall where the top left of the brick is
# missing... it's repeating itself over and over... make more versions for the entire game"). The first worn and
# collapsed walls (version 0) stay as they are: builds/hearthbrick_v2_ruin.py (clay brick) and builds/stonehold_v2.py
# (cut stone). This makes versions 1-8 (worn) and 1-5 (collapsed) of each, in both materials, from the same approved wall:
#   build the whole wall, then take away every brick/stone above a "broken top" line, knock a few out lower down,
#   and cut the inner mortar sheet again to follow what's left (never standing up bare).
# Each version is just a different broken-top line (TOPS below) and a few holes. The game picks a version for every
# wall from where it stands (Pieces.version_at), so one long wall never repeats the same break.
#   ruin_wall_worn__<mat>_v<N>.glb (N = 1..8), ruin_wall_collapsed__<mat>_v<N>.glb (N = 1..5). Spelled out for the
#   model check (rule 1): ruin_wall_worn__clay_brick_v1 ruin_wall_worn__clay_brick_v2 ruin_wall_worn__clay_brick_v3
#   ruin_wall_worn__clay_brick_v4 ruin_wall_worn__clay_brick_v5 ruin_wall_worn__clay_brick_v6
#   ruin_wall_worn__clay_brick_v7 ruin_wall_worn__clay_brick_v8 ruin_wall_worn__cut_stone_v1 ruin_wall_worn__cut_stone_v2
#   ruin_wall_worn__cut_stone_v3 ruin_wall_worn__cut_stone_v4 ruin_wall_worn__cut_stone_v5 ruin_wall_worn__cut_stone_v6
#   ruin_wall_worn__cut_stone_v7 ruin_wall_worn__cut_stone_v8 ruin_wall_collapsed__clay_brick_v1
#   ruin_wall_collapsed__clay_brick_v2 ruin_wall_collapsed__clay_brick_v3 ruin_wall_collapsed__clay_brick_v4
#   ruin_wall_collapsed__clay_brick_v5 ruin_wall_collapsed__cut_stone_v1 ruin_wall_collapsed__cut_stone_v2
#   ruin_wall_collapsed__cut_stone_v3 ruin_wall_collapsed__cut_stone_v4 ruin_wall_collapsed__cut_stone_v5
#   blender --background --factory-startup --python builds/ruin_wall_versions.py -- [brick] [stone] [worn] [collapsed]
#       [v=1,2] [out=<folder>] [install=1]
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import stonehold_v2 as SV  # noqa: E402
import hearthbrick_v2 as HB  # noqa: E402
import hearthbrick_v2_walls as HBW  # noqa: E402
import hearthbrick_v2_ruin as HR  # noqa: E402

W, H, D = 2.0, 2.0, 0.3
UP = 9.0   # "nothing broken here"

# The broken-top lines: [(x, top)...] from left (-1) to right (+1). Worn walls lose their top (at most ~0.9 m),
# collapsed walls come down to knee height somewhere. holes = how many bricks/stones fell out lower down;
# patch = (x, y, r): a cluster knocked out round that spot.
TOPS = {
	"ruin_wall_worn": {   # (owner, Dec 8, first look: "more broken": deeper breaks, more bricks out)
		1: dict(line=[(-1, UP), (-0.2, UP), (-0.12, H - 0.25), (1, H - 1.15)], holes=0.18,
			patch=(-0.5, 0.8, 0.26)),                                                              # the right end
		2: dict(line=[(-1, UP), (-0.7, UP), (-0.6, H - 0.3), (-0.05, H - 1.1), (0.55, H - 0.3), (0.65, UP), (1, UP)],
			holes=0.18),                                                                           # a dip in the middle
		3: dict(line=[(-1, H - 1.0), (-0.45, H - 0.3), (-0.38, UP), (0.3, UP), (0.38, H - 0.35), (1, H - 1.15)],
			holes=0.16, patch=(0.05, 0.7, 0.24)),                                                  # both ends
		4: dict(line=[(-1, UP), (0.1, UP), (0.18, H - 0.5), (0.55, H - 0.8), (0.85, H - 0.45), (0.9, UP), (1, UP)],
			holes=0.2, patch=(-0.4, 0.95, 0.38)),                                                  # a bite and a hole through
		5: dict(line=[(-1, H - 1.2), (-0.55, H - 1.2), (-0.5, H - 0.85), (-0.05, H - 0.85), (0.0, H - 0.45),
			(0.45, H - 0.45), (0.5, UP), (1, UP)], holes=0.16),                                    # stepped down to the left
		# (owner, Dec 8, second look: "more options pls another 3")
		6: dict(line=[(-1, UP), (-0.35, UP), (-0.28, H - 0.3), (-0.1, H - 1.2), (0.08, H - 0.3), (0.15, UP), (1, UP)],
			holes=0.16, patch=(0.55, 0.8, 0.25)),                                                  # a narrow V crack
		7: dict(line=[(-1, H - 0.55), (-0.6, H - 0.75), (-0.3, H - 0.5), (0.1, H - 0.8), (0.45, H - 0.55), (0.75, H - 0.85),
			(1, H - 0.6)], holes=0.16),                                                            # a ragged low top all along
		8: dict(line=[(-1, H - 1.25), (-0.6, H - 1.0), (-0.3, H - 0.6), (0.0, H - 0.25), (0.05, UP), (1, UP)], holes=0.18,
			patch=(0.5, 1.0, 0.3)),                                                                # a rounded fall, a hole through
	},
	"ruin_wall_collapsed": {
		1: dict(line=[(-1, H), (1, 0.5)], holes=0.05),                                           # low at the right end
		2: dict(line=[(-1, UP), (-0.65, H - 0.1), (-0.25, 0.5), (0.2, 0.55), (0.65, H - 0.1), (1, UP)],
			holes=0.05),                                                                           # a big gap in the middle
		3: dict(line=[(-1, 0.5), (-0.2, 1.6), (0.15, 1.75), (1, 0.55)], holes=0.05),             # both ends down, a hump left
		4: dict(line=[(-1, 0.55), (-0.5, 0.55), (-0.45, 0.95), (0.0, 0.95), (0.05, 1.4), (0.5, 1.4), (0.55, UP),
			(1, UP)], holes=0.04),                                                                 # big steps
		5: dict(line=[(-1, 0.75), (-0.3, 0.6), (0.1, 0.9), (0.3, 1.45), (0.45, 0.85), (1, 0.6)], holes=0.04),  # a low stump, one tooth
	},
}


def top_at(line, x):
	"""Height of the broken top at x (straight lines between the points)."""
	if x <= line[0][0]:
		return line[0][1]
	for (x0, y0), (x1, y1) in zip(line, line[1:]):
		if x <= x1:
			if y0 >= UP or y1 >= UP:   # next to an unbroken stretch: the break is a sharp edge, no slope up to it
				return y0 if x - x0 < x1 - x else y1
			return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
	return line[-1][1]


def parts():
	return [o for o in HR.meshes() if o.get("role") not in ("mortar", "hole")]


def break_wall(v, low_role, holes_scale=1.0):
	"""Takes away what is above the line, then a few lower down. low_role = the role of what can fall out low
	("brick" / "stone"); holes_scale: stones are twice a brick's size, so fewer and smaller holes (else big black
	patches). Returns (kept, holes)."""
	line, holes_rate, patch = v["line"], v["holes"] * holes_scale, v.get("patch")
	if patch:
		patch = (patch[0], patch[1], patch[2] * (0.75 if holes_scale < 1 else 1.0))
	bpy.context.view_layer.update()   # (the last parts made still report their old spot until the scene refreshes)
	kept, holes, gone = [], [], []
	for o in parts():
		x0, x1, y0, y1 = HR.box_of(o)
		cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
		# a long piece (the carved band, a long stone) only stays where the wall under ALL of it still stands
		long = x1 - x0 > 0.4
		top = min(top_at(line, x0 + (x1 - x0) * t) for t in (0.0, 0.25, 0.5, 0.75, 1.0)) if long else top_at(line, cx)
		if cy > top + (-0.07 if long else K.rng.uniform(-0.06, 0.06)):
			gone.append((x0, x1, y0, y1))
			bpy.data.objects.remove(o)
			continue
		kept.append(o)
	# Where the break is steep, a brick can fall while the one above it stays: the inner sheet (which follows the
	# highest part left) would show there as a bare patch. Those spots get a dark hole back, like the other holes.
	tops = [HR.box_of(o) for o in kept]

	def sheet_top(x):   # how high the sheet will reach at x (it follows the highest part left there)
		return max([b[3] for b in tops if b[0] - 0.004 <= x <= b[1] + 0.004] + [0.0])
	for (x0, x1, y0, y1) in gone:
		if all(sheet_top(x) >= y1 + 0.02 for x in (x0 + 0.01, (x0 + x1) / 2, x1 - 0.01)):
			holes.append((x0, x1, y0, y1))
	for o in list(kept):
		x0, x1, y0, y1 = HR.box_of(o)
		cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
		if o.get("role") != low_role or o.get("dark") or cy < 0.3 or cy > min([top_at(line, cx + dx) for dx in (-0.35, 0.0, 0.35)] + [H - 0.45]) - 0.35:
			continue
		near = patch and (cx - patch[0]) ** 2 + ((cy - patch[1]) * 1.3) ** 2 < patch[2] ** 2
		if (near and K.rng.random() < 0.8) or K.rng.random() < holes_rate:
			holes.append((x0, x1, y0, y1))
			kept.remove(o)
			bpy.data.objects.remove(o)
	return kept, holes


def sheet_line(kept, x0, x1, gap, step=0.02):
	"""The sheet's outline: its top `gap` under the highest part left at each spot, and never within 6 mm of the top
	of any part there (a slightly lower brick next to it would share the sheet's top face and shimmer). Where the
	top jumps, it jumps straight up, inside the higher part and at least 6 mm from any part's end (a steep slope or
	a step on a part's end face shimmers)."""
	bx = [HR.box_of(o) for o in kept]
	ends = [e for b in bx for e in (b[0], b[1])]
	pts = [(x0, HB.E + 0.004), (x1, HB.E + 0.004)]
	n = int((x1 - x0) / step)
	last = None
	for i in range(n, -1, -1):
		x = x0 + (x1 - x0) * i / n
		here = [b[3] for b in bx if b[0] + 0.022 <= x <= b[1] - 0.022]   # inside (parts are rounded)
		y = max(HB.E + 0.06, (max(here) if here else HB.E + 0.06) - gap)
		while any(abs(t - y) < 0.006 for t in here):
			y -= 0.005
		if last and abs(last[1] - y) > 0.01:
			xm = (last[0] + x) / 2
			for dx in (0, 0.004, -0.004, 0.008, -0.008):
				if all(abs(xm + dx - e) >= 0.006 for e in ends):
					xm += dx
					break
			pts += [(xm, last[1]), (xm, y)]
		pts.append((x, y))
		last = (x, y)
	return HB.simplify(pts)


def brick(piece, v):
	HB.wall_body(diamond=piece == "ruin_wall_worn")
	kept, holes = break_wall(v, "brick")
	for o in HR.meshes():   # the inner mortar sheet again (as HR.sheet_after), following what's left
		if o.get("role") == "mortar":
			bpy.data.objects.remove(o)
	before = set(bpy.data.objects)
	K.slab_poly(K.Frame(), sheet_line(kept, -W / 2 + HB.E + 0.01, W / 2 - HB.E - 0.01, 0.008), 0.0,
		HR.SHEET, HB.m_mortar())
	HB.tag(HB.since(before), "mortar")
	HR.hole_backs(holes)


def stone_sheet(kept, x0, x1, step=0.02):
	"""The stone wall's dark sheet (SV.backing), its top 3 cm under the highest stone left at each spot (no shimmer,
	Nov 21): the holes where stones fell out show it, like the first worn wall."""
	before = set(bpy.data.objects)
	K.slab_poly(K.Frame(), sheet_line(kept, x0, x1, 0.03, step), 0.0, D * 0.62, SV.mortar_m())
	SV._tag(SV._new_since(before), "mortar")


def stone(piece, v):
	SV.courses(W, H, D, back=False)
	kept, _ = break_wall(v, "stone", holes_scale=0.55)
	stone_sheet(kept, -W / 2 + HB.E + 0.01, W / 2 - HB.E - 0.01)


MATS = {"brick": ("clay_brick", brick), "stone": ("cut_stone", stone)}


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	mats = [m for m in MATS if m in args] or list(MATS)
	pieces = [p for p in TOPS if p.split("_")[-1] in args] or list(TOPS)
	only = next((set(int(n) for n in a[2:].split(",")) for a in args if a.startswith("v=")), None)
	install = "install=1" in args
	out_dir = K.OUT if install else next((Path(a[4:]) for a in args if a.startswith("out=")), HB.OUT_DEFAULT)
	out_dir.mkdir(parents=True, exist_ok=True)
	for mat in mats:
		fam, make = MATS[mat]
		for piece in pieces:
			for n, v in TOPS[piece].items():
				if only and n not in only:
					continue
				K.rng.seed(sum(map(ord, f"{piece}{fam}v{n}")))
				kit.reset()
				make(piece, v)
				if mat == "brick":
					HB.split_big_faces()
				K.fit_check(piece)
				(HBW.paint if mat == "brick" else SV.paint)()
				file = f"{piece}__{fam}_v{n}.glb"
				png = str((K.JOUR if install else out_dir) / file.replace(".glb", ".png"))
				kit.save(str(out_dir / file), png, recenter=False, tex_size=512)
				print("PIECE_OK", file)
