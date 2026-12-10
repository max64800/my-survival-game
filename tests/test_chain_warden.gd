extends TestCase
## The Chain Warden (F1305, owner Dec 8): an undead forge overseer with a hook on a chain. F1315 (owner Dec 10): his
## fight from his 3D page: a left-hand Shove Punch, straight into his low Chain 1-2 (jump it), straight into the Hook
## Throw: hooked, he drags you right up to his fist (host-approved) and punches you away again; missed, he stumbles off
## balance and your hits there count more. Real cave and referee, like test_rune_bolt.

var world: World
var auth: GameAuthority
var player: Node3D
var ps: GameAuthority.PlayerState


class FakeDwarf extends Node3D:
	var defense := {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}
	var ducking := false
	var rolling := false
	var pulled := Vector3.ZERO  ## the drag's last push (m/s)

	func defense_state() -> Dictionary:
		return defense

	func is_invulnerable() -> bool:
		return rolling

	func crouched() -> bool:
		return ducking

	func drag(push: Vector3) -> void:
		pulled = push
		global_position += push / Engine.physics_ticks_per_second


func _setup() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	world = World.new()
	root.add_child(world)
	world.setup(42)
	var drops := Node3D.new()
	root.add_child(drops)
	var stations := Node3D.new()
	root.add_child(stations)
	auth = GameAuthority.new()
	auth.world = world
	auth.drops_root = drops
	auth.stations_root = stations
	root.add_child(auth)
	player = FakeDwarf.new()
	root.add_child(player)
	player.global_position = world.maker.cavern_spawn
	var viewer := VoxelViewer.new()
	viewer.view_distance = 48
	viewer.requires_visuals = false
	player.add_child(viewer)
	ps = auth.add_player(1, player)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 10, Vector3.ONE * 20)):
			break
		await tree.physics_frame
	await tree.physics_frame


func _teardown() -> void:
	for mi: MeshInstance3D in auth.get_parent().find_children("*", "MeshInstance3D", true, false):
		mi.material_override = null  # (as test_kings_guard does: else the dummy renderer's error lands in the next test)
		mi.material_overlay = null
	auth.get_parent().queue_free()


func _clear(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## The Warden `dist` m away on open floor, with a clear line to the player (tries a few ways round).
func _warden(dist: float) -> Monster:
	for k in 16:
		var a := TAU * k / 16.0
		var p := world.maker.find_floor(player.global_position.x + cos(a) * dist, player.global_position.z + sin(a) * dist, player.global_position.y + 2.0)
		if absf(p.y - player.global_position.y) > 1.0 or not _clear(p + Vector3.UP * 1.5, player.global_position + Vector3.UP * 1.0):
			continue
		var uid: int = auth.monsters._next_uid
		auth.monsters._ev_spawn(uid, "chain_warden", p + Vector3.UP * 0.3, false, 0, "")
		return auth.monsters.get_monster(uid)
	return null


func _attack(n: String) -> Dictionary:
	for a: Dictionary in Monsters.LIST.chain_warden.attacks:
		if a.name == n:
			return a
	return {}


func test_his_fight_is_one_string_with_a_way_out_of_each_move() -> void:
	var punch := _attack("Shove Punch")
	var combo := _attack("Chain 1-2")
	var hook := _attack("Hook Throw")
	check(not punch.is_empty() and not combo.is_empty() and not hook.is_empty(), "a punch, a 1-2 and a hook throw")
	if punch.is_empty() or combo.is_empty() or hook.is_empty():
		return
	check(punch.get("then", []) == ["Chain 1-2", "Hook Throw"], "the punch goes straight into the 1-2, then the hook")
	check(float(punch.reach) <= 2.2 and float(punch.damage) <= 8.0, "a close punch, little damage")
	var shove := float(punch.knock) * float(punch.knock) / (2.0 * 18.0)  # (Dwarf.SHOVE_FADE)
	check(shove > 1.8 and shove < 2.7, "a big shove, ~2.2 m (%.2f m)" % shove)
	check(float(punch.get("hop", 0.0)) > 0.0, "with a small hop")
	check(combo.get("chain_combo", false), "the 1-2 is judged by the chain's path (jump it)")
	check(absf(float(combo.tell) - WardenChain.COMBO_END) < 0.01, "the 1-2 lasts until its follow-through is done")
	check(WardenChain.COMBO_STRIKES == [1.0, 2.0], "strikes at 1.0 s and 2.0 s")
	check(hook.get("bolt_look", "") == "hook" and float(hook.get("bolt", 0.0)) > 0.0, "the hook flies (a bolt)")
	check(float(hook.min_reach) >= 3.0, "on its own he throws only from afar (%.1f m)" % hook.min_reach)
	check(float(hook.get("hook_reach", 0.0)) <= 10.0, "only as far as his chain goes")


func test_the_chain_path_sweeps_low_round_behind_him() -> void:
	check(absf(WardenChain.combo_angle(1.0)) < 0.01, "strike 1: straight in front of him")
	check(absf(WardenChain.combo_angle(2.0)) < 0.01, "strike 2: straight in front of him")
	check(WardenChain.combo_angle(0.75) < -1.5, "wound up out to his right")
	check(rad_to_deg(WardenChain.combo_angle(1.55)) > 180.0, "swing 1 flies on round behind him (%.0f°)" % rad_to_deg(WardenChain.combo_angle(1.55)))
	check(rad_to_deg(WardenChain.combo_angle(2.55)) < -180.0, "swing 2 round behind him the other way")
	var way1 := WardenChain.combo_angle(1.01) - WardenChain.combo_angle(0.99)
	var way2 := WardenChain.combo_angle(2.01) - WardenChain.combo_angle(1.99)
	check(way1 > 0.0 and way2 < 0.0, "right to left, then left to right")
	check(WardenChain.COMBO_HIGH <= 0.5, "low: knee height (%.2f m)" % WardenChain.COMBO_HIGH)


func test_he_wears_his_coat_and_holds_his_chain() -> void:
	var model := MonsterModel.build("chain_warden", Color.WHITE, 1.0, false, "chain_warden", 1)
	tree.root.add_child(model)
	for i in 4:
		await tree.process_frame
	var rig := CreatureRig.find(model)
	check(rig is ChainWardenRig, "he moves by his own rig")
	var w: ChainWarden = null
	for c in model.get_children():
		if c is ChainWarden:
			w = c
	check(w != null and w.chain != null, "he holds his chain")
	if w and w.chain:
		check(w.chain._mm.multimesh.visible_instance_count >= 6, "links hang from his hand (%d)" % w.chain._mm.multimesh.visible_instance_count)
		check(w.chain.tip.distance_to(w.dm.dwarf_rig.grip.global_position) > 0.3, "and the hook hangs below it (%.2f m; tip %s, hand %s)" % [w.chain.tip.distance_to(w.dm.dwarf_rig.grip.global_position), w.chain.tip, w.dm.dwarf_rig.grip.global_position])
		var hood := false
		for mi: MeshInstance3D in w.dm.find_children("armor_head_hood*", "MeshInstance3D", true, false):
			hood = hood or mi.visible
		check(hood, "he wears his hood")
		# Owner Dec 9: "there is no chain around his arm": loops of chain wrapped round his right forearm.
		# (round 4: the loops are part of his model now, a real chain wound tight round the forearm)
		var coil := w.dm.find_children("armor_chest_coil*", "MeshInstance3D", true, false)
		check(not coil.is_empty() and (coil[0] as MeshInstance3D).visible, "chain wrapped round his arm")
		# Owner Dec 9: "his chain is swinging around everywhere, even when he's not attacking": he steps aside, and
		# the heavy chain soon hangs straight down again, lying on the floor at most, never in it.
		model.position.x += 1.0
		await tree.create_timer(1.5, false, true).timeout
		var hand := w.dm.dwarf_rig.grip.global_position
		var off := Vector2(w.chain.tip.x - hand.x, w.chain.tip.z - hand.z).length()
		check(off < 0.2, "the hook settles below his hand (%.2f m off)" % off)
		check(w.chain.tip.y >= model.global_position.y, "and never sinks into the floor (%.2f)" % (w.chain.tip.y - model.global_position.y))
	model.free()


func test_the_chain_whirls_then_the_1_2_sweeps_wide() -> void:
	var model := MonsterModel.build("chain_warden", Color.WHITE, 1.0, false, "chain_warden", 1)
	tree.root.add_child(model)
	for i in 4:
		await tree.process_frame
	var rig := CreatureRig.find(model) as ChainWardenRig
	if rig == null:
		check(false, "no rig")
		model.free()
		return
	var ch := rig.warden.chain
	rig.attack("cw_throw", 1.0)
	await tree.create_timer(0.6).timeout
	check(ch.state == WardenChain.State.WHIRL, "the throw's wind-up: it whirls")
	check(ch.turns >= 1, "and whirrs round (%d turns)" % ch.turns)
	ch.hang()
	rig._busy = 0.0
	rig.attack("cw_combo", WardenChain.COMBO_END)
	check(ch.state == WardenChain.State.SWEEP, "the 1-2 sweeps")
	await tree.create_timer(1.0).timeout
	var flat := (ch.tip - rig.warden.global_position) * Vector3(1, 0, 1)
	check(flat.length() > 2.5, "wide, round him (%.2f m out)" % flat.length())
	check(ch.tip.y - rig.warden.global_position.y < 0.6, "low (%.2f m up)" % (ch.tip.y - rig.warden.global_position.y))
	await tree.create_timer(2.0).timeout
	check(ch.state == WardenChain.State.HANG, "then it hangs again")
	model.free()


## The 1-2 with our dwarf straight in front of him, 0.05 s before the chain passes him (swing `swing`).
func _chain_hit(m: Monster, swing: int) -> Dictionary:
	var mm := auth.monsters
	var to := (player.global_position - m.global_position) * Vector3(1, 0, 1)
	m.model.rotation.y = atan2(-to.x, -to.z)  # (he faces him)
	var t: float = WardenChain.COMBO_STRIKES[swing - 1] - 0.05
	return {uid = m.uid, at = mm._clock + WardenChain.COMBO_END - t, chain_from = mm._clock - t, damage = 16.0, reach = 0.0,
		crushing = false, kd = false, name = "Chain 1-2", buildup = {}, charge = false, shield_stops = false, knock = 0.0,
		chain_ang = WardenChain.combo_angle(t)}


func test_jump_the_chain() -> void:
	await _setup()
	var at := player.global_position
	player.global_position = world.maker.find_floor(at.x, at.z, at.y + 1.0)  # (feet on the floor: the spawn spot floats)
	var m := _warden(2.5)
	check(m != null, "the Warden stands 2.5 m away")
	if m == null:
		_teardown()
		return
	var mm := auth.monsters
	var dodged := [0]
	mm.defended.connect(func(r: Dictionary) -> void:
		if r.result == "dodge":
			dodged[0] += 1)
	var ground := player.global_position
	check(mm.feet_up(player) < 0.2, "standing on the floor (%.2f m up)" % mm.feet_up(player))
	mm._incoming.append(_chain_hit(m, 1))
	mm._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "not yet: the chain hasn't reached him")
	mm._clock += 0.1
	mm._judge_incoming()
	check(ps.vitals.health < 100.0, "standing: swing 1 hits as it passes")
	check(mm._incoming.size() == 1, "swing 2 is still to come")
	var hp := ps.vitals.health
	mm._clock += 0.1
	mm._judge_incoming()
	check_eq(ps.vitals.health, hp, "swing 1 hits only once")
	mm._incoming.clear()
	mm._incoming.append(_chain_hit(m, 2))
	mm._judge_incoming()
	player.global_position = ground + Vector3.UP * 0.8  # (in the air)
	mm._clock += 0.1
	mm._judge_incoming()
	check_eq(ps.vitals.health, hp, "jumped: swing 2 passes under his feet")
	check_eq(dodged[0], 1, "a dodge")
	player.global_position = ground + Vector3.UP * 0.3  # (only a small hop)
	mm._incoming.clear()
	mm._incoming.append(_chain_hit(m, 2))
	mm._judge_incoming()
	mm._clock += 0.1
	mm._judge_incoming()
	check(ps.vitals.health < hp, "a little hop isn't enough")
	player.global_position = ground
	mm._incoming.clear()
	var far := _chain_hit(m, 1)
	player.global_position = ground + ((ground - m.global_position) * Vector3(1, 0, 1)).normalized() * 3.0
	hp = ps.vitals.health
	mm._incoming.append(far)
	mm._judge_incoming()
	mm._clock += 0.1
	mm._judge_incoming()
	check_eq(ps.vitals.health, hp, "out of the chain's reach: safe")
	player.global_position = ground
	_teardown()


func test_the_punch_starts_the_string() -> void:
	await _setup()
	var m := _warden(1.6)
	if m == null:
		check(false, "no spot")
		_teardown()
		return
	var mm := auth.monsters
	m.target_peer = 1
	m.start_named("Shove Punch", mm)
	check(m.state == Monster.State.ATTACK and m._attack.name == "Shove Punch", "he punches")
	check(m._then == ["Chain 1-2", "Hook Throw"], "then the 1-2 and the hook, no rest")
	m._timer = 0.0
	await tree.physics_frame
	await tree.physics_frame
	check(m.state == Monster.State.ATTACK and m._attack.get("name", "") == "Chain 1-2", "straight into the 1-2 (%s)" % m._attack.get("name", "-"))
	m._timer = 0.0
	await tree.physics_frame
	await tree.physics_frame
	check(m.state == Monster.State.ATTACK and m._attack.get("name", "") == "Hook Throw", "straight into the hook (%s)" % m._attack.get("name", "-"))
	check(m._then.is_empty(), "the end of the string")
	_teardown()


## Lets the hook fly until it's spent; the referee judges what it hit.
func _fly(b: RuneBolt, seconds := 3.0) -> void:
	var t := 0.0
	while is_instance_valid(b) and not b._done and t < seconds:
		await tree.physics_frame
		t += 1.0 / Engine.physics_ticks_per_second


func _hook_hit(m: Monster) -> Dictionary:
	var atk := _attack("Hook Throw")
	return {uid = m.uid, damage = float(atk.damage), reach = 0.0, crushing = false, kd = false, name = atk.name, buildup = {},
		charge = false, shield_stops = false, knock = 0.0, ranged = true}


func test_hooked_he_drags_you_in_for_a_moment() -> void:
	await _setup()
	var m := _warden(6.0)
	check(m != null, "the Warden stands 6 m away")
	if m == null:
		_teardown()
		return
	var mm := auth.monsters
	var b := mm.throw_bolt(m.uid, 1, float(_attack("Hook Throw").bolt), _hook_hit(m))
	check(b != null and b.look == "hook", "he throws his hook")
	if b == null:
		_teardown()
		return
	var ch := MonsterManager.warden_chain(m)
	check(ch != null and ch.state == WardenChain.State.FLY, "his chain flies after it")
	await _fly(b)
	await tree.physics_frame
	check(ps.vitals.health < 100.0, "it hit")
	check(not mm._drag.is_empty(), "and caught him: the host lets the Warden drag him")
	check(m.state == Monster.State.RECOVER, "the Warden only reels in (no attack during the drag)")
	check(ch.state == WardenChain.State.HOOKED, "everyone sees the hook in him")
	var d0 := (m.global_position - player.global_position).length()
	for i in 30:
		await tree.physics_frame
	var d1 := (m.global_position - player.global_position).length()
	check(d1 < d0 - 0.5, "pulled in (%.2f -> %.2f m)" % [d0, d1])
	# Owner Dec 9: "when he's pulling the dwarf, the chain is still flimsy": it runs tight from his hand to the hook.
	var a := ch._pts[0]
	var z := ch._pts[ch._pts.size() - 1]
	var sag := 0.0
	for p in ch._pts:
		var f := clampf((p - a).dot(z - a) / maxf(0.0001, (z - a).length_squared()), 0.0, 1.0)
		sag = maxf(sag, p.distance_to(a.lerp(z, f)))
	check(sag < 0.06, "the chain is pulled tight (%.3f m sag)" % sag)
	var punched := false
	for i in int((MonsterManager.HOOK_DRAG + 0.4) * Engine.physics_ticks_per_second):
		await tree.physics_frame
		punched = punched or String(m._attack.get("name", "")) == "Shove Punch"
	check(mm._drag.is_empty(), "only a moment")
	var close := ((m.global_position - player.global_position) * Vector3(1, 0, 1)).length()
	check(close < MonsterManager.HOOK_STOP + 0.4, "right up to his fist (%.2f m)" % close)
	check(punched, "then he lets go and punches him away")
	check(m._then.is_empty(), "the punch alone (no new 1-2 after it)")
	_teardown()


func test_roll_out_of_the_drag() -> void:
	await _setup()
	var m := _warden(6.0)
	if m == null:
		check(false, "no spot")
		_teardown()
		return
	var mm := auth.monsters
	mm._ev_hook_drag(m.uid, 1, MonsterManager.HOOK_DRAG)
	check(not mm._drag.is_empty(), "hooked")
	player.rolling = true
	await tree.physics_frame
	await tree.physics_frame
	check(mm._drag.is_empty(), "a roll tears the hook out")
	_teardown()


func test_a_missed_hook_leaves_him_off_balance() -> void:
	await _setup()
	var m := _warden(6.0)
	if m == null:
		check(false, "no spot")
		_teardown()
		return
	var mm := auth.monsters
	player.rolling = true  # (rolled aside: it misses)
	var b := mm.throw_bolt(m.uid, 1, float(_attack("Hook Throw").bolt), _hook_hit(m))
	await _fly(b)
	await tree.create_timer(MonsterManager.HOOK_GRACE + 0.4, false, true).timeout
	check(mm._drag.is_empty(), "not dragged")
	var rig := m.rig as ChainWardenRig
	check(rig != null and rig.stumbles == 1, "he stumbles forward")
	check(rig != null and rig.off_balance(), "off balance (the blue glow)")
	check(m.state == Monster.State.RECOVER, "he can't attack while he stumbles")
	var hp := m.hp
	mm._hurt_monster(m, 1, 10, 0.0)
	check_eq(hp - m.hp, 14.0, "your hit counts more now (10 -> 14)")
	_teardown()
