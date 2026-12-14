# The Vigil of Orrin Stonejaw (F980 step 3, Nov 30): the three new traps the owner picked (2026-11-28-orrin-decisions.md).
#   blender --background --factory-startup --python builds/dungeon_orrin.py -- [id ...]   (none = all)
# Output: assets/models/dungeon/<id>.glb. All the brick ones are built from the real Hearthbrick parts
# (hearthbrick_v2.py floor / wall_body, like hearthbrick_v2_ruin.py), then broken: nothing new in the bricks themselves.
#  floor_crumbling_brick  the brick floor piece (same size and origin) with whole patches of bricks fallen out (dark
#                         holes), loose mortar crumbs in them and a few bricks sunk and tilted: the clue. It gives way
#                         under you like the other fake floors (DungeonBuild "floor"). (F1044, Dec 2: four see-through
#                         holes, loose bricks gone all over, many cracks; saved in 9 parts "chunk_0".."chunk_8" (a 3 x 3
#                         grid, save_parts) so the game drops it piece by piece: DungeonBuild._chunk_fall.)
#  floor_crumbling_flagstone  Orrin's stone twin (the Broken Bridge, F1036): a Stonehold floor whose middle stone broke
#                         in four, two quarters fallen through, up to three outer stones gone too (see-through holes),
#                         cracks, rubble, soil. Chunked like the brick one (F1044).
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


# ================= the crumbling floors (F980; redone Dec 1, F1035 + F1036) =================
# Owner, Dec 1: "I thought it was just a different floor ... a few bricks in the middle missing (holes), cracked, dirty,
# crumbly, so you can tell before you step on it." (Round 1 had shallow pale holes: they read as a pattern.) Now: a
# real hole in the middle you look down through into the dark pit, the pieces round it sunk and tipped toward it,
# grimy, with soil and crumbs, and cracks that are real splits (a piece cut in two, pulled apart, dark under the gap:
# never strips lying on top, dungeon_stonehold.py round 2: "they looked like sticks").
CRACK_M = lambda: kit.mat("charcoal", -0.3, rough=1.0)  # noqa: E731
E = SV.E   # every outer face stays this far inside the piece box (Rule 2)


def _flat():
	"""Bake every part's own turn and place into its mesh (the cutting below works in world space)."""
	for o in meshes():
		if o.matrix_world != Matrix.Identity(4):
			o.data.transform(o.matrix_world)
			o.matrix_world = Matrix.Identity(4)


def _hits(o, R):
	x0, x1, y0, y1, z0, z1 = gbox(o)
	return x0 < R[1] and x1 > R[0] and z0 < R[3] and z1 > R[2]


def _cut_slabs(R, above=-1.0):
	"""The see-through hole R = (x0, x1, z0, z1) through every bed and core layer it crosses: each layer is rebuilt
	as up to 4 blocks round it (same paint and role)."""
	for o in list(meshes()):
		if o.get("role") != "mortar" or not _hits(o, R):
			continue
		x0, x1, y0, y1, z0, z1 = gbox(o)
		if y0 < above:
			continue
		if not o.get("slab") and min(x1 - x0, z1 - z0) < 0.3:   # (crumbs; a bed already cut round one hole stays a "slab")
			continue
		m, role = o.data.materials[0], o.get("role")
		bpy.data.objects.remove(o)
		a, b_, c, e = R
		for (p0, p1, q0, q1) in ((x0, x1, z0, c), (x0, x1, e, z1), (x0, a, c, e), (b_, x1, c, e)):
			if p1 - p0 > 0.01 and q1 - q0 > 0.01:
				before = set(bpy.data.objects)
				K.blk(((p0 + p1) / 2, (y0 + y1) / 2, (q0 + q1) / 2), (p1 - p0, y1 - y0, q1 - q0), m, bevel=0)
				for n in set(bpy.data.objects) - before:
					n["role"] = role
					n["slab"] = True


def _split(o, pt, nrm, gap):
	"""Cut piece o in two along the upright plane through pt (x, z) facing nrm (x, z); the halves move gap/2 apart.
	Returns both halves (o keeps the +nrm side)."""
	import bmesh
	two = o.copy()
	two.data = o.data.copy()
	bpy.context.scene.collection.objects.link(two)
	co, no = Vector((pt[0], -pt[1], 0.0)), Vector((nrm[0], -nrm[1], 0.0)).normalized()
	for ob, keep_plus in ((o, True), (two, False)):
		bm = bmesh.new()
		bm.from_mesh(ob.data)
		res = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no,
			clear_inner=keep_plus, clear_outer=not keep_plus)
		cut = [g for g in res["geom_cut"] if isinstance(g, bmesh.types.BMEdge)]
		if cut:
			bmesh.ops.holes_fill(bm, edges=cut)
		bm.to_mesh(ob.data)
		bm.free()
		ob.data.transform(Matrix.Translation(no * (gap / 2 if keep_plus else -gap / 2)))
	return [o, two]


def _crack(tops, path, gap, under_y, hole=None):
	"""A crack along path [(x, z), ...]: every top piece it crosses is split (a dark strip low in the gap)."""
	for (ax, az), (bx, bz) in zip(path, path[1:]):
		dx, dz = bx - ax, bz - az
		ln = math.hypot(dx, dz)
		nrm = (-dz / ln, dx / ln)
		for o in list(tops):
			ps = [(v.co.x, -v.co.y) for v in o.data.vertices]
			side = [(x - ax) * nrm[0] + (z - az) * nrm[1] for x, z in ps]
			along = [((x - ax) * dx + (z - az) * dz) / ln for x, z in ps]
			if min(side) < -0.01 and max(side) > 0.01 and max(along) > 0.02 and min(along) < ln - 0.02:
				tops.remove(o)
				tops.extend(_split(o, (ax, az), nrm, gap))
		if hole and any(hole[0] - 0.04 < x < hole[1] + 0.04 and hole[2] - 0.04 < z < hole[3] + 0.04 for x, z in ((ax, az), (bx, bz), ((ax + bx) / 2, (az + bz) / 2))):
			continue   # (no strip over the hole: round 1 it hung in the air like a stick)
		before = set(bpy.data.objects)   # the dark down in the gap (hidden under the pieces everywhere else)
		K.blk(((ax + bx) / 2, under_y, (az + bz) / 2), (ln + 0.01, 0.008, 0.022), CRACK_M(), bevel=0, ry=math.atan2(-dz, dx))
		for n in set(bpy.data.objects) - before:
			n["role"] = "crack"


def _crack_paths(cx, cz, start, n, lim, r):
	"""n jagged cracks running out from round (cx, cz), starting `start` out, staying inside +-lim."""
	paths = []
	a0 = r.uniform(0, 2 * math.pi)
	for k in range(n):
		a = a0 + 2 * math.pi * k / n + r.uniform(-0.35, 0.35)
		x, z = cx + math.cos(a) * start, cz + math.sin(a) * start
		pts = [(x, z)]
		for j in range(r.randint(3, 4)):
			a += r.uniform(-0.6, 0.6)
			st = r.uniform(0.11, 0.17)
			nx, nz = x + math.cos(a) * st, z + math.sin(a) * st
			if abs(nx) > lim or abs(nz) > lim:
				break
			x, z = nx, nz
			pts.append((x, z))
		if len(pts) >= 3:
			paths.append(pts)
	return paths


def _tip_toward(o, cx, cz, deg, sink, top):
	"""Sink piece o and tip it toward (cx, cz) (its near side goes down)."""
	x0, x1, y0, y1, z0, z1 = gbox(o)
	mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
	d = Vector((cx - mx, -(cz - mz), 0.0))
	if d.length < 1e-4:
		return
	ax = Vector((0, 0, 1)).cross(d.normalized())
	about(o, (mx, top, mz), Matrix.Translation((0, 0, -sink)) @ Matrix.Rotation(math.radians(deg), 4, ax))


def _soil(x, z, y, s, r):
	"""A little heap of grit and dust (sharp bits, never round blobs: round 1 looked like cookies), about s across."""
	for k in range(max(3, int(s / 0.018))):
		a, d = r.uniform(0, 2 * math.pi), r.uniform(0, s * 0.5)
		sz = r.uniform(0.014, 0.03) * (1.3 - d / s)
		m = kit.tex_mat(r.choice(("brownrock", "greystone", "soil")), "dark")
		g = kit.gem(K.G((x + math.cos(a) * d, y + sz * 0.2, z + math.sin(a) * d)), (sz, sz * 0.85, sz * 0.5), m, seed=r.randint(1, 9999))
		g["role"] = "soil"


def _crumbs(x, z, y, r, n, m):
	for k in range(n):
		sz = r.uniform(0.018, 0.04)
		g = kit.gem(K.G((x + r.uniform(-0.05, 0.05), y + sz * 0.25, z + r.uniform(-0.05, 0.05))), (sz, sz * 0.8, sz * 0.55), m, seed=r.randint(1, 9999))
		g["role"] = "crumb"


def _settle():
	"""Drop every crumb, grit bit and rubble stone straight down onto what is under it (round 1: some floated 2-3 cm);
	any with nothing under it (over the hole) goes."""
	bpy.context.view_layer.update()
	solid = [o for o in meshes() if o.get("role") not in ("crumb", "soil", "rubble")]
	for o in [o for o in meshes() if o.get("role") in ("crumb", "soil", "rubble")]:
		vs = [o.matrix_world @ v.co for v in o.data.vertices]
		lo = min(v.z for v in vs)
		mid = sum(vs, Vector()) / len(vs)
		top = None
		for b in solid:
			inv = b.matrix_world.inverted()
			ok, loc, *_ = b.ray_cast(inv @ Vector((mid.x, mid.y, lo + 0.05)), (inv.to_3x3() @ Vector((0, 0, -1))).normalized())
			if ok:
				z = (b.matrix_world @ loc).z
				top = z if top is None else max(top, z)
		if top is None or lo - top > 0.25:
			bpy.data.objects.remove(o)
			continue
		o.location.z -= lo - top + 0.004
		solid.append(o)
		bpy.context.view_layer.update()


# F1044 (owner, Dec 2: "a lot more holes, a lot more broken", and "a better animation of the floors falling"): every
# fake floor now has several see-through holes, more cracks and gaps, and is saved as CHUNKS (a 3 x 3 grid, parts
# "chunk_0".."chunk_8") so the game drops it piece by piece (DungeonBuild._tumble), never as one slab.
BRICK_HOLES = (   # (cx, cz, rx, rz, see-through R): every R sits between the joists (z -0.42 / 0 / 0.42)
	(-0.25, 0.21, 0.34, 0.28, (-0.44, -0.06, 0.085, 0.335)),
	(0.38, -0.21, 0.3, 0.27, (0.2, 0.54, -0.335, -0.085)),
	(0.4, 0.6, 0.22, 0.17, (0.28, 0.52, 0.5, 0.68)),
	(-0.45, -0.6, 0.2, 0.16, (-0.56, -0.34, -0.68, -0.52)),
)
CHUNK_CUTS = (-0.33, 0.33)

# One connected break per tile. It tears across the layers and snaps the joists it crosses.
ORRIN_BRICK_OUTLINES = (
	((-0.71, 0.11), (-0.52, 0.36), (-0.20, 0.42), (-0.29, 0.68), (0.06, 0.57),
		(0.41, 0.71), (0.68, 0.48), (0.56, 0.21), (0.70, -0.08), (0.18, -0.21),
		(0.05, -0.47), (-0.18, -0.25), (-0.49, -0.43), (-0.43, -0.11)),
	((-0.70, 0.55), (-0.41, 0.67), (-0.34, 0.46), (-0.03, 0.60), (0.18, 0.31),
		(0.56, 0.27), (0.64, 0.02), (0.36, -0.07), (0.47, -0.35), (0.21, -0.64),
		(-0.04, -0.54), (-0.22, -0.28), (-0.47, -0.40), (-0.59, -0.16), (-0.48, 0.09)),
	((-0.71, -0.08), (-0.59, 0.20), (-0.35, 0.15), (-0.29, 0.42), (0.08, 0.52),
		(0.14, 0.24), (0.46, 0.32), (0.69, 0.11), (0.51, -0.23), (0.55, -0.54),
		(0.30, -0.48), (0.14, -0.70), (-0.18, -0.59), (-0.43, -0.66), (-0.36, -0.34)),
)


def orrin_echo_floor(variant):
	outline = ORRIN_BRICK_OUTLINES[variant]
	x, z = zip(*outline)
	a, b, c, d = min(x), max(x), min(z), max(z)
	floor_crumbling_brick(
		holes=[((a + b) / 2, (c + d) / 2, (b - a) / 2, (d - c) / 2, (a, b, c, d))],
		scattered_bricks=0, outline=outline,
	)


def _tear_floor(outline, bounds):
	parts = [o for o in meshes() if o.get("role") in ("brick", "mortar", "timber") and _hits(o, bounds)]
	cutter = SV.slab_xz(outline, -0.15, 0.43, HB.m_mortar(), c=0.015)
	for part in parts:
		bpy.context.view_layer.objects.active = part
		cut = part.modifiers.new("Break through floor", "BOOLEAN")
		cut.operation = "DIFFERENCE"
		cut.object = cutter
		cut.solver = "EXACT"
		bpy.ops.object.modifier_apply(modifier=cut.name)
		if not part.data.polygons:
			bpy.data.objects.remove(part, do_unlink=True)
	bpy.data.objects.remove(cutter, do_unlink=True)


def floor_crumbling_brick(holes=BRICK_HOLES, scattered_bricks=9, outline=None):
	"""The brick floor piece (HB.floor: herringbone bricks on a mortar bed, a dark core, bricks again underneath on
	joists at z -0.42 / 0 / 0.42), badly broken: four holes you see down through (between the joists), the bricks round
	them gone, sunk, tipped and burnt dark, soil and crumbs, many cracks, and loose bricks gone all over (soil in their
	beds)."""
	HB.floor()
	_flat()
	r = K.rng
	TOP = 0.244   # (HB.floor: the bricks' tops, h - E)
	if outline:
		_tear_floor(outline, holes[0][4])
	bricks = [o for o in meshes() if o.get("role") == "brick"]
	tops = [o for o in bricks if gbox(o)[2] > 0.18]
	if not outline:
		for o in bricks:
			x0, x1, y0, y1, z0, z1 = gbox(o)
			mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
			for cx, cz, rx, rz, R in holes:
				d = math.hypot((mx - cx) / rx, (mz - cz) / rz)
				if (o in tops and (d < 1.0 + r.uniform(-0.15, 0.15) or _hits(o, R))) or (o not in tops and _hits(o, R)):
					if o in tops:
						tops.remove(o)
					bpy.data.objects.remove(o)
					break
		for cx, cz, rx, rz, R in holes:
			_cut_slabs((cx - rx * 0.85, cx + rx * 0.85, cz - rz * 0.85, cz + rz * 0.85), above=0.18)
			_cut_slabs(R)
	bed = max(gbox(o)[3] for o in meshes() if o.get("role") == "mortar" and gbox(o)[3] < TOP - 0.01)

	def near_hole(mx, mz, f):
		return min(math.hypot((mx - cx) / rx, (mz - cz) / rz) for cx, cz, rx, rz, R in holes) < f

	far = []   # loose bricks gone all over (soil in their beds)
	for o in sorted(tops, key=lambda o: r.random()):
		if len(far) == scattered_bricks:
			break
		x0, x1, y0, y1, z0, z1 = gbox(o)
		mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
		if not near_hole(mx, mz, 1.5) and max(abs(mx), abs(mz)) < 0.65 and all(math.hypot(mx - a, mz - b) > 0.25 for a, b in far):
			far.append((mx, mz))
			tops.remove(o)
			bpy.data.objects.remove(o)
			_soil(mx, mz, bed, 0.08, r)
			_crumbs(mx, mz, bed + 0.02, r, 2, HB.m_brick())
	for cx, cz, rx, rz, R in holes:
		for path in _crack_paths(cx, cz, max(rx, rz) * 0.9, 5, 0.66, r):
			_crack(tops, path, 0.009, bed + 0.001, R)
	for o in tops:   # round the holes: sunk, tipped toward the nearest, burnt and grimy; the rest grimy here and there
		x0, x1, y0, y1, z0, z1 = gbox(o)
		mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
		cx, cz, rx, rz, R = min(holes, key=lambda h: math.hypot((mx - h[0]) / h[2], (mz - h[1]) / h[3]))
		d = math.hypot((mx - cx) / rx, (mz - cz) / rz)
		if d < 1.8:
			if r.random() < 0.75:
				_tip_toward(o, cx, cz, r.uniform(5, 11) * max(0.4, 1.9 - d), r.uniform(0.008, 0.02), TOP)
			if r.random() < 0.55:
				o["dark"] = True
		else:
			if r.random() < 0.3:
				_tip_toward(o, cx, cz, r.uniform(2, 5), r.uniform(0.003, 0.01), TOP)
			if r.random() < 0.3:
				o["dark"] = True
	for cx, cz, rx, rz, R in holes:   # soil and crumbs heaped round every hole's lip and on the ledge inside it
		n = 9 if rx > 0.25 else 6
		for k in range(n):
			a = 2 * math.pi * k / n + r.uniform(-0.2, 0.2)
			x, z = cx + math.cos(a) * rx * r.uniform(1.0, 1.25), cz + math.sin(a) * rz * r.uniform(1.0, 1.25)
			if max(abs(x), abs(z)) < 0.7:
				_soil(x, z, TOP - 0.004, r.uniform(0.05, 0.09), r)
				if k % 2:
					_crumbs(x, z, TOP, r, r.randint(1, 3), HB.m_mortar() if r.random() < 0.6 else HB.m_brick())
		for k in range(3):
			a = 2 * math.pi * k / 3 + r.uniform(-0.3, 0.3)
			x, z = cx + math.cos(a) * rx * 0.6, cz + math.sin(a) * rz * 0.6
			if not (R[0] < x < R[1] and R[2] < z < R[3]):
				_crumbs(x, z, bed, r, 2, HB.m_brick())
	_settle()


def _chunks():
	"""Cut every part along the chunk grid lines (no gap, no cap: the halves meet exactly, so nothing shimmers) and
	tag each with the grid cell its middle is in (saved as parts "chunk_<n>")."""
	import bmesh
	_flat()
	for axis in (0, 2):
		for cut in CHUNK_CUTS:
			for o in list(meshes()):
				x0, x1, y0, y1, z0, z1 = gbox(o)
				lo, hi = (x0, x1) if axis == 0 else (z0, z1)
				if not (lo < cut - 0.005 and hi > cut + 0.005):
					continue
				two = o.copy()
				two.data = o.data.copy()
				bpy.context.scene.collection.objects.link(two)
				co = Vector((cut, 0, 0)) if axis == 0 else Vector((0, -cut, 0))
				no = Vector((1, 0, 0)) if axis == 0 else Vector((0, -1, 0))
				for ob, keep_plus in ((o, True), (two, False)):
					bm = bmesh.new()
					bm.from_mesh(ob.data)
					bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no,
						clear_inner=keep_plus, clear_outer=not keep_plus)
					bm.to_mesh(ob.data)
					bm.free()
				for ob in (o, two):
					if len(ob.data.polygons) == 0:
						bpy.data.objects.remove(ob)
	for o in meshes():
		x0, x1, y0, y1, z0, z1 = gbox(o)
		mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
		col = 0 if mx < CHUNK_CUTS[0] else (2 if mx > CHUNK_CUTS[1] else 1)
		row = 0 if mz < CHUNK_CUTS[0] else (2 if mz > CHUNK_CUTS[1] else 1)
		o["part"] = "chunk_%d" % (row * 3 + col)


def save_parts(out, tex=512):
	"""Join by o["part"] and save each as its own mesh part (origin at the model's (0, 0, 0))."""
	objs = meshes()
	for o in objs:
		if not o.data.uv_layers:
			o.data.uv_layers.new(name="UVMap")
		bpy.ops.object.select_all(action="DESELECT")
		o.select_set(True)
		bpy.context.view_layer.objects.active = o
		for m in list(o.modifiers):
			bpy.ops.object.modifier_apply(modifier=m.name)
	groups = {}
	for o in objs:
		groups.setdefault(o.get("part", "chunk_4"), []).append(o)
	parts = []
	for part, members in sorted(groups.items()):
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
		if img.size[0] > tex:
			img.scale(tex, tex)
	bpy.ops.object.select_all(action="DESELECT")
	for o in parts:
		o.select_set(True)
	bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_yup=True,
		export_image_format="JPEG", export_image_quality=85)
	sys.path.insert(0, str(Path(kit.__file__).resolve().parent))
	import glb_jpeg_fix
	glb_jpeg_fix.fix(out)
	print("PARTS_SAVED %s parts %s" % (out, [o.name for o in parts]))


def floor_crumbling_flagstone(w=2.0, h=0.25, dd=2.0, extra=3, spread=True, heaps=0, lip=0.06):
	"""Orrin's stone fake floor (the Broken Bridge, F1036; was Hald's loose stone, which stays as it is): a Stonehold
	floor (stone band round the edge, dark stone bed, chisel-cut flagstones) whose middle stone has broken in four:
	one quarter fallen through (you see down into the pit), the other three sunk and tipped into the hole, cracks out
	through the stones round it, grit, rubble and soil."""
	r = K.rng
	jh, rd = 0.13, 0.16
	x0, x1, z0, z1 = -w / 2 + E, w / 2 - E, -dd / 2 + E, dd / 2 - E
	outer = [(x0, z1), (x1, z1), (x1, z0), (x0, z0)]
	inner = [(x0 + rd, z1 - rd), (x1 - rd, z1 - rd), (x1 - rd, z0 + rd), (x0 + rd, z0 + rd)]
	SV.floor_rim(outer, inner, E, E + jh, per_side=max(2, round(max(w, dd) / 0.6)))
	before = set(bpy.data.objects)   # the dark stone bed inside the band
	K.blk((0, E + jh / 2 + 0.003, 0), (w - 2 * E - 2 * rd - 0.01, jh - 0.006, dd - 2 * E - 2 * rd - 0.01), kit.tex_mat("greystone", "dark"), bevel=0)
	for n in set(bpy.data.objects) - before:
		n["role"] = "mortar"
	hx = hz = 0.36
	fy0, fy1 = E + jh + 0.004, h - E
	before = set(bpy.data.objects)
	for (a, b_, c, e) in ((x0, x1, z0, -hz), (x0, x1, hz, z1), (x0, -hx, -hz, hz), (hx, x1, -hz, hz)):
		SV.flagstones(a, b_, c, e, fy0, fy1)
	for o in set(bpy.data.objects) - before:   # (their own mortar beds sat inside the stones: shimmer through the cracks)
		if o.get("role") == "mortar":
			bpy.data.objects.remove(o)
	# the broken middle stone: four pieces, split at (sx, sz)
	sx, sz = r.uniform(-0.05, 0.05), r.uniform(-0.05, 0.05)
	quads = [(-hx, sx, -hz, sz), (sx, hx, -hz, sz), (-hx, sx, sz, hz), (sx, hx, sz, hz)]
	gone = r.randrange(4)
	gone2 = 3 - gone   # (F1044: two quarters fallen through, corner to corner)
	g = 0.012
	for k, (a, b_, c, e) in enumerate(quads):
		if k in (gone, gone2):
			continue
		th = (fy1 - fy0) - r.uniform(0.004, 0.01)
		SV.block(((a + b_) / 2, fy1 - th / 2 - 0.003, (c + e) / 2), (b_ - a - g, th, e - c - g), SV.stone_m(), cut=r.uniform(0.03, 0.045), tilt=0.0, dent=0.014, free="y")
	_flat()
	for o in set(bpy.data.objects) - before:
		if o.type == "MESH" and o.get("role") != "mortar":
			o["role"] = "stone"
	TOP = fy1 - 0.003
	holes = [quads[gone], quads[gone2]]
	outer_stones = [o for o in meshes() if o.get("role") == "stone" and gbox(o)[3] > TOP - 0.05]
	for o in sorted(outer_stones, key=lambda o: r.random()):   # (F1044) and three whole stones further out fallen through
		x0_, x1_, y0_, y1_, z0_, z1_ = gbox(o)
		if min(x1_ - x0_, z1_ - z0_) < 0.22 or max(abs(x0_), abs(x1_), abs(z0_), abs(z1_)) > 1.0:
			continue
		if max(abs((x0_ + x1_) / 2), abs((z0_ + z1_) / 2)) < hx + 0.1:
			continue
		if spread and any(_hits(o, (h[0] - 0.15, h[1] + 0.15, h[2] - 0.15, h[3] + 0.15)) for h in holes[2:]):
			continue
		holes.append((x0_, x1_, z0_, z1_))
		bpy.data.objects.remove(o)
		if len(holes) == 2 + extra:
			break
	for a, b_, c, e in holes:
		_cut_slabs((a + lip, b_ - lip, c + lip, e - lip))
	tops = [o for o in meshes() if o.get("role") == "stone"]
	bed = max(gbox(o)[3] for o in meshes() if o.get("role") == "mortar" and gbox(o)[3] < TOP - 0.01)
	for a, b_, c, e in holes:
		R = (a + lip, b_ - lip, c + lip, e - lip)
		for path in _crack_paths((a + b_) / 2, (c + e) / 2, max(b_ - a, e - c) * 0.6, 4, 0.62, r):
			_crack(tops, path, 0.01, bed + 0.001, R)
	for o in tops:   # the pieces round the holes: sunk and tipped into the nearest (the middle stone's quarters most)
		x0_, x1_, y0_, y1_, z0_, z1_ = gbox(o)
		mx, mz = (x0_ + x1_) / 2, (z0_ + z1_) / 2
		h = min(holes, key=lambda h: math.hypot(mx - (h[0] + h[1]) / 2, mz - (h[2] + h[3]) / 2))
		cx, cz = (h[0] + h[1]) / 2, (h[2] + h[3]) / 2
		d = math.hypot(mx - cx, mz - cz)
		if d < 0.6 and r.random() < 0.65:   # (grimy round the holes)
			o.data.materials[0] = kit.tex_mat("greystone", "dark")
		if max(abs(mx), abs(mz)) < hx:
			_tip_toward(o, cx, cz, r.uniform(7, 11), r.uniform(0.018, 0.03), TOP)
		elif d < 0.6 and r.random() < 0.7 and max(abs(x0_), abs(x1_), abs(z0_), abs(z1_)) < 0.9:   # (edge stones stay in the 2 m box)
			_tip_toward(o, cx, cz, r.uniform(3, 7), r.uniform(0.006, 0.016), TOP)
	low = E + jh   # rubble and grit on the bed's ledge round each see-through hole, soil and grit round the lips
	for a, b_, c, e in holes:
		_ledge_rubble(a, b_, c, e, low, r, 6 if (a, b_, c, e) in quads else 4)
		cx, cz = (a + b_) / 2, (c + e) / 2
		rr = max(b_ - a, e - c) * 0.5
		for k in range(7):
			ang = 2 * math.pi * k / 7 + r.uniform(-0.25, 0.25)
			x, z = cx + math.cos(ang) * rr * r.uniform(1.05, 1.3), cz + math.sin(ang) * rr * r.uniform(1.05, 1.3)
			if max(abs(x), abs(z)) < 0.7 and not any(h[0] < x < h[1] and h[2] < z < h[3] for h in holes):
				_soil(x, z, TOP - 0.004, r.uniform(0.05, 0.1), r)
				if k % 2:
					_crumbs(x, z, TOP, r, r.randint(1, 3), SV.stone_m())
	for k in range(heaps):   # (F1223) heaps of broken stone and gravel on the stones that are left
		for t in range(40):
			x, z = r.uniform(-0.68, 0.68), r.uniform(-0.68, 0.68)
			if not any(h[0] - 0.08 < x < h[1] + 0.08 and h[2] - 0.08 < z < h[3] + 0.08 for h in holes):
				break
		else:
			continue
		for n in range(r.randint(2, 4)):
			o = kit.gem(K.G((x + r.uniform(-0.06, 0.06), TOP + 0.02, z + r.uniform(-0.06, 0.06))),
				(r.uniform(0.06, 0.1), r.uniform(0.04, 0.06), r.uniform(0.05, 0.08)), SV.stone_m(), seed=r.randint(1, 9999))
			o["role"] = "rubble"
		_crumbs(x, z, TOP, r, r.randint(3, 5), SV.stone_m())
	_settle()


def floor_broken_flagstone():
	"""Shield Hall's fake floor (F1223: 'I barely noticed, like 1 stone missing'): the crumbling flagstone floor, but
	about half its stones gone, the rest tipped and cracked, heaps of rubble and gravel on top. It shouts 'don't step'."""
	floor_crumbling_flagstone(extra=8, spread=False, heaps=5, lip=0.025)


def _ledge_rubble(a, b_, c, e, low, r, n):
	"""n rubble stones on the bed's ledge round the see-through hole (a, b_, c, e)."""
	for k in range(n):
		t = k / n + r.uniform(-0.04, 0.04)
		side = int(t * 4) % 4
		f = (t * 4) % 1
		x = (a + 0.03) if side == 0 else (b_ - 0.03) if side == 1 else a + 0.03 + f * (b_ - a - 0.06)
		z = c + 0.03 + f * (e - c - 0.06) if side < 2 else (c + 0.03) if side == 2 else (e - 0.03)
		if max(abs(x), abs(z)) > 0.78:   # (only on the bed, never out on the edge band)
			continue
		o = kit.gem(K.G((x, low + 0.012, z)), (r.uniform(0.05, 0.08), r.uniform(0.04, 0.06), r.uniform(0.03, 0.045)), kit.tex_mat("greystone", "dark"), seed=r.randint(1, 9999))
		o["role"] = "rubble"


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


def _cloth(fn, NA, NB, m, thick=0.012, wrap=False):
	"""A soft sheet of cloth: fn(s, t) -> a Blender point (s across, t down, both 0..1), smooth shaded, thickened.
	(F1033, owner Dec 1: the robes were flat cut-out slabs, "very blocky". Cloth is a bent sheet, not a prism.)"""
	cols = NA if wrap else NA + 1
	verts = [fn(k / NA, i / NB) for i in range(NB + 1) for k in range(cols)]
	faces = [(i * cols + k, i * cols + ((k + 1) % cols if wrap else k + 1), (i + 1) * cols + ((k + 1) % cols if wrap else k + 1),
		(i + 1) * cols + k) for i in range(NB) for k in range(NA)]
	o = kit._mesh_obj("cloth", verts, faces, m, smooth=True)
	sol = o.modifiers.new("thick", "SOLIDIFY")
	sol.thickness, sol.offset = thick, 0.0
	return o


def _cord(pts, r, m, sides=6):
	"""A soft rope along a line of points (the belt round the waist, its hanging ends)."""
	P = [Vector(p) for p in pts]
	verts, faces = [], []
	for i, p in enumerate(P):
		d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
		u = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized()
		v = d.cross(u)
		verts += [tuple(p + (u * math.cos(2 * math.pi * k / sides) + v * math.sin(2 * math.pi * k / sides)) * r) for k in range(sides)]
	faces = [(i * sides + k, i * sides + (k + 1) % sides, (i + 1) * sides + (k + 1) % sides, (i + 1) * sides + k)
		for i in range(len(P) - 1) for k in range(sides)]
	faces += [tuple(range(sides - 1, -1, -1)), tuple((len(P) - 1) * sides + k for k in range(sides))]
	return kit._mesh_obj("cord", verts, faces, m, smooth=True)


def _robe(x, top, bottom, w0, w1, m, hood=False, nf=4.5):
	"""One robe hanging from a peg by its neck: gathered at the peg, sloping shoulders, soft folds fanning out and
	deepening toward a wavy hem, pulled in by a cord belt, two empty sleeves hanging down its sides, and (hood=True)
	its hood flopped over the peg with the point drooping down the front."""
	r = K.rng
	ph = r.uniform(0, 6.28)
	sh = top - 0.15   # the shoulder line
	zb = bottom + (top - bottom) * 0.55   # the belt
	L = top - bottom

	def smooth(a):
		a = min(max(a, 0.0), 1.0)
		return a * a * (3 - 2 * a)

	def body(s, t):
		u = 2 * s - 1
		fold = math.sin(2 * math.pi * nf * s + ph)
		hem = bottom + 0.035 * math.cos(2 * math.pi * nf * s + ph) + 0.02 * math.sin(11 * s + ph)
		z = top - t * (top - hem)
		k = smooth((top - z) / (top - sh))   # neck (0) to shoulder (1)
		hw = 0.06 + (w0 / 2 - 0.06) * k ** 0.7 + (w1 - w0) / 2 * max(0.0, (sh - z) / (sh - bottom))
		cinch = 1 - 0.16 * math.exp(-((z - zb) / 0.07) ** 2)   # the belt pulls the waist in
		amp = (0.004 + 0.028 * t ** 1.3) * (0.4 + 0.6 * k)
		X = x + u * hw * cinch + 0.25 * amp * math.cos(2 * math.pi * nf * s + ph)
		D = (0.11 - 0.03 * t) * cinch   # how far it stands off the wall: held out by the peg, hanging back below
		Y = -0.02 - D * math.sqrt(max(0.0, 1 - u * u)) - amp * fold
		return (X, min(Y, -0.012), z)

	_cloth(body, 26, 30, m)
	for sd in (-1, 1):   # the sleeves: soft tubes hanging down the sides, wider at the open cuff, a little bunched
		x0 = x + sd * (w0 / 2 - 0.035)
		x1 = x + sd * (w0 / 2 + 0.03)
		zc = sh - 0.62 - r.uniform(0, 0.05)

		def sleeve(s, t, x0=x0, x1=x1, zc=zc, sd=sd):
			a = 2 * math.pi * s
			rr = (0.042 + 0.03 * t) * (1 + 0.08 * math.sin(t * 17 + sd)) * (1 + 0.04 * math.sin(3 * a + t * 5))
			cz = sh + 0.02 - t * (sh + 0.02 - zc) - 0.02 * math.cos(a) * t
			cx = x0 + (x1 - x0) * smooth(t * 1.6) + sd * 0.012 * math.sin(t * 3)
			cy = -0.075 - 0.01 * t
			return (cx + rr * math.cos(a), min(cy + 0.62 * rr * math.sin(a), -0.012), cz)

		_cloth(sleeve, 12, 14, m, thick=0.01, wrap=True)
	if hood:   # the hood over the peg: up from the back, over the top, the point drooping down the front
		def hood_pt(s, t):
			u = 2 * s - 1
			p0, p1, p2 = Vector((-0.04, top + 0.02)), Vector((-0.24, top + 0.1)), Vector((-0.2, top - 0.3))
			c = p0 * (1 - t) ** 2 + p1 * 2 * t * (1 - t) + p2 * t * t
			d = (p1 - p0) * 2 * (1 - t) + (p2 - p1) * 2 * t
			n = Vector((d.y, -d.x)).normalized()
			if n.dot(c - Vector((-0.08, top - 0.1))) < 0:
				n = -n
			hw = 0.14 * (1 - t ** 1.6) + 0.012
			bulge = 0.07 * (1 - t) * (1 - u * u) + 0.012 * math.sin(2 * math.pi * 3 * s + ph) * t
			q = c + n * bulge
			return (x + u * hw, min(q.x, -0.012), q.y)

		_cloth(hood_pt, 16, 14, m)
	rope = kit.tex_mat("rope", "a")   # the cord belt round the front, knotted, both ends hanging
	tb = (top - zb) / (top - bottom)
	belt = []
	for k in range(15):
		X, Y, Z = body(0.03 + 0.94 * k / 14, tb)
		belt.append((X, Y - 0.011, zb + 0.004 * math.sin(k)))
	_cord(belt, 0.011, rope)
	kx = belt[9]
	kit.rivet((kx[0], kx[1] - 0.008, kx[2]), rope, r=0.019)   # the knot
	for dx, ln in ((0.015, 0.3), (-0.02, 0.22)):
		_cord([(kx[0], kx[1] - 0.01, kx[2]), (kx[0] + dx * 0.5, kx[1] - 0.02, kx[2] - ln * 0.4),
			(kx[0] + dx, kx[1] - 0.025, kx[2] - ln * 0.75), (kx[0] + dx * 1.3, kx[1] - 0.02, kx[2] - ln)], 0.009, rope)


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


MODELS = {"floor_crumbling_brick": floor_crumbling_brick, "floor_crumbling_flagstone": floor_crumbling_flagstone,
	"floor_broken_flagstone": floor_broken_flagstone,
	"trap_topple_wall": trap_topple_wall,
	"trap_roll_bell": trap_roll_bell, "orrin_bell_scrapes": orrin_bell_scrapes,
	"orrin_rune_band": orrin_rune_band, "orrin_wall_bell": orrin_wall_bell, "orrin_robe_pegs": orrin_robe_pegs,
	"orrin_candles_lit": orrin_candles_lit, "orrin_rune_circle": orrin_rune_circle,
	"trap_push_wall_brick": trap_push_wall_brick}
ECHO_FLOORS = {f"floor_orrin_echo_{n + 1}": (lambda variant=n: orrin_echo_floor(variant)) for n in range(3)}
MODELS.update(ECHO_FLOORS)
HEARTHBRICK = {"floor_crumbling_brick", "trap_topple_wall", "trap_push_wall_brick", *ECHO_FLOORS}
TWO_PARTS = {"trap_push_wall_brick"}   # (saved as "frame" + "block")
CHUNKED = {"floor_crumbling_brick", "floor_crumbling_flagstone", "floor_broken_flagstone", *ECHO_FLOORS}   # (saved as "chunk_0".."chunk_8", F1044)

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
			if name in CHUNKED:   # (F1044: saved in 9 chunks the game drops one by one; the preview from a spare copy)
				if name in HEARTHBRICK:
					HB.split_big_faces()
					HBW.paint()
				_chunks()
				save_parts(str(outdir / f"{name}.glb"), 512 if name in HEARTHBRICK else 256)
				import tempfile
				kit.save(str(Path(tempfile.gettempdir()) / f"_{name}_preview.glb"), str(jdir / f"{name}.png"), recenter=False, tex_size=256)
				print(f"MODEL_OK {name}")
				continue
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
