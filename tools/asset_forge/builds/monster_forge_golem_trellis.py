# RETIRED (Dec 9): the golem is now hand-built by builds/monster_forge_golem.py with stone_kit.py; kept for the record.
# F1305 (owner, Dec 9): the Forge Golem, built PART BY PART (was a third exception to model rule 1).
# Round 1 was one TRELLIS shape of the whole golem: "better shape, but worse details", and hard to animate.
# Round 2 (this script), the owner's method: ChatGPT drew every part on its own sheet from 3 sides with as much detail
# as it could (assets/concepts/creatures/new_enemies/forge_golem_parts/: gauntlet, pauldron, torso, head, leg),
# TRELLIS v1 (MIT, run on our own PC) turned one view of each into a 3D part (journey/3d/trellis_golem/parts/),
# and this script puts them together like a toy kit:
#   - every part turned to face the front (-Y), sized like the concept forge_golem_v2.png, paint made lighter,
#     the orange lava cracks and eyes made to glow, fewer triangles, loose crumbs removed
#   - the gauntlet, pauldron and leg are copied as mirror images for the other side
#   - moving pieces like every other monster: body (chest + both pauldrons), g_head, g_arm_l/r, g_leg_l/r,
#     each piece's origin on its hinge (neck, shoulder under the pauldron, hip). Each part was made whole, so nothing
#     had to be cut: the head sits in the chest's neck hole, the legs plug into the hip holes, and a dark rock ball
#     fills every joint so no gap shows when a piece turns.
#   blender --background --factory-startup --python builds/monster_forge_golem_trellis.py -- [out.glb] [preview.png]
import math
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

GAME = Path(__file__).resolve().parents[3]
PARTS = GAME / "journey" / "3d" / "trellis_golem" / "parts"
MODELS = []  # retired: forge_golem_v0 belongs to monster_forge_golem.py
HEIGHT = 3.0

# How each raw TRELLIS part is turned so its front looks to -Y (degrees round the up axis), and its size.
# "size" is (width X, depth Y, height Z) in metres before the whole golem is scaled to HEIGHT; None = keep the shape.
SPEC = {
	"torso": {"turn": -90, "size": (2.1, 1.55, 1.85), "tris": 9000},
	"head": {"turn": 0, "fit": 0.78, "tris": 4000},
	"pauldron": {"turn": 90, "size": (0.85, 1.4, 1.75), "tris": 3500},  # (fit = the biggest side, size = exact box)
	"gauntlet": {"turn": -90, "fit": 1.6, "tris": 4500, "stand": (1, 0, -1)},  # (raw part: the fist points to +X and down)
	"leg": {"turn": -90, "fit": 1.0, "tris": 3500},
}
# Where every part sits (centre of its box), golem facing -Y, his left at -X. The right side is given; left = mirror.
PLACE = {
	"torso": (0, 0, 1.6),
	"head": (0, -0.12, 2.55),
	"pauldron": (1.28, 0, 2.3),
	"gauntlet": (1.6, -0.05, 1.12),
	"leg": (0.58, 0, 0.5),
}
TILT = {"pauldron": -22}  # the pauldron's top leans in over the shoulder (degrees round the front axis)
HINGES = {"body": (0, 0, 0), "g_head": (0, 0, 2.35), "g_arm_l": (-1.32, 0, 2.15), "g_arm_r": (1.32, 0, 2.15),
	"g_leg_l": (-0.58, 0, 0.95), "g_leg_r": (0.58, 0, 0.95)}
# Dark rock balls that fill the joints: (piece, centre, radius, squash)
BALLS = [("g_head", (0, 0, 2.38), 0.34, (1, 1, 0.8)),
	("g_arm_r", (1.32, 0, 2.15), 0.42, (1, 1, 1)), ("g_arm_r", (1.6, -0.05, 1.8), 0.34, (1, 1, 0.8)),
	("g_arm_l", (-1.32, 0, 2.15), 0.42, (1, 1, 1)), ("g_arm_l", (-1.6, -0.05, 1.8), 0.34, (1, 1, 0.8)),
	("g_leg_r", (0.58, 0, 0.95), 0.34, (1, 1, 0.75)), ("g_leg_l", (-0.58, 0, 0.95), 0.34, (1, 1, 0.75))]


def coords(me):
	co = np.empty(len(me.vertices) * 3)
	me.vertices.foreach_get("co", co)
	return co.reshape(-1, 3)


def set_coords(me, co):
	me.vertices.foreach_set("co", co.ravel())
	me.update()


def load(name):
	before = set(bpy.data.objects)
	bpy.ops.import_scene.gltf(filepath=str(PARTS / f"{name}.glb"))
	new = [o for o in bpy.data.objects if o not in before]
	o = [x for x in new if x.type == "MESH"][0]
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
	o.parent = None
	for x in new:
		if x is not o:
			bpy.data.objects.remove(x)
	o.name = name
	return o


def tidy(o, target):
	"""Glue the paint-seam edges first (TRELLIS splits them), then fewer triangles, then no loose crumbs."""
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.mesh.remove_doubles(threshold=0.002)
	bpy.ops.object.mode_set(mode="OBJECT")
	tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
	d = o.modifiers.new("dec", "DECIMATE")
	d.ratio = min(1.0, target / tris)
	d.use_collapse_triangulate = True
	bpy.ops.object.modifier_apply(modifier=d.name)
	bm = bmesh.new()
	bm.from_mesh(o.data)
	bm.faces.ensure_lookup_table()
	seen, crumbs = set(), []
	for f in bm.faces:  # islands under 40 faces are crumbs
		if f.index in seen:
			continue
		isl, stack = [], [f]
		seen.add(f.index)
		while stack:
			g = stack.pop()
			isl.append(g)
			for e in g.edges:
				for h in e.link_faces:
					if h.index not in seen:
						seen.add(h.index)
						stack.append(h)
		if len(isl) < 40:
			crumbs += isl
	bmesh.ops.delete(bm, geom=crumbs, context="FACES")
	bm.to_mesh(o.data)
	bm.free()
	print(f"TIDY {o.name} tris {tris} -> {len(o.data.polygons)} crumb faces {len(crumbs)}")


def shape(o, spec):
	"""Turn to the front, stand the slanted gauntlet up, size it, centre its box on 0."""
	co = coords(o.data)
	if spec.get("stand"):  # the gauntlet was drawn slanting: line its long axis up with Z, the fist at the bottom
		c = co - co.mean(0)
		axis = np.linalg.svd(c, full_matrices=False)[2][0]
		if axis @ np.array(spec["stand"]) < 0:  # make the axis point at the fist
			axis = -axis
		rot = np.array(Vector(axis).rotation_difference(Vector((0, 0, -1))).to_matrix())
		co = c @ rot.T  # fist down, cuff up
	t = math.radians(spec["turn"])
	r = np.array([[math.cos(t), -math.sin(t), 0], [math.sin(t), math.cos(t), 0], [0, 0, 1]])
	co = co @ r.T
	co -= (co.max(0) + co.min(0)) / 2
	ext = co.max(0) - co.min(0)
	if "size" in spec:
		co *= np.array(spec["size"]) / ext
	else:
		co *= spec["fit"] / ext.max()
	set_coords(o.data, co)


STONE = np.array([0.29, 0.145, 0.09])  # about the chest's average stone colour after warming, a bit lighter: every part is pulled to it


def paint(o):
	"""Lighter paint, every part the same stone colour, and a glow picture: only the hot orange cracks and eyes shine."""
	mat = o.active_material
	nt = mat.node_tree
	bsdf = [n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"][0]
	link = bsdf.inputs["Base Color"].links
	img = link[0].from_node.image if link else [n for n in nt.nodes if n.type == "TEX_IMAGE"][0].image
	if img.size[0] > 1024:
		img.scale(1024, 1024)  # 5 pictures on one monster: 1024 each keeps the card memory down
	w, h = img.size
	px = np.array(img.pixels[:]).reshape(-1, 4)
	r, g, b = px[:, 0], px[:, 1], px[:, 2]
	hot = (r > 0.7) & (g > 0.22) & (r > g * 1.5) & (g > b * 1.8)  # bright lava orange, not the brown rust
	px[:, :3] = np.clip((px[:, :3] ** 0.82) * 1.12 * np.array([1.08, 0.96, 0.84]), 0, 1)  # warmer, like the sheet
	cool = ~hot & (px[:, 3] > 0.5)
	mean = px[cool, :3].mean(0)
	px[:, :3] = np.where(hot[:, None], px[:, :3], np.clip(px[:, :3] * (0.5 + 0.5 * STONE / mean), 0, 1))
	print(f"STONE {o.name} mean {np.round(mean, 3)}")
	img.pixels[:] = px.ravel()
	img.update()
	img.pack()
	glow = bpy.data.images.new(o.name + "_glow", w, h)
	gp = np.zeros((w * h, 4))
	gp[:, 3] = 1
	hm = hot.reshape(h, w).astype(float)
	for _ in range(2):  # grow the mask a pixel so the crack edges glow too
		hm = np.maximum.reduce([hm, np.roll(hm, 1, 0), np.roll(hm, -1, 0), np.roll(hm, 1, 1), np.roll(hm, -1, 1)])
	hm = hm.ravel()
	gp[:, 0], gp[:, 1], gp[:, 2] = hm * 1.0, hm * 0.32, hm * 0.04
	glow.pixels[:] = gp.ravel()
	glow.pack()
	for l in list(bsdf.inputs["Metallic"].links):  # TRELLIS metal maps look black in the game
		nt.links.remove(l)
	bsdf.inputs["Metallic"].default_value = 0.0
	for l in list(bsdf.inputs["Roughness"].links):
		nt.links.remove(l)
	bsdf.inputs["Roughness"].default_value = 0.85
	gt = nt.nodes.new("ShaderNodeTexImage")
	gt.image = glow
	nt.links.new(gt.outputs["Color"], bsdf.inputs["Emission Color"])
	bsdf.inputs["Emission Strength"].default_value = 2.5
	mat.name = "golem_" + o.name
	print(f"PAINT {o.name} hot pixels {int(hot.sum())} of {w * h}")


def core_mat():
	m = bpy.data.materials.new("golem_core")  # dark shadowed rock, seen only in the joint gaps
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Base Color"].default_value = (0.2, 0.105, 0.065, 1)
	b.inputs["Roughness"].default_value = 0.9
	return m


def place(o, at, tilt=0, mirror=False):
	co = coords(o.data)
	if tilt:
		t = math.radians(tilt)
		co = co @ np.array([[math.cos(t), 0, math.sin(t)], [0, 1, 0], [-math.sin(t), 0, math.cos(t)]]).T
	co += np.array(at)
	if mirror:
		co[:, 0] *= -1
	set_coords(o.data, co)
	if mirror:  # a mirror image turns the faces inside out: turn them back
		bm = bmesh.new()
		bm.from_mesh(o.data)
		bmesh.ops.reverse_faces(bm, faces=bm.faces)
		bm.to_mesh(o.data)
		bm.free()


def copy(o, name):
	c = o.copy()
	c.data = o.data.copy()
	c.name = name
	bpy.context.scene.collection.objects.link(c)
	return c


def ball(bm, centre, r, squash, seed):
	rnd = np.random.default_rng(seed)
	geo = bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r)
	for v in geo["verts"]:
		v.co = Vector((v.co.x * squash[0], v.co.y * squash[1], v.co.z * squash[2])) * float(rnd.uniform(0.9, 1.06))
		v.co += Vector(centre)
	return geo["verts"]


def join(name, objs, core, balls):
	"""Glue the parts of one piece into one mesh (own paint per part), add its joint balls, origin on the hinge."""
	bpy.ops.object.select_all(action="DESELECT")
	for o in objs:
		o.select_set(True)
	bpy.context.view_layer.objects.active = objs[0]
	if len(objs) > 1:
		bpy.ops.object.join()
	ob = objs[0]
	ob.name = name
	ob.data.name = name
	if balls:
		ob.data.materials.append(core)
		ci = len(ob.data.materials) - 1
		bm = bmesh.new()
		bm.from_mesh(ob.data)
		for i, (c, r, sq) in enumerate(balls):
			vs = ball(bm, c, r, sq, seed=i + len(name))
			for f in {f for v in vs for f in v.link_faces}:
				f.material_index = ci
		bm.to_mesh(ob.data)
		bm.free()
	hinge = np.array(HINGES[name])
	set_coords(ob.data, coords(ob.data) - hinge)
	ob.location = Vector(hinge)
	print(f"PART {name} faces {len(ob.data.polygons)}")
	return ob


def build(out, preview=None):
	bpy.ops.wm.read_factory_settings(use_empty=True)
	raw = {}
	for name, spec in SPEC.items():
		o = load(name)
		tidy(o, spec["tris"])
		shape(o, spec)
		paint(o)
		raw[name] = o
	R = {}
	for name in ("pauldron", "gauntlet", "leg"):
		R[name + "_l"] = copy(raw[name], name + "_l")
		place(R[name + "_l"], PLACE[name], TILT.get(name, 0), mirror=True)
		place(raw[name], PLACE[name], TILT.get(name, 0))
	place(raw["torso"], PLACE["torso"])
	place(raw["head"], PLACE["head"])
	core = core_mat()
	by = {k: [] for k in HINGES}
	for p, c, r, sq in BALLS:
		by[p].append((c, r, sq))
	parts = [
		join("body", [raw["torso"], raw["pauldron"], R["pauldron_l"]], core, []),
		join("g_head", [raw["head"]], core, by["g_head"]),
		join("g_arm_l", [R["gauntlet_l"]], core, by["g_arm_l"]),
		join("g_arm_r", [raw["gauntlet"]], core, by["g_arm_r"]),
		join("g_leg_l", [R["leg_l"]], core, by["g_leg_l"]),
		join("g_leg_r", [raw["leg"]], core, by["g_leg_r"]),
	]
	lo = min(coords(p.data)[:, 2].min() + p.location.z for p in parts)  # (matrix_world is stale until an update)
	hi = max(coords(p.data)[:, 2].max() + p.location.z for p in parts)
	k = HEIGHT / (hi - lo)
	for p in parts:  # whole golem: feet on the floor, HEIGHT tall
		set_coords(p.data, coords(p.data) * k)
		p.location = Vector((p.location.x * k, p.location.y * k, (p.location.z - lo) * k))
	bpy.ops.object.select_all(action="DESELECT")
	for p in parts:
		p.select_set(True)
	bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_yup=True,
		export_image_format="JPEG", export_image_quality=85)
	import glb_jpeg_fix  # Blender's JPEGs carry an EXIF block Godot can't read (models turn white)
	glb_jpeg_fix.fix(out)
	tris = sum(len(p.data.polygons) for p in parts)
	print(f"GOLEM_DONE {out} {tris} triangles, scale {k:.3f}")
	if preview:
		views(parts, preview)


def views(parts, path):
	"""Front / side / back like the concept sheet, a punch pose, and a front picture with every piece in its own colour."""
	scene = bpy.context.scene
	scene.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in
		bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"
	scene.render.resolution_x = scene.render.resolution_y = 800
	scene.view_settings.view_transform = "Standard"
	w = bpy.data.worlds.new("w")
	w.use_nodes = True
	w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.5, 0.5, 1)
	w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
	scene.world = w
	key = bpy.data.objects.new("key", bpy.data.lights.new("key", "SUN"))
	key.data.energy = 3.5
	scene.collection.objects.link(key)
	cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
	cam.data.type = "ORTHO"
	cam.data.ortho_scale = 4.8
	scene.collection.objects.link(cam)
	scene.camera = cam
	t = Vector((0, 0, HEIGHT * 0.5))
	stem = path[:-4] if path.endswith(".png") else path

	def shot(k, off):
		cam.location = t + off
		cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
		key.rotation_euler = cam.rotation_euler
		key.rotation_euler.x -= math.radians(35)
		key.rotation_euler.z -= math.radians(30)
		scene.render.filepath = f"{stem}_{k}.png"
		bpy.ops.render.render(write_still=True)

	for k, off in {"front": Vector((0, -10, 1.5)), "side": Vector((10, 0, 1.5)), "back": Vector((0, 10, 1.5)),
			"three": Vector((6, -8, 3))}.items():
		shot(k, off)
	for p in parts:
		p.rotation_mode = "XYZ"
	byname = {p.name: p for p in parts}  # a punch pose: right arm swung forward and up, head turned, left leg stepping
	byname["g_arm_r"].rotation_euler = (math.radians(70), 0, math.radians(-15))
	byname["g_head"].rotation_euler = (0, 0, math.radians(25))
	byname["g_leg_l"].rotation_euler = (math.radians(30), 0, 0)
	shot("pose", Vector((6, -8, 3)))
	for p in parts:
		p.rotation_euler = (0, 0, 0)
	cols = [(0.6, 0.6, 0.6), (0.9, 0.8, 0.1), (0.1, 0.5, 0.9), (0.9, 0.2, 0.2), (0.2, 0.8, 0.3), (0.8, 0.3, 0.9)]
	for p, c in zip(parts, cols):
		m = bpy.data.materials.new("dbg_" + p.name)
		m.use_nodes = True
		m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*c, 1)
		p.data.materials.clear()
		p.data.materials.append(m)
	shot("parts", Vector((0, -10, 1.5)))
	shot("parts_side", Vector((10, 0, 1.5)))


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	out = args[0] if args else str(GAME / "assets" / "models" / "monsters" / (MODELS[0] + ".glb"))
	build(out, args[1] if len(args) > 1 else None)
