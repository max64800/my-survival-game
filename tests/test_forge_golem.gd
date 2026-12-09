extends TestCase
## The Forge Golem (F1305, owner Dec 9): a slow stone giant. Right then left haymaker (a combo: hit = big damage and the
## rag doll), a Two-Fist Slam whose shock rings you jump or roll through (or run away from), and he turns so slowly
## you can circle him and hit his back; if his haymakers miss twice, or you stay behind him, he slams.
## Real cave and referee, like test_chain_warden.

var world: World
var auth: GameAuthority
var player: Node3D
var ps: GameAuthority.PlayerState


class FakeDwarf extends Node3D:
	var defense := {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}
	var rolling := false
	var flung := Vector3.ZERO  ## the last big_hit push (the rag doll)

	func defense_state() -> Dictionary:
		return defense

	func is_invulnerable() -> bool:
		return rolling

	func big_hit(push: Vector3) -> void:
		flung = push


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
		mi.material_override = null
		mi.material_overlay = null
	auth.get_parent().queue_free()


func _clear(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## The golem `dist` m away on open floor with a clear line to the player, turned to face him.
func _golem(dist: float) -> Monster:
	for k in 16:
		var a := TAU * k / 16.0
		var p := world.maker.find_floor(player.global_position.x + cos(a) * dist, player.global_position.z + sin(a) * dist, player.global_position.y + 2.0)
		if absf(p.y - player.global_position.y) > 1.0 or not _clear(p + Vector3.UP * 1.5, player.global_position + Vector3.UP * 1.0):
			continue
		var uid: int = auth.monsters._next_uid
		auth.monsters._ev_spawn(uid, "forge_golem", p + Vector3.UP * 0.3, false, 0, "")
		var m := auth.monsters.get_monster(uid)
		_face(m, player.global_position)
		m.target_peer = 1
		return m
	return null


func _face(m: Monster, pos: Vector3) -> void:
	var to := (pos - m.global_position) * Vector3(1, 0, 1)
	m.model.rotation.y = atan2(-to.x, -to.z)  # (forward = -Z)


func _attack(n: String) -> Dictionary:
	for a: Dictionary in Monsters.LIST.forge_golem.attacks:
		if a.name == n:
			return a
	return {}


func test_his_attacks() -> void:
	var g: Dictionary = Monsters.LIST.forge_golem
	var hay := _attack("Right Haymaker")
	var slam := _attack("Two-Fist Slam")
	check(not hay.is_empty() and not slam.is_empty(), "a haymaker combo and a slam")
	if hay.is_empty() or slam.is_empty():
		return
	check_eq(String(hay.follow.name), "Left Haymaker", "the right haymaker goes straight on into the left")
	check(hay.fling and slam.fling, "both throw you (the rag doll)")
	check(float(hay.damage) >= 30.0 and float(slam.damage) >= 40.0, "a lot of damage")
	check(float(slam.tell) >= 2.0, "the slam's long wind-up (%.1f s)" % slam.tell)
	check(int(slam.quake_rings) >= 2 and float(slam.quake) >= 8.0, "shock rings roll out far: run, or jump and roll")
	check(g.turns_in_place and float(g.turn_speed) < 1.0, "he turns slowly (%.2f rad/s)" % g.turn_speed)
	check(float(g.run) < 2.5, "slower than a running dwarf")
	for s in ["beetle_rumble", "thud", "dig_break", "swing_heavy"]:
		check(ResourceLoader.exists("res://assets/sfx/%s_0.ogg" % s), "the game's own sound %s" % s)


func test_the_combo_lookup() -> void:
	var m := Monster.new()
	m.data = Monsters.LIST.forge_golem
	var left := MonsterManager.golem_attack(m, "Left Haymaker")
	check_eq(String(left.get("anim", "")), "fg_hay_l", "the left haymaker swings the other way")
	check(left.get("front_only", false) and left.get("fling", false), "it hits in front and throws, like the right one")
	check(not left.has("follow") and left.get("warn_sound") == null, "no third blow, no second rumble")
	check(MonsterManager.golem_attack(m, "Two-Fist Slam").has("quake"), "the slam has its shock rings")
	m.free()


func test_his_rig_moves() -> void:
	await _setup()
	var m := _golem(4.0)
	check(m != null, "the golem stands 4 m away")
	if m == null:
		_teardown()
		return
	check(m.rig is GolemRig, "he has his own moves (GolemRig)")
	var rig := m.rig as GolemRig
	if rig == null:
		_teardown()
		return
	check_eq(rig.p.size(), GolemRig.PARTS.size(), "every stone part found")
	check(rig.ap == null, "no AnimationPlayer (Monster leaves him to his rig)")
	rig.tick(0.1)
	check(absf(rig._lowest(rig._feet_pts)) < 0.05, "standing: feet on the floor (%.3f)" % rig._lowest(rig._feet_pts))
	var arm_rest: Quaternion = rig.p.arm_r.quaternion
	rig.attack("fg_hay_r", 1.15)
	for i in 10:
		rig.tick(0.075)
	check(rig.p.arm_r.quaternion.angle_to(arm_rest) > 0.8, "the right arm swings up for the haymaker")
	rig._mv = ""
	rig.attack("fg_slam", 2.2)
	for i in 22:
		rig.tick(0.1)
	var fists := rig._lowest(rig._fist_pts)
	check(fists < 0.1 and fists > -0.2, "the slam: both fists reach the floor (%.2f)" % fists)
	var t := rig.die()
	check(t > 0.5 and rig.dead, "he powers down slowly (%.1f s)" % t)
	_teardown()


func test_hit_only_in_front() -> void:
	await _setup()
	var m := _golem(2.0)
	check(m != null, "the golem stands 2 m away")
	if m == null:
		_teardown()
		return
	var mm := auth.monsters
	var h := {uid = m.uid, at = mm._clock, damage = 32.0, reach = 3.1, crushing = false, kd = false, name = "Right Haymaker",
		buildup = {}, charge = false, shield_stops = false, knock = 0.0, arc = 110.0, fling = true}
	_swing_to_impact(m)
	m.model.rotation.y += PI  # (his back to you)
	mm._incoming.append(h.duplicate())
	mm._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "behind him: the haymaker misses")
	_face(m, player.global_position)
	player.rolling = true
	mm._incoming.append(h.duplicate())
	mm._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "rolled through it")
	player.rolling = false
	mm._incoming.append(h.duplicate())
	mm._judge_incoming()
	check(ps.vitals.health <= 100.0 - 25.0, "in front: a heavy hit (%.0f)" % ps.vitals.health)
	check(player.flung.length() > 5.0 and player.flung.y > 0.0, "and it throws you (the rag doll)")
	_teardown()


## Plays his right haymaker on the rig up to the moment it lands (the blow is judged then).
func _swing_to_impact(m: Monster) -> void:
	var rig := m.rig as GolemRig
	rig._mv = ""
	rig.attack("fg_hay_r", 1.15)
	for i in 24:
		rig.tick(0.05)


## F1310 (owner, Dec 9): "even though I dodged, it doesn't register a hit, but then it sends me flying".
func test_a_haymaker_you_step_away_from_does_not_throw_you() -> void:
	await _setup()
	var m := _golem(2.0)
	check(m != null, "the golem stands 2 m away")
	if m == null:
		_teardown()
		return
	_swing_to_impact(m)
	var rig := m.rig as GolemRig
	check(rig.fist_passed(player.global_position), "his fist really goes through a dwarf 2 m in front of him")
	var fwd := -Basis(Vector3.UP, m.model.rotation.y).z
	var side := fwd.cross(Vector3.UP).normalized()
	var stepped := m.global_position + fwd * 3.3 + side * 1.6  # (a step back and aside: still in front, still near)
	check(MonsterManager.in_front(m, stepped, 110.0), "the side-step spot is still in front of him (the old check hit it)")
	check(not rig.fist_passed(Vector3(stepped.x, player.global_position.y, stepped.z)), "his fist misses that spot")
	var mm := auth.monsters
	player.global_position = Vector3(stepped.x, player.global_position.y, stepped.z)
	mm._incoming.append({uid = m.uid, at = mm._clock, damage = 32.0, reach = 3.1, crushing = false, kd = false, name = "Right Haymaker",
		buildup = {}, charge = false, shield_stops = false, knock = 0.0, arc = 110.0, fling = true})
	mm._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "stepped aside: no hit")
	check(player.flung == Vector3.ZERO, "and no rag doll")
	_teardown()


## F1307 (owner, Dec 9): "I don't want him to be stunned".
func test_he_is_never_stunned() -> void:
	var m := Monster.new()
	m.kind = "forge_golem"
	m.data = Monsters.LIST.forge_golem
	m.stun = StunMeter.new(float(m.data.stun), 3.0)
	m.stun.never = m.data.get("no_stun", false)
	check(m.data.get("no_stun", false), "the golem is marked never stunned")
	for i in 20:
		m.stun.add(500.0)
	check(not m.stun.is_stunned() and m.stun.value == 0.0, "a pile of heavy hits never stuns him")
	m.free()


## F1309 (owner, Dec 9): "he should drop bronze, not ingots, just normal materials".
func test_he_drops_bronze_scrap_that_melts_into_bronze() -> void:
	var drops: Array = Monsters.LIST.forge_golem.drops
	var most := 0
	for d in drops:
		check_eq(String(d[0]), "bronze_scrap", "he drops Bronze Scrap")
		most += int(d[1])
	check(most >= 4 and int(drops[0][1]) >= 3, "3 to 5 pieces (%d at most)" % most)
	check(Items.DATA.has("bronze_scrap"), "Bronze Scrap is an item")
	check(FileAccess.file_exists("res://assets/icons/bronze_scrap.png"), "with its own icon")
	check(ResourceLoader.exists("res://assets/models/items/bronze_scrap.glb"), "and its own model")
	var r: Dictionary = Recipes.LIST.get("bronze_from_golem_scrap", {})
	check(not r.is_empty() and r.station == "smelter" and r.output == "bronze_ingot" and int(r.inputs.bronze_scrap) == 2,
		"2 Bronze Scrap melt into a Bronze Ingot at the smelter")


func test_circle_him_and_he_slams() -> void:
	await _setup()
	var m := _golem(2.0)
	check(m != null, "the golem stands 2 m away")
	if m == null:
		_teardown()
		return
	var mgr := auth.monsters
	var options: Array = Monsters.LIST.forge_golem.attacks
	check_eq(String(m._golem_pick(options, mgr).get("name", "")), "Right Haymaker", "in front: a haymaker")
	m.model.rotation.y += PI
	check(m._golem_pick(options, mgr).is_empty(), "just got behind him: nothing (he must turn first)")
	m._clock += 1.0
	check(m._golem_pick(options, mgr).is_empty(), "1 s behind him: still nothing")
	m._clock += 1.2
	check_eq(String(m._golem_pick(options, mgr).get("name", "")), "Two-Fist Slam", "2 s behind him: the slam")
	_face(m, player.global_position)
	m._attack = _attack("Right Haymaker")
	player.global_position += (player.global_position - m.global_position).normalized() * 3.0  # (out of reach)
	m._golem_tally(mgr)
	m._golem_tally(mgr)
	player.global_position -= (player.global_position - m.global_position).normalized() * 3.0
	check_eq(String(m._golem_pick(options, mgr).get("name", "")), "Two-Fist Slam", "two haymakers missed: the slam")
	check_eq(String(m._golem_pick(options, mgr).get("name", "")), "Right Haymaker", "then haymakers again")
	_teardown()


func test_he_turns_slowly() -> void:
	await _setup()
	var m := _golem(3.0)
	check(m != null, "the golem stands 3 m away")
	if m == null:
		_teardown()
		return
	m.model.rotation.y += PI
	var before := m.model.rotation.y
	m._turn_toward(player.global_position - m.global_position, 1.0)
	var turned := absf(angle_difference(before, m.model.rotation.y))
	check(turned < 1.0, "a second turns him under 60 degrees (%.0f)" % rad_to_deg(turned))
	_teardown()


func test_he_stands_in_the_furnace_gallery() -> void:
	var n := 0
	for c in DungeonBuild.load_plan("emberdeep").creatures:
		if String(c.kind) == "forge_golem":
			n += 1
			check(String(c.model).ends_with("forge_golem_v0.glb"), "his own model")
	check_eq(n, 1, "one Forge Golem in Ember Deep")


## F1311 (owner Dec 9): the slam has the 3D page's floor effects: a glowing crack under his fists, floor slabs heaved
## up, and quake zones round him that glow as a warning, then burst (and hurt only a dwarf standing in one).
func test_the_slam_cracks_the_floor_and_quake_zones_burst() -> void:
	await _setup()
	var m := _golem(6.0)
	check(m != null, "a golem on open floor")
	if m == null:
		_teardown()
		return
	var parent := m.get_parent()
	var decals0 := parent.find_children("*", "Decal", false, false).size()
	auth.monsters.golem_quake(m.uid, MonsterManager.golem_attack(m, "Two-Fist Slam"), 0.0)
	await tree.create_timer(0.5).timeout
	check(parent.find_children("*", "Decal", false, false).size() >= decals0 + 1 + GolemSlamFx.ZONES, "the big crack and every quake zone's crack lie on the floor")
	var slabs := 0
	for mi: MeshInstance3D in parent.find_children("*", "MeshInstance3D", false, false):
		slabs += 1 if mi.visible and mi.mesh in GolemSlamFx._slab_mesh else 0
	check(slabs >= GolemSlamFx.SLABS / 2, "floor slabs heaved up round his fists (%d)" % slabs)
	for mi: GeometryInstance3D in m.model.find_children("*", "GeometryInstance3D", true, false):
		check(mi.layers & GolemSlamFx.DECAL_MASK == 0, "no crack is painted on his body")
		break
	# the zones: the same spots on every computer, several, round him
	var at := m.global_position
	var a := GolemSlamFx.zone_spots(at, 0.3, m.uid)
	check_eq(a, GolemSlamFx.zone_spots(at, 0.3, m.uid), "every computer puts the zones in the same spots")
	check_eq(a.size(), GolemSlamFx.ZONES, "several quake zones, not just one")
	for z: Array in a:
		var d := Vector2(z[0].x - at.x, z[0].z - at.z).length()
		check(d >= GolemSlamFx.ZONE_NEAR - 0.01 and d <= GolemSlamFx.ZONE_FAR + 0.01 and float(z[1]) >= GolemSlamFx.ZONE_WARN, "a zone %.1f m out, glowing %.2f s first" % [d, z[1]])
	# a zone warns first, then bursts
	var burst := [0]
	GolemSlamFx.quake_zone(parent, at, 0.4, func() -> void: burst[0] += 1)
	await tree.create_timer(0.25).timeout
	check_eq(burst[0], 0, "a zone only glows at first (time to get off it)")
	await tree.create_timer(0.4).timeout
	check_eq(burst[0], 1, "then it bursts, once")
	check(MonsterManager.zone_catches(at, at + Vector3(0.8, 0.2, 0.5)), "a dwarf standing in the glow is caught")
	check(not MonsterManager.zone_catches(at, at + Vector3(1.6, 0.0, 0.0)), "one step off the glow is safe")
	check(not MonsterManager.zone_catches(at, at + Vector3(0.3, 2.5, 0.0)), "a floor above is safe")
	_teardown()
