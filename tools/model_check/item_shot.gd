extends SceneTree
## Photograph dropped-item models side by side on a cave-stone floor under a warm lantern light.
##   godot --audio-driver Dummy --path . --resolution 900x600 --script res://tools/model_check/item_shot.gd -- <out.png> <model.glb> [more.glb ...]
var frames := 0
var out := ""


func _init() -> void:
	var a := Array(OS.get_cmdline_user_args()).filter(func(s): return not s.begins_with("claude="))
	out = a[0]
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.05, 0.045, 0.04)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.5, 0.45, 0.4)
	env.environment.ambient_light_energy = 0.6
	root.add_child(env)
	var floor := MeshInstance3D.new()
	floor.mesh = PlaneMesh.new()
	floor.mesh.size = Vector2(4, 4)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.3, 0.28, 0.25)
	floor.material_override = fm
	root.add_child(floor)
	var n := a.size() - 1
	for i in range(n):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		var err := doc.append_from_file(a[i + 1], st)  # straight from the file: no import wait
		assert(err == OK, "cannot read %s" % a[i + 1])
		var m: Node3D = doc.generate_scene(st)
		m.position = Vector3((i - (n - 1) / 2.0) * 0.55, 0, 0)
		root.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.8, 0.55)
	l.light_energy = 2.5
	l.omni_range = 5
	l.position = Vector3(0.6, 1.2, 0.9)
	l.shadow_enabled = true
	root.add_child(l)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 0.5 + n * 0.1, 0.6 + n * 0.3), Vector3(0, 0.08, 0))


func _process(_d: float) -> bool:
	frames += 1
	if frames == 8:
		root.get_viewport().get_texture().get_image().save_png(out)
		quit()
	return false
