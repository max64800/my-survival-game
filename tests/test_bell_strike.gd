extends TestCase
## The Vigil of Orrin Stonejaw, step 2 (F980, owner Nov 28): the Rune Callers' and the Rune Elder's amber rune bolts
## (RuneBolt, like the Barrow Keeper's) and the Bell-Ringer's Bell Strike: a ring wave that knocks you flat unless a
## pillar stands between you, then he stands dazed while the bell hums. Real cave and referee, like test_rune_bolt.

var world: World
var auth: GameAuthority
var player: Node3D
var ps: GameAuthority.PlayerState


class FakeDwarf extends Node3D:
	var defense := {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}
	var knocked := 0

	func defense_state() -> Dictionary:
		return defense

	func is_invulnerable() -> bool:
		return false

	func knock_down() -> void:
		knocked += 1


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
	# F1234: stand him on the floor (the spawn point hangs in the air, and "jumped over the ring" is measured from the
	# floor under him).
	var p := player.global_position
	player.global_position = world.maker.find_floor(p.x, p.z, p.y + 1.0)


func _teardown() -> void:
	auth.get_parent().queue_free()


func _clear(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## A monster of `kind` `dist` m away on open floor, with a clear line to the player (tries a few ways round).
func _spawn(kind: String, dist: float) -> Monster:
	for k in 16:
		var a := TAU * k / 16.0
		var p := world.maker.find_floor(player.global_position.x + cos(a) * dist, player.global_position.z + sin(a) * dist, player.global_position.y + 2.0)
		if absf(p.y - player.global_position.y) > 1.0 or not _clear(p + Vector3.UP * 1.0, player.global_position + Vector3.UP * 1.0):
			continue
		var uid: int = auth.monsters._next_uid
		auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, false, 0, "")
		return auth.monsters.get_monster(uid)
	return null


func _attack(kind: String, key: String) -> Dictionary:
	for a: Dictionary in Monsters.LIST[kind].attacks:
		if a.has(key):
			return a
	return {}


func _wave(atk: Dictionary, uid: int) -> Dictionary:
	return {uid = uid, damage = float(atk.damage), reach = 0.0, crushing = true, kd = true, name = atk.name, buildup = {},
		charge = false, shield_stops = false, knock = 4.0, ranged = true, wave = true}


func test_rune_callers_and_the_elder_throw_amber_bolts_from_afar() -> void:
	for kind: String in ["rune_caller", "rune_elder"]:
		var atk := _attack(kind, "bolt")
		check(not atk.is_empty(), "%s has a rune bolt" % kind)
		if atk.is_empty():
			continue
		check(float(atk.min_reach) >= 4.0, "%s: not up close (min %.1f m)" % [kind, atk.min_reach])
		check(float(atk.reach) >= 10.0, "%s: thrown from far off (%.1f m)" % [kind, atk.reach])
		check(atk.get("shield_stops", false), "%s: a shield stops it" % kind)
		check(float(atk.bolt) <= 10.0, "%s: slow enough to step aside (%.1f m/s)" % [kind, atk.bolt])
		var melee := 0
		for a: Dictionary in Monsters.LIST[kind].attacks:
			if not a.has("bolt") and float(a.reach) < float(atk.min_reach):
				melee += 1
		check(melee >= 1, "%s: close in and it has to fight up close" % kind)
		check(Monsters.LIST[kind].get("bolt_color", Color.BLACK) == Monsters.BOLT_AMBER, "%s: the Vigil's runes glow amber" % kind)


func test_a_rune_caller_really_throws_and_the_bolt_is_amber() -> void:
	await _setup()
	await _a_rune_caller_really_throws_and_the_bolt_is_amber()
	_teardown()


func _a_rune_caller_really_throws_and_the_bolt_is_amber() -> void:
	var m := _spawn("rune_caller", 8.0)
	check(m != null, "a Rune Caller 8 m away on open floor")
	if m == null:
		return
	var atk := _attack("rune_caller", "bolt")
	var hit := {uid = m.uid, damage = float(atk.damage), reach = 0.0, crushing = false, kd = false, name = atk.name, buildup = {},
		charge = false, shield_stops = true, knock = 1.5, ranged = true}
	var b: RuneBolt = auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), hit)
	check(b != null, "the bolt leaves its hand")
	if b != null:
		check(b.color.r > b.color.b, "amber, not the Barrow's pale blue (%s)" % b.color)
		b.queue_free()
	# The wind-up glow sits at its hand (a skeleton: the handslot bone), not floating in its chest.
	m.show_tell(0.5, atk.name)
	await tree.process_frame
	var glow: RuneBolt = null
	for c in m.get_children():
		if c is RuneBolt:
			glow = c
	check(glow != null, "a rune glows during the wind-up")


func test_the_bell_ringer_has_a_bell_strike() -> void:
	var atk := _attack("bell_ringer", "ring")
	check(not atk.is_empty(), "the Bell-Ringer has a Bell Strike")
	if atk.is_empty():
		return
	check(float(atk.tell) >= 1.3, "a long wind-up: time to get behind a pillar (%.1f s)" % atk.tell)
	check(float(atk.ring) >= 8.0, "the ring fills most of Orrin's Vigil (%.1f m)" % atk.ring)
	check(atk.get("knockdown", false), "it knocks you flat")
	check(float(atk.daze_after) >= 2.5, "he stands dazed after it (%.1f s)" % atk.daze_after)
	check(float(atk.rest) >= 10.0, "not too often (%.1f s)" % atk.rest)


func test_the_ring_knocks_you_flat_in_the_open_even_behind_a_shield() -> void:
	await _setup()
	await _the_ring_knocks_you_flat_in_the_open_even_behind_a_shield()
	_teardown()


func _the_ring_knocks_you_flat_in_the_open_even_behind_a_shield() -> void:
	var m := _spawn("bell_ringer", 6.0)
	check(m != null, "the Bell-Ringer 6 m away on open floor")
	if m == null:
		return
	(player as FakeDwarf).defense = {holding = true, pressed_ago = 0.5, weapon = "sword", shield = true, tier = 1}
	var hp0: float = ps.vitals.health
	var atk := _attack("bell_ringer", "ring")
	var caught: bool = auth.monsters.ring_wave(m.uid, float(atk.ring), _wave(atk, m.uid), float(atk.daze_after))
	auth.monsters._judge_incoming()
	check(ps.vitals.health == hp0, "the ring rolls out: it hasn't reached you yet (F1050)")
	await tree.create_timer(6.0 / MonsterManager.RING_SPEED + 0.2).timeout
	auth.monsters._judge_incoming()
	check(caught, "in the open the ring catches you")
	check(ps.vitals.health < hp0, "a shield doesn't stop a bell's ring (%.0f -> %.0f)" % [hp0, ps.vitals.health])
	check((player as FakeDwarf).knocked == 1, "knocked flat")
	check(m.stun.is_stunned(), "then he stands dazed while the bell hums")
	# Dazed, he can't ring again until he wakes.
	check(not auth.monsters.ring_wave(m.uid, float(atk.ring), _wave(atk, m.uid)), "no second ring while dazed")


func test_a_pillar_between_you_keeps_you_safe() -> void:
	await _setup()
	await _a_pillar_between_you_keeps_you_safe()
	_teardown()


func _a_pillar_between_you_keeps_you_safe() -> void:
	var m := _spawn("bell_ringer", 6.0)
	check(m != null, "the Bell-Ringer 6 m away")
	if m == null:
		return
	# A pillar (a built piece's body) halfway between him and you.
	var pillar := StaticBody3D.new()
	pillar.collision_layer = PieceNode.PIECE_LAYER
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 4.0, 0.8)
	cs.shape = box
	pillar.add_child(cs)
	auth.get_parent().add_child(pillar)
	pillar.global_position = (m.global_position + player.global_position) * 0.5 + Vector3.UP * 1.5
	await tree.physics_frame
	await tree.physics_frame
	var atk := _attack("bell_ringer", "ring")
	check(not auth.monsters.ring_catches(m, player, float(atk.ring)), "behind the pillar the ring misses you")
	pillar.global_position += Vector3(0, 50, 0)  # the pillar moved away: now you are in the open
	await tree.physics_frame
	await tree.physics_frame
	check(auth.monsters.ring_catches(m, player, float(atk.ring)), "without it the ring catches you")


func test_too_far_or_another_floor_is_safe() -> void:
	await _setup()
	await _too_far_or_another_floor_is_safe()
	_teardown()


func _too_far_or_another_floor_is_safe() -> void:
	var m := _spawn("bell_ringer", 6.0)
	check(m != null, "the Bell-Ringer 6 m away")
	if m == null:
		return
	check(not auth.monsters.ring_catches(m, player, 4.0), "outside the ring: safe")
	var real := player.global_position
	player.global_position = real + Vector3.UP * 8.0  # the floor above (the rune halls are 8 m apart)
	check(not auth.monsters.ring_catches(m, player, 10.0), "on another floor: safe")
	player.global_position = real


## F1050 (owner, Dec 2): "I want to be able to jump over the shockwave": in the air when it reaches you, it rolls under.
func test_jump_over_the_ring() -> void:
	await _setup()
	var m := _spawn("bell_ringer", 6.0)
	check(m != null, "the Bell-Ringer 6 m away")
	if m != null:
		var hp0: float = ps.vitals.health
		var atk := _attack("bell_ringer", "ring")
		var feet := player.global_position
		check(auth.monsters.ring_wave(m.uid, float(atk.ring), _wave(atk, m.uid)), "you stand in its reach")
		player.global_position = feet + Vector3.UP * 0.7  # (the top of a jump as it arrives)
		await tree.create_timer(6.0 / MonsterManager.RING_SPEED + 0.2).timeout
		auth.monsters._judge_incoming()
		check_eq(ps.vitals.health, hp0, "jumped over it: no harm")
		check_eq((player as FakeDwarf).knocked, 0, "not knocked flat")
		player.global_position = feet
		check(not MonsterManager.ring_jumped(player, feet.y), "on the floor: it would catch you")
		# F1234 (owner, Dec 8: "there's no wind up... I stand very close to him and it just goes off"): the wind-up
		# lights at his feet and on him, not only far out on the floor.
		m.show_tell(0.6, "Bell Strike")
		await tree.process_frame
		var lights := m.get_children().filter(func(c: Node) -> bool: return c is OmniLight3D)
		check(not lights.is_empty(), "a bronze glow swells on him while he winds up")
		await tree.create_timer(0.9).timeout
		check(lights.is_empty() or not is_instance_valid(lights[0]), "and goes when the bell rings")
	_teardown()
