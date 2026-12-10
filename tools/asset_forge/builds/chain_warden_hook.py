# The Chain Warden's chain link and hook (F1305, Claude, Dec 8, 2026).
#
#   blender --background --factory-startup --python tools/asset_forge/builds/chain_warden_hook.py -- [<preview dir>]
#
# Writes assets/models/monsters/chain_warden_link.glb (one chunky rusted long oval link, its middle at the origin; the game strings ~20 of them
# from his right hand to the hook, every second one turned a quarter round, like chain() in dungeon_rootwood.py)
# and assets/models/monsters/chain_warden_hook.glb (a rusted iron meat hook: an eye on top for the last link,
# a thick shank, a curl and a sharp barbed point). The hook's origin is its eye's top (where the chain pulls).
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402

ROOT = Path(__file__).resolve().parents[3]
OUTDIR = ROOT / "assets" / "models" / "monsters"
A = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PREV = Path(A[0]) if A else None


def tube(name, pts, radii, material, bevel=1.0):
	"""A bent iron bar along pts (x, z), each point its own thickness: hand-forged, thick to thin."""
	cu = bpy.data.curves.new(name, "CURVE")
	cu.dimensions = "3D"
	cu.bevel_depth = bevel
	cu.bevel_resolution = 3
	cu.use_fill_caps = True
	sp = cu.splines.new("POLY")
	sp.points.add(len(pts) - 1)
	for p, (x, z), r in zip(sp.points, pts, radii):
		p.co = (x, 0.0, z, 1.0)
		p.radius = r
	o = bpy.data.objects.new(name, cu)
	bpy.context.scene.collection.objects.link(o)
	bpy.context.view_layer.objects.active = o
	for s in bpy.context.scene.objects:
		s.select_set(s == o)
	bpy.ops.object.convert(target="MESH")
	o = bpy.context.object
	o.data.materials.append(material)
	bpy.ops.object.mode_set(mode="EDIT")
	bpy.ops.mesh.select_all(action="SELECT")
	bpy.ops.uv.smart_project(angle_limit=1.15)
	bpy.ops.object.mode_set(mode="OBJECT")
	kit.roughen(o, 0.0025, 1, seed=len(pts))
	return o


def finish(name):
	out = str(OUTDIR / f"{name}.glb")
	kit.save(out, str(PREV / f"{name}.png") if PREV else None, recenter=False, tex_size=256)
	return out


# ---------------------------------------------------------------- the link: a long oval (owner, Dec 10: "prolonged", not round),
# 11 cm long, 7 cm across, 1.8 cm thick bar (middle at the origin). A round ring whose two halves are pulled apart along x,
# so the sides run straight and the bar stays the same thickness all round.
LINK_STRETCH = 0.02  # m each half moves out (warden_chain.gd SPACING = 0.11 - 2 * 0.018 = 0.074)
kit.reset()
link = kit.ring(0.026, 0.009, (0, 0, 0), kit.tex_mat("rust", "dark"), rot=(90, 0, 0), seg=16)
for s_ in bpy.context.scene.objects:
	s_.select_set(s_ == link)
bpy.context.view_layer.objects.active = link
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
for v in link.data.vertices:
	if abs(v.co.x) > 1e-5:
		v.co.x += math.copysign(LINK_STRETCH, v.co.x)
link.data.update()
finish("chain_warden_link")

# ---------------------------------------------------------------- the hook: eye, shank, curl, barbed point
kit.reset()
RUST = kit.tex_mat("rust", "dark")
eye = kit.ring(0.028, 0.010, (0, 0, -0.03), RUST, rot=(90, 0, 0), seg=14)
# shank from under the eye down, round the curl and up to the point (x, z; metres)
P = [(0.0, -0.058), (0.0, -0.12), (0.004, -0.19), (0.012, -0.245), (0.038, -0.285), (0.075, -0.292),
	(0.105, -0.27), (0.12, -0.23), (0.118, -0.19), (0.108, -0.155)]
Rr = [0.016, 0.017, 0.017, 0.016, 0.015, 0.014, 0.012, 0.010, 0.007, 0.002]
tube("hook_bar", P, Rr, RUST)
# the barb: a short spur back down from near the point
tube("hook_barb", [(0.116, -0.205), (0.098, -0.218), (0.088, -0.238)], [0.006, 0.004, 0.0015], RUST)
# a forged collar where the shank meets the eye (hides the joint, every part touching)
kit.cylinder(0.021, 0.018, (0, 0, -0.064), kit.tex_mat("iron", "dark"), verts=8, bevel=0.003)
finish("chain_warden_hook")
