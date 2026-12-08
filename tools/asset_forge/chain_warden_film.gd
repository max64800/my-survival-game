extends SceneTree
## Films the Chain Warden (F1305) for the owner's look page: standing with his chain hanging, both whip sweeps, a Hook
## Throw that catches a dwarf and drags him in, and one the dwarf dodges (he stumbles, blue glow). Then still pictures.
##   godot --audio-driver Dummy --path . --write-movie <out>/film.avi --fixed-fps 30 \
##     --script res://tools/asset_forge/chain_warden_film.gd -- claude=chain_warden_film out=<folder>
## The film is cut into clips with ffmpeg (times: see PLAN). Pictures: <out>/still_<view>.png.

var out := "user://chain_warden_film"
var holder: Node3D
var rig: ChainWardenRig
var dwarf: DwarfModel
var cam: Camera3D
var t := 0.0
var done := {}
var _bolt: Node3D
var _bolt_v := Vector3.ZERO
var _bolt_left := 0.0
var _drag_until := -1.0
var _dodge_from := Vector3.ZERO
var _dodge_t := -1.0
var _stills := -1
const FAR := Vector3(0, 0, -6.0)  ## where the dwarf stands (in front of him)
const STILLS := [["front", Vector3(0.0, 1.05, -2.6), Vector3(0, 0.75, 0)], ["side", Vector3(2.6, 1.05, -0.4), Vector3(0, 0.75, 0)],
	["back", Vector3(-0.8, 1.2, 2.5), Vector3(0, 0.75, 0)], ["face", Vector3(0.25, 1.2, -1.05), Vector3(0, 1.05, 0)]]


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(960, 720)
	var w := Node3D.new()
	root.add_child(w)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.09, 0.07, 0.06)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.5, 0.45, 0.42)
	env.environment.ambient_light_energy = 0.8
	env.environment.glow_enabled = true
	w.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 35, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	w.add_child(sun)
	var forge := OmniLight3D.new()  # (a warm forge glow from one side)
	forge.light_color = Color(1.0, 0.55, 0.25)
	forge.omni_range = 9.0
	forge.light_energy = 1.6
	forge.position = Vector3(-3.0, 2.0, -2.0)
	w.add_child(forge)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30, 30)
	floor_mi.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.22, 0.19, 0.17)
	fm.roughness = 0.95
	floor_mi.material_override = fm
	w.add_child(floor_mi)
	holder = MonsterModel.build("chain_warden", Color.WHITE, 1.0, false, "chain_warden", 1)
	w.add_child(holder)  # (faces -Z, toward the dwarf)
	dwarf = DwarfModel.new()
	w.add_child(dwarf)
	dwarf.position = FAR
	dwarf.rotation.y = PI  # (facing him)
	cam = Camera3D.new()
	cam.fov = 45
	w.add_child(cam)
	_shot_close()


func _shot_close() -> void:
	cam.look_at_from_position(Vector3(2.9, 1.7, -3.0), Vector3(0, 0.8, -0.3))


func _shot_wide() -> void:
	cam.look_at_from_position(Vector3(5.6, 2.6, -1.0), Vector3(0, 0.8, -3.0))


func _once(key: String, at: float) -> bool:
	if t >= at and not done.has(key):
		done[key] = true
		return true
	return false


func _process(delta: float) -> bool:
	if rig == null:
		rig = CreatureRig.find(holder) as ChainWardenRig
		return false
	if _stills >= 0:
		return _take_stills()
	t += delta
	rig.step(delta, 0.0, 3.0, true, false)
	if dwarf.dwarf_rig:
		dwarf.dwarf_rig.set_motion(0.0, true, false)
	# PLAN (s): 0 stands | 2 Chain Sweep | 5 Chain Backsweep | 8 Hook Throw: hooked + dragged | 12.5 Hook Throw: dodged,
	# he stumbles (blue) | 17.5 end
	if _once("sweep_r", 2.0):
		rig.attack("cw_sweep_r", 1.15)
	if _once("sweep_l", 5.0):
		rig.attack("cw_sweep_l", 1.15)
	if _once("wide", 7.6):
		_shot_wide()
	if _once("throw1", 8.0):
		rig.attack("cw_throw", 1.2)
	if _once("fly1", 9.2):
		_throw()
	if _once("back", 11.8):
		dwarf.position = FAR
	if _once("throw2", 12.5):
		rig.attack("cw_throw", 1.2)
	if _once("dodge", 13.45):
		_dodge_from = dwarf.position
		_dodge_t = 0.0
	if _once("fly2", 13.7):
		_throw()
	if _once("stumble", 15.0):
		rig.stumble(MonsterManager.STUMBLE_TIME)
	if _once("close", 15.0):
		_shot_close()
	if _dodge_t >= 0.0 and _dodge_t < 0.4:  # (a quick sideways roll)
		_dodge_t += delta
		dwarf.position = _dodge_from + Vector3(2.2, 0, 0) * clampf(_dodge_t / 0.4, 0.0, 1.0)
	_fly_bolt(delta)
	if _drag_until > t:  # (hooked: pulled in, like MonsterManager._drag_step)
		var to := (holder.global_position - dwarf.global_position) * Vector3(1, 0, 1)
		if to.length() > MonsterManager.HOOK_STOP:
			dwarf.position += to.normalized() * MonsterManager.HOOK_PULL * delta
	if t >= 17.5:
		_stills = 0
	return false


## The hook leaves his hand toward the dwarf's chest (the game's bolt: 12 m/s, only as far as his chain).
func _throw() -> void:
	_bolt = Node3D.new()
	root.add_child(_bolt)
	var from := holder.global_position + Vector3(0, 1.05, -0.55)
	_bolt.global_position = from
	_bolt_v = (FAR + Vector3.UP * 1.0 - from).normalized() * 12.0
	_bolt_left = 9.5 / 12.0
	rig.warden.chain.fly(_bolt)


func _fly_bolt(delta: float) -> void:
	if _bolt == null:
		return
	_bolt.global_position += _bolt_v * delta
	_bolt_left -= delta
	var chest := dwarf.global_position + Vector3.UP * 1.0
	if _bolt.global_position.distance_to(chest) < 0.5:  # (it caught him)
		_bolt.queue_free()
		_bolt = null
		rig.warden.chain.hooked(dwarf, MonsterManager.HOOK_DRAG)
		_drag_until = t + MonsterManager.HOOK_DRAG
	elif _bolt_left <= 0.0:
		_bolt.queue_free()
		_bolt = null


func _take_stills() -> bool:
	var i := _stills / 6
	var k := _stills % 6
	_stills += 1
	if i >= STILLS.size():
		return true
	var s: Array = STILLS[i]
	if k == 0:
		dwarf.visible = false
		cam.look_at_from_position(s[1], s[2])
	elif k == 5:
		root.get_viewport().get_texture().get_image().save_png("%s/still_%s.png" % [out, s[0]])
	return false
