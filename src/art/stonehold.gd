extends RefCounted
## Only instantiated cut-stone construction receives this finish.
const TRIM := ["wall","half_wall","wall_narrow","window_wall","window_wide","doorway","door","battlement","gateway","column_base","column_capital"]
const PAINTS := ["greystone","warmstone","stone_","wood_","copper_","slate","inlay"]
static var _cache := {}
static var _variants := {}

static func _style(id: String) -> Vector2:
	for k in PAINTS.size():
		if id.begins_with(PAINTS[k]):
			return Vector2(k, float(id.hash()%997)/997.0)
	return Vector2(-1,0)


# Build on a private copy before the regular material merge and LOD generation.
static func _dressed(source: Mesh, piece: String) -> Mesh:
	if piece not in TRIM or not source is ArrayMesh: return source
	var decorated := source.duplicate() as ArrayMesh
	preload("res://src/art/stone_trim.gd").new().build(piece,decorated)
	return decorated


static func look(source: Mesh, piece: String) -> Mesh:
	if not source: return null
	if _cache.has(source): return _cache[source]
	var dressed := _dressed(source,piece)
	var mesh := CameraFade.piece_look(dressed)
	var ids := {}
	for i in dressed.get_surface_count():
		var src := dressed.surface_get_material(i) as StandardMaterial3D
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
			sh.code = old.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define STONEHOLD")
			_variants[old.shader] = sh
		var m := ShaderMaterial.new()
		m.shader = _variants[old.shader]
		for param in ["tex","albedo","uvso","rmse","emis","keep_low","see_amount"]:
			m.set_shader_parameter(param,old.get_shader_parameter(param))
		m.set_shader_parameter("quarry",styles)
		out.surface_set_material(i,m)
	_cache[source] = out
	return out
