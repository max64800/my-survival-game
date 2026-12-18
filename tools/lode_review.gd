extends SceneTree
var camera:=Camera3D.new()
var key:=OmniLight3D.new()
var wall:=MeshInstance3D.new()
var mat:=ShaderMaterial.new()
var folder:=OS.get_environment("LODE_OUT")

func _initialize() -> void:
	run.call_deferred()

# Match the terrain mesher's packed indices and smooth ore-to-stone weights.
func patch(kind:int) -> Mesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(1,SurfaceTool.CUSTOM_RG_FLOAT)
	var data:=PackedByteArray([kind,1,1,1,0,0,0,1])
	var noise:=FastNoiseLite.new()
	noise.seed=42
	noise.frequency=1.35
	noise.fractal_octaves=4
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX
	for j in 65:
		for i in 101:
			var x:=(i-50)*.062
			var y:=(j-32)*.062
			var h:=noise.get_noise_2d(x,y)
			var weight:=clampf((1.-Vector2(x*.59,y*.89).length()+h*.29)*3.7,0.,1.)
			data[4]=int(254.*weight)
			data[5]=254-data[4]
			st.set_custom(1,Color(data.decode_float(0),data.decode_float(4),0,0))
			st.add_vertex(Vector3(x,y,.23*h+.09*cos(3.*x-1.7*y)+.07*weight))
			if i>0 and j>0:
				var k:=i+101*j
				for ix in [k-102,k-1,k,k-102,k,k-101]:st.add_index(ix)
	st.generate_normals()
	return st.commit()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	root.add_child(wall)
	root.add_child(camera)
	root.add_child(key)
	wall.position=Vector3(6,-40,52)
	mat.shader=preload("res://src/world/terrain.gdshader")
	mat.set_shader_parameter("albedo_tex",preload("res://assets/textures/terrain/terrain_albedo.png"))
	mat.set_shader_parameter("normal_tex",preload("res://assets/textures/terrain/terrain_normal.png"))
	mat.set_shader_parameter("ore_relief",preload("res://assets/textures/terrain/ore_relief.res"))
	wall.material_override=mat
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("101823")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a0bde0")
	env.ambient_light_energy=.36
	env.ssao_enabled=true
	camera.environment=env
	camera.position=wall.position+Vector3(.31,.07,3.1)
	camera.look_at(wall.position)
	camera.fov=45.
	key.omni_range=5.3
	key.position=wall.position+Vector3(-.97,.68,1.56)
	key.light_energy=4.4
	key.shadow_enabled=true
	if "--bench" in OS.get_cmdline_user_args():
		await bench()
		quit()
		return
	for kind in [3,9]:
		wall.mesh=patch(kind)
		for light in ["warm","cold"]:
			key.light_color=Color("ffbd81" if light=="warm" else "b8dcff")
			var variations:=OS.get_environment("LODE_VARIATIONS")=="1"
			for mode in 3:
				var shift:=Vector3(6,-40,52)+Vector3(7.31,3.27,-5.2)*(mode if variations else 0)-wall.position
				wall.position+=shift
				camera.position+=shift
				key.position+=shift
				mat.set_shader_parameter("ore_style",1 if variations else mode)
				await process_frame
				await RenderingServer.frame_post_draw
				var name:String=("copper" if kind==3 else "silver")+"_"+light+"_"+str(mode)
				var err:=root.get_texture().get_image().save_png(folder.path_join(name+".png"))
				if err: push_error(name)
	print("LODE_REVIEW_OK")
	quit()

func bench() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	var rid:=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	for kind in [3,9]:
		wall.mesh=patch(kind)
		for mode in [0,1,1,0]:
			mat.set_shader_parameter("ore_style",mode)
			for i in 40: await RenderingServer.frame_post_draw
			var start:=Time.get_ticks_usec()
			var samples:Array[float]=[]
			for i in 120:
				await RenderingServer.frame_post_draw
				samples.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
			var ms:=(Time.get_ticks_usec()-start)/120000.
			samples.sort()
			print("BENCH ore %d style %d | %.2f ms %.1f FPS | GPU median %.3f ms | %d draws %d primitives" % [
				kind,mode,ms,1000./ms,samples[60],RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
