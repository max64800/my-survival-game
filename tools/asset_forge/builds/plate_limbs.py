# The plate sets' layered shoulders, legs and boots (split out of iron_king_parts.py, Dec 11, F736).
# Not run alone: copper_plate_armor.py runs this (exec) for metal=iron (via iron_king_parts.py) and metal=studded,
# after the helmet, chest and gauntlets, in rest pose, with all its names (make, add, rivets, bone_pts, CP, ...).
# Fills KING with armor_chest_shoulder(+rivet), armor_legs_ironplate(+ironrivet) and armor_feet_sabaton.
# LIMB_MATS (optional, set before the exec): which material each part's plate middles wear; the trim is M_POL.
#   keys: shoulder, thigh, knee, greave, boot, toe. Missing = M_HAM (the king: all iron).
LIMB_MATS = globals().get("LIMB_MATS", {})


def lm(part):
	return [LIMB_MATS.get(part, M_HAM), M_POL]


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
LIMB_SKIP = globals().get("LIMB_SKIP", ())  # (parts not to build: the studded set keeps its chest's own shoulders)
SH_OBJS = []
_sdg = bpy.context.evaluated_depsgraph_get()
if "shoulder" not in LIMB_SKIP:
	# Nov 28 (owner: "many mistakes, worst on the first plate"): three clean plates per side. Each is one smooth curve
	# round his arm, the same all along it (no lumps), laid like roof tiles: the big top plate (domed, with a raised
	# ridge) over the middle lame, over the bottom lame, each at least 1.2 cm outside the one it covers (no shimmer).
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
			o = make(f"_sh{k}{side}", g, lm("shoulder"), thick=0.005, bevel=0.0012,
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
	OPEN = 1.42 if STUDDED else 2.25  # Studded guards end outside the thigh centreline.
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
		LEG_OBJS.append((make(f"_th{k}{side}", g, lm("thigh"), thick=0.0045, bevel=0.0011,
			outward=lambda c, axis=axis: c - axis(c[2])), "thigh_" + s_))
		if k > 0:  # (the top one's edge is under the skirt)
			items = [(P[0, j] + dirl(as_[j]) * 0.004 + np.array([0, 0, -0.012]), dirl(as_[j]), 0.008) for j in range(4, NA - 4, 7)]
			LEG_RIV.append((rivets(f"_thr{k}{side}", items), "thigh_" + s_))
	LEG_RINGS[s_] = (axis, dirl, as_, Rl, lames)  # (for the padded under-skirt, made with the apron)
	# knee cop: a dome over the front of the knee, with a round wing out to his side (Dec 11: its rivet sat 2.6 cm off it, now on it)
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
	LEG_OBJS.append((make(f"_kn{side}", g, lm("knee"), thick=0.005, bevel=0.0012,
		outward=lambda c, axis=axis: c - axis(c[2])), kb))
	j = int(np.argmin(np.abs(as_k + math.pi / 2)))
	LEG_RIV.append((rivets(f"_knr{side}", [(P[5, j] + dirl(as_k[j]) * 0.004, dirl(as_k[j]), 0.013)]), kb))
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
	LEG_OBJS.append((make(f"_gr{side}", g, lm("greave"), thick=0.005, bevel=0.0012,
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
	o.data.materials.append(LIMB_MATS.get("boot", M_HAM))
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
	TOES.append((make(f"_toe0{s_}", g, lm("toe"), thick=0.005, bevel=0.0015,
		outward=lambda c, f=org_f: c - f(0.0)), o))
	_ri = []
	for a_ in (-1.0, 0.0, 1.0):
		j = int(np.argmin(np.abs(as_t - a_)))
		_ri.append((org_f(0.06) + dirf_(as_t[j]) * (R[j] + _dr[1, j] + 0.006), dirf_(as_t[j]), 0.008))
	TOES.append((rivets(f"_toer{s_}", _ri), o))
_lo = []
if "leggings" in LIMB_MATS:  # (F736 round 3, studded only: leather leggings, his own trousers 5 mm out, same bones,
	# so no skin or shorts show between the open thigh hoops; his bare thighs are part of body_torso: its faces below
	# the skirt, the same ones LEG_BVH uses)
	for n in ("body_pants", "body_shorts", "body_torso"):
		src = BODYM[n]
		o = src.copy()
		o.data = src.data.copy()
		bpy.context.scene.collection.objects.link(o)
		for m in list(o.modifiers):
			o.modifiers.remove(m)
		bm = bmesh.new()
		bm.from_mesh(o.data)
		if n == "body_torso":
			mw = o.matrix_world
			bmesh.ops.delete(bm, geom=[f for f in bm.faces if max((mw @ v.co).z for v in f.verts) >= 0.47
				or min(abs((mw @ v.co).x) for v in f.verts) <= 0.02], context="FACES")
			bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
		bm.normal_update()
		_kd = kdtree.KDTree(len(bm.verts))
		for v in bm.verts:
			_kd.insert(v.co, v.index)
		_kd.balance()
		_nr = [v.normal.copy() for v in bm.verts]
		_new = [v.co + sum((_nr[j] for _, j, _d in _kd.find_range(v.co, 0.015)), Vector()).normalized() * 0.005 for v in bm.verts]
		for v, c in zip(bm.verts, _new):
			v.co = c
		uvl = bm.loops.layers.uv.verify()
		for f in bm.faces:
			for lp in f.loops:
				p = o.matrix_world @ lp.vert.co
				lp[uvl].uv = ((p.x * 0.7 + p.y * 0.7) / TILE, p.z / TILE)
		bm.to_mesh(o.data)
		bm.free()
		for a in list(o.data.color_attributes):
			o.data.color_attributes.remove(a)
		o.data.materials.clear()
		o.data.materials.append(LIMB_MATS["leggings"])
		_lo.append(o)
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
