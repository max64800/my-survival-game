# Forge Golem (F1305, owner Dec 9): a 3 m walking heap of carved stone held together by rusty iron, embers glowing
# between the stones. Reference: assets/concepts/creatures/new_enemies/forge_golem_v2.png.
# Hand-built by script (MODEL-RULES rule 1) with the stone kit (tools/asset_forge/stone_kit.py): every stone is a
# box chopped by flat cuts, a detailed copy is carved (chips, cracks) and baked onto it, then 'hand painted'.
# The fist is the owner-approved test fist (golem_chunk_test.py, Dec 9): knuckle row, fold-under row, finger tips,
# thumb across the front, all trimmed by one shared rounded shell so they read as ONE round fist.
#
# Built in test units (golem 2.0 tall), scaled x1.5 at the end (3 m, two dwarfs tall). Front = -Y, up = +Z,
# golem's left = -X. Moving parts (rigid, no skinning): body, g_head, g_arm_l/r (+ g_fore_l/r at the elbow),
# g_leg_l/r (+ g_shin_l/r at the knee, + g_foot_l/r at the ankle).
# The right arm and leg are mirror copies of the left ones (same picture sheet).
# Materials: one per part group (golem_body/head/arm/leg: albedo + normal + ember emission), "glow_ember" = the core
# seen between the stones, "eye" = the eyes (the game makes them flash).
# No shimmer (rule 2): stones that share a rounded shell are trimmed at different depths (>= 1.2 cm apart);
# the script checks for faces lying in the same place and prints SHIMMER lines.
#
#   blender -b -P tools/asset_forge/builds/monster_forge_golem.py -- [out.glb] [preview.png] [sil]
#   (sil = quick shape check: plain stones, no carving or baking)
import math
import os
import tempfile
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import bpy  # noqa: E402
import bmesh  # noqa: E402
import creature_kit as ck  # noqa: E402
import stone_kit as sk  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

MODELS = ["forge_golem_v0"]
S = 1.5  # test units -> metres
GAME = Path(__file__).resolve().parents[3]


def _lin(c):
	return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c)


# ------------------------------------------------------------------ surface helpers
def bvh_of(objs):
	vs, fs = [], []
	for ob in objs:
		mw = ob.matrix_world
		base = len(vs)
		vs += [mw @ v.co for v in ob.data.vertices]
		fs += [[base + i for i in p.vertices] for p in ob.data.polygons]
	return BVHTree.FromPolygons(vs, fs)


def on_surface(bvh, P, centre, lift=0.01):
	"""Drop a point onto the stones: cast from far outside towards `centre` through P."""
	d = (Vector(P) - Vector(centre)).normalized()
	start = Vector(centre) + d * 3.0
	hit, n, _, _ = bvh.ray_cast(start, -d)
	if hit is None:
		return Vector(P), d
	return hit + n * lift, n


# ------------------------------------------------------------------ parts
FX = (-0.213, -0.071, 0.071, 0.206)
FW = (0.138, 0.138, 0.136, 0.126)


def build_arm():
	"""The left arm (-X): fist, forearm with iron band, upper arm, shoulder boulder with an iron pauldron strap."""
	O, A = Vector((-1.17, -0.14, 0.50)), 1.3  # the test fist, made 1.3x bigger
	AF = 1.12  # owner (Dec 9): the fists were too big; the fist stones shrink, the forearm keeps its size
	BACK = 0.14  # owner (Dec 9): the fist sat too far forward of the forearm; the fist stones move back under it

	def at(x, y, z, fist=True):  # fist-test coordinates, mirrored so the thumb is on the inner (+X) side
		a = AF if fist else A
		return (O.x - a * x, O.y + a * y + (BACK if fist else 0.0), O.z + a * z)

	def mr(r):
		return (r[0], -r[1], -r[2])

	env_c, env_r = at(0.0, -0.01, -0.01), tuple(AF * r for r in (0.315, 0.26, 0.245))
	parts = [  # name, seed, size, centre (test), cracks, rot, round, shell inset
		("palm", 11, (0.56, 0.30, 0.46), (0.0, 0.065, 0.01), 2, (0, 0, 0), 0.6, (0.036, 0.95)),
		("thumb_a", 25, (0.15, 0.20, 0.18), (-0.30, -0.09, -0.07), 1, (20, 0, 0), 0.7, None),
		("thumb_b", 26, (0.27, 0.13, 0.12), (-0.10, -0.272, -0.125), 1, (15, 0, -8), 0.8, None),
		("fore_a", 27, (0.20, 0.30, 0.56), (-0.094, 0.06, 0.47), 1, (0, 0, 0), 0.3, None),
		("fore_b", 28, (0.19, 0.29, 0.54), (0.098, 0.07, 0.452), 1, (0, 0, 0), 0.3, None),
		# owner (Dec 9, round 10): "lines are too straight, especially legs and arms" -> a swelling stone on the
		# outside of the forearm and a smaller one up the inside break the two straight forearm stones
		("fore_c", 29, (0.13, 0.27, 0.34), (0.185, 0.05, 0.56), 1, (0, 12, -6), 0.8, None),
		("fore_d", 30, (0.11, 0.22, 0.24), (-0.175, 0.09, 0.64), 0, (0, -10, 8), 0.85, None)]
	for i, (x, w) in enumerate(zip(FX, FW)):
		dz = 0.015 if i == 3 else 0.0
		parts += [("knuck%d" % i, 31 + i, (w, 0.22, 0.21), (x, -0.16, 0.05 + dz), i % 2, (-6, 0, 0), 0.8, -0.022),
		          ("fold%d" % i, 41 + i, (w * 0.96, 0.21, 0.17), (x, -0.13, -0.135 + dz), 0, (28, 0, 0), 0.9, 0.012),
		          ("tip%d" % i, 51 + i, (w * 0.88, 0.17, 0.12), (x, -0.01, -0.24 + dz), 0, (10, 0, 0), 0.9, 0.024)]
	lows = {}
	for nm, sd, sz, c, ncr, rt, rd, ei in parts:
		ei = None if ei is None else (ei if isinstance(ei, tuple) else (ei,))
		env = None if ei is None else (env_c, env_r, AF * ei[0]) + ei[1:]
		lows[nm] = sk.stone("arm_" + nm, sd, tuple((A if nm.startswith("fore") else AF) * x for x in sz), at(*c, fist=not nm.startswith("fore")),
		                    cracks=ncr, rot=mr(rt), round_=rd,
		                    env=env)
	lows["band"] = sk.ring_band("arm_band", 61, [lows["palm"], lows["fore_a"], lows["fore_b"]],
	                            O.z + A * 0.235, A * 0.17, (O.x, O.y + A * 0.065))  # sits right on the fist
	# upper arm and shoulder
	lows["elbow"] = sk.stone("arm_elbow", 72, (0.46, 0.50, 0.34), (-1.12, 0.04, 1.18), cracks=1, round_=0.5,
	                         rot=(0, -10, 0))
	# shoulder (owner, Dec 9, round 7, with a drawing: "replace the shoulder WITH the armour, don't attach it on top"):
	# no round shoulder stone any more. The whole shoulder is ONE solid stone pauldron block: flat underneath, flat
	# against the body, a big rounded corner over the top and outside, like a quarter of a squared-off ball. The
	# upper arm hangs out from under its flat bottom. A thick iron rim with rivets runs round the lower edge.
	# (round 8, owner: "it's still stone, it shouldn't be perfect, but keep the shape"): the same quarter-round
	# shoulder, now built from chunky carved stones that share one rounded outline (like the chest): a tall
	# stone along the body side and three big stones over the top and outside, front to back. A rounded link
	# stone sinks into the top of the chest so the shoulder joins the body, and a second iron band runs over
	# the top along the body side, as well as the riveted rim round the bottom.
	SC, SR = (-0.60, 0.02, 1.30), (0.94, 0.58, 0.76)  # the shared outline: a bit boxier than the old block
	senv = lambda ins: (SC, SR, ins, 1.0)
	sh = [("arm_shoulder", 73, (0.30, 1.04, 0.66), (-0.74, 0.02, 1.62), (0, 0, 0), 0.0),
	      ("arm_sh_top_f", 75, (0.66, 0.40, 0.70), (-1.14, -0.32, 1.64), (0, 4, -3), 0.02),
	      ("arm_sh_top_m", 76, (0.66, 0.38, 0.72), (-1.16, 0.03, 1.65), (2, -3, 2), 0.0),
	      ("arm_sh_top_b", 77, (0.66, 0.40, 0.70), (-1.14, 0.37, 1.64), (-3, 3, 3), 0.025)]
	shs = [sk.stone(nm, sd, sz, c, cracks=1, chips=1.0, rot=rt, round_=0.75 if nm == "arm_shoulder" else 0.35,
	                env=senv(ins)) for nm, sd, sz, c, rt, ins in sh]  # round 13: the body-side stone is rounded
	for o in shs:
		lows[o.name] = o
	# owner (Dec 9, round 10, circled): the flat underside of the rim was "ruining the aesthetic" -> three round
	# stones tuck up into it at the back, front and outside, sloping down into the arm, so the shelf curves away
	for nm, sd, sz, c, rt in (("arm_sh_under_b", 81, (0.50, 0.50, 0.30), (-1.16, 0.26, 1.17), (24, 0, 4)),
	                          ("arm_sh_under_f", 82, (0.46, 0.36, 0.28), (-1.15, -0.36, 1.18), (-22, 0, -5)),
	                          ("arm_sh_under_o", 83, (0.24, 0.52, 0.28), (-1.38, -0.04, 1.17), (3, 20, 0))):
		lows[nm] = sk.stone(nm, sd, sz, c, cracks=1, round_=0.7, rot=rt)
	# round 13 (owner, again circled with the arms up): the middle and body side of that underside were still a
	# flat shelf -> one more big round stone bulges down from the middle and inner half
	lows["sh_under_m"] = sk.stone("arm_sh_under_m", 85, (0.58, 0.74, 0.28), (-0.86, 0.02, 1.21), cracks=1,
	                              round_=0.85, rot=(0, -8, 0))
	# owner (Dec 9, round 12, circled with the arms raised for the slam): the body side of the shoulder (the flat
	# cut of the rim and stones that rests against the chest) showed as a flat slab -> a big round stone covers
	# that whole side and turns with the arm; at rest it is tucked into the chest
	lows["sh_inner"] = sk.stone("arm_sh_inner", 84, (0.38, 1.22, 0.60), (-0.64, 0.02, 1.41), cracks=1,
	                            round_=0.85, rot=(3, 10, 0))
	lows["sh_link"] = sk.stone("arm_sh_link", 78, (0.40, 0.74, 0.40), (-0.52, 0.04, 1.62), cracks=1,
	                           round_=0.7, rot=(0, -18, 0))
	lows["sh_rim"] = sk.stone("arm_sh_rim", 74, (0.4, 0.4, 0.3), (-0.60, 0.02, 1.30), cracks=0, chips=0.3,
	                          pal=sk.IRON, build=pauldron_block(Vector((0.93, 0.60, 0.66)), 0.03, 0.15, 2.8, False),
	                          dents=40)
	# the band over the top along the body side: front rim -> over the top -> back rim
	bvh = bvh_of(shs)
	pts, nors = [], []
	for k in range(13):
		a_ = math.radians(-80 + 160 * k / 12)
		P, n = on_surface(bvh, (-0.80, 0.02 + 0.6 * math.sin(a_), 1.36 + 0.7 * math.cos(a_)), (-0.80, 0.02, 1.36))
		pts.append(P)
		nors.append(n)
	lows["sh_band"] = sk.surface_strap("arm_sh_band", 79, pts, nors, 0.16, bvh, thick=0.045, rivet_every=3)
	return list(lows.values())


def pauldron_block(R, IN, TOP, NEXP, BODY):
	"""A closed quarter of a squared-off ball (build units), centred on the shoulder's inner-bottom corner C:
	everything on the body side of C (x > C.x + IN) and below C (z < C.z - IN) is pressed flat. TOP > 0 also cuts
	it off at C.z + TOP, which makes the thick rim band round the bottom edge (IN pushes the rim's flat faces 3 cm
	past the block's, so no two faces lie in the same place). The rim gets rivets round its outside."""
	C = Vector((-0.60, 0.02, 1.30))
	NU, NV = 56, 28

	def surf(d):
		k = (abs(d.x / R.x) ** NEXP + abs(d.y / R.y) ** NEXP + abs(d.z / R.z) ** NEXP) ** (1.0 / NEXP)
		return 1.0 / k

	def build(rnd):
		bm = bmesh.new()
		rows, rivets = [], []
		for i in range(NV + 1):
			t = math.pi * i / NV
			row = []
			for j in range(NU):
				ph = 2 * math.pi * j / NU
				d = Vector((math.sin(t) * math.cos(ph), math.sin(t) * math.sin(ph), math.cos(t)))
				r = surf(d) * (1.0 + (rnd.uniform(-0.012, 0.012) if BODY else 0.0))
				P = C + d * r
				P.x = min(P.x, C.x + IN)
				P.z = max(P.z, C.z - IN)
				if TOP:
					P.z = min(P.z, C.z + TOP)
					if not BODY and i == NV // 2 + 1 and j % 3 == 0 and P.x < C.x - 0.12:
						rivets.append((Vector((P.x, P.y, C.z + TOP * 0.45)), Vector((d.x, d.y, 0)).normalized()))
					if not BODY:  # owner (Dec 9, round 12): the rim's flat end showed when the arm rose -> it narrows
						t_ = min(1.0, max(0.0, (P.x - (C.x - 0.14)) / (0.14 + IN)))  # and thins into the inner stone
						k_ = t_ * t_ * (3 - 2 * t_)
						P.y = C.y + (P.y - C.y) * (1.0 - 0.32 * k_)
						mz = C.z + (TOP - IN) * 0.5
						P.z = mz + (P.z - mz) * (1.0 - 0.45 * k_)
				row.append(bm.verts.new(P))
			rows.append(row)
		for i in range(NV):
			for j in range(NU):
				k = (j + 1) % NU
				bm.faces.new((rows[i][j], rows[i + 1][j], rows[i + 1][k], rows[i][k]))
		bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.004)
		bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=0.004)
		bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
		for P, n in rivets:
			sk._rivet(bm, P + n * 0.005, n, 0.04)
		return bm
	return build


def sk_dir_hit(bvh, C, d, lift=0.01):
	hit, n, _, _ = bvh.ray_cast(C + d * 3.0, -d)
	if hit is None:
		return C + d * 0.3, d
	return hit + n * lift, n


TORSO_C, TORSO_R = (0.0, 0.04, 1.12), (0.68, 0.52, 0.68)
K0, KS = Vector((0.0, 0.0, 1.05)), Vector((1.17, 1.24, 1.10))  # the first layout, stretched to the concept


def build_torso():
	env = lambda ins: (TORSO_C, TORSO_R, ins, 1.0)
	spec = [  # name, seed, size, centre, cracks, round, inset
		("pec_l", 101, (0.46, 0.50, 0.44), (-0.24, -0.20, 1.29), 2, 0.5, 0.0),
		("pec_r", 102, (0.46, 0.50, 0.44), (0.24, -0.20, 1.29), 1, 0.5, 0.013),
		("belly_l", 103, (0.34, 0.50, 0.38), (-0.30, -0.19, 0.93), 1, 0.5, 0.026),
		("belly_m", 104, (0.36, 0.50, 0.40), (0.0, -0.21, 0.93), 2, 0.5, 0.0),
		("belly_r", 105, (0.34, 0.50, 0.38), (0.30, -0.19, 0.93), 1, 0.5, 0.039),
		("hip_l", 106, (0.40, 0.50, 0.32), (-0.18, -0.10, 0.64), 1, 0.4, 0.013),
		("hip_r", 107, (0.40, 0.50, 0.32), (0.18, -0.10, 0.64), 1, 0.4, 0.039),
		("collar", 108, (0.66, 0.40, 0.24), (0.0, 0.12, 1.58), 1, 0.4, 0.026),
		("back_l", 109, (0.48, 0.41, 0.62), (-0.22, 0.20, 1.18), 1, 0.4, 0.039),
		("back_r", 110, (0.48, 0.41, 0.62), (0.22, 0.20, 1.18), 1, 0.4, 0.0),
		("back_low", 111, (0.62, 0.36, 0.40), (0.0, 0.20, 0.76), 1, 0.4, 0.026),
		("side_l", 112, (0.30, 0.50, 0.52), (-0.45, 0.0, 1.05), 1, 0.4, 0.0),
		("side_r", 113, (0.30, 0.50, 0.52), (0.45, 0.0, 1.05), 1, 0.4, 0.026)]
	C0 = Vector(TORSO_C)
	lows = [sk.stone("body_" + nm, sd, tuple(a * b for a, b in zip(sz, KS)),
	                 tuple(C0 + Matrix.Diagonal(KS) @ (Vector(c) - K0)), cracks=ncr, round_=rd, env=env(ins))
	        for nm, sd, sz, c, ncr, rd, ins in spec]
	bvh = bvh_of(lows)
	C = Vector(TORSO_C)

	def drop(P):
		return on_surface(bvh, P, (C.x, C.y + 0.1, P[2]))

	iron = []
	for i, (x0, x1) in enumerate(((0.56, -0.46), (-0.56, 0.46))):  # chest X: shoulder to the other hip
		pts, nors = [], []
		for k in range(12):
			t = k / 11
			p, n = drop((x0 + (x1 - x0) * t, -0.6, 1.72 + (0.62 - 1.72) * t))
			bump = max(0.0, 1.0 - abs(t - 0.5) / 0.3)
			pts.append(p + n * (0.05 * i * (3 - 2 * bump) * bump * bump))  # the 2nd strap rides over the 1st where they cross
			nors.append(n)
		iron.append(sk.strap("body_strap%d" % i, 121 + i, pts, nors, 0.15, thick=0.04, rivet_r=0.03))
	rp, rn = drop((0.0, -0.6, 1.17))
	ring_c = rp + rn * 0.05
	iron.append(sk.iron_ring("body_ring", 123, ring_c, rn, 0.13, 0.032))
	# a chain hanging from the ring, sagging across to the golem's right hip
	a = ring_c + Vector((0.0, 0.0, -0.13))
	b, bn = drop((-0.46, -0.6, 0.70))
	b = b + bn * 0.02
	ch = []
	for k in range(9):
		t = k / 8
		p = a.lerp(b, t)
		p.z -= 0.16 * math.sin(math.pi * t)
		p.y -= 0.03 * math.sin(math.pi * t)  # hangs a little off the belly
		ch.append(p)
	iron.append(sk.chain("body_chain", 124, ch, link_len=0.09, minor=0.017))
	return lows + iron


def build_head():
	sk_ = [sk.stone("head_skull", 201, (0.44, 0.40, 0.38), (0.0, -0.32, 1.70), cracks=1, round_=0.6),
	       sk.stone("head_brow", 202, (0.48, 0.17, 0.14), (0.0, -0.48, 1.78), cracks=1, round_=0.5, rot=(-12, 0, 0)),
	       sk.stone("head_jaw", 203, (0.38, 0.26, 0.17), (0.0, -0.335, 1.535), cracks=0, round_=0.6)]
	return sk_


def eyes(eye_m, head_lows):
	bvh = bvh_of(head_lows)
	out = []
	for sx in (-1, 1):
		P = Vector((sx * 0.105, -0.3, 1.69))
		hit, n, _, _ = bvh.ray_cast(P + Vector((0, -1.0, 0)), Vector((0, 1, 0)))
		y = hit.y if hit else -0.52
		out.append(sk.blob("eye_%d" % (sx + 1), (sx * 0.105, y + 0.012, 1.69), (0.05, 0.03, 0.035), eye_m))
	return out


UPPER_ARM = ("arm_elbow", "arm_shoulder", "arm_pauldron", "arm_sh_")  # these stay on the upper arm


def build_leg():
	# owner (Dec 9): feet looked loose and red glow showed between body and legs -> every stone overlaps the next:
	# a hip stone tucked up into the body, thigh into hip, shin into thigh, shin sunk into the foot, toes into the foot.
	# owner (Dec 9, round 10): "lines are too straight" -> each stone leans a little its own way, and lumps bulge
	# out of the outside of the thigh and knee and the inside of the calf, so no side is one straight line
	L = [sk.stone("leg_hip", 300, (0.46, 0.50, 0.34), (-0.37, 0.0, 0.70), cracks=1, round_=0.6, rot=(0, -5, 2)),
	     sk.stone("leg_thigh", 301, (0.54, 0.54, 0.38), (-0.43, 0.0, 0.47), cracks=1, round_=0.5, rot=(2, 7, -3)),
	     sk.stone("leg_thigh_o", 304, (0.16, 0.40, 0.26), (-0.71, 0.02, 0.53), cracks=1, round_=0.8, rot=(0, 16, 4)),
	     sk.stone("leg_shin", 302, (0.58, 0.60, 0.32), (-0.45, -0.02, 0.24), cracks=1, round_=0.5, rot=(-2, -6, 3)),
	     sk.stone("leg_shin_knee", 305, (0.17, 0.34, 0.22), (-0.72, -0.05, 0.33), cracks=1, round_=0.85, rot=(0, -14, -5)),
	     sk.stone("leg_shin_calf", 306, (0.14, 0.36, 0.20), (-0.18, 0.03, 0.25), cracks=0, round_=0.85, rot=(0, 12, 6)),
	     sk.stone("leg_foot", 303, (0.64, 0.74, 0.20), (-0.46, -0.08, 0.10), cracks=1, round_=0.4, rot=(0, 0, 4))]
	for i, (dx, w, dy) in enumerate(((-0.195, 0.205, 0.0), (0.0, 0.175, -0.025), (0.19, 0.195, 0.012))):
		L.append(sk.stone("leg_toe%d" % i, 311 + i, (w, 0.20, 0.13), (-0.46 + dx, -0.39 + dy, 0.075),
		                  cracks=0, round_=0.8))
	return L


# owner (Dec 9, round 11, with a drawing): "slim him down by like 20%, don't change the shoulders too much, but the
# waist, the arms, the legs, width-wise". Every stone is already carved and painted, so the finished stones are
# squeezed sideways (x) round their own middle: the body tapers from 80% at the waist to full width at the chest
# (the shoulders stay as they are), each forearm + fist and each leg goes to 80%, and the legs move in under the
# narrower waist (their knee/ankle hinges with them).
SLIM, LEG_IN = 0.80, 0.05


def slim():
	sm = lambda e0, e1, x: (lambda t: t * t * (3 - 2 * t))(min(1.0, max(0.0, (x - e0) / (e1 - e0))))
	for o in bpy.context.scene.objects:
		if o.type != "MESH":
			continue
		part = o.get("part", "")
		sd = -1.0 if not o.name.endswith("_r") else 1.0
		for v in o.data.vertices:
			x, z = v.co.x, v.co.z
			if part == "body":
				v.co.x = x * (SLIM + (1.0 - SLIM) * sm(0.85, 1.40, z))
			elif part.startswith("g_fore_"):
				v.co.x = sd * 1.17 + (x - sd * 1.17) * SLIM
			elif part.startswith(("g_leg_", "g_shin_", "g_foot_")):
				v.co.x = sd * 0.45 + (x - sd * 0.45) * SLIM - sd * LEG_IN
	for sd, sx in (("l", -1), ("r", 1)):
		for nm in ("g_leg_", "g_shin_", "g_foot_"):
			ck._parts[nm + sd] = ck._parts[nm + sd] - Vector((sx * LEG_IN * S, 0, 0))


# ------------------------------------------------------------------ build
def build(out, preview=None, sil=False):
	ck.reset()
	sk.setup(os.path.join(tempfile.gettempdir(), "forge_golem_bake"), gz=(-0.6, 2.0), sil=sil, mirror=("arm_", "leg_"))
	ember = ck.color("glow_ember", _lin((1.0, 0.36, 0.05)), rough=0.5, glow=0.8)
	eye_m = ck.eye_mat(_lin((1.0, 0.55, 0.15)))
	H = lambda *p: tuple(S * x for x in p)

	with ck.part("body", (0, 0, 0)):
		body = build_torso()
		sk.blob("body_core", TORSO_C, tuple(0.85 * r for r in TORSO_R), ember)
	with ck.part("g_head", H(0, -0.16, 1.52)):
		head = build_head()
		eyes(eye_m, head)
	with ck.part("g_arm_l", H(-0.66, 0.02, 1.52)):
		arm = build_arm()
		sk.blob("arm_core", (-1.17, -0.055, 1.10), (0.11, 0.11, 0.2), ember)
	with ck.part("g_leg_l", H(-0.44, 0.0, 0.56)):
		leg = build_leg()
	# every stone exists now, so each sheet can darken the joins with its neighbours
	for tag, lows, res in (("golem_body", body, 2048), ("golem_head", head, 1024), ("golem_arm", arm, 2048),
	                       ("golem_leg", leg, 1024)):
		sk.bake_group(tag, lows, res)
	arm_all = [o for o in bpy.context.scene.objects if o.name.startswith("arm_")]
	with ck.part("g_arm_r", H(0.66, 0.02, 1.52)):
		sk.mirror_copy(arm_all, "_r")
	with ck.part("g_leg_r", H(0.44, 0.0, 0.56)):
		sk.mirror_copy(leg, "_r")
	# owner (Dec 9): the walk had "no knee at all" and the haymakers need a whipping elbow ->
	# each arm gets a forearm piece (forearm, band, fist) hanging on the upper arm at the elbow, and each leg
	# a shin piece (shin, foot, toes) hanging on the thigh at the knee.
	for sd, sx in (("l", -1), ("r", 1)):
		ck._parts["g_fore_" + sd] = Vector(H(sx * 1.12, 0.03, 1.16))
		ck._parents["g_fore_" + sd] = "g_arm_" + sd
		ck._parts["g_shin_" + sd] = Vector(H(sx * 0.45, -0.01, 0.36))
		ck._parents["g_shin_" + sd] = "g_leg_" + sd
		# owner (Dec 9, round 10): "the feet still go under the ground" -> the stiff foot tipped its toes into the
		# floor whenever the knee bent; now the foot (foot + toes) hangs on the shin at an ankle and stays flat
		ck._parts["g_foot_" + sd] = Vector(H(sx * 0.46, -0.04, 0.15))
		ck._parents["g_foot_" + sd] = "g_shin_" + sd
	for o in bpy.context.scene.objects:
		sd = "r" if o.name.endswith("_r") else "l"
		if o.name.startswith("arm_") and not o.name.startswith(UPPER_ARM):
			o["part"] = "g_fore_" + sd
		elif o.name.startswith("leg_shin"):
			o["part"] = "g_shin_" + sd
		elif o.name.startswith(("leg_foot", "leg_toe")):
			o["part"] = "g_foot_" + sd

	slim()
	meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
	for o in meshes:  # test units -> metres
		o.data.transform(Matrix.Scale(S, 4))
	bad = sk.shimmer_check([o for o in meshes if "core" not in o.name])
	for b_ in bad:
		print("SHIMMER", *b_)
	print("SHIMMER_COUNT", len(bad))
	ck.save(out, preview)


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	sil = "sil" in args
	args = [a for a in args if a != "sil"]
	out = args[0] if args else str(GAME / "assets" / "models" / "monsters" / (MODELS[0] + ".glb"))
	build(out, args[1] if len(args) > 1 else None, sil)
