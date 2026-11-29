import bpy, sys
d, g = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=f"{d}/kg{g}.gltf")
bpy.ops.export_scene.gltf(filepath=f"{d}/guard{g}.glb", export_format='GLB', export_draco_mesh_compression_enable=True,
  export_draco_mesh_compression_level=7, export_image_format='JPEG', export_tangents=False, export_animations=True,
  export_skins=True, export_animation_mode='ACTIONS', export_vertex_color='ACTIVE', export_force_sampling=True,
  export_optimize_animation_size=True)
