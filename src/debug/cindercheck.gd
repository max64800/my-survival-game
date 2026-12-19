extends Node
## Robot (F988, Dec 4): Cinderhold Foundry's three star traps in the real game. In Dungeon 12's test world the dwarf
## stands by each trap (a work light over him) and it is set off: the swinging crucibles on the First Bridge, a cracked
## mould lid splitting on the Casting Floor, the dropping chain bridge (before, falling, hanging, back up). A picture
## at each step, then it quits. Then the two small traps (Dec 4): the Gantry Pit's push walls and the Ash Stair's
## folding iron steps (`smallonly`: only these two).
## Run: godot --audio-driver Dummy --path . -- cindercheck dungeon12 claude=cinderhold_traps cindershots=<folder>
## `kingonly`: only the Iron King on his throne and his wake (step 3).
## `lookonly`: the step 5 look (King niches, lit furnaces, banners, the chasm's molten channel).
## `captainsonly`: the two King's Captains (step 4): the Crucible Captain's Shield Charge, the Watch Captain's Leap Slam.
## (not shots=: that makes the dungeon test start take its own pictures and turn the dwarf meanwhile)

var _main: Node
var _shots := "user://cindercheck"
var _light: OmniLight3D
var _hold := Vector3.INF  ## the dwarf stands here (pinned: he doesn't walk or fall during the pictures)


var _timed: Array[Monster] = []
var _brain_us := 0
var _looks_us := 0
var _timed_frames := 0
var _timed_phys := 0


var _rigs: Array = []
var _rig_us := [0, 0, 0, 0, 0]
var _rig_frames := 0


func _process(delta: float) -> void:
	if not _rigs.is_empty():
		_rig_frames += 1
		for r in _rigs:
			if not is_instance_valid(r):
				continue
			var t0 := Time.get_ticks_usec()
			for h in [r.right_hand, r.left_hand]:
				var p := (h as Node3D).get_parent() as Node3D
				h.scale = Vector3.ONE / p.global_transform.basis.get_scale()
			var t1 := Time.get_ticks_usec()
			r._update_grip(delta)
			var t2 := Time.get_ticks_usec()
			r._lift_roll(delta)
			r._hold_amount = move_toward(r._hold_amount, 1.0 if r._hold != "" else 0.0, delta * 8.0)
			r.tree.set("parameters/hold/blend_amount", r._hold_amount)
			var t3 := Time.get_ticks_usec()
			r._watch_feet()
			var t4 := Time.get_ticks_usec()
			_rig_us[0] += t1 - t0
			_rig_us[1] += t2 - t1
			_rig_us[2] += t3 - t2
			_rig_us[3] += t4 - t3
	if _timed.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	for g in _timed:
		if is_instance_valid(g):
			g._process(delta)
	_looks_us += Time.get_ticks_usec() - t0
	_timed_frames += 1


func _physics_process(_delta: float) -> void:
	if not _timed.is_empty():
		var t0 := Time.get_ticks_usec()
		_main.authority.monsters._physics_process(_delta)  # (every creature's brain: only these guards are near)
		_brain_us += Time.get_ticks_usec() - t0
		_timed_phys += 1
	if _hold != Vector3.INF and _main and _main.dwarf:
		_main.dwarf.global_position = _hold
		_main.dwarf.velocity = Vector3.ZERO


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("cindershots="):
			_shots = a.trim_prefix("cindershots=")
	DirAccess.make_dir_recursive_absolute(_shots)
	_main.add_child.call_deferred(load("res://src/debug/dungeon_test_start.gd").new())
	_run.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name: String) -> void:
	_clear_creatures()  # (the rooms' creatures wake as the dwarf arrives: none in the pictures)
	await RenderingServer.frame_post_draw
	print("CINDERCHECK shot ", _main.take_screenshot(_shots.path_join("cinder_%s.png" % name)))


## The first thing whose model ends in `model`, nearest to `near` (the dungeon's own metres).
func _thing(db: DungeonBuild, d: Dictionary, model: String, near: Vector3) -> int:
	var best := -1
	var best_d := INF
	var at := DungeonMap.to_world(d, near)
	for id in db.things:
		var th: Dictionary = db.things[id]
		if String(th.get("model", th.prop.get("model", ""))).ends_with(model):
			var dd := (th.centre as Vector3).distance_to(at)
			if dd < best_d:
				best_d = dd
				best = id
	return best


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 240.0:
		await _wait(0.25)
		waited += 0.25
	var maker: CaveMaker = _main.world.maker
	var db := DungeonBuild.instance
	if maker.dungeons.is_empty() or db == null:
		print("CINDERCHECK no dungeon")
		get_tree().quit()
		return
	var d: Dictionary = maker.dungeons[0]
	print("CINDERCHECK ", d.id)
	Controls.set_captured(true)
	_main.hud.set_paused(false)
	_light = OmniLight3D.new()
	_light.omni_range = 26.0
	_light.light_energy = 2.0
	_main.add_child(_light)
	if "lidonly" in OS.get_cmdline_user_args():
		for y in [8.5, 9.0, 9.5, 9.9, 10.1, 10.5]:
			var w := DungeonMap.to_world(d, Vector3(55.0, y, 29.0))
			print("CINDERCHECK y %.1f: rock carve %.2f, dungeon %.2f, space '%s'" % [y, maker.sdf_at(w), DungeonMap.sdf(d, w), DungeonMap.space_at(d, w)])
		await _lid(db, d)
		get_tree().quit()
		return
	if "smallonly" in OS.get_cmdline_user_args():
		await _small_traps(db, d)
		get_tree().quit()
		return
	if "kingonly" in OS.get_cmdline_user_args():
		await _king(d)
		get_tree().quit()
		return
	if "roomsonly" in OS.get_cmdline_user_args():  # F1292/F1295/F1296 (my-survival-game-0b): the grand front, the gate hall, the shaped rooms
		await _stand(d, Vector3(60.0, 0.3, 124.0), Vector3(60.0, 3.5, 116.0))
		await _shot("r1_front")
		await _stand(d, Vector3(60.0, 0.55, 94.5), Vector3(60.0, 3.0, 104.0))
		await _shot("r2_gate_hall")
		await _stand(d, Vector3(40.0, 10.55, 37.0), Vector3(40.0, 11.5, 26.0))
		await _shot("r3_crucible_hall")
		await _stand(d, Vector3(83.0, 20.55, 74.0), Vector3(83.0, 21.5, 88.0))
		await _shot("r4_throne")
		get_tree().quit()
		return
	if "lookonly" in OS.get_cmdline_user_args():  # F988 step 5: the still-burning royal look
		for v in [["l1_dock_niche", Vector3(60.0, 0.55, 84.0), Vector3(60.0, 2.5, 76.0)],
				["l2_smelters", Vector3(90.0, 0.55, 76.0), Vector3(91.0, 1.5, 84.0)],
				["l3_chasm_channel", Vector3(80.0, 10.55, 41.0), Vector3(66.0, 2.0, 46.0)],
				["l4_casting_floor", Vector3(60.0, 10.55, 31.0), Vector3(60.0, 12.0, 22.0)],
				["l5_tapping_hall", Vector3(84.0, 20.55, 56.0), Vector3(84.0, 23.0, 68.0)]]:
			await _stand(d, v[1], v[2])
			await _shot(v[0])
		get_tree().quit()
		return
	if "fpsonly" in OS.get_cmdline_user_args():  # F1289 (my-survival-game-ea): where the frames go in a guard fight
		await _fps(d)
		get_tree().quit()
		return
	if "captainsonly" in OS.get_cmdline_user_args():
		await _captain(d, "kings_captain_1", "Shield Charge", Vector3(40.0, 10.3, 36.5), Vector3(40.0, 11.0, 30.0), [0.3, 0.8, 1.15, 1.6, 2.4], "7_charge", true)
		await _captain(d, "kings_captain_2", "Leap Slam", Vector3(74.0, 20.3, 26.5), Vector3(74.0, 21.0, 20.0), [0.4, 0.95, 1.2, 1.45, 1.7, 2.6], "8_leap")
		get_tree().quit()
		return
	# 1. The swinging crucibles on the First Bridge (x 80, from z 40 to 52, crucible level), seen from the Chasm Ledge.
	await _stand(d, Vector3(80.0, 10.3, 53.0), Vector3(80.0, 12.0, 44.0))
	await _shot("1_crucibles_a")
	await _wait(1.2)
	await _shot("1_crucibles_b")
	await _lid(db, d)
	# 3. The dropping chain bridge (its hinge at z 48, its deck reaching to z 44, crown level), seen from the Upper Gantry.
	var deck := _thing(db, d, "trap_chain_drop.glb", Vector3(86.0, 20.0, 47.0))
	await _stand(d, Vector3(86.0, 20.3, 37.5), Vector3(86.0, 19.0, 47.0))
	await _shot("3_deck_up")
	if deck >= 0:
		db.mine._ev_drop_deck.rpc(deck)
		await _wait(0.3)
		await _shot("3_deck_creak")
		await _wait(0.6)
		await _shot("3_deck_falling")
		await _wait(1.5)
		await _shot("3_deck_hanging")
		await _wait(2.6)
		await _shot("3_deck_rising")
		await _wait(2.5)
		await _shot("3_deck_back_up")
	await _small_traps(db, d)
	get_tree().quit()


## The two small traps: 4. the Gantry Pit (3 m down in the Upper Gantry) and a push wall firing at it; 5. the Ash
## Stair's iron half folding flat and back up.
func _small_traps(db: DungeonBuild, d: Dictionary) -> void:
	await _stand(d, Vector3(97.0, 20.3, 31.0), Vector3(91.0, 17.5, 36.0))
	await _shot("4_pit")
	var push := _thing(db, d, "trap_push_wall_brick.glb", Vector3(95.0, 20.0, 30.0))
	await _stand(d, Vector3(84.5, 20.3, 38.5), Vector3(95.0, 20.5, 31.0))
	await _shot("4_push_ready")
	if push >= 0:
		db.mine._ev_push.rpc(push)
		await _wait(0.9)
		await _shot("4_push_out")
	await _stand(d, Vector3(94.5, 17.3, 36.5), Vector3(88.3, 18.8, 35.0))
	await _shot("4_pit_ladder")
	var fold := _thing(db, d, "trap_ash_fold.glb", Vector3(97.0, 5.0, 63.0))
	await _stand(d, Vector3(95.0, 0.3, 69.5), Vector3(97.0, 4.0, 63.0))
	await _shot("5_ash_steps")
	if fold >= 0:
		db.mine._ev_ash_fold.rpc(fold)
		await _wait(0.2)
		await _shot("5_ash_crunch")
		await _wait(0.6)
		await _shot("5_ash_folded")
		await _stand(d, Vector3(95.0, 10.3, 56.5), Vector3(97.0, 5.0, 63.0))
		await _shot("5_ash_folded_from_top")
		await _wait(4.0)
		await _shot("5_ash_back_up")


func _stand(d: Dictionary, at: Vector3, look_at: Vector3) -> void:
	var to := DungeonMap.to_world(d, at)
	var dwarf: Dwarf = _main.dwarf
	dwarf.set_physics_process(false)
	_hold = to
	dwarf.global_position = to
	_light.global_position = to + Vector3.UP * 3.0
	for i in 600:
		if _main.world.terrain.is_area_meshed(AABB(to - Vector3.ONE * 8, Vector3.ONE * 16)):
			break
		await get_tree().process_frame
	var dir := DungeonMap.to_world(d, look_at) - (to + Vector3.UP * 1.5)
	dwarf._yaw = atan2(-dir.x, -dir.z)
	dwarf._pitch = clampf(atan2(dir.y, Vector2(dir.x, dir.z).length()), -1.2, 1.0)
	dwarf.model.rotation.y = dwarf._yaw
	_clear_creatures()
	print("CINDERCHECK standing in '%s'" % DungeonMap.space_at(d, to + Vector3.UP))
	await _wait(1.5)


## Step 3 (Dec 4): the Iron King on his throne in the Throne Hall (13 m away: he sits still), then the dwarf steps
## within 12 m: he rises, the braziers flare green, he walks down the steps. (Run with `kingonly`.)
func _king(d: Dictionary) -> void:
	_keep_king = true
	await _stand(d, Vector3(83.0, 20.3, 73.0), Vector3(83.0, 21.8, 87.0))
	await _shot("6_king_seated")
	_hold = DungeonMap.to_world(d, Vector3(83.0, 20.3, 77.0))
	_light.global_position = _hold + Vector3.UP * 3.0
	await _wait(1.0)
	await _shot("6_king_rising")
	await _wait(IronKingRig.STAND + 0.6)
	await _shot("6_king_down_the_steps")
	await _wait(IronKingRig.DOWN)
	await _shot("6_king_fights")
	for i in 6:  # (F1297: how high his boots stand over the floor under him, measured)
		await _king_feet(i)
		await _wait(0.5)


## F1297: the Iron King's lowest boot point (his skinned meshes, measured) vs the floor right under him.
func _king_feet(sample_index: int) -> void:
	var mgr: MonsterManager = _main.authority.monsters
	for m in mgr.monsters.values():
		if not (is_instance_valid(m) and m.get("kind") == "iron_king"):
			continue
		var king: IronKing = null
		for c in m.model.get_children():
			if c is IronKing:
				king = c
		if king == null:
			return
		# Rest boxes don't follow the animated foot. Compare the lowest visible
		# armour vertex with the collision floor directly beneath that vertex.
		var sole := Vector3(0.0, INF, 0.0)
		for mi: MeshInstance3D in king.find_children("*", "MeshInstance3D", true, false):
			var part := String(mi.name).to_lower()
			if not mi.is_visible_in_tree() or not mi.mesh or not ("legs" in part or "boot" in part or "feet" in part):
				continue
			var mesh := mi.bake_mesh_from_current_skeleton_pose() if mi.skin != null else mi.mesh
			if not mesh:
				continue
			var xf := mi.global_transform
			for surface in mesh.get_surface_count():
				for vertex: Vector3 in mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
					var point := xf * vertex
					if point.y < sole.y:
						sole = point
		if not sole.is_finite():
			push_error("CINDERCHECK: no posed boots found")
			return
		var ray := PhysicsRayQueryParameters3D.create(sole + Vector3.UP * 0.5, sole + Vector3.DOWN * 3.0, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
		var hit := king.get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit:
			push_error("CINDERCHECK: no floor under boots")
			return
		var fy: float = hit.position.y
		var lows := []
		for b: String in ["shin_l", "shin_r"]:
			var p := king.dm.hit_shapes.get_part(b) if king.dm.hit_shapes else null
			if p and p.read:
				lows.append(snappedf(p.pb.y - fy, 0.01))
		print("CINDERCHECK king feet: king y %.2f body y %.2f floor %.2f sole gap %.3f (posed) dm.y %.3f shins-over-floor %s stage %d" % [king.global_position.y, m.global_position.y, fy, sole.y - fy, king.dm.position.y, lows, king.stage])
		# A MultiMesh bounding box can include the walls as well as the floor.
		# Sample the triangles directly under the posed sole, including batched tiles.
		var top := -INF
		var start := Vector3(sole.x, fy + 0.5, sole.z)
		for mi: GeometryInstance3D in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
			if not mi.is_visible_in_tree() or king.is_ancestor_of(mi):
				continue
			var bb := mi.global_transform * mi.get_aabb()
			if bb.intersects_segment(start, start + Vector3.DOWN * 2.0) == null:
				continue
			if mi is MultiMeshInstance3D and mi.multimesh and mi.multimesh.mesh:
				var batch: MultiMesh = mi.multimesh
				var count := batch.visible_instance_count if batch.visible_instance_count >= 0 else batch.instance_count
				for i in count:
					top = maxf(top, _surface_y(batch.mesh, mi.global_transform * batch.get_instance_transform(i), start))
			elif mi is MeshInstance3D and mi.mesh and not mi.skin:
				top = maxf(top, _surface_y(mi.mesh, mi.global_transform, start))
		if is_finite(top):
			print("CINDERCHECK tile vs collider %.3f, sole vs tile %.3f" % [top - fy, sole.y - top])
		else:
			push_warning("CINDERCHECK: no mesh under boot")
		var bones := []  # (his posed foot/toe bones over the floor; and the player's, to compare)
		for who: Node3D in [king, _main.dwarf]:
			for sk: Skeleton3D in who.find_children("*", "Skeleton3D", true, false):
				for i in sk.get_bone_count():
					var bn := sk.get_bone_name(i).to_lower()
					if bn.contains("foot") or bn.contains("toe") or bn.contains("ball"):
						bones.append("%s/%s %s %.2f" % [who.name, sk.name, bn, (sk.global_transform * sk.get_bone_global_pose(i)).origin.y - fy])
		print("CINDERCHECK foot bones over floor: ", bones)
		var feet := Camera3D.new()
		king.get_parent().add_child(feet)
		feet.global_position = king.global_position + king.global_basis.x.normalized() * 3.0 + Vector3.UP * 0.4
		feet.look_at(king.global_position + Vector3.UP * 0.3)
		feet.current = true
		var show_hud: bool = _main.hud.visible
		_main.hud.visible = false
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		print("CINDERCHECK shot ", _main.take_screenshot(_shots.path_join("cinder_king_feet_side_%d.png" % sample_index)))
		_main.hud.visible = show_hud
		feet.queue_free()


func _surface_y(mesh: Mesh, xf: Transform3D, start: Vector3) -> float:
	var end := start + Vector3.DOWN * 2.0
	var bounds := xf * mesh.get_aabb()
	if bounds.intersects_segment(start, end) == null:
		return -INF
	var faces := mesh.get_faces()
	var highest := -INF
	for i in range(0, faces.size(), 3):
		var point = Geometry3D.segment_intersects_triangle(start, end, xf * faces[i], xf * faces[i + 1], xf * faces[i + 2])
		if point != null:
			highest = maxf(highest, point.y)
	return highest


## F1289 (owner, Dec 8: "FPS drops to 30-40 whenever I fight King's Guards or the boss"): measure, don't guess. The
## dwarf (who can't be hurt) stands in the Crucible Hall; frame time, CPU and GPU time, script and physics time, draw
## calls and triangles are measured with no creatures, then with `fpsguards=` (6) awake guards fighting him, then with
## their bodies hidden (drawing cost) and frozen (thinking cost), then the Iron King. Vsync off, so nothing caps it.
func _fps(d: Dictionary) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var n := 6
	for a in OS.get_cmdline_user_args():
		if a.begins_with("fpsguards="):
			n = a.trim_prefix("fpsguards=").to_int()
	var mgr: MonsterManager = _main.authority.monsters
	var me = _main.authority.get_player(_main.authority.local_peer_id())
	if me:
		me.vitals.god = true
	await _stand(d, Vector3(40.0, 10.3, 36.5), Vector3(40.0, 11.0, 30.0))
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await _wait(8.0)  # (the world around finishes loading first)
	await _measure("no creatures")
	var guards: Array[Monster] = []
	for i in n:
		var a := TAU * i / n
		var uid: int = mgr._next_uid
		mgr._ev_spawn(uid, "kings_guard_%d" % (i % 4 + 1), _hold + Vector3(cos(a), 0.0, sin(a)) * 4.5 + Vector3.UP * 0.3, false, 0, "")
		var m := mgr.get_monster(uid)
		if m:
			guards.append(m)
	await _wait(Monster.RISE_TIME + 2.0)
	await _measure("%d guards fighting" % guards.size())
	var g0: Node = guards[0]
	var sks: Array = g0.find_children("*", "Skeleton3D", true, false)
	var skinned := 0
	var atts := 0
	var uniq := {}
	var binds := 0
	var same := {}
	for gp: Node in g0.find_children("*", "", true, false):
		if gp is MeshInstance3D and (gp as MeshInstance3D).skin != null:
			skinned += 1
			var sk: Skin = (gp as MeshInstance3D).skin
			if not uniq.has(sk):
				uniq[sk] = true
				binds += sk.get_bind_count()
				var key := ""
				for b in sk.get_bind_count():
					key += "%s|%d|%s;" % [sk.get_bind_name(b), sk.get_bind_bone(b), str(sk.get_bind_pose(b))]
				same[key] = int(same.get(key, 0)) + 1
		if gp is BoneAttachment3D:
			atts += 1
	print("CINDERCHECK one guard: %d skeletons (%s bones), %d skinned meshes (%d different skins, %d binds), %d bone attachments, %d skins by content %s" % [
		sks.size(), str(sks.map(func(k: Skeleton3D) -> int: return k.get_bone_count())), skinned, uniq.size(), binds, atts, same.size(), str(same.keys().map(func(k: String) -> int: return k.count(";")))])
	# Their own code timed directly (steady even when other programs slow the PC): brain (_physics_process) and looks
	# (_process) of every guard, called here instead of by the engine.
	_timed = guards
	mgr.set_physics_process(false)
	for g in guards:
		if is_instance_valid(g):
			g.set_process(false)
	_brain_us = 0
	_looks_us = 0
	_timed_frames = 0
	_timed_phys = 0
	await _wait(5.0)
	mgr.set_physics_process(true)
	for g in guards:
		if is_instance_valid(g):
			g.set_process(true)
	_timed = []
	print("CINDERCHECK FPS timed: all creatures' brains (%d guards) %.2f ms per physics step, their looks %.2f ms per frame" % [guards.size(),
		_brain_us / 1000.0 / maxf(_timed_phys, 1), _looks_us / 1000.0 / maxf(_timed_frames, 1)])
	for g in guards:
		if is_instance_valid(g):
			g.model.visible = false
	_rigs = []
	for g in guards:
		if is_instance_valid(g):
			for r in g.find_children("*", "DwarfRig", true, false):
				r.set_process(false)
				_rigs.append(r)
	await _measure("their DwarfRig._process timed", 5.0)
	var f := float(maxi(_rig_frames, 1))
	print("CINDERCHECK FPS DwarfRig._process of %d guards per frame: hands %.2f ms, grip %.2f ms, roll+hold %.2f ms, feet %.2f ms" % [
		_rigs.size(), _rig_us[0] / 1000.0 / f, _rig_us[1] / 1000.0 / f, _rig_us[2] / 1000.0 / f, _rig_us[3] / 1000.0 / f])
	for r in _rigs:
		if is_instance_valid(r):
			r.set_process(true)
	_rigs = []
	await _measure("their bodies hidden")
	for g in guards:
		if is_instance_valid(g):
			g.model.visible = true
			g.process_mode = Node.PROCESS_MODE_DISABLED
	await _measure("their brains + bones frozen")
	for g in guards:
		if is_instance_valid(g):
			g.process_mode = Node.PROCESS_MODE_INHERIT
			for rp: Node in g.model.find_children("*", "", true, false):
				if rp is AnimationMixer or rp is SkeletonModifier3D:
					rp.process_mode = Node.PROCESS_MODE_DISABLED
	await _measure("brains on, their bones frozen")
	if "fpsdeep" in OS.get_cmdline_user_args():  # which part of a guard costs the most: each kind switched off alone
		var kinds := {}
		for rp: Node in guards[0].find_children("*", "", true, false):
			var key := _part_key(rp)
			if key != "":
				kinds[key] = int(kinds.get(key, 0)) + 1
		print("CINDERCHECK one guard's parts: ", kinds)
		for key in kinds:
			for g in guards:
				if is_instance_valid(g):
					for rp: Node in g.find_children("*", "", true, false):
						if _part_key(rp) == key:
							rp.process_mode = Node.PROCESS_MODE_DISABLED
			await _measure("off: " + key, 3.0)
			for g in guards:
				if is_instance_valid(g):
					for rp: Node in g.find_children("*", "", true, false):
						if _part_key(rp) == key:
							rp.process_mode = Node.PROCESS_MODE_INHERIT
		var sk_count := guards[0].model.find_children("*", "Skeleton3D", true, false).size()
		var mi_count := guards[0].model.find_children("*", "MeshInstance3D", true, false).size()
		print("CINDERCHECK one guard: %d skeletons, %d meshes" % [sk_count, mi_count])
	for g in guards:
		if is_instance_valid(g):
			for rp: Node in g.model.find_children("*", "", true, false):
				if rp is AnimationMixer or rp is SkeletonModifier3D:
					rp.process_mode = Node.PROCESS_MODE_INHERIT
	for g in guards:
		if is_instance_valid(g) and g.is_alive():
			mgr._kill(g, _main.authority.local_peer_id())
	await _wait(KingsGuardRig.FALL_TIME + 2.0)
	await _measure("their stone bodies lying")
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, "iron_king", _hold + Vector3(0, 0.3, -6.0), false, 0, "")
	var k := mgr.get_monster(uid)
	if k:
		k.target_peer = _main.authority.local_peer_id()
		if k.has_method("show_rise"):
			k.show_rise()
	await _wait(Monster.RISE_TIME + 2.0)
	await _measure("the Iron King fighting")


func _measure(tag: String, seconds := 6.0) -> void:
	var vp := get_viewport().get_viewport_rid()
	var t := 0.0
	var frames := 0
	var worst := 0.0
	var sums := {cpu = 0.0, gpu = 0.0, process = 0.0, physics = 0.0, draws = 0.0, tris = 0.0}
	while t < seconds:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		frames += 1
		worst = maxf(worst, dt)
		sums.cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		sums.gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		sums.process += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		sums.physics += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		sums.draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		sums.tris += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var f := float(maxi(frames, 1))
	print("CINDERCHECK FPS %-32s %5.1f fps (worst %4.1f ms) | render cpu %5.2f ms gpu %5.2f ms | scripts %5.2f ms physics %5.2f ms | %5d draws %7d k tris | %d nodes" % [
		tag, frames / maxf(t, 0.001), worst * 1000.0, sums.cpu / f, sums.gpu / f, sums.process / f, sums.physics / f,
		int(sums.draws / f), int(sums.tris / f / 1000.0), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])


## A guard's part worth switching off on its own: anything with its own script, an animation player or tree, a
## physics body or area, a particle or a skeleton modifier.
func _part_key(n: Node) -> String:
	if n.get_script():
		return (n.get_script() as Script).resource_path.get_file()
	if n is AnimationMixer or n is SkeletonModifier3D or n is CollisionObject3D or n is GPUParticles3D or n is CPUParticles3D or n is Skeleton3D:
		return n.get_class()
	return ""


var _keep_king := false
var _keep_kind := ""


## Step 4 (Dec 4): a captain in his room: the dwarf stands at its edge (he wakes), then he does his special move at the
## dwarf, a picture at each of `at` (s into the move). (Run with `captainsonly`.)
func _captain(d: Dictionary, kind: String, move: String, stand: Vector3, room_mid: Vector3, at: Array, tag: String, sidestep := false) -> void:
	_keep_kind = kind
	var mgr: MonsterManager = _main.authority.monsters
	await _stand(d, stand, room_mid)
	var cap: Monster = null
	for i in 40:  # (the room's creatures come as the dwarf arrives)
		for m in mgr.monsters.values():
			if is_instance_valid(m) and m.kind == kind:
				cap = m
		if cap != null:
			break
		await _wait(0.25)
	if cap == null:
		print("CINDERCHECK no ", kind)
		return
	var to := cap.global_position - _hold
	_main.dwarf._yaw = atan2(-to.x, -to.z)
	_main.dwarf.model.rotation.y = _main.dwarf._yaw
	_main.dwarf._pitch = -0.15
	await _shot(tag + "_0_statue")
	await _wait(Monster.RISE_TIME + 0.3)  # (he wakes)
	var atk: Dictionary = {}
	for a: Dictionary in cap.data.attacks:
		if a.name == move:
			atk = a
	cap.target_peer = _main.authority.local_peer_id()
	cap.global_position = DungeonMap.to_world(d, room_mid - Vector3(0.0, 0.7, 0.0))  # (in the middle of his room)
	cap.velocity = Vector3.ZERO
	var dir := (_hold - cap.global_position) * Vector3(1, 0, 1)
	cap.model.rotation.y = atan2(-dir.x, -dir.z)
	await _wait(0.2)
	print("CINDERCHECK %s %.1f m away, state %d" % [kind, dir.length(), cap.state])
	cap._start_attack(atk, mgr)
	var t := 0.0
	for i in at.size():
		if sidestep and t < 0.6 and float(at[i]) >= 0.6:
			await _wait(0.6 - t)  # (his charge is locked on its line: the dwarf steps aside and he runs on into the wall)
			t = 0.6
			_hold += Vector3(-dir.z, 0.0, dir.x).normalized() * 2.5
		await _wait(float(at[i]) - t)
		t = float(at[i])
		await _shot("%s_%d" % [tag, i + 1])
	print("CINDERCHECK %s state %d after the move, crashed %s" % [kind, cap.state, cap._crashed])
	_keep_kind = ""


func _clear_creatures() -> void:
	var mgr: MonsterManager = _main.authority.monsters
	for uid in mgr.monsters.keys():
		var m: Node3D = mgr.monsters[uid]
		if is_instance_valid(m) and m.global_position.distance_to(_hold) < 40.0 and not (_keep_king and m.get("kind") == "iron_king") and m.get("kind") != _keep_kind:
			mgr._ev_remove.rpc(uid)


## Star trap 2: from the walkway (z 31), a cracked lid in front splits; then: is the hole really open?
func _lid(db: DungeonBuild, d: Dictionary) -> void:
	# 2. The Casting Floor: from the walkway (z 31), a cracked lid in front splits.
	await _stand(d, Vector3(55.0, 10.3, 32.5), Vector3(55.0, 8.5, 28.0))
	await _shot("2_moulds")
	var lid := _thing(db, d, "mould_lid_cracked.glb", Vector3(55.0, 10.0, 29.0))
	print("CINDERCHECK lid ", lid, " kind ", db.things.get(lid, {}).get("kind", "?"))
	if lid >= 0:
		db._break(lid)
		await _wait(0.25)
		await _shot("2_moulds_breaking")
		await _wait(1.5)
		await _shot("2_moulds_broken")
		var c: Vector3 = db.things[lid].centre
		var q := PhysicsRayQueryParameters3D.create(c + Vector3.UP * 2.0, c + Vector3.DOWN * 1.0, World.TERRAIN_LAYER)
		var hit := (_main.dwarf as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
		print("CINDERCHECK lid broken %s, centre %s, ground under it: %s" % [db.is_broken(lid), DungeonMap.to_local(d, c),
			"none" if hit.is_empty() else "%s at %s (%s)" % [hit.collider, DungeonMap.to_local(d, hit.position), (hit.collider as Node).get_meta("dungeon_thing", -1)]])
