extends RefCounted
## Fired clay finish. Keep the imported mesh and the camera's shared batches immutable.
const TRIM := ["wall","half_wall","wall_narrow","window_wall","window_wide","doorway","door"]
const PAINTS := ["hbbrick","hblime","hbmortar","hbtile","hbrune","hbgreen","hbcopper"]
static var _cache := {}
static var _variants := {}

static func _style(id: String) -> Vector2:
	for k in PAINTS.size():
		if id.begins_with(PAINTS[k]):
			return Vector2(k, float(id.hash()%997)/997.0)
	return Vector2(-1,0)


# Add the trim before the normal batching and LOD pass. Its texture is the
# existing limestone or copper, so no extra texture file is needed.
static func _dressed(source: Mesh, piece: String) -> Mesh:
	if piece not in TRIM or not source is ArrayMesh: return source
	var decorated := source.duplicate() as ArrayMesh
	var bronze := piece == "door"
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = preload("res://assets/textures/kit/hbcopper_a.png") if bronze else preload("res://assets/textures/kit/hblime_b.png")
	mat.albedo_color = Color("f2dfb7") if bronze else Color("ffebce")
	mat.roughness = .51 if bronze else .82
	mat.metallic = .42 if bronze else 0.
	preload("res://src/art/brick_trim.gd").new().build(piece,decorated,mat)
	return decorated


static func look(source: Mesh, piece: String) -> Mesh:
	if not source: return null
	if _cache.has(source): return _cache[source]
	var mesh := CameraFade.piece_look(_dressed(source,piece))
	var ids := {}
	for i in source.get_surface_count():
		var src := source.surface_get_material(i) as StandardMaterial3D
		if src and src.albedo_texture:
			ids[src.albedo_texture] = src.resource_name
	var out := mesh.duplicate() as Mesh
	for i in out.get_surface_count():
		var old := out.surface_get_material(i) as ShaderMaterial
		if not old or not "tex[16]" in old.shader.code: continue
		var styles := PackedVector2Array()
		for tex in old.get_shader_parameter("tex"):
			styles.append(_style(ids.get(tex,"")))
		if not _variants.has(old.shader):
			var sh := Shader.new()
			sh.code = old.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define HEARTHBRICK")
			_variants[old.shader] = sh
		var m := ShaderMaterial.new()
		m.shader = _variants[old.shader]
		for param in ["tex","albedo","uvso","rmse","emis","keep_low","see_amount"]:
			m.set_shader_parameter(param,old.get_shader_parameter(param))
		m.set_shader_parameter("kiln",styles)
		out.surface_set_material(i,m)
	_cache[source] = out
	return out
