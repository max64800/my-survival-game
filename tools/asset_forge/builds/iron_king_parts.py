# The Iron King's own parts (F981 step 2, Claude, Nov 28, 2026), on top of his iron plate set.
# Not run alone: copper_plate_armor.py metal=iron runs this file (exec) after the helmet and gauntlets are built,
# in rest pose (arms straight out), with all its names (make, add, rivets, helm_r, CP, ...). Fills KING.
#
#   blender --background --factory-startup --python tools/asset_forge/builds/copper_plate_armor.py --
#       assets/characters/dwarf/armor_ironking_plate.glb metal=iron [review=<pic.png>]
#
# Like the concept (assets/concepts/iron_king/iron_king_v1.png, look A):
#   * crown: a riveted iron circlet sunk into the helmet's dome, tall square spikes rising from it (front tallest).
#   * beard: five long braids of pale-green ghost mist from under the helmet down over the breastplate (1.5 cm
#     off it), each a three-strand plait, threaded with chunky iron rings. Material "ghost_mist" (the game's ghost).
#   * shoulders: three iron lames over each shoulder, laid like roof tiles (the upper lame outside), riveted edges.
#   * cloak: tattered faded-red wool down his back from the shoulders to below the knees, ragged hem, rips.
#   * banner: a red cloth hanging from the belt in front, ragged at the bottom.
# Bones: crown on Head; beard Head -> chest; shoulders copy the breastplate points' bones under them; the cloak
# copies the plate's bones at the top, then spine -> pelvis -> thighs down its length.

KROOT = ROOT
_dg = bpy.context.evaluated_depsgraph_get()


def _bvh(objs):
	P, F, off = [], [], 0
	for o in objs:
		c, f = verts(o)
		P.append(c)
		F += [tuple(i + off for i in q) for q in f]
		off += len(c)
	return BVHTree.FromPolygons([Vector(p) for p in np.vstack(P)], F)


ARMOUR = [o for o in (CP, CB, CR) if o is not None]
ARMOUR_BVH = _bvh(ARMOUR)


def closed_tube(group, C, R, mi=0, nseg=8, squash=1.0, twist=0.0):
	"""A closed tube along centre points C (n x 3) with radii R, capped at both ends (a point at the tip if R ~ 0)."""
	C = np.asarray(C, float)
	n = len(C)
	T = np.gradient(C, axis=0)
	T /= np.linalg.norm(T, axis=1)[:, None]
	ref = np.array([0.0, 1.0, 0.0]) if abs(T[0][1]) < 0.9 else np.array([1.0, 0.0, 0.0])
	N0 = np.cross(T[0], ref)
	N0 /= np.linalg.norm(N0)
	Ns = [N0]
	for i in range(1, n):  # (parallel transport: the tube never twists on its own)
		v = Ns[-1] - T[i] * np.dot(Ns[-1], T[i])
		Ns.append(v / np.linalg.norm(v))
	P = []
	for i in range(n):
		b = np.cross(T[i], Ns[i])
		for k in range(nseg):
			a = 2 * np.pi * k / nseg + twist * i
			P.append(C[i] + R[i] * (np.cos(a) * Ns[i] + squash * np.sin(a) * b))
	F = [(i * nseg + k, i * nseg + (k + 1) % nseg, (i + 1) * nseg + (k + 1) % nseg, (i + 1) * nseg + k)
		for i in range(n - 1) for k in range(nseg)]
	P += [C[0], C[-1]]
	a0, a1 = len(P) - 2, len(P) - 1
	F += [(a0, (k + 1) % nseg, k) for k in range(nseg)]
	F += [(a1, (n - 1) * nseg + k, (n - 1) * nseg + (k + 1) % nseg) for k in range(nseg)]
	P = np.array(P)
	UV = np.stack([np.arctan2(P[:, 0], P[:, 1] + 1e-9) * 0.12 / TILE, P[:, 2] / TILE], -1)
	add(group, P, F, UV, [mi] * len(F))


def ring(group, c, axis, r, w, mi=0, nseg=10, nr=6):
	"""A chunky ring (torus) round axis at c: r = middle radius, w = how thick its metal is."""
	axis = np.asarray(axis, float) / np.linalg.norm(axis)
	t = np.cross(axis, (1.0, 0, 0) if abs(axis[0]) < 0.9 else (0, 1.0, 0))
	t /= np.linalg.norm(t)
	b = np.cross(axis, t)
	P = []
	for k in range(nseg):
		a = 2 * np.pi * k / nseg
		out = np.cos(a) * t + np.sin(a) * b
		for j in range(nr):
			q = 2 * np.pi * j / nr
			P.append(c + out * (r + w * np.cos(q)) + axis * w * 1.3 * np.sin(q))  # (taller than thick: a band)
	F = [(k * nr + j, k * nr + (j + 1) % nr, ((k + 1) % nseg) * nr + (j + 1) % nr, ((k + 1) % nseg) * nr + j)
		for k in range(nseg) for j in range(nr)]
	P = np.array(P)
	add(group, P, F, np.stack([P[:, 0] / TILE, P[:, 2] / TILE], -1), [mi] * len(F))


def on_bone(o, bone):
	for vg in list(o.vertex_groups):
		o.vertex_groups.remove(vg)
	o.vertex_groups.new(name=bone).add(list(range(len(o.data.vertices))), 1.0, "REPLACE")


def copy_bones(o, src, nn=6, fn=None):
	"""Each point takes the averaged bones of the nearest nn points of src (already bound objects). fn(p) may give
	its own {bone: weight} for a point instead (None = copy)."""
	pts, ws = [], []
	for s in src:
		gn = {vg.index: vg.name for vg in s.vertex_groups}
		for v, p in zip(s.data.vertices, verts(s)[0]):
			pts.append(p)
			ws.append({gn[g.group]: g.weight for g in v.groups if g.weight > 0})
	kd = kdtree.KDTree(len(pts))
	for i, p in enumerate(pts):
		kd.insert(Vector(p), i)
	kd.balance()
	for vg in list(o.vertex_groups):
		o.vertex_groups.remove(vg)
	groups = {}
	for i, p in enumerate(verts(o)[0]):
		acc = fn(p) if fn else None
		if acc is None:
			acc = {}
			for _, j, d in kd.find_n(Vector(p), nn):
				for b, w in ws[j].items():
					acc[b] = acc.get(b, 0.0) + w / (d + 0.01)
		top = sorted(acc.items(), key=lambda kv: -kv[1])[:4]
		tot = sum(w for _, w in top) or 1.0
		for b, w in top:
			if b not in groups:
				groups[b] = o.vertex_groups.new(name=b)
			groups[b].add([i], w / tot, "REPLACE")


def front_of_armour(x, z):
	"""How far forward (y, front = -y) his armour reaches at (x, z)."""
	hit = ARMOUR_BVH.ray_cast(Vector((x, -1.0, z)), Vector((0, 1.0, 0)), 2.0)
	return hit[0].y if hit[0] is not None else -0.2


# ================================================================ the crown (Head bone)
CROWN = (1.158, 1.212)  # (the circlet's bottom and top: on the dome, just over the brow band)


phis = np.linspace(-np.pi, np.pi, 97)[:-1]
zc = np.linspace(CROWN[0], CROWN[1], 6)
PZ, ZZc = np.meshgrid(phis, zc)
inner = helm_point(PZ, ZZc, -0.004)  # (its inside sunk 4 mm into the shell: it grows out of the helmet)
outer = helm_point(PZ, ZZc, 0.0)
mid = np.array([0, SC[1], 0])
# the outside stands straight up (a band, not a cap): every row as wide as the bottom row, plus 1.2 cm
rb = np.hypot(outer[0, :, 0], outer[0, :, 1] - SC[1]) + 0.012
outer = np.stack([np.sin(PZ) * rb, SC[1] + np.cos(PZ) * rb, ZZc], -1)
n_p = len(phis)
P = np.vstack([outer.reshape(-1, 3), inner.reshape(-1, 3)])
F, MI = [], []
nz = len(zc)
o2 = nz * n_p
for i in range(nz - 1):
	for j in range(n_p):
		a, b2 = i * n_p + j, i * n_p + (j + 1) % n_p
		F.append((a, b2, b2 + n_p, a + n_p))
		MI.append(1 if i in (0, nz - 2) else 0)  # (tarnished rims top and bottom)
		F.append((o2 + a + n_p, o2 + b2 + n_p, o2 + b2, o2 + a))
		MI.append(1)
for j in range(n_p):  # top and bottom lips
	b2 = (j + 1) % n_p
	t0, t1 = (nz - 1) * n_p + j, (nz - 1) * n_p + b2
	F.append((t0, t1, o2 + t1, o2 + t0))
	F.append((o2 + j, o2 + b2, b2, j))
	MI += [1, 1]
UV = np.stack([np.arctan2(P[:, 0], P[:, 1] - SC[1]) * 0.16 / TILE, P[:, 2] / TILE], -1)
add("king_crown", P, F, UV, MI)
CROWN_R = rb  # (outside radius per angle)
CRIV = []
for k in range(16):
	a = 2 * np.pi * (k + 0.5) / 16
	r = float(np.interp(a - np.pi, phis, CROWN_R, period=2 * np.pi))
	d = np.array([np.sin(a - np.pi), np.cos(a - np.pi), 0])
	CRIV.append((np.array([0, SC[1], (CROWN[0] + CROWN[1]) / 2]) + d * (r + 0.001), d, 0.008))


def spike(phi, h, w, lean=0.06, barb=False):
	"""A tall square spike on the circlet at angle phi (0 = back): its foot sunk 1.5 cm inside the band, a little
	wobble, a diamond cross-section (sharp front edge), leaning out a touch, a sharp tip."""
	r = float(np.interp(phi, phis, CROWN_R, period=2 * np.pi))
	d = np.array([np.sin(phi), np.cos(phi), 0.0])
	t = np.array([np.cos(phi), -np.sin(phi), 0.0])
	z0 = CROWN[0] + 0.012
	n = 12
	C = []
	R = []
	for i in range(n + 1):
		s = i / n
		z = z0 + s * (h + (CROWN[1] - z0))
		C.append(np.array([0, SC[1], z]) + d * (r - 0.012 + lean * s * s) + t * 0.003 * math.sin(s * 5 + phi))
		R.append(w * (1 - s) ** 0.85 + 0.0008)
	C, R = np.array(C), np.array(R)
	ring_pts = []
	for i in range(n + 1):
		q = [(C[i] + d * R[i] * 0.8), (C[i] + t * R[i]), (C[i] - d * R[i] * 0.8), (C[i] - t * R[i])]
		ring_pts += q
	P = np.array(ring_pts)
	F = [(i * 4 + k, i * 4 + (k + 1) % 4, (i + 1) * 4 + (k + 1) % 4, (i + 1) * 4 + k) for i in range(n) for k in range(4)]
	F.append((3, 2, 1, 0))
	F.append((n * 4, n * 4 + 1, n * 4 + 2, n * 4 + 3))
	MI = [0] * len(F)
	add("king_spike", P, F, np.stack([P[:, 0] / TILE + phi, P[:, 2] / TILE], -1), MI)
	if barb:  # (two small side barbs half-way up, like the picture's front spike)
		for sg in (1, -1):
			b0 = C[n // 2] + t * sg * R[n // 2] * 0.6
			Cb = np.array([b0, b0 + t * sg * 0.03 + np.array([0, 0, 0.012]), b0 + t * sg * 0.045 + np.array([0, 0, 0.04])])
			closed_tube("king_spike", Cb, np.array([0.009, 0.006, 0.0008]), nseg=4)


# (owner's pick A: one tall front spike, the rest stepping down toward the back; never all the same)
for phi, h, w, barb in ((np.pi, 0.2, 0.026, True), (np.pi - 0.62, 0.13, 0.021, False), (np.pi + 0.62, 0.13, 0.021, False),
		(np.pi - 1.25, 0.16, 0.022, False), (np.pi + 1.25, 0.16, 0.022, False), (np.pi - 1.9, 0.1, 0.019, False),
		(np.pi + 1.9, 0.1, 0.019, False), (np.pi - 2.55, 0.12, 0.02, False), (np.pi + 2.55, 0.12, 0.02, False)):
	spike(((phi + np.pi) % (2 * np.pi)) - np.pi, h, w, barb=barb)
KC = make("armor_head_crown", "king_crown", [M_HAM, M_POL], thick=0, outward=lambda c: c - np.array([0, SC[1], c[2]]))
KS = make("armor_head_crownspike", "king_spike", [M_HAM, M_POL], thick=0)
KCR = rivets("armor_head_crownrivet", CRIV)
for o in (KC, KS, KCR):
	on_bone(o, "Head")
	KING.append(o)
log("crown", len(KC.data.polygons), "spikes", len(KS.data.polygons))

# ================================================================ the mist beard (Head -> chest)
M_MIST = material("ghost_mist", (0.1, 0.3, 0.19), 0.0, 0.9)
_b = M_MIST.node_tree.nodes["Principled BSDF"]
_b.inputs["Emission Color"].default_value = (0.55, 1.0, 0.72, 1)
_b.inputs["Emission Strength"].default_value = 0.3
BEARD_TOP = 1.0  # (starts up inside the helmet, so its root is never seen)
BRING = []  # iron rings: (centre, axis, radius)


def braid(x0, z_end, r0, rings_at):
	"""One braid: a centre line down from under the helmet over the armour, three strands plaited round it."""
	zs_ = np.linspace(BEARD_TOP, z_end, 46)
	s = (BEARD_TOP - zs_) / (BEARD_TOP - z_end)
	R = r0 * (1 - 0.65 * s ** 1.3)  # (thick at the root, thin at the tip)
	xs = x0 * (0.45 + 0.55 * np.clip(s / 0.35, 0, 1)) + 0.008 * np.sin(s * 7 + x0 * 30)
	ys = np.empty_like(zs_)
	helm_front = SC[1] - (RY + H["flare"]) + 0.02  # (inside the helmet's skirt)
	for i, (x, z) in enumerate(zip(xs, zs_)):
		f = front_of_armour(x, z) - 0.015 - R[i] * 1.4
		ys[i] = min(f, helm_front) if z < H["bot"] + 0.01 else helm_front
	for _ in range(6):  # (smooth, but never closer to the plate than above)
		sm = ys.copy()
		sm[1:-1] = (ys[:-2] + ys[1:-1] * 2 + ys[2:]) / 4
		ys = np.minimum(sm, ys)
	C = np.stack([xs, ys, zs_], -1)
	T = np.gradient(C, axis=0)
	T /= np.linalg.norm(T, axis=1)[:, None]
	side = np.array([1.0, 0, 0])
	depth = np.cross(T, side)
	period = 0.075
	L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))])
	for k in range(3):
		a = 2 * np.pi * (L / period + k / 3)
		off = R[:, None] * 0.5 * (np.sin(a)[:, None] * side + 0.5 * np.sin(2 * a)[:, None] * depth)
		closed_tube("king_beard", C + off, R * 0.62, nseg=7, squash=0.8)
	# a soft tuft at the tip (the mist frays out)
	tip = C[-1]
	closed_tube("king_beard", np.array([tip, tip + np.array([0.004, -0.004, -0.03]), tip + np.array([0.0, -0.002, -0.055])]),
		np.array([R[-1] * 0.8, R[-1] * 0.55, 0.001]), nseg=7)
	for z in rings_at:
		i = int(np.argmin(np.abs(zs_ - z)))
		BRING.append((C[i], T[i], R[i] * 1.05 + 0.004))


for x0, z_end, r0, rings_at in ((0.0, 0.42, 0.036, (0.72, 0.55)), (-0.06, 0.5, 0.031, (0.66,)), (0.06, 0.5, 0.031, (0.66,)),
		(-0.115, 0.6, 0.026, (0.74,)), (0.115, 0.6, 0.026, (0.74,))):
	braid(x0, z_end, r0, rings_at)
KB = make("armor_head_beard", "king_beard", [M_MIST], thick=0)
for c, ax, r in BRING:
	ring("king_bring", c, ax, r, 0.0065)
KBR = make("armor_head_beardring", "king_bring", [M_HAM], thick=0)


def beard_bones(p):
	t = float(np.clip((p[2] - 0.86) / 0.1, 0, 1))  # (the root turns with his head, the braids lie on his chest)
	return {"Head": t, "spine_03": 1 - t} if 0 < t < 1 else ({"Head": 1.0} if t >= 1 else {"spine_03": 1.0})


for o in (KB, KBR):
	copy_bones(o, [], fn=beard_bones)
	KING.append(o)
log("beard", len(KB.data.polygons), "rings", len(BRING))

# ================================================================ the layered shoulders (copy the plate's bones)
SH_OBJS = []
for side in (1, -1):
	A = np.array(bone_pts("upperarm_" + ("l" if side > 0 else "r"))[0])
	built = list(ARMOUR) + ([CS] if CS is not None else [])
	for k, (x0, x1, a0, wide) in enumerate(((0.43, 0.53, 1.7, 0.0), (0.355, 0.455, 1.85, 0.012), (0.27, 0.375, 2.0, 0.024))):
		bv = _bvh(built)
		NU, NA = 18, 44
		us = np.linspace(x0, x1, NU)
		as_ = np.linspace(-a0, a0, NA)  # (round the arm from the back, over the top, to the front)
		D = np.zeros((NU, NA))
		O = np.zeros((NU, NA, 3))
		DIR = np.zeros((NU, NA, 3))
		for i, u in enumerate(us):
			for j, a in enumerate(as_):
				o_ = np.array([side * u, A[1], A[2]])
				dr = np.array([0.0, math.sin(a), math.cos(a)])
				hit = bv.ray_cast(Vector(o_ + dr * 0.5), Vector(-dr), 0.5)
				D[i, j] = (0.5 - hit[3]) if hit[0] is not None else 0.1
				O[i, j], DIR[i, j] = o_, dr
		# rest on the highest bumps: each point at least as far out as its neighbours (stiff), then out 1.3 cm
		Dm = D.copy()
		for _ in range(4):
			Dm = np.maximum(Dm, (np.roll(Dm, 1, 0) + np.roll(Dm, -1, 0) + np.roll(Dm, 1, 1) + np.roll(Dm, -1, 1)) / 4)
		Dm += 0.013 + wide * 0.3
		# a little flare at the lower edge (outer x) and a lip at the arm-side edge
		flare = np.clip((us - x0) / (x1 - x0), 0, 1)[:, None] ** 2 * 0.012
		Pm = O + DIR * (Dm + flare)[..., None]
		F, MI = [], []
		for i in range(NU - 1):
			for j in range(NA - 1):
				a = i * NA + j
				F.append((a, a + 1, a + NA + 1, a + NA) if side > 0 else (a, a + NA, a + NA + 1, a + 1))
				edge = i in (0, NU - 2) or j in (0, NA - 2)
				MI.append(1 if edge else 0)
		P = Pm.reshape(-1, 3)
		UV = np.stack([P[:, 0] / TILE + k * 0.37, np.arctan2(P[:, 1] - A[1], P[:, 2] - A[2]) * 0.14 / TILE], -1)
		g = f"king_sh{k}{'l' if side > 0 else 'r'}"
		add(g, P, F, UV, MI)
		o = make(f"_sh{k}{side}", g, [M_HAM, M_POL], thick=0.0045, bevel=0.0012,
			outward=lambda c, A=A: c - np.array([c[0], A[1], A[2]]))
		built.append(o)
		SH_OBJS.append(o)
		# rivets along the upper edge (neck side)
		RIVETS[g] = [(Pm[0 if side > 0 else 0, j] + DIR[0, j] * 0.003 + np.array([side * 0.012, 0, 0]), DIR[0, j], 0.009)
			for j in range(4, NA - 4, 6)]
		r = rivets(f"_shr{k}{side}", RIVETS[g])
		SH_OBJS.append(r)
for o in SH_OBJS:
	copy_bones(o, [CP])
_shp = [o for o in SH_OBJS if not o.name.startswith("_shr")]
_shr = [o for o in SH_OBJS if o.name.startswith("_shr")]
SH = join(_shp, "armor_chest_shoulder")
SHR = join(_shr, "armor_chest_shoulderrivet")
SH_OBJS = [SH, SHR]
KING += [SH, SHR]
log("shoulders", len(SH.data.polygons))

# ================================================================ cloak + banner (faded red wool)
M_CLOTH = material("king_cloak", (0.36, 0.08, 0.06), 0.0, 0.95, image("kingcloak_col", TEXD / "kingcloak_col.png"))
crng = np.random.default_rng(9811)


def hem_rag(n, base, depth):
	"""A ragged bottom edge: deep and shallow tatters, never even."""
	r = np.zeros(n)
	i = 0
	while i < n:
		w = int(crng.integers(2, 6))
		d = crng.uniform(0.2, 1.0) * depth
		seg = d * np.sin(np.linspace(0, np.pi, w + 2)[1:-1]) ** 0.6
		r[i:i + w] = seg[:len(r[i:i + w])]
		i += w + int(crng.integers(0, 2))
	return base - r


def cloth(group, top, bot, xw_top, xw_bot, surface_y, hem_depth, rips=0, folds=5, fold_amp=0.012, NX=40, NZ=34):
	"""A hanging sheet: rows from top z to bot z, columns across; y from surface_y(x, z) (where it lies)."""
	xs = np.linspace(-1, 1, NX)
	hem = hem_rag(NX, bot, hem_depth)
	P, keep = [], {}
	for i in range(NZ):
		s = i / (NZ - 1)
		for j, u in enumerate(xs):
			z = top + (hem[j] - top) * s
			xw = xw_top + (xw_bot - xw_top) * s
			x = u * xw
			y = surface_y(x, z) + fold_amp * s * np.sin(u * np.pi * folds + 0.7) * (0.5 + 0.5 * s)
			P.append((x, y, z))
	P = np.array(P)
	holes = set()
	for _ in range(rips):  # (rips: a few torn slits up from the hem and small holes)
		j = int(crng.integers(3, NX - 4))
		h = int(crng.integers(3, NZ // 3))
		for i in range(NZ - 1 - h, NZ - 1):
			holes.add((i, j))
	F, MI = [], []
	for i in range(NZ - 1):
		for j in range(NX - 1):
			if (i, j) in holes:
				continue
			a = i * NX + j
			F.append((a, a + NX, a + NX + 1, a + 1))
			MI.append(0)
	UV = np.stack([P[:, 0] / 0.5, P[:, 2] / 0.5], -1)
	add(group, P, F, UV, MI)


BACK_BVH = _bvh(ARMOUR + SH_OBJS)


def back_y(x, z):
	"""Where the cloak hangs behind him: over the back plate and shoulders (1.5 cm off), then straight down."""
	ys_ = []
	for zz in np.linspace(z, min(z + 0.25, 0.95), 6):  # (it can't swing in under a plate above it)
		hit = BACK_BVH.ray_cast(Vector((x, 1.0, zz)), Vector((0, -1.0, 0)), 2.0)
		ys_.append(hit[0].y if hit[0] is not None else 0.12)
	return max(max(ys_) + 0.018, 0.2)


cloth("king_cloak", 0.95, 0.16, 0.27, 0.42, back_y, 0.09, rips=4, folds=4, fold_amp=0.032)  # (round 1: 0.012 hung like a board)
KCL = make("armor_chest_cloak", "king_cloak", [M_CLOTH], thick=0.004, bevel=0.0006)


def front_y(x, z):
	return front_of_armour(x, max(z, 0.5)) - 0.012 if z > 0.48 else front_of_armour(x, 0.5) - 0.012 - (0.48 - z) * 0.15


cloth("king_banner", 0.545, 0.2, 0.075, 0.085, front_y, 0.05, rips=0, folds=2, fold_amp=0.004, NX=12, NZ=20)
KBN = make("armor_chest_banner", "king_banner", [M_CLOTH], thick=0.004, bevel=0.0006)


def cloth_bones(p):
	if p[2] > 0.74:
		return None  # (the top copies the plate's bones: it moves with his shoulders)
	side = "l" if p[0] > 0 else "r"
	if p[2] > 0.5:
		t = (p[2] - 0.5) / 0.24
		return {"spine_02": t, "spine_01": 1 - t + 1e-3}
	t = float(np.clip((0.5 - p[2]) / 0.3, 0, 1))  # (lower down, the legs push it a little as he walks)
	leg = t * 0.35 * min(1.0, abs(p[0]) / 0.12)
	return {"pelvis": 1 - leg, "thigh_" + side: leg + 1e-3}


copy_bones(KCL, [CP], fn=cloth_bones)
copy_bones(KBN, [CP], fn=lambda p: {"pelvis": 1.0} if p[2] < 0.5 else None)
KING += [KCL, KBN]
log("cloak", len(KCL.data.polygons), "banner", len(KBN.data.polygons))
