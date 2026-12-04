# The King's Guard armour (F985, Claude, Nov 29, 2026): the Iron King's own plate set, aged thousands of years.
#
#   blender --background --factory-startup --python tools/asset_forge/builds/kings_guard.py -- guard=<1-4>
#       [review=<pic.png>] [from=<dir with dwarf_body.glb + armor_ironking_plate.glb>]
#
# Writes assets/characters/dwarf/armor_kingsguard<N>_plate.glb (skeleton + armor_<slot>_* pieces, like the king's).
#   (the four: armor_kingsguard1_plate, armor_kingsguard2_plate, armor_kingsguard3_plate, armor_kingsguard4_plate)
#   (the two captains: armor_kingsguard5_plate, armor_kingsguard6_plate)
# Guards are our dwarf's size, so they wear the king's armour file as it is (he is a dwarf scaled up 2x in the game).
# Concept: assets/concepts/kings_guard/kings_guard_v1.png. Every guard is broken in its own way (fixed seeds):
#   * the crown, the king's mist beard rings and glowing eyes are gone (they were his alone); the eye slits are black.
#   * holes: jagged, the plate AND the leather under it, so the dried dwarf inside shows through.
#   * dents: a round patch of plate pressed in (both faces, so it stays one solid plate).
#   * missing plates: whole lames / bands taken off; rivets and trim that held them go too (nothing floats).
#   * rust: all iron gone orange-brown (tools/art/make_kings_guard_tex.py), flaking rust on patches and round holes.
#   * cloth: the cloak, apron and banner rotted: faded, ripped strips, ragged hems.
#   * beard: the king's braids as thin grey dead hair, cut ragged at a different length on each guard.
#   1 shield + mace: two holes in the face plate, a hole and a dent in the chest, a shoulder lame and two belly lames gone.
#   2 sword: the right half of the helmet's face broken away (his dried face shows), nasal gone, dents, a back hole.
#   3 two-handed axe: right shoulder plates, arm bands and sleeve gone (bare dried arm), a chest hole.
#   4 spear: a tall iron fan crest on the helmet (one fin snapped), a hole in the helmet's side, a low chest hole.
# The two King's Captains (F988 step 4, owner Dec 4), worn 1.3x as big in the game:
#   5 the Crucible Captain (shield + mace): guard 1's armour and damage, a long deep-red royal cape (a ragged hem, no
#     rips) and banner, the tall iron fan crest whole (no snapped fin).
#   6 the Watch Captain (great axe): guard 3's armour and damage, a long blue-black cape and banner, two big iron
#     horns sweeping back from his helmet's sides.
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector, kdtree, noise

HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parents[1]))
ROOT = HERE.parents[3]
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OPT = dict(a.split("=", 1) for a in ARGS if "=" in a)
G = int(OPT.get("guard", 1))
B = {5: 1, 6: 3}.get(G, G)  ## the guard whose armour and damage he has (5, 6: the captains)
CAP = G >= 5
DW = ROOT / "assets" / "characters" / "dwarf"
TEX = ROOT / "assets" / "textures" / "kings_guard"
OUT = str(DW / f"armor_kingsguard{G}_plate.glb")
IRONS = ("armor_chest_plate", "armor_chest_shoulder", "armor_chest_gauntlet_plate", "armor_legs_ironplate",
	"armor_head_plate", "armor_feet_sabaton", "armor_head_band", "armor_head_nasal", "armor_chest_belt")
RIVETS = ("armor_chest_rivet", "armor_chest_shoulderrivet", "armor_chest_gauntlet_rivet", "armor_legs_ironrivet",
	"armor_head_rivet", "armor_head_beardring")


def log(*a):
	print("KG", *a, flush=True)


# ---------------------------------------------------------------- load: our dwarf's body (for the photos), the king's armour
bpy.ops.wm.read_factory_settings(use_empty=True)
# (from=<dir>: read the body and the king's armour from there instead, e.g. GitHub's copies while another chat has
# unsaved changes to them, Nov 30)
SRC = Path(OPT["from"]) if "from" in OPT else DW
bpy.ops.import_scene.gltf(filepath=str(SRC / "dwarf_body.glb"))
ARM = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
BODY = {o.name: o for o in bpy.context.scene.objects if o.type == "MESH"}
before = set(bpy.context.scene.objects)
bpy.ops.import_scene.gltf(filepath=str(SRC / "armor_ironking_plate.glb"))
new = [o for o in bpy.context.scene.objects if o not in before]
A = {}
for o in new:
	if o.type == "MESH" and o.name.startswith("armor_"):
		mw = o.matrix_world.copy()
		o.parent = ARM
		o.matrix_world = mw
		for m in o.modifiers:
			if m.type == "ARMATURE":
				m.object = ARM
		A[o.name.split(".")[0]] = o
		o.name = o.name.split(".")[0]
for o in new:
	if o.name not in A:
		bpy.data.objects.remove(o, do_unlink=True)
for n in ("armor_head_crown", "armor_head_crownrivet", "armor_head_crownspike"):
	bpy.data.objects.remove(A.pop(n), do_unlink=True)
log("pieces", sorted(A))


# ---------------------------------------------------------------- helpers (world space, rest pose: front -Y, up +Z)
def bm_of(o):
	bm = bmesh.new()
	bm.from_mesh(o.data)
	bm.verts.ensure_lookup_table()
	return bm


def bm_put(o, bm):
	bm.to_mesh(o.data)
	bm.free()
	o.data.update()


def jag(p, c, r, seed):
	"""A jagged radius: r wobbling up to 40% with direction (broken metal, not a drilled circle)."""
	d = (p - c)
	if d.length < 1e-6:
		return r
	d.normalize()
	return r * (1 + 0.4 * noise.noise(d * 2.6 + Vector((seed * 7.1, seed * 3.3, seed * 1.7)))
		+ 0.18 * noise.noise(d * 7 + Vector((seed, 0, 0))))


def inward_of(c):
	"""Straight in toward the body's middle line (level), from point c."""
	d = Vector((0, 0.03, c.z)) - c
	d.z = 0
	return d.normalized()


def hole(names, c, r, seed, inner=0.8, depth=0.26):
	"""Knock a jagged hole straight in (like a spike): every layer inside the hole's tube goes: plates inside r,
	the leather/glove under them inside r*inner (so the plate's broken edge shows a ledge of leather)."""
	c = Vector(c)
	ind = inward_of(c)
	for n in names:
		if n not in A:
			continue
		o = A[n]
		k = inner if n in ("armor_chest_leather", "armor_chest_gauntlet_glove", "armor_legs_lining") else 1.0
		bm = bm_of(o)
		mw = o.matrix_world
		dead = []
		for f in bm.faces:
			p = mw @ f.calc_center_median()
			t = (p - c).dot(ind)
			if -0.05 < t < depth:
				q = p - ind * t
				if (q - c).length < jag(q, c, r * k, seed):
					dead.append(f)
		bmesh.ops.delete(bm, geom=dead, context="FACES")
		bm_put(o, bm)
		log("hole", n, len(dead))


def cut(names, test):
	"""Delete every face of these pieces whose middle passes test(world point)."""
	for n in names:
		if n not in A:
			continue
		o = A[n]
		bm = bm_of(o)
		mw = o.matrix_world
		bmesh.ops.delete(bm, geom=[f for f in bm.faces if test(mw @ f.calc_center_median())], context="FACES")
		bm_put(o, bm)


def islands(bm):
	seen = set()
	out = []
	for v in bm.verts:
		if v.index in seen:
			continue
		st = [v]
		seen.add(v.index)
		g = []
		while st:
			a = st.pop()
			g.append(a)
			for e in a.link_edges:
				b = e.other_vert(a)
				if b.index not in seen:
					seen.add(b.index)
					st.append(b)
		out.append(g)
	return out


def drop_islands(n, test):
	"""Take whole plates off: every island of piece n whose middle passes test(world point)."""
	o = A[n]
	bm = bm_of(o)
	mw = o.matrix_world
	gone = 0
	for g in islands(bm):
		mid = sum((mw @ v.co for v in g), Vector()) / len(g)
		if test(mid):
			bmesh.ops.delete(bm, geom=g, context="VERTS")
			gone += 1
	bm_put(o, bm)
	log("dropped", n, gone)


def dent(n, c, r, depth):
	"""Press a round patch in: points inside r move inward (toward the body's middle line) by up to depth."""
	o = A[n]
	c = Vector(c)
	mw = o.matrix_world
	inv = mw.inverted()
	axis = Vector((0, 0.03, c.z))
	inward = (axis - c)
	inward.z = 0
	inward.normalize()
	for v in o.data.vertices:
		p = mw @ v.co
		d = (p - c).length
		if d < r:
			q = 1 - (d / r) ** 2
			v.co = inv @ (p + inward * depth * q * q)
	o.data.update()


def clean_floaters(max_gap=0.006, small=2000):
	"""After the damage: every small island (rivets, trim, lame bits) must touch something kept, else it goes."""
	names = [n for n in A if n in IRONS + RIVETS + ("armor_chest_leather", "armor_chest_gauntlet_glove",
		"armor_head_beard", "armor_legs_apron", "armor_legs_lining")]
	for _ in range(3):
		pts = []
		owner = []
		isl_of = {}
		data = {}
		for n in names:
			o = A[n]
			bm = bm_of(o)
			mw = o.matrix_world
			gs = islands(bm)
			data[n] = (bm, gs)
			for gi, g in enumerate(gs):
				for v in g[::3] if len(g) > 60 else g:
					pts.append(mw @ v.co)
					owner.append((n, gi))
		kd = kdtree.KDTree(len(pts))
		for i, p in enumerate(pts):
			kd.insert(p, i)
		kd.balance()
		removed = 0
		for n in names:
			bm, gs = data[n]
			mw = A[n].matrix_world
			dead = []
			for gi, g in enumerate(gs):
				if len(g) > small:
					continue
				if len(g) < 12:  # (crumbs from cutting)
					dead += g
					continue
				ok = False
				for v in g[::2]:
					for (_, idx, _) in kd.find_range(mw @ v.co, max_gap):
						if owner[idx] != (n, gi):
							ok = True
							break
					if ok:
						break
				if not ok:
					dead += g
					removed += 1
			if dead:
				bmesh.ops.delete(bm, geom=list(set(dead)), context="VERTS")
			bm_put(A[n], bm)
		log("floaters removed", removed)
		if removed == 0:
			break


# ---------------------------------------------------------------- materials: the king's, aged
def img(name):
	return bpy.data.images.load(str(TEX / name), check_existing=True)


SWAP = {"iron_hammered_col": "guard_iron_col.png", "bronze_knot": "guard_knot_col.png", "bronze_medal": "guard_medal_col.png",
	"kingapron": "guard_apron_col.png", "kingbanner": "guard_banner_col.png", "kingcloak": "guard_cloak_col.png"}
if CAP:  # (the captains' cloth: royal red, or blue-black: make_kings_guard_tex.py)
	SWAP["kingbanner"] = "captain_%s_banner_col.png" % ("red" if G == 5 else "blue")
	SWAP["kingcloak"] = "captain_%s_cloak_col.png" % ("red" if G == 5 else "blue")
def lin(*c):
	"""A colour as you see it on screen (sRGB) -> the number Blender and the glb store (linear). (Round 1, Nov 29: the
	trim, rivets and beard were typed as screen colours and came out pale beige and white in the game.)"""
	return tuple(x ** 2.2 for x in c)


FLAT = {"iron_trim_dark": lin(0.24, 0.14, 0.09), "iron_rivet": lin(0.32, 0.18, 0.1), "leather_dark": lin(0.16, 0.12, 0.09),
	"iron": lin(0.3, 0.17, 0.1)}
for m in bpy.data.materials:
	if not m.use_nodes:
		continue
	bsdf = next((nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED"), None)
	for nd in m.node_tree.nodes:
		if nd.type == "TEX_IMAGE" and nd.image:
			for k, v in SWAP.items():
				if k in nd.image.name and "nrm" not in nd.image.name:
					nd.image = img(v)
	base = m.name.split(".")[0]
	if bsdf and base in FLAT:
		for ln in list(bsdf.inputs["Base Color"].links):
			m.node_tree.links.remove(ln)
		bsdf.inputs["Base Color"].default_value = (*FLAT[base], 1)
		m.diffuse_color = (*FLAT[base], 1)
	if bsdf:
		bsdf.inputs["Metallic"].default_value = min(bsdf.inputs["Metallic"].default_value, 0.15)  # (rust isn't shiny)
		bsdf.inputs["Roughness"].default_value = max(bsdf.inputs["Roughness"].default_value, 0.75)


def flat_mat(name, rgb, rough=0.9, image=None):
	m = bpy.data.materials.new(name)
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Base Color"].default_value = (*rgb, 1)
	b.inputs["Roughness"].default_value = rough
	b.inputs["Metallic"].default_value = 0.0
	m.diffuse_color = (*rgb, 1)
	if image:
		t = m.node_tree.nodes.new("ShaderNodeTexImage")
		t.image = img(image)
		m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
	return m


M_VOID = flat_mat("guard_void", lin(0.03, 0.025, 0.02), 1.0)
M_BEARD = flat_mat("guard_beard", lin(0.24, 0.22, 0.19), 1.0)  # (dusty grey; round 2: 0.36 read white in the game)
M_RUST = flat_mat("guard_rust", (0.5, 0.25, 0.1), 1.0, "guard_rust_col.png")
log("materials", {n: [m.name for m in o.data.materials if m] for n, o in A.items() if "beard" in n or "band" in n})
for o in A.values():
	for i, m in enumerate(o.data.materials):
		if m and m.name.startswith("ghost_glow"):
			o.data.materials[i] = M_VOID
		if m and m.name.startswith("ghost_mist"):
			o.data.materials[i] = M_BEARD


def rust_patches(seed, amount):
	"""Flaking rust on patches of the plates (a 3D noise field, more of it near broken edges)."""
	for n in ("armor_chest_plate", "armor_chest_shoulder", "armor_chest_gauntlet_plate", "armor_head_plate",
			"armor_feet_sabaton", "armor_legs_ironplate"):
		if n not in A:
			continue
		o = A[n]
		if M_RUST.name not in o.data.materials:
			o.data.materials.append(M_RUST)
		ri = list(o.data.materials).index(M_RUST)
		bm = bm_of(o)
		mw = o.matrix_world
		off = Vector((seed * 5.3, seed * 1.9, seed * 8.7))
		edge = {f.index for f in bm.faces if any(e.is_boundary for e in f.edges)}
		for f in bm.faces:
			if o.data.materials[f.material_index] is None or not o.data.materials[f.material_index].name.startswith("iron_hammered"):
				continue
			p = mw @ f.calc_center_median()
			v = noise.noise(p * 9 + off) + 0.5 * noise.noise(p * 23 + off)
			if v > 0.55 - amount or (f.index in edge and v > 0.1 - amount):
				f.material_index = ri
		bm_put(o, bm)


def shorten_beard(zcut, seed):
	"""The dead grey beard: the braids cut off ragged at about zcut, the cut ends closed."""
	o = A["armor_head_beard"]
	bm = bm_of(o)
	mw = o.matrix_world
	dead = [v for v in bm.verts if (mw @ v.co).z < zcut + 0.05 * noise.noise(Vector(((mw @ v.co).x * 14, seed, 0)))]
	bmesh.ops.delete(bm, geom=dead, context="VERTS")
	bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary], sides=0)
	# (thin dead hair, not the king's fat braids: every strand pulled in to 55% round its own middle line)
	inv = mw.inverted()
	for g in islands(bm):
		slabs = {}
		for v in g:
			slabs.setdefault(round((mw @ v.co).z / 0.01), []).append(v)
		for vs in slabs.values():
			c = sum((mw @ v.co for v in vs), Vector()) / len(vs)
			for v in vs:
				p = mw @ v.co
				d = p - c
				d.z = 0
				v.co = inv @ (p - d * 0.45)
	bm_put(o, bm)


def snug_helmet(gap=0.01):
	"""Shrink the helmet's dome and sides in toward his skull (round 2, owner Nov 29: guard 2's helmet "looks like
	it's floating"): the top comes down and the sides come in, all helmet pieces by the same amount (shape and
	thickness kept), until the closest point of the dome sits `gap` off the skull. Below ear level nothing moves."""
	from mathutils.bvhtree import BVHTree
	sk = A["armor_head_hair"]
	bm = bm_of(sk)
	bm.transform(sk.matrix_world)
	tree = BVHTree.FromBMesh(bm)
	xs = [v.co for v in bm.verts]
	cx = sum(p.x for p in xs) / len(xs)
	cy = sum(p.y for p in xs) / len(xs)
	pz = (min(p.z for p in xs) + max(p.z for p in xs)) / 2
	bm.free()
	parts = [n for n in A if n.startswith("armor_head_") and n not in ("armor_head_hair", "armor_head_beard")]

	def move(p, s):
		w = min(1.0, max(0.0, (p.z - (pz - 0.06)) / 0.12))
		w = w * w * (3 - 2 * w)
		k = 1 - (1 - s) * w
		return Vector((cx + (p.x - cx) * k, cy + (p.y - cy) * k, p.z if p.z < pz else pz + (p.z - pz) * k))

	pts = []
	for n in ("armor_head_plate", "armor_head_band"):
		if n in A:
			o = A[n]
			pts += [o.matrix_world @ v.co for v in o.data.vertices if (o.matrix_world @ v.co).z > pz]

	c0 = Vector((cx, cy, pz))

	def closest(s):  # (gap along the line from the middle of his head out through each helmet point)
		gaps = []
		for p in pts:
			q = move(p, s)
			d = q - c0
			if d.length < 1e-4:
				continue
			hit = tree.ray_cast(c0, d.normalized(), 1.0)
			if hit[0] is not None:
				gaps.append(d.length - (hit[0] - c0).length)
		gaps.sort()
		return gaps[len(gaps) // 50] if gaps else 9.0  # (2nd percentile: a few stray rivet points don't count)
	lo, hi = 0.6, 1.0
	for _ in range(14):
		mid = (lo + hi) / 2
		if closest(mid) >= gap:
			hi = mid
		else:
			lo = mid
	s = hi
	for n in parts:
		o = A[n]
		mw = o.matrix_world
		inv = mw.inverted()
		for v in o.data.vertices:
			v.co = inv @ move(mw @ v.co, s)
		o.data.update()
	log("snug helmet: scale", round(s, 3), "closest", round(closest(s), 4), "before", round(closest(1.0), 4))


def tatter(n, seed, strips, hem_z, hem_amp, holes, rips=True):
	"""Rotten cloth: vertical rips, a ragged hem, moth holes. (rips=False: the captains' kept cloth, hem only.)"""
	if n not in A:
		return
	off = Vector((seed * 3.1, seed * 7.7, 0))

	def gone(p):
		rip = rips and noise.noise(Vector((p.x * strips, 0, 0)) + off) > 0.42 and p.z < hem_z + 0.25
		hem = p.z < hem_z + hem_amp * noise.noise(Vector((p.x * 22, 0, 0)) + off)
		moth = noise.noise(p * 30 + off) > 1 - holes
		return rip or hem or moth
	cut([n], gone)


HUG_SKIP = ("cloak", "banner", "beard", "hair", "gauntlet", "crest", "apron", "rivet", "ring")
HUG_GAP = 0.015  ## m behind his back (1 cm is the no-shimmer least)
HUG_GAP_HEM = 0.10  ## m at the hem (his thighs swing back when he runs; round 8: 0.04 looked glued on)
HUG_PUFF = 0.05  ## m behind his back from HUG_PUFF_LOW down (round 8: puffed off his back like guard 1's)
HUG_PUFF_TOP = 0.92  ## m: above this the cape lies HUG_GAP off (on his shoulders)...
HUG_PUFF_LOW = 0.78  ## ...growing to HUG_PUFF by here
HUG_ABOVE = 0.08  ## m: it drapes from the widest point this far above
HUG_HANG_FROM = 0.95  ## m: ...and from the widest point up to here, his shoulder blades (round 9: hangs straight down)
HUG_SMOOTH = 0.05  ## m: moves are averaged over this much cloth
HUG_TOP = 1.05  ## m: above this the cloak stays as it was (at the collar)
HUG_WRAP = 0.85  ## past his side the cloth turns forward this much per m out...
HUG_WRAP_X = 0.55  ## ...and keeps this much of its sideways reach


def hug_cloak(n="armor_chest_cloak"):
	"""Round 4 (owner, Nov 30, red lines on guards 3 and 4's backs): the king's cloak hangs 5 cm off the widest point
	above it, like a board: on a guard (smaller, plates missing) it stood off his back in stiff steps with gaps under it.
	Here it is laid on HIS back: every point goes just behind the plate, leather or dried body under it (rays from
	behind), HUG_GAP off, draping from the widest point only HUG_ABOVE above it. Both faces of the cloth move together
	(it keeps its thickness), and the moves are smoothed so it stays one calm drape."""
	from mathutils.bvhtree import BVHTree
	o = A.get(n)
	if o is None:
		return
	verts, polys = [], []
	for k, ob in list(A.items()) + [(k, BODY[k]) for k in BODY if k.startswith("body_torso")]:
		if ob is o or any(w in k for w in HUG_SKIP):
			continue
		mw = ob.matrix_world
		base = len(verts)
		verts += [mw @ v.co for v in ob.data.vertices]
		polys += [[base + i for i in pl.vertices] for pl in ob.data.polygons]
	bvh = BVHTree.FromPolygons(verts, polys)

	def back(x, z):
		"""How far back (+y) his body reaches at (x, z): the most of a little patch above it."""
		best = None
		# (round 9, owner Nov 30: "still needs work on capes": it followed his back, in at the waist, out at the
		# bottom. It now drops straight down from the widest point anywhere between here and HUG_HANG_FROM, his
		# shoulder blades, like a heavy cloth)
		zs = [z, z + HUG_ABOVE * 0.5, z + HUG_ABOVE]
		zz = z + 0.02
		while zz < HUG_HANG_FROM:
			zs.append(zz)
			zz += 0.02
		for zz in zs:
			for xx in (x - 0.025, x, x + 0.025):
				hit = bvh.ray_cast(Vector((xx, 1.0, zz)), Vector((0, -1, 0)), 2.0)
				if hit[0] is not None and (best is None or hit[0].y > best):
					best = hit[0].y
		return best

	def gap(z):
		# (round 8, owner Nov 30: guard 4's cape "glued flat to his back"; guard 1's, puffed off his back, is the least
		# for all: round 4's 1.5 cm now only at the collar, 5 cm from the shoulder blades down, 10 cm at the hem, like
		# guard 1's king's cloak, measured: 0.8 cm at 0.9 m, 5 cm at 0.7-0.8 m, 8-14 cm at the hem)
		if z >= HUG_PUFF_TOP:
			return HUG_GAP
		if z >= HUG_PUFF_LOW:
			return HUG_GAP + (HUG_PUFF_TOP - z) / (HUG_PUFF_TOP - HUG_PUFF_LOW) * (HUG_PUFF - HUG_GAP)
		return HUG_PUFF + max(0.0, 0.5 - z) / 0.3 * (HUG_GAP_HEM - HUG_PUFF)

	mw = o.matrix_world
	inv = mw.inverted()
	P = [mw @ v.co for v in o.data.vertices]
	want, side = [], []
	for p in P:
		y = None
		x = p.x
		for _ in range(30):  # (past his side: the nearest x that has him in front of it)
			y = back(x, p.z)
			if y is not None:
				break
			x *= 0.95
		over = abs(p.x - x) if y is not None else 0.0
		# past his side the cloth wraps forward round his flank (owner's red lines: flat side flaps, a gap under them)
		side.append(-math.copysign(over * (1.0 - HUG_WRAP_X), p.x))
		want.append(None if y is None else y + gap(p.z) - over * HUG_WRAP - p.y)
	kd = kdtree.KDTree(len(P))
	for i, p in enumerate(P):
		kd.insert(Vector((p.x, p.z, 0)), i)
	kd.balance()
	# both faces of the cloth (and near points) take the move that keeps the INNER face off him
	need = []
	for i, p in enumerate(P):
		ms = [want[j] for _, j, _ in kd.find_range(Vector((p.x, p.z, 0)), 0.012) if want[j] is not None]
		need.append(max(ms) if ms else 0.0)
	moved = 0.0
	for i, p in enumerate(P):
		near = [need[j] for _, j, _ in kd.find_range(Vector((p.x, p.z, 0)), HUG_SMOOTH)]
		d = max(sum(near) / len(near), need[i])  # (smooth, but never into him)
		top = min(1.0, max(0.0, (HUG_TOP - p.z) / 0.08))  # (over the shoulders it stays as it lies)
		o.data.vertices[i].co = inv @ Vector((p.x + side[i] * top, p.y + d * top, p.z))
		moved = max(moved, abs(d * top))
	o.data.update()
	log("hug cloak: most moved", round(moved, 3))


CAPE_MOVE = {"thigh_r": "pelvis", "thigh_l": "pelvis", "calf_r": "pelvis", "calf_l": "pelvis",
	"upperarm_r": "clavicle_r", "upperarm_l": "clavicle_l", "lowerarm_r": "clavicle_r", "lowerarm_l": "clavicle_l"}


def cape_free(n="armor_chest_cloak"):
	"""Round 5 (owner, Nov 30): guard 4's cape "sticks to his right leg at the back" and guard 3's pokes out at his
	shoulder. The king's cloak follows his thighs (about a sixth of its lower half) and a little of his upper arms, so
	when a guard runs or swings, the cloth is dragged along with the leg or lifted off the shoulder. Its leg and arm
	pull goes to his hips and collar bones instead: it hangs from his back and sways with his body only."""
	o = A.get(n)
	if o is None:
		return
	g = {vg.index: vg.name for vg in o.vertex_groups}
	for to in set(CAPE_MOVE.values()):
		if o.vertex_groups.get(to) is None:
			o.vertex_groups.new(name=to)
	moved = 0
	for v in o.data.vertices:
		shift = {}
		for e in v.groups:
			to = CAPE_MOVE.get(g.get(e.group, ""))
			if to and e.weight > 0.0:
				shift[to] = shift.get(to, 0.0) + e.weight
				e.weight = 0.0
		for to, w in shift.items():
			vg = o.vertex_groups[to]
			try:
				w += vg.weight(v.index)
			except RuntimeError:
				pass
			vg.add([v.index], w, "REPLACE")
			moved += 1
	log("cape free: points moved off legs/arms", moved)


# ---------------------------------------------------------------- round 8: capes and beards that swing
# (owner, Nov 30: "the capes and beards should fly a little, swinging as they move"). The game swings chains of
# bones the way it swings the player's braids (HairSwing): each joint trails behind as he moves, then is pulled back.
# Cape: CAPE_COLS chains of CAPE_BONES bones ("cloth_cape_<c>_<k>") from his shoulder blades down to the hem, laid
# in the cloth; the cloth below CAPE_TOP follows them, blended into its old body weights over the top bone.
# Beard: each strand follows the dwarf's own braid bones (hair_braid_a/b/m, already swinging in the game) from under
# his chin down; above that it stays on his head and chest as before. The beard rings ride their strand whole.
CAPE_TOP = 0.84  ## m: the chains start here (below 0.865 the game carries every joint with his back: HairSwing)
CAPE_COLS = 5
CAPE_BONES = 5


def _blend_weights(o, v, new, share):
	"""Point v of o: its old weights times (1 - share), plus new {group: weight} (summing to share); 4 biggest kept."""
	g = {vg.index: vg.name for vg in o.vertex_groups}
	ws = {}
	for e in v.groups:
		if e.weight > 0.0:
			ws[g[e.group]] = ws.get(g[e.group], 0.0) + e.weight * (1.0 - share)
	for k, w in new.items():
		ws[k] = ws.get(k, 0.0) + w
	keep = sorted(ws.items(), key=lambda kv: -kv[1])[:4]
	tot = sum(w for _, w in keep) or 1.0
	for e in list(v.groups):
		o.vertex_groups[g[e.group]].remove([v.index])
	for k, w in keep:
		if o.vertex_groups.get(k) is None:
			o.vertex_groups.new(name=k)
		o.vertex_groups[k].add([v.index], w / tot, "REPLACE")


def _hat(s, n):
	"""How much each of a chain's n bones (from the top: bone k from joint k to k+1) carries a point at s (in bones
	down from the first joint). Returns ({k: w}, share): share < 1 above the first bone's middle (the rest stays on
	the old weights), and everything past the last bone's middle goes to the last bone."""
	out = {}
	for k in range(n):
		c = k + 0.5
		w = 1.0 if (k == n - 1 and s > c) else max(0.0, 1.0 - abs(s - c))
		if w > 0.0:
			out[k] = w
	return out, min(1.0, sum(out.values()))


def _add_chain(name, pts):
	"""Bones name_1..n from point to point (world), the last one as long as the one before."""
	bpy.context.view_layer.objects.active = ARM
	bpy.ops.object.mode_set(mode="EDIT")
	inv = ARM.matrix_world.inverted()
	tips = list(pts) + [pts[-1] + (pts[-1] - pts[-2])]
	prev = ARM.data.edit_bones.get("spine_03")
	for k in range(len(pts)):
		eb = ARM.data.edit_bones.new(f"{name}_{k + 1}")
		eb.head = inv @ tips[k]
		eb.tail = inv @ tips[k + 1]
		eb.parent = prev
		eb.use_deform = True
		prev = eb
	bpy.ops.object.mode_set(mode="OBJECT")


def cape_swing(n="armor_chest_cloak"):
	o = A.get(n)
	if o is None:
		return
	mw = o.matrix_world
	P = [mw @ v.co for v in o.data.vertices]
	zs = sorted(p.z for p in P)
	hem = zs[len(zs) // 50]  # (the lowest bits of a ragged hem don't count)
	mid = sorted(p.x for p in P if 0.45 < p.z < 0.7 and p.y > 0.0)
	lo, hi = mid[len(mid) // 20] * 0.8, mid[-len(mid) // 20 - 1] * 0.8
	cols = [lo + (hi - lo) * c / (CAPE_COLS - 1) for c in range(CAPE_COLS)]
	seg = (CAPE_TOP - hem) / CAPE_BONES

	def at(x, z):
		for r in (0.04, 0.07, 0.12, 0.2):
			near = [p for p in P if abs(p.x - x) < r and abs(p.z - z) < r and p.y > -0.05]
			if near:
				return Vector((x, sum(p.y for p in near) / len(near), z))
		return Vector((x, 0.2, z))
	for c, x in enumerate(cols):
		_add_chain(f"cloth_cape_{c}", [at(x, CAPE_TOP - k * seg) for k in range(CAPE_BONES)])
	for v, p in zip(o.data.vertices, P):
		s = (CAPE_TOP - p.z) / seg
		if s < -0.5:
			continue
		f = min(max((p.x - cols[0]) / (cols[1] - cols[0]), 0.0), CAPE_COLS - 1.0)
		c0 = min(int(f), CAPE_COLS - 2)
		t = f - c0
		ks, share = _hat(s, CAPE_BONES)
		tot = max(sum(ks.values()), 1e-6)
		new = {}
		for k, w in ks.items():
			new[f"cloth_cape_{c0}_{k + 1}"] = w * (1.0 - t) * share / tot
			new[f"cloth_cape_{c0 + 1}_{k + 1}"] = w * t * share / tot
		_blend_weights(o, v, {k: w for k, w in new.items() if w > 1e-4}, share)
	log("cape swing: chains at x", [round(x, 2) for x in cols], "hem", round(hem, 2), "bone", round(seg, 3))


def beard_swing():
	bones = {b.name: ARM.matrix_world @ b.head_local for b in ARM.data.bones if b.name.startswith("hair_braid_")}
	chains = {}
	for nm in sorted(bones, key=lambda s: int(s.rsplit("_", 1)[1])):
		chains.setdefault(nm.rsplit("_", 1)[0], []).append(bones[nm])
	if not chains:
		return
	log("braids", {c: [round(p.z, 2) for p in js] for c, js in chains.items()})

	def place(c, z):
		"""How many bones down chain c height z is (joints going down), and the chain's point there."""
		js = chains[c]
		if z >= js[0].z:
			return (js[0].z - z) / max(js[0].z - js[1].z, 1e-3), js[0]
		for k in range(len(js) - 1):
			if js[k + 1].z <= z:
				f = (js[k].z - z) / max(js[k].z - js[k + 1].z, 1e-3)
				return k + f, js[k].lerp(js[k + 1], f)
		return len(js) - 1 + (js[-1].z - z) / max(js[-2].z - js[-1].z, 1e-3), js[-1]
	for n in ("armor_head_beard", "armor_head_beardring"):
		o = A.get(n)
		if o is None or not o.data.vertices:
			continue
		mw = o.matrix_world
		bm = bmesh.new()
		bm.from_mesh(o.data)
		groups = [[v.index for v in g] for g in islands(bm)]
		bm.free()
		far = 0.0
		for g in groups:
			pts = [mw @ o.data.vertices[i].co for i in g]
			cen = sum(pts, Vector()) / len(pts)
			c = min(chains, key=lambda c: (place(c, cen.z)[1].xy - cen.xy).length)  # (its nearest braid)
			far = max(far, (place(c, cen.z)[1].xy - cen.xy).length)
			for i, p in zip(g, pts):
				s = place(c, (cen if n.endswith("ring") else p).z)[0] - 0.5  # (no swing above the first bone's middle)
				if s < -0.5:
					continue
				ks, share = _hat(s, len(chains[c]))
				tot = max(sum(ks.values()), 1e-6)
				_blend_weights(o, o.data.vertices[i], {f"{c}_{k + 1}": w * share / tot for k, w in ks.items()}, share)
		log("beard swing:", n, len(groups), "strands, farthest from its braid", round(far, 3))


def crest(seed, snapped=True):
	"""Guard 4's tall fan crest: seven chunky iron fins fanned front-to-back on the helmet's top, set 1 cm into it.
	(snapped=False: the Crucible Captain's, every fin whole.)"""
	o = A["armor_head_plate"]
	mw = o.matrix_world
	ys = [(mw @ v.co).y for v in o.data.vertices]
	top = max((mw @ v.co).z for v in o.data.vertices)
	cy = 0.5 * (min(ys) + max(ys)) + 0.01
	bm = bmesh.new()
	fins = 7
	for i in range(fins):
		a = math.radians(-62 + 124 * i / (fins - 1))  # (leaning from front to back, like a fan)
		L = 0.20 - 0.05 * abs(i - 3) / 3
		if i == 5 and snapped:
			L *= 0.45  # (snapped off)
		# (the Crucible Captain's: every other fin 5 mm thicker, so neighbouring fins' sides, which overlap at the root,
		# lie 2.5 mm apart and don't shimmer; guard 4's approved crest keeps its 2 mm)
		w0, w1, th = 0.034, 0.016, 0.012 + (0.002 if snapped else 0.005) * (i % 2)
		base = Vector((0, cy + math.sin(a) * 0.05, top - 0.012))
		dirv = Vector((0, math.sin(a), math.cos(a)))
		side = Vector((0, math.cos(a), -math.sin(a)))
		ring = []
		for t, w in ((0, w0), (L, w1)):
			c = base + dirv * t
			wob = 0.003 * noise.noise(Vector((i, t * 30, seed)))
			for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
				ring.append(bm.verts.new(c + side * (sy * w * 0.5 + wob) + Vector((sx * th * 0.5, 0, 0))))
		b, t_ = ring[:4], ring[4:]
		for k in range(4):
			bm.faces.new((b[k], b[(k + 1) % 4], t_[(k + 1) % 4], t_[k]))
		bm.faces.new(b[::-1])
		bm.faces.new(t_)
	# the crest's root: a chunky iron ridge the fins grow out of, sunk into the dome
	ridge = bmesh.ops.create_cube(bm, size=1.0)["verts"]
	for v in ridge:
		v.co = Vector((v.co.x * 0.03, cy + v.co.y * 0.16, top - 0.012 + v.co.z * 0.03))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	me = bpy.data.meshes.new("armor_head_crest")
	bm.to_mesh(me)
	bm.free()
	c = bpy.data.objects.new("armor_head_crest", me)
	bpy.context.scene.collection.objects.link(c)
	c.parent = ARM
	c.matrix_world = Matrix()
	me.materials.append(next(m for m in o.data.materials if m and m.name.startswith("iron_hammered")))
	# (UVs from the side, so the iron picture lies on the fins)
	uv = me.uv_layers.new(name="UVMap")
	for poly in me.polygons:
		for li in poly.loop_indices:
			p = me.vertices[me.loops[li].vertex_index].co
			uv.data[li].uv = (p.y * 2.5, p.z * 2.5)
	vg = c.vertex_groups.new(name="Head")
	vg.add(list(range(len(me.vertices))), 1.0, "REPLACE")
	c.modifiers.new("skeleton", "ARMATURE").object = ARM
	A["armor_head_crest"] = c


def horns(seed):
	"""The Watch Captain's two big iron horns (F988 step 4, owner Dec 4): out of the helmet's sides, sweeping back and
	a little up, the tips curling up. Chunky 7-sided tubes with a hand-made wobble (no perfect circles), a thick collar
	at the root, the root sunk 1.5 cm into the helmet (one join, no face on its face: rule 2)."""
	o = A["armor_head_plate"]
	mw = o.matrix_world
	pts = [mw @ v.co for v in o.data.vertices]
	top = max(p.z for p in pts)
	ys = [p.y for p in pts]
	cy = 0.5 * (min(ys) + max(ys))
	zr = top - 0.085
	bm = bmesh.new()
	N, K = 16, 7
	for side in (-1, 1):
		near = [p.x * side for p in pts if abs(p.z - zr) < 0.02 and abs(p.y - cy) < 0.05]
		root = Vector((side * (max(near) - 0.015), cy, zr))

		def at(t):
			return root + Vector((side * 0.14 * (1 - (1 - t) ** 2), 0.2 * t ** 1.4, 0.035 * t + 0.1 * t ** 3))
		rings = []
		for k in range(N + 1):
			t = k / N
			c = at(t)
			tan = (at(min(1, t + 0.02)) - at(max(0, t - 0.02))).normalized()
			nx = tan.cross(Vector((0, 0, 1))).normalized()
			ny = nx.cross(tan).normalized()
			r = 0.036 * (1 - t) ** 0.85 + 0.005 + 0.009 * math.exp(-((t - 0.1) / 0.035) ** 2)
			ring = []
			for j in range(K):
				a = 2 * math.pi * j / K
				wob = 1 + 0.12 * noise.noise(Vector((j * 1.7, t * 6, seed + side)))
				ring.append(bm.verts.new(c + (nx * math.cos(a) + ny * math.sin(a)) * r * wob))
			rings.append(ring)
		for k in range(N):
			for j in range(K):
				bm.faces.new((rings[k][j], rings[k][(j + 1) % K], rings[k + 1][(j + 1) % K], rings[k + 1][j]))
		bm.faces.new(rings[0][::-1])
		tip = bm.verts.new(at(1.0) + (at(1.0) - at(0.96)).normalized() * 0.02)
		for j in range(K):
			bm.faces.new((rings[N][j], rings[N][(j + 1) % K], tip))
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	me = bpy.data.meshes.new("armor_head_horns")
	bm.to_mesh(me)
	bm.free()
	c = bpy.data.objects.new("armor_head_horns", me)
	bpy.context.scene.collection.objects.link(c)
	c.parent = ARM
	c.matrix_world = Matrix()
	me.materials.append(next(m for m in o.data.materials if m and m.name.startswith("iron_hammered")))
	uv = me.uv_layers.new(name="UVMap")  # (along the horn, round it: the iron picture runs down its length)
	for poly in me.polygons:
		for li in poly.loop_indices:
			p = me.vertices[me.loops[li].vertex_index].co
			uv.data[li].uv = (abs(p.x) * 3 + p.y * 3, p.z * 3 + math.atan2(p.z - zr, p.y - cy) * 0.15)
	vg = c.vertex_groups.new(name="Head")
	vg.add(list(range(len(me.vertices))), 1.0, "REPLACE")
	c.modifiers.new("skeleton", "ARMATURE").object = ARM
	A["armor_head_horns"] = c


# ---------------------------------------------------------------- each guard's own damage
CH = ("armor_chest_plate", "armor_chest_leather", "armor_chest_rivet")
HD = ("armor_head_plate", "armor_head_band", "armor_head_rivet", "armor_head_nasal")
if B == 1:  # shield + mace (and the Crucible Captain)
	hole(HD, (0.13, -0.17, 1.0), 0.04, 11)
	hole(HD, (-0.06, -0.2, 1.13), 0.026, 12)
	hole(CH, (0.21, -0.23, 0.62), 0.07, 13, inner=0.6)
	dent("armor_chest_plate", (-0.11, -0.27, 0.82), 0.07, 0.006)
	dent("armor_head_plate", (-0.15, -0.08, 1.15), 0.06, 0.006)
	# (round 6, owner Nov 30: his left shoulder plate poked through the shield: "remove that whole left shoulder plate
	# and see how it looks". Every left shoulder lame, its rivets and the arm-side plates over it, like guard 3's right.)
	drop_islands("armor_chest_shoulder", lambda p: p.x > 0.24)
	if "armor_chest_shoulderrivet" in A:
		drop_islands("armor_chest_shoulderrivet", lambda p: p.x > 0.24)
	drop_islands("armor_chest_plate", lambda p: p.x > 0.36 and p.z > 0.76)
	drop_islands("armor_chest_plate", lambda p: 0.13 < p.x < 0.31 and 0.32 < p.z < 0.42 and p.y < 0.1)
	# (round 7, owner Nov 30, with pictures: "a round lump pokes through the shield's face": his left gauntlet's two
	# back-of-hand plates and their rivets, on top of his hand under the shield; "a shoulder plate edge sticks through
	# behind it": the plate cap still on top of his left shoulder (round 6 only took the ones further out the arm))
	drop_islands("armor_chest_gauntlet_plate", lambda p: 0.70 < p.x < 0.84 and p.z > 0.795)
	if "armor_chest_gauntlet_rivet" in A:
		drop_islands("armor_chest_gauntlet_rivet", lambda p: 0.70 < p.x < 0.84 and p.z > 0.79)
	drop_islands("armor_chest_plate", lambda p: 0.30 < p.x < 0.36 and p.z > 0.86)
	shorten_beard(0.8, 1)
	if not CAP:
		tatter("armor_chest_cloak", 1, 9, 0.2, 0.12, 0.05)
		tatter("armor_chest_banner", 1, 30, 0.38, 0.06, 0.04)
	rust_patches(1, 0.0)
elif B == 2:  # sword: half the helmet's face broken away
	cut(("armor_head_plate", "armor_head_band", "armor_head_rivet"),
		lambda p: p.x < 0.05 + 0.04 * noise.noise(Vector((0, p.y * 18, p.z * 18))) and p.y < 0.08 and p.z < 1.19
		+ 0.04 * noise.noise(Vector((p.x * 20, 2.0, 0))))
	cut(("armor_head_nasal",), lambda p: True)
	dent("armor_chest_plate", (0.1, -0.27, 0.78), 0.08, 0.007)
	dent("armor_chest_plate", (-0.16, -0.25, 0.66), 0.05, 0.005)
	dent("armor_head_plate", (0.14, -0.1, 1.1), 0.06, 0.006)
	hole(CH, (-0.12, 0.25, 0.78), 0.06, 21)
	drop_islands("armor_chest_gauntlet_plate", lambda p: 0.57 < p.x < 0.63)
	snug_helmet()
	cut(("armor_head_beard",), lambda p: True)  # (round 2, owner: no beard on guard 2, only the dried face)
	tatter("armor_chest_cloak", 2, 13, 0.3, 0.14, 0.06)
	tatter("armor_legs_apron", 2, 15, 0.08, 0.05, 0.03)
	tatter("armor_chest_banner", 2, 24, 0.42, 0.07, 0.05)
	rust_patches(2, 0.08)
elif B == 3:  # two-handed axe: bare dried right arm (and the Watch Captain)
	drop_islands("armor_chest_shoulder", lambda p: p.x < -0.24)
	drop_islands("armor_chest_plate", lambda p: p.x < -0.36 and p.z > 0.76)  # (the arm-side plates over the shoulder)
	drop_islands("armor_chest_gauntlet_plate", lambda p: -0.74 < p.x < -0.47)
	cut(("armor_chest_gauntlet_glove",), lambda p: -0.69 < p.x < -0.40)
	cut(("armor_chest_leather",), lambda p: p.x < -0.33 and p.z > 0.66)
	hole(CH, (-0.18, -0.24, 0.62), 0.055, 31)
	dent("armor_head_plate", (0.12, -0.15, 1.08), 0.07, 0.007)
	dent("armor_chest_plate", (0.14, -0.26, 0.84), 0.06, 0.006)
	shorten_beard(0.88, 3)
	if not CAP:
		tatter("armor_chest_cloak", 3, 7, 0.2, 0.08, 0.025)  # (round 2, owner: his cape looked broken; gentler rips)
		hug_cloak()  # (round 4, owner: it stood off his back in stiff steps, with gaps)
		cape_free()  # (round 5, owner: it followed his leg and stuck out at his shoulder)
		tatter("armor_chest_banner", 3, 30, 0.45, 0.08, 0.06)
	rust_patches(3, 0.04)
else:  # spear: tall fan crest, a side hole in the helmet
	crest(4)
	hole(HD, (0.21, -0.03, 1.12), 0.042, 41)
	hole(CH, (0.02, -0.25, 0.58), 0.05, 42)
	dent("armor_chest_plate", (-0.12, -0.27, 0.8), 0.07, 0.006)
	drop_islands("armor_chest_plate", lambda p: -0.32 < p.x < -0.15 and 0.38 < p.z < 0.48 and p.y > -0.05)
	drop_islands("armor_feet_sabaton", lambda p: p.x > 0.05 and p.y < -0.12 and p.z > 0.03 and p.z < 0.12)
	shorten_beard(0.66, 4)
	tatter("armor_chest_cloak", 4, 11, 0.15, 0.1, 0.07)
	hug_cloak()  # (round 4, owner: it stood off his back in stiff steps, with gaps)
	cape_free()  # (round 5, owner: it followed his leg and stuck out at his shoulder)
	tatter("armor_legs_apron", 4, 12, 0.1, 0.05, 0.04)
	tatter("armor_chest_banner", 4, 20, 0.4, 0.06, 0.05)
	rust_patches(4, 0.06)
if CAP:  # the captains: a long kept cape (a ragged hem only), and the crest or the horns
	tatter("armor_chest_cloak", G, 9, 0.1, 0.05, 0.0, rips=False)
	tatter("armor_chest_banner", G, 30, 0.42, 0.04, 0.0, rips=False)
	hug_cloak()
	cape_free()
	if G == 5:
		crest(5, snapped=False)
	else:
		horns(6)
clean_floaters()
cape_swing()  # (round 8, owner Nov 30: capes and beards swing a little as he moves)
beard_swing()

# ---------------------------------------------------------------- photos (review=<pic.png>): arms down like the game
REVIEW = OPT.get("review")
if REVIEW:
	bpy.context.view_layer.objects.active = ARM
	bpy.ops.object.mode_set(mode="POSE")
	for side in ("l", "r"):
		pb = ARM.pose.bones[f"upperarm_{side}"]
		h = pb.head.copy()
		rot = Matrix.Translation(h) @ Matrix.Rotation(math.radians(65) * (1 if pb.head.x > 0 else -1), 4, "Y") \
			@ Matrix.Translation(-h)
		pb.matrix = rot @ pb.matrix
		bpy.context.view_layer.update()
	bpy.ops.object.mode_set(mode="OBJECT")
	for n, o in BODY.items():
		if n.startswith(("body_head", "body_foot", "body_hand", "body_rings")):
			o.hide_render = True
	skin = flat_mat("dried_torso", (0.3, 0.22, 0.15), 1.0, "dried_torso_col.jpg")
	tile = flat_mat("dried_tile", (0.3, 0.22, 0.15), 1.0, "dried_skin_tile_col.png")
	for nd in tile.node_tree.nodes:
		if nd.type == "TEX_IMAGE":
			nd.projection = "BOX"
			tc = tile.node_tree.nodes.new("ShaderNodeTexCoord")
			mp = tile.node_tree.nodes.new("ShaderNodeMapping")
			mp.inputs["Scale"].default_value = (5, 5, 5)
			tile.node_tree.links.new(tc.outputs["Object"], mp.inputs["Vector"])
			tile.node_tree.links.new(mp.outputs["Vector"], nd.inputs["Vector"])
	rag = flat_mat("rag", (0.2, 0.12, 0.09), 1.0, "guard_apron_col.png")
	for n, m in (("body_torso", skin), ("body_shirt", tile), ("body_pants", rag), ("body_shorts", rag), ("body_eyes", M_VOID)):
		if n in BODY:
			BODY[n].data.materials.clear()
			BODY[n].data.materials.append(m)
	hair = A.get("armor_head_hair")
	if hair:
		hair.data.materials.clear()
		hair.data.materials.append(flat_mat("dried_head", (0.3, 0.22, 0.15), 1.0, "dried_head_col.jpg"))
	scene = bpy.context.scene
	scene.render.engine = "BLENDER_EEVEE"
	scene.world = bpy.data.worlds.new("w")
	scene.world.use_nodes = True
	scene.world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.32, 0.3, 0.28, 1)
	scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.9
	for rot, e in (((50, 0, -30), 3.2), ((60, 0, 150), 1.6)):
		sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
		sun.data.energy = e
		sun.rotation_euler = [math.radians(a) for a in rot]
		scene.collection.objects.link(sun)
	scene.view_settings.view_transform = "Standard"
	scene.render.resolution_x, scene.render.resolution_y = 520, 640
	cam = bpy.data.objects.new("rcam", bpy.data.cameras.new("rcam"))
	cam.data.type = "ORTHO"
	scene.collection.objects.link(cam)
	scene.camera = cam
	for tag, loc, aim, scale in (("front", (0, -4, 0.68), 0.68, 1.45), ("side", (-4, 0, 0.68), 0.68, 1.45),
			("back", (0, 4, 0.68), 0.68, 1.45), ("head", (1.3, -3.2, 1.08), 1.08, 0.6), ("chest", (0.1, -4, 0.75), 0.75, 0.55)):
		A["armor_head_beard"].hide_render = tag == "chest"
		aim = Vector((0, 0, aim))
		cam.location = Vector(loc)
		cam.data.ortho_scale = scale
		cam.rotation_euler = (aim - cam.location).to_track_quat("-Z", "Y").to_euler()
		scene.render.filepath = str(Path(REVIEW).with_name(Path(REVIEW).stem + f"_{tag}.png"))
		bpy.ops.render.render(write_still=True)
	log("REVIEW", REVIEW)
	for pb in ARM.pose.bones:
		pb.matrix_basis = Matrix()
	bpy.context.view_layer.update()

# ---------------------------------------------------------------- export: skeleton + the guard's pieces only
for o in list(BODY.values()):
	bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.object.select_all(action="DESELECT")
ARM.select_set(True)
for o in A.values():
	o.data.validate(clean_customdata=False)
	o.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_yup=True, export_skins=True,
	export_animations=False, export_apply=False, export_image_format="JPEG", export_image_quality=88)
import glb_jpeg_fix  # noqa: E402  (Godot shows Blender's JPEG pictures white without it: F164)
glb_jpeg_fix.fix(OUT)
log("DONE", OUT, [(o.name, len(o.data.polygons)) for o in A.values()])
