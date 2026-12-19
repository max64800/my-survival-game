extends TestCase
## The Iron King as Cinderhold's real boss (F988 step 3, owner Dec 4): he sits on his iron throne like a statue,
## rises when you come within 12 m (the braziers by his throne light green), walks down the steps and fights with
## his own brain (F981). +60% health per extra player; beaten he breaks into ghost dots and the Keeper's Heartstone
## falls on the floor (make the Keeper's Pickaxe from it at the Anvil).

var world: World
var auth: GameAuthority
var player: Node3D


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
	player = Node3D.new()
	root.add_child(player)
	player.global_position = world.maker.cavern_spawn
	var viewer := VoxelViewer.new()
	viewer.view_distance = 48
	viewer.requires_visuals = false
	player.add_child(viewer)
	auth.add_player(1, player)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 8, Vector3.ONE * 16)):
			break
		await tree.physics_frame


func _teardown() -> void:
	for mi: MeshInstance3D in auth.get_parent().find_children("*", "MeshInstance3D", true, false):
		mi.material_override = null
		mi.material_overlay = null
	auth.get_parent().queue_free()


func _spawn(offset: Vector3) -> Monster:
	var uid: int = auth.monsters._next_uid
	var p := world.maker.find_floor(player.global_position.x + offset.x, player.global_position.z + offset.z, player.global_position.y + 2.0)
	auth.monsters._ev_spawn(uid, "iron_king", p + Vector3.UP * 0.3, false, 0, "")
	return auth.monsters.get_monster(uid)


func test_more_players_more_health_and_harder_to_stun() -> void:
	check_eq(Monsters.party_share("iron_king", false), 0.6, "+60% per extra player (owner Dec 4)")
	check(absf(Monsters.max_hp("iron_king", false, "", 1) - 900.0) < 0.1, "900 health alone")
	check(absf(Monsters.max_hp("iron_king", false, "", 2) - 1440.0) < 0.1, "1440 with two players")
	check(absf(Monsters.max_hp("iron_king", false, "", 4) - 2520.0) < 0.1, "2520 with four players")
	var d: Dictionary = Monsters.LIST.iron_king
	check(d.get("boss", false) and d.get("iron_brain", false) and d.get("statue", false), "a boss with his own brain, on his throne")
	check(is_equal_approx(float(d.rise_near), 12.0), "he rises when you come within 12 m")


func test_the_heartstone_and_the_keepers_pickaxe() -> void:
	check(Items.DATA.has("keeper_heartstone"), "the Keeper's Heartstone is an item")
	check(Items.DATA.has("pickaxe_keeper"), "the Keeper's Pickaxe is an item")
	check(Items.DATA.get("pickaxe_keeper", {}).get("kind", "") == "pickaxe", "...a pickaxe")
	check(int(Items.DATA.get("pickaxe_keeper", {}).get("power", 0)) > int(Items.DATA.pickaxe_copper.get("power", 0)), "stronger than the copper one")
	var r: Dictionary = Recipes.LIST.get("pickaxe_keeper", {})
	check(r.get("station", "") == "anvil", "made at the Anvil")
	check(r.get("inputs", {}) == {pickaxe_copper = 1, keeper_heartstone = 1}, "from a Copper Pickaxe and the Heartstone")
	check(FileAccess.file_exists("res://assets/icons/pickaxe_keeper.png"), "it has its own icon")
	check(ResourceLoader.exists("res://assets/models/items/pickaxe_keeper.glb"), "and its own model")
	var heart := false
	for dr: Array in Monsters.LIST.iron_king.drops:
		heart = heart or (dr[0] == "keeper_heartstone" and float(dr[2]) >= 1.0)
	check(heart, "he always drops the Heartstone")


func test_his_throne_stands_behind_him_where_his_rig_sits_him() -> void:
	check(ResourceLoader.exists("res://assets/models/dungeon/iron_throne.glb"), "the throne model is there")
	check(DungeonBuild.BOXES.has("dungeon/iron_throne.glb"), "you bump into the throne and stand on its steps")
	var f := FileAccess.open("res://blueprints/dungeons/cinderhold_foundry.json", FileAccess.READ)
	var plan: Dictionary = JSON.parse_string(f.get_as_text())
	var throne := []
	var king := []
	for p: Dictionary in plan.get("props", []):
		if p.get("model", "") == "dungeon/iron_throne.glb":
			throne = p.pos
			check(is_equal_approx(float(p.yaw), 180.0), "the throne faces the door")
	for c: Dictionary in plan.get("creatures", []):
		if c.get("kind", "") == "iron_king":
			king = c.pos
	check(not throne.is_empty() and not king.is_empty(), "the Throne Hall has his throne and him")
	if throne.is_empty() or king.is_empty():
		return
	# (the throne faces the door like him; its seat is 0.5 m behind the dais's middle: tools/asset_forge/builds/iron_throne.py)
	var gap := Vector2(float(throne[0]) - float(king[0]), float(throne[2]) - float(king[2])).length() + 0.5
	check(absf(gap - IronKingRig.SEAT_BACK) < 0.15, "his seat is where his rig sits him (%.2f m behind his feet)" % gap)


func test_he_sits_on_his_throne_then_rises_and_walks_down() -> void:
	await _setup()
	var m := _spawn(Vector3(18, 0, 0))
	check(m != null, "the Iron King appears")
	if m == null:
		_teardown()
		return
	var rig := m.rig as IronKingRig
	check(rig != null, "with his own rig")
	if rig == null:
		_teardown()
		return
	check_eq(m.state, Monster.State.SLEEP, "he starts asleep on his throne")
	await tree.create_timer(0.4).timeout
	check(rig.lying and not rig.waking(), "seated, stock still")
	var seat := IronKingRig.seat_spot(m.model.global_position, m.model.global_rotation.y)
	check(rig.king.global_position.distance_to(seat) < 0.05, "up on his seat, behind and above his body")
	check(rig.braziers.is_empty(), "the braziers are cold")
	for i in 10:
		m.think(0.1, auth.monsters)
	check_eq(m.state, Monster.State.SLEEP, "18 m away: he stays seated")
	m.global_position = player.global_position + Vector3(8.0, 0.3, 0)
	for i in 4:
		m.think(0.1, auth.monsters)
	check(m.state != Monster.State.SLEEP, "8 m away: he wakes")
	check(rig.waking(), "he starts rising")
	check_eq(rig.braziers.size(), 2, "both braziers light up")
	if rig.braziers.size() == 2:
		check(rig.braziers[0].light_color == IronKing.GLOW, "green, like his eyes")
	var foot := m.model.global_position
	await tree.create_timer(IronKingRig.WAKE + 0.4).timeout
	check(not rig.waking(), "then he is up and fighting")
	check(rig.king.global_position.distance_to(m.model.global_position) < 1.0, "down the steps at his body (%.2f m)" % rig.king.global_position.distance_to(m.model.global_position))
	check(foot.distance_to(m.model.global_position) < 6.0, "(his body stayed put while he rose)")
	_teardown()


func test_his_blows_tell_you_what_saves_you() -> void:
	var mgr := MonsterManager.new()
	var slam := mgr.king_blow(7, {what = "slam"})
	check(slam.king and slam.ranged, "his own blow: his weapon's real hit box decides who it touches")
	check(slam.crushing and not slam.wave, "the Hammer Slam: only a shield stops it")
	var charge := mgr.king_blow(7, {what = "charge"})
	check(charge.charge and charge.wave and charge.kd, "the Shield Charge: roll away, it knocks you down")
	var bash := mgr.king_blow(7, {what = "bash"})
	check(not bash.crushing and not bash.wave, "the Shield Bash: any parry works")
	check(slam.damage > 0 and charge.damage > 0, "they hurt")
	mgr.free()


func test_his_fire_rings_burn_only_who_stands_in_them() -> void:
	await _setup()
	var hp0: float = auth.players[1].vitals.health
	var at := player.global_position
	check_eq(auth.monsters.king_ring_burn_once(at), [1], "you stand in the ring: it burns you")
	check(auth.players[1].vitals.health < hp0, "you lose health (%.1f -> %.1f)" % [hp0, auth.players[1].vitals.health])
	var hp1: float = auth.players[1].vitals.health
	check(auth.monsters.king_ring_burn_once(at + Vector3(IronKingBrain.RING_RADIUS + 0.6, 0, 0)).is_empty(), "outside the ring: nothing")
	check(is_equal_approx(auth.players[1].vitals.health, hp1), "and you keep your health")
	_teardown()


func test_out_of_a_dungeon_his_moves_go_where_they_were_sent() -> void:
	var m := Monster.new()
	var o := {what = "phase", to = Vector3(5, 0, 5), yaw = 0.0}
	check_eq(m.king_in_room(o, Vector3.ZERO), o, "no hall to keep him in: the order is unchanged")
	m.free()


func test_beaten_he_fades_and_the_heartstone_falls() -> void:
	await _setup()
	var m := _spawn(Vector3(6, 0, 0))
	check(m != null, "the Iron King appears")
	if m == null:
		_teardown()
		return
	await tree.create_timer(0.4).timeout
	var rig := m.rig as IronKingRig
	var statues := auth.monsters.statues.size()
	auth.monsters._kill(m, 1)
	await tree.create_timer(0.3).timeout
	check(rig.dead, "he is beaten")
	check_eq(auth.monsters.statues.size(), statues, "no stone body (he is a ghost)")
	var heart := false
	for d in auth.drops_root.get_children():
		heart = heart or String(d.get("item_id")) == "keeper_heartstone"
	check(heart, "the Keeper's Heartstone falls on the floor where he was")
	var t0 := Time.get_ticks_msec()
	while is_instance_valid(m) and Time.get_ticks_msec() - t0 < 12000:
		await tree.process_frame
	check(not is_instance_valid(m), "his ghost dots drift up and he is gone")
	check(Time.get_ticks_msec() - t0 > (IronKingRig.DIE_STAGGER + IronKingRig.DIE_FADE - 0.5) * 1000.0, "...after he staggers and fades (%.1f s)" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_teardown()


## F1301: retain the clearance check while learning the swing from movement alone.
func test_his_fists_stay_out_of_his_chest() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	var king := IronKing.new()
	root.add_child(king)
	for i in 30:
		await tree.process_frame
	var brain := IronKingBrain.new()
	brain.phase = IronKingBrain.Phase.AXE
	for what: String in ["chop", "spin"]:
		king.play(brain.order(what, king.global_position, king.global_position + Vector3(0, 0, -2.0)))
		var worst := 0.0
		var at := ""
		var t := 0.0
		while king.busy > 0.0 and t < 8.0:
			await tree.process_frame
			t += tree.root.get_process_delta_time()
			if king.stage in [IronKing.Stage.WINDUP, IronKing.Stage.HOLD]:
				for f: Vector3 in king.arms.fists:
					if f.y < IronKingArms.CHEST_UP and f.y > -IronKingArms.CHEST_DOWN:
						var dep := minf(IronKingArms.HAFT_FRONT - f.z, IronKingArms.CHEST_HALF - absf(f.x))
						if dep > worst:
							worst = dep
							at = "fist %s, stage %d, %.2f s left" % [f, king.stage, king._left]
		check(worst < 0.03, "%s: winding up, his fists stay out of his chest (worst %.1f cm in: %s)" % [what, worst * 100.0, at])
	root.queue_free()


## F745: the meter and its growth ceiling use the same party size at spawn.
func test_party_boss_stun_growth() -> void:
	var host := GameAuthority.new()
	tree.root.add_child(host)
	var counts := {}
	for size in range(1, 5):
		var body := Node3D.new()
		host.add_child(body)
		host.add_player(size, body)
		var count := 0
		for kind in Monsters.LIST:
			var data := Monsters.info(kind)
			if not data.get("boss", false):
				continue
			count += 1
			var mob := Monster.new()
			mob.setup(1, kind, false, Vector3.ZERO)
			var label := "%s with %d players" % [kind, size]
			if data.get("ghost", false) or data.get("no_stun", false):
				check(not mob.stun.add(100000.0), "immune " + label)
			else:
				var share := 0.6 if kind == "iron_king" else 0.75
				var base := float(data.stun) * (1.0 + share * (size - 1))
				check_near(mob.stun.max_value, base, 0.01, "initial " + label)
				for hit in 3:
					check(mob.stun.add(mob.stun.max_value), "stun " + label)
					mob.stun.tick(mob.stun.stun_time)
					check(not mob.stun.add(base * 5.0), "no stun during recovery " + label)
					mob.stun.tick(mob.stun.immune_time())
				check_near(mob.stun.max_value, base * StunMeter.GROW_CAP, 0.01, "cap " + label)
			mob.free()
		counts[size] = count
		check(count > 0, "checked bosses")
	print("Bosses checked by party size: ", counts)
	host.free()


func test_king_uses_his_own_weapons_after_swaps() -> void:
	var king := IronKing.new()
	tree.root.add_child(king)
	for phase in ["shield", "axe", "sword", "shield", "shield"]:
		king.arm(phase)
		await tree.process_frame
		await tree.process_frame
		var weapon := king.held_model()
		check(weapon != null, "visible weapon for " + phase)
		if weapon:
			check(weapon.scene_file_path.ends_with("/%s.glb" % IronKing.ARMS[phase][2]), "correct weapon for " + phase)
			check(king.dm.dwarf_rig.grip.is_ancestor_of(weapon), "weapon follows the hand")
	king.queue_free()
