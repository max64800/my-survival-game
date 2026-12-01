# The Quiet Barrows (F906 step 3, Nov 30): the rolling boulder trap and its soft landing.
#   blender --background --factory-startup --python builds/dungeon_barrows.py -- [id ...]   (none = all)
# Output: assets/models/dungeon/<id>.glb (origin bottom-centre, front faces -Y = the game's +Z).
# Same stone family as the barrows decor (limestone, cut-in carvings, dark joints), built with the QB kit.
#  trap_roll_boulder    a big cut-stone ball (2.4 m), a carved band and runes round its middle so you see it roll
#  barrow_boulder_hole  the block high over the long passage's north end: a round-topped dark hole the ball waits in
#  barrow_groove        a 2 m floor tile with a worn trough down its middle (the clue: something heavy rolls here)
#  barrow_groove_loose  the same tile with the "wrong stone": sunk, tilted and cracked (the trigger)
#  barrow_soft_heap     an old earth heap under the exit ledge: moss, roots and rotten sacks on top (a soft landing)
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector as Vector3

sys.path.insert(0, str(Path(__file__).resolve().parent))
from night_stations import B, GAME, J, T, kit, rng  # noqa: E402
from night_materials import C, sphere, _cm  # noqa: E402
from decor_nov21_a import bar, circ, prism, rod, slim  # noqa: E402
from decor_nov21_th import GROOVE, carve, group, runes  # noqa: E402
from decor_nov21_qb import MORT, S, VOID, YF, ashlar, crest, sb, spandrel, voussoirs  # noqa: E402


def tinted(kind, v, rgb, tag):
	"""A kit texture with its colours multiplied by rgb (same as dungeon_junk.tinted)."""
	import numpy as np
	name = f"{kind}_{v}_{tag}"
	if name in bpy.data.materials:
		return bpy.data.materials[name]
	base = kit.tex_mat(kind, v)
	m = base.copy()
	m.name = name
	m["tile"] = base["tile"]
	tex = [nd for nd in m.node_tree.nodes if nd.type == "TEX_IMAGE"][0]
	img = tex.image.copy()
	img.name = name
	px = np.array(img.pixels[:], dtype=np.float32).reshape(-1, 4)
	px[:, :3] = np.clip(px[:, :3] * np.array(rgb, dtype=np.float32), 0, 1)
	img.pixels.foreach_set(px.ravel())
	img.pack()
	tex.image = img
	return m


MOSS = lambda v="a": tinted("straw", v, (0.42, 0.72, 0.26), "moss")  # noqa: E731
SOIL = lambda v=None: T("soil", v or rng.choice("abc"))  # noqa: E731


def blob(c, r, m, sub=2, jit=0.08, cut=None, seed=1, back=None):
	"""A lumpy ball (icosphere, big soft bumps, not spiky). r = (x, y, z) radii. cut = flatten below that z;
	back = flatten behind that y (a wall piece's flat back)."""
	import random
	rr = random.Random(seed)
	bumps = [(Vector3((rr.uniform(-1, 1), rr.uniform(-1, 1), rr.uniform(-1, 1))).normalized(), rr.uniform(-1, 1)) for _ in range(7)]
	bm = bmesh.new()
	bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
	verts = []
	for vt in bm.verts:
		n = vt.co.normalized()
		k = 1 + sum(a * max(0.0, n.dot(d)) ** 3 for d, a in bumps) * jit + J(jit * 0.15)
		p = (c[0] + n.x * r[0] * k, c[1] + n.y * r[1] * k, c[2] + n.z * r[2] * k)
		if cut is not None:
			p = (p[0], p[1], max(cut, p[2]))
		if back is not None:
			p = (p[0], min(back, p[1]), p[2])
		verts.append(p)
	faces = [tuple(vv.index for vv in f.verts) for f in bm.faces]
	bm.free()
	return kit._mesh_obj("blob", verts, faces, m, smooth=False)


# ================= the ball =================
BALL_R = 1.2


def trap_roll_boulder():
	R = BALL_R
	ball = blob((0, 0, R), (R, R, R), S("b"), sub=3, jit=0.05, seed=7)
	# a carved band round the middle (the roll line) and two grooves either side of it: they turn as it rolls
	cuts = []
	for dz, w in ((0.0, 0.12), (-0.22, 0.04), (0.22, 0.04)):
		bpy.ops.mesh.primitive_torus_add(major_radius=R * math.cos(math.asin(dz / R)) + 0.02, minor_radius=w / 2 + 0.03,
			major_segments=40, minor_segments=6, location=(0, 0, R + dz), rotation=(0, math.pi / 2, 0))
		t = bpy.context.object
		t.data.materials.append(GROOVE())
		cuts.append(t)
	carve(ball, cuts)
	slim(small=0.03, fine=0.005)


# ================= the hole =================
HOLE_W, HOLE_H, HOLE_D = 3.96, 3.0, 2.3
ARCH_CZ, ARCH_R, FLOOR_Z = 1.33, 1.28, 0.1


def _hole_outline(r, cz, z0, n=24):
	pts = [(r, z0)] + [(math.cos(math.pi * k / n) * r, cz + math.sin(math.pi * k / n) * r) for k in range(n + 1)] + [(-r, z0)]
	return pts


def barrow_boulder_hole():
	w, h, d = HOLE_W, HOLE_H, HOLE_D
	ro = 1.5
	# the stone body behind the face, the hole cut right through to a back cap
	body = B((w - 0.02, d, h - 0.02), (0, d / 2, h / 2), S("c"), bevel=0.02)
	carve(body, [prism(_hole_outline(ARCH_R, ARCH_CZ, FLOOR_Z), -0.4, d - 0.22, VOID())])
	# front face: cut-stone courses round the arch, spandrels, jambs, voussoirs with a carved keystone
	rows = [0.1, 0.4, 0.72, 1.04, 1.33, 1.7, 2.06, 2.42, 2.9]
	ashlar(-w / 2 + 0.03, w / 2 - 0.03, rows, holes=[(-ro, ro, 0.0, 2.9)])
	for s_ in (-1, 1):
		spandrel(0, ARCH_CZ, ro, s_ * ro, ARCH_CZ, 2.88, s_)
		sb((ro - ARCH_R - 0.02, 0.17, ARCH_CZ - FLOOR_Z - 0.02), (s_ * (ARCH_R + ro) / 2, YF + 0.05, (ARCH_CZ + FLOOR_Z) / 2), "a", bevel=0.012)
	vs = voussoirs(0, ARCH_CZ, ARCH_R, ro, 0, math.pi, 11, YF - 0.05, key=5)
	vs[5].location.y -= 0.008  # the raised keystone sits a hair forward: its back must not lie on the spandrels' (shimmer)
	carve(vs[5], crest("mountain", 0, ARCH_CZ + 1.4, 0.09, YF - 0.05, w=0.012))
	sb((w + 0.04, 0.22, 0.1), (0, YF - 0.01, 0.05), "c", bevel=0.015)  # the sill the ball sits on
	corn = sb((w + 0.06, 0.26, 0.1), (0, YF + 0.02, h - 0.05), "a", bevel=0.015)
	carve(corn, runes(-1.4, 1.4, h - 0.05, YF - 0.11, h=0.05, w=0.011, gap=0.07, depth=0.007, under=False))
	# the dark inside: a black floor just above the cut floor so the ball looks swallowed by the dark
	B((ARCH_R * 2 - 0.06, d - 0.5, 0.01), (0, (d - 0.5) / 2 + 0.1, FLOOR_Z + 0.006), VOID(), bevel=0.002)
	# back face (seen from the first ring): plain courses, turned round
	group(lambda: ashlar(-w / 2 + 0.03, w / 2 - 0.03, [0.0, 0.36, 0.72, 1.08, 1.44, 1.8, 2.16, 2.52, 2.96]), at=(0, d, 0), rot=(0, 0, 180))
	# underside: three cut slabs under the block (it hangs over the doorway like a lintel)
	for k in range(3):
		sb((w - 0.1, d / 3 - 0.03, 0.06), (0, d / 6 + k * d / 3, -0.03 + 0.031), "b", bevel=0.01)
	slim(small=0.03, fine=0.005)


# ================= the groove tiles =================
TILE_L, TILE_W, TILE_H = 2.0, 1.3, 0.05


def _tile(loose):
	L, W, H = TILE_L, TILE_W, TILE_H
	stones = []
	n = 3
	for k in range(n):
		y0 = -L / 2 + k * L / n
		for s_ in (-1, 1):  # the two side stones, the middle row is the trough
			stones.append(sb((W / 2 - 0.3 - 0.014, L / n - 0.014, H), (s_ * (W / 4 + 0.15), y0 + L / n / 2, H / 2), bevel=0.01))
		mid = sb((0.6 - 0.014, L / n - 0.014, H * 0.45), (0, y0 + L / n / 2, H * 0.225), bevel=0.012)
		if loose and k == 1:
			bpy.data.objects.remove(mid, do_unlink=True)
			ws = sb((0.5, L / n - 0.1, H * 0.35), (0, y0 + L / n / 2, 0.01 + H * 0.175), "c", bevel=0.012, rot=(2.5, -3.0, 4))
			carve(ws, [prism(bar((-0.2, -0.25), (0.05, 0.1), 0.012), 0.0, 0.2, GROOVE(), axis="z"),
				 prism(bar((0.05, 0.1), (0.18, 0.28), 0.01), 0.0, 0.2, GROOVE(), axis="z")])
		else:
			# the trough: worn smooth, two long scuff lines down it
			carve(mid, [prism(bar((-0.12, y0 + 0.04), (-0.12, y0 + L / n - 0.04), 0.03), H * 0.4, 0.2, GROOVE(), axis="z"),
				prism(bar((0.13, y0 + 0.04), (0.13, y0 + L / n - 0.04), 0.025), H * 0.4, 0.2, GROOVE(), axis="z")])
	B((W - 0.02, L - 0.02, 0.01), (0, 0, 0.008), MORT(), bevel=0.002)  # dark joints under everything
	slim(small=0.02, fine=0.004)


def barrow_groove():
	_tile(False)


def barrow_groove_loose():
	_tile(True)


# ================= the soft heap =================
def barrow_soft_heap():
	heap = blob((0, 0, 0), (1.1, 1.45, 0.62), tinted("soil", "a", (0.72, 0.62, 0.55), "dark"), sub=3, jit=0.12, cut=0.0, seed=3)
	kit.soft(heap, 1)
	# moss on its top, in soft cushions that sit into the earth
	for k in range(7):
		a = k * 0.9 + J(0.3)
		rr = 0.25 + 0.5 * (k % 3) / 2
		x, y = math.cos(a) * rr * 0.9, math.sin(a) * rr * 1.2
		z = 0.62 * math.sqrt(max(0.05, 1 - (x / 1.1) ** 2 - (y / 1.45) ** 2)) - 0.1
		o = blob((x, y, z), (0.28 + J(0.06), 0.34 + J(0.06), 0.13), MOSS("a" if k % 2 else "b"), sub=2, jit=0.15, seed=20 + k)
		kit.soft(o, 1)
	# old roots poking out of the earth and diving back in
	surf = lambda x, y: 0.62 * math.sqrt(max(0.0, 1 - (x / 1.1) ** 2 - (y / 1.45) ** 2))  # noqa: E731
	for a0, a1 in ((3.6, 4.5), (0.4, 1.3), (1.9, 2.5)):  # each root comes out of the floor, arches over, dives back
		e0 = (math.cos(a0) * 1.08, math.sin(a0) * 1.42, 0.0)
		e1 = (math.cos(a1) * 1.08, math.sin(a1) * 1.42, 0.0)
		am = (a0 + a1) / 2
		mx, my = math.cos(am) * 0.75, math.sin(am) * 1.0
		mid = (mx, my, surf(mx, my) * 0.92)
		rod(e0, mid, 0.045, T("bark", "a"), seg=7)
		rod(mid, e1, 0.035, T("bark", "a"), seg=7)
		sphere(mid, 0.046, T("bark", "a"), seg=8, rings=5)
	# two slumped rotten sacks, half sunk into the heap
	for k, (x, y, yaw) in enumerate(((0.55, -0.7, 20), (-0.6, 0.45, -35))):
		zt = 0.62 * math.sqrt(max(0.05, 1 - (x / 1.1) ** 2 - (y / 1.45) ** 2)) - 0.2
		o = blob((x, y, zt), (0.32, 0.22, 0.2), T("sack", "a"), sub=2, jit=0.2, seed=40 + k)
		o.rotation_euler = (0, 0, math.radians(yaw))
		kit.soft(o, 1)
	slim(small=0.03, fine=0.005)


# ================= "older each floor" (step 4): roots, earth, moss =================
BARK = lambda: T("bark", "a")  # noqa: E731


def root(pts, r0, r1, m=None):
	"""One root: a bent line of rods through pts, thick (r0) at the start, thin (r1) at the tip, a knuckle at each bend."""
	m = m or BARK()
	n = len(pts) - 1
	for i in range(n):
		ra = r0 + (r1 - r0) * i / n
		rb = r0 + (r1 - r0) * (i + 1) / n
		# (every other piece a little thinner: two nearly straight pieces would otherwise overlap face on face at the knuckle)
		rod(pts[i], pts[i + 1], (ra + rb) / 2 * (1.0 if i % 2 == 0 else 0.86), m, seg=7)
		if i:
			sphere(pts[i], ra * 1.04, m, seg=8, rings=5)


def barrow_wall_roots():
	"""Level 2: tree roots have pushed through a crack high in the wall and crawl down it onto the floor.
	Flat back at y 0 (against the wall), front = -y."""
	dark = tinted("soil", "a", (0.6, 0.52, 0.46), "dark")
	# the crack they come out of: a dark earth lump stuck in the wall, high up, with a smaller one beside it
	kit.soft(blob((0.0, -0.06, 2.35), (0.5, 0.18, 0.28), dark, sub=2, jit=0.16, seed=5, back=0.0), 1)
	kit.soft(blob((0.42, -0.04, 2.5), (0.2, 0.1, 0.14), dark, sub=2, jit=0.16, seed=6, back=0.0), 1)
	# three thick roots that wander down the wall (just off it), each splitting in two at the floor
	for k, (x0, x1, ph, r0) in enumerate(((-0.22, -0.75, 0.3, 0.085), (0.0, 0.1, 2.1, 0.1), (0.25, 0.8, 4.0, 0.08))):
		d = r0 + 0.015   # (its back just clear of the wall)
		pts = []
		for i in range(7):
			t = i / 6
			x = x0 + (x1 - x0) * t * t + math.sin(t * 7.0 + ph) * 0.09 * t
			pts.append((x, -d - 0.04 * (1 - t), 2.3 - 2.0 * t))
		pts[0] = (x0, -0.1, 2.3)
		root(pts, r0, r0 * 0.65)
		end = pts[-1]
		for side in (-1, 1):   # the two feet: out across the floor, getting thin
			root([end, (end[0] + side * 0.18, -d - 0.2, 0.12), (end[0] + side * 0.32, -d - 0.5 - 0.1 * k, 0.05),
				(end[0] + side * 0.5, -d - 0.75, 0.03)], r0 * 0.6, r0 * 0.2)
		# a thin side shoot off its middle, out to the wall
		mid = pts[3]
		sx = 0.2 if k != 1 else -0.2
		root([mid, (mid[0] + sx, -d * 0.7, mid[2] - 0.3), (mid[0] + sx * 1.4, -0.03, mid[2] - 0.62)], r0 * 0.4, r0 * 0.18)
	# where the roots reach the floor, a low mound of earth they dragged down
	kit.soft(blob((0.0, -0.3, -0.02), (0.85, 0.42, 0.17), tinted("soil", "b", (0.6, 0.52, 0.46), "dark"), sub=2, jit=0.2, seed=7, back=0.0), 1)
	slim(small=0.03, fine=0.005)


# the earth spill: three lumps, high at the wall and running out low across the floor
SPILL = (((0.0, -0.2, 0.0), (1.1, 0.5, 1.45)), ((0.05, -0.6, 0.0), (1.15, 0.65, 0.85)), ((-0.05, -1.0, 0.0), (1.2, 0.6, 0.36)))


def _spill_h(x, y):
	return max(r[2] * math.sqrt(max(0.0, 1 - ((x - c[0]) / r[0]) ** 2 - ((y - c[1]) / r[1]) ** 2)) for c, r in SPILL)


def barrow_earth_spill():
	"""Level 3: the wall has given way and earth has slumped into the room, with fallen blocks and a few roots.
	Flat back at y 0, front = -y."""
	m = tinted("soil", "a", (0.66, 0.56, 0.48), "spill")
	for k, (c, r) in enumerate(SPILL):
		kit.soft(blob(c, r, m, sub=3, jit=0.14, seed=11 + k, back=0.0), 1)
	stone = lambda: T("greystone", rng.choice("bc"))  # noqa: E731
	# fallen wall blocks: chunky, half sunk in the earth, two tumbled out onto the floor
	for k, (x, y, sx, sy, sz, tilt) in enumerate(((-0.55, -0.45, 0.34, 0.24, 0.2, 18), (0.5, -0.7, 0.3, 0.22, 0.18, -24),
			(0.1, -0.3, 0.28, 0.2, 0.17, 35), (-0.7, -1.3, 0.3, 0.22, 0.17, 8), (0.75, -1.2, 0.26, 0.2, 0.16, -12))):
		z = _spill_h(x, y) - sz * 0.35 if k < 3 else sz * 0.6
		o = blob((0, 0, 0), (sx, sy, sz), stone(), sub=2, jit=0.06, seed=30 + k)
		o.location = (x, y, z)
		o.rotation_euler = (math.radians(tilt * 0.4), math.radians(tilt * 0.6), math.radians(tilt * 2))
	# moss starting on its top and its slope
	for k, (x, y) in enumerate(((-0.3, -0.25), (0.35, -0.3), (-0.6, -0.8), (0.15, -0.85), (0.7, -0.45))):
		kit.soft(blob((x, y, _spill_h(x, y) - 0.07), (0.28, 0.22, 0.1), MOSS("a" if k % 2 else "b"), sub=2, jit=0.18, seed=50 + k, back=-0.02), 1)
	# roots that came down with the earth, sticking out of it and diving back in
	for x0, y0, x1, y1 in ((-0.85, -0.35, -1.0, -0.95), (0.8, -0.3, 1.05, -0.9)):
		p0 = (x0, y0, _spill_h(x0, y0) - 0.06)
		p2 = (x1, y1, max(0.02, _spill_h(x1, y1) - 0.06))
		p1 = ((x0 + x1) / 2, (y0 + y1) / 2, _spill_h((x0 + x1) / 2, (y0 + y1) / 2) + 0.12)
		root([p0, p1, p2], 0.055, 0.03)
	slim(small=0.03, fine=0.005)


def barrow_moss_bed():
	"""Level 3: old moss grown over a corner of the floor. Owner, Dec 1 (F1013): the first one, a heap of round balls
	with stick mushrooms, looked "way too vibe coded". Now: a LOW moss mat that hugs the floor with a ragged edge, an old
	fallen stone slab half sunk in it with the moss creeping up over one end, and two clumps of thick, leaning
	mushrooms (broad caps, a dark underside, pale spots) growing out of the moss."""
	import random
	rr = random.Random(1013)
	# the mat: wide flat cushions (only 5-9 cm high), overlapping into one bed, flat on the floor
	mat = ((0.0, 0.0, 0.66, 0.52, 0.24), (0.62, 0.12, 0.5, 0.4, 0.2), (-0.62, 0.08, 0.52, 0.42, 0.21),
		(0.2, -0.42, 0.5, 0.32, 0.17), (-0.32, -0.4, 0.46, 0.3, 0.15), (1.0, -0.22, 0.34, 0.26, 0.12),
		(-1.02, -0.18, 0.34, 0.27, 0.12), (0.35, 0.45, 0.42, 0.22, 0.14))
	for k, (x, y, rx, ry, rz) in enumerate(mat):  # (each the top of a sunk ball: its edge slopes down into the floor)
		kit.soft(blob((x, y, -rz * 0.62), (rx, ry, rz), MOSS("a" if k % 2 else "b"), sub=2, jit=0.3, seed=60 + k, cut=-0.03), 1)
	# ragged tongues of moss creeping out over the floor (thin, so the edge isn't a neat oval)
	for k in range(7):
		a = k * 0.9 + 0.3
		x, y = math.cos(a) * 1.05, math.sin(a) * 0.62
		kit.soft(blob((x, y, -0.06), (0.22 + 0.04 * (k % 3), 0.12, 0.085), MOSS("b" if k % 2 else "a"), sub=2, jit=0.35, seed=120 + k, cut=-0.03), 1)
	# an old fallen grave slab, tipped and half sunk, its far end under the moss
	B((0.6, 0.36, 0.16), (-0.3, 0.14, 0.1), tinted("limestone", "c", (0.62, 0.6, 0.55), "oldslab"), bevel=0.045, rot=(7, -14, 22))
	kit.soft(blob((-0.58, 0.16, 0.04), (0.26, 0.26, 0.16), MOSS("a"), sub=2, jit=0.3, seed=140, cut=-0.03), 1)  # moss over its end
	# two clumps of thick mushrooms growing out of the moss, leaning out from each other
	clumps = ((0.45, -0.05, ((0.0, 0.0, 0.36, 0.17), (0.14, 0.08, 0.25, 0.12), (-0.1, 0.11, 0.17, 0.085))),
		(-0.78, -0.3, ((0.0, 0.0, 0.27, 0.13), (0.12, -0.08, 0.16, 0.08))))
	CAP = tinted("clay", "a", (0.78, 0.5, 0.3), "mushcap")
	GILL = tinted("clay", "b", (0.5, 0.36, 0.26), "mushgill")
	STEM = tinted("straw", "a", (1.15, 1.08, 0.9), "mushstem")
	SPOT = tinted("clay", "a", (1.15, 1.08, 0.92), "mushspot")
	for ci, (cx, cy, shrooms) in enumerate(clumps):
		for k, (dx, dy, h, cr) in enumerate(shrooms):
			x0, y0 = cx + dx, cy + dy
			lx, ly = (dx * 1.6, dy * 1.6) if (dx or dy) else (0.03, -0.02)  # (leans away from the clump's middle)
			top = (x0 + lx * h * 2.2, y0 + ly * h * 2.2, h)
			sr = cr * 0.3
			kit.soft(blob(((x0 + top[0]) / 2, (y0 + top[1]) / 2, h * 0.45), (sr, sr, h * 0.55), STEM, sub=2, jit=0.12, seed=200 + 10 * ci + k), 1)
			kit.soft(blob((x0, y0, 0.03), (sr * 1.5, sr * 1.5, 0.05), STEM, sub=1, jit=0.2, seed=230 + 10 * ci + k), 1)  # a fat foot in the moss
			# the cap: a broad dome, flat-ish underneath, the dark gills a bit smaller and lower (joined into it)
			kit.soft(blob((top[0], top[1], top[2] + cr * 0.12), (cr, cr * 0.92, cr * 0.48), CAP, sub=2, jit=0.14, seed=260 + 10 * ci + k, cut=top[2] - cr * 0.05), 1)
			kit.soft(blob((top[0], top[1], top[2] - cr * 0.02), (cr * 0.86, cr * 0.8, cr * 0.09), GILL, sub=2, jit=0.1, seed=290 + 10 * ci + k), 1)
			for t in range(2 + k % 2):  # a few pale spots sunk into the cap's top
				a = rr.uniform(0, 2 * math.pi)
				d = rr.uniform(0.2, 0.55) * cr
				kit.soft(blob((top[0] + math.cos(a) * d, top[1] + math.sin(a) * d, top[2] + cr * 0.12 + cr * 0.46 * math.cos(d / cr * 1.3)),
					(cr * 0.14, cr * 0.12, cr * 0.06), SPOT, sub=1, jit=0.2, seed=320 + 10 * ci + 3 * k + t), 1)
	slim(small=0.03, fine=0.005)


MODELS = {"trap_roll_boulder": trap_roll_boulder, "barrow_boulder_hole": barrow_boulder_hole,
	"barrow_groove": barrow_groove, "barrow_groove_loose": barrow_groove_loose, "barrow_soft_heap": barrow_soft_heap,
	"barrow_wall_roots": barrow_wall_roots, "barrow_earth_spill": barrow_earth_spill, "barrow_moss_bed": barrow_moss_bed}

if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	outdir = GAME / "assets" / "models" / "dungeon"
	jdir = GAME / "journey" / "3d" / "v2_hand_built" / "dungeon"
	outdir.mkdir(parents=True, exist_ok=True)
	jdir.mkdir(parents=True, exist_ok=True)
	for name in args or list(MODELS):
		rng.seed(sum(map(ord, name)))
		kit.reset()
		_cm.clear()
		try:
			MODELS[name]()
			kit.save(str(outdir / f"{name}.glb"), str(jdir / f"{name}.png"), tex_size=256)
			print(f"MODEL_OK {name}")
		except Exception as e:
			import traceback
			traceback.print_exc()
			print(f"MODEL_FAILED {name}: {e!r}")
