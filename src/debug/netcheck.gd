extends Node
## Co-op robot test. Start two copies of the game:
##   godot --path . -- host netcheck seed=5 shots=/tmp/net
##   godot --path . -- join=127.0.0.1 netcheck shots=/tmp/net
## The friend (client) digs, then sends a report to the host. The host checks that
## both computers agree (same holes, same bag) and prints NETCHECK PASS or FAIL.

const TIMEOUT := 90.0
## F758 `netstress` (add it to both games): the friend joins, reports and leaves; start the friend's game again for
## each round. The host checks every rejoin gets the same dwarf and bag back (+1 copper ingot a round) and that leaving
## cleans up. Run: host `-- host netcheck netstress seed=5`, then 4x friend `-- join=127.0.0.1 netcheck netstress`.
const STRESS_ROUNDS := 4
const STRESS_TIMEOUT := 1800.0

var _main: Node
var _shots := "user://netcheck"
var _client_report := {}
var _fight_requested := false
var _door_requested := false
var _stress := false


func _ready() -> void:
	_main = get_parent()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shots="):
			_shots = arg.trim_prefix("shots=")
	DirAccess.make_dir_recursive_absolute(_shots)
	_stress = OS.get_cmdline_user_args().has("netstress")
	get_tree().create_timer(STRESS_TIMEOUT if _stress else TIMEOUT).timeout.connect(func():
		print("NETCHECK FAIL: timed out")
		get_tree().quit(1))
	_run.call_deferred()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _run() -> void:
	while not (_main.world and _main.is_ready_to_play()):
		await _wait(0.25)
	if _stress:
		if multiplayer.is_server():
			await _stress_host()
		else:
			await _stress_client()
	elif multiplayer.is_server():
		await _run_host()
	else:
		await _run_client()


## Friend (netstress): wait for the host's copper ingot, say what we have, leave.
func _stress_client() -> void:
	var auth: GameAuthority = _main.authority
	var me := auth.get_player(auth.local_peer_id())
	var knew_recipe := me.seen.has("tin_ore")
	var came_with := me.vitals.health / me.vitals.max_health()  # F1147: a rejoin is no free heal
	for t in 80:
		if me.inventory.count_of("copper_ingot") > 0:
			break
		await _wait(0.25)
	me.vitals.health = me.vitals.max_health() * 0.3  # hurt before leaving (the host gets it within 5 s)
	await _wait(7.0)  # (and a late second gift would show up as a mismatch)
	var report := {stone = me.inventory.count_of("copper_ingot"), slot = int(_main.player_slots.get(auth.local_peer_id(), -1)),
		sees_host = _main.players_root.has_node("Dwarf_1"), came_with = came_with,
		peer_ready = auth.pose_peers.has(1), knew_recipe = knew_recipe, mining = me.progress.skill_xp.get("mining", 0)}
	print("NETSTRESS CLIENT: ", report)
	_report.rpc_id(1, report)
	await _wait(1.0)
	get_tree().quit()


## Host (netstress): STRESS_ROUNDS joins and leaves of the same friend.
func _stress_host() -> void:
	var auth: GameAuthority = _main.authority
	var fails: Array[String] = []
	for round in range(1, STRESS_ROUNDS + 1):
		print("NETSTRESS round %d: waiting for the friend" % round)
		while multiplayer.get_peers().is_empty() or auth.get_player(multiplayer.get_peers()[0]) == null:
			await _wait(0.25)
		var cid: int = multiplayer.get_peers()[0]
		var ps := auth.get_player(cid)
		ps.inventory.add("copper_ingot", 1)
		ps.progress.add_xp(2, "mining")
		auth._progress_dirty[cid] = true
		ps.seen["tin_ore"] = true  # discovery remains even when the bag holds no ore
		_client_report = {}
		while _client_report.is_empty() and cid in multiplayer.get_peers():
			await _wait(0.25)
		var r := _client_report
		var host_stone := ps.inventory.count_of("copper_ingot")
		if r.is_empty():
			fails.append("round %d: the friend left without a report" % round)
		else:
			if not r.peer_ready or not auth.pose_peers.has(cid):
				fails.append("round %d: pose exchange did not start" % round)
			if int(r.mining) != 2 * round or (round > 1 and not r.knew_recipe):
				fails.append("round %d: missing mining XP or previous item discovery" % round)
			if int(r.stone) != round or host_stone != round:
				fails.append("round %d: bag not back (copper ingots: friend %d, host %d, should be %d)" % [round, r.stone, host_stone, round])
			if int(r.slot) != 1 or int(_main.player_slots.get(cid, -1)) != 1:
				fails.append("round %d: friend slot %s / host %s (should stay 1)" % [round, r.slot, _main.player_slots.get(cid)])
			if round > 1 and float(r.get("came_with", 1.0)) > 0.9:
				fails.append("round %d: the friend came back fully healed (%.0f%% health, left with 30%%)" % [round, float(r.came_with) * 100.0])
			if not r.sees_host:
				fails.append("round %d: friend can't see the host" % round)
			if not _main.players_root.has_node("Dwarf_%d" % cid):
				fails.append("round %d: host can't see the friend" % round)
		while cid in multiplayer.get_peers():
			await _wait(0.25)
		await _wait(1.0)
		if auth.pose_peers.has(cid) or auth.get_player(cid) != null or _main.players_root.has_node("Dwarf_%d" % cid) or _main.player_slots.has(cid):
			fails.append("round %d: the friend's dwarf/slot stayed after they left" % round)
		print("NETSTRESS round %d done (%d problems so far) %s" % [round, fails.size(), fails])
	print("NETSTRESS PASS" if fails.is_empty() else "NETSTRESS FAIL: " + "; ".join(fails))
	await _wait(1.0)
	get_tree().quit(0 if fails.is_empty() else 1)


func _run_client() -> void:
	var dwarf: Dwarf = _main.dwarf
	var auth: GameAuthority = _main.authority
	var states := {}
	auth.dig_feedback.connect(func(_p, r): states[r.get("state", "?")] = states.get(r.get("state", "?"), 0) + 1)
	await _wait(2.0)
	Controls.set_captured(true)
	_main.hud.set_paused(false)
	dwarf._pitch = -0.75
	Input.action_press("dig")
	await _wait(6.0)
	Input.action_release("dig")
	Input.action_press("move_forward")
	await _wait(1.0)
	Input.action_release("move_forward")
	await _wait(1.0)
	# Step 3: the host gave us stone + wood. Craft a campfire and put it down.
	auth.ask_craft("campfire")
	await _wait(1.0)
	var me0 := auth.get_player(auth.local_peer_id())
	for i in Inventory.SIZE:
		if me0.inventory.get_slot(i).get("id", "") == "campfire":
			if i >= Inventory.HOTBAR_SIZE:
				auth.ask_swap(i, Inventory.HOTBAR_SIZE - 1)
				i = Inventory.HOTBAR_SIZE - 1
			await _wait(0.5)
			auth.ask_select_slot(i)
			break
	await _wait(0.5)
	var spot: Vector3 = _main.world.maker.find_floor(dwarf.global_position.x + 1.5, dwarf.global_position.z, dwarf.global_position.y + 1.5)
	auth.ask_use(spot, Vector3.UP, 0.0)
	await _wait(2.0)
	# Step 4: ask the host to build a door next to us, then open it (E) like a player would.
	_want_door.rpc_id(1)
	for t in 20:
		if auth.builder.structure.pieces.has(990):
			break
		await _wait(0.25)
	auth.builder.ask_door(990)
	await _wait(1.0)
	var door_open: bool = auth.builder.structure.pieces.get(990, {}).get("open", false)
	# Step 5: ask the host for a Rock Snail next to us, then hit it with the sword.
	_ready_to_fight.rpc_id(1)
	var mm: MonsterManager = auth.monsters
	for t in 40:
		if mm.monsters.has(900):
			break
		await _wait(0.25)
	var cair: Monster = mm.get_monster(900)
	var hp_seen := -1.0
	if cair:
		for i in Inventory.SIZE:
			if me0.inventory.get_slot(i).get("id", "") == "sword_stone":
				if i >= Inventory.HOTBAR_SIZE:
					auth.ask_swap(i, Inventory.HOTBAR_SIZE - 2)
					i = Inventory.HOTBAR_SIZE - 2
				await _wait(0.5)
				auth.ask_select_slot(i)
				break
		await _wait(0.5)
		dwarf.global_position = cair.global_position + Vector3(-1.2, 0, 0)
		await _wait(0.3)
		for k in 3:
			mm.ask_attack(PackedInt32Array([900]), true, 0, false)
			await _wait(0.6)
		await _wait(1.0)
		hp_seen = cair.hp if is_instance_valid(cair) else 0.0
	await RenderingServer.frame_post_draw
	_main.take_screenshot(_shots.path_join("client.png"))
	var me := auth.get_player(auth.local_peer_id())
	var air := 0
	for e in auth.edit_log:
		if auth.world.sdf_at(Vector3(e.x, e.y, e.z)) > 0.0:
			air += 1
	var report := {
		edits = auth.edit_log.size(),
		air = air,
		pending = auth.pending_dig_count(),
		dirt = me.inventory.count_of("dirt") + me.inventory.count_of("moss") + me.inventory.count_of("clay"),
		stone = me.inventory.count_of("stone"),
		pickaxes = me.inventory.count_of("pickaxe_stone"),
		sees_host = _main.players_root.has_node("Dwarf_1"),
		drops = auth.drop_count(),
		stations = auth.stations.size(),
		xp = me.progress.xp,
		smithing = me.progress.skill_xp.crafting,
		monster_hp = hp_seen,
		door_open = door_open,
	}
	print("CLIENT REPORT: ", report, " answers: ", states)
	_report.rpc_id(1, report)
	await _wait(2.0)
	get_tree().quit()


func _run_host() -> void:
	# Dig a little before the friend arrives, so they must catch up on old holes.
	Controls.set_captured(true)
	_main.hud.set_paused(false)
	_main.dwarf._pitch = -0.75
	_main.dwarf._yaw = PI
	Input.action_press("dig")
	await _wait(3.0)
	Input.action_release("dig")
	var early: int = _main.authority.edit_log.size()
	print("HOST dug %d holes before the friend joined" % early)
	if early == 0:
		print("NETCHECK FAIL: host couldn't dig")
	var gave := false
	while _client_report.is_empty():
		if not gave and not multiplayer.get_peers().is_empty():
			var friend: GameAuthority.PlayerState = _main.authority.get_player(multiplayer.get_peers()[0])
			if friend:
				friend.inventory.add("stone", 5)
				friend.inventory.add("rootwood", 3)
				friend.inventory.add_worn("sword_stone")
				gave = true
		if _door_requested and not multiplayer.get_peers().is_empty():
			_door_requested = false
			var fpos: Vector3 = _main.authority.get_player(multiplayer.get_peers()[0]).node.global_position
			var door_at: Vector3 = _main.world.maker.find_floor(fpos.x + 2.0, fpos.z, fpos.y + 2.0)  # on the floor, or it falls
			_main.authority.builder._ev_add_piece.rpc(990, "door", "plank_root", door_at, 0, true)
		if _fight_requested and not multiplayer.get_peers().is_empty():
			_fight_requested = false
			var fp: Vector3 = _main.authority.get_player(multiplayer.get_peers()[0]).node.global_position
			var mm: MonsterManager = _main.authority.monsters
			mm._ev_spawn.rpc(900, "rock_snail", _main.world.maker.find_floor(fp.x + 1.3, fp.z, fp.y + 2.0) + Vector3.UP * 0.3, false, 900)
		await _wait(0.25)
	var auth: GameAuthority = _main.authority
	var cid: int = multiplayer.get_peers()[0] if not multiplayer.get_peers().is_empty() else -1
	await RenderingServer.frame_post_draw
	_main.take_screenshot(_shots.path_join("host.png"))
	var ps := auth.get_player(cid)
	var air := 0
	for e in auth.edit_log:
		if auth.world.sdf_at(Vector3(e.x, e.y, e.z)) > 0.0:
			air += 1
	var r := _client_report
	var fails: Array[String] = []
	if auth.edit_log.size() == 0:
		fails.append("the friend's digging never reached the host")
	if r.edits != auth.edit_log.size():
		fails.append("hole count differs: host %d, friend %d" % [auth.edit_log.size(), r.edits])
	if r.air != r.edits or air != auth.edit_log.size():
		fails.append("some holes are still rock (host %d/%d, friend %d/%d)" % [air, auth.edit_log.size(), r.air, r.edits])
	if ps == null:
		fails.append("host doesn't know the friend")
	elif r.dirt != ps.inventory.count_of("dirt") + ps.inventory.count_of("moss") + ps.inventory.count_of("clay") or r.stone != ps.inventory.count_of("stone"):
		fails.append("friend's bag differs: friend says dirt %d stone %d, host says dirt %d stone %d" % [r.dirt, r.stone, ps.inventory.count_of("dirt"), ps.inventory.count_of("stone")])
	if r.pickaxes != 1:
		fails.append("friend should have exactly 1 pickaxe (has %d)" % r.pickaxes)
	if r.dirt + r.stone + r.edits == 0:
		fails.append("friend collected nothing")
	if not r.sees_host:
		fails.append("friend can't see the host's dwarf")
	if auth.stations.size() != 1 or r.stations != 1:
		fails.append("campfire count: host %d, friend %d (both should be 1)" % [auth.stations.size(), r.stations])
	# XP reaches the friend in batches every 0.5 s, so the host may be a point or two ahead of the report.
	var xp_gap: int = ps.progress.xp - r.xp if ps else 0
	if ps and (xp_gap < 0 or xp_gap > 2 or r.smithing > ps.progress.skill_xp.crafting):
		fails.append("friend's XP differs: friend %d/%d, host %d/%d" % [r.xp, r.smithing, ps.progress.xp, ps.progress.skill_xp.crafting])
	if ps and r.smithing == 0:
		fails.append("friend got no smithing XP for crafting")
	var host_cair: Monster = auth.monsters.get_monster(900)
	var host_hp: float = host_cair.hp if host_cair else 0.0
	if r.monster_hp < 0.0:
		fails.append("friend never saw the Rock Snail")
	elif host_hp >= Monsters.max_hp("rock_snail", false):
		fails.append("friend's sword hits never reached the host (Rock Snail HP %.0f)" % host_hp)
	elif absf(host_hp - r.monster_hp) > 0.5:
		fails.append("Rock Snail HP differs: host %.0f, friend %.0f" % [host_hp, r.monster_hp])
	print("HOST: Rock Snail HP %.0f / %.0f (friend sees %.0f)" % [host_hp, Monsters.max_hp("rock_snail", false), r.monster_hp])
	if not r.get("door_open", false) or not auth.builder.structure.pieces.get(990, {}).get("open", false):
		fails.append("the friend's door didn't open on both computers (friend %s, host %s)" % [r.get("door_open"), auth.builder.structure.pieces.get(990, {}).get("open")])
	if not _main.players_root.has_node("Dwarf_%d" % cid):
		fails.append("host can't see the friend's dwarf")
	print("HOST: edits %d, friend's bag on host: dirt %d stone %d" % [auth.edit_log.size(), ps.inventory.count_of("dirt") if ps else -1, ps.inventory.count_of("stone") if ps else -1])
	print("NETCHECK PASS" if fails.is_empty() else "NETCHECK FAIL: " + "; ".join(fails))
	await _wait(1.0)
	get_tree().quit(0 if fails.is_empty() else 1)


@rpc("any_peer", "reliable")
func _report(r: Dictionary) -> void:
	_client_report = r


@rpc("any_peer", "reliable")
func _ready_to_fight() -> void:
	_fight_requested = true


@rpc("any_peer", "reliable")
func _want_door() -> void:
	_door_requested = true
