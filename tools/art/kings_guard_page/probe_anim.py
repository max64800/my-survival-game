import bpy, sys
from mathutils import Vector
f = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=f)
dg = bpy.context.evaluated_depsgraph_get()
for o in bpy.context.scene.objects:
    if o.type == "MESH" and any(k in o.name for k in ("head_plate", "torso", "sabaton", "head_hair")):
        e = o.evaluated_get(dg)
        vs = [e.matrix_world @ v.co for v in e.data.vertices]
        lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
        hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
        print("BB", o.name, [round(x, 2) for x in lo], [round(x, 2) for x in hi], "mods", [m.type for m in o.modifiers], "parent", o.parent and o.parent.name)
arm = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
for a in arm:
    print("ARM", a.name, a.scale[:], a.parent and a.parent.name, a.animation_data and a.animation_data.action and a.animation_data.action.name)
    for b in ("Head", "head", "neck_01", "pelvis", "foot_l"):
        if b in a.pose.bones:
            pb = a.pose.bones[b]; print("  ", b, [round(x, 2) for x in (a.matrix_world @ pb.head)], [round(x, 2) for x in pb.scale])
