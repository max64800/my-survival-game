# The Hammerfall Works' wrecked giants (F984 step 6, Dec 1: "grand but wrecked"; owner picked the broken giant anvil,
# huge and climbable, and broken giant gears). Same parts and paint as the forge traps (dungeon_forge_traps.py).
#
#   blender --background --factory-startup --python builds/dungeon_hammerfall_wreck.py -- <out_dir> [only=hw_giant_anvil,...] [grey=1]
#
# Axes like the mine set: x across, y up, z = front. Origin bottom-centre, on the floor top (y = 0).
#   hw_giant_anvil        (Great Anvil Hall, middle) a giant anvil 10 m long, split in two at its waist. The heel half
#                         stands; the horn half slid 1.2 m away and slumped (its broken end sank into the cracked
#                         floor, the horn lifts). Climbable (the dwarf jumps ~1.5 m): a rubble block (0.44 m), a fallen
#                         chunk of the anvil (1.35 m), then the heel half's face (2.5 m). Collision: DungeonBuild.BOXES
#   hw_giant_gear_leaning (Gearworks, back to a wall) a 3.8 m cog stood on its rim, leaning back on the wall, a wedge
#                         of its rim and teeth broken out, one spoke snapped, the broken wedge lying in front
#   hw_giant_gear_sunk    (Great Anvil Hall, a corner) the top of a 3.4 m cog standing up out of the broken floor,
#                         teeth snapped, a ring of brick rubble where it went in
#   hw_giant_gear_fallen  (Gearworks floor) a 3 m cog fallen flat, one side up on a rubble heap, a wedge broken out,
#                         low enough (under 0.5 m) to step onto
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import shack_v2 as S  # noqa: E402
import dungeon_rootwood as R  # noqa: E402  (save_parts, pictures; same OUT/ONLY/GREY)
import dungeon_forge_traps as F  # noqa: E402  (iron, rivet)

J, T = K.J, K.T
iron, rivet = F.iron, F.rivet

# The anvil's heights (the climb: each step at most 1.15 m up)
A_PLINTH = 0.45
A_BODY0, A_BODY1 = 1.35, 2.3
A_TOP = 2.5
A_GAP = 1.2           # the crack between the halves
A_SLUMP = 5.0         # degrees the horn half tipped (its broken end down)


def _new_since(before):
	return [o for o in bpy.data.objects if o.name not in before]


def _turn(objs, mx):
	"""Turn/move objects (Godot-space matrix about the origin) after they were made."""
	gm = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Godot -> Blender
	full = gm @ mx @ gm.inverted()
	for o in objs:
		o.matrix_world = full @ o.matrix_world


def rubble(x, z, n, spread, seed_m=0):
	"""A low heap of broken brick and stone lumps on the floor."""
	for i in range(n):
		a = 2 * math.pi * i / n + J(0.5)
		d = spread * (0.3 + 0.7 * K.rng.random())
		S.boulder((x + math.cos(a) * d, 0.04, z + math.sin(a) * d), K.rng.uniform(0.22, 0.4), K.rng.uniform(0.08, 0.16),
			K.rng.uniform(0.2, 0.36), m=T("brick", "dark") if (i + seed_m) % 3 else T("brick", "a"), floor=0.0)


def crack_face(x, sgn, y0, y1, zw, n=7):
	"""Jagged lumps of broken iron on a break at x (they stick out toward sgn), from y0 to y1, z within +-zw."""
	for i in range(n):
		y = y0 + (y1 - y0) * (i + 0.5) / n + J(0.05)
		z = J(zw * 0.8)
		s = K.rng.uniform(0.22, 0.38)
		iron((x + sgn * (s * 0.3), y, z), (s, s * K.rng.uniform(0.6, 1.0), s * K.rng.uniform(0.9, 1.4)),
			"dark" if i % 2 else "b", bevel=0.01, rx=J(25), ry=J(30), rz=J(25))


# ================================================================ the broken giant anvil
def hw_giant_anvil():
	g = A_GAP / 2
	# --- the heel half (stands): x from the heel end (-5.1) to the break (-g)
	x0, x1 = -4.5, -g
	cx, w = (x0 + x1) / 2, x1 - x0
	iron((cx, A_PLINTH / 2, 0), (w, A_PLINTH, 3.2), "dark", bevel=0.02)                   # the plinth
	for sz in (-1, 1):                                                                       # its splayed feet
		iron((x0 + 0.35, 0.19, sz * 1.55), (1.0, 0.38, 0.7), "a", bevel=0.02, ry=sz * 8)
	kit.taper(w - 0.5, 2.0, w - 0.1, 2.4, A_BODY0 + 0.02 - A_PLINTH, K.G((cx + 0.2, A_PLINTH - 0.01, 0)), T("iron", "dark"), bevel=0.02)  # the waist
	iron((cx - 0.05, (A_BODY0 + A_BODY1) / 2, 0), (w + 0.1, A_BODY1 - A_BODY0, 2.6), "a", bevel=0.025)   # the body
	face = iron((cx - 0.1, (A_BODY1 + A_TOP) / 2, 0), (w + 0.3, A_TOP - A_BODY1, 2.72), "b", bevel=0.02)  # the steel face
	face["role"] = "iron"
	iron((x0 - 0.5, A_BODY1 - 0.3, 0), (0.9, 0.62, 1.6), "dark", bevel=0.02)                 # the heel
	iron((cx - 1.0, A_TOP + 0.005, 0.3), (0.34, 0.012, 0.34), "dark", bevel=0.002)          # the hardy hole's plate
	for k in range(5):                                                                       # rivets on the plinth band
		for sz in (-1, 1):
			rivet((x0 + 0.5 + k * 0.75, A_PLINTH - 0.12, sz * 1.605), 0.035)
	crack_face(x1 + 0.02, 1, 0.1, A_TOP - 0.1, 1.2, n=9)
	# the fallen chunk (a lump of face and body broken off at the crack) and a rubble step: the way up
	iron((-1.9, A_BODY0 / 2, 2.27), (1.5, A_BODY0, 1.15), "a", bevel=0.03, ry=10)
	iron((-1.85, A_BODY0 - 0.06, 2.24), (1.42, 0.14, 1.1), "b", bevel=0.015, ry=12)          # its steel top
	iron((-0.45, 0.22, 3.05), (0.9, 0.44, 0.85), "dark", bevel=0.03, ry=25)
	rubble(-0.2, 3.6, 5, 0.6)
	# --- the horn half (slid away and slumped): built level, then tipped
	before = {o.name for o in bpy.data.objects}
	h0, h1 = g, 3.4
	hx, hw = (h0 + h1) / 2, h1 - h0
	iron((hx + 0.1, A_PLINTH / 2, 0), (hw + 0.2, A_PLINTH, 3.2), "dark", bevel=0.02)
	for sz in (-1, 1):
		iron((h1 - 0.15, 0.19, sz * 1.55), (1.0, 0.38, 0.7), "a", bevel=0.02, ry=-sz * 8)
	kit.taper(hw - 0.4, 2.0, hw, 2.4, A_BODY0 + 0.02 - A_PLINTH, K.G((hx, A_PLINTH - 0.01, 0)), T("iron", "dark"), bevel=0.02)
	iron((hx, (A_BODY0 + A_BODY1) / 2, 0), (hw, A_BODY1 - A_BODY0, 2.6), "a", bevel=0.025)
	iron((hx + 0.1, (A_BODY1 + A_TOP) / 2, 0), (hw + 0.2, A_TOP - A_BODY1, 2.72), "b", bevel=0.02)
	kit.cone(0.95, 0.1, 2.6, K.G((h1 + 0.1 + 1.3, A_TOP - 0.55, 0)), T("iron", "b"), rot=(0, 90, 0), verts=12, bevel=0.02)   # the horn
	kit.taper(1.6, 1.8, 0.4, 0.9, 1.0, K.G((h1 + 0.4, A_BODY0 - 0.1 - 1.0 + 0.05, 0)), T("iron", "dark"), bevel=0.02)          # the throat under it
	for k in range(4):
		for sz in (-1, 1):
			rivet((h0 + 0.5 + k * 0.75, A_PLINTH - 0.12, sz * 1.605), 0.035)
	crack_face(h0 - 0.02, -1, 0.1, A_TOP - 0.1, 1.2, n=9)
	# tip it round its far bottom edge: the broken end sinks ~0.3 m into the floor
	pv = Vector((h1 + 0.5, 0, 0))
	_turn(_new_since(before), Matrix.Translation(pv) @ Matrix.Rotation(math.radians(A_SLUMP), 4, "Z") @ Matrix.Translation(-pv))
	# the cracked floor round the sunk end and iron shards in the gap
	rubble(g + 0.3, 1.9, 6, 0.7, 1)
	rubble(g + 0.3, -1.9, 6, 0.7, 2)
	for i in range(5):
		iron((J(0.35), 0.06, -1.0 + i * 0.5), (0.3, 0.12, 0.22), "dark", bevel=0.01, ry=J(60), rx=J(10))


# ================================================================ broken giant gears
def big_arc(r, rim, tooth, t, a0, a1, n_teeth, broken=(), m=None):
	"""A broken arc of a big gear (one solid): rim band + teeth from angle a0 to a1 (radians), in the x-y plane,
	thickness 2t along z (Godot). Teeth in `broken` (their index from a0) are stubs; ragged ends."""
	step = 2 * math.pi / (n_teeth * 2)
	m_ = max(2, int(round((a1 - a0) / step)))
	pts, quads = [], []
	for i in range(m_ + 1):
		a = a0 + (a1 - a0) * i / m_
		tip = r + tooth * (0.35 if (i // 2) in broken else 1.0)
		for k, rr in enumerate((r - rim + (J(0.06) if i in (0, m_) else 0.0), r, tip)):
			pts.append((math.cos(a) * rr, math.sin(a) * rr))
	for i in range(m_):
		k, k2 = 3 * i, 3 * (i + 1)
		quads.append((k, k2, k2 + 1, k + 1))
		if i % 2 == 0:
			quads.append((k + 1, k2 + 1, k2 + 2, k + 2))
	used = {}
	for q in quads:
		for e in zip(q, q[1:] + q[:1]):
			key = tuple(sorted(e))
			used[key] = used.get(key, 0) + 1
	keep = sorted({v for q in quads for v in q})
	idx = {v: j for j, v in enumerate(keep)}
	verts = [(pts[v][0], pts[v][1], -t) for v in keep] + [(pts[v][0], pts[v][1], t) for v in keep]
	nk = len(keep)
	faces = [tuple(idx[v] for v in reversed(q)) for q in quads] + [tuple(idx[v] + nk for v in q) for q in quads]
	for q in quads:
		for e in zip(q, q[1:] + q[:1]):
			if used[tuple(sorted(e))] == 1:
				i0, i1 = idx[e[0]], idx[e[1]]
				faces.append((i0, i1, i1 + nk, i0 + nk))
	o = K.mesh(verts, faces, m or T("iron", "dark"))
	o["role"] = "iron"
	return S._flat(o)


def gear_wheel(r, t, n_teeth, gap=(0.0, 0.0), broken=(), spokes=6, snapped=(), hub=0.32):
	"""A big gear in the x-y plane (faces toward +-z, Godot), centre at the origin: the rim with a wedge `gap`
	(radians from, to) broken out, spokes (those in `snapped` end in a jagged stub), the hub and its axle stub.
	Returns the objects."""
	before = {o.name for o in bpy.data.objects}
	rim = 0.22
	a0, a1 = gap[1], gap[0] + 2 * math.pi if gap != (0.0, 0.0) else 2 * math.pi
	big_arc(r, rim, 0.2, t, a0, a1, n_teeth, broken, T("iron", "dark"))
	r_in = r - rim + 0.03
	for k in range(spokes):
		a = 2 * math.pi * k / spokes + 0.25
		if gap != (0.0, 0.0) and gap[0] - 0.05 < a % (2 * math.pi) < gap[1] + 0.05:
			continue
		L = (r_in - hub + 0.05) * (0.45 if k in snapped else 1.0)
		mid = hub - 0.03 + L / 2
		iron((math.cos(a) * mid, math.sin(a) * mid, 0), (L, 0.16, t * 1.5), "a" if k % 2 else "b", bevel=0.012,
			rz=math.degrees(a))
		if k in snapped:  # a jagged end on the stub, and the rest of the spoke still on the rim
			end = hub - 0.03 + L
			iron((math.cos(a) * end, math.sin(a) * end, 0), (0.16, 0.2, t * 1.6), "dark", bevel=0.01, rz=math.degrees(a) + 35)
			Lr = (r_in - hub) * 0.3
			rm = r_in - Lr / 2 + 0.02
			iron((math.cos(a) * rm, math.sin(a) * rm, 0), (Lr, 0.15, t * 1.4), "a", bevel=0.012, rz=math.degrees(a) + 6)
	kit.cylinder(hub, t * 3.2, K.G((0, 0, 0)), T("iron", "dark"), rot=(90, 0, 0), verts=14, bevel=0.015)     # the hub
	kit.cylinder(hub * 0.45, t * 3.2 + 0.24, K.G((0, 0, 0.0)), T("iron", "b"), rot=(90, 0, 0), verts=10, bevel=0.012)  # snapped axle
	for k in range(8):
		a = 2 * math.pi * k / 8 + 0.2
		for sz in (-1, 1):
			rivet((math.cos(a) * hub * 0.75, math.sin(a) * hub * 0.75, sz * (t * 1.6 + 0.012)), 0.028)
	return _new_since(before)


def hw_giant_gear_leaning():
	r, t = 1.7, 0.12
	gap = (math.radians(20), math.radians(68))
	objs = gear_wheel(r, t, 24, gap, broken=(3, 9, 10, 17), spokes=6, snapped=(4,))
	lean = 14.0
	lift = r + 0.2 - 0.03   # its lowest tooth just into the floor
	# face toward +-z (back to the wall at -z), lean its top back onto the wall
	_turn(objs, Matrix.Translation((0, lift * math.cos(math.radians(lean)), -0.55)) @ Matrix.Rotation(math.radians(-lean), 4, "X"))
	# chocks in front of its foot, and the broken wedge lying in front on the floor
	iron((0.55, 0.14, 0.05), (0.5, 0.28, 0.35), "dark", bevel=0.02, ry=15)
	iron((-0.6, 0.12, 0.0), (0.45, 0.24, 0.32), "a", bevel=0.02, ry=-20)
	before = {o.name for o in bpy.data.objects}
	big_arc(r, 0.22, 0.2, t, gap[0] + 0.03, gap[1] - 0.05, 24, broken=(1,), m=T("iron", "a"))
	w = _new_since(before)
	_turn(w, Matrix.Translation((0.6 - r * math.cos(gap[0]) * 0.9, 0.0, 0.75)) @ Matrix.Rotation(math.radians(90), 4, "X")
		@ Matrix.Rotation(math.radians(-30), 4, "Z"))
	_floor(w, 0.0)
	rubble(0.0, 0.5, 5, 0.9)


def _floor(objs, y):
	"""Drop objects so their lowest point is at y (Godot)."""
	bpy.context.view_layer.update()
	low = min((o.matrix_world @ Vector(c)).z for o in objs for c in o.bound_box)
	for o in objs:
		o.location.z += y - low


def hw_giant_gear_sunk():
	r, t = 1.5, 0.13
	before = {o.name for o in bpy.data.objects}
	big_arc(r, 0.22, 0.2, t, math.radians(-25), math.radians(205), 22, broken=(2, 3, 8, 14), m=T("iron", "dark"))
	r_in = r - 0.19
	for k, a in enumerate((50, 90, 135)):      # three spokes above the floor (one snapped)
		ar = math.radians(a)
		L = r_in - 0.3 if k != 2 else (r_in - 0.3) * 0.5
		mid = 0.27 + L / 2
		iron((math.cos(ar) * mid, math.sin(ar) * mid, 0), (L, 0.15, t * 1.5), "a" if k % 2 else "b", bevel=0.012, rz=a)
	kit.cylinder(0.3, t * 3.2, K.G((0, 0, 0)), T("iron", "dark"), rot=(90, 0, 0), verts=14, bevel=0.015)
	_turn(_new_since(before), Matrix.Translation((0, 0.4, 0)) @ Matrix.Rotation(math.radians(6), 4, "Z"))
	# the hub half under the floor; the floor broken round where it went in
	for sx in (-1, 1):
		for i in range(3):
			S.boulder((sx * (0.4 + i * 0.6) + J(0.1), 0.04, J(0.25) + (0.35 if i % 2 else -0.35)), K.rng.uniform(0.3, 0.5),
				K.rng.uniform(0.1, 0.18), K.rng.uniform(0.25, 0.4), m=T("brick", "dark" if i % 2 else "a"), floor=0.0)
	rubble(0.0, 0.0, 6, 1.6)


def hw_giant_gear_fallen():
	r, t = 1.35, 0.1
	gap = (math.radians(200), math.radians(250))
	objs = gear_wheel(r, t, 20, gap, broken=(2, 7, 13), spokes=5, snapped=(1,))
	# lie it flat (faces up), one side up on a rubble heap (tipped 6 degrees)
	_turn(objs, Matrix.Rotation(math.radians(6), 4, "Z") @ Matrix.Rotation(math.radians(90), 4, "X"))
	_floor(objs, 0.0)
	iron((r * 0.75, 0.13, 0.2), (0.55, 0.26, 0.5), "dark", bevel=0.02, ry=30)   # the lump it rests on
	rubble(r * 0.85, -0.3, 4, 0.4)


def clip_floor():
	"""Cut off everything below the floor (y = 0): the sunk ends really go into the floor, and the model's lowest
	point is the floor, so lumps and bottoms standing on it count as on the ground (model check)."""
	import bmesh
	bpy.context.view_layer.update()
	low = [o for o in bpy.data.objects if o.type == "MESH" and
		min((o.matrix_world @ Vector(c)).z for c in o.bound_box) < -0.002]
	if not low:
		return
	bpy.ops.object.select_all(action="DESELECT")
	for o in low:
		o.select_set(True)
	bpy.context.view_layer.objects.active = low[0]
	bpy.ops.object.convert(target="MESH")
	for o in low:
		o.data.transform(o.matrix_world)
		o.matrix_world = Matrix.Identity(4)
		bm = bmesh.new()
		bm.from_mesh(o.data)
		geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
		res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, 0), plane_no=(0, 0, 1), clear_inner=True)
		cut = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
		if cut:
			bmesh.ops.edgeloop_fill(bm, edges=cut)
		bm.to_mesh(o.data)
		bm.free()
		if not o.data.polygons:
			bpy.data.objects.remove(o)


BUILDS = {"hw_giant_anvil": hw_giant_anvil, "hw_giant_gear_leaning": hw_giant_gear_leaning,
	"hw_giant_gear_sunk": hw_giant_gear_sunk, "hw_giant_gear_fallen": hw_giant_gear_fallen}

if __name__ == "__main__":
	for name, fn in BUILDS.items():
		if R.ONLY and name not in R.ONLY:
			continue
		K.rng.seed(sum(map(ord, name)))
		kit.reset()
		groups = fn()
		clip_floor()
		if R.GREY:
			S.make_grey()
		else:
			S.paint3()
		parts = R.save_parts(name, groups)
		R.pictures(name, parts)
