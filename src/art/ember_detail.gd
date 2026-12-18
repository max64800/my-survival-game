extends RefCounted
const DIR := "res://assets/models/ember/"
static var paintings := {}
static var meshes := {}

static var pending := {}

static func prime() -> void:
	# The 12 variant bodies share moving joints with the existing GLBs.
	# Start disk reads during level assembly rather than on first contact.
	for kind in ["rock_snail","rock_beetle","cave_bat"]:
		for look in MonsterModel.LOOKS:
			for part in (["body","wing_l","wing_r","web_mid_l","web_mid_r","web_tip_l","web_tip_r"] if kind=="cave_bat" else ["body"]):
				var key: String = kind+"_"+look+"_"+part
				if not meshes.has(key) and not pending.has(key):
					var path := DIR+key+".res"
					if ResourceLoader.load_threaded_request(path)==OK: pending[key]=path

static func collect() -> void:
	for key in pending.keys():
		if ResourceLoader.load_threaded_get_status(pending[key])==ResourceLoader.THREAD_LOAD_LOADED:
			meshes[key]=ResourceLoader.load_threaded_get(pending[key])
			pending.erase(key)

static func mesh(key: String) -> Mesh:
	if pending.has(key):
		meshes[key]=ResourceLoader.load_threaded_get(pending[key])
		pending.erase(key)
	if not meshes.has(key):
		meshes[key] = load(DIR+key+".res")
	return meshes[key]

static func relief(holder: Node3D, key: String, finish: int, reach: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = key
	mi.mesh = mesh(key)
	if not paintings.has(finish):
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://src/art/ember_relief.gdshader")
		paint.set_shader_parameter("rock",preload("res://assets/textures/kit/brownrock_b.png") if finish==0 else preload("res://assets/textures/kit/greystone_a.png"))
		paint.set_shader_parameter("leaf",preload("res://assets/textures/kit/bark_tree_moss.png"))
		paint.set_shader_parameter("finish_type",finish)
		paintings[finish] = paint
	mi.material_override = paintings[finish]
	mi.visibility_range_end = reach
	mi.visibility_range_end_margin = 1.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if finish==2 or GraphicsSettings.preset in ["potato","low"] else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	holder.add_child(mi)
	return mi

# Save the original mesh and all per-monster paints, including eye and damage signals.
static func fit(model: Node3D, family: String) -> Array:
	var swaps := []
	var skin: String = model.get_meta("look","")
	if skin.is_empty(): return swaps
	for node: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var part := String(node.name)
		if part != "body" and not (family=="cave_bat" and (part.begins_with("wing_") or part.begins_with("web_"))): continue
		var new_mesh := mesh(family+"_"+skin+"_"+part)
		if not new_mesh or node.mesh == null or node.mesh.get_surface_count() != new_mesh.get_surface_count(): continue
		var source := []
		var upgraded := []
		for i in node.mesh.get_surface_count():
			var original := node.get_surface_override_material(i)
			source.append(original)
			var paint := node.get_active_material(i)
			if paint is StandardMaterial3D and String(paint.resource_name).begins_with("stone"):
				paint = paint.duplicate()
				paint.roughness = 0.76
			elif paint is StandardMaterial3D and String(paint.resource_name).begins_with("membrane"):
				paint = paint.duplicate()
				paint.backlight_enabled = true
				paint.backlight = Color(.31,.12,.054)
				paint.roughness = .63
			upgraded.append(paint)
		var crest: MeshInstance3D
		# The new snail relies on the continuous shell instead of loose spiral trim.
		if part == "body" and family!="rock_beetle" and not model.has_meta("snail_fringe") and not model.has_meta("bat_ruff"):
			var trim := family if skin=="mossy" or family=="cave_bat" else family+"_"+skin+"_trim"
			crest = relief(node,trim,3,13.0)
			crest.visible = false
		swaps.append([node,node.mesh,new_mesh,source,upgraded,crest])
	return swaps

static func dress(swaps: Array, on: bool) -> void:
	for row in swaps:
		var part: MeshInstance3D = row[0]
		if not is_instance_valid(part): continue
		part.mesh = row[2 if on else 1]
		var paints: Array = row[4 if on else 3]
		for i in paints.size(): part.set_surface_override_material(i,paints[i])
		if is_instance_valid(row[5]): row[5].visible = on
