extends RefCounted
## The model paths in the plans are relative to assets/models. Never touch a source mesh.
const DAMAGED := ["wall_mossy","ruin_wall_worn","ruin_wall_collapsed","ruin_rubble",
	"barrel_smashed","chimney_fallen","beacon_bowl_fallen","spire_top_fallen","spire_wall_chunk",
	"gate_broken","door_broken"]
static var _looks := {}
static var _shaders := {}


static func kind(id: String) -> int:
	if id.begins_with("hbmoss") or id.ends_with("_moss"): return 0
	if id.begins_with("hbbrick") or id.begins_with("hbtile") or id.begins_with("brick"): return 1
	if id.begins_with("hbmortar"): return 2
	if "bone" in id: return 3
	if id.begins_with("hblime") or id.begins_with("limestone") or id.begins_with("warmstone"): return 4
	if "stone" in id or "slab" in id or "slate" in id or "marble" in id: return 5
	if "logend" in id: return 6
	if "wood" in id or "shack" in id or "timber" in id or "bark" in id: return 7
	if "copper" in id or "bronze" in id or "brass" in id or "hbrune" in id: return 8
	if "iron" in id or "steel" in id or "rust" in id or "silver" in id: return 9
	if "sack" in id or "cloth" in id or "rag" in id or "leather" in id or "rope" in id: return 10
	if "clay" in id or "urn" in id or "pottery" in id: return 11
	return -1


static func _style(id: String) -> Vector3:
	return Vector3(kind(id),float(id.hash()%997)/997.,2. if id.begins_with("hbmoss") or id.begins_with("hbbrick_moss") or id.begins_with("hblime_moss") else float("moss" in id))


static func look(source: Mesh) -> Mesh:
	if not source: return null
	if _looks.has(source): return _looks[source]
	var raw := source
	var ids := {}
	for i in raw.get_surface_count():
		var base := raw.surface_get_material(i) as StandardMaterial3D
		if base and base.albedo_texture:
			ids[base.albedo_texture] = base.resource_name
	var joined := CameraFade.piece_look(raw)
	var out := joined.duplicate() as Mesh
	for i in out.get_surface_count():
		var current := out.surface_get_material(i)
		var old := current as ShaderMaterial
		if current is StandardMaterial3D: old = CameraFade._see_version(current)
		if not old or not old.shader or not "see_cut" in old.shader.code: continue
		var batch := "tex[16]" in old.shader.code
		var styles := PackedVector3Array()
		var paints: Array = old.get_shader_parameter("tex") if batch else [old.get_shader_parameter("albedo_tex")]
		var any := false
		for tex in paints:
			var style := _style(ids.get(tex,""))
			if style.x>=0: any=true
			styles.append(style)
		if not any: continue
		if not _shaders.has(old.shader):
			var sh := Shader.new()
			sh.code = old.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define RUIN_FINISH")
			_shaders[old.shader] = sh
		var mat := ShaderMaterial.new()
		mat.shader = _shaders[old.shader]
		var params := ["tex","albedo","uvso","rmse","emis"] if batch else [
			"albedo","albedo_tex","has_tex","use_color","uv_scale","uv_offset","roughness","metallic","specular","emission","emission_energy","wear_kind"]
		for param in params:
			mat.set_shader_parameter(param,old.get_shader_parameter(param))
		if batch: mat.set_shader_parameter("patina",styles)
		else: mat.set_shader_parameter("patina",styles[0])
		out.surface_set_material(i,mat)
	_looks[source]=out
	return out
