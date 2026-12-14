extends Node
## Robot (Dec 13, F1387): the Vault Captain's shield in the real game. In the dungeon test world, on the cave floor in
## front of the first dungeon's door, only the Captain is spawned 9 m out; the dwarf stands still (kept alive) and the
## Captain wakes, walks up, charges, chops and sweeps. A picture from the dwarf's camera (his front) as each move winds up,
## one while he walks, one during recovery. Every frame it checks that "blocked from the front"
## (MonsterManager._shield_blocks) only happens while the shield is really up, and prints how often it didn't.
## Run: godot --audio-driver Dummy --path . -- dungeontest captaincheck claude=captain shots=<folder> [burst=1]
## burst=1 (Dec 14): a run of pictures through each move (every 0.08 s) instead of one, for moving clips on the review page.

var _main: Node
var _shots := ""
var _burst := false  ## many pictures per move (burst=1)
var _hold := Vector3.INF  ## the dwarf stands here (pinned)


func _physics_process(_delta: float) -> void:
	if _hold != Vector3.INF and _main and _main.dwarf:
		_main.dwarf.global_position = _hold
		_main.dwarf.velocity = Vector3.ZERO


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shots="):
			_shots = a.trim_prefix("shots=")
		if a == "burst=1":
			_burst = true
	_run.call_deferred()


var _m: Monster  ## the Captain
var _cam: Camera3D  ## the robot's own camera: 4.5 m off, half to his front, half to his left (where the shield is)


func _shot(name: String) -> void:
	if _shots == "":
		return
	var old := get_viewport().get_camera_3d()
	if is_instance_valid(_m) and _m.model:
		if _cam == null:
			_cam = Camera3D.new()
			_main.add_child(_cam)
		var b := _m.model.global_transform.basis
		var fwd := (b.z * Vector3(1, 0, 1)).normalized()  # (Dec 14: this rig's front is +z; -z put the camera behind his shield)
		var left := fwd.cross(Vector3.UP).normalized() * -1.0
		var c := _m.global_position + Vector3.UP * 1.1
		_cam.global_position = c + (fwd + left * 0.8).normalized() * 3.4 + Vector3.UP * 0.7
		_cam.look_at(c, Vector3.UP)
		_cam.make_current()
	get_tree().paused = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	print("CAPTAINCHECK shot ", _main.take_screenshot(_shots.path_join("captain_%s.png" % name)))
	get_tree().paused = false
	if old:
		old.make_current()


func _burst_shots(name: String, seconds: float, step: float) -> void:
	## One picture, or with burst=1 a run of them `step` apart for `seconds` (named name_00, name_01, ...).
	if not _burst:
		await _shot(name)
		return
	var k := 0
	var left := seconds
	while left > 0.0 and is_instance_valid(_m) and _m.is_alive():
		await _shot("%s_%02d" % [name, k])
		k += 1
		await get_tree().create_timer(step).timeout
		left -= step


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 180.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	var maker: CaveMaker = _main.world.maker
	var auth: GameAuthority = _main.authority
	var mgr: MonsterManager = auth.monsters
	var dwarf: Dwarf = _main.dwarf
	var ps := auth.get_player(auth.local_peer_id())
	if maker.dungeons.is_empty():
		print("CAPTAINCHECK no dungeon")
		get_tree().quit()
		return
	var d: Dictionary = maker.dungeons[0]
	var mouth: Vector2 = d.map.mouth
	var door := DungeonMap.to_world(d, Vector3(mouth.x, 0.0, mouth.y))
	var stand := DungeonMap.to_world(d, Vector3(mouth.x, 0.0, mouth.y + float(d.entry_out) + 5.0))
	var out := ((stand - door) * Vector3(1, 0, 1)).normalized()
	var fl := maker.find_floor(stand.x, stand.z, stand.y + 3.0)
	if fl != Vector3.INF:
		stand = fl
	dwarf.set_physics_process(false)
	dwarf.global_position = stand + Vector3.UP * 0.3
	for i in 1200:
		if _main.world.terrain.is_area_meshed(AABB(stand - Vector3.ONE * 16.0, Vector3.ONE * 32.0)) and _main.world.is_ready_at(stand, 8.0):
			break
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	var at := stand + out * 7.0
	var f := maker.find_floor(at.x, at.z, at.y + 3.0)
	if f == Vector3.INF:
		print("CAPTAINCHECK no floor")
		get_tree().quit()
		return
	var uid: int = mgr._next_uid
	mgr._ev_spawn.rpc(uid, "vault_captain", f + Vector3.UP * 0.3, false, 777, "")
	var m: Monster = mgr.get_monster(uid)
	_m = m
	print("CAPTAINCHECK spawned: %s (shield: %s)" % [m, m.rig.shield if m and m.rig else null])
	var lamp := OmniLight3D.new()  # (robot pictures only)
	lamp.omni_range = 16.0
	lamp.light_energy = 2.0
	lamp.light_color = Color(1.0, 0.85, 0.6)
	_main.add_child(lamp)
	lamp.global_position = stand + out * 4.0 + Vector3.UP * 3.0
	_hold = stand + Vector3.UP * 0.1
	var v := at - (stand + Vector3.UP * 1.0)
	dwarf._yaw = atan2(-v.x, -v.z)
	dwarf._pitch = atan2(v.y, Vector2(v.x, v.z).length()) - 0.12
	dwarf.model.rotation.y = dwarf._yaw
	var t := 0.0
	var seen := {}
	var frames := 0
	var wrong_block := 0  ## "blocked" from the front while the shield was down
	var wrong_open := 0  ## a hit through the raised shield
	var low := {}  ## attack name -> lowest shield influence seen while it played
	while t < 24.0 and is_instance_valid(m) and m.is_alive():
		await get_tree().process_frame
		t += get_process_delta_time()
		if ps:
			ps.vitals.health = ps.vitals.max_health()
		var facing := m.rig.shield.facing().normalized() if m.rig and m.rig.shield else -m.model.global_basis.z.normalized()
		var front := m.global_position + facing * 3.0
		var inf: float = m.rig.shield.influence if m.rig and m.rig.shield else -1.0
		if m.state != Monster.State.SLEEP and not m.rig.lying and m.rig._busy_kind != "rise":
			frames += 1
			var blocks := mgr._shield_blocks(m, front, false)
			if blocks and inf < 0.5:
				wrong_block += 1
			if not blocks and inf >= 0.95:
				wrong_open += 1
		if m.state == Monster.State.ATTACK and m._attack:
			var n := String(m._attack.get("name", ""))
			low[n] = minf(float(low.get(n, 1.0)), inf)
			if not seen.has(n) and m._timer < 0.35:
				seen[n] = true
				print("CAPTAINCHECK %s: shield %.2f, %.1f m" % [n, inf, m.global_position.distance_to(dwarf.global_position)])
				await _burst_shots("attack_" + n.replace(" ", "_"), 1.7, 0.08)
		if m.state == Monster.State.CHASE and not seen.has("walk") and m.global_position.distance_to(dwarf.global_position) < 6.0:
			seen.walk = true
			print("CAPTAINCHECK walking: shield %.2f" % inf)
			await _burst_shots("walk", 1.2, 0.1)
		if m.state == Monster.State.RECOVER and not seen.has("rest") and m._timer < 1.0:
			seen.rest = true
			print("CAPTAINCHECK resting after a swing: shield %.2f, blocks from the front: %s" % [inf, mgr._shield_blocks(m, front, false)])
			await _shot("rest")
	print("CAPTAINCHECK ended at %.1f s: %s" % [t, Monster.State.keys()[m.state] if is_instance_valid(m) else "gone"])
	print("CAPTAINCHECK lowest shield in each attack: %s" % low)
	print("CAPTAINCHECK %d frames: blocked with the shield down %d, open with the shield up %d" % [frames, wrong_block, wrong_open])
	get_tree().quit()
