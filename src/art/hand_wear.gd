extends RefCounted
# Surface overrides leave the imported mesh (including skins, pivots and collision data) alone.
static var paints:Dictionary={}
static var one_sided:Shader

static func medium(label:String) -> int:
	var key:=label.to_lower()
	if key=="rock_crystal" or key in ["golem_arm","golem_body"]: return 4
	if key in ["warden_arm","warden_body","warden_gear"]: return 2
	if key in ["glow_moth_body","glow_moth_legs","glow_moth_wing"]: return 8
	if key in ["white","red","meat","snailmeat","fat"]: return 8
	if key=="tools" or key.begins_with("tools."): return 5
	for token in ["ice","frost","rime","water","glass","glow","gem","eye","crystal","flame","ember","skin","face","hair","beard","magic","ghost"]:
		if token in key: return 0
	for token in ["plank","timber","wood","shack","bark","root","logend"]:
		if token in key: return 1
	for token in ["iron","steel","silver","rust","metal","chain","tin_"]:
		if token in key: return 2
	for token in ["bronze","brass","gold","copper","hbrune"]:
		if token in key: return 3
	for token in ["stone","rock","slate","mortar","hblime","slab","marble","basalt","granite","soil","charcoal"]:
		if token in key: return 4
	for token in ["leather","hide","strap","pelt","sole","wing","fur"]:
		if token in key: return 5
	for token in ["cloth","rope","sack","linen","rag","silk","canvas","wool","banner","straw","tools_map"]:
		if token in key: return 6
	for token in ["brick","tile","clay","urn","pottery"]:
		if token in key: return 7
	for token in ["moss","fern","fung","leaf","mush","chitin","shell","vine","grass","gill","sprout","truffle","stem_","mflesh","mi_trim_props","tinycaps"]:
		if token in key: return 8
	if "bone" in key or "tooth" in key or "claw" in key or "fang" in key: return 9
	return 4 if key=="c" or key.begins_with("c.") else 0

static func paint(source:Material) -> Material:
	var m:=source as StandardMaterial3D
	if not m: return source
	if paints.has(m): return paints[m]
	var kind:=medium(m.resource_name)
	if m.resource_name=="Material_0":
		kind=3 if "helm_bronze" in m.resource_path else 4
	# Preserve cutouts and effects. Baked armour can include an emissive map in the same sheet.
	var packed:=m.roughness_texture!=null and m.roughness_texture==m.metallic_texture
	var luminous:=m.emission_enabled and m.emission_texture!=null and packed
	if kind==0 or m.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED or (m.emission_enabled and not luminous) \
			or m.shading_mode!=BaseMaterial3D.SHADING_MODE_PER_PIXEL or m.next_pass or m.ao_enabled \
			or ((m.roughness_texture or m.metallic_texture) and not packed) or m.cull_mode==BaseMaterial3D.CULL_FRONT:
		paints[m]=source
		return source
	var out:=ShaderMaterial.new()
	var shader:=preload("res://src/art/worn_import.gdshader")
	if m.cull_mode==BaseMaterial3D.CULL_BACK:
		if not one_sided:
			one_sided=Shader.new()
			one_sided.code=shader.code.replace("cull_disabled","cull_back")
		shader=one_sided
	out.shader=shader
	out.resource_name=m.resource_name
	out.set_shader_parameter("medium_id",kind)
	out.set_shader_parameter("dye",m.albedo_color)
	out.set_shader_parameter("paint_tex",m.albedo_texture)
	out.set_shader_parameter("tinted",m.vertex_color_use_as_albedo)
	out.set_shader_parameter("uv_scale",m.uv1_scale)
	out.set_shader_parameter("uv_offset",m.uv1_offset)
	out.set_shader_parameter("matte",m.roughness)
	out.set_shader_parameter("metal",m.metallic)
	out.set_shader_parameter("shine",m.metallic_specular)
	if packed:
		out.set_shader_parameter("packed_map",m.roughness_texture)
		out.set_shader_parameter("use_packed",true)
	if luminous:
		out.set_shader_parameter("light_map",m.emission_texture)
		out.set_shader_parameter("light_tint",m.emission)
		out.set_shader_parameter("power",m.emission_energy_multiplier)
		out.set_shader_parameter("additive",m.emission_operator==BaseMaterial3D.EMISSION_OP_ADD)
	if m.normal_enabled and m.normal_texture:
		out.set_shader_parameter("surface_tex",m.normal_texture)
		out.set_shader_parameter("depth",m.normal_scale)
	paints[m]=out
	return out

static func dress(root:Node3D) -> Node3D:
	for part:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		if not part.mesh or part.material_override: continue
		for i in part.mesh.get_surface_count():
			if part.get_surface_override_material(i): continue
			var original:=part.mesh.surface_get_material(i)
			var replacement:=paint(original)
			if replacement!=original: part.set_surface_override_material(i,replacement)
	return root
