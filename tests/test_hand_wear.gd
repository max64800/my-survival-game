extends TestCase
const Wear=preload("res://src/art/hand_wear.gd")

func test_materials_keep_their_identity() -> void:
	for item in [["iron_dark",2],["bronze_a",3],["shackplank_v7",1],["greystone_b",4],["hbbrick_a",7],
			["leather_dark",5],["bannercloth",6],["glow_cap",0],["eye_baked",0],["glass",0],["ice_block",0]]:
		check(Wear.medium(item[0])==item[1],"finish "+item[0])
	var base:=StandardMaterial3D.new()
	base.resource_name="iron_c"
	base.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	check(Wear.paint(base)==base,"transparent original retained")
	var glow:=StandardMaterial3D.new()
	glow.resource_name="iron_a"
	glow.emission_enabled=true
	check(Wear.paint(glow)==glow,"light retained")
	var wood:=StandardMaterial3D.new()
	wood.resource_name="wood_a"
	var see:=CameraFade._see_version(wood) as ShaderMaterial
	check(see.get_shader_parameter("wear_kind")==1,"preserve classification on fade")
	var batch:=MergedLook._paint([see],true)
	var flags:PackedVector4Array=batch.get_shader_parameter("emis")
	check((int(flags[0].w)>>2)==1,"preserve classification on batches")

func test_direct_import_surfaces() -> void:
	for path in ["items/axe_bronze","items/helm_bronze","monsters/chain_warden_v1","monsters/forge_golem_v0","monsters/soot_moth_v1","treasure/tr_chalice","cave/boulder_cluster"]:
		var model:Node3D=load("res://assets/models/"+path+".glb").instantiate()
		Wear.dress(model)
		var changed:=0
		for mi:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			for i in mi.mesh.get_surface_count():
				var src:=mi.mesh.surface_get_material(i) as StandardMaterial3D
				var dst:=mi.get_surface_override_material(i) as ShaderMaterial
				if not src or not dst: continue
				changed+=1
				check(dst==Wear.paint(src),path+" cached paint")
				check(dst.get_shader_parameter("paint_tex")==src.albedo_texture,path+" original painting")
				if src.normal_enabled: check(dst.get_shader_parameter("surface_tex")==src.normal_texture,path+" normal")
				if src.emission_enabled: check(dst.get_shader_parameter("light_map")==src.emission_texture,path+" emission")
				if src.roughness_texture: check(dst.get_shader_parameter("packed_map")==src.roughness_texture,path+" roughness")
		check(changed>0,path+" worn surfaces")
		model.free()
