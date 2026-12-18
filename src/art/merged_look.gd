class_name MergedLook
## F1320 (Dec 12): joins a model's many plain paints into one part, so the graphics card draws it once, not once per
## paint. A clay brick wall has 14 paints (24 when mossy: one picture sheet per brick colour, mortar, lime and moss,
## the variant-sheet texture rule), and every paint of every 16 m batch is its own draw call: Orrin's walls made
## 7,400 draw calls a picture. The look stays the same: each corner keeps its paint's number (in UV2.x) and
## see_through_merged.gdshader looks the paint up. Up to 16 paints share one part (the shader's picture list).
## Only the always-on see-through paints of dungeon batches (CameraFade.see_mesh) go through here.

const MAX := 16
## The paint settings the merged shader reads, from a see_through.gdshader copy.
const _SEE_PARAMS := ["albedo", "albedo_tex", "has_tex", "use_color", "uv_scale", "uv_offset", "roughness",
	"metallic", "specular", "emission", "emission_energy", "keep_low"]

static var _shader: Shader         ## two-sided
static var _shader_one: Shader     ## one-sided
static var _paints := {}           ## [the joined parts' see-through paints..., one-sided] -> the merged paint
## Tests can turn it off; `-- nomerge` on the command line too (to compare before/after).
static var on := not OS.get_cmdline_user_args().has("nomerge")


## `mesh` = a model's see-through copy (its paints already swapped by CameraFade.see_mesh). Gives a new mesh whose
## see-through paints are joined, in parts of up to 16; any other paint stays its own part. Null = nothing to join.
## `made` gets each new merged paint (CameraFade fades them like the rest).
static func merge(mesh: Mesh, made: Array) -> Mesh:
	if not on or mesh == null or mesh.get_surface_count() < 2:
		return null
	var groups := {}  # true/false (two-sided) -> [surface index...]
	var others: Array[int] = []
	var all := []  # each surface's arrays, read once (reading them back can wait on the graphics card)
	for s in mesh.get_surface_count():
		all.append(mesh.surface_get_arrays(s))
	for s in mesh.get_surface_count():
		var m := mesh.surface_get_material(s) as ShaderMaterial
		var arrays: Array = all[s]
		if m == null or not _is_see(m.shader) or mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES \
				or arrays[Mesh.ARRAY_BONES] != null or arrays[Mesh.ARRAY_TEX_UV] == null:
			others.append(s)
			continue
		var two := m.shader == CameraFade.see_shader(true)
		if not groups.has(two):
			groups[two] = []
		(groups[two] as Array).append(s)
	var joined := 0
	for two in groups:
		joined += (groups[two] as Array).size() if (groups[two] as Array).size() >= 2 else 0
	if joined < 2:
		return null
	var im := ImporterMesh.new()
	for two in groups:
		var list: Array = groups[two]
		if list.size() < 2:
			others.append_array(list)
			continue
		for start in range(0, list.size(), MAX):
			var part: Array = list.slice(start, start + MAX)
			if part.size() == 1:
				others.append(part[0])
				continue
			var mats: Array[ShaderMaterial] = []
			for s: int in part:
				mats.append(mesh.surface_get_material(s) as ShaderMaterial)
			var key: Array = [two]
			key.append_array(mats)
			if not _paints.has(key):
				_paints[key] = _paint(mats, two)
				made.append(_paints[key])
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, _join(all, part), [], {}, _paints[key])
	for s in others:
		im.add_surface(mesh.surface_get_primitive_type(s), all[s], [], {}, mesh.surface_get_material(s))
	im.generate_lods(60.0, 0.0, [])  # (the far-away simpler shapes, as the model importer makes them)
	return im.get_mesh()


static func _is_see(sh: Shader) -> bool:
	return sh != null and (sh == CameraFade.see_shader(true) or sh == CameraFade.see_shader(false))


## One surface from several: vertices, normals, uvs, colours (white where a part had none) and, in UV2.x, each
## vertex's paint number (its place in `part`).
static func _join(all: Array, part: Array) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var any_color := false
	for s: int in part:
		any_color = any_color or all[s][Mesh.ARRAY_COLOR] != null
	for li in part.size():
		var a: Array = all[part[li]]
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var base := verts.size()
		verts.append_array(v)
		var n = a[Mesh.ARRAY_NORMAL]
		if n == null:
			var up := PackedVector3Array()
			up.resize(v.size())
			up.fill(Vector3.UP)
			n = up
		normals.append_array(n)
		uvs.append_array(a[Mesh.ARRAY_TEX_UV])
		var l := PackedVector2Array()
		l.resize(v.size())
		l.fill(Vector2(li, 0.0))
		uv2.append_array(l)
		if any_color:
			var c = a[Mesh.ARRAY_COLOR]
			if c == null:
				var w := PackedColorArray()
				w.resize(v.size())
				w.fill(Color.WHITE)
				c = w
			colors.append_array(c)
		var ix = a[Mesh.ARRAY_INDEX]
		if ix == null:
			for i in v.size():
				idx.append(base + i)
		else:
			for i: int in ix:
				idx.append(base + i)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TEX_UV] = uvs
	out[Mesh.ARRAY_TEX_UV2] = uv2
	if any_color:
		out[Mesh.ARRAY_COLOR] = colors
	out[Mesh.ARRAY_INDEX] = idx
	return out


## The merged paint: each joined see-through paint's settings in the shader's lists (colours made linear, as the
## `source_color` hint does for the single paint).
static func _paint(mats: Array[ShaderMaterial], two: bool) -> ShaderMaterial:
	if _shader == null:
		_shader = load("res://src/art/see_through_merged.gdshader")
		_shader_one = Shader.new()
		_shader_one.code = _shader.code.replace("render_mode cull_disabled;", "render_mode cull_back;")
	var p := ShaderMaterial.new()
	p.shader = _shader if two else _shader_one
	var texs: Array[Texture2D] = []
	var alb := PackedVector4Array()
	var uvso := PackedVector4Array()
	var rmse := PackedVector4Array()
	var emis := PackedVector4Array()
	var keep_low := false
	for m in mats:
		var t = m.get_shader_parameter("albedo_tex")
		var has: bool = _b(m.get_shader_parameter("has_tex")) and t != null
		texs.append(t if has else null)
		var c: Color = _col(m.get_shader_parameter("albedo"), Color.WHITE).srgb_to_linear()
		alb.append(Vector4(c.r, c.g, c.b, c.a))
		var sc: Vector3 = _v3(m.get_shader_parameter("uv_scale"), Vector3.ONE)
		var of: Vector3 = _v3(m.get_shader_parameter("uv_offset"), Vector3.ZERO)
		uvso.append(Vector4(sc.x, sc.y, of.x, of.y))
		rmse.append(Vector4(_f(m.get_shader_parameter("roughness"), 1.0), _f(m.get_shader_parameter("metallic"), 0.0),
			_f(m.get_shader_parameter("specular"), 0.5), _f(m.get_shader_parameter("emission_energy"), 0.0)))
		var e: Color = _col(m.get_shader_parameter("emission"), Color.BLACK).srgb_to_linear()
		var flags := (1 if has else 0) + (2 if _b(m.get_shader_parameter("use_color")) else 0)
		# Low bits select the texture and vertex tint. Upper bits carry the workshop material.
		flags |= int(_f(m.get_shader_parameter("wear_kind"),0.0)) << 2
		emis.append(Vector4(e.r, e.g, e.b, flags))
		keep_low = keep_low or _b(m.get_shader_parameter("keep_low"))
	while texs.size() < MAX:
		texs.append(null)
		alb.append(Vector4.ZERO)  # one by one: packed lists put in a list are copies
		uvso.append(Vector4.ZERO)
		rmse.append(Vector4.ZERO)
		emis.append(Vector4.ZERO)
	p.set_shader_parameter("tex", texs)
	p.set_shader_parameter("albedo", alb)
	p.set_shader_parameter("uvso", uvso)
	p.set_shader_parameter("rmse", rmse)
	p.set_shader_parameter("emis", emis)
	p.set_shader_parameter("keep_low", keep_low)
	p.set_shader_parameter("see_amount", 0.0)
	return p


static func _col(v, fallback: Color) -> Color:
	return v if v is Color else fallback


static func _v3(v, fallback: Vector3) -> Vector3:
	return v if v is Vector3 else fallback


static func _b(v) -> bool:
	return v is bool and v


static func _f(v, fallback: float) -> float:
	return float(v) if v != null else fallback
