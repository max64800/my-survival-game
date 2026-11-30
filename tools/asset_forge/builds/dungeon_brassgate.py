# The Brassgate Vault (F975 step 4, Nov 30): "grand + brass" polish (owner, Nov 28: brass doors, brass lock faces,
# brass trim, spilled coins).
#   blender --background --factory-startup --python builds/dungeon_brassgate.py -- [id ...]   (none = all)
# Output: assets/models/dungeon/<id>.glb (origin bottom-centre, front faces -Y = the game's +Z).
# Same family as the Brassgate decor (decor_nov21_bv.py): Stonehold greystone, warm worn brass, dark iron.
#  brass_door_ring   a riveted brass frame round a round doorway, on both faces of the wall: chunky brass segments
#                    round the hole (cut flat at the floor), a keystone plate with crossed keys at the top
#  brass_lock_face   a big brass lock plate hung over a guarded door: a stern dwarf face, his mouth the keyhole,
#                    his beard of brass bars, a rivet rim; pins at the back go into the stone (wall-hung)
#  brass_wall_band   brass trim hung high along a grand hall's wall: a rolled-edge strip, rivets, a round scales boss
#  coin_spill        coins spilled across the floor in a fan from a torn leather purse (walked over)
#  coin_trail        a thin trail of dropped coins (walked over)
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from night_stations import B, GAME, J, T, kit, rng  # noqa: E402
from night_materials import sphere, _cm  # noqa: E402
from decor_nov21_a import prism, rod, slim  # noqa: E402
from decor_nov21_b import coin  # noqa: E402
from decor_nov21_th import S, IRON, GOLD, LEA, carve, gline, flat_back  # noqa: E402
from decor_nov21_bv import BRASS, coin_fan, key_emblem, scales_emblem  # noqa: E402

# ================= the door ring =================
# The round doorway at 1.5x (make_brassgate DOOR_SCALE): hole radius 0.78 * 1.5, its centre 0.70 * 1.5 over the
# doorway's foot; the doorway's faces 0.142 * 1.5 = 0.213 from its middle line. The ring stands 1.2 cm off each face.
HOLE_R, HOLE_Z, FACE = 1.17, 1.05, 0.213
RING_IN, RING_OUT, RING_T = 1.2, 1.36, 0.055
NSEG = 13


def _arc_end(r):
	"""The angle (from the top) where a circle of radius r round the hole's centre meets the doorway's foot."""
	return math.acos(-HOLE_Z / r)


def _ring_face(y0, y1):
	"""One face's ring: NSEG chunky brass segments from the foot on one side, over the top, to the other foot."""
	ei, eo = _arc_end(RING_IN), _arc_end(RING_OUT)
	segs = []
	for k in range(NSEG):
		t0, t1 = k / NSEG, (k + 1) / NSEG
		gap = 0.0025   # (each segment 5 mm apart from the next: reads as separate cast pieces, still touching)
		pts = []
		for t, side in ((t0, 1), (t1, -1)):
			ai = -ei + 2 * ei * t + side * gap / RING_IN
			ao = -eo + 2 * eo * t + side * gap / RING_OUT
			pts.append((RING_IN * math.sin(ai), max(0.0, HOLE_Z + RING_IN * math.cos(ai))))
			pts.append((RING_OUT * math.sin(ao), max(0.0, HOLE_Z + RING_OUT * math.cos(ao))))
		quad = [pts[0], pts[1], pts[3], pts[2]]
		segs.append(prism(quad, y0 + J(0.002), y1, BRASS("abc"[k % 3])))
		# a rivet on each segment's face
		tm = (t0 + t1) / 2
		am = -(ei + eo) / 2 + (ei + eo) * tm
		rm = (RING_IN + RING_OUT) / 2
		yr = y0 if y0 < 0 else y1
		kit.rivet((rm * math.sin(am), yr - 0.006 * (1 if y0 < 0 else -1), max(0.06, HOLE_Z + rm * math.cos(am))), BRASS("dark"), r=0.016)
	return segs


def brass_door_ring():
	"""A brass frame round the round doorway, front and back. Origin = the doorway's foot (bottom-centre)."""
	for sgn in (-1, 1):
		y0, y1 = (-FACE - 0.012 - RING_T, -FACE - 0.012) if sgn < 0 else (FACE + 0.012, FACE + 0.012 + RING_T)
		_ring_face(y0, y1)
		# the keystone plate at the top: a bigger brass block standing proud, crossed keys cut in
		yk0, yk1 = (y0 - 0.02, y0 + 0.005) if sgn < 0 else (y1 - 0.005, y1 + 0.02)
		ztop = HOLE_Z + RING_IN - 0.02
		ks = prism([(-0.17, ztop), (0.17, ztop), (0.22, ztop + 0.24), (-0.22, ztop + 0.24)], yk0, yk1, BRASS("b"))
		yf = yk0 if sgn < 0 else yk1
		if sgn < 0:   # (the keys cut into the front keystone; the back one stays plain: the cutters face -y)
			carve(ks, key_emblem(-0.05, ztop + 0.1, 0.17, 35, yf, w=0.012, depth=0.008)
				+ key_emblem(0.05, ztop + 0.1, 0.17, -35, yf, w=0.012, depth=0.008))
		for x in (-0.15, 0.15):
			kit.rivet((x, yf - 0.006 * (1 if sgn < 0 else -1), ztop + 0.2), IRON("dark"), r=0.014)
		# two foot blocks where the ring meets the floor (brass shoes, set into the stone floor)
		for sx in (-1, 1):
			xm = sx * (math.sqrt(RING_IN ** 2 - HOLE_Z ** 2) + math.sqrt(RING_OUT ** 2 - HOLE_Z ** 2)) / 2
			B((0.32, RING_T + 0.03, 0.3), (xm, (y0 + y1) / 2 + sgn * 0.008, 0.15), BRASS("dark"), bevel=0.01)
	slim(small=0.03, fine=0.004, few=0.03)


# ================= the lock face =================
def brass_lock_face():
	"""Hung over a guarded door: a riveted brass plate with a stern dwarf face; the keyhole is his mouth.
	Flat back at y 0 (its pins reach 3 cm further, into the stone), front = -y. Bottom at z 0."""
	W, H, T0 = 0.78, 0.6, 0.05
	cz = H / 2
	# the plate: a chunky 12-sided brass shield, a little taller than wide, slightly uneven
	pts = []
	for i in range(12):
		a = 2 * math.pi * (i + 0.5) / 12
		pts.append((math.sin(a) * W / 2 * (1 + J(0.02)), cz + math.cos(a) * H / 2 * (1 + J(0.02))))
	plate = prism(pts, -T0, 0.0, BRASS("b"))
	# a raised rim of brass bars round it, with rivets
	for i in range(12):
		p0, p1 = pts[i], pts[(i + 1) % 12]
		mx, mz = (p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2
		kit.rivet((mx * 0.9, -T0 - 0.004, cz + (mz - cz) * 0.9), IRON("dark"), r=0.014)
	yf = -T0
	# the face: brow, eyes, nose, moustache, beard (all brass, standing on the plate)
	brow = prism([(-0.25, cz + 0.12), (0.25, cz + 0.12), (0.2, cz + 0.19), (0.0, cz + 0.14), (-0.2, cz + 0.19)], yf - 0.045, yf + 0.004, BRASS("a"))
	for sx in (-1, 1):   # deep eye sockets with dark iron eyes in them
		kit.cylinder(0.055, 0.03, (sx * 0.12, yf - 0.01, cz + 0.07), IRON("dark"), rot=(90, 0, 0), verts=10, bevel=0.004)
		sphere((sx * 0.12, yf - 0.03, cz + 0.07), 0.03, IRON("a"), scale=(1, 0.6, 0.8), seg=10, rings=6)
	kit.taper(0.08, 0.05, 0.13, 0.11, 0.18, (0, yf - 0.025, cz - 0.06), BRASS("a"), bevel=0.01)   # the nose
	for sx in (-1, 1):   # the moustache: two heavy curls over the mouth
		prism([(0.0, cz - 0.07), (sx * 0.2, cz - 0.1), (sx * 0.27, cz - 0.17), (sx * 0.22, cz - 0.14), (sx * 0.04, cz - 0.12)],
			yf - 0.04, yf + 0.004, BRASS("c"))
	# the mouth: a dark recessed iron keyhole plate, the keyhole cut through it
	mouth = kit.cylinder(0.065, 0.02, (0, yf - 0.006, cz - 0.21), IRON("dark"), rot=(90, 0, 0), verts=10, bevel=0.004)
	carve(mouth, gline([(0, cz - 0.19), (0, cz - 0.25)], 0.022, yf - 0.016, 0.012) + gline([(0, cz - 0.185), (0, cz - 0.19)], 0.04, yf - 0.016, 0.012))
	# the beard: five brass bars fanning down from the mouth to a point below the plate's middle
	for k in range(5):
		sx = (k - 2) * 0.07
		x1 = (k - 2) * 0.03
		prism([(sx - 0.03, cz - 0.27), (sx + 0.03, cz - 0.27), (x1 + 0.015, 0.02), (x1 - 0.015, 0.02)],
			yf - 0.03 - 0.004 * (k % 2), yf + 0.004, BRASS("abc"[k % 3]))
	# crossed keys cut into the brow, a rune under each eye
	carve(brow, key_emblem(0, cz + 0.155, 0.08, 90, yf - 0.045, w=0.008, depth=0.006))
	flat_back(0.0)
	for x, z in ((-0.26, cz + 0.16), (0.26, cz + 0.16), (0, 0.06)):   # pins into the stone
		kit.cylinder(0.014, 0.04, (x, 0.018, z), IRON("dark"), rot=(90, 0, 0), verts=8, bevel=0.002)
	slim(small=0.03, fine=0.004, few=0.03)


# ================= the wall band =================
def brass_wall_band():
	"""Brass trim hung high on a grand hall's wall: a strip with rolled edges and rivets, a round scales boss in the
	middle, curled ends. Flat back at y 0 (pins 4 cm further, into the stone). Bottom at z 0."""
	L, Hb, T0 = 1.4, 0.16, 0.03
	B((L, T0, Hb), (0, -T0 / 2, Hb / 2 + 0.02), BRASS("b"), bevel=0.006)
	for z in (0.02 + 0.012, 0.02 + Hb - 0.012):   # the rolled top and bottom edges
		rod((-L / 2 + 0.01, -T0 - 0.004, z), (L / 2 - 0.01, -T0 - 0.004, z), 0.016, BRASS("a"), seg=8)
	for i in range(8):
		x = -L / 2 + 0.11 + i * (L - 0.22) / 7
		if abs(x) < 0.15:
			continue
		kit.rivet((x, -T0 - 0.002, 0.02 + Hb / 2), IRON("dark"), r=0.013)
	# the boss: a round brass plate with the counting guild's scales cut in
	boss = kit.cylinder(0.13, 0.03, (0, -T0 - 0.014, 0.02 + Hb / 2), BRASS("a"), rot=(90, 0, 0), verts=14, bevel=0.006)
	carve(boss, scales_emblem(0, 0.02 + Hb / 2 - 0.02, 0.07, -T0 - 0.029, w=0.01, depth=0.008))
	kit.ring(0.13, 0.012, (0, -T0 - 0.03, 0.02 + Hb / 2), BRASS("dark"), rot=(90, 0, 0), seg=16)
	# the curled ends: a disc and a small knob, like a scroll
	for sx in (-1, 1):
		kit.cylinder(0.05, 0.036, (sx * (L / 2 + 0.02), -0.02, 0.02 + Hb / 2), BRASS("c"), rot=(90, 0, 0), verts=10, bevel=0.006)
		sphere((sx * (L / 2 + 0.02), -0.045, 0.02 + Hb / 2), 0.022, BRASS("dark"), seg=8, rings=5)
	# a small drop under the boss so the band has a bottom point (and z 0 = its lowest point)
	prism([(-0.05, 0.03), (0.05, 0.03), (0.0, 0.0)], -T0 - 0.01, -0.002, BRASS("dark"))
	flat_back(0.0)
	for x in (-0.5, 0.0, 0.5):
		kit.cylinder(0.012, 0.05, (x, 0.024, 0.02 + Hb / 2 + (0.04 if x == 0 else 0)), IRON("dark"), rot=(90, 0, 0), verts=8, bevel=0.002)
	slim(small=0.03, fine=0.004, few=0.03)


# ================= spilled coins =================
def coin_spill():
	"""A torn leather purse lying on the floor, its coins spilled out in a fan (each flat coin a little tilted:
	never two in the same place, rule 2)."""
	# the purse: a soft leather lump lying on its side, its neck tied with a cord, a tear in its side
	p = sphere((-0.38, 0.0, 0.07), 0.1, LEA(), scale=(1.3, 1.0, 0.7), seg=12, rings=8)
	p.rotation_euler = (0, 0, math.radians(15))
	kit.cylinder(0.045, 0.07, (-0.25, -0.03, 0.06), LEA(), rot=(0, 90, 15), verts=8, bevel=0.006)
	kit.ring(0.043, 0.007, (-0.23, -0.035, 0.06), IRON("dark"), rot=(0, 90, 15), seg=10)
	placed = [(x * 0.1 - 0.38, y) for x in (-1, 0, 1) for y in (-0.06, 0.0, 0.06)]   # (none under the purse)
	coin_fan(0.12, 0.0, 0.0, 0.42, 0.34, 46, a0=-1.3, a1=1.3, placed=placed)
	coin_fan(-0.12, 0.0, 0.0, 0.14, 0.12, 8, placed=placed)
	# one coin rolled off and lies on its own a little way off; two short stacks still standing
	coin((0.62, 0.22, 0.0045), GOLD(0.03), tilt=(J(4), J(4), 30))
	from decor_nov21_bv import stack
	for x, y, h in ((0.05, -0.3, 0.04), (0.22, 0.3, 0.025)):
		if all((x - px) ** 2 + (y - py) ** 2 > 0.06 ** 2 for px, py in placed):
			stack(x, y, 0.0, h)
	slim(small=0.03, fine=0.003, few=0.05)


def coin_trail():
	"""A thin trail of coins dropped one by one along the floor (someone ran off with a split bag)."""
	placed = []
	for k in range(22):
		t = k / 21
		x = -0.75 + 1.5 * t
		y = math.sin(t * 5.0) * 0.08
		for _ in range(30):
			px, py = x + rng.uniform(-0.05, 0.05), y + rng.uniform(-0.07, 0.07)
			if all((px - qx) ** 2 + (py - qy) ** 2 > 0.052 ** 2 for qx, qy in placed):
				placed.append((px, py))
				coin((px, py, 0.0045), GOLD(J(0.05)), tilt=(J(4), J(4), rng.uniform(0, 90)))
				break
	slim(small=0.03, fine=0.003, few=0.05)


MODELS = {"brass_door_ring": brass_door_ring, "brass_lock_face": brass_lock_face, "brass_wall_band": brass_wall_band,
	"coin_spill": coin_spill, "coin_trail": coin_trail}

if __name__ == "__main__":
	import bpy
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
			for o in bpy.data.objects:  # parts in plain colours have no UVs; joining into one of them drops every texture
				if o.type == "MESH" and not o.data.uv_layers:
					o.data.uv_layers.new()
			kit.save(str(outdir / f"{name}.glb"), str(jdir / f"{name}.png"), tex_size=256)
			print(f"MODEL_OK {name}")
		except Exception as e:
			import traceback
			traceback.print_exc()
			print(f"MODEL_FAILED {name}: {e!r}")
