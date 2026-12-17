extends Node
## Capture the 14 repeatable seed 42 angles in an isolated session.
## Run with -- nowarm embercheck ruin=1 claude=ember42 seed=42 layout=31 shots=<folder>
var _main: Node
var _shots := "user://cavecheck"


func _ready() -> void:
	_main = get_parent()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shots="):
			_shots = arg.trim_prefix("shots=")
	DirAccess.make_dir_recursive_absolute(_shots)
	_run.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


var site: Node
var errors := 0
var shot_count := 0
var metrics := PackedStringArray(["view,mode,average_frame_ms,p95_frame_ms,draw_calls,primitives"])

func _shot(label: String) -> void:
	shot_count += 1
	var paused := get_tree().paused
	get_tree().paused = true
	for active in [false,true]:
		site._apply(active)
		var suffix := "after" if active else "before"
		if DisplayServer.get_name()=="headless": continue
		for i in 15: await RenderingServer.frame_post_draw
		var timings := PackedFloat64Array()
		var last := Time.get_ticks_usec()
		var total := 0.0
		for i in 32:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			var elapsed := float(now-last)*.001
			timings.append(elapsed)
			total += elapsed
			last = now
		timings.sort()
		metrics.append("%s,%s,%.3f,%.3f,%d,%d"%[label,suffix,total/32.,timings[30],RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		var path := _shots.path_join(label+"-"+suffix+".png")
		var image := get_viewport().get_texture().get_image()
		if not image or image.save_png(path)!=OK: errors+=1
	get_tree().paused = paused
	print("EMBER VIEW ",label)

func _run() -> void:
	var waited := 0.0
	while (not _main.is_ready_to_play() or RuinTower.last_origin == Vector3.INF) and waited < 900.0:
		await _wait(0.25)
		waited += 0.25
	if not _main.is_ready_to_play() or RuinTower.last_origin==Vector3.INF:
		push_error("Timed out loading seed 42")
		get_tree().quit(1)
		return
	site = _main.world.get_node_or_null("Ember42")
	if not site:
		push_error("Missing Ember42")
		get_tree().quit(1)
		return
	print("EMBER start ",site.sites.size())
	Controls.set_captured(true)
	_main.hud.set_paused(false)
	
	var dwarf: Dwarf = _main.dwarf
	var maker: CaveMaker = _main.world.maker
	var fc: Vector3 = maker.rooms[0].center
	var sp: Vector3 = maker.cavern_spawn
	var o: Vector3 = RuinTower.last_origin
	print("EMBER ", maker.rooms[0], " spawn ", sp, " tower ", o, " hall ",maker.start.room_c)
	_main.hud.visible = false

	await _wait(1.0)
	await _shot("gameplay")
	await _walk(dwarf)
	var cam := Camera3D.new()
	cam.fov = 62
	_main.add_child(cam)
	cam.make_current()
	var near_tree := Vector3.ZERO
	var best := INF
	for t in _main._pillars.trunks():
		if t.p.distance_to(fc) < best:
			best = t.p.distance_to(fc)
			near_tree = t.p
	print("TREE ", near_tree)
	var across := (near_tree - fc)
	across.y = 0
	across = across.normalized()
	var frames := [
		["tower", sp+Vector3(3,3.4,9),o+Vector3(-1,3.4,0)],
		["entry", sp+Vector3(-6,3,5),near_tree-Vector3.UP*2],
		["inside",sp+Vector3(-11,3.7,6),o+Vector3(3,3,2)],
		["roots",_floor(near_tree-across*9)+Vector3.UP*2.4,near_tree-Vector3.UP*2],
		["path",sp+Vector3(4,2.8,1),sp+Vector3(17,3,9)]]
	for f in frames:
		var eye: Vector3=f[1]
		var target: Vector3=f[2]
		var forward := (target-eye).normalized()
		var foot := _floor(eye + forward*5.2 + forward.cross(Vector3.UP)*-1.8)
		dwarf.global_position=foot+Vector3.UP*0.4
		dwarf.velocity=Vector3.ZERO
		dwarf._yaw=atan2(-forward.x,-forward.z)
		dwarf._pitch=-0.1
		dwarf.model.rotation.y=dwarf._yaw
		cam.global_position=eye
		cam.look_at(target)
		cam.make_current()
		await _wait(3.2)
		print("VIEW ",f[0]," eye ",eye," dwarf ",dwarf.global_position," fps ",Engine.get_frames_per_second())
		await _shot(f[0])
	# Additional close views with the same actual game actors on the same ground.
	var home := _floor(sp + Vector3(0,0,5))
	dwarf.global_position = home + Vector3.UP*0.4
	dwarf.velocity = Vector3.ZERO
	dwarf._yaw = 0
	dwarf.model.rotation.y=0
	await _wait(1.5)
	home = dwarf.global_position
	for v in [["cape",Vector3(0.9,1.2,2.2)],["dwarf",Vector3(-0.7,1.25,-2.2)]]:
		cam.global_position=home+v[1]
		cam.look_at(home+Vector3.UP*0.85)
		await _wait(1.2)
		await _shot(v[0])
	var mm: MonsterManager=GameAuthority.instance.monsters
	mm.set_physics_process(false)
	for a in ["leather","bronze"]:
		dwarf.model.set_wear(["armor_head_"+a,"armor_chest_"+a,"armor_legs_"+a,"armor_feet_"+a])
		cam.global_position=home+Vector3(-1.0,1.1,-1.8)
		cam.look_at(home+Vector3.UP*0.84)
		for i in 6:
			dwarf.model.set_wear(["armor_head_"+a,"armor_chest_"+a,"armor_legs_"+a,"armor_feet_"+a])
			await get_tree().process_frame
		await _shot(a)
	dwarf.model.set_wear([])
	for k in ["rock_beetle","rock_snail","cave_bat"]:
		var pt := _floor(home+Vector3(0,0,-3))
		var id := mm._next_uid
		mm._next_uid+=1
		mm._ev_spawn(id,k,pt,false,0)
		var actor: Monster=mm.monsters[id]
		mm.monsters.erase(id)
		actor.set_physics_process(false)
		actor.state = Monster.State.IDLE
		actor.model.rotation.y=3.25
		actor.global_position=pt-Vector3.UP*0.17
		if k=="cave_bat": actor.global_position+=Vector3.UP*1.1
		cam.global_position=actor.global_position+Vector3(1.6,1.14,2.15)
		cam.look_at(actor.global_position+Vector3.UP*0.48)
		await _wait(1.5)
		print("STAGED ",k," model at ",actor.global_position)
		await _shot(k)
		var entry: Array = site.dancers.get(actor.get_instance_id(),[])
		if entry.is_empty() or not entry[2] or entry[1].is_empty(): errors+=1
		print("REBUILT ",k," ",0 if entry.is_empty() else entry[1].size())
		actor.queue_free()
	cam.global_position=o+Vector3(2.5,2.3,6.7)
	cam.look_at(o+Vector3(0,2.4,3))
	await _wait(1.5)
	await _shot("masonry")
	await _verify_mounts()
	var faces := 0
	for child in site.get_children():
		if String(child.name).begins_with("warden"): faces+=1
	print("CARVED PILLARS ",faces)
	if faces != 2: errors += 1
	print("EMBER CHECK pendants ",site.pendants.size()," trunks ",site.bark.size()," door ",site.hearth.visible," sites waiting ",site.sites.size())
	if site.pendants.is_empty() or site.bark.is_empty() or not site.hearth.visible or shot_count!=14: errors+=1
	if DisplayServer.get_name()!="headless":
		var f:=FileAccess.open(_shots.path_join("frames.csv"),FileAccess.WRITE)
		if f: f.store_string("\n".join(metrics))
		else: errors+=1
	print("EMBER END views ",shot_count," errors ",errors)
	get_tree().quit(1 if errors else 0)

func _floor(p: Vector3) -> Vector3:
	var predicted: Vector3 = _main.world.maker.find_floor(p.x,p.z,p.y+3.0)
	var solid := GroundSnap.floor_at(_main.world.get_world_3d().direct_space_state,predicted,1.9,2.5)
	return (solid if solid!=Vector3.INF else predicted)+Vector3.UP*.2


# Both walks use the real movement controller and collision with the assembled voxel cave.
func _walk(dwarf: Dwarf) -> void:
	var origin := dwarf.global_position
	var old_yaw := dwarf._yaw
	var ends := []
	for on in [false,true]:
		site._apply(on)
		dwarf.global_position = origin
		dwarf._yaw = 0.
		dwarf.velocity = Vector3.ZERO
		for i in 15: await get_tree().physics_frame
		var start := dwarf.global_position
		var last := Time.get_ticks_usec()
		var timings := PackedFloat64Array()
		var total := 0.
		var end := Engine.get_physics_frames()+Engine.physics_ticks_per_second
		Input.action_press("move_forward")
		while Engine.get_physics_frames()<end:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			var elapsed := float(now-last)*.001
			total += elapsed
			timings.append(elapsed)
			last = now
		Input.action_release("move_forward")
		var pos := dwarf.global_position
		ends.append(pos)
		print("WALK ",on," from ",start," to ",pos," grounded ",dwarf.is_on_floor())
		if start.z-pos.z<1. or absf(pos.y-start.y)>1.7: errors+=1
		if DisplayServer.get_name()!="headless" and timings.size()>0:
			timings.sort()
			metrics.append("walk,%s,%.3f,%.3f,%d,%d"%["after" if on else "before",total/timings.size(),timings[ceili(timings.size()*.95)-1],RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("WALK difference ",ends[0].distance_to(ends[1]))
	dwarf.global_position=origin
	dwarf.velocity=Vector3.ZERO
	dwarf._yaw=old_yaw

func _verify_mounts() -> void:
	await get_tree().physics_frame
	var counts := [0,0]
	var space := _main.world.get_world_3d().direct_space_state as PhysicsDirectSpaceState3D
	for batch in site.get_children():
		if batch is MultiMeshInstance3D and batch.has_meta("settled"):
			var bed: Array = batch.get_meta("settled")
			for x: Transform3D in bed:
				if x.basis.get_scale().x<.001: continue
				var fl := GroundSnap.floor_at(space,x.origin)
				if fl!=Vector3.INF and absf(x.origin.y-fl.y)<.11:
					counts[site.FOLIAGE.find(batch.multimesh.mesh)]+=1
	var arms := [0,0,0]
	for id in site.bark:
		for node in site.bark[id].get_children():
			if node.mesh == site.Detail.mesh("bough"+str(id)): arms[id]+=1
	print("BOUGHS ",arms)
	if 0 in arms: errors+=1
	var attached := 0
	for m in site.pendants:
		var pt: Vector3 = m.global_position
		var q := PhysicsRayQueryParameters3D.create(pt-Vector3.UP*1.6,pt+Vector3.UP*.25,World.TERRAIN_LAYER)
		var hit := space.intersect_ray(q)
		if not hit.is_empty() and hit.collider is VoxelTerrain: attached+=1
	print("CONTACT plants ",counts," ceiling ",attached," of ",site.pendants.size())
	if 0 in counts or attached!=site.pendants.size(): errors+=1
