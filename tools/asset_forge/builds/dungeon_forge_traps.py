# The forge traps (F984, Nov 29: The Hammerfall Works, build step 2; shared with Emberdeep, the Shieldbearers, Cinderhold).
# Built from the same parts as the mine traps (dungeon_mine.py / dungeon_rootwood.py: hewn logs, chisel-cut stones,
# iron links, their paintings), so they match the other dungeons. Plan: docs/design/zone1-dungeons/traps-and-variety.md.
#
#   blender --background --factory-startup --python builds/dungeon_forge_traps.py -- <out_dir> [only=trap_swing_anvil,...] [grey=1]
#
# Axes like the mine set: x across, y up, z = front. Origin bottom-centre, on the floor top (y = 0). Ceilings: a room's
# ceiling sits (height - 0.25) m over its floor top (the brick floor piece is 25 cm thick).
#   trap_swing_anvil     (Gatehouse Tunnel, 4.5 m high) an iron girder across a 4 m tunnel (its ends go into the walls),
#                        an eye under it, a chain and a smith's anvil hung by a shackle, horn along z. It swings ALONG z,
#                        +-60 degrees round ANVIL_PIVOT (the game: MineTraps "swing", like the boulder).
#                        Parts: "frame" (girder, eye plate, eye) and "swing" (chain, shackle, anvil)
#   trap_pendulum_blade  (Bridge of Chains, 6 m high) an iron yoke bolted to the ceiling with an axle along x, a chain,
#                        an iron rod and a crescent blade 1.4 m wide (along x, the bridge). It swings ACROSS (z) round
#                        BLADE_PIVOT, out over the chasm on both sides. Parts: "frame", "swing"
#   trap_spiked_flail    (Belt Walk) a thick iron-banded post on a stone footing; on top an iron drum that spins with an
#                        arm, a chain stretched out by the spin and a spiked iron ball FLAIL_R m out. A scrape circle on
#                        the floor under the ball's path (the clue). Parts: "post", "spin" (drum, arm, chain, ball), "scrape"
#   trap_tipping_brazier (Furnace Undercroft, 7 m high) a big iron bowl of glowing coals on two side chains from a
#                        ceiling plate, a third "catch" chain holding its front lip. It tips forward (+z) round the side
#                        chains' pins (BRAZIER_PIN). Parts: "frame" (plate, side chains), "catch" (the front chain: shot or
#                        snapped, it falls), "bowl" (bowl + coals: tips), "embers" (glowing spill on the floor, hidden
#                        until it tips; the game dims it when the embers go dark)
#   trap_plank_drop      (Molten Hall) a 2 m wide plank bridge 4.4 m long, standing on its hinge at the channel's far
#                        edge (origin = the hinge line, on the floor top), leaning back 8 degrees, held by a chain from
#                        its top to a ceiling ring behind it. Shot, it falls forward (+z) flat over the channel.
#                        Parts: "plank" (boards, cross battens, hinge straps), "chain", "hinge" (the iron pins on the floor)
#   trough_gear_teeth    (Gear Trough) broken gear rims, teeth up, half sunk in a rubble bed, on a 2 x 2 m square.
#                        One part: "model"
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector, Quaternion

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import shack_v2 as S  # noqa: E402
import dungeon_rootwood as R  # noqa: E402  (meshes, chisel_slab, chain, save_parts, pictures; same OUT/ONLY/GREY)

J, T = K.J, K.T
meshes = R.meshes

ANVIL_PIVOT = (0.0, 3.85, 0.0)
ANVIL_MID = (0.0, 1.0, 0.0)
BLADE_PIVOT = (0.0, 5.35, 0.0)
BLADE_MID = (0.0, 0.85, 0.0)
FLAIL_R = 2.6         # the ball's middle, out from the post
FLAIL_Y = 1.0         # the ball's middle, up
BRAZIER_PIN = (0.0, 3.0, 0.0)
PLANK_LEN, PLANK_W, PLANK_T, PLANK_LEAN = 4.4, 2.0, 0.12, 8.0


def iron(c, s, v="dark", bevel=0.006, rx=0.0, ry=0.0, rz=0.0):
	return K.blk(c, s, T("iron", v), bevel=bevel, rx=rx, ry=ry, rz=rz)


def rivet(c, r=0.02):
	kit.rivet(K.G(c), T("iron", "dark"), r=r)


def chain_line(p0, p1, major=0.05, minor=0.013, m=None):
	"""Iron links from p0 to p1 (game coords) in any direction, each through the next, turned a quarter."""
	p0, p1 = Vector(p0), Vector(p1)
	d = p1 - p0
	L = d.length
	d.normalize()
	side = d.cross(Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((1, 0, 0))).normalized()
	n = max(2, math.ceil((L - 2 * major) / (2 * (major - minor) + 0.006)) + 1)
	step = (L - 2 * major) / (n - 1)
	gd = Vector(K.G(d))
	for k in range(n):
		c = p0 + d * (major + k * step)
		axis = side if k % 2 == 0 else d.cross(side)
		o = kit.ring(major, minor, K.G(c), m or T("iron", "dark"), seg=10)
		ga = Vector(K.G(axis)).normalized()
		# the torus' own axis is z: turn it onto `axis` (so the link's loop lies along the chain)
		q = Vector((0, 0, 1)).rotation_difference(ga)
		# then spin it round `axis` so its long way (local x after the turn) lines up with the chain
		x_now = q @ Vector((1, 0, 0))
		ang = x_now.angle(gd) if x_now.length > 0 else 0.0
		if x_now.cross(gd).dot(ga) < 0:
			ang = -ang
		o.rotation_mode = "QUATERNION"
		o.rotation_quaternion = Quaternion(ga, ang) @ q
	return n


def vchain(x, z, y_top, y_bot, major=0.05, minor=0.013):
	"""A hanging chain (its top link's top bar at y_top, the last link's bottom bar at y_bot)."""
	return chain_line((x, y_top, z), (x, y_bot, z), major, minor)


def girder(x0, x1, y, depth=0.24, w=0.28):
	"""An iron I-beam along x with rivets: top and bottom flanges and a web (each a different length: no shared ends)."""
	L = x1 - x0
	cx = (x0 + x1) / 2
	iron((cx, y + depth / 2 - 0.025, 0), (L, 0.05, w), "dark")
	iron((cx, y - depth / 2 + 0.025, 0), (L - 0.02, 0.05, w - 0.02), "dark")
	iron((cx, y, 0), (L - 0.04, depth - 0.06, 0.07), "a")
	for k in range(int(L / 0.45)):
		x = x0 + 0.25 + k * 0.45
		for sz in (-1, 1):
			rivet((x, y - depth / 2 + 0.05 + 0.01, sz * 0.045), 0.016)


def anvil(c, s=1.0, horn=1):
	"""A smith's anvil, horn toward +z (horn=1), its middle at c. Returns its top (y)."""
	x, y, z = c
	h = 0.55 * s
	y0 = y - h / 2
	# feet, waist, body (tapers so nothing is a plain box)
	kit.taper(0.46 * s, 0.5 * s, 0.3 * s, 0.34 * s, 0.13 * s, K.G((x, y0, z)), T("iron", "dark"))
	kit.taper(0.3 * s, 0.34 * s, 0.24 * s, 0.26 * s, 0.2 * s, K.G((x, y0 + 0.12 * s, z)), T("iron", "dark"))
	kit.taper(0.24 * s, 0.26 * s, 0.38 * s, 0.7 * s, 0.17 * s, K.G((x, y0 + 0.31 * s, z)), T("iron", "dark"))
	face = iron((x, y0 + 0.5 * s, z - 0.03 * s * horn), (0.38 * s, 0.07 * s, 0.6 * s), "b", bevel=0.01)
	face["role"] = "iron"
	kit.cone(0.09 * s, 0.012 * s, 0.36 * s, K.G((x, y0 + 0.49 * s, z + horn * 0.44 * s)), T("iron", "dark"),
		rot=(-90 * horn, 0, 0), verts=12)
	iron((x, y0 + 0.47 * s, z - horn * 0.38 * s), (0.22 * s, 0.1 * s, 0.14 * s), "dark", bevel=0.01)  # the heel
	return y0 + 0.535 * s


# ================================================================ the swinging anvil
def trap_swing_anvil(off=0.0):
	"""`off`: the anvil hangs this far off the tunnel's middle (towards -x): the girder reaches from -2 + off to 2 + off
	(trap_swing_anvil_side, F1077: Hammerfall's anvils hang 1 m to one side or the other, turned 180 for the far side)."""
	f0 = meshes()
	py = ANVIL_PIVOT[1]
	girder(-1.97 + off, 1.97 + off, 4.06)           # bottom face at 3.94; its ends go 3 cm into the walls
	iron((0, 3.92, 0), (0.22, 0.05, 0.2), "dark")  # the eye plate (into the girder's bottom flange)
	for sx in (-1, 1):
		rivet((sx * 0.08, 3.893, 0.06), 0.015)
	kit.ring(0.045, 0.014, K.G((0, py, 0)), T("iron", "dark"), rot=(90, 0, 90), seg=12)
	frame = meshes() - f0
	s0 = meshes()
	top = anvil(ANVIL_MID, 1.2)
	shackle_y = top + 0.07
	kit.ring(0.08, 0.022, K.G((0, shackle_y, 0)), T("iron", "dark"), rot=(90, 0, 90), seg=14)  # the shackle (into the face)
	vchain(0.0, 0.0, py - 0.035, shackle_y + 0.08 - 0.03, major=0.065, minor=0.017)
	swing = meshes() - s0
	return {"frame": frame, "swing": swing}


# ================================================================ the pendulum blade
def blade(y_mid, half=0.7, m=None, edge=None):
	"""A crescent blade in the x-y plane, edge down: its middle at (0, y_mid, 0), 1.4 m wide."""
	n = 14
	bot, top = [], []
	for i in range(n + 1):
		u = -1.0 + 2.0 * i / n
		x = u * half
		bot.append((x, y_mid - 0.38 + 0.42 * u * u))
		top.append((x, y_mid + 0.08 + 0.18 * u * u))
	t = 0.025

	def slab(pts_lo, pts_hi, th, mat):
		verts = []
		for zz in (-th, th):
			for (x, y) in pts_lo:
				verts.append((x, y, zz))
			for (x, y) in pts_hi:
				verts.append((x, y, zz))
		k = len(pts_lo)
		faces = []
		for side in (0, 2 * k):
			for i in range(k - 1):
				a, b = side + i, side + i + 1
				faces.append((a, b, b + k, a + k) if side == 0 else (a, a + k, b + k, b))
		for i in range(k - 1):  # the rims (bottom, top) and the two tips
			faces.append((i, i + 2 * k, i + 1 + 2 * k, i + 1))
			faces.append((i + k, i + 1 + k, i + 1 + 3 * k, i + 3 * k))
		faces.append((0, k, 3 * k, 2 * k))
		faces.append((k - 1, 3 * k - 1, 4 * k - 1, 2 * k - 1))
		o = K.mesh(verts, faces, mat)
		K.fix_normals(o)
		return S._flat(o)
	body = slab(bot, top, t, m or T("iron", "dark"))
	body["role"] = "iron"
	# the bright ground edge: a thinner strip down past the body's lower rim (its faces never meet the body's)
	lo = [(x * 0.96, y - 0.06) for (x, y) in bot]
	hi = [(x * 0.96, y + 0.07) for (x, y) in bot]
	e = slab(lo, hi, t * 0.55, edge or kit.mat("iron", 0.35, rough=0.3, metal=0.7))
	e["role"] = "iron"
	return top


def trap_pendulum_blade():
	f0 = meshes()
	py = BLADE_PIVOT[1]
	ceil = 5.75
	iron((0, ceil - 0.03, 0), (0.7, 0.08, 0.5), "dark")               # the plate (2 cm up into the brick ceiling)
	for sx in (-1, 1):
		for sz in (-1, 1):
			rivet((sx * 0.28, ceil - 0.075, sz * 0.18), 0.022)
		iron((sx * 0.17, (ceil - 0.06 + py - 0.08) / 2, 0), (0.06, ceil - 0.06 - py + 0.08 + 0.02, 0.18), "a", rz=0.0)  # yoke cheeks
	kit.cylinder(0.04, 0.44, K.G((0, py, 0)), T("iron", "b"), rot=(0, 90, 0), verts=12)   # the axle along x
	for sx in (-1, 1):
		kit.cylinder(0.065, 0.03, K.G((sx * 0.215, py, 0)), T("iron", "dark"), rot=(0, 90, 0), verts=10)  # axle nuts
	frame = meshes() - f0
	s0 = meshes()
	kit.ring(0.058, 0.02, K.G((0, py, 0)), T("iron", "dark"), rot=(0, 90, 0), seg=14)  # the hub round the axle
	vchain(0.0, 0.0, py - 0.05, 4.24, major=0.06, minor=0.016)   # its last link goes into the rod's top
	kit.cylinder(0.042, 4.27 - 0.98, K.G((0, (4.27 + 0.98) / 2, 0)), T("iron", "a"), verts=10)
	for y in (1.25, 2.6, 3.9):
		kit.ring(0.05, 0.012, K.G((0, y, 0)), T("iron", "dark"), seg=12)   # bands round the rod
	b0 = meshes()
	blade(BLADE_MID[1])
	iron((0, 0.98, 0), (0.22, 0.2, 0.09), "dark")   # the socket the rod sits in, riveted to the blade
	for sx in (-1, 1):
		rivet((sx * 0.07, 1.0, 0.05), 0.017)
		rivet((sx * 0.07, 1.0, -0.05), 0.017)
	# F1092 (owner, Dec 2: "they push you with the side, not the blade"): the crescent turned a quarter round the rod, so it
	# lies in the swing's own plane (y-z) and its edge cuts first both ways (was across it, x-y: a flat face first).
	turn = Matrix.Rotation(math.radians(90.0), 4, "Z")   # (Blender's up is z)
	for n in meshes() - b0:
		o = bpy.data.objects[n]
		o.matrix_world = turn @ o.matrix_world
	swing = meshes() - s0
	return {"frame": frame, "swing": swing}


# ================================================================ the spiked flail
def spiked_ball(c, r):
	o = S.boulder(c, r, r * 0.95, r, m=T("iron", "dark"), floor=-10.0)
	o["role"] = "iron"
	dirs = []
	for i in range(14):  # spikes all round (a golden spiral, so they are spread evenly)
		yy = 1 - 2 * (i + 0.5) / 14
		rr = math.sqrt(1 - yy * yy)
		a = i * 2.39996
		dirs.append(Vector((math.cos(a) * rr, yy, math.sin(a) * rr)))
	for d in dirs:
		base = Vector(c) + d * (r * 0.8)
		mid = base + d * 0.09
		o2 = kit.cone(0.055, 0.004, 0.2, K.G(mid), T("iron", "a"), verts=8, bevel=0.0)
		gd = Vector(K.G(d)).normalized()
		o2.rotation_mode = "QUATERNION"
		o2.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(gd)


def trap_spiked_flail():
	p0 = meshes()
	R.chisel_slab(0.0, -0.02, 0.9, 0.9, 0.0, 0.22)
	S.real_log((0.0, 0.18, 0.0), (J(0.01), 1.86, J(0.01)), 0.22, "round", stub=False)
	for y in (0.45, 1.05, 1.62):
		kit.ring(0.235, 0.02, K.G((0, y, 0)), T("iron", "dark"), seg=20)
		for k in range(4):
			a = k * math.pi / 2 + 0.4
			rivet((math.cos(a) * 0.255, y, math.sin(a) * 0.255), 0.014)
	kit.cylinder(0.06, 0.2, K.G((0, 1.92, 0)), T("iron", "b"), verts=10)    # the spindle the drum turns on
	post = meshes() - p0
	s0 = meshes()
	kit.cylinder(0.3, 0.24, K.G((0, 2.1, 0)), T("iron", "dark"), verts=16, bevel=0.012)  # the drum (sits on the spindle)
	for k in range(8):
		a = k * math.pi / 4
		rivet((math.cos(a) * 0.3, 2.1, math.sin(a) * 0.3), 0.016)
	iron((0.44, 2.08, 0), (0.36, 0.12, 0.14), "a")             # the arm (into the drum), out along +x
	kit.ring(0.06, 0.018, K.G((0.64, 2.08, 0)), T("iron", "dark"), rot=(90, 0, 0), seg=12)  # the arm's eye
	ball_c = (FLAIL_R, FLAIL_Y, 0.0)
	br = 0.3
	start = Vector((0.64, 2.08, 0.0))
	end = Vector(ball_c) + (start - Vector(ball_c)).normalized() * (br + 0.02)
	chain_line(start + (end - start).normalized() * 0.02, end, major=0.055, minor=0.016)
	spiked_ball(ball_c, br)
	spin = meshes() - s0
	c0 = meshes()
	# the scrape circle: a ring of dark scratched floor under the ball's path (1 cm up: never on the floor's face)
	n = 40
	ri, ro = FLAIL_R - 0.35, FLAIL_R + 0.35
	verts, faces = [], []
	for i in range(n):
		a = 2 * math.pi * i / n
		for r in (ri + J(0.04), ro + J(0.04)):
			verts.append((math.cos(a) * r, 0.01, math.sin(a) * r))
	for i in range(n):
		a, b = 2 * i, 2 * ((i + 1) % n)
		faces.append((a, b, b + 1, a + 1))
	sc = K.mesh(verts, faces, kit.mat("charcoal", 0.25, rough=0.95))
	K.fix_normals(sc)
	scrape = meshes() - c0
	return {"post": post, "spin": spin, "scrape": scrape}


# ================================================================ the tipping brazier
def bowl(c, r, depth, m):
	"""An open iron bowl (a thick shell, flat-bottomed), its rim at c."""
	n = 16
	x, y, z = c
	loops = [(r, 0.0), (r * 0.92, -depth * 0.55), (r * 0.6, -depth),             # outside, rim to bottom
		(r * 0.55, -depth + 0.05), (r * 0.88, -depth * 0.5), (r - 0.04, 0.0)]  # inside, bottom to rim
	verts = []
	for rr, dy in loops:
		for i in range(n):
			a = 2 * math.pi * i / n
			verts.append((x + math.cos(a) * rr, y + dy, z + math.sin(a) * rr))
	faces = []
	for j in (0, 1, 3, 4, 5):
		jn = (j + 1) % 6
		for i in range(n):
			faces.append((j * n + i, j * n + (i + 1) % n, jn * n + (i + 1) % n, jn * n + i))
	faces.append(tuple(range(2 * n, 3 * n)))
	faces.append(tuple(range(3 * n, 4 * n)))
	o = K.mesh(verts, faces, m)
	return S._flat(o)


def coal_heap(c, r, n, mat_hot, mat_dark, seed):
	"""Coal lumps on a surface at height c[1] (each sunk 1 cm into it), never two in the same place."""
	K.rng.seed(seed)
	placed = []
	for _ in range(n * 6):
		if len(placed) >= n:
			break
		a = K.rng.uniform(0, 2 * math.pi)
		rr = r * math.sqrt(K.rng.uniform(0, 1))
		x, z = c[0] + math.cos(a) * rr, c[2] + math.sin(a) * rr
		if any((x - px) ** 2 + (z - pz) ** 2 < 0.11 ** 2 for px, pz in placed):
			continue
		placed.append((x, z))
		s = K.rng.uniform(0.05, 0.09)
		m = mat_hot if K.rng.random() < 0.7 else mat_dark
		o = kit.gem(K.G((x, c[1] + s, z)), (s, s, s * 0.7), m, seed=seed + len(placed))
		o.location.z += (c[1] - 0.01) - (o.location.z + min(v.co.z for v in o.data.vertices))


def ember_spill(c, r, hot, dark):
	"""The spilled coals on the floor (F1054, Dec 2: owner wanted them 'much more detailed'): a scorched ash patch with a
	ragged edge, coals of three sizes and three heats (yellow-hot, orange, dull red, some black), charred wood chunks
	glowing at their broken ends, and fine glowing specks scattered over it."""
	white = kit.mat("fire_core", 0.0, rough=0.5, glow=3.0)
	dull = kit.mat("ember", -0.08, rough=0.7, glow=0.9)
	ash = kit.mat("charcoal", 0.06, rough=0.95)
	pts = []
	for i in range(28):   # the ash patch (1.2 cm up: clear of the floor; the coals poke through it, so they touch it)
		a = 2 * math.pi * i / 28
		rr = r * (0.92 + 0.12 * math.sin(a * 3 + 1.3) + J(0.1))
		pts.append((c[0] + math.cos(a) * rr, 0.012, c[2] + math.sin(a) * rr * 0.9))
	o = K.mesh(pts, [tuple(range(len(pts)))], ash)
	o["role"] = "slag"
	K.rng.seed(41)
	placed = []
	sizes = [(0.08, 0.12, 10), (0.05, 0.08, 34), (0.025, 0.045, 60)]   # big, middle, small coals
	for smin, smax, n in sizes:
		for _ in range(n * 8):
			if n <= 0:
				break
			a = K.rng.uniform(0, 2 * math.pi)
			rr = r * 0.9 * math.sqrt(K.rng.uniform(0, 1))
			x, z = c[0] + math.cos(a) * rr, c[2] + math.sin(a) * rr * 0.9
			s = K.rng.uniform(smin, smax)
			if any((x - px) ** 2 + (z - pz) ** 2 < (s + ps + 0.01) ** 2 for px, pz, ps in placed):
				continue
			placed.append((x, z, s))
			n -= 1
			heat = rr / r + J(0.25)   # hottest in the middle, duller and blacker toward the edge
			m = white if heat < 0.25 else hot if heat < 0.6 else dull if heat < 0.85 else dark
			g = kit.gem(K.G((x, 0.0, z)), (s, s * K.rng.uniform(0.8, 1.2), s * 0.65), m, seed=len(placed) * 7 + 3)
			g.location.z += -0.008 - (g.location.z + min(v.co.z for v in g.data.vertices))   # (sunk through the ash into the floor)
	for k in range(5):   # charred wood chunks, their broken ends still glowing
		a = 2 * math.pi * k / 5 + J(0.4)
		rr = r * K.rng.uniform(0.35, 0.75)
		x, z = c[0] + math.cos(a) * rr, c[2] + math.sin(a) * rr * 0.9
		yaw = K.rng.uniform(0, math.pi)
		L = K.rng.uniform(0.22, 0.36)
		dx, dz = math.cos(yaw) * L / 2, math.sin(yaw) * L / 2
		rad = K.rng.uniform(0.04, 0.055)
		S.facet_log((x - dx, rad - 0.006, z - dz), (x + dx, rad - 0.006, z + dz), rad, m=dark, sides=6, rings=2)
		kit.gem(K.G((x + dx * 0.97, rad - 0.006, z + dz * 0.97)), (rad * 1.05, rad * 1.05, rad * 1.05), hot, seed=90 + k)   # (half inside the log)
	for k in range(70):   # the fine specks, out to the patch's ragged edge
		a = K.rng.uniform(0, 2 * math.pi)
		rr = r * 0.85 * math.sqrt(K.rng.uniform(0, 1))
		x, z = c[0] + math.cos(a) * rr, c[2] + math.sin(a) * rr * 0.9
		s = K.rng.uniform(0.008, 0.016)
		g = kit.gem(K.G((x, 0.0, z)), (s, s, s * 0.6), white if k % 3 == 0 else hot, seed=200 + k)
		g.location.z += -0.004 - (g.location.z + min(v.co.z for v in g.data.vertices))


def trap_tipping_brazier(ceil=6.75):
	pin = BRAZIER_PIN
	r = 0.58
	f0 = meshes()
	iron((0, ceil - 0.02, 0), (1.5, 0.07, 0.36), "dark")   # the ceiling plate (2 cm into the brick)
	for sx in (-1, 1):
		rivet((sx * 0.6, ceil - 0.06, 0.12), 0.02)
		rivet((sx * 0.6, ceil - 0.06, -0.12), 0.02)
		vchain(sx * (r + 0.07), 0.0, ceil - 0.045, pin[1] - 0.01, major=0.055, minor=0.015)   # into the plate, round the pin
	frame = meshes() - f0
	b0 = meshes()
	rim_y = pin[1] - 0.05
	bowl((0, rim_y, 0), r, 0.42, T("iron", "dark"))
	kit.ring(r + 0.005, 0.03, K.G((0, rim_y, 0)), T("iron", "a"), seg=24)   # the rolled rim
	for sx in (-1, 1):  # the pins the side chains hang on (out from the rim)
		kit.cylinder(0.03, 0.12, K.G((sx * (r + 0.05), pin[1], 0)), T("iron", "dark"), rot=(0, 90, 0), verts=8)
	hot = kit.mat("ember", 0.1, rough=0.6, glow=2.2)
	dark = kit.mat("charcoal", 0.0, rough=0.9)
	bed = S.boulder((0, rim_y - 0.16, 0), r * 0.9, 0.11, r * 0.9, m=dark, floor=-10.0)  # the coal bed (touches the bowl)
	bed_top = bed.location.z + max(v.co.z for v in bed.data.vertices)
	coal_heap((0, bed_top - 0.045, 0), r - 0.26, 22, hot, dark, 7)   # (the bed is a dome: sunk deeper, so the edge ones touch too)
	bowl_part = meshes() - b0
	c0 = meshes()
	iron((0, ceil - 0.02, r + 0.01), (0.2, 0.07, 0.2), "dark")   # its own little ceiling plate
	vchain(0.0, r + 0.005, ceil - 0.045, rim_y - 0.02, major=0.05, minor=0.014)   # the catch chain, round the rolled rim
	catch = meshes() - c0
	e0 = meshes()
	ember_spill((0, 0.0, 0.55), 1.25, hot, dark)
	embers = meshes() - e0
	return {"frame": frame, "catch": catch, "bowl": bowl_part, "embers": embers}


# ================================================================ the plank bridge on a chain
def trap_plank_drop():
	ceil = 5.75
	lean = math.radians(PLANK_LEAN)
	p0 = meshes()
	# built lying flat along +z (the way it lies once it falls), then stood up round the hinge (x axis)
	nb = 5
	bw = PLANK_W / nb
	for i in range(nb):
		x = -PLANK_W / 2 + bw * (i + 0.5)
		L = PLANK_LEN - K.rng.uniform(0.0, 0.08)
		o = K.blk((x, PLANK_T / 2, L / 2 + 0.02), (bw - 0.02, PLANK_T, L), T("wood"), bevel=0.012)
		o["role"] = "board"
	for z in (0.35, PLANK_LEN / 2, PLANK_LEN - 0.4):  # battens under it, iron-strapped
		o = K.blk((0, -0.04, z), (PLANK_W - 0.1, 0.08, 0.16), T("wood", "dark"), bevel=0.01)
		o["role"] = "board"
	for sx in (-0.8, 0.0, 0.8):
		iron((sx, PLANK_T + 0.006, 0.18), (0.08, 0.016, 0.34), "dark", bevel=0.003)   # the hinge straps
		for zz in (0.08, 0.28):
			rivet((sx, PLANK_T + 0.016, zz), 0.012)
	kit.ring(0.06, 0.018, K.G((0, PLANK_T + 0.05, PLANK_LEN - 0.12)), T("iron", "dark"), rot=(90, 0, 0), seg=12)  # top eye
	plank = meshes() - p0
	from mathutils import Matrix
	# stand it up: lying along +z -> standing along +y, leaning back (top toward -z) by `lean`
	turn = Matrix.Rotation(-(math.pi / 2 + lean), 4, "X")   # (Blender: game z = -y, game y = z)
	for nme in plank:
		o = bpy.data.objects[nme]
		o.data.transform(o.matrix_basis)
		o.matrix_basis = Matrix.Identity(4)
		o.data.transform(turn)
	lc, te = PLANK_LEN - 0.12, PLANK_T + 0.05
	top = Vector((0.0, lc * math.cos(lean) - te * math.sin(lean), -lc * math.sin(lean) - te * math.cos(lean)))
	h0 = meshes()
	for sx in (-0.8, 0.0, 0.8):   # the hinge pins on the floor (at the bank's edge)
		kit.cylinder(0.035, 0.3, K.G((sx, 0.04, 0.0)), T("iron", "b"), rot=(0, 90, 0), verts=10)
		iron((sx + 0.19, 0.03, -0.05), (0.06, 0.06, 0.18), "dark")
		iron((sx - 0.19, 0.03, -0.05), (0.06, 0.06, 0.18), "dark")
	hinge = meshes() - h0
	c0 = meshes()
	anchor = Vector((0.0, ceil - 0.105, top.z - 1.3))
	iron((0, ceil - 0.02, anchor.z), (0.24, 0.06, 0.24), "dark")
	kit.ring(0.05, 0.016, K.G(tuple(anchor)), T("iron", "dark"), rot=(90, 0, 90), seg=12)
	d = (anchor - top).normalized()
	chain_line(top + d * 0.04, anchor - d * 0.04, major=0.055, minor=0.016)
	chain = meshes() - c0
	return {"plank": plank, "hinge": hinge, "chain": chain}


# ================================================================ the gear trough's teeth
def gear_piece(c, r, a0, a1, yaw, tilt, t=0.06):
	"""A broken arc of a gear rim with its teeth (one solid), standing on edge; its lowest point on the floor."""
	from mathutils import Matrix
	m_ = max(4, int((a1 - a0) / 0.11))
	pts, quads = [], []
	for i in range(m_ + 1):
		a = a0 + (a1 - a0) * i / m_
		for rr in (r - 0.1, r, r + 0.1):
			pts.append((math.cos(a) * rr, math.sin(a) * rr))
	for i in range(m_):
		k, k2 = 3 * i, 3 * (i + 1)
		quads.append((k, k2, k2 + 1, k + 1))            # the rim band
		if i % 2 == 0:
			quads.append((k + 1, k2 + 1, k2 + 2, k + 2))  # a tooth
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
	o = K.mesh(verts, faces, T("iron", "dark"))
	mx = Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "Y")
	o.data.transform(mx)
	low = min(v.co.z for v in o.data.vertices)
	o.data.transform(Matrix.Translation(Vector(K.G(c)) - Vector((0, 0, low + K.G(c)[2]))))
	o["role"] = "iron"
	return S._flat(o)


def trough_gear_teeth():
	for i in range(9):  # a rubble bed of brick and slag lumps (on the floor, under the teeth)
		x, z = -0.75 + (i % 3) * 0.75 + J(0.15), -0.75 + (i // 3) * 0.75 + J(0.15)
		S.boulder((x, 0.04, z), K.rng.uniform(0.28, 0.4), K.rng.uniform(0.08, 0.12), K.rng.uniform(0.28, 0.4),
			m=T("brick", "dark") if i % 2 else T("greystone", "dark"), floor=0.0)
	for (x, z, r, a0, a1, yaw) in [(-0.45, -0.4, 0.55, 0.3, 2.3, 20), (0.45, 0.35, 0.5, 0.5, 2.6, -40), (0.3, -0.55, 0.4, 0.6, 2.4, 80),
			(-0.4, 0.5, 0.45, 0.4, 2.5, 140)]:
		gear_piece((x, 0.0, z), r, a0, a1, yaw, J(8))


# ================================================================ Emberdeep Forge (F982 step 2, Nov 30)
#   trap_tipping_brazier_low  the brazier for a 4.5 m room (Soot Corridor): its chains 2.5 m shorter, the same pin
#   trap_swing_crucible  (Crucible Bridge, 6 m high) the blade's ceiling yoke, a chain, an iron bail and a big clay
#                        crucible brimming with glowing metal. Swings ACROSS (z) round CRUCIBLE_PIVOT, out over the pit.
#                        Parts: "frame", "swing", "scrape" (a scorched stripe and cold splashes on the bridge under it)
#   trap_roll_anvil      (Ingot Ramp) a giant smith's anvil strapped onto a low forged iron sled; its side skirts hide
#                        four 0.15 m wheels (MineTraps "cart": wheel0..3 spin round their own axles). Front (+z) = the horn.
#   ember_anvil_ruts     two dark wheel ruts 1.32 m apart, 2 m long (along z), the clue down the ramp. One part
#   molten_pool          a 2 x 2 m tile of molten metal (the pit, the channel); the game paints it (Lava, lava.gdshader)
#   slag_bed             a 2 x 2 m bed of hot slag lumps with glowing cracks (the Bellows Walk's trough: it burns)
CRUCIBLE_PIVOT = (0.0, 5.35, 0.0)
CRUCIBLE_MID = (0.0, 1.15, 0.0)
ANVIL_GAUGE = 0.66


def trap_tipping_brazier_low():
	return trap_tipping_brazier(4.25)


def trap_swing_crucible():
	f0 = meshes()
	py = CRUCIBLE_PIVOT[1]
	ceil = 5.75
	iron((0, ceil - 0.03, 0), (0.7, 0.08, 0.5), "dark")
	for sx in (-1, 1):
		for sz in (-1, 1):
			rivet((sx * 0.28, ceil - 0.075, sz * 0.18), 0.022)
		iron((sx * 0.17, (ceil - 0.06 + py - 0.08) / 2, 0), (0.06, ceil - 0.06 - py + 0.08 + 0.02, 0.18), "a")
	kit.cylinder(0.04, 0.44, K.G((0, py, 0)), T("iron", "b"), rot=(0, 90, 0), verts=12)
	for sx in (-1, 1):
		kit.cylinder(0.065, 0.03, K.G((sx * 0.215, py, 0)), T("iron", "dark"), rot=(0, 90, 0), verts=10)
	frame = meshes() - f0
	s0 = meshes()
	kit.ring(0.058, 0.02, K.G((0, py, 0)), T("iron", "dark"), rot=(0, 90, 0), seg=14)
	bar_y = 2.05
	vchain(0.0, 0.0, py - 0.05, bar_y + 0.02, major=0.07, minor=0.018)   # its last link round the bail's bar
	r, rim = 0.46, 1.5
	clay = T("brick", "dark")
	bowl((0, rim, 0), r, 0.72, clay)                                     # the crucible (thick fired clay)
	kit.ring(r + 0.01, 0.045, K.G((0, rim, 0)), T("brick", "a"), seg=24)   # its thick lip
	kit.ring(r * 0.93, 0.03, K.G((0, rim - 0.34, 0)), T("iron", "dark"), seg=22)  # an iron band round its belly
	K.blk((0, rim + 0.02, r + 0.06), (0.16, 0.07, 0.2), clay, bevel=0.02)   # the pouring spout (front, +z)
	hot = kit.mat("fire_core", 0.0, rough=0.4, glow=3.0)
	melt = S.boulder((0, rim - 0.08, 0), r - 0.05, 0.05, r - 0.05, m=hot, floor=-10.0)   # the molten metal, brim-full
	melt["role"] = "glow"
	for (x, z, s) in ((0.12, -0.1, 0.11), (-0.15, 0.12, 0.09), (0.05, 0.2, 0.07)):   # cooling crust floating on it
		kit.gem(K.G((x, rim - 0.04, z)), (s, s, s * 0.35), kit.mat("charcoal", 0.1, rough=0.9), seed=int(s * 100))
	for sx in (-1, 1):   # the bail: two iron straps from pins on its sides up to the bar
		kit.cylinder(0.04, 0.1, K.G((sx * (r + 0.04), rim - 0.12, 0)), T("iron", "dark"), rot=(0, 90, 0), verts=8)
		iron((sx * (r + 0.07), (rim - 0.16 + bar_y + 0.03) / 2, 0), (0.035, bar_y + 0.03 - rim + 0.16, 0.055), "a")
	iron((0, bar_y, 0), (2 * (r + 0.09), 0.06, 0.07), "dark")   # the bar across the top
	swing = meshes() - s0
	c0 = meshes()
	# the clue: a scorched stripe across the bridge under its path, and cold splashes of metal (1 cm up)
	n = 18
	verts, faces = [], []
	for i in range(n + 1):
		z = -2.0 + 4.0 * i / n
		w = 0.55 + J(0.08)
		verts += [(-w, 0.01, z), (w, 0.01, z)]
	for i in range(n):
		a = 2 * i
		faces.append((a, a + 2, a + 3, a + 1))
	sc = K.mesh(verts, faces, kit.mat("charcoal", 0.25, rough=0.95))
	K.fix_normals(sc)
	for (x, z, s) in ((0.3, -1.2, 0.12), (-0.25, 0.4, 0.15), (0.1, 1.5, 0.1), (-0.4, -0.5, 0.09)):
		S.boulder((x, 0.02, z), s, 0.012, s * 0.8, m=T("iron", "b"), floor=0.011)["role"] = "slag"
	scrape = meshes() - c0
	return {"frame": frame, "swing": swing, "scrape": scrape}


def loft(rings, m, caps=True):
	"""A solid through rings of points (game coords, each ring the same count, going round the same way), flat shaded."""
	n = len(rings[0])
	verts = [p for r in rings for p in r]
	faces = []
	for i in range(len(rings) - 1):
		for k in range(n):
			a, b = i * n + k, i * n + (k + 1) % n
			faces.append((a, b, b + n, a + n))
	if caps:
		faces.append(tuple(reversed(range(n))))
		faces.append(tuple(range((len(rings) - 1) * n, len(rings) * n)))
	return S._flat(K.mesh(verts, faces, m))


def _cut_rect(y, hx, z0, z1, ch, jit=0.006):
	"""A rectangle (half width hx, from z0 to z1) with chamfered corners (ch), at height y, a little hand wobble."""
	pts = [(-hx + ch, z0), (hx - ch, z0), (hx, z0 + ch), (hx, z1 - ch), (hx - ch, z1), (-hx + ch, z1), (-hx, z1 - ch), (-hx, z0 + ch)]
	return [(x + J(jit), y + J(jit * 0.5), z + J(jit)) for x, z in pts]


def smith_anvil(y0, s=1.0, zc=0.0):
	"""A proper smith's anvil standing on y0, horn toward +z (F1058, Dec 2: the old one was boxes and a cone):
	splayed feet, a narrow waist, a body flaring up into a long face with an overhanging heel (the hardy tool stuck
	in it), a lower step, and a horn that tapers in a curve. Returns its face top (y)."""
	m = T("iron", "dark")
	sec = [  # (height, half width, back z, front z, chamfer): feet, waist, flare, face
		(0.0, 0.29, -0.36, 0.36, 0.08), (0.07, 0.27, -0.33, 0.33, 0.07), (0.12, 0.2, -0.24, 0.24, 0.05),
		(0.17, 0.14, -0.17, 0.17, 0.035), (0.27, 0.13, -0.17, 0.18, 0.035), (0.36, 0.17, -0.3, 0.27, 0.04),
		(0.43, 0.19, -0.44, 0.33, 0.035), (0.5, 0.19, -0.45, 0.33, 0.03)]
	loft([_cut_rect(y0 + h * s, hx * s, zc + a * s, zc + b * s, c * s) for h, hx, a, b, c in sec], m)
	for sx in (-1, 1):   # the four splayed feet, poking out at the corners
		for sz in (-1, 1):
			K.blk((sx * 0.22 * s, y0 + 0.035 * s, zc + sz * 0.3 * s), (0.16 * s, 0.07 * s, 0.2 * s), m, bevel=0.012,
				ry=sx * sz * 35)
	top = y0 + 0.5 * s
	face = K.blk((0, top - 0.025 * s + 0.013, zc - 0.06 * s), (0.36 * s, 0.05 * s, 0.76 * s),
		T("silver", "b"), bevel=0.012)
	face["role"] = "iron"   # the worn bright face
	# the step: a little lower, in front of the face
	K.blk((0, top - 0.06 * s, zc + 0.37 * s), (0.22 * s, 0.1 * s, 0.12 * s), m, bevel=0.01)
	# the horn: oval rings shrinking in a curve, the tip a little up, its top under the step's
	rings = []
	for i in range(7):
		t = i / 6
		r = 0.1 * s * (1 - t) ** 0.75 + 0.008 * s
		cy = top - 0.115 * s - 0.03 * s * t + 0.05 * s * t * t
		cz = zc + (0.4 + 0.42 * t) * s
		rings.append([(math.cos(a) * r * 1.05, cy + math.sin(a) * r * 0.95, cz) for a in
			(2 * math.pi * k / 10 for k in range(10))])
	horn = loft([[(p[0], p[1], p[2]) for p in r] for r in rings], m)
	# the hardy tool stuck in the heel's square hole (a chisel edge up), and a red-hot bar left on the face
	K.blk((0, top + 0.05 * s, zc - 0.36 * s), (0.05 * s, 0.1 * s, 0.05 * s), T("iron", "a"), bevel=0.006)
	K.blk((0, top + 0.115 * s, zc - 0.36 * s), (0.09 * s, 0.035 * s, 0.025 * s), T("iron", "b"), bevel=0.006)
	bar = K.blk((0.02 * s, top + 0.02 * s, zc + 0.02 * s), (0.04 * s, 0.03 * s, 0.34 * s),
		kit.mat("ember", 0.05, rough=0.5, glow=2.4), bevel=0.006, ry=12)
	bar["role"] = "glow"
	return top


def trap_roll_anvil():
	"""Emberdeep's rolling anvil (F1058, Dec 2: owner wanted a new model, not 'an anvil on a cart'): a giant smith's
	anvil on a low forged iron sled. The sled's side skirts hide the four small iron wheels (only their bottoms show),
	iron bands, rivets and a big pushing ring at the back. Parts: "body", "wheel0..3" (radius 0.15, spin round x;
	the game rolls it along z, MineTraps "cart")."""
	b0 = meshes()
	y0, y1 = 0.2, 0.44           # the sled block
	hx, hz = 0.58, 0.82
	loft([_cut_rect(y0, hx - 0.03, -hz + 0.05, hz - 0.05, 0.06), _cut_rect(y0 + 0.05, hx, -hz, hz, 0.07),
		_cut_rect(y1 - 0.04, hx, -hz, hz, 0.07), _cut_rect(y1, hx - 0.03, -hz + 0.03, hz - 0.03, 0.06)], T("iron", "a"))
	# the deck plate over it, wider: its edges hang over the wheels, the skirts hang from them
	px = ANVIL_GAUGE + 0.13
	loft([_cut_rect(y1 - 0.02, px, -hz - 0.04, hz + 0.04, 0.09), _cut_rect(y1 + 0.06, px, -hz - 0.04, hz + 0.04, 0.09),
		_cut_rect(y1 + 0.08, px - 0.02, -hz - 0.02, hz + 0.02, 0.08)], T("iron", "dark"))
	for sx in (-1, 1):
		# the skirt: a thick iron plate down the side, cut away at the bottom so the wheels' bottoms show
		x = sx * (ANVIL_GAUGE + 0.09)
		pts = [(-hz + 0.02, y1), (hz - 0.02, y1), (hz - 0.04, 0.1), (0.77, 0.1), (0.73, 0.2), (0.37, 0.2), (0.33, 0.1),
			(-0.33, 0.1), (-0.37, 0.2), (-0.73, 0.2), (-0.77, 0.1), (-hz + 0.04, 0.1)]
		pts = [(z + J(0.006), y + J(0.004)) for z, y in pts]   # (the arches over the wheels)
		loft([[(x - 0.025, y, z) for z, y in pts], [(x + 0.025, y, z) for z, y in pts]], T("iron", "dark"))
		for z in (-0.68, -0.4, 0.4, 0.68):
			rivet((x + sx * 0.03, y1 - 0.05, z), 0.02)
		for z in (-0.55, 0.55):   # the axle caps on the skirt
			kit.cylinder(0.055, 0.04, K.G((x + sx * 0.035, 0.15, z)), T("iron", "b"), rot=(0, 90, 0), verts=8, bevel=0.006)
	for sz in (-1, 1):   # the axles right across, inside the sled
		kit.cylinder(0.035, 2 * ANVIL_GAUGE + 0.16, K.G((0.0, 0.15, sz * 0.55)), T("iron", "dark"), rot=(0, 90, 0), verts=10)
	for z in (-0.5, 0.0, 0.5):   # iron bands round the sled block
		K.blk((0, (y0 + y1) / 2, z), (2 * hx + 0.04, y1 - y0 - 0.02, 0.07), T("bronze", "a"), bevel=0.008)
	# the pushing ring at the back: a thick eye and ring
	iron((0, y1 - 0.1, -hz - 0.06), (0.16, 0.12, 0.14), "dark", bevel=0.012)
	kit.ring(0.14, 0.03, K.G((0, y1 - 0.2, -hz - 0.15)), T("bronze", "b"), rot=(0, 90, 0), seg=14)
	# the anvil, held down at both ends by iron straps bolted into the deck
	top = smith_anvil(y1 + 0.075, 1.9, -0.12)
	for sz in (-1, 1):
		zz = -0.12 + sz * 0.55
		K.blk((0, y1 + 0.14, zz), (1.22, 0.05, 0.1), T("bronze", "dark"), bevel=0.008)
		for sx in (-1, 1):   # (the bolt heads: wider and taller than the strap's end, no shared faces)
			iron((sx * 0.6, y1 + 0.13, zz), (0.07, 0.12, 0.13), "dark")
			rivet((sx * 0.6, y1 + 0.13, zz + sz * 0.055), 0.018)
	body = meshes() - b0
	groups = {"body": body}
	k = 0
	for z in (-0.55, 0.55):
		for x in (-ANVIL_GAUGE, ANVIL_GAUGE):
			before = meshes()
			kit.cylinder(0.15, 0.08, K.G((x, 0.15, z)), T("iron", "dark"), rot=(0, 90, 0), verts=16, bevel=0.008)
			kit.cylinder(0.07, 0.11, K.G((x, 0.15, z)), T("iron", "a"), rot=(0, 90, 0), verts=10, bevel=0.004)  # the hub
			for s in range(4):
				a = s * math.pi / 4
				K.blk((x + math.copysign(0.043, x), 0.15, z), (0.012, 0.25, 0.03), T("iron", "a"), bevel=0.003, rx=math.degrees(a))
			groups[f"wheel{k}"] = meshes() - before
			k += 1
	return groups


def ember_anvil_ruts():
	for sx in (-1, 1):
		x = sx * ANVIL_GAUGE
		n = 10
		verts, faces = [], []
		for i in range(n + 1):
			z = -1.0 + 2.0 * i / n
			w = 0.07 + J(0.015)
			verts += [(x - w + J(0.01), 0.01, z), (x + w + J(0.01), 0.01, z)]
		for i in range(n):
			a = 2 * i
			faces.append((a, a + 2, a + 3, a + 1))
		o = K.mesh(verts, faces, kit.mat("charcoal", 0.1, rough=0.95))
		K.fix_normals(o)
		for k in range(3):   # bright scratches in the rut (2 mm higher)
			z0 = -0.9 + k * 0.65 + J(0.1)
			K.blk((x + J(0.03), 0.013, z0 + 0.15), (0.012, 0.004, 0.3), T("iron", "b"), bevel=0.0)


def molten_pool():
	"""The surface only (F1060, Dec 2): the game paints it with the moving lava look (src/art/lava.gdshader: crust
	plates, glowing cracks, the heave), which joins the tiles into one sea. A fine grid so the heave can bend it."""
	n = 12
	verts, faces = [], []
	for j in range(n + 1):
		for i in range(n + 1):
			verts.append((-1.0 + 2.0 * i / n, 0.05, -1.0 + 2.0 * j / n))
	for j in range(n):
		for i in range(n):
			a = j * (n + 1) + i
			faces.append((a, a + n + 1, a + n + 2, a + 1))
	o = K.mesh(verts, faces, kit.mat("fire_core", 0.0, rough=0.35, glow=1.5))
	K.fix_normals(o)
	o["role"] = "glow"


def slag_bed():
	"""Slag in the Bellows Walk trough (F1056, Dec 2: owner wanted slag rocks there): big glassy black lumps, some
	basalt-grey, glowing through their cracks, on a bed of crushed slag gravel with a few hot bits."""
	hot = kit.mat("ember", 0.0, rough=0.6, glow=1.8)
	lumps = [(-0.55, -0.5, 0.4), (0.25, -0.62, 0.3), (0.62, -0.05, 0.36), (-0.1, 0.05, 0.44), (-0.68, 0.38, 0.28),
		(0.15, 0.6, 0.38), (0.66, 0.62, 0.24)]
	for i, (x, z, r) in enumerate(lumps):   # the big lumps: lopsided, taller at one end, glassy
		x, z = x + J(0.05), z + J(0.05)
		m = T("basalt", "dark") if i % 3 == 1 else kit.mat("charcoal", K.rng.uniform(-0.04, 0.06), rough=0.28)
		o = S.boulder((x, 0.0, z), r * K.rng.uniform(0.85, 1.1), r * K.rng.uniform(0.55, 0.8), r * K.rng.uniform(0.75, 1.0),
			m=m, floor=0.0)
		o["role"] = "slag"
		# the glowing cracks: a hot core a little smaller than the lump, its own lumps peeking out between the facets
		core = S.boulder((x, 0.0, z), r * 0.86, r * 0.6, r * 0.8, m=hot, floor=0.015)
		turn = Matrix.Translation(K.G((x, 0, z))) @ Matrix.Rotation(math.radians(31), 4, "Z") @ Matrix.Translation(K.G((-x, 0, -z)))
		core.data.transform(turn)   # turned, so none of its facets lies flat against the lump's
		core["role"] = "glow"
	for i in range(22):   # the crushed slag gravel round them, a few still glowing
		a = K.rng.uniform(0, 2 * math.pi)
		x, z = K.rng.uniform(-0.88, 0.88), K.rng.uniform(-0.88, 0.88)
		g = K.rng.uniform(0.06, 0.11)
		m = hot if i % 6 == 0 else kit.mat("charcoal", K.rng.uniform(-0.05, 0.08), rough=0.4)
		o = S.boulder((x, 0.0, z), g, g * 0.6, g * K.rng.uniform(0.7, 1.1), m=m, floor=0.0)
		o["role"] = "glow" if i % 6 == 0 else "slag"



# ================================================================ The Hammerfall Works' Gearmaster (F984 step 4, Dec 1)
#   gear_bolt    a small bronze cog (0.42 m across, 10 teeth) with an iron hub and a glowing amber boss: the gears the
#                Gearmaster throws three at a time (RuneBolt look "gear": it flies flat and spins like a saw blade)
#   gear_roller  a big rusty iron cog (0.9 m across, 12 teeth, one snapped off) with two crossing spokes: the gear he
#                bowls along the floor at you (RuneBolt look "roller": it rolls upright; jump it or step aside)
# Both: the wheel's face toward +-x (it turns round x), centre at the origin. One part: "model".
def cog(r, t, n, rim, tooth, m, broken=()):
	"""A whole cog wheel round Godot x (faces toward +-x, half thickness t), centre at the origin: the rim band and
	its n teeth in one solid (teeth in `broken` are stubs)."""
	seg = n * 2
	rows = (r - rim, r, r + tooth)
	pts, quads = [], []
	for i in range(seg):
		a = 2 * math.pi * i / seg + J(0.01)
		for k, rr in enumerate(rows):
			if k == 2 and (i // 2) in broken:
				rr = r + tooth * 0.3
			pts.append((math.cos(a) * rr, math.sin(a) * rr))
	for i in range(seg):
		k, k2 = 3 * i, 3 * ((i + 1) % seg)
		quads.append((k, k2, k2 + 1, k + 1))            # the rim band
		if i % 2 == 0:
			quads.append((k + 1, k2 + 1, k2 + 2, k + 2))  # a tooth
	used = {}
	for q in quads:
		for e in zip(q, q[1:] + q[:1]):
			key = tuple(sorted(e))
			used[key] = used.get(key, 0) + 1
	keep = sorted({v for q in quads for v in q})
	idx = {v: j for j, v in enumerate(keep)}
	verts = [(-t, pts[v][1], pts[v][0]) for v in keep] + [(t, pts[v][1], pts[v][0]) for v in keep]
	nk = len(keep)
	faces = [tuple(idx[v] for v in reversed(q)) for q in quads] + [tuple(idx[v] + nk for v in q) for q in quads]
	for q in quads:
		for e in zip(q, q[1:] + q[:1]):
			if used[tuple(sorted(e))] == 1:
				i0, i1 = idx[e[0]], idx[e[1]]
				faces.append((i0, i1, i1 + nk, i0 + nk))
	o = K.mesh(verts, faces, m)
	return S._flat(o)


def _spokes(r_in, t, w, m, m2, angles):
	for k, a in enumerate(angles):  # each a bar right across (they cross inside the hub; two thicknesses: no shared face)
		K.blk((0, 0, 0), (t * (1.5 if k % 2 else 1.3), 2 * r_in + 0.02, w), m if k % 2 else m2, bevel=0.004, rx=a)


def gear_bolt():
	r, t = 0.17, 0.022
	cog(r, t, 10, 0.04, 0.04, T("bronze", "a"))
	_spokes(r - 0.04, t, 0.032, T("bronze", "dark"), T("bronze", "b"), (20, 110))
	kit.cylinder(0.048, t * 3.4, K.G((0, 0, 0)), T("iron", "dark"), rot=(0, 90, 0), verts=10, bevel=0.004)   # the hub
	kit.cylinder(0.026, t * 4.4, K.G((0, 0, 0)), kit.mat("fire_core", 0.0, rough=0.4, glow=3.0), rot=(0, 90, 0), verts=8, bevel=0.003)  # the glowing boss


def gear_roller():
	r, t = 0.4, 0.06
	cog(r, t, 12, 0.07, 0.05, T("iron", "dark"), broken=(4,))
	_spokes(r - 0.07, t, 0.07, T("iron", "a"), T("iron", "b"), (35, 125))
	kit.cylinder(0.1, t * 3.0, K.G((0, 0, 0)), T("iron", "dark"), rot=(0, 90, 0), verts=12, bevel=0.008)   # the hub
	kit.cylinder(0.05, t * 3.6, K.G((0, 0, 0)), T("iron", "a"), rot=(0, 90, 0), verts=8, bevel=0.006)    # the axle stub
	for k in range(6):  # rivets round the hub on both faces
		a = 2 * math.pi * k / 6 + 0.3
		for sx in (-1, 1):
			rivet((sx * (t * 1.5 + 0.004), math.cos(a) * 0.075, math.sin(a) * 0.075), r=0.012)


BUILDS = {"trap_swing_anvil": trap_swing_anvil, "trap_swing_anvil_side": lambda: trap_swing_anvil(1.0),
	"trap_pendulum_blade": trap_pendulum_blade,
	"trap_spiked_flail": trap_spiked_flail, "trap_tipping_brazier": trap_tipping_brazier,
	"trap_plank_drop": trap_plank_drop, "trough_gear_teeth": trough_gear_teeth,
	"trap_tipping_brazier_low": trap_tipping_brazier_low, "trap_swing_crucible": trap_swing_crucible,
	"trap_roll_anvil": trap_roll_anvil, "ember_anvil_ruts": ember_anvil_ruts, "molten_pool": molten_pool,
	"slag_bed": slag_bed, "gear_bolt": gear_bolt, "gear_roller": gear_roller}

if __name__ == "__main__":
	for name, fn in BUILDS.items():
		if R.ONLY and name not in R.ONLY:
			continue
		K.rng.seed(sum(map(ord, name)))
		kit.reset()
		groups = fn()
		if R.GREY:
			S.make_grey()
		else:
			S.paint3()
		parts = R.save_parts(name, groups)
		R.pictures(name, parts)
