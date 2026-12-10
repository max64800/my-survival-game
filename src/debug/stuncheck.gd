extends Node
## Robot (F1133, dwarf stun): fills your stun meter to 85% (the warning: throbbing circle, hazy edges, ringing),
## photographs it, then stuns you and photographs the fall, lying, get-up. Prints the hip height each tick so a
## pop in the fall shows as a jump in the numbers.
## Run: godot --audio-driver Dummy --path . -- stuncheck claude=stun seed=42 shots=<folder>

var _main: Node
var _shots := ""


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shots="):
			_shots = a.trim_prefix("shots=")
	_run.call_deferred()


func _photo(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var path := ""
	if _shots != "":
		path = _main.take_screenshot(_shots.path_join("stun_%s.png" % tag))
	print("STUNCHECK PHOTO %s %s" % [tag, path])


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 180.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	var dwarf: Dwarf = _main.dwarf
	await get_tree().create_timer(5.0).timeout
	var cam := dwarf.get_viewport().get_camera_3d()
	print("STUNCHECK cam=%s" % [cam != null])
	if "arrows" in OS.get_cmdline_user_args():  # (-- arrows: the off-screen hit arrows instead, F765)
		await _arrows(dwarf, cam)
		get_tree().quit()
		return
	dwarf.fight.take_stun(DwarfFight.STUN_MAX * 0.85)
	await get_tree().create_timer(0.9).timeout
	await _photo("0_warning")
	var pelvis := dwarf.model.dwarf_rig.skeleton.find_bone("pelvis")
	dwarf.fight.take_stun(DwarfFight.STUN_MAX)
	var t := 0.0
	var marks := [0.12, 0.45, 1.1, 1.8]
	while dwarf.fight.is_stunned() and t < 4.0:
		await get_tree().physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		var hip := dwarf.model.dwarf_rig.skeleton.global_transform * dwarf.model.dwarf_rig.skeleton.get_bone_global_pose(pelvis).origin
		print("STUNCHECK t=%.2f phase=%s hip_y=%.3f left=%.2f" % [t, dwarf.fight.stun_phase, hip.y - dwarf.global_position.y, dwarf.fight.stun_left])
		if marks.size() > 0 and t >= marks[0]:
			var cam3 := dwarf.get_viewport().get_camera_3d()
			print("STUNCHECK LOOK visible=%s feet=%s hip=%s cam=%s" % [dwarf.model.visible, dwarf.global_position, hip, cam3.global_position])
			var sk := dwarf.model.dwarf_rig.skeleton
			var space := dwarf.get_world_3d().direct_space_state
			var worst := ""
			for b in sk.get_bone_count():
				var bp := sk.global_transform * sk.get_bone_global_pose(b).origin
				var q := PhysicsRayQueryParameters3D.create(bp + Vector3.UP * 2.0, bp + Vector3.DOWN * 3.0)
				q.exclude = [dwarf.get_rid()]
				var h := space.intersect_ray(q)
				if not h.is_empty() and sk.get_bone_name(b) in ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head", "head"]:
					worst += " %s:%.2f" % [sk.get_bone_name(b), bp.y - h.position.y]
			print("  BONES ABOVE GROUND %s" % worst)
			await _photo("%d_%s" % [5 - marks.size(), dwarf.fight.stun_phase])
			marks.pop_front()
	print("STUNCHECK done t=%.2f" % t)
	get_tree().quit()


## F765: a Tunnel Rat behind the camera and a Foreman off to the right wind up; photograph the edge arrows (gold, red).
func _arrows(dwarf: Dwarf, cam: Camera3D) -> void:
	var mgr: MonsterManager = _main.authority.monsters
	var back := cam.global_transform.basis.z * Vector3(1, 0, 1)
	var right := cam.global_transform.basis.x * Vector3(1, 0, 1)
	var made := []
	for r in [["tunnel_rat", back.normalized() * 5.0], ["foreman", right.normalized() * 7.0 + back.normalized() * 2.0]]:
		var uid: int = mgr._next_uid
		mgr._ev_spawn.rpc(uid, r[0], dwarf.global_position + r[1] + Vector3.UP * 0.3, false, 777, "")
		made.append(mgr.get_monster(uid))
	await get_tree().create_timer(1.0).timeout
	for m: Monster in made:
		if m:
			m.set_physics_process(false)
			m.show_tell(3.0, "")
	made[1].tell_red = true  # (a shield-only blow, to show the red one)
	_main.hud.set_loading(false)  # (the cave cover can still be up on a slow start)
	await get_tree().create_timer(0.3).timeout
	for m: Monster in made:
		if m:
			print("STUNCHECK %s behind=%s at=%s flash=%.2f" % [m.kind, cam.is_position_behind(m.global_position), cam.unproject_position(m.global_position), m._flash])
	await _photo("arrows")
