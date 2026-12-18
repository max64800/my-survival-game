extends RefCounted
const Sculpt=preload("res://src/art/workshop_sculpt.gd")
const INLAY={"column_base":1,"column_capital":2,"column_shaft":3,"cornice":4,"cornice_corner":4,
	"edge_strip":5,"railing":5,"railing_stairs":5,"railing_narrow":8,
	"stairs":6,"stairs_corner":6,"stairs_spiral":7,"ramp":6}
static var _bands:Dictionary={}
static var _looks:Dictionary={}
static var _shaders:Dictionary={}

static func _style(id:String) -> Vector3:
	var prefix:=id.get_slice("_",0)
	var code:=0
	match prefix:
		"wood","bark","mushwood","greywood","shackplank","shackbark","hbtimber": code=1
		"iron","steel","silver","rust": code=2
		"copper","gold","bronze","hbcopper": code=3
		"stone","slab","greystone","basalt","limestone","marble","brownrock": code=4
		"leather","hide": code=5
		"cloth","sack","rope","bannercloth","rugcloth": code=6
		"clay","brick","pottery": code=7
		"ember","ember.001": code=8
		"charcoal": code=9
		"glass","crystal","gland","water","glow","gill","fire": code=-1
	return Vector3(code,float(id.hash()%107)/107.,0.)

static func bind(source:Mesh,id:String) -> Mesh:
	if not source is ArrayMesh: return source
	var key:=[source,id]
	if not _looks.has(key):
		var out:=source.duplicate() as ArrayMesh
		if INLAY.has(id):
			for i in out.get_surface_count():
				var mat:=out.surface_get_material(i) as ShaderMaterial
				if not mat or not mat.shader or not "JOIN_INLAY" in mat.shader.code: continue
				if not _bands.has(mat.shader):
					var shader:=Shader.new()
					shader.code=mat.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define JOIN_INLAY")
					_bands[mat.shader]=shader
				var dressed:=ShaderMaterial.new()
				dressed.shader=_bands[mat.shader]
				for prop in mat.shader.get_shader_uniform_list():
					var value:Variant=mat.get_shader_parameter(prop.name)
					if value!=null: dressed.set_shader_parameter(prop.name,value)
				dressed.set_shader_parameter("join_kind",INLAY[id])
				out.surface_set_material(i,dressed)
		else:
			preload("res://src/art/workshop_trim.gd").new().build(out,id)
		_looks[key]=out
	return _looks[key]

static func dress(scene:Node3D,id:String) -> void:
	for part:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		if part.mesh:
			part.mesh=look(part.mesh,id)
	if id=="cooking_pot": Sculpt.vapor(scene)

static func look(source: Mesh,id:String) -> Mesh:
	if not source: return null
	var key:=[source,id]
	if _looks.has(key): return _looks[key]
	if id in Sculpt.REBUILT:
		_looks[key]=Sculpt.sculpt(id)
		return _looks[key]
	var raw:=Sculpt.prepare(source,id)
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
			var style := _style(ids.get(tex,"") if tex else "")
			if style.x>=0: any=true
			styles.append(style)
		if not any: continue
		if not _shaders.has(old.shader):
			var sh := Shader.new()
			sh.code = old.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define WORKSHOP")
			_shaders[old.shader] = sh
		var mat := ShaderMaterial.new()
		mat.shader = _shaders[old.shader]
		var params := ["tex","albedo","uvso","rmse","emis"] if batch else [
			"albedo","albedo_tex","has_tex","use_color","uv_scale","uv_offset","roughness","metallic","specular","emission","emission_energy","wear_kind"]
		for param in params:
			mat.set_shader_parameter(param,old.get_shader_parameter(param))
		if batch: mat.set_shader_parameter("craft",styles)
		else: mat.set_shader_parameter("craft",styles[0])
		out.surface_set_material(i,mat)
	if out is ArrayMesh:
		if Sculpt.PARTS.has(id):
			var detail:=Sculpt.sculpt(id)
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,detail.surface_get_arrays(0))
			out.surface_set_material(out.get_surface_count()-1,detail.surface_get_material(0))
		else:
			preload("res://src/art/workshop_trim.gd").new().build(out,id)
	_looks[key]=out
	return out
