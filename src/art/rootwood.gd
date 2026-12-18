extends RefCounted
## Render-only finish for the Shack. Leave stone feet, hardware, rope and glass alone.
const FINISH := preload("res://src/art/rootwood.gdshader")
const FRAMES := ["wall", "window_wall", "window_wide", "doorway", "half_wall", "wall_narrow", "lattice_wall"]
const OTHER := ["archery_target","banner","barrel","barrel_smashed","bench","chair","crate","head_wheel","rug","shelf","spear_rack","straw_dummy","table","wall_shield","weapon_rack"]

static var _trim_paint: ShaderMaterial
static var _finished := {}
static var _variants := {}

static func _kind(id: String) -> int:
	if id.begins_with("shackplank") or id.begins_with("hbtimber"):
		return 0
	if id.begins_with("shackbark") or id.begins_with("bark_"):
		return 1
	if id.begins_with("shacklogend"):
		return 2
	if id.begins_with("shackshingle"):
		return 3
	if id.begins_with("wood_"):
		return 4
	return -1


# These four wooden column GLBs were exported with the marble kit's materials.
# Swap their paintings on this copy only. Stone-family columns keep the originals.
static func _column_paint(id: String) -> Texture2D:
	if id == "marble_b":
		return preload("res://assets/textures/kit/shackplank_v3.png")
	return preload("res://assets/textures/kit/shackplank_v6.png")


static func look(source: Mesh, piece: String, family: String) -> Mesh:
	var mesh := CameraFade.piece_look(source)
	if not mesh or not family.begins_with("plank") or piece in OTHER:
		return mesh
	if _finished.has(mesh):
		return _finished[mesh]
	var column := piece == "column" or piece.begins_with("column_")
	var ids := {}
	for i in source.get_surface_count():
		var src := source.surface_get_material(i) as StandardMaterial3D
		if src and src.albedo_texture:
			ids[src.albedo_texture] = src.resource_name
	var trim := piece in FRAMES or piece=="door" or piece in [
		"roof_26","roof_45","roof_26_outer","roof_45_outer","roof_26_ridge","roof_45_ridge"]
	# Only the render copy gains geometry. Keep the original mesh and its LODs intact.
	var out := mesh.duplicate() as Mesh if trim or mesh==source else mesh
	for i in out.get_surface_count():
		var old := out.surface_get_material(i)
		var m := ShaderMaterial.new()
		if old is ShaderMaterial and "tex[16]" in old.shader.code:
			var styles := PackedVector2Array()
			var paints: Array = old.get_shader_parameter("tex").duplicate()
			for k in paints.size():
				var id: String = ids.get(paints[k], "")
				if column and id.begins_with("marble_"):
					paints[k] = _column_paint(id)
					id = "shackplank_v3" if id == "marble_b" else "shackplank_v6"
				styles.append(Vector2(_kind(id),fposmod(id.to_int()*.618+.13,1.0)))
			if not _variants.has(old.shader):
				var sh := Shader.new()
				sh.code = old.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define ROOTWOOD")
				_variants[old.shader] = sh
			m.shader = _variants[old.shader]
			m.set_shader_parameter("tex",paints)
			for param in ["albedo","uvso","rmse","emis","keep_low","see_amount"]:
				m.set_shader_parameter(param,old.get_shader_parameter(param))
			m.set_shader_parameter("styles",styles)
		else:
			var tex: Texture2D
			if old is StandardMaterial3D:
				tex = old.albedo_texture
			elif old is ShaderMaterial:
				tex = old.get_shader_parameter("albedo_tex")
			var id: String = ids.get(tex,"")
			if column and id.begins_with("marble_"):
				tex = _column_paint(id)
				id = "shackplank_v3" if id == "marble_b" else "shackplank_v6"
			if _kind(id) < 0:
				continue
			m.shader = FINISH
			m.set_shader_parameter("paint",tex)
			m.set_shader_parameter("kind",_kind(id))
			m.set_shader_parameter("variant",fposmod(id.to_int()*.618+.13,1.0))
		out.surface_set_material(i,m)
	if trim and out is ArrayMesh:
		if not _trim_paint:
			_trim_paint = ShaderMaterial.new()
			_trim_paint.shader = FINISH
			_trim_paint.set_shader_parameter("paint", preload("res://assets/textures/kit/shackplank_v6.png"))
			_trim_paint.set_shader_parameter("stain",Vector3(.55,.51,.49))
			_trim_paint.set_shader_parameter("variant",.48)
		preload("res://src/art/timber_trim.gd").new().build(piece,out,_trim_paint)
	_finished[mesh] = out
	return out


static func fallback(tint: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = FINISH
	m.set_shader_parameter("projected",true)
	m.set_shader_parameter("paint",preload("res://assets/textures/kit/shackplank_a.png"))
	m.set_shader_parameter("stain",Vector3(tint.r,tint.g,tint.b)*1.45)
	return m
