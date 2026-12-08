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

HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parents[1]))
ROOT = HERE.parents[3]
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OPT = dict(a.split("=", 1) for a in ARGS if "=" in a)
DW = ROOT / "assets" / "characters" / "dwarf"
KIT = ROOT / "assets" / "textures" / "kit"
OUT = str(DW / "armor_chainwarden_plate.glb")
KEEP_KING = ("armor_chest_cloak", "armor_chest_leather", "armor_legs_underskirt", "armor_legs_apron",
	"armor_chest_belt", "armor_chest_gauntlet_glove")
KEEP_HIDE = ("armor_feet_leather",)
GAP = 0.015  ## m: the hood keeps this far outside his coat and body (1 cm is the no-shimmer least)


def log(*a):
	print("CW", *a, flush=True)


# ---------------------------------------------------------------- load: our dwarf's body, the pieces we reuse
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(DW / "dwarf_body.glb"))
ARM = next(o for o in bpy.context.scene.objects if o.type == "ARMATURE")
BODY = {o.name: o for o in bpy.context.scene.objects if o.type == "MESH"}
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


def tatter(n, seed, strips, hem_z, hem_amp, holes):
	"""Rotten cloth: vertical rips up from the hem, a ragged hem, moth holes."""
	off = Vector((seed * 3.1, seed * 7.7, 0))

	def gone(p):
		rip = noise.noise(Vector((p.x * strips + p.y * strips, 0, 0)) + off) > 0.45 and p.z < hem_z + 0.2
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
M_APRON = tex_mat("warden_apron", ROOT / "assets/textures/armor/hide2_worn.png", 1.5)
M_LEATHER = tex_mat("warden_leather", KIT / "leather_dark.png", 2.0)
M_RUST = tex_mat("warden_rust", KIT / "rust_a.png", 3.0)
for n in ("armor_chest_cloak", "armor_chest_leather", "armor_legs_underskirt"):
	paint(n, M_COAT)
paint("armor_legs_apron", M_APRON)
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
tatter("armor_legs_apron", 7, 0, 0.21, 0.03, 0.02)


# ---------------------------------------------------------------- the hood (a shell round his skull, cowl to the shoulders)
head = BODY["body_head"]
hp = [head.matrix_world @ v.co for v in head.data.vertices]
skull = [p for p in hp if p.z > 0.98]
lo = Vector([min(p[i] for p in skull) for i in range(3)])
hi = Vector([max(p[i] for p in skull) for i in range(3)])
C = (lo + hi) / 2
R = (hi - lo) / 2
C.z = lo.z + 0.02  ## the skull's middle sits low (only its top half is above 0.98 m)
R.z = hi.z - C.z
log("skull", tuple(round(x, 3) for x in C), tuple(round(x, 3) for x in R))
COWL_Z = 0.83  ## m: where the cowl ends on his shoulders
bm = bmesh.new()
bmesh.ops.create_uvsphere(bm, u_segments=28, v_segments=18, radius=1.0, calc_uvs=True)
for v in bm.verts:
	d = v.co.copy()
	h = Vector((d.x, d.y, 0))
	if d.z >= 0:  # the dome: the skull + room for his hair
		p = Vector((C.x + d.x * (R.x + 0.02), C.y + d.y * (R.y + 0.03), C.z + d.z * (R.z + 0.025)))
		k = max(0.0, d.normalized().dot(Vector((0, 0.55, 0.83))) - 0.75) / 0.25  # the point at the back
		p += Vector((0, 0.45, 0.9)) * 0.045 * k * k
	else:  # the cowl: falls and flares out
		t = -d.z
		w = 1.0 + 0.45 * t ** 2
		hd = h.normalized() if h.length > 1e-6 else Vector((0, 1, 0))
		p = Vector((C.x + hd.x * (R.x + 0.02) * w, C.y + hd.y * (R.y + 0.03) * w, C.z - t * (C.z - COWL_Z)))
	# a lumpy hand-made shape, no perfect ellipsoid
	p += d * 0.008 * noise.noise(d * 3.0 + Vector((4.2, 1.1, 0.3)))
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

# push the hood outside his coat and body (no two surfaces in the same place)
pts, nrm = [], []
for o in [A["armor_chest_leather"], A["armor_chest_cloak"], BODY["body_torso"], BODY["body_shirt"], head]:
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
sm.thickness = 0.01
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

# hood bones: copy the nearest body points' bones (8 of them, by nearness, top 4 kept): the project's skin copy
bpts, bws = [], []
HOOD_BONES = ("Head", "neck_01", "spine_03", "spine_02", "clavicle_l", "clavicle_r")  # (round 1: hair and arm bones crept in)
for n in ("body_head", "body_torso", "body_shirt"):
	o = BODY[n]
	gn = {vg.index: vg.name for vg in o.vertex_groups}
	for v in o.data.vertices:
		w_ = {gn[g.group]: g.weight for g in v.groups if g.weight > 0.0 and gn[g.group] in HOOD_BONES}
		if w_:
			bpts.append(o.matrix_world @ v.co)
			bws.append(w_)
KDB = kdtree.KDTree(len(bpts))
for i, p in enumerate(bpts):
	KDB.insert(p, i)
KDB.balance()
groups = {}
for i, v in enumerate(HOOD.data.vertices):
	acc = {}
	for _, j, dist in KDB.find_n(v.co, 8):
		for b, w in bws[j].items():
			acc[b] = acc.get(b, 0.0) + w / (dist + 0.01)
	top = sorted(acc.items(), key=lambda kv: -kv[1])[:4]
	tot = sum(w for _, w in top) or 1.0
	for b, w in top:
		if b not in groups:
			groups[b] = HOOD.vertex_groups.new(name=b)
		groups[b].add([i], w / tot, "REPLACE")
HOOD.parent = ARM
am = HOOD.modifiers.new("arm", "ARMATURE")
am.object = ARM
log("hood bones", sorted(groups))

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
	for n in ("body_foot_l", "body_foot_r"):
		if n in BODY:
			BODY[n].hide_render = True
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
			("back", (0, 4, 0.68), 0.68, 1.45), ("head", (1.6, -3.0, 1.0), 1.0, 0.7)):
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
