extends SceneTree
## F1133: records the game dwarf's stun (the fall, lying there, the get-up, and the old stun to compare) into one .glb
## for the "Dwarf Stun" 3D page. Like dwarf_moves_export.gd: the real shaped bones, frame by frame, plus how high off
## the floor the whole dwarf is (the lie lift), so the page shows exactly the game.
##   godot --headless --audio-driver Dummy --path . --script res://tools/asset_forge/dwarf_stun_export.gd -- <out.glb>

const FPS := 30.0


func _init() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var holder := Node3D.new()
	root.add_child(holder)
	var rig := DwarfRig.new()
	rig.use_body = true
	holder.add_child(rig)
	rig.build(Color(0.6, 0.45, 0.3))
	var sk := rig.skeleton
	var base := _look_base(rig)
	var lib := AnimationLibrary.new()
	var fall := DwarfFight.STUN_FALL
	var rise := DwarfFight.STUN_RISE
	var idle_len := 3.6
	lib.add_animation("Standing", await _record(rig, base, idle_len, true, Callable(), false, true))
	# the new stun, the way DwarfModel.react plays "stun_fall" / "get_up"
	lib.add_animation("Fall", await _record(rig, base, fall + 0.1, true, func():
		rig.play_full("knock", fall, DwarfModel.KNOCK_FADE_IN, DwarfModel.STUN_HOLD_MAX), true))
	lib.add_animation("Lie", await _record(rig, base, 1.0, false, Callable(), true, true))
	lib.add_animation("GetUp", await _record(rig, base, rise + 0.15, false, func():
		rig.play_full("wake", rise, 0.2), true))
	# the old stun (before Dec 2): a 0.08 s pop into the fall, no hold, no lift
	lib.add_animation("OldFall", await _record(rig, base, 0.9, true, func():
		rig.play_full("knock", 0.9, 0.08), false))
	lib.add_animation("OldGetUp", await _record(rig, base, 1.2, false, func():
		rig.play_full("wake", 1.1, 0.2), false))
	var scene := Node3D.new()
	scene.name = "dwarf"
	var turn := Node3D.new()
	turn.name = "turn"
	turn.transform = base
	scene.add_child(turn)
	var sk2 := Skeleton3D.new()
	sk2.name = "Skeleton3D"
	turn.add_child(sk2)
	for i in sk.get_bone_count():
		sk2.add_bone(sk.get_bone_name(i))
	for i in sk.get_bone_count():
		sk2.set_bone_parent(i, sk.get_bone_parent(i))
		sk2.set_bone_rest(i, sk.get_bone_rest(i))
	sk2.reset_bone_poses()
	for mi: MeshInstance3D in sk.find_children("body_*", "MeshInstance3D", true, false):
		var m2 := MeshInstance3D.new()
		m2.name = mi.name
		m2.mesh = mi.mesh
		m2.skin = mi.skin
		sk2.add_child(m2)
		m2.skeleton = NodePath("..")
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	scene.add_child(player)
	player.add_animation_library("", lib)
	_own(scene, scene)
	root.add_child(scene)
	await process_frame
	var doc := GLTFDocument.new()
	doc.image_format = "JPEG"
	doc.lossy_quality = 0.8
	var st := GLTFState.new()
	var err := doc.append_from_scene(scene, st)
	err = err if err != OK else doc.write_to_filesystem(st, out)
	print("EXPORT ", out, " err=", err)
	quit()


## Records `seconds`. settle: stand still first. start: called once at the beginning (plays the move).
## lift: kept off the floor like DwarfModel._process does while he's down (BodyFloor), else no lift (the old stun).
var _y := 0.0


func _record(rig: DwarfRig, base: Transform3D, seconds: float, settle: bool, start: Callable,
		lift: bool, loop := false) -> Animation:
	var sk := rig.skeleton
	if settle:
		for f in 45:
			rig.set_motion(0.0, true, false)
			await process_frame
	if start.is_valid():
		start.call()
	var anim := Animation.new()
	anim.length = seconds
	anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var tracks := {}
	for i in sk.get_bone_count():
		var path := NodePath("turn/Skeleton3D:" + sk.get_bone_name(i))
		var tp := anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(tp, path)
		var tr := anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(tr, path)
		var ts := anim.add_track(Animation.TYPE_SCALE_3D)
		anim.track_set_path(ts, path)
		tracks[i] = [tp, tr, ts]
	var lift_track := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(lift_track, NodePath("turn"))
	var t := 0.0
	var next_key := 0.0
	var t0 := Time.get_ticks_usec()
	var last := 0.0
	if not lift:
		_y = 0.0
	while t <= seconds:
		rig.set_motion(0.0, true, false)
		await sk.skeleton_updated
		t = (Time.get_ticks_usec() - t0) / 1000000.0
		if t > seconds:
			break
		if t < next_key:
			continue
		next_key = t + 1.0 / FPS
		if lift:
			var need := maxf(0.0, DwarfModel.FLOOR_GAP - BodyFloor.lowest(rig))
			_y = move_toward(_y, need, (t - last) * (DwarfModel.LIFT_UP if need > _y else DwarfModel.LIFT_DOWN))
		last = t
		anim.position_track_insert_key(lift_track, t, base.origin + Vector3(0, _y, 0))
		for i in sk.get_bone_count():
			var tt: Array = tracks[i]
			anim.position_track_insert_key(tt[0], t, sk.get_bone_pose_position(i))
			anim.rotation_track_insert_key(tt[1], t, sk.get_bone_pose_rotation(i))
			anim.scale_track_insert_key(tt[2], t, sk.get_bone_pose_scale(i))
	return anim


func _look_base(rig: DwarfRig) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * _skel_in_look(rig)


func _skel_in_look(rig: DwarfRig) -> Transform3D:
	var t := Transform3D()
	var n: Node3D = rig.skeleton
	while n != null and n != rig:
		t = n.transform * t
		n = n.get_parent_node_3d()
	return rig.transform * t


func _own(n: Node, owner_node: Node) -> void:
	for c in n.get_children():
		c.owner = owner_node
		_own(c, owner_node)
