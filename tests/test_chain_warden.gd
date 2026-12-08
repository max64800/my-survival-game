extends TestCase
## The Chain Warden (F1305, owner Dec 8): an undead forge overseer with a hook on a chain. Two wide whip sweeps you can
## duck under, and a Hook Throw: hooked, he drags you in (host-approved, a moment only); missed, he stumbles off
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


func test_his_three_attacks_each_have_a_way_out() -> void:
	var sw := _attack("Chain Sweep")
	var back := _attack("Chain Backsweep")
	var hook := _attack("Hook Throw")
	check(not sw.is_empty() and not back.is_empty() and not hook.is_empty(), "two sweeps and a hook throw")
	if sw.is_empty() or back.is_empty() or hook.is_empty():
		return
	check(sw.anim == "cw_sweep_r" and back.anim == "cw_sweep_l", "one sweeps right to left, the other left to right")
	check(sw.get("duck", false) and back.get("duck", false), "both sweeps can be ducked")
	check(not String(sw.anim).contains("Spin"), "judged by reach (his chain has no weapon box)")
	for a: Dictionary in [sw, back, hook]:
		check(float(a.tell) >= 1.0, "%s: a clear wind-up (%.2f s)" % [a.name, a.tell])
	check(hook.get("bolt_look", "") == "hook" and float(hook.get("bolt", 0.0)) > 0.0, "the hook flies (a bolt)")
	check(float(hook.min_reach) >= 3.0, "he throws only from afar (%.1f m)" % hook.min_reach)
	check(float(hook.get("hook_reach", 0.0)) <= 10.0, "only as far as his chain goes")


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
		var loops := w.dm.find_children("Loops", "MultiMeshInstance3D", true, false)
		check(not loops.is_empty() and (loops[0] as MultiMeshInstance3D).multimesh.instance_count >= 20, "chain wrapped round his arm")
		if not loops.is_empty():
			var att := loops[0].get_parent() as BoneAttachment3D
			check(att != null and att.bone_name == "lowerarm_r", "on his right forearm (moves with it)")
		# Owner Dec 9: "his chain is swinging around everywhere, even when he's not attacking": he steps aside, and
		# the heavy chain soon hangs straight down again, lying on the floor at most, never in it.
		model.position.x += 1.0
		await tree.create_timer(1.5, false, true).timeout
		var hand := w.dm.dwarf_rig.grip.global_position
		var off := Vector2(w.chain.tip.x - hand.x, w.chain.tip.z - hand.z).length()
		check(off < 0.2, "the hook settles below his hand (%.2f m off)" % off)
		check(w.chain.tip.y >= model.global_position.y, "and never sinks into the floor (%.2f)" % (w.chain.tip.y - model.global_position.y))
	model.free()


func test_the_chain_whirls_then_sweeps_wide() -> void:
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
	rig.attack("cw_sweep_r", 1.2)
	await tree.create_timer(0.6).timeout
	check(ch.state == WardenChain.State.WHIRL, "the wind-up: it whirls")
	check(ch.turns >= 1, "and whirrs round (%d turns)" % ch.turns)
	await tree.create_timer(0.45).timeout
	check(ch.state == WardenChain.State.SWEEP, "then it sweeps")
	await tree.create_timer(0.12).timeout
	var flat := (ch.tip - rig.warden.global_position) * Vector3(1, 0, 1)
	check(flat.length() > 2.0, "wide, round him (%.2f m out)" % flat.length())
	await tree.create_timer(0.8).timeout
	check(ch.state == WardenChain.State.HANG, "then it hangs again")
	model.free()


func test_duck_under_the_sweep() -> void:
	await _setup()
	var m := _warden(2.0)
	check(m != null, "the Warden stands 2 m away")
	if m == null:
		_teardown()
		return
	var mm := auth.monsters
	var h := {uid = m.uid, at = mm._clock, damage = 14.0, reach = 3.0, crushing = false, kd = false, name = "Chain Sweep",
		buildup = {}, charge = false, shield_stops = false, knock = 0.0}
	player.ducking = true
	mm._incoming.append(h.duplicate())
	mm._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "ducked: it went over his head")
	player.ducking = false
	mm._incoming.append(h.duplicate())
	mm._judge_incoming()
	check(ps.vitals.health < 100.0, "standing: it hits")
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
	await tree.create_timer(MonsterManager.HOOK_DRAG + 0.2, false, true).timeout
	check(mm._drag.is_empty(), "only a moment")
	check(mm._clock < 0.0 or m._timer > 0.0 or m.state != Monster.State.ATTACK, "and he waits a little after")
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
