# Forge Golem, hand-built in Blender (F1305, owner Dec 9, round 3: "do it in Blender"). Reference:
# assets/concepts/creatures/new_enemies/forge_golem_v2.png. Sizes are read off its front view: the golem is 325 px
# tall there and 3 m tall here (1 px = 9.2 mm); centre line x = 420 px, ground y = 380 px.
#
# How it is built (a new way, after the earlier hand-built rounds glued thin plates onto round shapes):
#   * every body part is a solid lump of stone (a rounded box), CUT INTO BIG STONE CHUNKS like a broken boulder
#     (each chunk = the bit of the lump nearest its own seed point). Each chunk is shrunk a little, so a thin crack
#     runs between every two chunks, and its edges are chamfered with a lighter worn rim.
#   * inside each lump sits a dark core; patches of it glow ember orange, so only some cracks glow (like the picture).
#   * rusty iron straps follow the stone's surface: one over each shoulder (with a ring on top), a band round each
#     forearm, an X across the chest meeting at a big ring, a belt, and a chain hanging from the ring. Big rivets.
#   * fists = a stone palm with four finger blocks and a thumb; heavy brow and two ember eyes; wide stone feet.
# Moving parts (turned by code like the spider): body, g_head (neck), g_arm_l / g_arm_r (shoulder, arm, fist),
# g_leg_l / g_leg_r (hip). The golem faces -Y, his left is -X. Material "eye" = the eyes (flash before an attack),
# "glow_ember" = the glowing cracks.
#
#   blender --background --factory-startup --python builds/monster_forge_golem.py -- [out.glb] [preview.png]
# Paint: tools/asset_forge/golem_stone_tex.py (run once).
import math
import random
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector, noise

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import creature_kit as ck  # noqa: E402
import kit  # noqa: E402

MODELS = ["forge_golem_v0"]  ## (spelled out for the model-rules test)
R = random.Random(1305)
S = 3.0 / 325  ## metres per concept pixel
GAP = 0.014  ## each chunk shrinks this far: the crack between two chunks is about twice this
HEIGHT = 3.0


def P(px, pz, y=0.0):
	"""A point from the concept's front view (pixels) to metres; y = depth in metres (- = front)."""
	return Vector(((px - 420) * S, y, (380 - pz) * S))


# ---------------------------------------------------------------- materials
ck.reset()
def _tex(name, tile, rough=0.88, metal=0.0):
	m = ck.skin(name, tile=tile, rough=rough, metal=metal)
	return m


STONES = [_tex("golemstone_a", 1.1), _tex("golemstone_b", 1.1), _tex("golemstone_c", 1.1)]
EDGE = _tex("golemstone_edge", 1.1)
RUSTS = [_tex("golemrust_a", 0.7, rough=0.6, metal=0.35), _tex("golemrust_b", 0.7, rough=0.6, metal=0.35)]
DARK = ck.color("crack_dark", (0.07, 0.035, 0.025), rough=1.0)
EMBER = ck.color("glow_ember", (0.95, 0.24, 0.02), rough=0.6, glow=1.3)
EYE = ck.eye_mat((1.0, 0.62, 0.12))
EYE.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = (1.0, 0.42, 0.04, 1)
EYE.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 2.2
RIVET = _tex("golemrust_b", 0.25, rough=0.5, metal=0.5)


# ---------------------------------------------------------------- the stone lumps
class Mass:
	"""A rounded box of stone: |x/rx|^n + |y/ry|^n + |z/rz|^n = 1 (n=2 an egg, higher = boxier), a little lumpy."""

	def __init__(self, c, r, n=2.6, tilt=(0, 0, 0), lump=0.06):
		self.c = Vector(c)
		self.r = Vector(r)
		self.n = n
		self.rot = (Matrix.Rotation(math.radians(tilt[2]), 3, "Z") @ Matrix.Rotation(math.radians(tilt[1]), 3, "Y")
			@ Matrix.Rotation(math.radians(tilt[0]), 3, "X"))
		self.inv = self.rot.transposed()
		self.lump = lump
		self.off = Vector((R.uniform(0, 50), R.uniform(0, 50), R.uniform(0, 50)))

	def f(self, p):
		"""Below 1 inside, above 1 outside."""
		q = self.inv @ (p - self.c)
		s = sum(abs(q[i] / self.r[i]) ** self.n for i in range(3)) ** (1 / self.n)
		u = Vector((q[0] / self.r[0], q[1] / self.r[1], q[2] / self.r[2]))
		return s / (1 + self.lump * noise.noise(u * 1.3 + self.off))

	def surf(self, d, origin=None, h=0.0):
		o = self.c if origin is None else Vector(origin)
		d = Vector(d).normalized()
		lo, hi = 0.0, max(self.r) * 3
		for _ in range(30):
			m = (lo + hi) / 2
			if self.f(o + d * m) < 1:
				lo = m
			else:
				hi = m
		return o + d * (lo + h)

	def normal(self, p):
		e = 0.005
		g = Vector([self.f(p + Vector(a)) - self.f(p - Vector(a)) for a in ((e, 0, 0), (0, e, 0), (0, 0, e))])
		return g.normalized()


class Union(Mass):
	"""Several lumps as one surface (for straps that run across two lumps)."""

	def __init__(self, *masses, c=None):
		self.ms = masses
		self.c = Vector(c) if c else masses[0].c
		self.r = Vector([max(m.r[i] for m in masses) * 2 for i in range(3)])

	def f(self, p):
		return min(m.f(p) for m in self.ms)


def _mesh(name, bm, mats):
	me = bpy.data.meshes.new(name)
	bm.to_mesh(me)
	bm.free()
	o = bpy.data.objects.new(name, me)
	bpy.context.scene.collection.objects.link(o)
	for m in mats:
		me.materials.append(m)
	for p in me.polygons:
		p.use_smooth = False
	return o


def _uv(o, tile):
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.uv.cube_project(cube_size=tile, scale_to_bounds=False)
	bpy.ops.object.mode_set(mode="OBJECT")
	du, dv = R.random(), R.random()
	for d in o.data.uv_layers.active.data:
		d.uv = (d.uv[0] + du, d.uv[1] + dv)


def _soft(o):
	"""Smooth shading: the flat cut faces read as puffy, rounded stones (like the picture), the cracks stay sharp."""
	for p in o.data.polygons:
		p.use_smooth = True


def _bevel(o, width, edge_slot=1):
	m = o.modifiers.new("bevel", "BEVEL")
	m.width = width
	m.segments = 1
	m.limit_method = "ANGLE"
	m.angle_limit = math.radians(25)
	m.material = edge_slot
	m.harden_normals = False


def hull_points(mass, count):
	"""Points spread over the lump's surface (golden-spiral directions)."""
	pts = []
	ga = math.pi * (3 - math.sqrt(5))
	for i in range(count):
		z = 1 - 2 * (i + 0.5) / count
		rr = math.sqrt(1 - z * z)
		d = Vector((math.cos(ga * i) * rr, math.sin(ga * i) * rr, z))
		pts.append(mass.surf(mass.rot @ Vector((d.x * mass.r.x, d.y * mass.r.y, d.z * mass.r.z))))
	return pts


def hull_bm(pts):
	bm = bmesh.new()
	for p in pts:
		bm.verts.new(p)
	bmesh.ops.convex_hull(bm, input=bm.verts[:])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	return bm


def rock(name, mass, chunk, core=True, seeds=None, hull=64, skip=None):
	"""Cut a lump into stone chunks about `chunk` metres across, with a dark (partly glowing) core inside.
	seeds: extra seed points (fingers, toes...). skip(p): seeds where this is True make no chunk."""
	pts = hull_points(mass, hull)
	area = 4 * math.pi * ((mass.r.x * mass.r.y + mass.r.y * mass.r.z + mass.r.x * mass.r.z) / 3)
	want = max(4, int(area / (chunk * chunk * 1.05)))
	sp = []
	tries = 0
	while len(sp) < want and tries < want * 60:
		tries += 1
		d = Vector((R.gauss(0, 1), R.gauss(0, 1), R.gauss(0, 1)))
		p = mass.surf(d)
		p = p + (mass.c - p).normalized() * chunk * 0.35
		if all((p - q).length > chunk * R.uniform(0.75, 1.05) for q in sp):
			sp.append(p)
	sp += list(seeds or [])
	inner = mass.c.copy()
	allseeds = sp + [inner]
	objs = []
	for i, s in enumerate(sp):
		if skip and skip(s):
			continue
		bm = hull_bm(pts)
		for j, t in enumerate(allseeds):
			if j == i or (t - s).length > chunk * 3.2 and t is not inner:
				continue
			no = (t - s).normalized()
			mid = (s + t) / 2
			geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
			res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=mid, plane_no=no, clear_outer=True)
			cut = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
			if cut:
				bmesh.ops.holes_fill(bm, edges=cut, sides=0)
			if not bm.faces:
				break
		if len(bm.faces) < 4:
			bm.free()
			continue
		cen = sum((v.co for v in bm.verts), Vector()) / len(bm.verts)
		size = max((v.co - cen).length for v in bm.verts)
		k = max(0.6, 1 - GAP * 1.6 / max(size, 0.05))
		tw = Matrix.Rotation(R.uniform(-0.05, 0.05), 3, Vector((R.gauss(0, 1), R.gauss(0, 1), R.gauss(0, 1))).normalized())
		out = (cen - mass.c).normalized() * R.uniform(0.0, 0.025)  # some chunks stand a little proud
		for v in bm.verts:
			v.co = cen + out + tw @ ((v.co - cen) * k * R.uniform(0.995, 1.005))
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		o = _mesh(f"{name}_{i}", bm, [R.choice(STONES), EDGE])
		_soft(o)
		_uv(o, 1.1)
		_bevel(o, min(0.045, size * 0.16))
		objs.append(o)
	if core:
		bm = hull_bm([mass.c + (p - mass.c) * 0.9 for p in pts])
		bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=1, use_grid_fill=True)
		for f in bm.faces:
			c = f.calc_center_median()
			f.material_index = 1 if noise.noise(c * 2.2 + mass.off) > 0.18 else 0
		objs.append(_mesh(f"{name}_core", bm, [DARK, EMBER]))
	return objs


def block(name, corners_c, r, rot=(0, 0, 0), mat=None, bevel=0.03, jitter=0.12):
	"""One chunky stone block (a finger, a toe, the brow): a box with its corners pushed about."""
	m = Matrix.Rotation(math.radians(rot[2]), 3, "Z") @ Matrix.Rotation(math.radians(rot[1]), 3, "Y") @ \
		Matrix.Rotation(math.radians(rot[0]), 3, "X")
	pts = []
	for sx in (-1, 1):
		for sy in (-1, 1):
			for sz in (-1, 1):
				q = Vector((sx * r[0], sy * r[1], sz * r[2]))
				q += Vector((R.uniform(-1, 1) * r[0], R.uniform(-1, 1) * r[1], R.uniform(-1, 1) * r[2])) * jitter
				pts.append(Vector(corners_c) + m @ q)
	# a few mid-points so the faces break into chisel facets
	for _ in range(6):
		q = Vector((R.uniform(-1, 1) * r[0], R.uniform(-1, 1) * r[1], R.uniform(-1, 1) * r[2])) * 0.95
		ax = R.randrange(3)
		q[ax] = math.copysign(r[ax] * 1.02, q[ax])
		pts.append(Vector(corners_c) + m @ q)
	o = _mesh(name, hull_bm(pts), [mat or R.choice(STONES), EDGE])
	_soft(o)
	_uv(o, 1.1)
	_bevel(o, bevel)
	return o


# ---------------------------------------------------------------- iron
def strap(name, path, normals, width, thick=0.05, rivets=0, mat=None, closed=False):
	"""A rusty iron strap lying along `path` (points already on the stone), `normals` = outward at each point."""
	bm = bmesh.new()
	rows = []
	n = len(path)
	for i in range(n):
		a = path[(i + 1) % n] if closed or i + 1 < n else path[i]
		b = path[i - 1] if closed or i > 0 else path[i]
		tan = (a - b).normalized()
		nor = normals[i].normalized()
		side = tan.cross(nor).normalized() * width / 2
		w = Vector((0, 0, 0))
		p = path[i] + nor * R.uniform(-0.004, 0.004)
		rows.append([bm.verts.new(p - side), bm.verts.new(p + side), bm.verts.new(p + side + nor * thick),
			bm.verts.new(p - side + nor * thick)])
	segs = range(n) if closed else range(n - 1)
	for i in segs:
		r0, r1 = rows[i], rows[(i + 1) % n]
		for k in range(4):
			bm.faces.new((r0[k], r0[(k + 1) % 4], r1[(k + 1) % 4], r1[k]))
	if not closed:
		bm.faces.new(rows[0][::-1])
		bm.faces.new(rows[-1])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	o = _mesh(name, bm, [mat or R.choice(RUSTS)])
	_uv(o, 0.7)
	for p in o.data.polygons:
		p.use_smooth = False
	objs = [o]
	if rivets:
		step = max(1, (n - 1) // rivets)
		for i in range(step // 2, n, step):
			nor = normals[i].normalized()
			a = path[min(i + 1, n - 1)] - path[max(i - 1, 0)]
			side = a.normalized().cross(nor).normalized()
			for s in ((-1, 1) if width > 0.3 else (0,)):
				objs.append(rivet(path[i] + nor * thick + side * s * width * 0.3, nor, max(0.034, width * 0.13)))
	return objs


def rivet(p, nor, r):
	bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=4, radius=r, location=p)
	o = bpy.context.object
	o.scale = (1, 1, 0.6)
	o.rotation_euler = nor.to_track_quat("Z", "Y").to_euler()
	o.data.materials.append(RIVET)
	for f in o.data.polygons:
		f.use_smooth = False
	return o


def iron_ring(p, major, minor, rot):
	o = kit.ring(major, minor, p, R.choice(RUSTS), rot=rot, seg=14)
	return o


def chain(points, link=0.07):
	"""Links along a curve, every other one turned a quarter."""
	pts = []
	for i in range(len(points) - 1):
		a, b = points[i], points[i + 1]
		k = max(1, int((b - a).length / (link * 1.5)))
		pts += [a.lerp(b, j / k) for j in range(k)]
	pts.append(points[-1])
	objs = []
	for i in range(len(pts) - 1):
		a, b = pts[i], pts[i + 1]
		d = (b - a).normalized()
		q = d.to_track_quat("X", "Z")
		bpy.ops.mesh.primitive_torus_add(major_radius=link * 0.62, minor_radius=link * 0.17, major_segments=10,
			minor_segments=5, location=(a + b) / 2)
		o = bpy.context.object
		o.scale = (1.25, 0.8, 1)
		o.rotation_mode = "QUATERNION"
		o.rotation_quaternion = q @ Matrix.Rotation(math.pi / 2 * (i % 2), 4, "X").to_quaternion()
		o.data.materials.append(R.choice(RUSTS))
		objs.append(o)
	return objs


def arc_on(mass, origin, axis_a, axis_b, a0, a1, steps, lift, width=0.3):
	"""Points round `origin` in the plane of axis_a/axis_b, from angle a0 to a1 (degrees), standing on the highest
	stone under the strap's whole width, facing straight out (so the strap is a clean ring, never a flared fin)."""
	path, nors = [], []
	ax = axis_a.cross(axis_b).normalized()
	origin = Vector(origin)
	for i in range(steps + 1):
		t = math.radians(a0 + (a1 - a0) * i / steps)
		d = (axis_a * math.cos(t) + axis_b * math.sin(t)).normalized()
		rad = max((mass.surf(d, origin=origin + ax * o) - origin - ax * o).length for o in (-width / 2, 0, width / 2))
		path.append(origin + d * (rad + lift))
		nors.append(d)
	return path, nors


def line_on(mass, pts_front, steps, lift):
	"""Points on the stone under a front-view line (a list of points), seen from the lump's centre."""
	path, nors = [], []
	for k in range(len(pts_front) - 1):
		for i in range(steps):
			q = pts_front[k].lerp(pts_front[k + 1], i / steps)
			p = mass.surf(Vector((0, -1, 0)), origin=Vector((q.x, mass.c.y, q.z)))
			nor = mass.normal(p)
			path.append(p + nor * lift)
			nors.append(nor)
	q = pts_front[-1]
	p = mass.surf(Vector((0, -1, 0)), origin=Vector((q.x, mass.c.y, q.z)))
	nor = mass.normal(p)
	path.append(p + nor * lift)
	nors.append(nor)
	return path, nors


LIFT = 0.045  # straps lie this far out (over the proud chunks)

# ---------------------------------------------------------------- the golem
out, preview = kit.args()

# --- body: chest, belly, the X straps, ring, chain, belt
CHEST = Mass(P(420, 185, 0.0), (0.86, 0.66, 0.86), n=2.5)
BELLY = Mass(P(420, 268, -0.04), (0.66, 0.56, 0.42), n=2.4)
BACK = Mass(P(420, 150, 0.22), (0.7, 0.42, 0.55), n=2.4)  # the hunched upper back behind the head
TORSO = Union(CHEST, BELLY, BACK, c=P(420, 210, 0.0))
with ck.part("body", (0, 0, 0)):
	rock("chest", CHEST, 0.44)
	rock("belly", BELLY, 0.36)
	rock("back", BACK, 0.42, skip=lambda p: p.y < -0.1)
	ring_c = P(420, 212, 0) + Vector((0, 0, 0))
	ring_c = TORSO.surf(Vector((0, -1, 0)), origin=P(420, 212, 0.0), h=LIFT + 0.03)
	for side in (-1, 1):
		top_f = P(420 + side * 82, 110, 0)  # from the shoulder front ...
		bot = P(420 - side * 120, 262, 0)    # ... over the ring to the opposite hip
		path, nors = line_on(TORSO, [top_f, P(420, 212, 0), bot], 6, LIFT)
		strap(f"xstrap{side}", path, [n for n in nors], 0.2, rivets=5)
		# over the shoulder to the back
		path, nors = arc_on(TORSO, P(420 + side * 82, 150, 0.0), Vector((0, -1, 0)), Vector((0, 0, 1)), 20, 160, 8, LIFT, 0.2)
		strap(f"backstrap{side}", path, nors, 0.2, rivets=3)
	iron_ring(ring_c, 0.12, 0.032, (90, 0, 0))
	# belt round the waist
	path, nors = arc_on(TORSO, P(420, 248, 0.0), Vector((1, 0, 0)), Vector((0, -1, 0)), 0, 360, 36, LIFT, 0.17)
	strap("belt", path[:-1], nors[:-1], 0.17, rivets=10, closed=True)
	# the chain: from the ring, sagging down to the belt at his left hip
	a = ring_c + Vector((0, -0.07, -0.13))
	end = TORSO.surf(Vector((-0.75, -1, -0.2)), origin=P(420, 250, 0.0), h=LIFT + 0.05)
	mid1 = a.lerp(end, 0.35) + Vector((0, -0.08, -0.42))
	mid2 = a.lerp(end, 0.7) + Vector((0, -0.06, -0.3))
	chain([a, mid1, mid2, end], link=0.1)

# --- head: sunk between the shoulders, heavy brow, ember eyes
HEAD = Mass(P(422, 112, -0.3), (0.3, 0.3, 0.33), n=2.6)
with ck.part("g_head", P(420, 145, -0.12)):
	rock("head", HEAD, 0.24, hull=70)
	hc = HEAD.c
	block("brow", hc + Vector((0, -0.24, 0.06)), (0.26, 0.09, 0.07), rot=(10, 0, 0))
	for s in (-1, 1):
		e = block(f"eye{s}", hc + Vector((s * 0.11, -0.3, -0.03)), (0.075, 0.035, 0.04), rot=(0, s * 8, 0), mat=EYE,
			bevel=0.01, jitter=0.05)
	block("jaw", hc + Vector((0, -0.18, -0.2)), (0.2, 0.12, 0.1), rot=(-8, 0, 0))
	block("nose", hc + Vector((0, -0.31, -0.07)), (0.05, 0.04, 0.06), bevel=0.012)
	# neck stone down into the shoulders
	rock("neck", Mass(P(420, 150, -0.08), (0.26, 0.24, 0.16), n=2.2), 0.24, hull=50)

# --- arms: shoulder boulder with its strap and ring, upper arm, the big forearm with a band, the fist
for side, name in ((-1, "g_arm_l"), (1, "g_arm_r")):
	def X(px, side=side):  # the concept's image-left arm is his left (-X); mirror it for the right
		return px if side == -1 else 840 - px
	sh_c = P(X(285), 132, 0.0)
	with ck.part(name, P(X(300), 150, 0.0)):
		SH = Mass(sh_c, (0.56, 0.58, 0.58), n=2.3, tilt=(0, side * -10, 0))
		rock(f"shoulder{side}", SH, 0.38)
		# the pauldron strap: a wide iron plate over the shoulder, front to back, on its inner half
		o = Vector((P(X(328), 0).x, sh_c.y, sh_c.z))
		path, nors = arc_on(SH, o, Vector((0, -1, 0)), Vector((0, 0, 1)), -35, 215, 18, LIFT, 0.4)
		strap(f"pauldron{side}", path, nors, 0.4, thick=0.07, rivets=6)
		top = SH.surf(Vector((0, 0, 1)), origin=o, h=LIFT + 0.07)
		iron_ring(top + Vector((0, 0, 0.09)), 0.1, 0.026, (90, 0, 0))
		UP = Mass(P(X(270), 205, 0.04), (0.36, 0.38, 0.3), n=2.3)
		rock(f"upper{side}", UP, 0.3)
		FORE = Mass(P(X(262), 232, -0.02), (0.6, 0.56, 0.52), n=3.0)
		rock(f"fore{side}", FORE, 0.4)
		path, nors = arc_on(FORE, P(X(262), 268, -0.02), Vector((1, 0, 0)), Vector((0, -1, 0)), 0, 360, 30, 0.02, 0.3)
		strap(f"band{side}", path[:-1], nors[:-1], 0.3, thick=0.07, rivets=8, closed=True)
		# the fist: a palm with four finger blocks across the front and a thumb on the inside
		FIST = Mass(P(X(274), 320, -0.06), (0.46, 0.46, 0.4), n=3.0)
		rock(f"fist{side}", FIST, 0.36)
		fc = FIST.c
		for k in range(4):
			fx = fc.x + (k - 1.5) * 0.22 * (-side)
			block(f"finger{side}{k}", Vector((fx, fc.y - 0.42, fc.z - 0.08 + abs(k - 1.5) * 0.03)),
				(0.105, 0.13, 0.21), rot=(R.uniform(-6, 6), R.uniform(-5, 5), 0), bevel=0.028)
		block(f"thumb{side}", Vector((fc.x + side * 0.34, fc.y - 0.3, fc.z + 0.16)), (0.11, 0.12, 0.19),
			rot=(0, side * 50, 0), bevel=0.028)

# --- legs: short thick stone pillars on wide feet
for side, name in ((-1, "g_leg_l"), (1, "g_leg_r")):
	lx = 420 + side * 52
	with ck.part(name, P(lx, 285, 0.0)):
		TH = Mass(P(lx, 318, 0.0), (0.32, 0.34, 0.33), n=2.6)
		rock(f"thigh{side}", TH, 0.32)
		FOOT = Mass(P(lx + side * 6, 362, -0.08), (0.36, 0.46, 0.15), n=3.2)
		rock(f"foot{side}", FOOT, 0.3, hull=70)
		for k in range(3):
			block(f"toe{side}{k}", FOOT.c + Vector(((k - 1) * 0.21, -0.45, -0.03)), (0.1, 0.1, 0.09),
				rot=(0, 0, R.uniform(-8, 8)), bevel=0.022)

ck._parts["body"] = Vector((0, 0, 0))
ck.save(out, None)


# ---------------------------------------------------------------- pictures like the concept sheet
def views(path):
	scene = bpy.context.scene
	scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in
		bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
	scene.render.resolution_x = 900
	scene.render.resolution_y = 700
	scene.view_settings.view_transform = "Standard"
	w = bpy.data.worlds.new("w")
	w.use_nodes = True
	w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.55, 0.55, 1)
	w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
	scene.world = w
	key = bpy.data.objects.new("key", bpy.data.lights.new("key", "SUN"))
	key.data.energy = 3.2
	scene.collection.objects.link(key)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = 5.2
	scene.collection.objects.link(cam)
	scene.camera = cam
	t = Vector((0, 0, HEIGHT * 0.5))
	stem = path[:-4] if path.endswith(".png") else path
	for k, off in {"front": Vector((0, -10, 0)), "side": Vector((10, 0, 0)), "back": Vector((0, 10, 0)),
			"three": Vector((6, -8, 3))}.items():
		cam.location = t + off
		cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
		key.rotation_euler = cam.rotation_euler.copy()
		key.rotation_euler.x -= math.radians(30)
		key.rotation_euler.z -= math.radians(35)
		scene.render.filepath = f"{stem}_{k}.png"
		bpy.ops.render.render(write_still=True)


if preview:
	views(preview)
