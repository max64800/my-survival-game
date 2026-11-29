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


def copy_bones(o, src, nn=6, fn=None, drop=()):
	"""Each point takes the averaged bones of the nearest nn points of src (already bound objects). fn(p) may give
	its own {bone: weight} for a point instead (None = copy); a "copy" key in it mixes that much of the copy back in.
	drop: bone-name starts never copied (the cloak never follows his arms)."""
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
		own = fn(p) if fn else None
		mix = 1.0 if own is None else own.pop("copy", 0.0)
		acc = {}
		if mix > 0.0:
			for _, j, d in kd.find_n(Vector(p), nn):
				for b, w in ws[j].items():
					if not b.startswith(tuple(drop)):
						acc[b] = acc.get(b, 0.0) + w / (d + 0.01)
			tot = sum(acc.values())
			acc = {b: w / tot * mix for b, w in acc.items()} if tot > 0 else {}
			if not acc:
				mix = 0.0
		if own:
			tot = sum(own.values()) or 1.0
			for b, w in own.items():
				acc[b] = acc.get(b, 0.0) + w / tot * (1.0 - mix)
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

# ================================================================ helpers: clean plates laid over what is under them
def _blur(v, sigma, closed):
	"""Smooth a row of numbers (wraps round when closed)."""
	h = 3 * int(sigma + 1)
	k = np.exp(-0.5 * (np.arange(-h, h + 1) / max(sigma, 1e-3)) ** 2)
	k /= k.sum()
	p = np.concatenate([v[-h:], v, v[:h]]) if closed else np.concatenate([np.full(h, v[0]), v, np.full(h, v[-1])])
	return np.convolve(p, k, "valid")


def envelope(bvh, origin, direction, ts, as_, reach=0.5, closed=False, sigma=2.0):
	"""How far out (from origin(t) along direction(a)) the surface under a plate reaches, for each angle a: the most
	over the plate's whole length, smoothed round the angle (Nov 28, owner: "the shoulders have many mistakes": the
	old plates followed every bump point by point and came out lumpy). Never under the highest bump by > 2 cm."""
	D = np.full(len(as_), np.nan)
	for j, a in enumerate(as_):
		for t in ts:
			o_, d_ = np.asarray(origin(t), float), np.asarray(direction(a), float)
			hit = bvh.ray_cast(Vector(o_ + d_ * reach), Vector(-d_), reach)
			if hit[0] is not None:
				D[j] = np.nanmax([D[j], reach - hit[3]])
	if np.all(np.isnan(D)):
		return np.full(len(as_), 0.06)
	good = ~np.isnan(D)
	D = np.interp(np.arange(len(D)), np.flatnonzero(good), D[good])
	m = np.maximum.reduce([np.roll(D, s) for s in range(-2, 3)]) if closed else \
		np.array([D[max(0, j - 2):j + 3].max() for j in range(len(D))])
	S_ = _blur(m, sigma, closed)
	return S_ + min(0.02, max(0.0, float((D - S_).max())))


def plate(group, origin, direction, ts, as_, R, prof=None, uv_off=0.0, trim_rows=(0, -1), trim_cols=(0, -1)):
	"""A sheet: rows along ts, columns round as_, each point origin(t) + direction(a) * (R[a] + prof(t, a)).
	Faces look outward (away from the origin line). Edge faces (trim_rows / trim_cols) get the polished trim."""
	NU, NA = len(ts), len(as_)
	P = np.zeros((NU, NA, 3))
	for i, t in enumerate(ts):
		for j, a in enumerate(as_):
			P[i, j] = np.asarray(origin(t)) + np.asarray(direction(a)) * (R[j] + (prof(t, a) if prof else 0.0))
	F, MI = [], []
	tr = {r % (NU - 1) for r in trim_rows}
	tc = {c % (NA - 1) for c in trim_cols}
	for i in range(NU - 1):
		for j in range(NA - 1):
			a = i * NA + j
			F.append((a, a + NA, a + NA + 1, a + 1))
			MI.append(1 if (i in tr or j in tc) else 0)
	# (face the way out: compare one middle face with its direction)
	i, j = max(0, NU // 2 - 1), NA // 2
	n = np.cross(P[i + 1, j] - P[i, j], P[i, j + 1] - P[i, j])
	if np.dot(n, direction(as_[j])) < 0:
		F = [tuple(reversed(f)) for f in F]
	Pf = P.reshape(-1, 3)
	L = np.cumsum(np.r_[0, np.linalg.norm(np.diff(P[NU // 2], axis=0), axis=1)])  # (round the plate, in metres)
	along = np.cumsum(np.r_[0, np.linalg.norm(np.diff(P[:, NA // 2], axis=0), axis=1)])
	UV = np.stack([np.tile(L, NU) / TILE + uv_off, np.repeat(along, NA) / TILE], -1)
	add(group, Pf, F, UV, MI)
	return P


# ================================================================ the layered shoulders (copy the plate's bones)
# Nov 28 (owner: "many mistakes, worst on the first plate"): three clean plates per side. Each is one smooth curve
# round his arm, the same all along it (no lumps), laid like roof tiles: the big top plate (domed, with a raised
# ridge) over the middle lame, over the bottom lame, each at least 1.2 cm outside the one it covers (no shimmer).
_sdg = bpy.context.evaluated_depsgraph_get()
_SHB = _bvh(list(ARMOUR) + [o for o in (GP, GG) if o is not None])
SH_OBJS = []
for side in (1, -1):
	A = np.array(bone_pts("upperarm_" + ("l" if side > 0 else "r"))[0])
	org = lambda x, A=A, side=side: np.array([side * x, A[1], A[2]])
	dirf = lambda a: np.array([0.0, math.sin(a), math.cos(a)])
	LAMES = ((0.25, 0.43, 1.95), (0.40, 0.49, 1.75), (0.46, 0.55, 1.6))  # (x0, x1, how far round from the top)
	NA = 48
	Rs = [None, None, None]
	for k in (2, 1, 0):  # (bottom lame first: each upper plate is laid over the one under it)
		x0, x1, a0 = LAMES[k]
		as_ = np.linspace(-a0, a0, NA)
		R = envelope(_SHB, org, dirf, np.linspace(x0, x1, 8), as_, sigma=3.0) + 0.016
		if k < 2:  # over the lame below: 1.2 cm outside it (and its flared edge) where they overlap
			b0 = LAMES[k + 1][2]
			below = np.interp(as_, np.linspace(-b0, b0, NA), Rs[k + 1], left=0, right=0) + 0.012 + 0.008
			R = np.maximum(R, below)
		R = _blur(R, 2.0, False)
		Rs[k] = R
		g = f"king_sh{k}{'l' if side > 0 else 'r'}"

		def prof(x, a, k=k, x0=x0, x1=x1):
			t = (x - x0) / (x1 - x0)
			out = 0.008 * t * t  # (the lower edge flares out a little)
			if k == 0:  # (domed + a raised ridge along the top)
				out += 0.012 * math.sin(math.pi * min(1.0, t * 1.15)) + 0.012 * math.exp(-(a / 0.16) ** 2) * (1 - 0.6 * t)
			return out
		ts = np.linspace(x0, x1, 12 if k == 0 else 7)
		P = plate(g, org, dirf, ts, as_, R, prof, uv_off=k * 0.37)
		o = make(f"_sh{k}{side}", g, [M_HAM, M_POL], thick=0.005, bevel=0.0012,
			outward=lambda c, A=A: c - np.array([c[0], A[1], A[2]]))
		SH_OBJS.append(o)
		# rivets: a row along the upper (neck-side) edge; the top plate also gets a row along its lower edge
		rows = [(0, 0.012 * side)] + ([(len(ts) - 1, -0.014 * side)] if k == 0 else [])
		items = []
		for ri, dx in rows:
			for j in range(5, NA - 5, 6):
				nrm = dirf(as_[j])
				items.append((P[ri, j] + np.array([dx, 0, 0]) + nrm * 0.004, nrm, 0.011 if k == 0 else 0.009))
		RIVETS[g] = items
		SH_OBJS.append(rivets(f"_shr{k}{side}", items))
for o in SH_OBJS:
	copy_bones(o, [CP])
_shp = [o for o in SH_OBJS if not o.name.startswith("_shr")]
_shr = [o for o in SH_OBJS if o.name.startswith("_shr")]
SH = join(_shp, "armor_chest_shoulder")
SHR = join(_shr, "armor_chest_shoulderrivet")
SH_OBJS = [SH, SHR]
KING += [SH, SHR]
log("shoulders", len(SH.data.polygons))

# ================================================================ his own iron legs (armor_legs_*) and boots (armor_feet_*)
# Nov 28 (owner: "the pants look wrong": they were the bronze set's, painted). Over each leg: two or three thigh
# lames (roof tiles, the top one tucked under the breastplate's skirt), a domed knee cop with a side wing, a greave
# round the shin over the boot top, and iron sabatons: his boots, 1.2 cm out, with three lames over the toes.
# (The legs replace the bronze set's armor_legs; the boots are the feet piece: the game lifts him onto their soles.)
_lp, _lf, _off = [], [], 0
for n in ("body_pants", "body_shorts", "body_foot_l", "body_foot_r"):
	c_, f_ = verts(BODYM[n], _sdg)
	_lp.append(c_)
	_lf += [tuple(i + _off for i in q) for q in f_]
	_off += len(c_)
_lp = np.vstack(_lp)
_tc, _tf = verts(BODYM["body_torso"], _sdg)
_legskin = [q for q in _tf if _tc[list(q), 2].max() < 0.47 and np.abs(_tc[list(q), 0]).min() > 0.02]
LEG_BVH = BVHTree.FromPolygons([Vector(p) for p in np.vstack([_lp, _tc])],
	_lf + [tuple(i + len(_lp) for i in q) for q in _legskin])
_cpz = verts(CP)[0]
_near = _cpz[(np.abs(_cpz[:, 0]) > 0.06) & (np.abs(_cpz[:, 0]) < 0.26)]
HEM = float(_near[:, 2].min())
log("skirt hem", round(HEM, 3))
LEG_OBJS, LEG_RIV, LEG_RINGS = [], [], {}
for side in (1, -1):
	s_ = "l" if side > 0 else "r"
	hip, knee = bone_pts("thigh_" + s_)
	ankle = bone_pts("calf_" + s_)[1]

	def axis(z, hip=hip, knee=knee, ankle=ankle):
		if z >= knee[2]:
			return hip + (knee - hip) * (hip[2] - z) / (hip[2] - knee[2])
		return knee + (ankle - knee) * (knee[2] - z) / (knee[2] - ankle[2])
	dirl = lambda a, side=side: np.array([side * math.cos(a), math.sin(a), 0.0])  # (a = 0: out to his side; -pi/2 front)
	OPEN = 2.25  # (the inside of the thigh stays open: his legs nearly touch there)
	top, bot = HEM + 0.03, knee[2] + 0.045
	nl = 3 if top - bot > 0.13 else 2
	step = (top - bot) / nl
	lames = [(top - k * step, top - (k + 1) * step - 0.018) for k in range(nl)]  # (each reaches 1.8 cm over the next)
	NA = 44
	as_ = np.linspace(-OPEN, OPEN, NA)
	sk = [ARMOUR_BVH.ray_cast(Vector(axis(HEM + 0.012)), Vector(dirl(a)), 0.4) for a in as_]
	lim = np.array([(h[3] - 0.012) if h[0] is not None else 9.0 for h in sk])  # (the skirt's inside, 1.2 cm in)
	Rl, R_below = {}, None
	for k in reversed(range(nl)):
		z0, z1 = lames[k]
		R = envelope(LEG_BVH, axis, dirl, np.linspace(z1, z0, 6), as_, sigma=2.5) + 0.014
		if R_below is not None:
			R = np.maximum(R, R_below + 0.012 + 0.006)
		R = _blur(R, 2.0, False)
		if k == 0:  # the top lame tucks under the skirt
			log("thigh", s_, "lames", nl, "points pulled in under the skirt", int((R > lim).sum()))
			R = np.minimum(R, lim)
		Rl[k] = R_below = R
	for k in range(nl):
		z0, z1 = lames[k]
		g = f"king_th{k}{s_}"
		P = plate(g, axis, dirl, np.linspace(z0, z1, 6), as_, Rl[k],
			lambda z, a, z0=z0, z1=z1: 0.006 * ((z0 - z) / (z0 - z1)) ** 2, uv_off=0.21 * k)
		LEG_OBJS.append((make(f"_th{k}{side}", g, [M_HAM, M_POL], thick=0.0045, bevel=0.0011,
			outward=lambda c, axis=axis: c - axis(c[2])), "thigh_" + s_))
		if k > 0:  # (the top one's edge is under the skirt)
			items = [(P[0, j] + dirl(as_[j]) * 0.004 + np.array([0, 0, -0.012]), dirl(as_[j]), 0.008) for j in range(4, NA - 4, 7)]
			LEG_RIV.append((rivets(f"_thr{k}{side}", items), "thigh_" + s_))
	LEG_RINGS[s_] = (axis, dirl, as_, Rl, lames)  # (for the padded under-skirt, made with the apron)
	# knee cop: a dome over the front of the knee, with a round wing out to his side
	kz0, kz1 = knee[2] + 0.06, knee[2] - 0.05
	as_k = np.linspace(-2.0, 1.2, 36)  # (from the front-inside, round the outside, to the back-outside)
	Rk = envelope(LEG_BVH, axis, dirl, np.linspace(kz1, kz0, 6), as_k, sigma=2.0) + 0.016

	def kprof(z, a, kz0=kz0, kz1=kz1):
		t = (kz0 - z) / (kz0 - kz1)
		front = math.exp(-((a + math.pi / 2) / 0.7) ** 2)
		wing = math.exp(-((a + 0.1) / 0.45) ** 2)
		return math.sin(math.pi * t) * (0.022 * front + 0.012 * wing)
	g = f"king_kn{s_}"
	P = plate(g, axis, dirl, np.linspace(kz0, kz1, 10), as_k, Rk, kprof)
	kb = {"thigh_" + s_: 0.5, "calf_" + s_: 0.5}
	LEG_OBJS.append((make(f"_kn{side}", g, [M_HAM, M_POL], thick=0.005, bevel=0.0012,
		outward=lambda c, axis=axis: c - axis(c[2])), kb))
	j = int(np.argmin(np.abs(as_k + math.pi / 2)))
	LEG_RIV.append((rivets(f"_knr{side}", [(P[5, j] + dirl(as_k[j]) * 0.026, dirl(as_k[j]), 0.013)]), kb))
	# greave: all round the shin, from under the knee cop down over the boot top, flaring at the bottom
	gz0, gz1 = knee[2] - 0.025, ankle[2] + 0.005
	as_g = np.linspace(-math.pi, math.pi, 49)
	Eg = envelope(LEG_BVH, axis, dirl, np.linspace(gz1 - 0.03, gz0, 8), as_g, closed=True, sigma=2.0)
	Rg = np.maximum(np.minimum(Eg + 0.014, np.interp(as_g, as_k, Rk, left=9, right=9) - 0.012), Eg + 0.009)

	def gprof(z, a, gz0=gz0, gz1=gz1):
		t = (gz0 - z) / (gz0 - gz1)
		return 0.014 * t ** 2 + 0.01 * math.exp(-((a + math.pi / 2) / 0.22) ** 2)  # (flare + a ridge down the shin)
	g = f"king_gr{s_}"
	P = plate(g, axis, dirl, np.linspace(gz0, gz1, 9), as_g, Rg, gprof, trim_cols=())
	LEG_OBJS.append((make(f"_gr{side}", g, [M_HAM, M_POL], thick=0.005, bevel=0.0012,
		outward=lambda c, axis=axis: c - axis(c[2])), "calf_" + s_))
	items = [(P[1, j] + dirl(as_g[j]) * 0.004, dirl(as_g[j]), 0.009) for j in range(2, 48, 6)]
	LEG_RIV.append((rivets(f"_grr{side}", items), "calf_" + s_))
# the sabatons: his own boots (same points, same bones), 1.2 cm out, iron; one smooth toe cap
SAB, TOES = [], []
for s_ in "lr":
	src = BODYM[f"body_foot_{s_}"]
	o = src.copy()
	o.data = src.data.copy()
	bpy.context.scene.collection.objects.link(o)
	for m in list(o.modifiers):
		o.modifiers.remove(m)
	bm = bmesh.new()
	bm.from_mesh(o.data)
	# (round 3, Nov 29, owner: "his feet still need to be adjusted": the dwarf's two toe bumps showed through like a
	# paw; an iron sabaton is one smooth shell over the toes)
	_front = [v for v in bm.verts if (o.matrix_world @ v.co).y < -0.08]
	for _ in range(6):
		bmesh.ops.smooth_vert(bm, verts=_front, factor=0.6, use_axis_x=True, use_axis_y=True, use_axis_z=True)
	bm.normal_update()
	# (pushed out along normals averaged over 1.5 cm: the boot is 40 loose pieces, and each pushed its own way opened
	# pale slits between them, Nov 28 "missing textures inside his boots")
	_kd = kdtree.KDTree(len(bm.verts))
	for v in bm.verts:
		_kd.insert(v.co, v.index)
	_kd.balance()
	_nr = [v.normal.copy() for v in bm.verts]
	_new = []
	for v in bm.verts:
		n_ = sum((_nr[j] for _, j, _d in _kd.find_range(v.co, 0.015)), Vector())
		_new.append(v.co + n_.normalized() * 0.012 if n_.length > 1e-6 else v.co + v.normal * 0.012)
	for v, c in zip(bm.verts, _new):
		v.co = c
	uvl = bm.loops.layers.uv.verify()
	mw = o.matrix_world
	for f in bm.faces:
		for lp in f.loops:
			p = mw @ lp.vert.co
			lp[uvl].uv = ((p.x * 0.7 + p.z * 0.7) / TILE, p.y / TILE)
	bm.to_mesh(o.data)
	bm.free()
	for a in list(o.data.color_attributes):
		o.data.color_attributes.remove(a)
	o.data.materials.clear()
	o.data.materials.append(M_HAM)
	SAB.append(o)
	# (along the boot itself, from over the instep to the toe tip, low inside the boot: the foot bones reach 19 cm past
	# his toes, and the first lames hung out there in the air, Nov 28 "his boots are outside of his feet")
	_bc = np.array([mw @ v.co for v in o.data.vertices])
	_bx = float(bone_pts(f"foot_{s_}")[0][0])
	tip = float(_bc[:, 1].min())
	fh, bt = np.array([_bx, -0.05, 0.025]), np.array([_bx, tip + 0.012, 0.012])
	fwd = unit(bt - fh)
	side_v = unit(np.cross(fwd, (0, 0, 1.0)))
	up_v = unit(np.cross(side_v, fwd))
	sbv = _bvh([o])
	# one smooth iron toe cap over the front of the boot, three rivets along its back edge (round 4, Nov 29, owner's
	# pick: "one smooth iron toe cap"; three lames over the toes still read as bands over a paw)
	org_f = lambda u, fh=fh, bt=bt: fh + (bt - fh) * u
	dirf_ = lambda a, s=side_v, u=up_v: s * math.sin(a) + u * math.cos(a)
	# (on past the tip and rounded shut there: the first cap was an open tube with the boot's toe poking out)
	us_c, as_t = np.concatenate([np.linspace(0.0, 0.85, 8), np.linspace(0.9, 1.16, 6)]), np.linspace(-1.8, 1.8, 26)
	# (measured in short windows along the boot, then smoothed along it: one radius for the whole cap stood off the
	# narrow tip, which is why it was three lames before)
	_rows = np.array([envelope(sbv, org_f, dirf_, np.clip([u - 0.08, u, u + 0.08], 0.0, 0.97), as_t, reach=0.15, sigma=2.5)
		for u in us_c])
	for _ in range(2):
		_rows[1:-1] = np.maximum(_rows[1:-1], (_rows[:-2] + _rows[1:-1] * 2 + _rows[2:]) / 4)
	R = _rows[0] + 0.009
	_dr = _rows - _rows[0]
	def _cap(u, a, us_c=us_c, as_t=as_t, _dr=_dr):
		j = int(np.argmin(np.abs(as_t - a)))
		r_ = R[j] + float(np.interp(u, us_c, _dr[:, j])) + 0.004 * math.sin(math.pi * min(u / 0.97, 1.0)) * math.cos(a * 0.8)
		k_ = min(1.0, max(0.0, (u - 0.8) / 0.36))
		return r_ * math.sqrt(max(0.0, 1.0 - k_ * k_)) + 0.002 - R[j]
	g = f"king_toe0{s_}"
	plate(g, org_f, dirf_, us_c, as_t, R, _cap, trim_rows=(0,))
	TOES.append((make(f"_toe0{s_}", g, [M_HAM, M_POL], thick=0.005, bevel=0.0015,
		outward=lambda c, f=org_f: c - f(0.0)), o))
	_ri = []
	for a_ in (-1.0, 0.0, 1.0):
		j = int(np.argmin(np.abs(as_t - a_)))
		_ri.append((org_f(0.06) + dirf_(as_t[j]) * (R[j] + _dr[1, j] + 0.006), dirf_(as_t[j]), 0.008))
	TOES.append((rivets(f"_toer{s_}", _ri), o))
_lo = []
for o, bones in LEG_OBJS:
	if isinstance(bones, str):
		copy_bones(o, [CP], fn=lambda p, b=bones: {b: 1.0})
	elif isinstance(bones, dict):
		copy_bones(o, [CP], fn=lambda p, b=bones: dict(b))
	_lo.append(o)
for o, boot in TOES:
	copy_bones(o, [boot])  # (the toe lames: the boot's own bones under them)
	SAB.append(o)
_lr = []
for o, bones in LEG_RIV:
	copy_bones(o, [CP], fn=(lambda p, b=bones: {b: 1.0}) if isinstance(bones, str) else (lambda p, b=bones: dict(b)))
	_lr.append(o)
LEGP = join(_lo, "armor_legs_ironplate")
LEGR = join(_lr, "armor_legs_ironrivet")
SABO = join(SAB, "armor_feet_sabaton")
KING += [LEGP, LEGR, SABO]
log("legs", len(LEGP.data.polygons), "sabatons", len(SABO.data.polygons))

# ================================================================ cloak + banner (faded red wool)
M_CLOTH = material("king_cloak", (0.36, 0.08, 0.06), 0.0, 0.95, image("kingcloak_col", TEXD / "kingcloak_col.png"))
M_BANNER = material("king_banner", (0.36, 0.08, 0.06), 0.0, 0.95, image("kingbanner_col", TEXD / "kingbanner_col.png"))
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
			# folds only ever push OUT from where it lies (Nov 28, owner: "the cloak pokes into the armour": the old
			# sine folds dipped 3 cm in), two sizes of fold, deeper toward the hem
			f1 = 0.5 + 0.5 * np.sin(u * np.pi * folds + 0.7)
			f2 = 0.5 + 0.5 * np.sin(u * np.pi * folds * 2.3 + 2.1)
			y = surface_y(x, z) + fold_amp * s ** 0.8 * (f1 + 0.35 * f2) * (0.5 + 0.5 * s)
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
	# one picture over the whole sheet (its border, emblem and patches sit where they belong): u across, v down
	jj, ii = np.meshgrid(np.arange(NX), np.arange(NZ))
	UV = np.stack([jj.ravel() / (NX - 1), 1.0 - ii.ravel() / (NZ - 1)], -1)
	add(group, P, F, UV, MI)


BACK_BVH = _bvh(ARMOUR + SH_OBJS + [LEGP, SABO])


def back_y(x, z):
	"""Where the cloak hangs behind him: over the back plate and shoulders (5 cm off), then down in one smooth line."""
	ys_ = []
	# (everything above it, not only the next 25 cm, and a little to each side: cloth hangs from the widest point above
	# and never swings back in under it; round 5, Nov 29, owner: "the cape is not flowing correctly", it bent in under
	# the shoulder plates and hugged the skirt)
	for zz in np.linspace(z, 0.95, 14):
		for xx in (x - 0.04, x, x + 0.04):
			hit = BACK_BVH.ray_cast(Vector((xx, 1.0, zz)), Vector((0, -1.0, 0)), 2.0)
			ys_.append(hit[0].y if hit[0] is not None else 0.12)
	flare = 0.04 * max(0.0, 0.8 - z) / 0.64  # (and out a little more toward the hem: it flows, it isn't a board)
	return max(max(ys_) + 0.05, 0.23) + flare  # (round 3, Nov 29: 2.6 cm hung too close, owner: "a little bit further from his body")


cloth("king_cloak", 0.95, 0.16, 0.27, 0.42, back_y, 0.09, rips=4, folds=5, fold_amp=0.04, NX=56, NZ=40)  # (round 1: 0.012 hung like a board)
KCL = make("armor_chest_cloak", "king_cloak", [M_CLOTH], thick=0, bevel=0)
# (its own plain thickening: make()'s "even" one shot one point 2.5 m out where two folds meet tight, Nov 28 "a very
# large spike")
_s = KCL.modifiers.new("thick", "SOLIDIFY")
_s.thickness, _s.offset, _s.use_even_offset, _s.use_rim = 0.004, -1.0, False, True
cs._apply_all(KCL)
_c = np.array([v.co[:] for v in KCL.data.vertices])
assert np.abs(_c[:, 0]).max() < 0.6 and _c[:, 1].max() < 0.6 and _c[:, 2].max() < 1.1, "cloak spike"


def front_y(x, z):
	return front_of_armour(x, max(z, 0.5)) - 0.012 if z > 0.48 else front_of_armour(x, 0.5) - 0.012 - (0.48 - z) * 0.15


cloth("king_banner", 0.545, 0.2, 0.075, 0.085, front_y, 0.05, rips=0, folds=2, fold_amp=0.004, NX=12, NZ=20)
KBN = make("armor_chest_banner", "king_banner", [M_BANNER], thick=0.004, bevel=0.0006)
# a quilted leather apron behind the banner, from under the skirt down between his legs (round 3, Nov 29, owner:
# "there's still some empty space between his legs": the thigh lames leave the inside open so he can walk, and the
# ghost body showed there)
M_APRON = material("king_apron", (0.16, 0.1, 0.07), 0.0, 0.9, image("kingapron_col", TEXD / "kingapron_col.png"))  # (the hide set's quilt, made dark: kingapron_col.png)
_knee_z = float(bone_pts("thigh_l")[1][2])
AP_TOP, AP_BOT = HEM + 0.03, max(_knee_z - 0.02, HEM - 0.2)
log("apron", round(AP_TOP, 3), round(AP_BOT, 3))


def apron_y(x, z):
	return front_of_armour(x, HEM + 0.03) + 0.008  # (just inside the skirt's front edge, then straight down)


cloth("king_apron", AP_TOP, AP_BOT, 0.15, 0.16, apron_y, 0.03, rips=0, folds=3, fold_amp=0.006, NX=16, NZ=16)


# round 6, Nov 29 (owner: "still has some missing textures", seen from his side under the skirt): the front apron only
# closes the front, so from the side you looked under the skirt, between his legs, out to the floor behind him. Now a
# back apron, and a leather panel from the front apron to the back one in the middle between his legs.
def back_of_armour(x, z):
	hit = ARMOUR_BVH.ray_cast(Vector((x, 1.0, z)), Vector((0, -1.0, 0)), 2.0)
	return hit[0].y if hit[0] is not None else 0.2


def back_apron_y(x, z):
	return back_of_armour(x, HEM + 0.03) - 0.008 - 0.012  # (just inside the skirt's back edge; folds push it 1.2 cm back)


cloth("king_apron", AP_TOP, AP_BOT, 0.15, 0.16, back_apron_y, 0.03, rips=0, folds=3, fold_amp=0.006, NX=16, NZ=16)
_lv = verts(LEGP)[0]
_lv = _lv[(_lv[:, 2] < AP_TOP) & (_lv[:, 2] > AP_BOT)]
log("legs inner x", round(float(np.abs(_lv[:, 0]).min()), 3) if len(_lv) else None)
_yf, _yb = apron_y(0.0, 0.0) + 0.02, back_apron_y(0.0, 0.0) - 0.02  # (1 cm+ off both aprons: no shimmer)
GY, GZ = 10, 12
_gp = []
for i in range(GZ):
	s = i / (GZ - 1)
	for j in range(GY):
		t = j / (GY - 1)
		sag = 0.015 * np.sin(np.pi * t)  # (its bottom edge hangs a little lower in the middle, like leather does)
		_gp.append((0.004 * np.sin(np.pi * t * 3 + s * 2), _yf + (_yb - _yf) * t, AP_TOP + (AP_BOT - sag - AP_TOP) * s))
_gf = [(i * GY + j, i * GY + j + 1, (i + 1) * GY + j + 1, (i + 1) * GY + j) for i in range(GZ - 1) for j in range(GY - 1)]
_gj, _gi = np.meshgrid(np.arange(GY), np.arange(GZ))
add("king_apron", _gp, _gf, np.stack([_gj.ravel() / (GY - 1), 1.0 - _gi.ravel() / (GZ - 1)], -1), [0] * len(_gf))
KAP = make("armor_legs_apron", "king_apron", [M_APRON], thick=0.005, bevel=0.0008)
# a padded under-skirt round both legs, under the thigh lames (round 8, Nov 29, owner: "there is just a very big piece
# missing there", seen from low in front: the lames wrap each leg on its own and are open on the inside, so between his
# legs you looked deep in, at his dark shorts, like into a hole). Seen from above it is the tight loop round both legs'
# lames (a convex hull), 1.3 cm inside them, so it spans straight across between his legs at the front and back.
def _hull2(pts):
	pts = sorted(map(tuple, pts))
	cr = lambda o, a, b: (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
	lo, hi = [], []
	for q in pts:
		while len(lo) >= 2 and cr(lo[-2], lo[-1], q) <= 0:
			lo.pop()
		lo.append(q)
	for q in reversed(pts):
		while len(hi) >= 2 and cr(hi[-2], hi[-1], q) <= 0:
			hi.pop()
		hi.append(q)
	return np.array(lo[:-1] + hi[:-1])


def _cast2(poly, c0, d):
	best = None
	for i in range(len(poly)):
		a, e = poly[i], poly[(i + 1) % len(poly)] - poly[i]
		M = np.array([[d[0], -e[0]], [d[1], -e[1]]])
		if abs(np.linalg.det(M)) < 1e-12:
			continue
		tt, u = np.linalg.solve(M, a - c0)
		if tt > 0 and -1e-9 <= u <= 1 + 1e-9:
			best = tt if best is None else min(best, tt)
	return c0 + d * best


def _lame_arc(s_, z):
	axis, dirl, as_, Rl, lames = LEG_RINGS[s_]
	ks = [k for k, (z0, z1) in enumerate(lames) if z1 - 0.004 <= z <= z0 + 0.004] or [0 if z > lames[0][0] else len(lames) - 1]
	R = np.min([Rl[k] for k in ks], axis=0) - 0.013
	c = np.asarray(axis(z))
	return np.array([c[:2] + dirl(a)[:2] * r for a, r in zip(as_, R)])


_us_top = HEM + 0.06  # (well up under the iron skirt)
_us_bot = AP_BOT - 0.08  # (hangs below the plates like a mail skirt: round 9 to the knee cops, round 10 owner: "a little bit longer")
_c0 = np.mean([np.asarray(LEG_RINGS[s][0](_us_top))[:2] for s in LEG_RINGS], axis=0)
_c0[0] = 0.0
NZU, KU = 10, 72
_th = np.linspace(0, 2 * np.pi, KU + 1)
_up = []
for z in np.linspace(_us_top, _us_bot, NZU):
	poly = _hull2(np.vstack([_lame_arc(s, z) for s in LEG_RINGS]))
	for th in _th:
		q = _cast2(poly, _c0, np.array([math.sin(th), -math.cos(th)]))  # (th = 0: straight to his front)
		_up.append((q[0], q[1], z))
_up = np.array(_up)
_uf = [(i * (KU + 1) + j, (i + 1) * (KU + 1) + j, (i + 1) * (KU + 1) + j + 1, i * (KU + 1) + j + 1) for i in range(NZU - 1) for j in range(KU)]
_m0 = (NZU // 2) * (KU + 1) + KU // 4
_n = np.cross(_up[_m0 + KU + 1] - _up[_m0], _up[_m0 + 1] - _up[_m0])
if np.dot(_n, np.r_[_up[_m0][:2] - _c0, 0]) < 0:
	_uf = [tuple(reversed(f)) for f in _uf]
_ring0 = _up[(NZU // 2) * (KU + 1):(NZU // 2 + 1) * (KU + 1)]
_L = np.cumsum(np.r_[0, np.linalg.norm(np.diff(_ring0, axis=0), axis=1)])
_A = np.linspace(0, _us_top - _us_bot, NZU)
_UVT = 0.2  # (one ring-picture repeat per 20 cm: round 10, owner: "make it smaller, like chains")
add("king_underskirt", _up, _uf, np.stack([np.tile(_L, NZU) / _UVT, np.repeat(_A, KU + 1) / _UVT], -1), [0] * len(_uf))
log("underskirt", round(_us_top, 3), round(_us_bot, 3), "front y", round(float(_up[(NZU // 2) * (KU + 1), 1]), 3),
	"front apron y", round(apron_y(0.0, 0.0), 3))
KLN = make("armor_legs_underskirt", "king_underskirt", [M_APRON], thick=0.003, bevel=0.0005,
	outward=lambda c: np.array([c[0] - _c0[0], c[1] - _c0[1], 0.0]))
copy_bones(KLN, [CP], fn=lambda p: (lambda w: {"pelvis": 1 - w + 1e-3, ("thigh_l" if p[0] > 0 else "thigh_r"): w + 1e-3})(
	float(np.clip(abs(p[0]) / 0.1, 0, 1))))
KING += [KLN]


def cloth_bones(p):
	# (the top copies the plate's bones, but never his arms, and fades into the back bones over 18 cm: Nov 29, owner:
	# "it had rough folds" in the axe moves, the top corners rode up with his raised arm and the cloth creased at
	# the old hard line at 0.74)
	if p[2] > 0.62:
		return {"spine_02": 1.0, "copy": float(np.clip((p[2] - 0.62) / 0.18, 0, 1))}
	side = "l" if p[0] > 0 else "r"
	if p[2] > 0.5:
		t = (p[2] - 0.5) / 0.24
		return {"spine_02": t, "spine_01": 1 - t + 1e-3}
	t = float(np.clip((0.5 - p[2]) / 0.3, 0, 1))  # (lower down, the legs push it a little as he walks)
	leg = t * 0.35 * min(1.0, abs(p[0]) / 0.12)
	return {"pelvis": 1 - leg, "thigh_" + side: leg + 1e-3}


copy_bones(KCL, [CP], fn=cloth_bones, drop=("upperarm", "lowerarm", "hand"))
copy_bones(KBN, [CP], fn=lambda p: {"pelvis": 1.0} if p[2] < 0.5 else None)


def apron_bones(p):
	t = float(np.clip((AP_TOP - p[2]) / max(AP_TOP - AP_BOT, 0.01), 0, 1))  # (the bottom follows his legs a little)
	leg = t * 0.3 * min(1.0, abs(p[0]) / 0.1)
	return {"pelvis": 1 - leg, ("thigh_l" if p[0] > 0 else "thigh_r"): leg + 1e-3}


copy_bones(KAP, [CP], fn=apron_bones)
KING += [KCL, KBN, KAP]
log("cloak", len(KCL.data.polygons), "banner", len(KBN.data.polygons))
