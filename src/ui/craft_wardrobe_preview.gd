extends RefCounted
## Static close-up of the same authored pieces used on the dwarf's skeleton.

const Outfit := preload("res://src/player/dwarf_outfit.gd")

static func build(id: String, back := false) -> Node3D:
	var slot := Inventory.equip_slot_for(id)
	var tier := id.get_slice("_", 1)
	if tier == "hide":
		tier = "leather"
	var source_path: String = DwarfRig.ARMOR_PLATES.get(tier, "") if slot in ["head", "chest"] else ""
	if source_path.is_empty():
		source_path = DwarfRig.ARMOR_FILES.get(tier, "")
	if source_path.is_empty() or not ResourceLoader.exists(source_path):
		return null
	var source := (load(source_path) as PackedScene).instantiate()
	var display := Node3D.new()
	for entry in source.find_children("armor_%s_*" % slot, "MeshInstance3D", true, false):
		var part := String(entry.name)
		if part.ends_with("_hair") or "gauntlet" in part:
			continue
		var path := Outfit.DIR + tier + "_" + part + ".res"
		var view := MeshInstance3D.new()
		var modern := ResourceLoader.exists(path)
		view.mesh = load(path) if modern else entry.mesh
		for i in mini(view.mesh.get_surface_count(), entry.mesh.get_surface_count()):
			var original: Material = entry.get_active_material(i)
			if modern and part.ends_with("_plate") and original is BaseMaterial3D:
				original = _plate(original, slot, tier)
			view.set_surface_override_material(i, original)
		display.add_child(view)
	source.free()
	if display.get_child_count() == 0:
		display.free()
		return null
	var flat := Node3D.new()
	flat.add_child(display)
	display.rotation.x = PI / 2.0 if back else -PI / 2.0
	return flat


static func _plate(source: BaseMaterial3D, slot: String, tier: String) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://src/player/dwarf_outfit.gdshader")
	paint.set_shader_parameter("piece", {"head": 11, "chest": 12}.get(slot, 10))
	paint.set_shader_parameter("bronze", tier == "bronze")
	paint.set_shader_parameter("base", source.albedo_color)
	paint.set_shader_parameter("paint", source.albedo_texture)
	paint.set_shader_parameter("rough", source.roughness)
	paint.set_shader_parameter("metal", source.metallic)
	return paint


## The mount belongs to the preview surface. Test a few vertical rays on each
## segment and keep the nearest contact to the desired point. No runtime body.
static func contact(model: Node3D, origin: Vector3, offsets: Array[Vector2]) -> Vector3:
	var height: Array[float] = []
	var probes: Array[Vector3] = []
	for offset in offsets:
		height.append(-INF)
		probes.append(origin + Vector3(offset.x, 0, offset.y))
	for child in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		var xf := mesh.global_transform
		var box := xf * mesh.get_aabb()
		var inverse := xf.affine_inverse()
		var triangles: TriangleMesh
		for i in probes.size():
			if not _covers(box, probes[i]):
				continue
			if triangles == null:
				triangles = mesh.mesh.generate_triangle_mesh()
				if triangles == null:
					break
			var hit: Dictionary = triangles.intersect_ray(inverse * (probes[i] + Vector3.UP * 3.0),
				(inverse.basis * Vector3.DOWN).normalized())
			if not hit.is_empty():
				var position: Vector3 = xf * (hit.position as Vector3)
				height[i] = maxf(height[i], position.y)
	for i in probes.size():
		if height[i] > -INF:
			return Vector3(probes[i].x, height[i] + 0.009, probes[i].z)
	return origin


static func _covers(box: AABB, point: Vector3) -> bool:
	return point.x >= box.position.x and point.x <= box.end.x and point.z >= box.position.z and point.z <= box.end.z
