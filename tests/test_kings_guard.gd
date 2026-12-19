extends TestCase
## The King's Guard (F985). Round 8 (owner, Nov 30): "the capes and beards should fly a little, swinging as they
## move", on every guard; guard 4's cape was glued flat to his back.


## Every guard's cape has its own swing bones, carried by his back (never his legs: round 5), and it swings when he
## moves; his beard rides the dwarf's swinging braid bones.
func test_capes_and_beards_swing() -> void:
	for g in [1, 4]:
		var holder := Node3D.new()
		tree.root.add_child(holder)
		var kg := KingsGuard.new(g)
		holder.add_child(kg)
		for i in 3:
			await tree.process_frame
		var rig := kg.dm.dwarf_rig
		check(kg.cape != null, "guard %d's cape swings (CapeSwing on his skeleton)" % g)
		if kg.cape == null:
			holder.free()
			continue
		check(kg.cape._chains.size() == 5, "guard %d: 5 chains down his cape (%d)" % [g, kg.cape._chains.size()])
		var legs := 0
		for ch: Dictionary in kg.cape._chains:
			check(ch.kind == HairSwing.KINDS.cape, "a cape chain swings as a cape")
			check(not (ch.under as Array).is_empty(), "each cape joint rides his back under it")
			for spot: Dictionary in ch.under:
				for b: int in spot.weights:
					if rig.skeleton.get_bone_name(b).begins_with("thigh") or rig.skeleton.get_bone_name(b).begins_with("calf"):
						legs += 1
		check(legs == 0, "guard %d's cape is never carried by his legs (round 5: it stuck to his leg)" % g)
		var cloak: MeshInstance3D = null
		var beard: MeshInstance3D = null
		for mi: MeshInstance3D in rig.skeleton.find_children("armor_chest_cloak*", "MeshInstance3D", false, false):
			cloak = mi
		for mi: MeshInstance3D in rig.skeleton.find_children("armor_head_beard*", "MeshInstance3D", false, false):
			if not String(mi.name).contains("ring"):
				beard = mi
		check(cloak != null and _binds(cloak, "cloth_cape_"), "guard %d's cloak is bound to its cape bones" % g)
		check(beard != null and _binds(beard, "hair_braid_"), "guard %d's beard is bound to the swinging braid bones" % g)
		var lift := 0.0
		var t := 0.0
		while t < 1.4:  # (run forward at his running speed for 0.7 s, then stop; by real time: headless frames are short)
			await tree.process_frame
			var dt := kg.get_process_delta_time()
			holder.position.z -= Dwarf.RUN_SPEED * dt if t < 0.7 else 0.0
			t += dt
			for ch: Dictionary in kg.cape._chains:
				if not (ch.was as Array).is_empty():
					lift = maxf(lift, ((ch.p as Array)[-1] as Vector3).distance_to((ch.was as Array)[-1]))
		check(kg.cape.biggest_swing > 3.0, "guard %d's cape swings when he moves (%.1f degrees)" % [g, kg.cape.biggest_swing])
		check(lift > 0.02 and lift < 0.3, "guard %d's hem flies a little, not wildly (%.1f cm)" % [g, lift * 100.0])
		check(kg.cape.biggest_fold <= HairSwing.KINDS.cape.bend + 8.0, "guard %d's cape never folds over (%.1f degrees)" % [g, kg.cape.biggest_fold])
		holder.free()


func _binds(mi: MeshInstance3D, prefix: String) -> bool:
	if mi.skin == null:
		return false
	for b in mi.skin.get_bind_count():
		if String(mi.skin.get_bind_name(b)).begins_with(prefix):
			return true
	return false


# --- F985 step 2 (Nov 30): the guards as dungeon enemies: old armour on display that wakes when you come near ---

var world: World
var auth: GameAuthority
var player: Node3D

const KINDS := ["kings_guard_1", "kings_guard_2", "kings_guard_3", "kings_guard_4"]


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
		mi.material_override = null  # (as test_ghost does: else the dummy renderer's error lands in the next test)
		mi.material_overlay = null
	auth.get_parent().queue_free()


func _spawn(kind: String, offset: Vector3) -> Monster:
	var uid: int = auth.monsters._next_uid
	var p := world.maker.find_floor(player.global_position.x + offset.x, player.global_position.z + offset.z, player.global_position.y + 2.0)
	auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, false, 0, "")
	return auth.monsters.get_monster(uid)


func test_four_guard_kinds_a_bit_tougher_than_a_skeleton() -> void:
	for kind in KINDS:
		check(Monsters.LIST.has(kind), "%s is in the creature list" % kind)
		if not Monsters.LIST.has(kind):
			continue
		var d: Dictionary = Monsters.LIST[kind]
		check(d.shape == "kings_guard" and d.get("statue", false) and d.get("rises", false), "%s stands as a statue that wakes" % kind)
		check(d.hp >= 240 and d.hp <= 320, "%s is a lot stronger than a skeleton (F1057), not a boss (%d hp)" % [kind, d.hp])
		check(not d.get("boss", false), "%s is no boss (you can fight a few at once)" % kind)
		var scrap := false
		for dr: Array in d.drops:
			scrap = scrap or dr[0] == "copper_scrap"
		check(scrap, "%s drops copper scrap" % kind)


func test_copper_scrap_is_an_item_you_can_smelt() -> void:
	check(Items.DATA.has("copper_scrap"), "Copper Scrap is an item")
	check(FileAccess.file_exists("res://assets/icons/copper_scrap.png"), "it has its own icon")
	check(ResourceLoader.exists("res://assets/models/items/copper_scrap.glb"), "and its own model")
	var r: Dictionary = Recipes.LIST.get("copper_from_guard_scrap", {})
	check(r.get("output", "") == "copper_ingot" and r.get("station", "") == "smelter", "the smelter melts it into copper")


func test_he_wears_his_own_looks_and_moves() -> void:
	for kind in KINDS:
		var model := MonsterModel.build("kings_guard", Color.WHITE, 1.0, false, kind, 1)
		tree.root.add_child(model)
		var rig := CreatureRig.find(model)
		check(rig is KingsGuardRig, "%s moves by his own rig" % kind)
		if rig is KingsGuardRig:
			check((rig as KingsGuardRig).guard == Monsters.LIST[kind].guard, "%s is guard %d" % [kind, Monsters.LIST[kind].guard])
		model.free()


func test_a_statue_until_you_come_near_then_he_wakes() -> void:
	await _setup()
	var m := _spawn("kings_guard_2", Vector3(12, 0, 0))
	check(m != null, "a guard appears")
	if m == null:
		_teardown()
		return
	var rig := m.rig as KingsGuardRig
	check(rig != null, "with his King's Guard rig")
	check_eq(m.state, Monster.State.SLEEP, "he starts as a statue")
	await tree.create_timer(0.5).timeout
	check(rig.dm.process_mode == Node.PROCESS_MODE_DISABLED, "stock still: his rig stops moving")
	for i in 10:
		m.think(0.1, auth.monsters)
	check_eq(m.state, Monster.State.SLEEP, "12 m away: he stays still")
	m.global_position = player.global_position + Vector3(3.5, 0.3, 0)
	for i in 4:
		m.think(0.1, auth.monsters)
	check_eq(m.state, Monster.State.ALERT, "3.5 m away: he wakes")
	check(not rig.lying and rig.dust_puffs == 1, "dust shakes off him as he creaks awake")
	await tree.create_timer(KingsGuardRig.SHUDDER + 0.3).timeout
	check(rig.dm.process_mode != Node.PROCESS_MODE_DISABLED, "after the shudder he moves again")
	for i in 15:  # (1.5 s: in this test nothing moves him, and a dungeon creature stuck 3 s gives up)
		m.think(0.1, auth.monsters)
	check(m.state in [Monster.State.CHASE, Monster.State.ATTACK, Monster.State.RECOVER], "then he comes at you (state %d)" % m.state)
	_teardown()


func test_he_swings_his_own_moves() -> void:
	var model := MonsterModel.build("kings_guard", Color.WHITE, 1.0, false, "kings_guard_3", 1)
	tree.root.add_child(model)
	for i in 3:
		await tree.process_frame
	var rig := CreatureRig.find(model) as KingsGuardRig
	check(rig != null, "he has his rig")
	if rig:
		rig.attack("kg_light_0", 1.0)
		check(rig._busy_kind == "attack" and rig.shield_lowered(), "busy swinging")
		await tree.create_timer(0.6).timeout
		check(rig.dm.swinging, "his swing plays")
	model.free()


func test_beaten_he_falls_and_turns_to_stone_with_his_scrap() -> void:
	# F1052 (owner, Dec 2): he stood still when beaten; now he topples over and turns to stone like a skeleton,
	# and the copper scrap is in his stone body (mine it).
	await _setup()
	var m := _spawn("kings_guard_1", Vector3(4, 0, 2))
	check(m != null, "a guard appears")
	if m == null:
		_teardown()
		return
	m.show_rise()
	await tree.create_timer(Monster.RISE_TIME + 0.3).timeout
	var at := m.global_position
	var before := auth.drops_root.get_child_count()
	seed(3)
	auth.monsters._kill(m, 1)
	await tree.create_timer(KingsGuardRig.FALL_TIME + 0.3).timeout
	check(auth.drops_root.get_child_count() == before, "nothing falls loose")
	var scrap := false
	for id in auth.monsters.statues:
		var st: Dictionary = auth.monsters.statues[id]
		if st.kind == "kings_guard_1":
			for it in st.loot:
				scrap = scrap or it[0] == "copper_scrap"
	check(scrap, "his stone body holds the copper scrap")
	# F1106 (owner, Dec 2: "they fall stiff like stone"): his body goes loose and crumples; his hips end up low on
	# the floor, and the stone only starts once he lies still.
	var lying := false
	for id in Statue.nodes:
		var c: Node3D = Statue.nodes[id]
		if is_instance_valid(c) and c.global_position.distance_to(at) < 2.5:
			lying = lying or Statue._hips(c, Vector3.UP * 9.0).y - at.y < 0.45
			check(c.has_meta("statue"), "the stone has started once he lies still")
	check(lying, "he lies on the floor (crumpled), not standing")
	# F1235 (owner, Dec 8: "he turns into a grey blob when he dies"): moving his body into its corpse freed every
	# piece of his armour (they went with their holder leaving the scene), leaving his bare dried body.
	var armour := 0
	for id in Statue.nodes:
		var c: Node3D = Statue.nodes[id]
		if is_instance_valid(c) and c.global_position.distance_to(at) < 2.5:
			for mi: MeshInstance3D in c.find_children("armor_*", "MeshInstance3D", true, false):
				armour += 1 if mi.is_visible_in_tree() else 0
	check(armour >= 4, "his stone body still wears his armour (%d armour pieces)" % armour)
	# F1278: he fell with the player's death fall; F1288 (owner, Dec 8: "dead guards keep moving after they turn to
	# stone"): lying there, his whole body has stopped.
	for id in Statue.nodes:
		var c: Node3D = Statue.nodes[id]
		if is_instance_valid(c) and c.global_position.distance_to(at) < 2.5:
			for g: KingsGuard in c.find_children("*", "KingsGuard", true, false):
				check(not g.can_process(), "his body stops moving once he lies still")
				check(c.find_children("*", "DwarfRagdoll", true, false).is_empty(), "no loose rag-doll body")
	_teardown()


## F1205 🔁 (owner, Dec 8, Cinderhold: "they should fall down like the player does"): stunned, he plays the player's
## stun fall once and lies (no repeated hurt move: F1237), then the player's get-up move when the stun ends.
func test_stunned_he_falls_like_the_player_then_gets_up() -> void:
	var model := MonsterModel.build("kings_guard", Color.WHITE, 1.0, false, "kings_guard_2", 1)
	tree.root.add_child(model)
	for i in 3:
		await tree.process_frame
	var rig := CreatureRig.find(model) as KingsGuardRig
	check(rig != null, "he has his rig")
	if rig:
		var plays := []
		rig.dm.reacted.connect(func(what: String, _d: float) -> void: plays.append(what))
		rig.knock_down()
		for i in 40:  # (4 s stunned)
			rig.step(0.1, 0.0, 0.0, true, false)
		check_eq(plays.count("stun_fall"), 1, "the player's stun fall plays once")
		check(plays.count("hit") == 0 and plays.count("stunned") == 0, "no hurt move or stagger with no hit")
		check(rig.dm.stun_hold > 4.0, "he may lie for the whole stun (%.1f s)" % rig.dm.stun_hold)
		rig.get_up()
		check_eq(plays.count("get_up"), 1, "the player's get-up move plays")
		check(rig.dm.rotation.z == 0.0, "upright again once he gets up")
	model.free()


## Dungeons 10 and 11: a few guards in the big rooms and halls (owner, Nov 30), every one in a room, standing
## clear of stairs and doorways (so none blocks the way: placement rule). F1305 (Dec 10): the guards there became
## Chain Wardens and Forge Golems; they keep the same rule.
func test_guards_stand_in_dungeons_10_and_11_off_the_ways() -> void:
	for id in ["emberdeep", "hammerfall"]:
		var plan := DungeonBuild.load_plan(id)
		var ways: Array = plan.pieces.filter(func(p): return String(p.id) in ["stairs", "doorway"])
		var kinds := {}
		var count := 0
		for c in plan.creatures:
			if not String(c.kind) in ["chain_warden", "forge_golem"]:
				continue
			count += 1
			kinds[c.kind] = true
			var near := 99.0
			for p in ways:
				if absf(float(p.pos[1]) - float(c.pos[1])) < 3.0:
					near = minf(near, Vector2(p.pos[0], p.pos[2]).distance_to(Vector2(c.pos[0], c.pos[2])))
			check(near > 3.0, "%s's %s at %s stands clear of stairs and doorways (%.1f m)" % [id, c.kind, c.pos, near])
		check(count >= 3 and count <= 8, "%s has a few guards (%d)" % [id, count])
		check(kinds.size() >= 2, "%s mixes the guards (%d kinds)" % [id, kinds.size()])


## F1102 (owner, Dec 2: "the game freezes for a couple of seconds every time you go into another room"): a second
## guard of the same kind reuses the first one's fitted body (the balls, the hair on his shirt, the fist's keep-out
## balls) instead of working them out again, and gets exactly the same answer.
func test_a_second_guard_reuses_the_first_ones_fit() -> void:
	# (one after the other: two guards side by side make the test's stand-in renderer complain about a null
	# material when freed, with or without this memo)
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var a := KingsGuard.new(3)
	holder.add_child(a)
	for i in 3:
		await tree.process_frame
	var first: Array = a.dm.dwarf_rig.fist._shapes.duplicate(true)
	var first_ref: Array = a.dm.dwarf_rig.fist._shapes
	holder.remove_child(a)
	a.free()
	var hits := DwarfRig.memo_hits
	var fist_hits := DwarfFist.shape_memo_hits
	var t := Time.get_ticks_usec()
	var b := KingsGuard.new(3)
	holder.add_child(b)
	for i in 3:
		await tree.process_frame
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	var mine: Array = b.dm.dwarf_rig.fist._shapes
	check(DwarfRig.memo_hits > hits, "the second guard's body fit came from the memo (%d hits)" % (DwarfRig.memo_hits - hits))
	check(DwarfFist.shape_memo_hits > fist_hits, "the second guard's fist balls came from the memo")
	check(first.size() > 100 and mine == first, "both guards keep the same balls (%d)" % mine.size())
	check(not is_same(mine, first_ref), "each has his own copy")
	print("  second guard built in %.0f ms" % ms)
	holder.free()


## F1289 (FPS 30-40 in a guard fight): his 51 armour pieces made 41 skins, and the skeleton worked out every one each
## frame (4760 bones a guard). Pieces bound alike share one Skin now.
func test_his_armour_pieces_share_their_skins() -> void:
	var holder := Node3D.new()
	tree.root.add_child(holder)
	var g := KingsGuard.new(3)
	holder.add_child(g)
	for i in 3:
		await tree.process_frame
	var pieces := 0
	var skins := {}
	var binds := 0
	for n: Node in g.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.skin == null:
			continue
		pieces += 1
		if not skins.has(mi.skin):
			skins[mi.skin] = true
			binds += mi.skin.get_bind_count()
	check(pieces > 20, "he wears many skinned pieces (%d)" % pieces)
	check(skins.size() <= 8, "they share a few skins (%d)" % skins.size())
	check(binds < 1000, "the skeleton works out few bones a frame (%d)" % binds)
	holder.queue_free()
	await tree.process_frame


func test_statue_cleanup_respects_a_reused_id() -> void:
	var id := 90001234
	var old := Node3D.new()
	var fresh := Node3D.new()
	tree.root.add_child(old)
	tree.root.add_child(fresh)
	Statue.claim(old, id)
	Statue.claim(fresh, id)
	old.free()
	check(Statue.nodes.get(id) == fresh, "old world cannot release its replacement")
	fresh.free()
	check(not Statue.nodes.has(id), "unloading leaves no freed statue")
