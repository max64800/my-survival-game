# The Vigil of Orrin Stonejaw (F980 step 3, Nov 30): the three new traps the owner picked (2026-11-28-orrin-decisions.md).
#   blender --background --factory-startup --python builds/dungeon_orrin.py -- [id ...]   (none = all)
# Output: assets/models/dungeon/<id>.glb. All the brick ones are built from the real Hearthbrick parts
# (hearthbrick_v2.py floor / wall_body, like hearthbrick_v2_ruin.py), then broken: nothing new in the bricks themselves.
#  floor_crumbling_brick  the brick floor piece (same size and origin) with whole patches of bricks fallen out (dark
#                         holes), loose mortar crumbs in them and a few bricks sunk and tilted: the clue. It gives way
#                         under you like the other fake floors (DungeonBuild "floor").
#  trap_topple_wall       two brick walls stacked (4 m), the top broken off jagged at about 3.5 m, bricks missing, the
#                         whole thing leaning TOPPLE_LEAN forward on its bottom front edge (the hinge the game tips it
#                         round: MineTraps "topple"). Stands in a wall line like a wall piece (origin bottom centre).
#  trap_roll_bell         an old bronze bell (the foundry's bell shape, decor_nov21_cf.bell_big) lying on its side, its
#                         axis across (x), rolling on its lip: origin bottom centre, the axis BELL_R up (MineTraps "cart"
#                         with "roll").
#  orrin_bell_scrapes     pale scrape streaks the bell's lip left down the Bell Run floor (flat, walked over).
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import stonehold_v2 as SV  # noqa: E402
import hearthbrick_v2 as HB  # noqa: E402
import hearthbrick_v2_ruin as HBR  # noqa: E402
import hearthbrick_v2_walls as HBW  # noqa: E402

TOPPLE_LEAN = 7.0     # degrees it leans out (MineTraps.TOPPLE_LEAN)
TOPPLE_TOP = 3.5      # about where its broken top is (it must land short of the far wall, 4 m across)
H_BELL = 1.45
BELL_R = H_BELL * 0.62   # its lip's radius = how high its axis rolls (make_orrin.py BELL_R)


def meshes():
	return [o for o in bpy.data.objects if o.type == "MESH"]


def gbox(o):
	"""Godot-space bounds: (x0, x1, y0, y1, z0, z1)."""
	ps = [o.matrix_world @ Vector(c) for c in o.bound_box]
	xs, ys, zs = [p.x for p in ps], [p.z for p in ps], [-p.y for p in ps]
	return min(xs), max(xs), min(ys), max(ys), min(zs), max(zs)


def about(o, c, M):
	"""Turn/move object o's mesh by M round the Godot-space point c."""
	cb = Vector(K.G(c))
	o.data.transform(Matrix.Translation(cb) @ M @ Matrix.Translation(-cb))


# ================= the crumbling brick floor =================
def floor_crumbling_brick():
	HB.floor()
	r = K.rng
	patches = [(r.uniform(-0.45, 0.45), r.uniform(-0.45, 0.45), r.uniform(0.2, 0.3)) for _ in range(3)]
	holes, near = [], []
	for o in meshes():
		if o.get("role") != "brick":
			continue
		x0, x1, y0, y1, z0, z1 = gbox(o)
		if y0 < 0.18:   # (the underside's bricks, seen from below: they stay)
			continue
		cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
		d = min(math.hypot(cx - px, cz - pz) / pr for px, pz, pr in patches)
		if d < 1.0 or r.random() < 0.05:
			holes.append(o)
		elif d < 1.6:
			near.append(o)
	for o in holes:   # fallen out: a dark plate where it lay (deep shadow), sometimes crumbs of mortar and brick in it
		x0, x1, y0, y1, z0, z1 = gbox(o)
		dup = o.copy()
		dup.data = o.data.copy()
		bpy.context.scene.collection.objects.link(dup)
		dup.modifiers.clear()
		for v in dup.data.vertices:
			w = Vector(v.co)
			v.co.z = 0.212 if w.z < (y0 + y1) / 2 else 0.222   # (Blender z = Godot y)
		dup.data.materials.clear()
		dup.data.materials.append(SV.mortar_m())
		dup["role"] = "hole"
		bpy.data.objects.remove(o)
		cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
		if r.random() < 0.45:
			for k in range(r.randint(1, 3)):
				s = r.uniform(0.018, 0.035)
				g = kit.gem(K.G((cx + r.uniform(-0.04, 0.04), 0.222 + s * 0.25, cz + r.uniform(-0.04, 0.04))), (s, s * 0.8, s * 0.55),
					HB.m_mortar() if r.random() < 0.7 else HB.m_brick(), seed=r.randint(1, 9999))
				g["role"] = "mortar" if g.data.materials[0].name.startswith("limestone") else "brick"
	for o in near:   # the bricks round the holes: loose, a few sunk and tilted
		if r.random() < 0.35:
			x0, x1, y0, y1, z0, z1 = gbox(o)
			c = ((x0 + x1) / 2, y1, (z0 + z1) / 2)
			ax = Vector((r.uniform(-1, 1), r.uniform(-1, 1), 0.0)).normalized()
			about(o, c, Matrix.Translation((0, 0, -r.uniform(0.006, 0.012))) @ Matrix.Rotation(math.radians(r.uniform(4, 8)), 4, ax))


# ================= the toppling wall =================
def trap_topple_wall():
	r = K.rng
	HB.wall_body()
	before = set(bpy.data.objects)
	HB.wall_body()
	for o in HB.since(before):
		o.location.z += 2.0   # (Blender z = Godot y: the second wall on top of the first)
	bpy.context.view_layer.update()
	W = 2.0
	jag = [TOPPLE_TOP + r.uniform(-0.55, 0.15) - (0.3 if k in (2, 5) else 0.0) for k in range(8)]

	def top_at(x):
		f = (x + W / 2) / W * (len(jag) - 1)
		i = min(len(jag) - 2, max(0, int(f)))
		return jag[i] + (jag[i + 1] - jag[i]) * (f - i)

	holes, kept = [], []
	for o in meshes():
		if o.get("role") == "mortar":
			continue
		x0, x1, y0, y1, z0, z1 = gbox(o)
		cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
		if cy > top_at(cx) or y1 > TOPPLE_TOP + 0.2:
			bpy.data.objects.remove(o)
			continue
		if o.get("role") == "brick" and not o.get("dark") and 0.3 < cy < TOPPLE_TOP - 0.4 and r.random() < 0.1:
			holes.append((x0, x1, y0, y1))
			bpy.data.objects.remove(o)
			continue
		kept.append(o)
	HBR.sheet_after(kept, -W / 2 + HB.E + 0.01, W / 2 - HB.E - 0.01)
	HBR.hole_backs(holes)
	front = max(gbox(o)[5] for o in meshes())
	print("TOPPLE_FRONT %.4f" % front)   # (MineTraps.TOPPLE_PIN.z)
	M = Matrix.Rotation(math.radians(TOPPLE_LEAN), 4, "X")   # (top toward Blender -y = the game's +z: into the room)
	pivot = Vector(K.G((0.0, 0.0, front)))
	for o in meshes():
		o.matrix_world = Matrix.Translation(pivot) @ M @ Matrix.Translation(-pivot) @ o.matrix_world


# ================= the rolling bell =================
def trap_roll_bell():
	import decor_nov21_cf as CF
	parts = CF.group(lambda: CF.bell_big(0, 0, 0, H_BELL, CF.BRONZE_D(), seed=9), (0, 0, 0), (0, 90, 0))
	bpy.context.view_layer.update()
	lo = min((o.matrix_world @ v.co).z for o in parts if o.type == "MESH" for v in o.data.vertices)
	print("BELL_LIP %.4f (radius %.4f)" % (-lo, BELL_R))


# ================= the scrape marks =================
def orrin_bell_scrapes():
	import decor_nov21_cf as CF
	r = K.rng
	pale = CF.P((0.62, 0.52, 0.42), 0.9)
	for side in (-1, 1):   # two lines of streaks: where the lip and the shoulder bands touched
		y_line = side * r.uniform(0.35, 0.5)
		for k in range(4):
			x0 = r.uniform(-0.12, 0.12)
			y0 = -1.4 + k * 0.72 + r.uniform(-0.1, 0.1)
			L = r.uniform(0.45, 0.7)
			w = r.uniform(0.02, 0.04)
			bend = r.uniform(-0.04, 0.04)
			pts = [(x0 + y_line * 0 + side * 0.0 - w * 0.2, y0), (x0 + w / 2 + bend, y0 + L * 0.5), (x0 + bend * 1.5, y0 + L),
				(x0 - w / 2 + bend, y0 + L * 0.5)]
			pts = [(p[0] + y_line, p[1]) for p in pts]
			CF.prism(pts, 0.0, 0.005, pale, axis="z")


MODELS = {"floor_crumbling_brick": floor_crumbling_brick, "trap_topple_wall": trap_topple_wall,
	"trap_roll_bell": trap_roll_bell, "orrin_bell_scrapes": orrin_bell_scrapes}
HEARTHBRICK = {"floor_crumbling_brick", "trap_topple_wall"}

if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	outdir = K.GAME / "assets" / "models" / "dungeon"
	jdir = K.GAME / "journey" / "3d" / "v2_hand_built" / "dungeon"
	outdir.mkdir(parents=True, exist_ok=True)
	jdir.mkdir(parents=True, exist_ok=True)
	for name in [a for a in args if a in MODELS] or list(MODELS):
		K.rng.seed(sum(map(ord, name + "orrin")))
		kit.reset()
		try:
			MODELS[name]()
			if name in HEARTHBRICK:
				HB.split_big_faces()
				HBW.paint()
				kit.save(str(outdir / f"{name}.glb"), str(jdir / f"{name}.png"), recenter=False, tex_size=512)
			else:
				kit.save(str(outdir / f"{name}.glb"), str(jdir / f"{name}.png"), tex_size=256)
			print(f"MODEL_OK {name}")
		except Exception as e:
			import traceback
			traceback.print_exc()
			print(f"MODEL_FAILED {name}: {e!r}")
