extends TestCase
## The Hammerfall Works' two mini bosses (F984 step 4, owner's picks Dec 1): the Gearmaster throws a fan of 3 spinning
## gears and rolls a big gear along the floor (jump it); the Smeltwarden's Ladle Splash leaves burning puddles. Real
## cave and referee, like test_rune_bolt.

var world: World
var auth: GameAuthority
var player: Node3D
var ps: GameAuthority.PlayerState


class FakeDwarf extends Node3D:
	var defense := {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}

	func defense_state() -> Dictionary:
		return defense

	func is_invulnerable() -> bool:
		return false


func _setup() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	world = World.new()
	root.add_child(world)
	world.setup(42)
	_setup_authority(root, world.maker.cavern_spawn)
	var viewer := VoxelViewer.new()
	viewer.view_distance = 48
	viewer.requires_visuals = false
	player.add_child(viewer)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 10, Vector3.ONE * 20)):
			break
		await tree.physics_frame
	await tree.physics_frame


func _setup_authority(root: Node3D, at: Vector3) -> void:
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
	player.global_position = at
	ps = auth.add_player(1, player)


func _teardown() -> void:
	auth.get_parent().queue_free()


func _terrain_box(root: Node3D, at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.position = at
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	root.add_child(body)


## An open lane with a small bump, so these tests exercise the real floor ray and projectile without depending
## on whether the latest cave layout leaves enough level ground around its spawn.
func _gearmaster_on_lane(dist: float) -> Monster:
	var root := Node3D.new()
	tree.root.add_child(root)
	var at := Vector3(1200, 100, 1200)
	_terrain_box(root, at - Vector3.UP * 0.5, Vector3(24, 1, 30))
	_terrain_box(root, at + Vector3(0, 0.1, 3), Vector3(18, 0.2, 1))
	_setup_authority(root, at)
	auth.monsters.set_physics_process(false)
	var uid: int = auth.monsters._next_uid
	auth.monsters._ev_spawn(uid, "gearmaster", at + Vector3.BACK * dist, false, 0, "")
	await tree.physics_frame
	await tree.physics_frame
	return auth.monsters.get_monster(uid)


func _clear(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## A `kind` `dist` m away on open floor, with a clear line to the player at knee and head height (a few ways round).
## (Its thinking is paused: awake, he would throw his own gears at the test dwarf.)
func _boss(kind: String, dist: float) -> Monster:
	auth.monsters.set_physics_process(false)
	for k in 72:
		var a := TAU * k / 24.0
		var r := dist + float(k / 24)
		var p := world.maker.find_floor(player.global_position.x + cos(a) * r, player.global_position.z + sin(a) * r, player.global_position.y + 2.0)
		if absf(p.y - player.global_position.y) > 0.3 or not _clear(p + Vector3.UP * 1.5, player.global_position + Vector3.UP * 1.0) \
				or not _clear(p + Vector3.UP * 0.5, player.global_position + Vector3.UP * 0.5):
			continue
		var uid: int = auth.monsters._next_uid
		auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, false, 0, "")
		return auth.monsters.get_monster(uid)
	return null


func _attack(kind: String, attack_name: String) -> Dictionary:
	for a: Dictionary in Monsters.LIST[kind].attacks:
		if a.name == attack_name:
			return a
	return {}


func _hit(m: Monster, atk: Dictionary) -> Dictionary:
	return {uid = m.uid, damage = float(atk.damage), reach = 0.0, crushing = false, kd = false, name = atk.name, buildup = {},
		charge = false, shield_stops = atk.get("shield_stops", false), knock = 1.5, ranged = true}


## Lets the bolts fly until all are spent (at most `seconds`); the referee judges what they hit.
func _fly(bolts: Array, seconds := 4.0) -> void:
	var t := 0.0
	while t < seconds and bolts.any(func(b: Variant) -> bool: return is_instance_valid(b) and not b._done):
		await tree.physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
	auth.monsters._judge_incoming()


func _bolts_of(m: Monster, look: String) -> Array:
	return m.get_parent().get_children().filter(func(n: Node) -> bool: return n is RuneBolt and n.look == look and not n._done)


func test_their_moves() -> void:
	var fan := _attack("gearmaster", "Gear Fan")
	check_eq(fan.get("fan", []), [3, 5, 4], "the Gearmaster throws 3, 5, then 4 gears (F1083)")
	check(fan.get("bolt_look", "") == "roller" and float(fan.get("tell", 9.0)) <= 0.8 and float(fan.get("rest", 9.0)) <= 2.5, "quick throws (F1083)")
	check(float(fan.get("min_reach", 0.0)) >= 4.0 and fan.get("shield_stops", false), "from afar; a shield stops a gear")
	var roll := _attack("gearmaster", "Rolling Gear")
	check(roll.get("bolt_look", "") == "roller" and not roll.get("shield_stops", false), "his rolling gear: no shield stops it, jump it")
	check(not _attack("gearmaster", "Gear Staff Crack").is_empty(), "up close he still cracks his staff")
	var splash := _attack("smeltwarden", "Ladle Splash")
	check(float(splash.get("splash", 0.0)) >= 4.0, "the Smeltwarden's splash leaves puddles for a while (%.1f s)" % float(splash.get("splash", 0.0)))
	check(float(splash.get("tell", 0.0)) >= 1.2, "a long wind-up to see the ladle move and jump back (%.1f s)" % float(splash.get("tell", 0.0)))
	check(float(splash.get("reach", 0.0)) >= 4.0, "a wide sweep (%.1f m)" % float(splash.get("reach", 0.0)))
	check(not _attack("smeltwarden", "Ladle Crack").is_empty(), "up close he still cracks his ladle")


func test_their_own_looks() -> void:
	check_eq(MonsterModel.RIG_LOOKS.gearmaster, ["gearmaster"], "the Gearmaster wears his own body")
	check_eq(MonsterModel.RIG_LOOKS.smeltwarden, ["smeltwarden"], "the Smeltwarden wears his own body")
	for path in ["res://assets/models/creatures/gearmaster.glb", "res://assets/models/creatures/smeltwarden.glb",
			"res://assets/models/dungeon/gear_bolt.glb", "res://assets/models/dungeon/gear_roller.glb"]:
		check(load(path) is PackedScene, "%s loads" % path.get_file())
	var ladle := false
	var sw := (load("res://assets/models/creatures/smeltwarden.glb") as PackedScene).instantiate()
	for mi: MeshInstance3D in sw.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i)
			if mat != null and String(mat.resource_name).begins_with("glow_ladle"):
				ladle = true
	sw.free()
	check(ladle, "his ladle holds glowing metal (glow_ladle)")


func test_the_gear_fan_throws_three() -> void:
	var m := await _gearmaster_on_lane(7.0)
	check(m != null, "the Gearmaster stands 7 m away")
	if m == null:
		_teardown()
		return
	var atk := _attack("gearmaster", "Gear Fan")
	for n in [3, 5, 4]:
		ps.vitals.health = 100.0
		auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), _hit(m, atk))
		var bolts := _bolts_of(m, "roller")
		check_eq(bolts.size(), n, "%d gears roll along the floor (F1262)" % n)
		await _fly(bolts)
		check_eq(ps.vitals.health, 100.0 - float(atk.damage), "only one of the %d gears hits (the others fly wide)" % n)
	_teardown()


func test_jump_the_rolling_gear() -> void:
	var m := await _gearmaster_on_lane(6.0)
	check(m != null, "the Gearmaster stands 6 m away")
	if m == null:
		_teardown()
		return
	var atk := _attack("gearmaster", "Rolling Gear")
	auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), _hit(m, atk))
	var bolts := _bolts_of(m, "roller")
	check_eq(bolts.size(), 3, "three big gears roll (F1262)")
	if bolts.is_empty():
		_teardown()
		return
	check_near(bolts[0].global_position.y - player.global_position.y, RuneBolt.ROLL_HIGH, 0.01, "it starts at rolling height")
	await _fly(bolts)
	check_eq(ps.vitals.health, 100.0 - float(atk.damage), "standing still: it rolls over you")
	ps.vitals.health = 100.0
	var ground := player.global_position
	auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), _hit(m, atk))
	bolts = _bolts_of(m, "roller")
	player.global_position = ground + Vector3.UP * 1.4  # the top of a dwarf's jump
	await _fly(bolts)
	check_eq(ps.vitals.health, 100.0, "jumping: it rolls under you")
	_teardown()


func test_the_ladle_splash_leaves_burning_puddles() -> void:
	await _setup()
	var m := _boss("smeltwarden", 3.0)
	check(m != null, "the Smeltwarden stands 3 m away")
	if m == null:
		_teardown()
		return
	var spots: Array = auth.monsters.ladle_splash(m.uid, "Ladle Splash", 1)
	check(spots.size() >= 15 and spots.size() == MonsterManager.SPLASH_SPOTS.size(), "the hot metal lands in lots of puddles (%d, F1090)" % spots.size())
	var toward := (player.global_position - m.global_position) * Vector3(1, 0, 1)
	var far := 0.0
	for s: Vector3 in spots:
		var off := (s - m.global_position) * Vector3(1, 0, 1)
		far = maxf(far, off.length())
		check(off.length() > 1.2 and off.length() < 9.0 and off.angle_to(toward) < deg_to_rad(55.0), "a puddle in front of him, toward you")
	check(far > 7.5, "they spread far from him (%.1f m, F1090)" % far)
	await tree.process_frame
	var flames := 0
	for n in m.get_parent().get_children():
		for f in n.get_children():
			if f is MeshInstance3D and f.mesh != null and f.mesh == MonsterManager._flame_mesh:
				flames += 1
	check(flames >= spots.size() * MonsterManager.PUDDLE_FLAMES, "flames stand up out of every puddle, so you can see them (%d, F1265)" % flames)
	check(float(_attack("smeltwarden", "Ladle Splash").puddle_damage) >= 8.0, "the puddles hurt a lot (F1090)")
	var buildup: Dictionary = _attack("smeltwarden", "Ladle Splash").puddle_buildup
	player.global_position = spots[0]
	check_eq(auth.monsters.splash_burn_once(spots, 4.0, buildup), [1], "standing in a puddle burns")
	check(ps.vitals.health < 100.0, "it hurt (%.0f)" % ps.vitals.health)
	player.global_position = spots[0] + Vector3.UP * 1.0
	check_eq(auth.monsters.splash_burn_once(spots, 4.0, buildup), [], "jumping over it does not")
	player.global_position = m.global_position - toward.normalized() * 2.0
	check_eq(auth.monsters.splash_burn_once(spots, 4.0, buildup), [], "behind him is safe")
	_teardown()


func test_the_ladle_stays_steady_in_the_wind_up() -> void:
	await _setup()
	var m := _boss("smeltwarden", 3.0)
	if m == null:
		check(false, "no spot for the Smeltwarden")
		_teardown()
		return
	var ladle: StandardMaterial3D = null
	for g: StandardMaterial3D in m.model.get_meta("glow_mats", []):
		if String(g.resource_name).begins_with("glow_ladle"):
			ladle = g
	check(ladle != null, "his ladle's metal glows")
	if ladle == null:
		_teardown()
		return
	var base := float(ladle.get_meta("base_energy", 1.0))
	m.show_tell(0.6, "Ladle Splash")
	await tree.create_timer(0.5).timeout
	check_eq(float(ladle.get_meta("base_energy", 1.0)), base, "no flash before the splash")
	await tree.create_timer(0.3).timeout
	check_eq(float(ladle.get_meta("base_energy", 1.0)), base, "still steady after")
	_teardown()


# ---------------------------------------------------------------- the Master of the Works (F984 step 5, owner Dec 1)

func test_hammerfall_and_his_look() -> void:
	var hf := _attack("master_of_works", "Hammerfall")
	check(hf.has("leap") and float(hf.get("tell", 0.0)) >= 1.4 and float(hf.get("tell", 9.0)) <= 1.8, "Hammerfall: a quick crouch, then a leap (%.1f s, F1094)" % float(hf.get("tell", 0.0)))
	check(int(hf.get("shocks", 1)) == 3 and float(hf.get("shock_buildup", {}).get("burn", 0.0)) > 0.0, "3 shock rings per leap, and they burn (F1094)")
	var ring_burn := float(hf.get("shock_buildup", {}).get("burn", 0.0))
	check(ring_burn < Ailments.FULL and ring_burn * 2.0 >= Ailments.FULL, "two rings set you burning, one doesn't (F1112)")
	check(float(hf.get("min_reach", 0.0)) >= 3.0 and float(hf.reach) >= 12.0, "he leaps at you from afar")
	check(float(hf.get("shock", 0.0)) >= 8.0 and int(hf.get("stones", 0)) == 5, "a shock ring and 5 falling stones")
	check_eq(float(hf.get("daze_after", 0.0)), 3.0, "then he is stuck 3 s")
	check(float(hf.get("rest", 0.0)) >= 10.0, "not too often")
	check_eq(MonsterModel.RIG_LOOKS.master_of_works, ["master_of_works"], "he wears his own body")
	var glow := false
	var body := (load("res://assets/models/creatures/master_of_works.glb") as PackedScene).instantiate()
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i)
			if mat != null and String(mat.resource_name).begins_with("glow_hammer"):
				glow = true
	body.free()
	check(glow, "his hammer has a glowing seam (glow_hammer)")
	var at := Vector3(0, 5, 0)
	check(MonsterManager.shock_catches(at, at + Vector3(4.1, 0, 0), true, 4.0), "the ring knocks feet on the floor at its edge")
	check(not MonsterManager.shock_catches(at, at + Vector3(4.1, 0, 0), false, 4.0), "a jumping dwarf lets it pass under him")
	check(not MonsterManager.shock_catches(at, at + Vector3(4.1, 1.5, 0), true, 4.0), "high over it is safe")
	check(not MonsterManager.shock_catches(at, at + Vector3(6.0, 0, 0), true, 4.0), "not where the ring isn't yet")
	check(MonsterManager.stone_catches(at, at + Vector3(0.6, 0, 0.3)), "a stone hits in its shadow")
	check(not MonsterManager.stone_catches(at, at + Vector3(2.0, 0, 0)), "out of the shadow is safe")


func test_he_leaps_to_where_you_stood() -> void:
	await _setup()
	var m := _boss("master_of_works", 8.0)
	check(m != null, "the Master stands 8 m away")
	if m == null:
		_teardown()
		return
	var atk := _attack("master_of_works", "Hammerfall")
	var spot := m.leap_spot(atk, player)
	check(Vector2(spot.x - player.global_position.x, spot.z - player.global_position.z).length() < 0.1, "he aims where you stand")
	m._attack = atk
	m._leap_to = spot
	m.state = Monster.State.ATTACK
	m._timer = float(atk.tell)
	var dt := 1.0 / Engine.physics_ticks_per_second
	var start := m.global_position
	while m._timer > float(atk.leap):  # the crouch: he stays put
		m._leap_step(dt)
		m._timer -= dt
		await tree.physics_frame
	check(m.global_position.distance_to(start) < 0.5, "he stays put while he crouches")
	while m._timer > 0.0:
		m._leap_step(dt)
		m._timer -= dt
		await tree.physics_frame
	var off := (m.global_position - spot) * Vector3(1, 0, 1)
	check(off.length() < 1.6, "he lands on the spot (%.1f m off)" % off.length())
	_teardown()


func test_his_landing_ring_and_stones() -> void:
	await _setup()
	var m := _boss("master_of_works", 6.0)
	if m == null:
		check(false, "no spot for the Master")
		_teardown()
		return
	var mm := auth.monsters
	player.global_position = m.global_position + Vector3(0.8, 0.0, 0.0)
	var res: Dictionary = mm.hammer_land(m.uid, "Hammerfall", [], 24.0)
	check(res.get("landed", false) and res.get("hit", false), "landing on you hits")
	mm._judge_incoming()
	var hp := float(ps.vitals.health)
	check(hp < 100.0, "it hurt (%.0f)" % hp)
	check(m.state == Monster.State.STUNNED and m.stun.stunned_left > 2.5, "then he is stuck (%.1f s)" % m.stun.stunned_left)
	await tree.create_timer(2.4).timeout  # (his 2nd and 3rd rings roll past first, F1094)
	mm._judge_incoming()
	hp = float(ps.vitals.health)
	# The shock ring rolls out: feet on the floor 4 m away are knocked flat.
	var at := m.global_position
	var to := (player.global_position - at) * Vector3(1, 0, 1)
	player.global_position = at + to.normalized() * 4.0
	var ring := {uid = m.uid, damage = 10.0, reach = 0.0, crushing = false, kd = false, name = "Shock Ring", buildup = {},
		charge = false, shield_stops = false, knock = 1.0, ranged = true, wave = true}
	mm._shock_ring(m.get_parent(), at, 8.0, ring)
	await tree.create_timer(0.8).timeout
	mm._judge_incoming()
	check(float(ps.vitals.health) < hp, "the shock ring caught you on the floor")
	ps.vitals.ailments.clear()  # (two rings set you burning now, F1112: put it out so the burn doesn't count below)
	hp = float(ps.vitals.health)
	# A stone: its shadow shows first, then it hits whoever stays in it.
	var stone := ring.duplicate()
	stone.name = "Falling Stone"
	stone.wave = false
	mm._one_stone(m.get_parent(), player.global_position, 0.0, stone)
	await tree.create_timer(0.5).timeout
	mm._judge_incoming()
	check_eq(float(ps.vitals.health), hp, "the shadow warns before the stone lands")
	await tree.create_timer(0.7).timeout
	mm._judge_incoming()
	check(float(ps.vitals.health) < hp, "staying in the shadow, the stone hits")
	_teardown()


## F1094 (owner, Dec 2): each leap sends 3 shock rings (jump each), a ring that catches you burns, and under half
## health he rages: slam after slam, each with its own ring.
func test_three_burning_rings_and_his_rage() -> void:
	await _setup()
	var m := _boss("master_of_works", 6.0)
	if m == null:
		check(false, "no spot for the Master")
		_teardown()
		return
	var mm := auth.monsters
	var rings := func() -> int:
		return m.get_parent().get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D and n.mesh != null and n.mesh == MonsterManager._crack_mesh).size()
	var before: int = rings.call()
	var at := m.global_position
	var to := (player.global_position - at) * Vector3(1, 0, 1)
	player.global_position = at + to.normalized() * 3.0
	mm.hammer_land(m.uid, "Hammerfall", [], 24.0)
	await tree.create_timer(1.7).timeout
	check_eq(rings.call() - before, 3, "three rings roll out")
	mm._judge_incoming()
	check(ps.vitals.ailments.buildup.burn > 0.0 or ps.vitals.ailments.has("burn"), "a ring that catches you burns")
	await tree.create_timer(1.5).timeout
	m.stun.stunned_left = 0.0
	m.stun.value = 0.0
	m.state = Monster.State.CHASE
	var names := func() -> Array:
		return m.attack_options().map(func(a: Dictionary) -> String: return a.name)
	check(not "Rage Slams" in names.call(), "no rage at full health")
	m.hp = m.max_hp() * 0.4
	check("Rage Slams" in names.call(), "under half health he rages")
	check_eq(m._pick_attack(3.0, mm).get("name", ""), "Rage Slams", "and his slams come first")
	var slams := 1
	var f: Dictionary = _attack("master_of_works", "Rage Slams")
	while f.has("follow"):
		f = f.follow
		slams += 1
	check(slams >= 4, "slam after slam (%d)" % slams)
	before = rings.call()
	var hit := {uid = m.uid, damage = 10.0, reach = 0.0, crushing = false, kd = true, name = "Rage Slams", buildup = {burn = 25.0},
		charge = false, shield_stops = false, knock = 1.0, ranged = true, wave = true}
	for k in 40:  # (he may still be getting up from the daze after his Hammerfall)
		if m.rig == null or not m.rig.knocked_down:
			break
		await tree.create_timer(0.25).timeout
	before = rings.call()
	check(mm.rage_slam(m.uid, 10.0, hit), "a slam lands")
	check_eq(rings.call() - before, 1, "each slam sends its own ring")
	_teardown()


## F1094 (owner, Dec 2: "after his spin he stays red and still hurts you"): the spin's next turns keep spinning (the
## body jumps straight back into the whirl) instead of starting the whole move again from its red wind-up.
func test_his_spin_keeps_spinning() -> void:
	await _setup()
	var m := _boss("master_of_works", 2.0)
	if m == null or not (m.rig is CreatureRig):
		check(false, "no Master with a body")
		_teardown()
		return
	var sweep := _attack("master_of_works", "Hammer Sweep")
	check(sweep.follow.has("whirl_speed"), "the next turns are whirl turns")
	m.rig._busy = 0.0
	m.rig._busy_kind = ""
	m.show_tell(0.9, "Hammer Sweep", player, true)
	check(m.rig.ap.current_animation_position >= CreatureRig.WHIRL.x - 0.05, "a next turn starts in the spinning part (%.2f s in)" % m.rig.ap.current_animation_position)
	for mesh in m.model.find_children("*", "MeshInstance3D", true, false):
		check(mesh.material_overlay == null, "the spin has no red warning outline")
	_teardown()
