extends Node
## Robot (F988, Dec 4): Cinderhold Foundry's three star traps in the real game. In Dungeon 12's test world the dwarf
## stands by each trap (a work light over him) and it is set off: the swinging crucibles on the First Bridge, a cracked
## mould lid splitting on the Casting Floor, the dropping chain bridge (before, falling, hanging, back up). A picture
## at each step, then it quits. Then the two small traps (Dec 4): the Gantry Pit's push walls and the Ash Stair's
## folding iron steps (`smallonly`: only these two).
## Run: godot --audio-driver Dummy --path . -- cindercheck dungeon12 claude=cinderhold_traps cindershots=<folder>
## `kingonly`: only the Iron King on his throne and his wake (step 3).
## `captainsonly`: the two King's Captains (step 4): the Crucible Captain's Shield Charge, the Watch Captain's Leap Slam.
## (not shots=: that makes the dungeon test start take its own pictures and turn the dwarf meanwhile)

var _main: Node
var _shots := "user://cindercheck"
var _light: OmniLight3D
var _hold := Vector3.INF  ## the dwarf stands here (pinned: he doesn't walk or fall during the pictures)


func _physics_process(_delta: float) -> void:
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
		_king_feet()
		await _wait(0.5)


## F1297: the Iron King's lowest boot point (his skinned meshes, measured) vs the floor right under him.
func _king_feet() -> void:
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
		var low := INF
		for mi: MeshInstance3D in king.find_children("*", "MeshInstance3D", true, false):
			if mi.visible and mi.mesh and (String(mi.name).contains("legs") or String(mi.name).contains("boot") or String(mi.name).contains("feet")):
				var bb := mi.global_transform * mi.get_aabb()
				low = minf(low, bb.position.y)
		var ray := PhysicsRayQueryParameters3D.create(king.global_position + Vector3.UP * 1.0, king.global_position + Vector3.DOWN * 3.0)
		var hit := king.get_world_3d().direct_space_state.intersect_ray(ray)
		var fy: float = hit.position.y if hit else NAN
		var lows := []
		for b: String in ["shin_l", "shin_r"]:
			var p := king.dm.hit_shapes.get_part(b) if king.dm.hit_shapes else null
			if p and p.read:
				lows.append(snappedf(p.pb.y - fy, 0.01))
		print("CINDERCHECK king feet: king y %.2f body y %.2f floor %.2f boots-bottom %.2f (bbox) dm.y %.3f shins-over-floor %s stage %d" % [king.global_position.y, m.global_position.y, fy, low - fy, king.dm.position.y, lows, king.stage])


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
