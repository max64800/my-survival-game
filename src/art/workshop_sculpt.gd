extends RefCounted
const REBUILT=["smelter","twin_smelter","kiln","stone_oven","anvil","chopping_block","campfire","crate_ore_fill",
	"copper_drip_basin","drip_bucket","crystal_sconce","glow_lamp","glow_marker","grindstone","training_dummy","tanning_rack","bellows"]
const PARTS={"bed":"sack_b","farm_plot":"soil_b"}
const WORN=["smelter","twin_smelter","stone_oven","anvil","bellows","chopping_block","copper_drip_basin"]
const HEAT={
	"stone_oven":[Vector3(-.05,.668,.304)],
	"smelter":[Vector3(0,.245,.39)],
	"twin_smelter":[Vector3(-.712,.245,.334),Vector3(.712,.245,.334)]
}

static func tune_fire(flame:Node3D,width:float) -> void:
	for p:GPUParticles3D in flame.get_children():
		p.local_coords=true
		p.visibility_range_end=18.
		p.visibility_range_end_margin=2.
		var pm:=p.process_material as ParticleProcessMaterial
		if p.lifetime<1.:
			pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
			pm.emission_box_extents=Vector3(width,.022,.035)
			pm.scale_min=.45
			pm.scale_max=1.04
			pm.initial_velocity_max=.59
			var tongue:=p.draw_pass_1 as QuadMesh
			tongue.size*=Vector2(.54,.84)
			pm.angle_min=-15.
			pm.angle_max=15.
			p.amount=17

static func mount_heat(model:Node3D,id:String) -> void:
	for point:Vector3 in HEAT.get(id,[]):
		var flame:=preload("res://src/art/fire.gd").new(.55 if id=="stone_oven" else .48,false)
		flame.position=point
		flame.ready.connect(tune_fire.bind(flame,.167 if id=="stone_oven" else .125),CONNECT_ONE_SHOT)
		model.add_child(flame)
		var glow:=OmniLight3D.new()
		glow.position=point+Vector3(0,.065,.043)
		glow.omni_range=.69
		glow.light_color=Color("ff8027")
		glow.light_energy=1.42
		glow.distance_fade_enabled=true
		glow.distance_fade_begin=9.
		glow.distance_fade_length=4.
		model.add_child(glow)

static var finish:ShaderMaterial
static var steam:QuadMesh

static func shared_finish() -> ShaderMaterial:
	if not finish:
		finish=ShaderMaterial.new()
		finish.shader=preload("res://src/art/forged_goods.gdshader")
		finish.set_shader_parameter("stone",preload("res://assets/textures/kit/greystone_b.png"))
		finish.set_shader_parameter("timber",preload("res://assets/textures/kit/shackplank_v3.png"))
		finish.set_shader_parameter("earth",preload("res://assets/textures/kit/soil_a.png"))
		finish.set_shader_parameter("fibre",preload("res://assets/textures/kit/sack_b.png"))
	return finish

static func sculpt(id:String) -> ArrayMesh:
	var mesh:=load("res://assets/models/workshop/"+id+".res") as ArrayMesh
	var copy:=mesh.duplicate() as ArrayMesh
	var paint:=shared_finish()
	if id in WORN:
		paint=finish.duplicate()
		paint.set_shader_parameter("work",WORN.find(id)+1)
	copy.surface_set_material(0,paint)
	return copy

# Filter the original paint before batching, leaving the GLB and its gameplay markers intact.
static func prepare(source:Mesh,id:String) -> Mesh:
	if not PARTS.has(id) and id not in ["gem_bench","carpenters_vise"]: return source
	var result:=ArrayMesh.new()
	for i in source.get_surface_count():
		var mat:=source.surface_get_material(i)
		var key:=mat.resource_name
		if PARTS.get(id,"-")==key: continue
		var a:=source.surface_get_arrays(i)
		var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		if id=="gem_bench" and key.begins_with("bannercloth"):
			for j in points.size(): points[j].x-=.21
			a[Mesh.ARRAY_VERTEX]=points
		if id=="carpenters_vise" and key=="wood_c":
			var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
			var keep:=PackedInt32Array()
			for j in range(0,ix.size(),3):
				var p:Vector3=(points[ix[j]]+points[ix[j+1]]+points[ix[j+2]])/3.
				if p.x<-.18 and p.x>-.62 and p.y>.848 and p.z>.028: continue
				keep.append_array(ix.slice(j,j+3))
			a[Mesh.ARRAY_INDEX]=keep
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		result.surface_set_material(result.get_surface_count()-1,mat)
	return result

static func vapor(model:Node3D) -> void:
	if not steam:
		steam=QuadMesh.new()
		steam.size=Vector2(.51,.544)
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://src/art/pot_steam.gdshader")
		steam.material=mat
	var mist:=MeshInstance3D.new()
	mist.name="Steam"
	mist.position=Vector3(0,.945,.154)
	mist.mesh=steam
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist.visibility_range_end=19.
	mist.extra_cull_margin=.3
	model.add_child(mist)
