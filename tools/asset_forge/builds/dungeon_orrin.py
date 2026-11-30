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
#  trap_push_wall_brick   Emberdeep's push wall (F982 step 4): the brick wall with a 1.4 m block of its own bricks in it,
#                         a dark gap round it, 2 m deep (parts "frame", "block"; same opening as trap_push_wall_stone)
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


# ================= the brick push wall (Emberdeep, F982 step 4) =================
PUSH_HW = 0.69      # = dungeon_pell.PUSH_HOLE half width (MineTraps.in_push: 1 m either side)
PUSH_DEPTH = 2.0    # = dungeon_pell.PUSH_DEPTH: it slams out 1.8 m, its back stays in the rock
PUSH_GAP = 0.022    # the dark finger-wide gap round the block (the only clue, like the stone one)


def _clip(o, axis, val, keep_greater):
	"""Cut object o (world space) by the plane axis = val (0 = x, 2 = Blender z = the game's y), keeping one side,
	and close the cut with a flat face. Returns False when nothing is left."""
	import bmesh
	bm = bmesh.new()
	bm.from_mesh(o.data)
	co = [0.0, 0.0, 0.0]
	co[axis] = val
	no = [0.0, 0.0, 0.0]
	no[axis] = 1.0
	geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
	res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no, clear_inner=keep_greater,
		clear_outer=not keep_greater)
	edges = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
	if edges:
		new = bmesh.ops.holes_fill(bm, edges=edges, sides=0)["faces"]
		bmesh.ops.recalc_face_normals(bm, faces=new)
	left = len(bm.faces)
	bm.to_mesh(o.data)
	bm.free()
	o.data.update()
	return left > 0


def _bake(o):
	"""Apply o's modifiers and its transform, so its mesh is in world space."""
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	for m in list(o.modifiers):
		bpy.ops.object.modifier_apply(modifier=m.name)
	o.data.transform(o.matrix_world)
	o.matrix_world = Matrix.Identity(4)


def trap_push_wall_brick():
	"""Owner's plan (Nov 28): the Bellows Walk's push wall, in the forge's own brick (it was the vault's stone one).
	The real Hearthbrick wall (HB.wall_body), its bricks cut along a 1.4 m opening from the base row to the 11th
	course; every brick inside it is the block (parts "frame" and "block", the same opening as the stone one, so
	MineTraps slams it out the same way). The block's bricks stop PUSH_GAP short all round (a dark gap, the clue),
	a sooty brick core runs 2 m back into the rock behind them."""
	HB.wall_body()
	bpy.context.view_layer.update()
	ch = (HB.FIELD_TOP - HB.BASE_H) / HB.COURSES
	hw, b0, b1, g = PUSH_HW, HB.BASE_H, HB.BASE_H + 11 * ch, PUSH_GAP
	d = 0.3
	for o in meshes():
		if o.get("role") == "mortar":
			bpy.data.objects.remove(o)
	block = []
	for o in meshes():
		x0, x1, y0, y1, z0, z1 = gbox(o)
		cy = (y0 + y1) / 2
		if not (b0 < cy < b1) or x1 <= -hw or x0 >= hw:
			continue
		_bake(o)
		dup = o.copy()
		dup.data = o.data.copy()
		bpy.context.scene.collection.objects.link(dup)
		if x0 < -hw:
			_clip(o, 0, -hw, False)
		elif x1 > hw:
			_clip(o, 0, hw, True)
		else:
			bpy.data.objects.remove(o)
		ok = _clip(dup, 0, -hw + g, True) and _clip(dup, 0, hw - g, False)
		ok = ok and _clip(dup, 2, b0 + g / 2, True) and _clip(dup, 2, b1 - g / 2, False)
		if ok:
			dup["part"] = "block"
			block.append(dup)
		else:
			bpy.data.objects.remove(dup)
	x0w, x1w = -1.0 + HB.E, 1.0 - HB.E
	SV.backing(K.Frame(oz=0.0), x0w, x1w, HB.E, 2.0 - HB.E, d * 1.13, hole=(-hw - 0.01, hw + 0.01, b0 - 0.01, b1 + 0.01))
	for sgn in (-1, 1):   # dark runners down the opening's sides, set back (what the block slides on)
		K.blk((sgn * (hw - 0.012), (b0 + b1) / 2, -0.35), (0.024, b1 - b0 - 0.004, 0.6), kit.mat("charcoal", -0.6), bevel=0.002)
	before = set(bpy.data.objects)
	# the block's own dark sheet between its bricks (the joints stay dark, like the wall's) and its core
	K.Frame(oz=0.0).box((0.0, (b0 + b1) / 2, 0.0), (2 * (hw - g) - 0.02, b1 - b0 - g - 0.02, d * 1.13 * 0.62), SV.mortar_m(), bevel=0)
	front = d / 2
	zb, zf = front - PUSH_DEPTH, -d / 2 + 0.02
	sheet = set(HB.since(before))
	K.blk((0.0, (b0 + b1) / 2, (zb + zf) / 2), (2 * (hw - g) - 0.01, b1 - b0 - g - 0.01, zf - zb), HB.m_brick(), bevel=0.01)
	for o in HB.since(before):
		o["part"] = "block"
		if o in sheet:
			o["role"] = "mortar"
		else:   # the core: dark sooty brick (seen only when it slams out)
			o["role"], o["dark"] = "brick", True
	print("PUSH_BRICK block bricks %d" % len(block))


def save_frame_block(out):
	"""Join into the two parts the game moves ("frame", "block"), both with their origin at the model's (0, 0, 0)."""
	objs = meshes()
	for o in objs:
		if not o.data.uv_layers:
			o.data.uv_layers.new(name="UVMap")
		bpy.ops.object.select_all(action="DESELECT")
		o.select_set(True)
		bpy.context.view_layer.objects.active = o
		for m in list(o.modifiers):
			bpy.ops.object.modifier_apply(modifier=m.name)
	parts = []
	groups = {"frame": [o for o in objs if o.get("part") != "block"], "block": [o for o in objs if o.get("part") == "block"]}
	for part, members in groups.items():
		bpy.ops.object.select_all(action="DESELECT")
		for o in members:
			o.select_set(True)
		bpy.context.view_layer.objects.active = members[0]
		bpy.ops.object.join()
		ob = bpy.context.object
		ob.name = part
		bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
		parts.append(ob)
	for img in bpy.data.images:
		if img.size[0] > 512:
			img.scale(512, 512)
	bpy.ops.object.select_all(action="DESELECT")
	for o in parts:
		o.select_set(True)
	bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_yup=True,
		export_image_format="JPEG", export_image_quality=85)
	sys.path.insert(0, str(Path(kit.__file__).resolve().parent))
	import glb_jpeg_fix
	glb_jpeg_fix.fix(out)
	print("PUSH_BRICK_SAVED %s parts %s" % (out, [o.name for o in parts]))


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


# ================= step 4 (Nov 30): the temple look =================
# Built like the decor pieces (Blender space: z up, front faces -Y = the game's +z, flat back at y = 0 against the wall).
#  orrin_rune_band    a carved stone strip set along a wall, its runes and Orrin's sign glowing amber (hung: make_orrin RUNE_UP)
#  orrin_wall_bell    a small bronze hand bell under an iron wall bracket, its pull rope hanging (hung: BELL_UP)
#  orrin_robe_pegs    a peg rail with two old acolyte robes, a hood and a dangling cord (stands on the floor)
#  orrin_candles_lit  a cluster of lit candles in a pool of old wax (walked over, the tended rooms only)
#  orrin_rune_circle  a ring of curved floor stones round a centre stone, a glowing rune on each (walked over)
def _th():
	import decor_nov21_th as TH
	return TH


def rune_glow():
	from night_materials import C
	return C((1.0, 0.5, 0.12), 0.4, glow=1.6)


def lit_cuts(cuts):
	"""The cut walls take the cutter's paint: give the cutters the amber glow so the grooves shine."""
	g = rune_glow()
	for c in cuts:
		c.data.materials.clear()
		c.data.materials.append(g)
	return cuts


def orrin_rune_band():
	TH = _th()
	import decor_nov21_vo as VO
	W, H, D = 1.7, 0.3, 0.09
	body = TH.B((W, D, H - 0.08), (0, -D / 2, H / 2), TH.S("b"), bevel=0.018)   # (its top and bottom hide inside the lips)
	for zz in (0.03, H - 0.03):   # a moulded lip top and bottom, a little proud
		TH.B((W + 0.04, D + 0.02, 0.06), (0, -D / 2 - 0.01, zz), TH.S("a"), bevel=0.014)
	yf = -D
	cuts = TH.runes(-W / 2 + 0.08, -0.16, H / 2 + 0.01, yf, h=0.11, w=0.016, gap=0.085, depth=0.012, under=False)
	cuts += TH.runes(0.16, W / 2 - 0.08, H / 2 + 0.01, yf, h=0.11, w=0.016, gap=0.085, depth=0.012, under=False)
	cuts += VO.eye_sign(0.0, H / 2, 0.13, yf, w=0.017, depth=0.013)
	TH.carve(body, lit_cuts(cuts))
	TH.flat_back(0.0)


def orrin_wall_bell():
	TH = _th()
	import decor_nov21_cf as CF
	H = 0.3
	z_bell = 0.06
	arm_y = -0.34
	z_arm = z_bell + H + 0.09
	TH.B((0.16, 0.03, 0.34), (0, -0.015, z_arm - 0.06), TH.IRON("dark"), bevel=0.008)   # the wall plate
	for z in (z_arm - 0.2, z_arm + 0.08):
		kit.rivet((0, -0.033, z), TH.IRON("a"), r=0.014)
	TH.rod((0, -0.02, z_arm), (0, arm_y - 0.03, z_arm), 0.018, TH.IRON("dark"))   # the arm
	TH.rod((0, -0.02, z_arm - 0.18), (0, arm_y * 0.65, z_arm - 0.012), 0.012, TH.IRON("dark"))   # its brace
	kit.cylinder(0.024, 0.04, (0, arm_y - 0.045, z_arm), TH.IRON("a"), rot=(90, 0, 0), verts=8, bevel=0.004)   # end knob
	CF.bell_big(0, arm_y, z_bell, H, kit.tex_mat("bronze", "a"), crown=False, rune_band=True, seed=4)
	R = H * 0.62
	kit.cylinder(0.34 * R, 0.022, (0, arm_y, z_bell + H + 0.006), CF.BRONZE_D(), verts=16, bevel=0.004)   # crown cap
	TH.rod((0, arm_y, z_bell + H + 0.012), (0, arm_y, z_arm - 0.012), 0.012, TH.IRON("dark"))   # the hanger
	rope = kit.tex_mat("rope", "a")
	TH.rod((0.0, arm_y, z_bell + 0.08), (0.0, arm_y, z_bell - 0.04), 0.008, TH.IRON("dark"))   # clapper
	kit.rivet((0.0, arm_y, z_bell - 0.04), TH.IRON("dark"), r=0.02)
	TH.rod((0.0, arm_y, z_bell - 0.055), (0.03, arm_y - 0.02, 0.0), 0.011, rope)   # its pull rope, frayed end
	kit.rivet((0.03, arm_y - 0.02, 0.005), rope, r=0.017)
	TH.flat_back(0.0)


def _robe(x, top, bottom, w0, w1, m, hood=False):
	"""One robe hanging from a peg by its neck: sloped shoulders, two empty sleeves hanging down its sides, deep folds,
	a ragged sagging hem, a cord belt, and (hood=True) its hood flopped down over the peg."""
	TH = _th()
	from decor_nov21_a import prism
	r = K.rng
	d = 0.1
	y0 = -0.07
	sh = top - 0.16   # the shoulder line
	pts = [(x - 0.07, top), (x + 0.07, top), (x + w0 / 2, sh), (x + w0 / 2 + 0.02, sh - 0.25), (x + w1 / 2, bottom + 0.04),
		(x + w1 * 0.25, bottom - 0.005), (x + w1 * 0.05, bottom + 0.03), (x - w1 * 0.2, bottom), (x - w1 / 2, bottom + 0.025),
		(x - w0 / 2 - 0.02, sh - 0.25), (x - w0 / 2, sh)]
	prism(pts, y0 - d, y0, m)
	for k in range(3):   # fold ridges down the front
		f = (k + 0.5) / 3 - 0.5
		xt, xb = x + f * w0 * 0.6, x + f * w1 * 0.8 + r.uniform(-0.02, 0.02)
		prism([(xt - 0.02, sh - 0.02), (xt + 0.02, sh - 0.02), (xb + 0.035, bottom + 0.06), (xb - 0.035, bottom + 0.06)],
			y0 - d - 0.024, y0 - d + 0.012, m)
	for s in (-1, 1):   # the sleeves: wide at the cuff, hanging straight down the sides
		xs = x + s * (w0 / 2 + 0.005)
		prism([(xs - 0.05, sh + 0.01), (xs + 0.05, sh + 0.01), (xs + s * 0.03 + 0.07, sh - 0.62), (xs + s * 0.03 - 0.07, sh - 0.62)],
			y0 - d - 0.05, y0 - d + 0.035, m)
	if hood:   # the hood, its point drooping down the front
		prism([(x - 0.13, top + 0.03), (x + 0.13, top + 0.03), (x + 0.11, top - 0.2), (x + 0.02, top - 0.34), (x - 0.11, top - 0.2)],
			y0 - d - 0.065, y0 - d + 0.02, m)
	rope = kit.tex_mat("rope", "a")
	zb = bottom + (top - bottom) * 0.52
	TH.B((w0 + 0.03, d + 0.05, 0.03), (x, y0 - d / 2 - 0.012, zb), rope, bevel=0.012)
	TH.rod((x + 0.05, y0 - d - 0.03, zb), (x + 0.07, y0 - d - 0.04, zb - 0.28), 0.011, rope)   # its loose end


def orrin_robe_pegs():
	TH = _th()
	wood = TH.WOOD()
	z_rail = 1.72
	TH.B((1.5, 0.05, 0.11), (0, -0.025, z_rail), wood, bevel=0.014)   # the rail on the wall
	for x in (-0.68, 0.68):
		kit.rivet((x, -0.052, z_rail), TH.IRON("dark"), r=0.014)
	for x in (-0.45, 0.0, 0.45):   # pegs, tipped up
		TH.rod((x, -0.04, z_rail - 0.01), (x, -0.16, z_rail + 0.03), 0.018, wood)
	_robe(-0.45, z_rail + 0.02, 0.06, 0.34, 0.5, kit.tex_mat("bannercloth", "dark"), hood=True)
	_robe(0.45, z_rail + 0.02, 0.35, 0.3, 0.42, kit.tex_mat("bannercloth", "a"))
	rope = kit.tex_mat("rope", "a")   # the middle peg: only a cord left dangling
	TH.rod((0.0, -0.15, z_rail + 0.02), (0.02, -0.15, z_rail - 0.5), 0.012, rope)
	TH.rod((0.0, -0.15, z_rail + 0.02), (-0.04, -0.15, z_rail - 0.36), 0.012, rope)
	TH.flat_back(0.0)


def orrin_candles_lit():
	TH = _th()
	r = K.rng
	pool = TH.sphere((0, 0, 0.0), 0.16, TH.C((0.42, 0.34, 0.22), 0.7), scale=(1.3, 1.05, 0.12), seg=14, rings=6)   # the old wax pool
	for v in pool.data.vertices:
		v.co.z = max(v.co.z, 0.0)
	for x, y, h in ((0.0, 0.0, 0.3), (0.1, 0.05, 0.2), (-0.09, 0.07, 0.16), (0.05, -0.09, 0.12), (-0.12, -0.05, 0.09),
			(0.15, -0.05, 0.06)):
		TH.candle(x, y, 0.012, r.uniform(0.022, 0.03), h + r.uniform(-0.015, 0.015), lit=True)
	TH.candle(-0.17, 0.08, 0.012, 0.024, 0.025, lit=False)   # a burnt-down stub


def orrin_rune_circle():
	TH = _th()
	from decor_nov21_a import prism
	import decor_nov21_vo as VO
	r = K.rng
	R0, R1, T = 0.52, 0.86, 0.016
	n = 10
	gap = 0.03
	for k in range(n):
		a0 = 2 * math.pi * k / n + gap / R1
		a1 = 2 * math.pi * (k + 1) / n - gap / R1
		outer = [(math.cos(a0 + (a1 - a0) * t / 4) * R1, math.sin(a0 + (a1 - a0) * t / 4) * R1) for t in range(5)]
		g0, g1 = a0 + gap * 0.6 / R0, a1 - gap * 0.6 / R0
		inner = [(math.cos(g1 - (g1 - g0) * t / 2) * R0, math.sin(g1 - (g1 - g0) * t / 2) * R0) for t in range(3)]
		s = prism(outer + inner, 0.0, T, TH.S("abc"[k % 3]))
		am = (a0 + a1) / 2
		cuts = TH.runes(-0.045, 0.045, 0.0, 0.0, h=0.13, w=0.018, gap=0.09, depth=0.008, under=False)
		M = Matrix.Translation((math.cos(am) * (R0 + R1) / 2, 0, math.sin(am) * (R0 + R1) / 2)) @ Matrix.Rotation(-am + math.pi / 2, 4, "Y")
		for c in cuts:
			c.matrix_world = M @ c.matrix_world
		TH.carve(s, lit_cuts(cuts))
	centre = prism([(math.cos(2 * math.pi * k / 12) * (R0 - 0.05) * (1 + r.uniform(-0.02, 0.02)),
		math.sin(2 * math.pi * k / 12) * (R0 - 0.05)) for k in range(12)], 0.0, T, TH.S("b"))
	TH.carve(centre, lit_cuts(VO.eye_sign(0.0, 0.0, 0.2, 0.0, w=0.024, depth=0.009)))
	for o in meshes():   # lay it down: the carved front (y = 0) faces up
		TH.apply_mods(o)
		o.data.transform(o.matrix_world)
		o.matrix_world = Matrix.Identity(4)
		o.data.transform(Matrix.Translation((0, 0, T)) @ Matrix.Rotation(math.radians(-90), 4, "X"))


MODELS = {"floor_crumbling_brick": floor_crumbling_brick, "trap_topple_wall": trap_topple_wall,
	"trap_roll_bell": trap_roll_bell, "orrin_bell_scrapes": orrin_bell_scrapes,
	"orrin_rune_band": orrin_rune_band, "orrin_wall_bell": orrin_wall_bell, "orrin_robe_pegs": orrin_robe_pegs,
	"orrin_candles_lit": orrin_candles_lit, "orrin_rune_circle": orrin_rune_circle,
	"trap_push_wall_brick": trap_push_wall_brick}
HEARTHBRICK = {"floor_crumbling_brick", "trap_topple_wall", "trap_push_wall_brick"}
TWO_PARTS = {"trap_push_wall_brick"}   # (saved as "frame" + "block")

if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	outdir = K.GAME / "assets" / "models" / "dungeon"
	jdir = K.GAME / "journey" / "3d" / "v2_hand_built" / "dungeon"
	outdir.mkdir(parents=True, exist_ok=True)
	jdir.mkdir(parents=True, exist_ok=True)
	for name in [a for a in args if a in MODELS] or list(MODELS):
		K.rng.seed(sum(map(ord, name + "orrin")))
		kit.reset()
		if "night_materials" in sys.modules:   # (its paint cache would hand out the last model's deleted paints)
			sys.modules["night_materials"]._cm.clear()
		try:
			MODELS[name]()
			if name in HEARTHBRICK:
				HB.split_big_faces()
				HBW.paint()
				if name in TWO_PARTS:
					save_frame_block(str(outdir / f"{name}.glb"))
					print(f"MODEL_OK {name}")
					continue
				kit.save(str(outdir / f"{name}.glb"), str(jdir / f"{name}.png"), recenter=False, tex_size=512)
			else:
				for o in meshes():
					if not o.data.uv_layers:
						o.data.uv_layers.new(name="UVMap")
				kit.save(str(outdir / f"{name}.glb"), str(jdir / f"{name}.png"), tex_size=256)
			print(f"MODEL_OK {name}")
		except Exception as e:
			import traceback
			traceback.print_exc()
			print(f"MODEL_FAILED {name}: {e!r}")
