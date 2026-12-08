# Old brick walls for the brick dungeons (owner, Dec 8, F1269: "Brick dungeons need more variety: the walls all look
# the same. Add things like windows and moss on some." Owner's picks: a barred window and a moss-grown wall).
# Both start from the plain Hearthbrick wall (hearthbrick_v2.wall_body), so their layers, corner stones and rune band
# line up with the plain walls beside them:
#   wall_barred  the house window's arch, ring and limestone sill, but no glass: a soot-black plate in the middle of
#                the wall and an iron grille 7 cm in on each face (five uprights, two cross bars in front of them).
#                v1: rusty, the middle bar snapped off and one bar gone on the front.
#   wall_mossy   moss creeping up from the floor (a wavy line, different per version): mossy bricks and stones get a
#                moss-patched painting (derive_tex_brick_moss.py), the joints between them fill with moss, and a few
#                bricks low down have fallen out, their holes grown full of moss cushions. v2: also a damp patch
#                seeping down from under the rune band.
# Each spot in a dungeon picks its version (Pieces.look_at): <piece>__clay_brick[_v<N>].glb.
#   model check (rule 1): wall_barred__clay_brick wall_barred__clay_brick_v1 wall_mossy__clay_brick
#   wall_mossy__clay_brick_v1 wall_mossy__clay_brick_v2
#   blender --background --factory-startup --python builds/brick_wall_aged.py -- [barred|mossy] [v=0,1] [out=<folder>] [install=1]
import math
import sys
from pathlib import Path

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import stonehold_v2 as SV  # noqa: E402
import hearthbrick_v2 as HB  # noqa: E402
import hearthbrick_v2_walls as HBW  # noqa: E402
import hearthbrick_v2_ruin as HR  # noqa: E402

W, H, D = 2.0, 2.0, 0.3
HB.HB_TILE["hbmoss"] = 0.3
kit.TILE["hbmoss"] = 0.3
CH = (HB.FIELD_TOP - HB.BASE_H) / HB.COURSES


def since(before):
	return HB.since(before)


def tag(objs, role):
	HB.tag(objs, role)


# ---------------- the barred window ----------------
GRILLE_Z = 0.072   # each grille's uprights, from the wall's middle (the cross bars sit 2.6 cm further out)
BAR = 0.026
BARS_X = (-0.36, -0.18, 0.0, 0.18, 0.36)


def arch_top(x, r):
	return HB.WIN_SP + math.sqrt(max(0.0, r * r - x * x))


def dark_back():
	"""A soot-black plate in the middle of the wall filling the opening (1.2 cm into the bricks, ring and sill round
	it): from either side the window looks into darkness."""
	R = HB.WIN_R + 0.012
	pts = [(-R, HB.WIN_B - 0.012), (R, HB.WIN_B - 0.012)]
	for k in range(17):
		t = math.pi * k / 16
		pts.append((math.cos(t) * R, HB.WIN_SP + math.sin(t) * R))
	before = set(bpy.data.objects)
	K.slab_poly(K.Frame(), HB.simplify(pts), 0.0, 0.012, SV.mortar_m())
	tag(since(before), "hole")


def bar(c, s, m):
	before = set(bpy.data.objects)
	HB.cbox(c, s, m, cut=0.006, dent=0.004, free="xz")
	tag(since(before), "iron")


def grille(side, m, snapped=None, missing=None):
	"""One face's grille: uprights from 1 cm into the sill up to 1.2 cm into the arch ring; two cross bars in front of
	them (touching, 2 mm into them), their ends 1.2 cm into the bricks beside the opening."""
	z = side * GRILLE_Z
	for x in BARS_X:
		if x == missing:
			continue
		y0 = HB.WIN_B - 0.01
		y1 = arch_top(x, HB.WIN_R) + 0.012
		if x == snapped:
			y1 = HB.WIN_B + 0.24   # snapped off: a short stub left standing in the sill
		bar((x, (y0 + y1) / 2, z), (BAR, y1 - y0, BAR), m)
	zc = side * (GRILLE_Z + BAR - 0.002)
	for yc in (HB.WIN_B + 0.2, HB.WIN_SP):
		hw = HB.WIN_R + 0.012
		bar((0.0, yc, zc), (2 * hw, BAR * 0.9, BAR), m)


def barred(v):
	HB.wall_body(window=True)
	for o in HR.meshes():   # the house window's glass and lead go: bars and darkness instead
		if o.get("role") in ("glass", "lead"):
			bpy.data.objects.remove(o)
	dark_back()
	m = kit.tex_mat("rust", "a") if v.get("rust") else kit.tex_mat("iron", "dark")
	grille(1, m, v.get("snapped"), v.get("missing"))
	grille(-1, m)


# ---------------- the moss-grown wall ----------------
def line_at(line, x):
	if x <= line[0][0]:
		return line[0][1]
	for (x0, y0), (x1, y1) in zip(line, line[1:]):
		if x <= x1:
			return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
	return line[-1][1]


def moss_m():
	return HB.hb("hbmoss", K.rng.choice("abc"))


def mossy(v):
	HB.wall_body(diamond=True)
	bpy.context.view_layer.update()
	line, drip = v["line"], v.get("drip")

	def level(x):   # how high the moss reaches here (wavy, a little ragged)
		return line_at(line, x) + 0.06 * math.sin(x * 9.0 + v["seed"])

	def wet(x, y):   # in the damp patch under the band
		return drip and drip[0] <= x <= drip[1] and y >= drip[2] - 0.08 * math.cos((x - drip[0]) / (drip[1] - drip[0]) * math.pi * 2)

	bricks = []
	for o in list(HR.meshes()):
		role = o.get("role")
		if role not in ("brick", "lime"):
			continue
		x0, x1, y0, y1 = HR.box_of(o)
		cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
		lv = level(cx) + K.rng.uniform(-0.05, 0.05)
		if not (cy < lv or wet(cx, cy)):
			continue
		if role == "brick" and not o.get("dark") and 0.3 < cy < lv - 0.14 and K.rng.random() < v["holes"]:
			bpy.data.objects.remove(o)   # fallen out: the hole grows full of moss
			cushion(x0, x1, y0, y1)
			continue
		if role == "brick":
			bricks.append((x0, x1, y0, y1))   # (only bricks still there get moss in the joints round them)
		o["moss"] = "heavy" if cy < lv - 0.22 else "light"   # deep in the moss: bricks mostly grown over
	joints(bricks, level, wet)


def cushion(x0, x1, y0, y1):
	"""Moss filling a brick's hole: one chunky pillow through the wall, 3 mm in from the bricks round it, bulging out
	to 9 mm inside the outline on each face (most bricks' faces are behind that), its edges cut round like a cushion.
	It stays inside its hole, so it never lies over another face (no shimmer)."""
	before = set(bpy.data.objects)
	cx, cy, w, h = (x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0
	HB.cbox((cx, cy, 0.0), (w - 0.006, h - 0.006, 0.282), moss_m(), cut=0.028, dent=0.01, free="z")
	tag(since(before), "moss")


JZ = 0.128   # moss in the joints: from face to face, its faces up to 2 cm behind the bricks'


def strip(cx, cy, sx, sy):
	before = set(bpy.data.objects)
	K.blk((cx, cy, 0.0), (sx, sy, 2 * JZ), moss_m(), bevel=0.002)
	tag(since(before), "moss")


def joints(bricks, level, wet):
	"""Moss in the mortar joints where the moss has crept: along each course line under the bricks above it, and
	in the upright joints between neighbouring bricks. 1.5 mm off the bricks each side (no shimmer)."""
	g = HB.MORT
	for k in range(HB.COURSES):
		yk = HB.BASE_H + CH * k
		above = sorted((b[0], b[1]) for b in bricks if abs(b[2] - (yk + g / 2)) < 0.02)
		for (a, b) in above:
			xs = [a + (b - a) * t / 8 for t in range(9)]
			run = [x for x in xs if yk < level(x) - 0.04 or wet(x, yk)]
			if len(run) >= 2:
				strip((run[0] + run[-1]) / 2, yk, run[-1] - run[0], g - 0.003)
	courses = {}
	for b in bricks:
		courses.setdefault(round((b[2] - HB.BASE_H) / CH), []).append(b)
	for row in courses.values():
		row.sort()
		for b1, b2 in zip(row, row[1:]):
			gap = b2[0] - b1[1]
			xm, ym = (b1[1] + b2[0]) / 2, (b1[2] + b1[3]) / 2
			if 0.005 < gap < 0.03 and (ym < level(xm) - 0.04 or wet(xm, ym)):
				strip(xm, ym, gap - 0.003, b1[3] - b1[2])


def paint_moss():
	"""After the Hearthbrick paint: mossy bricks and stones get a moss-patched painting."""
	for o in bpy.data.objects:
		if o.type != "MESH" or not o.get("moss"):
			continue
		role = o.get("role")
		heavy = o["moss"] == "heavy"
		if role == "brick":
			m = HB.hb("hbbrick", "moss_" + K.rng.choice("de" if heavy else "abc"))
		elif role == "lime":
			m = HB.hb("hblime", "moss_b" if heavy else "moss_a")
		else:
			continue
		o.data.materials.clear()
		o.data.materials.append(m)
		kit._uv_box(o, HB.HB_TILE["hbbrick" if role == "brick" else "hblime"])


VERSIONS = {
	"wall_barred": {0: {}, 1: {"rust": True, "snapped": 0.0, "missing": 0.36}},
	"wall_mossy": {
		0: {"line": [(-1, 0.55), (-0.5, 0.85), (0.0, 0.5), (0.5, 0.95), (1, 0.6)], "holes": 0.32, "seed": 1.0},
		1: {"line": [(-1, 1.35), (-0.4, 1.05), (0.2, 0.45), (1, 0.3)], "holes": 0.28, "seed": 2.5},
		2: {"line": [(-1, 0.4), (0.0, 0.62), (1, 0.45)], "holes": 0.22, "seed": 4.0, "drip": (0.15, 0.85, 1.05)},
	},
}
MAKE = {"wall_barred": barred, "wall_mossy": mossy}


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	pieces = [p for p in VERSIONS if p.split("_")[-1] in args] or list(VERSIONS)
	only = next((set(int(n) for n in a[2:].split(",")) for a in args if a.startswith("v=")), None)
	install = "install=1" in args
	out_dir = K.OUT if install else next((Path(a[4:]) for a in args if a.startswith("out=")), HB.OUT_DEFAULT)
	out_dir.mkdir(parents=True, exist_ok=True)
	for piece in pieces:
		for n, v in VERSIONS[piece].items():
			if only is not None and n not in only:
				continue
			K.rng.seed(sum(map(ord, f"{piece}clay_brickv{n}")))
			kit.reset()
			MAKE[piece](v)
			HB.split_big_faces()
			K.fit_check("wall")
			HBW.paint()
			paint_moss()
			file = f"{piece}__clay_brick{'_v%d' % n if n else ''}.glb"
			png = str((K.JOUR if install else out_dir) / file.replace(".glb", ".png"))
			kit.save(str(out_dir / file), png, recenter=False, tex_size=512)
			print("PIECE_OK", file)
