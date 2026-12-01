# Hearthbrick v2: the 4 old diagonal pieces (owner, Nov 20: the old ones failed the model checks). They are hidden in
# the build menu ("legacy") and only load in old saves, but they now match the new Hearthbrick look.
# Each one is the new v2 wall / half wall / window wall / railing built 2.83 m long (corner to corner of a 2 m square),
# its ends cut to points by the square's four sides (so nothing pokes out of the box, rule 3), then turned 45 degrees
# the way the game turns them (piece_mesh.gd _diagonal: from (-1, -1) to (1, 1)).
#   blender --background --factory-startup --python builds/hearthbrick_v2_diagonal.py -- [grey] [out=<folder>] [install=1] [piece ...]
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import kit  # noqa: E402
import kit_zone1 as K  # noqa: E402
import hearthbrick_v2 as HB  # noqa: E402
import hearthbrick_v2_walls as HW  # noqa: E402
import hearthbrick_v2_frame as HF  # noqa: E402

SV = HB.SV
E = HB.E
L = 2 * math.sqrt(2) * (1 - E) + 0.01   # long enough to reach both cut points


def cut_to_square(c=1.0 - E):
	"""Cut every part (built along x, centred) by the 2 m square's sides as they will lie after the 45-degree turn.
	The mortar sheet's cut faces sit 1.2 cm behind the bricks' (no shimmer, as in hearthbrick_v2_walls)."""
	s = 1 / math.sqrt(2)
	# Godot (x, z) normals of the square's sides in the wall's own space (world x' = (x - z)/sqrt2, z' = (x + z)/sqrt2)
	normals = [(s, -s), (-s, s), (s, s), (-s, -s)]
	dg = bpy.context.evaluated_depsgraph_get()
	for o in list(bpy.data.objects):
		if o.type != "MESH":
			continue
		me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))   # chisel bevels applied first
		o.modifiers.clear()
		o.data = me
		bm = bmesh.new()
		bm.from_mesh(me)
		bm.transform(o.matrix_world)
		cc = c - (0.012 if o.get("role") == "mortar" else 0.0)
		for (nx, nz) in normals:
			n = (nx, -nz, 0.0)   # Godot -> Blender
			geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
			res = bmesh.ops.bisect_plane(bm, geom=geom, dist=1e-5, plane_co=(n[0] * cc, n[1] * cc, 0), plane_no=n, clear_outer=True)
			cut = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
			if cut:
				bmesh.ops.holes_fill(bm, edges=cut, sides=0)
		bm.transform(o.matrix_world.inverted())
		if not bm.faces:
			bm.free()
			bpy.data.objects.remove(o)
			continue
		bm.to_mesh(me)
		bm.free()
	# slivers left at the points (too small to be a real brick) would look like crumbs
	for o in list(bpy.data.objects):
		if o.type == "MESH" and o.get("role") in ("brick", "lime") and sum(p.area for p in o.data.polygons) < 0.004:
			bpy.data.objects.remove(o)


def turn():
	"""Turn everything 45 degrees round the up axis (Godot Basis(UP, -PI/4) = Blender Z by -45 degrees)."""
	R = Matrix.Rotation(math.radians(-45), 4, "Z")
	for o in bpy.data.objects:
		if o.type == "MESH":
			o.data.transform(o.matrix_world)
			o.matrix_world = Matrix.Identity(4)
			o.data.transform(R)


PIECES = {
	"wall_diagonal": (lambda: HB.wall_body(w=L), HB.paint),
	"half_wall_diagonal": (lambda: HW.body(w=L, h=1.0, courses=4), HW.paint),
	"window_diagonal": (lambda: HB.wall_body(w=L, window=True), HB.paint),
	"railing_diagonal": (lambda: HF.railing(w=L), HF.paint),
}


if __name__ == "__main__":
	args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
	grey = "grey" in args
	out_dir = next((Path(a[4:]) for a in args if a.startswith("out=")), HB.OUT_DEFAULT)
	names = [a for a in args if a in PIECES] or list(PIECES)
	install = "install=1" in args
	if install:
		out_dir = K.OUT
	out_dir.mkdir(parents=True, exist_ok=True)
	for name in names:
		K.rng.seed(sum(map(ord, name + "hearthbrick2")))
		kit.reset()
		build, paint = PIECES[name]
		build()
		cut_to_square()
		HB.split_big_faces()
		if grey:
			SV.make_grey()
		else:
			paint()
		turn()
		K.fit_check(name)
		png = str(K.JOUR / f"{name}__clay_brick.png") if install else None
		kit.save(str(out_dir / f"{name}__clay_brick.glb"), png, recenter=False, tex_size=512)
		print("PIECE_OK", name)
