# F1305 (owner, Dec 9): after many hand-built rounds went in circles, the owner picked TRELLIS for the Forge Golem,
# the way the F782 healing fountain was made (third exception to model rule 1, see docs/art/MODEL-RULES.md).
# This script reworks the raw TRELLIS shape into the game model forge_golem_v0:
#   - turned to face the front (-Y), sized to HEIGHT, bottom on the floor, centred
#   - paint made lighter (TRELLIS comes out dark), the orange lava cracks and eyes made to glow
#   - fewer triangles, loose crumbs removed
#   - cut into moving pieces like every other monster: body, g_head, g_arm_l/r, g_leg_l/r,
#     each piece's origin on its hinge (neck, shoulder under the pauldron, hip). The pauldrons stay on the body.
# Source: journey/3d/trellis_golem/forge_golem_trellis.glb (TRELLIS v1, MIT, from the front view of our
# ChatGPT sheet assets/concepts/creatures/new_enemies/forge_golem_v2.png, background cut with rembg isnet).
#   blender --background --factory-startup --python builds/monster_forge_golem_trellis.py -- [out.glb] [preview.png]
import sys
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

GAME = Path(__file__).resolve().parents[3]
SRC = GAME / "journey" / "3d" / "trellis_golem" / "forge_golem_trellis.glb"
MODELS = ["forge_golem_v0"]  ## (spelled out for the model-rules test)
HEIGHT = 3.0
TARGET_TRIS = 22000
M = HEIGHT / 3.2  # the cut boxes below were measured on the golem at 3.2 m tall


def load():
	bpy.ops.import_scene.gltf(filepath=str(SRC))
	o = [x for x in bpy.context.scene.objects if x.type == "MESH"][0]
	bpy.ops.object.select_all(action="DESELECT")
	o.select_set(True)
	bpy.context.view_layer.objects.active = o
	bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
	co = np.array([tuple(v.co) for v in o.data.vertices])
	co[:, 0] *= -1  # TRELLIS faces +Y: half a turn so the face looks to the front (-Y)
	co[:, 1] *= -1
	co[:, 2] -= co[:, 2].min()
	co *= HEIGHT / co[:, 2].max()
	co[:, 0] -= (co[:, 0].max() + co[:, 0].min()) / 2
	co[:, 1] -= (co[:, 1].max() + co[:, 1].min()) / 2
	o.data.vertices.foreach_set("co", co.ravel())
	o.data.update()
	return o


def tidy(o):
	"""Glue the paint-seam edges first (TRELLIS splits them), then fewer triangles, then no loose crumbs."""
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.mesh.remove_doubles(threshold=0.002)
	bpy.ops.object.mode_set(mode="OBJECT")
	tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
	d = o.modifiers.new("dec", "DECIMATE")
	d.ratio = min(1.0, TARGET_TRIS / tris)
	d.use_collapse_triangulate = True
	bpy.ops.object.modifier_apply(modifier=d.name)
	bm = bmesh.new()
	bm.from_mesh(o.data)
	bm.faces.ensure_lookup_table()
	seen, crumbs = set(), []
	for f in bm.faces:  # islands under 60 faces are crumbs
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
		if len(isl) < 60:
			crumbs += isl
	bmesh.ops.delete(bm, geom=crumbs, context="FACES")
	bm.to_mesh(o.data)
	bm.free()
	print("TIDY tris", tris, "->", len(o.data.polygons), "crumb faces", len(crumbs))


def paint(o):
	"""Lighter paint, and a glow picture: only the hot orange cracks and eyes shine."""
	mat = o.active_material
	nt = mat.node_tree
	tex = [n for n in nt.nodes if n.type == "TEX_IMAGE"][0]
	img = tex.image
	w, h = img.size
	px = np.array(img.pixels[:]).reshape(-1, 4)
	r, g, b = px[:, 0], px[:, 1], px[:, 2]
	hot = (r > 0.35) & (r > g * 1.9) & (g > b * 1.3)  # bright orange, not the brown rust
	px[:, :3] = np.clip((px[:, :3] ** 0.82) * 1.12 * np.array([1.08, 0.96, 0.84]), 0, 1)  # warmer, like the sheet
	img.pixels[:] = px.ravel()
	img.update()
	img.pack()
	glow = bpy.data.images.new("golem_glow", w, h)
	gp = np.zeros((w * h, 4))
	gp[:, 3] = 1
	hm = hot.reshape(h, w).astype(float)
	for _ in range(2):  # grow the mask a pixel so the crack edges glow too
		hm = np.maximum.reduce([hm, np.roll(hm, 1, 0), np.roll(hm, -1, 0), np.roll(hm, 1, 1), np.roll(hm, -1, 1)])
	hm = hm.ravel()
	gp[:, 0], gp[:, 1], gp[:, 2] = hm * 1.0, hm * 0.32, hm * 0.04
	glow.pixels[:] = gp.ravel()
	glow.pack()
	bsdf = nt.nodes["Principled BSDF"]
	bsdf.inputs["Metallic"].default_value = 0.0  # TRELLIS leaves metal unset (looks black)
	bsdf.inputs["Roughness"].default_value = 0.85
	gt = nt.nodes.new("ShaderNodeTexImage")
	gt.image = glow
	nt.links.new(gt.outputs["Color"], bsdf.inputs["Emission Color"])
	bsdf.inputs["Emission Strength"].default_value = 2.5
	mat.name = "golem_skin"
	print("PAINT hot pixels", int(hot.sum()), "of", w * h)


# Which piece every face belongs to, by where its centre is (golem at 3.2 m tall, facing -Y; his left is -X).
def which(c):
	x, y, z = c.x / M, c.y / M, c.z / M
	ax = abs(x)
	side = "l" if x < 0 else "r"
	if ax < 0.36 and z > 2.33 and y < 0.35:
		return "g_head"
	if ax > 1.12 and z < 1.98 and not (z < 0.24 and ax < 1.3):  # (the outer toe stays on the foot)
		return "g_arm_" + side
	if 0.05 < ax < 1.25 and z < 0.82 and not (ax > 1.06 and z > 0.26):
		return "g_leg_" + side
	return "body"


HINGES = {"body": (0, 0, 0), "g_head": (0, 0, 2.4), "g_arm_l": (-1.5, 0, 2.05), "g_arm_r": (1.5, 0, 2.05),
	"g_leg_l": (-0.62, 0, 0.82), "g_leg_r": (0.62, 0, 0.82)}
# A lumpy rock ball on every hinge (radius, squash) fills the cut when the piece turns, like a shoulder ball.
BALLS = {"g_head": (0.36, (1, 0.9, 0.8)), "g_arm_l": (0.5, (0.9, 1, 1)), "g_arm_r": (0.5, (0.9, 1, 1)),
	"g_leg_l": (0.42, (1, 1, 0.7)), "g_leg_r": (0.42, (1, 1, 0.7))}


def core_mat():
	m = bpy.data.materials.new("golem_core")  # near-black rock, seen only in the joint gaps
	m.use_nodes = True
	b = m.node_tree.nodes["Principled BSDF"]
	b.inputs["Base Color"].default_value = (0.035, 0.02, 0.014, 1)
	b.inputs["Roughness"].default_value = 0.9
	b.inputs["Emission Color"].default_value = (1.0, 0.25, 0.03, 1)
	b.inputs["Emission Strength"].default_value = 0.0
	return m


def ball(bm, r, squash, seed):
	rnd = np.random.default_rng(seed)
	geo = bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r * M)
	for v in geo["verts"]:
		v.co = Vector((v.co.x * squash[0], v.co.y * squash[1], v.co.z * squash[2])) * float(rnd.uniform(0.9, 1.06))
	return geo["verts"]


def split(o):
	names = list(HINGES)
	core = core_mat()
	pick = [names.index(which(p.center)) for p in o.data.polygons]
	out = []
	for i, name in enumerate(names):
		hinge = Vector(HINGES[name]) * M
		bm = bmesh.new()
		bm.from_mesh(o.data)
		bm.faces.ensure_lookup_table()
		bmesh.ops.delete(bm, geom=[f for f in bm.faces if pick[f.index] != i], context="FACES")
		if name in BALLS:
			verts = ball(bm, *BALLS[name], seed=i)
			for v in verts:
				v.co += hinge
			for f in {f for v in verts for f in v.link_faces}:
				f.material_index = 1
		me = bpy.data.meshes.new(name)
		bm.to_mesh(me)
		bm.free()
		me.materials.append(o.active_material)
		me.materials.append(core)
		for v in me.vertices:
			v.co -= hinge
		ob = bpy.data.objects.new(name, me)
		ob.location = hinge
		bpy.context.scene.collection.objects.link(ob)
		out.append(ob)
		print(f"PART {name} faces {len(me.polygons)}")
	bpy.data.objects.remove(o)
	return out


def build(out, preview=None):
	bpy.ops.wm.read_factory_settings(use_empty=True)
	o = load()
	tidy(o)
	paint(o)
	parts = split(o)
	bpy.ops.object.select_all(action="DESELECT")
	for p in parts:
		p.select_set(True)
	bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_yup=True,
		export_image_format="JPEG", export_image_quality=85)
	import glb_jpeg_fix  # Blender's JPEGs carry an EXIF block Godot can't read (models turn white)
	glb_jpeg_fix.fix(out)
	tris = sum(len(p.data.polygons) for p in parts)
	print(f"GOLEM_DONE {out} {tris} triangles")
	if preview:
		views(parts, preview)


def views(parts, path):
	"""Front / side / back like the concept sheet, plus a front picture with every piece in its own colour."""
	import math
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
	cam.data.ortho_scale = 5.2 * M
	scene.collection.objects.link(cam)
	scene.camera = cam
	t = Vector((0, 0, HEIGHT * 0.5))
	stem = path[:-4] if path.endswith(".png") else path
	for k, off in {"front": Vector((0, -10, 1.5)), "side": Vector((10, 0, 1.5)), "back": Vector((0, 10, 1.5)),
			"three": Vector((6, -8, 3))}.items():
		cam.location = t + off
		cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
		key.rotation_euler = cam.rotation_euler
		key.rotation_euler.x -= math.radians(35)
		key.rotation_euler.z -= math.radians(30)
		scene.render.filepath = f"{stem}_{k}.png"
		bpy.ops.render.render(write_still=True)
	byname = {p.name: p for p in parts}  # a punch pose: right arm swung forward and up, head turned, left leg stepping
	byname["g_arm_r"].rotation_euler = (math.radians(70), 0, math.radians(-15))
	byname["g_head"].rotation_euler = (0, 0, math.radians(25))
	byname["g_leg_l"].rotation_euler = (math.radians(30), 0, 0)
	for k, off in {"pose": Vector((6, -8, 3))}.items():
		cam.location = t + off
		cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
		scene.render.filepath = f"{stem}_{k}.png"
		bpy.ops.render.render(write_still=True)
	for p in parts:
		p.rotation_euler = (0, 0, 0)
	cols = [(0.6, 0.6, 0.6), (0.9, 0.8, 0.1), (0.1, 0.5, 0.9), (0.9, 0.2, 0.2), (0.2, 0.8, 0.3), (0.8, 0.3, 0.9)]
	for p, c in zip(parts, cols):
		m = bpy.data.materials.new("dbg_" + p.name)
		m.diffuse_color = (*c, 1)
		m.use_nodes = True
		m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*c, 1)
		p.data.materials.clear()
		p.data.materials.append(m)
	for k, off in {"parts": Vector((0, -10, 1.5)), "parts_side": Vector((10, 0, 1.5))}.items():
		cam.location = t + off
		cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
		scene.render.filepath = f"{stem}_{k}.png"
		bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	out = args[0] if args else str(GAME / "assets" / "models" / "monsters" / (MODELS[0] + ".glb"))
	build(out, args[1] if len(args) > 1 else None)
