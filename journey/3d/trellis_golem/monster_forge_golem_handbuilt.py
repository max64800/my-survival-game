# RETIRED (Dec 9): the hand-built Forge Golem rounds. The game model is now made by
# tools/asset_forge/builds/monster_forge_golem_trellis.py. Kept here only as a record (does not run from here).
# Forge Golem, a heavy enemy for the last dungeons (F1305, owner Dec 8). Hand-built by script (MODEL-RULES rule 1)
# after the ChatGPT sheet assets/concepts/creatures/new_enemies/forge_golem_v2.png. Sizes are measured off the
# sheet's front view (golem 2.7 m tall = 325 px, so 1 px = 8.3 mm).
#
# Owner scores: try 1 (stacked boxes) 2/10; try 5 (small lumpy rocks) 4/10 "more details, as identical as possible".
# How it is built now, like the picture:
#   * every body part is a rounded box of stone (a "superellipsoid" Mass), tiled with BIG FLAT stone plates
#     (30-45 cm, Voronoi cells: each plate is the patch of surface nearer its own centre than any other's), each a
#     thick slab with a chiselled (bevelled) top edge, tilted a little so it catches light differently;
#   * thin cracks between the plates show the dark inside, which glows ember orange along winding veins;
#   * wide rusty iron bands with big rivets, a ring on each shoulder strap, an X of straps with a ring and a chain;
#   * fists with four finger blocks and a thumb, toes, a heavy brow, ember eyes;
#   * our own warm reddish stone texture (golemrock, made by golem_rock_tex.py from brownrock).
#
# Moving parts (each turns at its own hinge, moved by code like the spider and bat):
#   body, g_head (neck), g_arm_l / g_arm_r (shoulder: pauldron, arm, fist), g_leg_l / g_leg_r (hip).
# ("g_" so monster_model.gd's insect walk leaves the legs alone.)
# Material "eye" = the ember eyes (they flash before an attack), "glow_ember" = the glowing cracks.
#
#   blender --background --factory-startup --python builds/monster_forge_golem.py -- [out.glb] [preview.png]
import math
import random
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector, noise
from mathutils.kdtree import KDTree

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import creature_kit as ck  # noqa: E402
import kit  # noqa: E402

MODELS = ["forge_golem_v0"]  ## (spelled out for the model-rules test)
R = random.Random(1305)
CRACK = 0.011  ## each plate stops this far short of the half-way line: the crack between two plates is twice this
LIFT = 0.035  ## plates stand this far out of the mass surface
VEIN = 0.24  ## how wide the glowing vein network is (bigger = more of the cracks glow)
KIT_TEX = Path(__file__).resolve().parents[3] / "assets" / "textures" / "kit"


class Mass:
	"""A rounded box of stone: |x/rx|^n + |y/ry|^n + |z/rz|^n = 1 (n=2 a ball, higher = boxier), a little lumpy."""

	def __init__(self, c, r, n=3.0, tilt=(0, 0, 0), lump=0.05):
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
		return s / (1 + self.lump * noise.noise(u * 1.4 + self.off))

	def surf(self, d, origin=None, h=0.0):
		"""The surface point along a ray from the centre (or `origin`) in direction d (world space)."""
		o = self.c if origin is None else origin
		d = d.normalized()
		lo, hi = 0.0, max(self.r) * 2.5
		for _ in range(28):
			m = (lo + hi) / 2
			if self.f(o + d * m) < 1:
				lo = m
			else:
				hi = m
		return o + d * (lo + h)

	def normal(self, p):
		e = 0.004
		g = Vector([self.f(p + Vector(a)) - self.f(p - Vector(a)) for a in ((e, 0, 0), (0, e, 0), (0, 0, e))])
		return g.normalized()


class Union:
	"""Several masses melted into one lump (the golem's body, or one arm): straps and stones lie on its OUTSIDE."""

	def __init__(self, ms, c=None):
		self.ms = list(ms)
		self.c = Vector(c) if c is not None else self.ms[0].c
		self.off = self.ms[0].off

	def f(self, p):
		return min(m.f(p) for m in self.ms)

	def surf(self, d, origin=None, h=0.0):
		"""The OUTERMOST surface point along the ray (walks in from far away, so dips between masses don't fool it)."""
		o = self.c if origin is None else origin
		d = d.normalized()
		t = 3.5
		while t > 0 and self.f(o + d * t) >= 1:
			t -= 0.02
		lo, hi = max(t, 0.0), t + 0.02
		for _ in range(16):
			m = (lo + hi) / 2
			if self.f(o + d * m) < 1:
				lo = m
			else:
				hi = m
		return o + d * (lo + h)

	def normal(self, p):
		return Mass.normal(self, p)


def _project(U, p, steps=4):
	"""Slide point p onto the surface of lump U (a few Newton steps along the slope)."""
	for _ in range(steps):
		e = 0.004
		g = Vector([U.f(p + Vector(a)) - U.f(p - Vector(a)) for a in ((e, 0, 0), (0, e, 0), (0, 0, e))]) / (2 * e)
		if g.length_squared < 1e-9:
			break
		p = p - g * (U.f(p) - 1) / g.length_squared
	return p


# The pillow's cross-section: (how far from the middle to the outline, how high as a share of the dome).
HOT = 0.24  ## share of the cracks that glow with lava (whole cracks, end to end)
SKIN_STEP = 0.05  ## how fine the stone skin is (smaller = smoother pillows and thinner cracks, more triangles)
PILLOW = ((0.4, 0.97), (0.65, 0.88), (0.82, 0.68), (0.93, 0.38), (1.0, 0.0))

_MATS = {}


def tex(name, rough=0.92, metal=0.0):
	"""A material with one of our own texture sheets from assets/textures/kit (golemrock_*, golemrust_*)."""
	if name not in _MATS:
		m = bpy.data.materials.new(name)
		m.use_nodes = True
		b = m.node_tree.nodes["Principled BSDF"]
		b.inputs["Roughness"].default_value = rough
		b.inputs["Metallic"].default_value = metal
		t = m.node_tree.nodes.new("ShaderNodeTexImage")
		t.image = bpy.data.images.load(str(KIT_TEX / f"{name}.png"), check_existing=True)
		m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
		_MATS[name] = m
	return _MATS[name]


def rock_mats():
	"""Three warm stone sheets (golemrock a/b/c) plus the dark crack and the ember glow."""
	if "plates" not in _MATS:
		plates = [tex(f"golemrock_{v}") for v in ("a", "b", "c")]
		_MATS["plates"] = plates
		_MATS["crack"] = ck.color("crack_dark", (0.12, 0.07, 0.045), rough=0.95)
		_MATS["ember"] = ck.color("glow_ember", (0.9, 0.16, 0.01), rough=0.5, glow=0.32)
	return _MATS["plates"], _MATS["crack"], _MATS["ember"]


def _surface_mesh(m, step):
	"""The mass's surface as a bmesh grid (a subdivided cube pressed onto it), faces about `step` across."""
	cuts = max(4, int(max(m.r) * 2 / step))
	bm = bmesh.new()
	bmesh.ops.create_cube(bm, size=2.0)
	bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
	for v in bm.verts:
		v.co = m.surf(m.rot @ Vector(v.co))
	return bm


def _clip(poly, A, B, C):
	"""Keep the part of 2D polygon `poly` where A*x + B*y <= C (Sutherland-Hodgman)."""
	out = []
	for i, p in enumerate(poly):
		q = poly[(i + 1) % len(poly)]
		fp, fq = A * p[0] + B * p[1] - C, A * q[0] + B * q[1] - C
		if fp <= 0:
			out.append(p)
		if (fp <= 0) != (fq <= 0):
			t = fp / (fp - fq)
			out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
	return out


def stones(m, plate=None, hide=(), depth=0.13):
	"""Cover mass m (or a list of (mass, stone size) melted into one lump) with chiselled stones: each one walks out
	over the curved body from its middle until it meets its neighbour's half-way line, so they fit like a puzzle with a
	thin straight crack between. Flat top with a few chisel cuts, crisp steep side. Under them a dark core, glowing
	lava along some whole cracks. Stones whose middle is inside a `hide` mass are left out (buried in a bigger part)."""
	plates, crack, ember = rock_mats()
	group = m if isinstance(m, list) else [(m, plate)]
	U = Union([g[0] for g in group])
	seeds, sizes = [], []
	for mass, pl in group:
		base = _surface_mesh(mass, pl * 0.3)
		pts = [f.calc_center_median() for f in base.faces]
		base.free()
		R.shuffle(pts)
		for c in pts:
			if any(o is not mass and o.f(c) < 1.0 for o in U.ms) or any(h.f(c) < 0.97 for h in hide):
				continue  # buried inside another mass of the lump (or a bigger part): no stone here
			if all((c - s).length > min(pl, sp) * 0.8 for s, sp in zip(seeds, sizes)):
				seeds.append(c)
				sizes.append(pl)
	kd = KDTree(len(seeds))
	for i, c in enumerate(seeds):
		kd.insert(c, i)
	kd.balance()
	hot = {}

	def is_hot(i, j):  # whole cracks glow, end to end, so the lava runs in long lines
		key = (min(i, j), max(i, j))
		if key not in hot:
			hot[key] = R.random() < HOT
		return hot[key]

	def edge_of(p, i):
		"""How far p is inside stone i's half of the way to its nearest neighbour, and which neighbour."""
		si = seeds[i]
		best, bj = 9.0, i
		for sj, j, _d in kd.find_n(p, 7):
			if j == i:
				continue
			e = ((p - sj).length_squared - (p - si).length_squared) / (2 * (sj - si).length)
			if e < best:
				best, bj = e, j
		return best, bj

	verts, faces, fmat = [], [], []
	RAYS = 18
	for i, s in enumerate(seeds):
		size = sizes[i]
		n = U.normal(s)
		t1 = n.cross(Vector((0, 0, 1)) if abs(n.z) < 0.9 else Vector((1, 0, 0))).normalized()
		t2 = n.cross(t1)
		# Walk out over the surface along each ray until the crack line (or the stone's biggest size).
		paths = []
		for q in range(RAYS):
			a = 2 * math.pi * q / RAYS
			d = t1 * math.cos(a) + t2 * math.sin(a)
			path, p, walked = [s], s, 0.0
			step = size * 0.07
			while walked < size * 1.05:
				p2 = _project(U, p + d * step, 2)
				e, _j = edge_of(p2, i)
				if e < CRACK:
					lo, hi = p, p2  # find the crack line between the last two steps
					for _ in range(6):
						mid = _project(U, (lo + hi) / 2, 1)
						if edge_of(mid, i)[0] < CRACK:
							hi = mid
						else:
							lo = mid
					path.append(lo)
					break
				d = (p2 - p).normalized()
				nn = U.normal(p2)
				d = (d - nn * d.dot(nn)).normalized()
				walked += (p2 - p).length
				p = p2
				path.append(p)
			paths.append(path)
		if any(len(pth) < 2 for pth in paths):
			continue

		def along(pth, t):
			"""The point a share t of the way along a walked path."""
			lens = [0.0]
			for k in range(1, len(pth)):
				lens.append(lens[-1] + (pth[k] - pth[k - 1]).length)
			goal = t * lens[-1]
			for k in range(1, len(pth)):
				if lens[k] >= goal:
					f = (goal - lens[k - 1]) / max(lens[k] - lens[k - 1], 1e-9)
					return pth[k - 1].lerp(pth[k], f), lens[-1]
			return pth[-1], lens[-1]

		dome = LIFT + size * R.uniform(0.05, 0.08)
		tilt = Vector((R.uniform(-1, 1), R.uniform(-1, 1), R.uniform(-1, 1))) * 0.12
		a0 = R.uniform(0, 2 * math.pi)
		kc = R.choice((3, 4, 4, 5))
		cuts = [(t1 * math.cos(a0 + q * 2 * math.pi / kc + R.uniform(-0.3, 0.3))
			+ t2 * math.sin(a0 + q * 2 * math.pi / kc + R.uniform(-0.3, 0.3)),
			size * R.uniform(0.1, 0.25), R.uniform(0.3, 0.6)) for q in range(kc)]

		def top(p):
			dd = p - s
			chisel = max(sl * (dd.dot(a) - r) for a, r, sl in cuts)
			return max(LIFT * 0.5, dome + dd.dot(tilt) - max(0.0, chisel))

		k0 = len(verts)
		verts.append(s + n * top(s))
		RINGS = ((0.3, 1), (0.55, 1), (0.75, 1), (0.88, 1), (0.95, 0.75), (1.0, 0.25))
		for t, hf in RINGS:
			for pth in paths:
				p, L_ = along(pth, t)
				# The steep side: the last few centimetres of each stone, whatever its size.
				if hf < 1:
					p, _ = along(pth, 1 - (1 - t) * min(1.0, 0.12 / max(L_, 0.05)) * 4)
				nn = U.normal(p)
				verts.append(p + nn * (top(p) * hf if hf == 1 else top(p) * hf + LIFT * 0.1 * (1 - hf)))
		for pth in paths:  # the bottom, tucked under and buried
			p, _ = along(pth, 0.85)
			verts.append(p - U.normal(p) * depth)
		mat = R.randrange(3)
		for q in range(RAYS):
			faces.append((k0, k0 + 1 + q, k0 + 1 + (q + 1) % RAYS))
			fmat.append(mat)
		for ring in range(len(RINGS)):
			b0 = k0 + 1 + ring * RAYS
			for q in range(RAYS):
				r_ = (q + 1) % RAYS
				faces.append((b0 + q, b0 + RAYS + q, b0 + RAYS + r_, b0 + r_))
				fmat.append(mat)
	o = kit._mesh_obj("plates", verts, faces, plates[0], smooth=True)
	for mt in plates[1:]:
		o.data.materials.append(mt)
	for p, mi in zip(o.data.polygons, fmat):
		p.material_index = mi
	ck._fix_normals(o)
	kit._uv_box(o, 1.8)  # big texture: its painted cobbles about as big as the stones, so they don't double the cracks
	o.data.set_sharp_from_angle(angle=math.radians(30))  # chisel edges stay crisp
	# The core under the stones: dark, glowing lava only under the "hot" cracks.
	for mass, _pl in group:
		core = _surface_mesh(mass, 0.06)
		for v in core.verts:
			v.co = v.co - mass.normal(v.co) * 0.015
		for f in core.faces:
			c = f.calc_center_median()
			near = kd.find(c)
			e, j = edge_of(c, near[1])
			f.material_index = 1 if e < 0.07 and is_hot(near[1], j) else 0
		me = bpy.data.meshes.new("core")
		core.to_mesh(me)
		core.free()
		co = bpy.data.objects.new("core", me)
		bpy.context.scene.collection.objects.link(co)
		co.data.materials.append(crack)
		co.data.materials.append(ember)
	return o


def plate(m, axis, out, th0, th1, ph0, ph1, off, thick=0.08, fl_bot=0.0, fl_top=0.0, bev=0.045, nt=8, nph=14):
	"""One thick stone ARMOUR plate lying over mass m (a shoulder lame, a gauntlet plate): the patch of the mass's
	surface between polar angles th0..th1 (degrees from `axis`) and turn angles ph0..ph1 (0 = towards `out`), lifted
	`off` off the stone (more at the bottom edge with fl_bot, at the top edge with fl_top), `thick` thick, with a
	chiselled bevel all round its edge. A full turn (ph1 - ph0 = 360) wraps round; th0 = 0 makes a cap."""
	A = Vector(axis).normalized()
	o_ = Vector(out)
	e1 = (o_ - A * A.dot(o_)).normalized()
	e2 = A.cross(e1)
	full = ph1 - ph0 >= 359.9
	cap = th0 <= 0.01
	rr = sum(m.r) / 3
	tm = math.radians((th0 + th1) / 2)
	bt, bp = bev / rr, bev / (rr * max(math.sin(tm), 0.25))
	ncol = nph if full else nph + 1

	def grid(h_add, inset):
		rows = []
		a0 = math.radians(th0) + (bt if inset and not cap else 0)
		a1 = math.radians(th1) - (bt if inset else 0)
		b0 = math.radians(ph0) + (bp if inset and not full else 0)
		b1 = math.radians(ph1) - (bp if inset and not full else 0)
		for i in range(nt + 1):
			t = i / nt
			th = a0 + (a1 - a0) * t
			row = []
			for j in range(ncol):
				ph = b0 + (b1 - b0) * j / nph
				d = A * math.cos(th) + (e1 * math.cos(ph) + e2 * math.sin(ph)) * math.sin(th)
				h = off + fl_bot * t + fl_top * (1 - t) + h_add
				if h_add > 0:
					h += 0.018 * noise.noise(d * 2.5 + m.off)
				row.append(tuple(m.surf(d, m.c, h)))
			rows.append(row)
		return rows

	O, I = grid(thick, True), grid(0.0, False)
	n_row = ncol
	verts = [p for r in O for p in r] + [p for r in I for p in r]
	oi = lambda i, j: i * n_row + j % n_row
	ii = lambda i, j: (nt + 1) * n_row + i * n_row + j % n_row
	faces = []
	jmax = ncol if full else ncol - 1
	for i in range(nt):
		for j in range(jmax):
			faces.append((oi(i, j), oi(i + 1, j), oi(i + 1, j + 1), oi(i, j + 1)))
			faces.append((ii(i, j), ii(i, j + 1), ii(i + 1, j + 1), ii(i + 1, j)))
	edges_ = [(nt, j, nt, j + 1) for j in range(jmax)]  # bottom edge
	if not cap:
		edges_ += [(0, j, 0, j + 1) for j in range(jmax)]
	if not full:
		edges_ += [(i, 0, i + 1, 0) for i in range(nt)] + [(i, ncol - 1, i + 1, ncol - 1) for i in range(nt)]
	for (a, b, c, d) in edges_:
		faces.append((oi(a, b), oi(c, d), ii(c, d), ii(a, b)))
	o = kit._mesh_obj("armour_plate", verts, faces, R.choice(rock_mats()[0]), smooth=True)
	bm = bmesh.new()
	bm.from_mesh(o.data)
	bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.003)
	bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=0.001)
	bm.to_mesh(o.data)
	bm.free()
	ck._fix_normals(o)
	kit._uv_box(o, 1.4)
	o.data.set_sharp_from_angle(angle=math.radians(32))
	return o


def plates_row(m, axis, out, th0, th1, ph0, ph1, n, off, gap=0.035, **kw):
	"""A row of n armour plates side by side round the mass, a thin crack between each (the lava shows through)."""
	rr = sum(m.r) / 3 * max(math.sin(math.radians((th0 + th1) / 2)), 0.25)
	g = math.degrees(gap / rr) / 2
	full = ph1 - ph0 >= 359.9
	w = (ph1 - ph0) / n
	for k in range(n):
		a, b = ph0 + w * k, ph0 + w * (k + 1)
		a += g if (k > 0 or full) else 0
		b -= g if (k < n - 1 or full) else 0
		j = R.uniform(-0.25, 0.25) * w if 0 < k < n else 0
		plate(m, axis, out, th0 + R.uniform(-2, 2), th1 + R.uniform(-2, 2), a, b, off, **kw)


def lava_core(m):
	"""Glowing lava skin just under the stone of mass m, seen through the cracks between armour plates."""
	core = _surface_mesh(m, 0.08)
	for v in core.verts:
		v.co = v.co - m.normal(v.co) * 0.01
	me = bpy.data.meshes.new("core")
	core.to_mesh(me)
	core.free()
	co = bpy.data.objects.new("core", me)
	bpy.context.scene.collection.objects.link(co)
	co.data.materials.append(rock_mats()[2])
	return co


def block(c, size, rot=(0, 0, 0), chamfer=0.25, mat=None):
	"""One chiselled stone block (finger, toe, brow, knuckle): a box with its corners cut off, a bit uneven."""
	plates = rock_mats()[0]
	rm = (Matrix.Rotation(math.radians(rot[2]), 3, "Z") @ Matrix.Rotation(math.radians(rot[1]), 3, "Y")
		@ Matrix.Rotation(math.radians(rot[0]), 3, "X"))
	bm = bmesh.new()
	hx, hy, hz = (s / 2 for s in size)
	for sx in (-1, 1):
		for sy in (-1, 1):
			for sz in (-1, 1):
				for ax in range(3):  # each corner becomes 3 points: the corner cut off
					p = [sx * hx, sy * hy, sz * hz]
					p[ax] *= 1 - chamfer * R.uniform(0.7, 1.3)
					p = [q * R.uniform(0.94, 1.0) for q in p]
					bm.verts.new(Vector(c) + rm @ Vector(p))
	bmesh.ops.convex_hull(bm, input=bm.verts[:])
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
	me = bpy.data.meshes.new("block")
	bm.to_mesh(me)
	bm.free()
	o = bpy.data.objects.new("block", me)
	bpy.context.scene.collection.objects.link(o)
	o.data.materials.append(mat or R.choice(plates))
	kit._uv_box(o, 0.9)
	return o


def band(m, axis, h, width, thick=0.05, rivets=10, sides=48, out=None, inn=-0.04, arc=None):
	"""A rusty iron band wrapped round mass m: the ring where the plane (normal `axis`, `h` from the centre) cuts
	the mass, standing out past the stone plates. Big domed iron rivets all round its outside. With `arc` (degrees)
	it is an open strap that only goes that far round, centred on its highest point (over a shoulder)."""
	out = LIFT + 0.03 if out is None else out
	u = Vector(axis).normalized()
	e1 = u.cross(Vector((0, 0, 1)) if abs(u.z) < 0.9 else Vector((1, 0, 0))).normalized()
	e2 = u.cross(e1)
	if arc:
		mid = math.atan2(e2.z, e1.z)
		angs = [mid + math.radians(arc) * (k / sides - 0.5) for k in range(sides + 1)]
	else:
		angs = [2 * math.pi * k / sides for k in range(sides)]
	n = len(angs)
	rings = []
	for dz, o_ in ((-width / 2, inn), (-width / 2, out + thick), (width / 2, out + thick), (width / 2, inn)):
		o = m.c + u * (h + dz)
		rings.append([m.surf(e1 * math.cos(a) + e2 * math.sin(a), o, o_) for a in angs])
	verts = [tuple(p) for r in rings for p in r]
	faces = []
	for j in range(4):
		for k in range(n if not arc else n - 1):
			a, b = j * n + k, j * n + (k + 1) % n
			c, d = ((j + 1) % 4) * n + (k + 1) % n, ((j + 1) % 4) * n + k
			faces.append((a, b, c, d))
	if arc:  # close both ends
		faces.append(tuple(j * n for j in range(4)))
		faces.append(tuple(j * n + n - 1 for j in reversed(range(4))))
	ob = kit._mesh_obj("band", verts, faces, tex("golemrust_" + R.choice("ab"), 0.6, 0.4), smooth=False)
	ck._fix_normals(ob)
	kit._uv_box(ob, 0.5)
	iron = tex("golemrust_c", 0.5, 0.5)
	for k in range(rivets):
		a = angs[0] + (angs[-1] - angs[0]) * (k + 0.5) / rivets if arc else 2 * math.pi * (k + 0.5) / rivets
		d = e1 * math.cos(a) + e2 * math.sin(a)
		for dz in ((-width * 0.25, width * 0.25) if width > 0.2 else (0,)):
			kit.rivet(tuple(m.surf(d, m.c + u * (h + dz), out + thick + 0.005)), iron, r=0.034)
	return ob


def chain(p0, p1, sag, links=9, r=0.06):
	"""Rusty chain links hanging in a curve between p0 and p1 (each link turned 90 degrees from the last)."""
	mt = tex("golemrust_b", 0.5, 0.5)
	for i in range(links):
		t = i / (links - 1)
		x = p0[0] + (p1[0] - p0[0]) * t
		y = p0[1] + (p1[1] - p0[1]) * t
		z = p0[2] + (p1[2] - p0[2]) * t - sag * 4 * t * (1 - t)
		dz = (p1[2] - p0[2]) - sag * 4 * (1 - 2 * t)
		ang = math.degrees(math.atan2(dz, p1[0] - p0[0]))
		kit.ring(r, r * 0.3, (x, y, z), mt, rot=(90 if i % 2 else 0, -ang, 0), seg=10)


def build(out, preview=None):
	ck.reset()
	_MATS.clear()
	eye = ck.eye_mat((1.0, 0.45, 0.08))
	rust_ring = tex("golemrust_c", 0.5, 0.5)

	# Measured off the sheet's front view (centre x = 443 px, ground y = 386 px, 8.9 mm a pixel).
	# ---------- body: barrel chest, gut, hips, back of the neck AND the two huge shoulder pads, all one lump -------
	# (the shoulder pads stay put; the arm swings underneath them, so the straps over them never tear)
	torso = Mass((0, 0.16, 1.86), (0.98, 0.88, 0.72), n=2.6, tilt=(18, 0, 0))
	belly = Mass((0, 0.06, 1.18), (0.66, 0.56, 0.42), n=2.6)
	hips = Mass((0, 0.1, 0.95), (0.46, 0.42, 0.22), n=3.0)
	nape = Mass((0, 0.55, 2.36), (0.8, 0.56, 0.46), n=2.6)
	# the shoulder pad's rock is smaller: three layers of stone ARMOUR plates sit on top of it (see below)
	pauls = [Mass((1.16 * sx, 0.05, 2.14), (0.5, 0.46, 0.42), n=2.2, tilt=(0, -20 * sx, 0)) for sx in (-1, 1)]
	stones([(torso, 0.62), (belly, 0.52), (hips, 0.46), (nape, 0.52)] + [(p, 0.56) for p in pauls])
	body = Union([torso, belly, hips, nape] + pauls, c=(0, 0.1, 1.8))
	# Straps lie ON the stone: each is the ring where a slanted plane cuts the whole lump, so it runs from the top of
	# one shoulder pad, across the chest to the ring, down over the gut, and back up the back the same way.
	a46 = math.radians(46)
	cross_z = 1.5
	for sx in (-1, 1):
		band(body, (-math.sin(a46) * sx, 0, math.cos(a46)), math.cos(a46) * (cross_z - 1.8), 0.22, rivets=16, sides=96)
		# strap round each shoulder pad, slanting from its ring at the top-outer edge down and in onto the chest
		pad = pauls[(sx + 1) // 2]
		# Shoulder armour like a knight's: a big cap on top, then two rows of overlapping plates fanning down the
		# outside, each lower row tucked UNDER the one above (1+ cm clear, so no shimmer); lava shows in the cracks.
		up = pad.rot @ Vector((0, 0, 1))
		# (owner: "a separate piece, with a gap under it"): a thick stone SHELL over the shoulder rock, its lower edge
		# flaring well out so a dark gap shows under it, over the arm and next to the chest.
		plates_row(pad, up, (sx, 0, 0), 26, 100, 0, 360, 5, 0.12, thick=0.16, fl_bot=0.08, nt=10)
		plate(pad, up, (sx, 0, 0), 0, 34, 0, 360, 0.3, thick=0.13, fl_bot=0.03, nph=24)
		shell = Mass(pad.c, pad.r + Vector((0.36, 0.36, 0.36)), n=2.0, tilt=(0, -20 * sx, 0), lump=0.0)
		u = Vector((0.932 * sx, 0, -0.362))
		hp = u.dot(Vector((1.1 * sx, 0.05, 2.75)) - pad.c)
		band(shell, tuple(u), hp, 0.22, rivets=9, sides=56, inn=-0.14, out=0.08, arc=190)
		pad = shell
		upd = (Vector((0, 0, 1)) - u * u.z).normalized()
		top = pad.surf(upd, pad.c + u * hp, LIFT + 0.12)
		kit.ring(0.13, 0.038, tuple(top), rust_ring, rot=(90, 0, -21 * sx), seg=16)
	band(body, (0, 0, 1), 1.02 - 1.8, 0.18, rivets=14, sides=72)  # belt
	cross = body.surf(Vector((0, -1, 0)), Vector((0, 0.1, cross_z)), h=LIFT + 0.1)
	kit.ring(0.17, 0.05, tuple(cross + Vector((0, -0.03, -0.08))), rust_ring, rot=(90, 0, 0), seg=18)
	belt_r = body.surf(Vector((0.75, -1, 0)), Vector((0, 0.1, 1.02)), h=LIFT + 0.13)
	chain(cross + Vector((0.05, -0.04, -0.25)), belt_r, 0.16, links=6, r=0.11)
	chain(belt_r, body.surf(Vector((1, 0.15, 0)), Vector((0, 0.1, 1.02)), h=LIFT + 0.13), 0.1, links=4, r=0.11)

	# ---------- head: small and blocky, its lower half sunk into the chest between the shoulder pads ----------
	with ck.part("g_head", (0, -0.25, 2.45)):
		head = Mass((0, -0.38, 2.6), (0.24, 0.22, 0.24), n=3.4)
		stones(head, 0.22, depth=0.08, hide=(torso,))
		block((0, -0.6, 2.72), (0.46, 0.15, 0.1), rot=(-12, 0, 0))  # heavy brow
		block((0, -0.61, 2.58), (0.1, 0.08, 0.11))  # nose
		for sx in (-1, 1):
			ck.blob((0.11 * sx, -0.62, 2.64), (0.07, 0.04, 0.045), eye, seed=3 + sx, subsurf=0, jitter=0.05, detail=1)

	# ---------- arms: from under the shoulder pad a short thick arm, an iron cuff, then a BIG stone fist (a glove) ----
	for sx, name in ((-1, "g_arm_l"), (1, "g_arm_r")):
		with ck.part(name, (1.3 * sx, 0.0, 2.0)):
			upper = Mass((1.5 * sx, -0.04, 1.78), (0.34, 0.34, 0.36), n=2.5)
			fore = Mass((1.76 * sx, -0.2, 1.24), (0.5, 0.46, 0.46), n=2.4, tilt=(-8, -20 * sx, 0))
			fist = Mass((1.68 * sx, -0.34, 0.56), (0.56, 0.5, 0.48), n=2.4)
			stones([(upper, 0.44), (fore, 0.52), (fist, 0.52)], hide=pauls)
			arm = Union([upper, fore, fist], c=(1.7 * sx, -0.25, 0.98))
			band(arm, (0, 0, 1), 0.0, 0.3, rivets=10, sides=64)  # wide cuff where the arm goes into the fist
			for k in range(4):  # four big curled fingers across the front: a knuckle block over a tucked-in tip
				x = 1.68 * sx + (k - 1.5) * 0.22 * sx
				w = (0.24, 0.23, 0.22, 0.19)[k]
				block((x, -0.84, 0.54), (w, 0.24, 0.28), rot=(-15, R.uniform(-5, 5), R.uniform(-5, 5)), chamfer=0.3)
				block((x, -0.7, 0.28), (w * 0.9, 0.24, 0.22), rot=(35, R.uniform(-5, 5), R.uniform(-5, 5)), chamfer=0.3)
			block((1.16 * sx, -0.7, 0.6), (0.22, 0.4, 0.25), rot=(0, 0, 25 * sx))  # thumb

	# ---------- legs: short and thick, close under the gut ----------
	for sx, name in ((-1, "g_leg_l"), (1, "g_leg_r")):
		x = 0.5 * sx
		with ck.part(name, (x, 0.05, 0.85)):
			thigh = Mass((x, 0.06, 0.66), (0.36, 0.36, 0.26), n=2.6)
			knee = Mass((x * 1.02, 0.0, 0.42), (0.38, 0.38, 0.18), n=2.6)
			foot = Mass((x * 1.05, -0.08, 0.16), (0.44, 0.52, 0.17), n=2.4)
			stones([(thigh, 0.42), (knee, 0.4), (foot, 0.4)], hide=(hips,))

	ck.save(out, None)
	if preview:
		vs = [o.matrix_world @ v.co for o in bpy.context.scene.objects if o.type == "MESH" for v in o.data.vertices]
		d = Vector([max(p[i] for p in vs) - min(p[i] for p in vs) for i in range(3)])
		ck._previews(preview, d * 1.35)
		_sheet_views(preview, d)


def _sheet_views(path, d):
	"""Front / side / back pictures from the same angles as the concept sheet, for side-by-side checks."""
	scene = bpy.context.scene
	cam = scene.camera
	for o in [o for o in scene.objects if o.type == "LIGHT"]:
		o.hide_render = True
	scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.75
	key = bpy.data.objects.new("key", bpy.data.lights.new("key", "SUN"))
	key.data.energy = 5.0
	scene.collection.objects.link(key)
	stem = path[:-4] if path.endswith(".png") else path
	t = Vector((0, 0, d.z * 0.48))
	dist = max(d) * 2.1
	for k, off in {"sfront": Vector((0, -dist, dist * 0.18)), "sside": Vector((dist, 0, dist * 0.18)),
			"sback": Vector((0, dist, dist * 0.18))}.items():
		cam.location = t + off
		cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
		# key light from the camera's upper left, like the sheet
		key.rotation_euler = cam.rotation_euler
		key.rotation_euler.x -= math.radians(40)
		key.rotation_euler.z -= math.radians(30)
		scene.render.filepath = f"{stem}_{k}.png"
		bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	out = args[0] if args else str(Path(__file__).resolve().parents[3] / "assets" / "models" / "monsters" / (MODELS[0] + ".glb"))
	build(out, args[1] if len(args) > 1 else None)
