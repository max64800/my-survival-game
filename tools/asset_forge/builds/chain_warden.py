# The Chain Warden's outfit (F1305, Claude, Dec 8, 2026): an undead dwarf forge overseer.
#
#   blender --background --factory-startup --python tools/asset_forge/builds/chain_warden.py -- [review=<pic.png>]
#
# Writes assets/characters/dwarf/armor_chainwarden_plate.glb (skeleton + armor_<slot>_* pieces, like the guards').
# Concept: assets/concepts/creatures/new_enemies/chain_warden_v2.png. Slim and hunched, NOT bulky armour:
#   * a hood: built here by script, a cloth shell round his head, open at the face, a point at the back, falling
#     to a short cowl over his shoulders (pushed 1.5 cm outside his coat and body: no shimmer).
#   * a long ragged coat: the Iron King's leather coat, cloak and underskirt (our own hand-built pieces, already
#     skinned), re-cut ragged (rips, moth holes, a torn hem) and repainted in dark patched rug cloth.
#   * a leather forge apron (the king's apron, orange worn hide; the game adds an ember glow), his belt (rusty).
#   * leather gloves (the king's gauntlet gloves) and the hide boots.
# His braided grey beard with iron rings and the glowing eyes are the dwarf body's own (coloured in the game:
# src/combat/chain_warden.gd). The chain and hook are a separate model: chain_warden_hook.py.
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector, kdtree, noise
from mathutils.bvhtree import BVHTree

HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parents[1]))
ROOT = HERE.parents[3]
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OPT = dict(a.split("=", 1) for a in ARGS if "=" in a)
DW = ROOT / "assets" / "characters" / "dwarf"
KIT = ROOT / "assets" / "textures" / "kit"
OUT = str(DW / "armor_chainwarden_plate.glb")
KEEP_KING = ("armor_chest_cloak", "armor_chest_leather", "armor_legs_underskirt",
	"armor_chest_belt", "armor_chest_gauntlet_glove")  # (round 4, owner: no apron at his front)
KEEP_HIDE = ("armor_feet_leather",)
GAP = 0.015  ## m: the hood keeps this far outside his coat and body (1 cm is the no-shimmer least)


def log(*a):
	print("CW", *a, flush=True)


# ---------------------------------------------------------------- load: our dwarf's body, the pieces we reuse
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(DW / "dwarf_body.glb"))
ARM = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
BODY = {o.name: o for o in bpy.context.scene.objects if o.type == "MESH"}
log("body parts", sorted(BODY))
A = {}


def take(path, keep):
	before = set(bpy.context.scene.objects)
	bpy.ops.import_scene.gltf(filepath=str(path))
	new = [o for o in bpy.context.scene.objects if o not in before]
	for o in new:
		base = o.name.split(".")[0]
		if o.type == "MESH" and base in keep:
			mw = o.matrix_world.copy()
			o.parent = ARM
			o.matrix_world = mw
			for m in o.modifiers:
				if m.type == "ARMATURE":
					m.object = ARM
			o.name = base
			A[base] = o
	for o in new:
		if o.name not in A:
			bpy.data.objects.remove(o, do_unlink=True)


take(DW / "armor_ironking_plate.glb", KEEP_KING)
take(DW / "armor_hide.glb", KEEP_HIDE)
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


def cut(n, test):
	"""Delete every face of piece n whose middle passes test(world point)."""
	o = A[n]
	bm = bm_of(o)
	mw = o.matrix_world
	dead = [f for f in bm.faces if test(mw @ f.calc_center_median())]
	bmesh.ops.delete(bm, geom=dead, context="FACES")
	bm_put(o, bm)
	log("cut", n, len(dead))


def tatter(n, seed, strips, hem_z, hem_amp, holes, rip_h=0.2):
	"""Rotten cloth: vertical rips up from the hem (rip_h m high), a ragged hem, moth holes."""
	off = Vector((seed * 3.1, seed * 7.7, 0))

	def gone(p):
		rip = noise.noise(Vector((p.x * strips + p.y * strips, 0, 0)) + off) > 0.45 and p.z < hem_z + rip_h
		hem = p.z < hem_z + hem_amp * noise.noise(Vector((p.x * 22 + p.y * 9, 0, 0)) + off)
		moth = noise.noise(p * 30 + off) > 1 - holes
		return rip or hem or moth
	cut(n, gone)


def img(path):
	return bpy.data.images.load(str(path), check_existing=True)


def lin(*c):
	"""A colour as you see it on screen (sRGB) -> the number Blender and the glb store (linear)."""
	return tuple(x ** 2.2 for x in c)


def tex_mat(name, path, scale=1.0, tint=(1, 1, 1), rough=0.95):
	m = bpy.data.materials.new(name)
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Roughness"].default_value = rough
	b.inputs["Metallic"].default_value = 0.0
	t = m.node_tree.nodes.new("ShaderNodeTexImage")
	t.image = img(path)
	if scale != 1.0:
		tc = m.node_tree.nodes.new("ShaderNodeTexCoord")
		mp = m.node_tree.nodes.new("ShaderNodeMapping")
		mp.inputs["Scale"].default_value = (scale, scale, 1)
		m.node_tree.links.new(tc.outputs["UV"], mp.inputs["Vector"])
		m.node_tree.links.new(mp.outputs["Vector"], t.inputs["Vector"])
	m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
	m.diffuse_color = (*tint, 1)
	return m


def flat_mat(name, rgb, rough=0.9):
	m = bpy.data.materials.new(name)
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Base Color"].default_value = (*rgb, 1)
	b.inputs["Roughness"].default_value = rough
	b.inputs["Metallic"].default_value = 0.0
	m.diffuse_color = (*rgb, 1)
	return m


def paint(n, mat):
	o = A[n]
	o.data.materials.clear()
	o.data.materials.append(mat)
	for p in o.data.polygons:
		p.material_index = 0


# ---------------------------------------------------------------- the coat: ragged, dark patched rug cloth
M_COAT = tex_mat("warden_coat", KIT / "rugcloth_dark.png", 2.0)
M_LEATHER = tex_mat("warden_leather", KIT / "leather_dark.png", 2.0)
M_RUST = tex_mat("warden_rust", KIT / "rust_a.png", 3.0)
for n in ("armor_chest_cloak", "armor_chest_leather", "armor_legs_underskirt"):
	paint(n, M_COAT)
paint("armor_chest_gauntlet_glove", M_LEATHER)
paint("armor_feet_leather", M_LEATHER)
belt = A["armor_chest_belt"]
for i, m in enumerate(belt.data.materials):  # (leather stays leather, the iron trim goes rust)
	belt.data.materials[i] = M_RUST if m and "iron" in m.name else M_LEATHER

def snug(n, onto, gap=0.008):
	"""Shrink piece n level (x, y) round its middle until it sits gap m outside piece onto (the belt sat on the
	king's chest plate, which the warden hasn't: the model check found it floating 1.4 cm off his coat)."""
	o, t = A[n], A[onto]
	tp = [t.matrix_world @ v.co for v in t.data.vertices]
	tn = [(t.matrix_world.to_3x3() @ v.normal).normalized() for v in t.data.vertices]
	kd = kdtree.KDTree(len(tp))
	for i, q in enumerate(tp):
		kd.insert(q, i)
	kd.balance()
	mw = o.matrix_world
	base = [mw @ v.co for v in o.data.vertices]
	mid = sum(base, Vector()) / len(base)
	f = 1.0
	while f > 0.8:
		g = f - 0.005
		gaps = []
		for p in base:
			q = Vector((mid.x + (p.x - mid.x) * g, mid.y + (p.y - mid.y) * g, p.z))
			_, j, _d = kd.find(q)
			gaps.append((q - tp[j]).dot(tn[j]))
		if min(gaps) < gap:
			break
		f = g
	inv = mw.inverted()
	for v, p in zip(o.data.vertices, base):
		v.co = inv @ Vector((mid.x + (p.x - mid.x) * f, mid.y + (p.y - mid.y) * f, p.z))
	o.data.update()
	log("snug", n, "x%.3f" % f)


snug("armor_chest_belt", "armor_chest_leather")
tatter("armor_chest_cloak", 3, 9, 0.12, 0.10, 0.05)
tatter("armor_legs_underskirt", 5, 14, 0.17, 0.05, 0.04)


def skin_like_body(o, bones, at=None, names=("body_head", "body_torso", "body_shirt")):
	"""The project's skin copy: every point of o takes the bones of the nearest body points (8, by nearness, top 4
	kept), only from `bones`. at: one point for the whole part (a hard iron part moves as one, never bends)."""
	bpts, bws = [], []
	for n in names:
		b = BODY[n]
		gn = {vg.index: vg.name for vg in b.vertex_groups}
		for v in b.data.vertices:
			w_ = {gn[g.group]: g.weight for g in v.groups if g.weight > 0.0 and gn[g.group] in bones}
			if w_:
				bpts.append(b.matrix_world @ v.co)
				bws.append(w_)
	kd = kdtree.KDTree(len(bpts))
	for i, p in enumerate(bpts):
		kd.insert(p, i)
	kd.balance()

	def mix(p):
		acc = {}
		for _, j, dist in kd.find_n(p, 8):
			for b, w in bws[j].items():
				acc[b] = acc.get(b, 0.0) + w / (dist + 0.01)
		top = sorted(acc.items(), key=lambda kv: -kv[1])[:4]
		tot = sum(w for _, w in top) or 1.0
		return {b: w / tot for b, w in top}
	fixed = mix(at) if at is not None else None
	groups = {}
	for i, v in enumerate(o.data.vertices):
		for b, w in (fixed or mix(o.matrix_world @ v.co)).items():
			if b not in groups:
				groups[b] = o.vertex_groups.get(b) or o.vertex_groups.new(name=b)
			groups[b].add([i], w, "REPLACE")
	o.parent = ARM
	am = o.modifiers.new("arm", "ARMATURE")
	am.object = ARM
	log("bones", o.name, sorted(groups))




# ---------------------------------------------------------------- round 4 (owner, Dec 9): iron and wear
# Forge iron mask with ember eye slits, a chain wound tight round his right forearm, a rusty riveted plate on that
# shoulder, short chains + padlocks on his belt and shoulders, a big ring of iron keys, patches, stitches and burns.
M_IRON = tex_mat("warden_iron", KIT / "iron_a.png", 6.0, rough=0.6)
M_IRON_D = tex_mat("warden_iron_dark", KIT / "iron_dark.png", 8.0, rough=0.65)
M_RUST_B = tex_mat("warden_rust_b", KIT / "rust_b.png", 6.0)
M_GLOW = flat_mat("warden_slit_glow", lin(1.0, 0.45, 0.12), 0.5)
M_GLOW.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = (*lin(1.0, 0.45, 0.12), 1)
M_GLOW.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 4.0
LINK_R = 0.0135  ## m: a small link's ring (owner's recipe: ~1.6 cm with its bar)
LINK_BAR = 0.003  ## m: the bar's half thickness (0.6 cm bar)
LINK_LONG = 1.3  ## links are this much longer along the chain than across
LINK_STEP = 2 * (LINK_R * LINK_LONG - LINK_BAR)  ## m from link to link: each one's ends sit in the next one's ends
LINK_HALF = (LINK_R + LINK_BAR) * math.sin(math.radians(45))  ## how far a link tipped 45 degrees stands off its path


def world_pts(objs):
	pts = []
	for o in objs:
		mw = o.matrix_world
		pts += [mw @ v.co for v in o.data.vertices]
	return pts


CLOTHES = world_pts([A[n] for n in A] + [BODY[n] for n in BODY if n.startswith("body_") and not n.startswith("body_foot")])
# (only body_ meshes: the body file also holds a hidden 1 m helper sphere, which put the first belt chains 85 cm out)


def new_obj(name, bm, mats, uv=8.0):
	"""A part from a bmesh: box-mapped pictures (uv: repeats per metre), outward faces, smooth-ish shading."""
	bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
	lay = bm.loops.layers.uv.verify()
	for f in bm.faces:
		ax = max(range(3), key=lambda i: abs(f.normal[i]))
		a, b = [i for i in range(3) if i != ax]
		for lp in f.loops:
			lp[lay].uv = (lp.vert.co[a] * uv, lp.vert.co[b] * uv)
	me = bpy.data.meshes.new(name)
	bm.to_mesh(me)
	bm.free()
	o = bpy.data.objects.new(name, me)
	bpy.context.scene.collection.objects.link(o)
	for m in mats:
		o.data.materials.append(m)
	return o


def join(name, objs):
	"""Several parts -> one piece (their bones kept by name)."""
	bpy.ops.object.select_all(action="DESELECT")
	for o in objs:
		o.select_set(True)
	bpy.context.view_layer.objects.active = objs[0]
	if len(objs) > 1:
		bpy.ops.object.join()
	o = bpy.context.view_layer.objects.active
	o.name = o.data.name = name
	A[name] = o
	return o


def lump(bm, verts, amt, seed):
	"""Hand-made: nudge every point a little (no perfect circles or boxes)."""
	off = Vector((seed * 1.7, seed * 0.3, seed * 2.9))
	for v in verts:
		v.co += noise.noise_vector(v.co * 60 + off) * amt


def add_link(bm, c, t, n, r_ring=LINK_R, bar=LINK_BAR, long=LINK_LONG, U=12, V=6):
	"""One oval chain link round c: its long side along t, its ring's flat side facing n."""
	t = t.normalized()
	n = (n - t * n.dot(t)).normalized()
	s = n.cross(t)
	ring = []
	for i in range(U):
		u = math.tau * i / U
		d = (t * math.cos(u) * long + s * math.sin(u)).normalized()
		mid = c + t * math.cos(u) * r_ring * long + s * math.sin(u) * r_ring
		ring.append([bm.verts.new(mid + (d * math.cos(math.tau * j / V) + n * math.sin(math.tau * j / V)) * bar)
			for j in range(V)])
	for i in range(U):
		for j in range(V):
			bm.faces.new((ring[i][j], ring[(i + 1) % U][j], ring[(i + 1) % U][(j + 1) % V], ring[i][(j + 1) % V]))


def resample(path, step):
	"""Points every `step` m along a line of points."""
	out, left = [path[0]], 0.0
	for a, b in zip(path, path[1:]):
		seg = (b - a).length
		while left + step <= seg:
			left += step
			out.append(a.lerp(b, left / seg))
		left -= seg
	return out


def chain_along(bm, path, up_of, step=LINK_STEP):
	"""Links along a line of points, each one's long side along it, tipped +45 / -45 degrees in turn from lying flat
	on up_of(point) (owner's recipe: so the turns lie side by side and read as a real chain). Returns the centres."""
	pts = resample(path, step)
	for k, c in enumerate(pts):
		t = (pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]).normalized()
		n0 = up_of(c)
		n0 = (n0 - t * n0.dot(t)).normalized()
		a = math.radians(45 if k % 2 == 0 else -45)
		add_link(bm, c, t, n0 * math.cos(a) + t.cross(n0) * math.sin(a))
	return pts


def hang_up(c):
	"""A hanging chain's links lie flat facing out from his middle."""
	h = Vector((c.x, c.y - 0.02, 0))
	return h.normalized() if h.length > 1e-4 else Vector((0, -1, 0))


# ---- the skull (owner, Dec 9, round 4b: "a scary skeleton, or half skeleton, half zombie", skull face, no mask):
# a big chunky skull (it fills the hood: the last skeleton's thin bones were "really bad"), deep sockets with ember
# eyes, an open jaw of heavy teeth, his neck bones, and torn patches of dried grey-green skin on his left side
M_BONE = flat_mat("warden_bone", lin(0.7, 0.62, 0.47), 0.8)  # (round 4b: a stone-block picture made it look tiled)
M_BONE_D = flat_mat("warden_bone_d", lin(0.4, 0.33, 0.24), 0.9)  # (stained hollows round the sockets)
M_SOCKET = flat_mat("warden_socket", lin(0.04, 0.03, 0.025), 1.0)
M_SKIN = tex_mat("warden_skin", ROOT / "assets/textures/kings_guard/dried_skin_tile_col.png", 3.0, tint=(0.55, 0.62, 0.45))
M_EYE = flat_mat("warden_eye_glow", lin(1.0, 0.45, 0.12), 0.5)
SC = Vector((0.0, 0.035, 1.105))  ## the skull's middle
SRX, SRY, SRZ = 0.15, 0.158, 0.135  ## its half sizes (a dwarf-sized skull: wide and heavy)
SOCKETS = [Vector((s * 0.056, 0, 1.083)) for s in (-1, 1)]
SOCK_R, SOCK_D = 0.044, 0.05
NOSE = Vector((0, 0, 1.028))
TEETH_Z = 0.99  ## the upper teeth's top: the skull's face ends here


def gauss(x, z, c, r):
	return math.exp(-((x - c.x) ** 2 + (z - c.z) ** 2) / (r * r))


bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=72, v_segments=48, radius=1.0)
for v in bm.verts:
	d = v.co.copy()
	p = Vector((SC.x + d.x * SRX, SC.y + d.y * SRY, SC.z + d.z * SRZ))
	front = max(0.0, -d.y)
	# the face narrows below the cheeks; the back of the skull bulges
	t = min(1.0, max(0.0, (1.07 - p.z) / 0.08))
	p.x *= 1.0 - 0.2 * t * front ** 0.5
	if p.z < TEETH_Z and p.y < SC.y:  # the face's bottom edge: flat, where the teeth sit
		p.z = TEETH_Z - 0.004 * (1 - front)
	if p.z < 0.985:  # (behind: the skull's base)
		p.z = 0.985 + (p.z - 0.985) * 0.35
	p.y += 0.012 * max(0.0, d.y) ** 2  # the back of the head
	if front > 0.2:
		x, z = p.x, p.z
		p.y -= 0.018 * math.exp(-((z - 1.128) / 0.014) ** 2) * max(0.0, 1 - (abs(x) / 0.12) ** 4)  # the brow ridge
		for c in SOCKETS:
			g = gauss(x, z, c, SOCK_R)
			p.y += SOCK_D * min(1.0, g * 1.6) ** 0.7 * front
		g = math.exp(-(x / 0.017) ** 2 - ((z - NOSE.z) / 0.024) ** 2) * (1.0 if z < NOSE.z + 0.012 else 0.8)
		p.y += 0.03 * g * front
		for s in (-1, 1):  # the cheekbones
			p.x += s * 0.012 * gauss(x, z, Vector((s * 0.1, 0, 1.04)), 0.03) * (1 if x * s > 0 else 0)
			p.y -= 0.008 * gauss(x, z, Vector((s * 0.085, 0, 1.04)), 0.025)
	p += d * 0.004 * noise.noise(d * 4.0 + Vector((1.3, 7.1, 2.2)))  # hand-made, not a perfect ball
	v.co = p
SKULL = new_obj("armor_head_skull", bm, [M_BONE, M_SOCKET, M_SKIN, M_BONE_D])
# the sockets and the nose hole dark inside
for f in SKULL.data.polygons:
	c = f.center
	g = max(gauss(c.x, c.z, s, SOCK_R) for s in SOCKETS)
	deep = g > 0.38 or (abs(c.x) < 0.016 and abs(c.z - NOSE.z) < 0.022)
	if deep and c.y < SC.y:
		f.material_index = 1
	elif (g > 0.12 or (abs(c.x) < 0.03 and abs(c.z - NOSE.z) < 0.035)) and c.y < SC.y:
		f.material_index = 3
skull_parts = [SKULL]


def tooth(bm, top, down, w, seed):
	r = bmesh.ops.create_cube(bm, size=1.0)
	ln = 0.024 + 0.004 * noise.noise(Vector((seed, 2.0, 0)))
	for v in r["verts"]:
		c = v.co.copy()
		taper = 0.75 if c.z < 0 else 1.0
		v.co = top + Vector((c.x * w * taper, c.y * 0.014 * taper, 0)) + down * ((0.5 - c.z) * ln)
	lump(bm, r["verts"], 0.0015, seed)


# the upper teeth: chunky, a few missing, along the face's bottom edge
bm = bmesh.new()
sv = [SKULL.matrix_world @ v.co for v in SKULL.data.vertices]
for k in range(-4, 5):
	if k in (-3, 2):
		continue  # (gaps: missing teeth)
	a = math.radians(k * 11.5)
	dirh = Vector((math.sin(a), -math.cos(a), 0))
	edge = [q for q in sv if abs(q.z - TEETH_Z) < 0.01 and (Vector((q.x, q.y - SC.y, 0)).normalized()).dot(dirh) > 0.995]
	rr = max([(Vector((q.x, q.y - SC.y, 0))).length for q in edge] or [0.13])
	top = Vector((0, SC.y, TEETH_Z + 0.004)) + dirh * (rr - 0.008)
	tooth(bm, top, Vector((0, 0, -1)), 0.017 if abs(k) < 2 else 0.015, k)
skull_parts.append(new_obj("teeth_up", bm, [M_BONE]))
# the jaw: a heavy U of bone, hanging a little open, lower teeth along it
bm = bmesh.new()
JA = 76
path = []
for k in range(-JA, JA + 1, 4):
	a = math.radians(k)
	s = abs(k) / JA
	path.append(Vector((0.108 * math.sin(a), SC.y - 0.133 * math.cos(a) + 0.02 * s, 0.925 + 0.1 * s ** 2.2)))
prev = None
for i, p in enumerate(path):
	t = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
	side = t.cross(Vector((0, 0, 1))).normalized()
	ring = []
	hgt = 0.024 + 0.012 * (abs(i - len(path) // 2) / (len(path) // 2))  # (taller toward the hinges)
	for j in range(8):
		b = math.tau * j / 8
		ring.append(bm.verts.new(p + side * 0.013 * math.cos(b) + Vector((0, 0, 1)) * hgt * 0.5 * math.sin(b)))
	if prev:
		for j in range(8):
			bm.faces.new((prev[j], prev[(j + 1) % 8], ring[(j + 1) % 8], ring[j]))
	else:
		bm.faces.new(list(reversed(ring)))
	prev = ring
bm.faces.new(prev)
lump(bm, list(bm.verts), 0.002, 77)
for k in range(-3, 4):
	if k == 1:
		continue
	a = math.radians(k * 13)
	top = Vector((0.108 * math.sin(a), SC.y - 0.133 * math.cos(a), 0.925 + 0.1 * (abs(k * 13) / JA) ** 2.2 + 0.014))
	tooth(bm, top, Vector((0, 0, 1)), 0.015, 40 + k)
JAW = new_obj("armor_head_jaw", bm, [M_BONE, M_SOCKET, M_SKIN, M_BONE_D])
skull_parts.append(JAW)
# zombie skin: torn patches of dried skin over his left cheek, brow and jaw (and a scrap on the right)
for o, seed in ((SKULL, 1.0), (JAW, 5.0)):
	for f in o.data.polygons:
		c = o.matrix_world @ f.center
		if f.material_index == 1:
			continue
		n = noise.noise(c * 9 + Vector((seed, 0, 0))) + 0.35 * noise.noise(c * 30)
		left = c.x > 0.01 + 0.03 * n and n > -0.35 and c.y < SC.y + 0.08
		scrap = c.x < -0.06 and c.z > 1.13 and n > 0.25
		if left or scrap:
			f.material_index = 2
	me = o.data  # (the skin stands a little off the bone: a ragged flesh edge where it tore)
	up = {}
	for f in me.polygons:
		if f.material_index == 2:
			for vi in f.vertices:
				up[vi] = f.normal
	for vi, nrm in up.items():
		me.vertices[vi].co += nrm * 0.0025
# the ember eyes, deep in the sockets
bm = bmesh.new()
for c in SOCKETS:
	r = bmesh.ops.create_uvsphere(bm, u_segments=12, v_segments=8, radius=0.017)
	ys = min(q.y for q in sv if abs(q.x - c.x) < 0.006 and abs(q.z - c.z) < 0.006)
	for v in r["verts"]:
		v.co += Vector((c.x, ys + 0.002, c.z))
EYES = new_obj("armor_head_eyeglow", bm, [M_EYE])
# the neck: three heavy bones from his shoulders up into the skull
NECK0 = max((BODY["body_torso"].matrix_world @ v.co).z for v in BODY["body_torso"].data.vertices
	if abs((BODY["body_torso"].matrix_world @ v.co).x) < 0.05) - 0.03
bm = bmesh.new()
for k in range(3):
	z0 = NECK0 + k * (0.995 - NECK0) / 3
	r = bmesh.ops.create_cone(bm, cap_ends=True, segments=10, radius1=0.036, radius2=0.032, depth=(0.995 - NECK0) / 3 + 0.004)
	for v in r["verts"]:
		v.co += Vector((0, 0.045, z0 + (0.995 - NECK0) / 6))
	lump(bm, r["verts"], 0.003, 90 + k)
	r = bmesh.ops.create_cube(bm, size=1.0)  # its spike at the back
	for v in r["verts"]:
		v.co = Vector((v.co.x * 0.016, 0.045 + 0.035 + v.co.y * 0.04, z0 + (0.995 - NECK0) / 6 + v.co.z * 0.014))
	lump(bm, r["verts"], 0.002, 95 + k)
skull_parts.append(new_obj("neck", bm, [M_BONE]))
SKULL = join("armor_head_skull", skull_parts)
for p_ in SKULL.data.polygons:
	p_.use_smooth = True  # (round bone, no flat facets)
log("skull", len(SKULL.data.polygons), "neck from", round(NECK0, 3))


# ---------------------------------------------------------------- the hood (a shell round his skull, cowl to the shoulders)
# (round 4b: fitted round the skull: the old big dwarf hair and head are hidden now, so the hood hugs the bone)
hp = [SKULL.matrix_world @ v.co for v in SKULL.data.vertices]
skull = [p for p in hp if p.z > 0.98]
lo = Vector([min(p[i] for p in skull) for i in range(3)])
hi = Vector([max(p[i] for p in skull) for i in range(3)])
C = (lo + hi) / 2
R = (hi - lo) / 2
C.z = lo.z + 0.02  ## the skull's middle sits low (only its top half is above 0.98 m)
R.z = hi.z - C.z
log("skull", tuple(round(x, 3) for x in C), tuple(round(x, 3) for x in R))
COWL_Z = 0.84  ## m: where the cowl ends on his shoulders
HOOD_ROOM = 0.004  ## m the dome stands off the skull before the hair push (was 2-3 cm: "too bulky")
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=28, v_segments=18, radius=1.0, calc_uvs=True)
for v in bm.verts:
	d = v.co.copy()
	h = Vector((d.x, d.y, 0))
	if d.z >= 0:  # the dome: close round the skull (round 4, owner: "too bulky": the hair push below keeps it out)
		p = Vector((C.x + d.x * (R.x + HOOD_ROOM), C.y + d.y * (R.y + HOOD_ROOM), C.z + d.z * (R.z + HOOD_ROOM)))
		k = max(0.0, d.normalized().dot(Vector((0, 0.55, 0.83))) - 0.75) / 0.25  # the point at the back
		p += Vector((0, 0.45, 0.9)) * 0.03 * k * k
	else:  # the cowl: falls to his shoulders, hardly flaring
		t = -d.z
		w = 1.0 + 0.18 * t ** 2
		hd = h.normalized() if h.length > 1e-6 else Vector((0, 1, 0))
		p = Vector((C.x + hd.x * (R.x + HOOD_ROOM) * w, C.y + hd.y * (R.y + HOOD_ROOM) * w, C.z - t * (C.z - COWL_Z)))
	# a lumpy hand-made shape, no perfect ellipsoid
	p += d * 0.005 * noise.noise(d * 3.0 + Vector((4.2, 1.1, 0.3)))
	v.co = p
# the face opening (face and beard show) and the open bottom
dead = []
for f in bm.faces:
	c = f.calc_center_median()
	front = (c.y - C.y) / max(0.01, (c - Vector((C.x, C.y, c.z))).length)
	edge = 0.025 * noise.noise(c * 18)
	if front < -0.42 + edge and c.z < C.z + R.z * 0.55:
		dead.append(f)
	elif c.z < COWL_Z + 0.006:
		dead.append(f)
bmesh.ops.delete(bm, geom=dead, context="FACES")
hood_me = bpy.data.meshes.new("armor_head_hood")
bm.to_mesh(hood_me)
bm.free()
HOOD = bpy.data.objects.new("armor_head_hood", hood_me)
bpy.context.scene.collection.objects.link(HOOD)
A["armor_head_hood"] = HOOD
tatter("armor_head_hood", 11, 14, COWL_Z, 0.035, 0.025, rip_h=0.05)  # (a ragged hem, a few moth holes)

# push the hood outside his coat and body (no two surfaces in the same place)
pts, nrm = [], []
for o in [A["armor_chest_leather"], A["armor_chest_cloak"], BODY["body_torso"], BODY["body_shirt"], SKULL]:
	mw = o.matrix_world
	nm = mw.to_3x3().inverted().transposed()
	for v in o.data.vertices:
		pts.append(mw @ v.co)
		nrm.append((nm @ v.normal).normalized())
KDS = kdtree.KDTree(len(pts))
for i, p in enumerate(pts):
	KDS.insert(p, i)
KDS.balance()
moved = 0
for _ in range(3):
	for v in HOOD.data.vertices:
		_, j, _d = KDS.find(v.co)
		s = (v.co - pts[j]).dot(nrm[j])
		if s < GAP:
			v.co += nrm[j] * (GAP - s)
			moved += 1
log("hood pushed out", moved)
# (round 2: hair tips poked through the dome: nearest-point pushing misses thin strands) every dome point sits GAP
# further from the skull's middle than any hair/head point in its direction
HKD = kdtree.KDTree(len(hp))
for i, q in enumerate(hp):
	HKD.insert(q, i)
HKD.balance()
grown = 0
for v in HOOD.data.vertices:
	d = v.co - C
	if v.co.z < C.z - 0.05 or d.length < 1e-6:
		continue
	u = d.normalized()
	far = max(((hp[j] - C).dot(u) for _, j, _d in HKD.find_range(v.co, 0.07)), default=0.0)
	if d.length < far + GAP:
		v.co = C + u * (far + GAP)
		grown += 1
log("hood dome grown over hair", grown)
sm = HOOD.modifiers.new("thick", "SOLIDIFY")
sm.thickness = 0.006  # (thin cloth)
sm.offset = 1.0
bpy.context.view_layer.objects.active = HOOD
HOOD.select_set(True)
bpy.ops.object.modifier_apply(modifier="thick")
poke = 0
for q in hp:  # the check: no head/hair point may stand outside the hood's dome
	d = q - C
	if q.z > C.z + 0.04 and d.length > 1e-6:
		u = d.normalized()
		hit, _loc, _n, _i = HOOD.ray_cast(C, u, distance=1.0)
		if hit and (_loc - C).length < d.length + 0.005:
			poke += 1
log("hair points through the hood", poke)
for p in HOOD.data.polygons:
	p.use_smooth = True
HOOD.data.materials.append(M_COAT)

# (round 1: hair and arm bones crept into the hood)
skin_like_body(HOOD, ("Head", "neck_01", "spine_03", "spine_02", "clavicle_l", "clavicle_r"))
for o in (SKULL, EYES):
	skin_like_body(o, ("Head",), at=Vector((0, 0, 1.08)))
	A[o.name] = o



# ---- the chain wound tight round his right forearm (owner's recipe: small links, long side along the chain,
# tipped +45 / -45 in turn, the turns lying side by side)
sk = ARM.data.bones
E = ARM.matrix_world @ sk["lowerarm_r"].head_local
Wr = ARM.matrix_world @ sk["hand_r"].head_local
ax = (Wr - E).normalized()
L = (Wr - E).length
b1 = ax.cross(Vector((0, 0, 1))).normalized()
b2 = ax.cross(b1)
near = [(p, (p - E).dot(ax)) for p in CLOTHES if -0.03 < (p - E).dot(ax) < L + 0.03]
near = [(h, ((p - E) - ax * h).length) for p, h in near]
near = [(h, r) for h, r in near if r < 0.1]


def arm_r(h):
	return max([r for hh, r in near if abs(hh - h) < 0.02] or [0.04])


COIL_PITCH = 2 * (LINK_R + LINK_BAR) * math.cos(math.radians(45)) + 0.002  ## m along the arm per turn: side by side
path, h, a = [], 0.12 * L, 0.0
while h < 0.88 * L:
	rc = arm_r(h) + LINK_HALF + 0.004
	path.append(E + ax * h + (b1 * math.cos(a) + b2 * math.sin(a)) * rc)
	a += 0.05
	h += COIL_PITCH * 0.05 / math.tau
bm = bmesh.new()
pts = chain_along(bm, path, lambda c: ((c - E) - ax * (c - E).dot(ax)).normalized())
COIL = new_obj("armor_chest_coil", bm, [M_IRON_D])
skin_like_body(COIL, ("lowerarm_r",), at=E.lerp(Wr, 0.5))
A[COIL.name] = COIL
log("coil links", len(pts), "turns %.1f" % (0.76 * L / COIL_PITCH))


# ---- the rusty riveted iron plate on his chain-arm (right) shoulder
O = ARM.matrix_world @ sk["upperarm_r"].head_local + Vector((0.03, 0, 0.0))
a0 = Vector((-0.45, 0, 0.89)).normalized()
e1 = Vector((0, 1, 0))
e2 = a0.cross(e1)
src = [(q - O) for q in CLOTHES + world_pts([HOOD]) if (q - O).length < 0.3 and (q - O).normalized().dot(a0) > 0.45]
srcd = [(q.normalized(), q.length) for q in src if q.length > 1e-4]
G = 22
dirs, rad = {}, {}
for i in range(G):
	for j in range(G):
		u, v = -1 + 2 * i / (G - 1), -1 + 2 * j / (G - 1)
		d = (a0 + e1 * u * 0.95 + e2 * v * 0.8).normalized()
		dirs[i, j] = d
		rad[i, j] = max([ln * dd.dot(d) for dd, ln in srcd if dd.dot(d) > 0.993] or [0.1]) + GAP + 0.004
for _ in range(2):  # (one smooth dome over the lumps of his coat)
	rad = {k: max(rad.get((k[0] + a, k[1] + b), 0) for a in (-1, 0, 1) for b in (-1, 0, 1)) for k in rad}
bm = bmesh.new()
vv = {k: bm.verts.new(O + dirs[k] * (rad[k] + 0.002 * noise.noise(dirs[k] * 9))) for k in dirs}
for i in range(G - 1):
	for j in range(G - 1):
		u, v = -1 + 2 * (i + 0.5) / (G - 1), -1 + 2 * (j + 0.5) / (G - 1)
		if abs(u) ** 3 + abs(v) ** 3 < 0.85 + 0.12 * noise.noise(Vector((u * 3, v * 3, 7.0))):
			bm.faces.new((vv[i, j], vv[i + 1, j], vv[i + 1, j + 1], vv[i, j + 1]))
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
PLATE = new_obj("armor_chest_pauldron", bm, [M_RUST])
sm = PLATE.modifiers.new("thick", "SOLIDIFY")
sm.thickness = 0.009
f0 = PLATE.data.polygons[len(PLATE.data.polygons) // 2]
sm.offset = 1.0 if f0.normal.dot(PLATE.matrix_world @ f0.center - O) > 0 else -1.0  # (thickness outward, off his coat)
bpy.context.view_layer.objects.active = PLATE
bpy.ops.object.modifier_apply(modifier="thick")
bm = bmesh.new()
for k in range(11):
	a = math.tau * k / 11
	u, v = 0.72 * math.copysign(abs(math.cos(a)) ** (2 / 3), math.cos(a)), 0.72 * math.copysign(abs(math.sin(a)) ** (2 / 3), math.sin(a))
	i, j = round((u + 1) * (G - 1) / 2), round((v + 1) * (G - 1) / 2)
	r = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.0065)
	for q in r["verts"]:
		q.co += O + dirs[i, j] * (rad[i, j] + 0.009)
	lump(bm, r["verts"], 0.001, 20 + k)
plate_parts = [PLATE, new_obj("plate_rivets", bm, [M_IRON_D])]
SHOULDER_FRONT = O + dirs[G // 2, 2] * (rad[G // 2, 2] + 0.004)  # (its front edge: a short chain hangs from here)
PLATE = join("armor_chest_pauldron", plate_parts)
skin_like_body(PLATE, ("clavicle_r", "upperarm_r", "spine_03"), at=O + a0 * 0.1)
log("pauldron", len(PLATE.data.polygons))


# ---- padlocks, keys, short chains (belt and shoulders): one "irons" piece per bone group
def irons_padlock(bm, top, seed, s=1.0):
	"""Padlock: shackle (an oval loop through the chain link above) and a chunky, lumpy body under it."""
	out = hang_up(top)
	side = Vector((0, 0, 1)).cross(out).normalized()
	add_link(bm, top + Vector((0, 0, -0.011 * s)), Vector((0, 0, 1)), side, r_ring=0.0105 * s, bar=0.0034, long=1.2)
	mid = top + Vector((0, 0, -0.011 * s - 0.0105 * s * 1.2 - 0.016 * s))
	before = set(bm.verts)
	r = bmesh.ops.create_cube(bm, size=1.0)
	cube = r["verts"]
	bmesh.ops.subdivide_edges(bm, edges=list({e for v in cube for e in v.link_edges}), cuts=2, use_grid_fill=True)
	new = [v for v in bm.verts if v not in before]
	for v in new:  # (rounded under, flat-ish top: the padlock shape, never a perfect box)
		x, y, z = v.co
		x *= 0.046 * s * (1 - 0.18 * max(0.0, -z) ** 2)
		y *= 0.022 * s
		z *= 0.04 * s
		p = mid + side * x + out * y + Vector((0, 0, z))
		v.co = p
	lump(bm, new, 0.0012, seed)
	# keyhole: a small dark iron stud on its face
	r = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.005 * s)
	for v in r["verts"]:
		v.co = Vector((v.co.x, v.co.y * 0.5, v.co.z * 1.3)) if abs(out.y) > abs(out.x) else v.co
		v.co += mid + out * 0.011 * s + Vector((0, 0, -0.004 * s))
	return mid


def key(bm, at, down, seed):
	"""An iron key hanging from `at` (its bow round the ring there): bow, shaft, toothed bit."""
	before = set(bm.verts)
	down = down.normalized()
	side = Vector((0, 0, 1)).cross(hang_up(at)).normalized()
	bow_c = at + down * 0.008
	add_link(bm, bow_c, side, down.cross(side), r_ring=0.008, bar=0.0028, long=1.0, U=10)
	ln = 0.055 + 0.02 * (0.5 + 0.5 * noise.noise(Vector((seed, 1, 0))))
	r = bmesh.ops.create_cone(bm, segments=6, radius1=0.0035, radius2=0.003, depth=ln, cap_ends=True)
	rot = down.to_track_quat("Z", "Y").to_matrix().to_4x4()
	bmesh.ops.transform(bm, matrix=Matrix.Translation(bow_c + down * (0.008 + ln / 2)) @ rot, verts=r["verts"])
	tip = bow_c + down * (0.008 + ln - 0.008)
	out = hang_up(at)
	for k in range(2 + seed % 2):  # the bit: chunky teeth sticking out one side
		c = bmesh.ops.create_cube(bm, size=1.0)
		m = Matrix.Translation(tip - down * k * 0.009 + out * 0.008) @ rot @ Matrix.Diagonal((0.004, 0.013 - 0.003 * k, 0.007, 1))
		bmesh.ops.transform(bm, matrix=m, verts=c["verts"])
	lump(bm, [v for v in bm.verts if v not in before], 0.0007, seed)


def surface_r(dirh, z0, z1):
	"""How far his clothes reach out from his middle in horizontal direction dirh, between heights z0 and z1."""
	best = 0.0
	for p in CLOTHES:
		if z0 < p.z < z1:
			h = Vector((p.x, p.y - 0.02, 0))
			if h.length > 1e-4 and h.normalized().dot(dirh) > 0.985:
				best = max(best, h.length)
	return best


def out_at(ang, z, z0=None, z1=None, extra=0.0):
	"""The point at angle ang (0 = front, + = his left) and height z, just outside his clothes."""
	d = Vector((math.sin(ang), -math.cos(ang), 0))
	r = surface_r(d, z - 0.02 if z0 is None else z0, z + 0.02 if z1 is None else z1)
	return Vector((0, 0.02, z)) + d * (r + LINK_HALF + 0.006 + extra)


BELT_Z = min(p.z for p in world_pts([A["armor_chest_belt"]])) + 0.012
belt_parts, l_shoulder_parts, r_shoulder_parts = [], [], []
# 1. a big ring of iron keys on his left hip
bm = bmesh.new()
ka = math.radians(62)
top = out_at(ka, BELT_Z)
ring_c = out_at(ka, BELT_Z - 0.07, BELT_Z - 0.2, BELT_Z - 0.02, extra=-0.016)
d = Vector((math.sin(ka), -math.cos(ka), 0))
tang = Vector((0, 0, 1)).cross(d)
add_link(bm, top.lerp(ring_c + Vector((0, 0, 0.04)), 0.45), (ring_c + Vector((0, 0, 0.04)) - top), d)  # (the hanger link)
add_link(bm, ring_c, Vector((0, 0, 1)), d, r_ring=0.038, bar=0.0042, long=1.0, U=24, V=6)  # the big key ring
for k in range(6):
	a = math.radians(-70 + 28 * k)
	at = ring_c + (tang * math.sin(a) - Vector((0, 0, 1)) * math.cos(a)) * 0.038
	key(bm, at, (at - ring_c).normalized() * 0.6 + Vector((0, 0, -1)) + d * 0.15, k)
belt_parts.append(new_obj("keys", bm, [M_IRON_D]))
# 2. a sagging chain with a padlock on his right hip
bm = bmesh.new()
a1, a2 = math.radians(-25), math.radians(-75)
path = []
for k in range(21):
	s = k / 20
	ang = a1 + (a2 - a1) * s
	z = BELT_Z - 0.075 * 4 * s * (1 - s)
	path.append(out_at(ang, z))
cs = chain_along(bm, path, hang_up)
low = min(cs, key=lambda c: c.z)
irons_padlock(bm, low, 31)
belt_parts.append(new_obj("belt_chain_r", bm, [M_IRON_D]))
# 3. a short chain hanging at his right side, behind the hip one, a padlock on its end (at his back it hung on the cape)
bm = bmesh.new()
ang = math.radians(-108)
p0 = out_at(ang, BELT_Z)
path = [p0 + Vector((0, 0, -0.01 * k)) for k in range(8)]
path = [out_at(ang, q.z, extra=0.004) for q in path]
cs = chain_along(bm, path, hang_up)
irons_padlock(bm, cs[-1], 47, 0.9)
belt_parts.append(new_obj("belt_chain_s", bm, [M_IRON_D]))
# 4. a chain over his left shoulder, front to back, a padlock hanging at the front
bm = bmesh.new()
Os = ARM.matrix_world @ sk["clavicle_l"].tail_local + Vector((-0.07, 0.0, -0.03))
srcs = [(q - Os) for q in CLOTHES + world_pts([HOOD]) if (q - Os).length < 0.35]
srcs = [(q.normalized(), q.length) for q in srcs if q.length > 1e-4]
path = []
for k in range(31):
	th = math.radians(-108 + 188 * k / 30)
	u = Vector((0, math.sin(th), math.cos(th)))
	far = max([ln * dd.dot(u) for dd, ln in srcs if dd.dot(u) > 0.99] or [0.12])
	path.append(Os + u * (far + LINK_HALF + 0.008))
cs = chain_along(bm, path, lambda c: (c - Os).normalized())
irons_padlock(bm, cs[0] + Vector((0, 0.012, 0)), 53, 0.85)
l_shoulder_parts.append(new_obj("shoulder_chain_l", bm, [M_IRON_D]))
# 5. a short chain hanging off the front edge of the right shoulder plate, with a padlock
bm = bmesh.new()
path = [SHOULDER_FRONT + Vector((0, -0.01, -0.012 * k)) for k in range(6)]
cs = chain_along(bm, path, hang_up)
irons_padlock(bm, cs[-1], 61, 0.8)
r_shoulder_parts.append(new_obj("shoulder_chain_r", bm, [M_IRON_D]))
for name, parts, bones, at in (("armor_chest_irons_belt", belt_parts, ("pelvis", "spine_01"), Vector((0, 0, BELT_Z))),
		("armor_chest_irons_lsh", l_shoulder_parts, ("clavicle_l", "spine_03"), Os),
		("armor_chest_irons_rsh", r_shoulder_parts, ("clavicle_r", "upperarm_r", "spine_03"), O + a0 * 0.1)):
	o = join(name, parts)
	for p in o.data.polygons:
		p.use_smooth = True
	skin_like_body(o, bones, at=at)
	log("irons", name, len(o.data.polygons))


# ---- patches, stitches and burn marks on his coat and hood
M_CHAR = flat_mat("warden_char", lin(0.07, 0.055, 0.045), 1.0)
M_THREAD = flat_mat("warden_thread", lin(0.62, 0.52, 0.36), 0.9)
PATCH_MATS = [tex_mat("warden_patch_a", KIT / "rugcloth_a.png", 2.0), tex_mat("warden_patch_b", KIT / "sack_a.png", 2.0),
	tex_mat("warden_patch_c", KIT / "leather_b.png", 2.0)]
M_SCORCH = tex_mat("warden_scorch", KIT / "rust_dark.png", 3.0)


def wear(n, seed, patches, burns):
	"""Sewn-on patches (other cloth, thread stitches across their edge) and burn marks (charred, a scorched rim)."""
	import random
	rnd = random.Random(seed)
	o = A[n]
	mats = list(o.data.materials)
	slot = {}
	for m in PATCH_MATS + [M_CHAR, M_SCORCH, M_THREAD]:
		if m.name not in [x.name for x in mats if x]:
			o.data.materials.append(m)
			mats.append(m)
		slot[m.name] = [x.name if x else "" for x in mats].index(m.name)
	bm = bm_of(o)
	bm.faces.ensure_lookup_table()
	dl = bm.verts.layers.deform.verify()
	mw = o.matrix_world
	mid = {f: mw @ f.calc_center_median() for f in bm.faces}
	outer = [f for f in bm.faces if (mw.to_3x3() @ f.normal).dot(mid[f] - Vector((0, 0.02, mid[f].z))) > 0]
	if not outer:
		return
	kind = {}
	for k in range(patches + burns):
		c = mid[rnd.choice(outer)]
		patch = k < patches
		r = rnd.uniform(0.035, 0.06) if patch else rnd.uniform(0.025, 0.045)
		mat = slot[PATCH_MATS[k % 3].name] if patch else slot[M_CHAR.name]
		for f in outer:
			dd = (mid[f] - c).length * (1 + 0.35 * noise.noise(mid[f] * 25 + Vector((k, seed, 0))))
			if dd < r:
				f.material_index = mat
				kind[f] = "p" if patch else "b"
			elif not patch and dd < r * 1.45 and kind.get(f) is None:
				f.material_index = slot[M_SCORCH.name]
				kind[f] = "s"
	stitches = []  # across every patch edge, every ~1.8 cm
	for e in bm.edges:
		if len(e.link_faces) == 2:
			fa, fb = e.link_faces
			if (kind.get(fa) == "p") != (kind.get(fb) == "p") and {kind.get(fa), kind.get(fb)} <= {"p", None}:
				m = mw @ ((e.verts[0].co + e.verts[1].co) / 2)
				if all((m - s).length > 0.018 for s, *_ in stitches):
					nrm = (mw.to_3x3() @ (fa.normal + fb.normal)).normalized()
					ed = (mw.to_3x3() @ (e.verts[1].co - e.verts[0].co)).normalized()
					stitches.append((m, nrm, ed, e.verts[0]))
	inv = mw.inverted()
	for m, nrm, ed, v0 in stitches:
		across = ed.cross(nrm).normalized()
		r = bmesh.ops.create_cube(bm, size=1.0)
		mtx = Matrix((across, ed, nrm)).transposed().to_4x4()
		bmesh.ops.transform(bm, matrix=inv @ Matrix.Translation(m + nrm * 0.0008) @ mtx @ Matrix.Diagonal((0.012, 0.0025, 0.0025, 1)),
			verts=r["verts"])
		for v in r["verts"]:
			for g, w in v0[dl].items():
				v[dl][g] = w
		for f in {f for v in r["verts"] for f in v.link_faces}:
			f.material_index = slot[M_THREAD.name]
	bm_put(o, bm)
	log("wear", n, "patches", patches, "burns", burns, "stitches", len(stitches))


wear("armor_chest_leather", 3, 4, 3)
wear("armor_chest_cloak", 5, 3, 3)
wear("armor_legs_underskirt", 7, 2, 2)
wear("armor_head_hood", 9, 2, 1)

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
	for n in BODY:  # (as in the game: his feet are inside his boots; his dwarf head, hair and beard are gone)
		if any(w in n for w in ("foot", "head", "hair", "beard", "brow", "eye", "rings", "gold")) or not n.startswith("body_"):
			BODY[n].hide_render = True
		elif any(w in n for w in ("torso", "shirt", "hand")):  # (his dried zombie skin, as the game paints it)
			BODY[n].data.materials.clear()
			BODY[n].data.materials.append(M_SKIN)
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
	scene.render.resolution_x, scene.render.resolution_y = 420, 520
	cam = bpy.data.objects.new("rcam", bpy.data.cameras.new("rcam"))
	cam.data.type = "ORTHO"
	scene.collection.objects.link(cam)
	scene.camera = cam
	for tag, loc, aim, scale in (("front", (0, -4, 0.68), 0.68, 1.45), ("side", (-4, 0, 0.68), 0.68, 1.45),
			("back", (0, 4, 0.68), 0.68, 1.45), ("head", (1.6, -3.0, 1.0), 1.0, 0.55),
			("right", (-2.6, -3.0, 0.8), 0.72, 0.95)):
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

# ---------------------------------------------------------------- export: skeleton + the warden's pieces only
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
