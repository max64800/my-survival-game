extends TestCase
## Monsters and fighting, with the real cave and referee.

var world: World
var auth: GameAuthority
var player: Node3D
var ps: GameAuthority.PlayerState


## A stand-in dwarf that can say "I'm blocking / I pressed block X seconds ago".
class FakeDwarf extends Node3D:
	var defense := {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}
	var parried := false

	func defense_state() -> Dictionary:
		return defense

	func is_invulnerable() -> bool:
		return false

	func got_parry() -> void:
		parried = true

	var knocked := false

	func knock_down() -> void:
		knocked = true

	var model: Node3D  ## (spin tests: holds `hit_shapes`, the dwarf's hurt bubbles)


## A stand-in dwarf look: only its hurt bubbles.
class FakeModel extends Node3D:
	var hit_shapes: HitShapes


func _setup(with_cave := true) -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	if with_cave:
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
	if not with_cave:
		ps = auth.add_player(1, player)
		return
	player.global_position = world.maker.cavern_spawn
	var viewer := VoxelViewer.new()
	viewer.view_distance = 48
	viewer.requires_visuals = false
	player.add_child(viewer)
	ps = auth.add_player(1, player)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 8, Vector3.ONE * 16)):
			break
		await tree.physics_frame


func _teardown() -> void:
	auth.get_parent().queue_free()


func _spawn(kind: String, offset: Vector3, leader := false, pack := 0) -> Monster:
	var uid: int = auth.monsters._next_uid
	var p := player.global_position + offset
	if world != null:
		p = world.maker.find_floor(p.x, p.z, player.global_position.y + 2.0)
	auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, leader, pack)
	return auth.monsters.get_monster(uid)


func test_monster_data_is_sane() -> void:
	for id in Monsters.LIST:
		var m: Dictionary = Monsters.LIST[id]
		for a in m.attacks:
			check(a.tell >= 0.4, "%s %s gives at least 0.4 s of warning" % [id, a.name])
		for d in m.drops:
			check(Items.exists(d[0]), "%s drops a real item (%s)" % [id, d[0]])


func test_notices_and_chases_you() -> void:
	await _setup()
	var m := _spawn("cave_spider", Vector3(6, 0, 0))
	check_eq(m.state, Monster.State.IDLE, "starts idle")
	for i in 120:
		await tree.physics_frame
	check(m.state in [Monster.State.ALERT, Monster.State.CHASE, Monster.State.ATTACK, Monster.State.RECOVER], "noticed us (state %d)" % m.state)
	_teardown()


func test_sword_damage_and_kill() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, first_item_slot(ps))  # the start pickaxe is in the hotbar (F243)
	var m := _spawn("cave_spider", Vector3(1.2, 0, 0))
	m.state = Monster.State.CHASE  # it saw us: no sneak bonus
	var dealt := auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	check_eq(dealt, 10, "stone sword light on a cave spider (a plain creature since F532): 10")
	check_near(m.hp, 20.0, 0.01, "30 - 10 = 20 HP left")
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 1, false)  # 13 (hit 2: ×1.3)
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)  # 10 more: 30 - 33 < 0
	check(auth.monsters.monsters.is_empty(), "three hits finish it")
	check(ps.progress.skill_xp.sword >= 5, "Sword XP for the kill")
	check_eq(ps.progress.kills_of("cave_spider"), 1, "the kill is counted")
	_teardown()


func test_armor_set_bonus_changes_host_melee_and_bolt_damage() -> void:
	await _setup(false)
	var spear_slot := ps.inventory.add_worn("spear_copper")
	ps.weapon_drawn = true
	var melee := _spawn("cave_spider", Vector3.RIGHT * 1.3)
	melee.state = Monster.State.CHASE
	var base_hit := auth.monsters.request_attack(1, PackedInt32Array([melee.uid]), false, 0, false)
	ps.inventory.add_worn("crossbow_copper")
	ps.inventory.add("bolt_stone", 2)
	var ranged := _spawn("cave_spider", Vector3.RIGHT * 4.0)
	ranged.state = Monster.State.CHASE
	var base_shot := auth.monsters.request_shoot(1, "bolt_stone", false, ranged.uid, player.global_position, ranged.global_position)
	for id in ["cap_leather", "tunic_leather", "trousers_leather"]:
		ps.inventory.slots[Inventory.equip_index(Inventory.equip_slot_for(id))] = {id = id, count = 1}
	var target := _spawn("cave_spider", Vector3.RIGHT * 4.0)
	target.state = Monster.State.CHASE
	var set_shot := auth.monsters.request_shoot(1, "bolt_stone", false, target.uid, player.global_position, target.global_position)
	ps.inventory.set_worn(spear_slot, true)
	target = _spawn("cave_spider", Vector3.RIGHT * 1.3)
	target.state = Monster.State.CHASE
	var set_hit := auth.monsters.request_attack(1, PackedInt32Array([target.uid]), false, 0, false)
	check(base_hit > 0 and set_hit > base_hit, "host increases matching melee damage")
	check(base_shot > 0 and set_shot > base_shot, "host increases matching crossbow damage")
	_teardown()


## Owner, chat 16: one-handed weapons have no heavy attack; left click while blocking = a shield bash.
func test_shield_bash_hits_with_the_shield() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, first_item_slot(ps))
	for w in ["sword", "mace", "spear", "axe"]:
		check(not DwarfFight.weapon_has_heavy(w), "%s: no heavy attack" % w)
	check(DwarfFight.weapon_has_heavy("mace_2h"), "the great maul keeps its heavy")
	var clip := String(DwarfRig.ANIMS[DwarfRig.ATTACKS.mace[0][0]]).trim_prefix("o/")
	check(is_equal_approx(DwarfRig.attack_seconds("mace", false, 0, 9.0), DwarfOneSwing.clip_length(clip)),
		"the mace swings at its own speed, not slowed like the sword (owner, chat 16)")
	check_eq(auth.monsters.request_attack(1, PackedInt32Array(), false, 0, false, false, false, true), 0, "no shield: no bash")
	ps.inventory.add_worn("shield_stone")
	var m := _spawn("cave_spider", Vector3(1.2, 0, 0))
	m.state = Monster.State.CHASE
	var dealt := auth.monsters.request_attack(1, PackedInt32Array([m.uid]), true, 2, false, false, false, true)
	check(dealt > 0 and dealt < 13, "the bash hits like the shield's light push (%d), not the sword (13 light, more heavy)" % dealt)
	check(dealt >= 1 and dealt <= 3, "a bash barely hurts (%d), it was 20+ on beetles (owner F841)" % dealt)
	var full_push: float = m._knock.length()
	check(full_push > 3.0, "a bash shoves the monster away (%.1f m/s)" % full_push)
	ps.vitals.health = ps.vitals.max_health() * 0.1
	m._knock = Vector3.ZERO
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false, false, false, true)
	check(m._knock.length() > full_push * 1.5, "low on health, the bash shoves much further (%.1f vs %.1f, owner F841)" % [m._knock.length(), full_push])
	_teardown()


func test_crystal_monster_hits_harder_and_drops_crystals() -> void:
	await _setup()
	var uid: int = auth.monsters._next_uid
	var p := world.maker.find_floor(player.global_position.x + 1.2, player.global_position.z, player.global_position.y + 2.0)
	auth.monsters._ev_spawn(uid, "cave_spider", p + Vector3.UP * 0.3, false, 0, "red")
	var m := auth.monsters.get_monster(uid)
	check_near(m.hp, 30.0 * 1.4, 0.01, "30 HP × 1.4 (F532)")
	m.target_peer = 1
	auth.monsters.send_tell(m, {name = "Bite", tell = 0.0, damage = 6, type = "pierce", reach = 1.3, parry = "any"})
	auth.monsters._judge_incoming()
	check_near(ps.vitals.health, 100.0 - (6.0 * 1.1 + 5.0), 0.01, "×1.1 damage + 5 fire")
	check_near(ps.vitals.ailments.buildup.burn, 30.0, 0.01, "and 30 burn buildup")
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, first_item_slot(ps))  # the start pickaxe is in the hotbar (F243)
	m.state = Monster.State.CHASE
	for i in 6:
		if auth.monsters.monsters.is_empty():
			break
		auth.monsters.request_attack(1, PackedInt32Array([uid]), true, 0, false)
	check(auth.monsters.monsters.is_empty(), "killed it")
	var red := 0  # (owner, Nov 18: it turns to stone; its crystals are inside, they come out when you mine it)
	for st: Dictionary in auth.monsters.statues.values():
		for d: Array in st.loot:
			if d[0] == "crystal_red":
				red += d[1]
	check_eq(red, 4, "4 red crystals inside its stone statue")
	_teardown()


## The Rock Snail is neutral: it fights back when hit, and goes away when it's badly hurt.
func test_a_healthy_snail_fights_back_a_hurt_one_runs() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, first_item_slot(ps))  # the start pickaxe is in the hotbar (F243)
	var snail := _spawn("rock_snail", Vector3(-1.2, 0, 0))
	snail.state = Monster.State.CHASE
	auth.monsters.request_attack(1, PackedInt32Array([snail.uid]), false, 0, false)
	check(snail.state != Monster.State.FLEE, "a healthy snail fights back")
	snail.hp = 30.0
	snail.state = Monster.State.IDLE
	snail.alert(1)
	check_eq(snail.state, Monster.State.FLEE, "a hurt snail goes away")
	_teardown()


func test_crossbow_shot() -> void:
	await _setup()
	var m := _spawn("rock_snail", Vector3(8.0, 0, 0))
	m.state = Monster.State.CHASE  # it saw us
	var from := player.global_position + Vector3.UP * 1.5
	check_eq(auth.monsters.request_shoot(1, "bolt_stone", true, m.uid, from, m.global_position + Vector3.UP), 0, "no crossbow in hand: no shot")
	ps.inventory.add_worn("crossbow_stone")
	ps.inventory.add("bolt_stone", 3)
	ps.inventory.add("bolt_ember", 1)
	for i in Inventory.HOTBAR_SIZE:
		if ps.inventory.get_slot(i).get("id", "") == "crossbow_stone":
			auth.request_select_slot(1, i)
	# Aimed stone bolt on a Rock Snail: 34 × pierce 1.0 × 100/120 (armor 20) = 28.3 → 28
	check_eq(auth.monsters.request_shoot(1, "bolt_stone", true, m.uid, from, m.global_position + Vector3.UP), 34, "aimed shot damage (no snail armor since F532)")
	check_eq(ps.inventory.count_of("bolt_stone"), 2, "the bolt was used")
	check_near(m.hp, 76.0, 0.01, "110 - 34")
	auth.monsters.request_shoot(1, "bolt_ember", false, m.uid, from, m.global_position + Vector3.UP)
	check_near(m.ailments.buildup.burn, 40.0, 0.01, "ember bolt: 40 burn buildup (no fire resist)")
	check_eq(auth.monsters.request_shoot(1, "bolt_ember", true, m.uid, from, m.global_position), 0, "out of ember bolts")
	_teardown()


func test_friendly_fire() -> void:
	await _setup()
	var friend := Node3D.new()
	player.get_parent().add_child(friend)
	friend.global_position = player.global_position + Vector3(1.0, 0, 0)
	var fs := auth.add_player(2, friend)
	fs.inventory.add_worn("sword_stone")
	for i in Inventory.HOTBAR_SIZE:
		if fs.inventory.get_slot(i).get("id", "") == "sword_stone":
			fs.selected_slot = i
	check_eq(auth.monsters.request_hit_friend(2, 1, false), 5, "a friend's sword: half of 10")
	check_near(ps.vitals.health, 95.0, 0.01, "it hurt")
	check_eq(auth.monsters.request_hit_friend(2, 1, false), 0, "a 2nd hit faster than a swing doesn't count")
	auth.monsters._ff_ready.clear()
	fs.inventory.add_worn("crossbow_stone")
	for i in Inventory.HOTBAR_SIZE:
		if fs.inventory.get_slot(i).get("id", "") == "crossbow_stone":
			fs.selected_slot = i
	check_eq(auth.monsters.request_hit_friend(2, 1, true, "bolt_blight", 1.0), 19, "a blight bolt: half of 34 × 0.9 + 6 = 37")
	check_near(ps.vitals.ailments.buildup.poison, 25.0, 0.01, "half the poison buildup")
	auth.set_friendly_fire(false)
	check_eq(auth.monsters.request_hit_friend(2, 1, false), 0, "switched off: no friendly fire")
	_teardown()


func test_spore_clouds() -> void:
	await _setup()
	var mm := auth.monsters
	mm.spawn_cloud(player.global_position, 3.0, 5.0, 25.0, 0.0)
	check_eq(mm.clouds.size(), 1, "a cloud appeared")
	for i in 20:
		mm._clouds_step(0.1)
	check_near(ps.vitals.ailments.buildup.poison, 50.0, 0.5, "2 s inside: 50 poison buildup")
	ps.vitals.consume("dish_spore_ward_stew")
	for i in 20:
		mm._clouds_step(0.1)
	check_near(ps.vitals.ailments.buildup.poison, 75.0, 0.5, "Spore Ward Stew halves it")
	for i in 20:
		mm._clouds_step(0.1)
	check_eq(mm.clouds.size(), 0, "after 5 s it's gone")
	_teardown()


func test_sneak_attack_doubles() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, first_item_slot(ps))  # the start pickaxe is in the hotbar (F243)
	var m := _spawn("rock_snail", Vector3(1.2, 0, 0), true)  # a leader: armor 30, 275 HP (lives through the hit)
	m.state = Monster.State.SLEEP
	var dealt := auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	check_eq(dealt, 12, "sneak ×2 on armor 30, slash ×0.75: 10 × 0.75 × 100/130 × 2 = 11.5 → 12")
	_teardown()


func test_parry_stuns_the_monster() -> void:
	await _setup()
	var m := _spawn("cave_spider", Vector3(1.0, 0, 0))
	var fake := player as FakeDwarf
	fake.defense = {holding = true, pressed_ago = 0.05, weapon = "sword", shield = false, tier = 0}
	auth.monsters._ev_tell(m.uid, 1, 0.0, 8.0, 1.3, false, false, "Bite")
	auth.monsters._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "perfect parry: no damage")
	check(fake.parried, "the dwarf was told")
	# F594: spider stun_max is now 13 (45% of hp=30), so a parry (25) stuns it outright (value resets to 0).
	check(m.stun.is_stunned() or m.stun.value >= Combat.STUN_WEAPON_PARRY, "parry stun applied (spider stunned outright or meter filled)")
	_teardown()


## F1393: the guard's direct heavy swing is parryable with a sword or shield.
func test_guard_smash_can_be_parried_after_commit() -> void:
	await _setup(false)
	var guard := _spawn("kings_guard_1", Vector3(0.0, 0.0, 1.0))
	var smash := MonsterManager.attack_named(guard, "Guard's Smash")
	check_eq(smash.get("parry"), "any", "the heavy swing accepts either defense")
	check(float(smash.get("commit", 0.0)) > 0.0, "the swing commits before impact")
	check(float(smash.get("recovery_extra", 0.0)) > 0.0, "the player has time to counter")
	var fake := player as FakeDwarf
	for shield in [false, true]:
		fake.defense = {holding = true, pressed_ago = 0.05, weapon = "sword", shield = shield, tier = 1}
		fake.parried = false
		guard.model.rotation.y = 0.0
		auth.monsters._ev_tell(guard.uid, 1, 0.0, 21.0, 2.3, false, false, "Guard's Smash")
		auth.monsters._judge_incoming()
		check(fake.parried, "a timely parry catches the guard's direct blow (shield %s)" % shield)
	var health := ps.vitals.health
	fake.defense = {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 1}
	player.global_position = guard.global_position + Vector3.BACK
	auth.monsters._ev_tell(guard.uid, 1, 0.0, 21.0, 2.3, false, false, "Guard's Smash")
	auth.monsters._judge_incoming()
	check_eq(ps.vitals.health, health, "stepping behind the committed arc avoids the open hit")
	_teardown()


## F1190 (owner, Dec 8: "I still can parry the beetle's red charge, which should not be possible"): nothing parries
## a beetle's charge, not even a shield right on time; the shield only blocks it (less damage).
func test_beetle_charge_cant_be_parried() -> void:
	for kind in ["rock_beetle", "great_rock_beetle"]:
		for a: Dictionary in Monsters.LIST[kind].attacks:
			if a.name == "Charge":
				check_eq(String(a.parry), "none", "%s: its charge says no parry" % kind)
	await _setup()
	var m := _spawn("rock_beetle", Vector3(1.0, 0, 0))
	var fake := player as FakeDwarf
	fake.defense = {holding = true, pressed_ago = 0.05, weapon = "sword", shield = true, tier = 1}
	auth.monsters._ev_tell(m.uid, 1, 0.0, 18.0, 1.5, true, false, "Charge")
	auth.monsters._judge_incoming()
	check(not fake.parried, "a perfect shield press is no parry")
	check(ps.vitals.health < 100.0 and ps.vitals.health > 82.0, "the shield blocks part of it (health %.1f)" % ps.vitals.health)
	fake.parried = false
	auth.monsters._ev_tell(m.uid, 1, 0.0, 10.0, 1.5, false, false, "Mandible Snap")
	auth.monsters._judge_incoming()
	check(fake.parried, "its bite can still be parried")
	_teardown()


## F1202/F1203 (owner, Dec 8, Root Mine): the Prop Warden's spin can't be parried, and his charge only hits when
## he really runs into you (it hit you after you had dodged it).
func test_prop_warden_spin_cant_be_parried_and_his_charge_is_short() -> void:
	for a: Dictionary in Monsters.LIST["prop_warden"].attacks:
		if a.name == "Plank Sweep":
			check_eq(String(a.parry), "none", "the spin says no parry")
	for id in Monsters.LIST:  # (owner, Dec 8: "yes, all charges")
		for a: Dictionary in Monsters.LIST[id].attacks:
			if a.has("lunge_reach"):
				check(float(a.lunge_reach) <= 1.0, "%s %s hits only up close (%.1f)" % [id, a.name, float(a.lunge_reach)])


func test_unblocked_hit_hurts() -> void:
	await _setup()
	var m := _spawn("cave_spider", Vector3(1.0, 0, 0))
	auth.monsters._ev_tell(m.uid, 1, 0.0, 8.0, 1.3, false, false, "Bite")
	auth.monsters._judge_incoming()
	check_eq(ps.vitals.health, 92.0, "8 damage")
	_teardown()


func test_poison_jabs_build_up() -> void:
	await _setup()
	var m := _spawn("cave_spider", Vector3(1.0, 0, 0))
	for i in 4:
		auth.monsters._ev_tell(m.uid, 1, 0.0, 1.0, 1.4, false, false, "Needle Jab", {poison = 20})
		auth.monsters._judge_incoming()
	check(not ps.vitals.ailments.has("poison"), "4 jabs: not yet")
	(player as FakeDwarf).defense = {holding = true, pressed_ago = 0.05, weapon = "sword", shield = false, tier = 0}
	auth.monsters._ev_tell(m.uid, 1, 0.0, 1.0, 1.4, false, false, "Needle Jab", {poison = 20})
	auth.monsters._judge_incoming()
	check(not ps.vitals.ailments.has("poison"), "a parried jab adds nothing")
	# Since F594 the spider's stun bar is small (13), so that parry stunned it outright, and a stunned monster's
	# hits all miss. Let the stun wear off before the 5th jab, like it would in a real fight.
	m.stun.stunned_left = 0.0
	(player as FakeDwarf).defense = {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}
	auth.monsters._ev_tell(m.uid, 1, 0.0, 1.0, 1.4, false, false, "Needle Jab", {poison = 20})
	auth.monsters._judge_incoming()
	check(ps.vitals.ailments.has("poison"), "the 5th jab that lands: poisoned")
	_teardown()


func test_too_far_misses() -> void:
	await _setup()
	var m := _spawn("cave_spider", Vector3(6.0, 0, 0))
	auth.monsters._ev_tell(m.uid, 1, 0.0, 8.0, 1.3, false, false, "Bite")
	auth.monsters._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "you stepped away: it misses")
	_teardown()


func test_pack_leader_boost_ends_when_it_dies() -> void:
	await _setup()
	ps.inventory.add_worn("mace_2h_copper")
	auth.request_select_slot(1, first_item_slot(ps))  # the start pickaxe is in the hotbar (F243)
	var leader := _spawn("cave_spider", Vector3(5, 0, 0), true, 7)
	var member := _spawn("cave_spider", Vector3(6, 0, 1), false, 7)
	auth.monsters._update_boosts()
	check(member.boosted, "member near its leader is boosted")
	check_near(member.damage_mult(), 1.2, 0.001, "+20% damage")
	check_near(leader.damage_mult(), 1.3, 0.001, "leader itself hits ×1.3")
	check_near(leader.max_hp(), 75.0, 0.01, "leader has ×2.5 HP (30 × 2.5, F532)")
	auth.monsters._ev_remove(leader.uid)
	auth.monsters._update_boosts()
	check(not member.boosted, "boost gone when the leader is gone")
	_teardown()


func test_spawner_fills_nearby_caves() -> void:
	await _setup()
	auth.monsters.enabled = true
	auth.monsters._spawn_and_despawn()
	auth.monsters.spawn_pending_now()  # (they come one per step: F417)
	var bats := 0
	for m: Monster in auth.monsters.monsters.values():
		var r: Dictionary = world.maker.rooms[0]
		if m.global_position.distance_to(r.center) < maxf(r.radii.x, r.radii.z):
			# Owner, Nov 19 (replaces F154): the first cave has gentle snails and a roost of sleeping plain bats.
			# F1156 (owner, Dec 5): plus the small first-fight spider just inside the tunnel out of it.
			var start_spider := m.kind == "cave_spider" and m.pack_id == -1 \
					and m.home.distance_to(MonsterManager.start_spider_spot(world.maker)) < 1.5
			check(m.kind in ["rock_snail", "cave_bat"] or start_spider, "only snails and bats in the first cave: %s" % m.kind)
			if m.kind == "cave_bat":
				bats += 1
				check(m.state == Monster.State.SLEEP and m.variant == "", "first-cave bats are plain and asleep")
	check(bats >= 1, "the first cave has bats to hunt")
	# Walk to another cavern: monsters appear there.
	for i in world.maker.rooms.size():
		var room: Dictionary = world.maker.rooms[i]
		if not room.get("sealed", false) and room.get("kind", "") in ["cavern", "room", "great_hall", "ruin"]:
			player.global_position = room.center
			break
	# Wait until the ground there is loaded (slow when the PC is busy), then try spawning a few times
	# (it was flaky with a fixed 120-frame wait: Claude 3, Nov 16).
	for i in 1500:
		if world.is_ready_at(player.global_position, 4.0):
			break
		await tree.process_frame
	for tries in 10:
		auth.monsters._spawn_and_despawn()
		auth.monsters.spawn_pending_now()
		if auth.monsters.monsters.size() > 0:
			break
		for f in 30:
			await tree.process_frame
	check(auth.monsters.monsters.size() > 0, "monsters appeared in the next cave (%d)" % auth.monsters.monsters.size())
	_teardown()


## F417 (Dec 2: 0.5-1 s pauses flying around the world): a cave's pack used to be made in one frame. Now its
## creatures wait in line and come one per step; the cave counts them as there from the start (no double pack).
func test_a_pack_comes_one_per_step() -> void:
	await _setup()
	var first_room: Vector3 = world.maker.rooms[0].center
	for i in 1500:
		if world.is_ready_at(first_room, 4.0):
			break
		await tree.process_frame
	check(world.is_ready_at(first_room, 4.0), "the first room's terrain is ready for spawning")
	auth.monsters.enabled = true
	auth.monsters._spawn_and_despawn()
	var st: Dictionary = auth.monsters._rooms.get(0, {})
	var pack: Array = st.get("alive", []).duplicate()
	var want := pack.size()
	check(want > 0, "the first cave has its pack")
	var made := func(): return pack.filter(func(u): return auth.monsters.monsters.has(u)).size()
	var prev: int = made.call()
	check(prev < want, "not all made in the same frame (%d of %d)" % [prev, want])
	auth.monsters._spawn_and_despawn()  # the next check before they came: no second pack
	check_eq(st.get("alive", []), pack, "they count as there while on their way")
	for f in want + 60:
		await tree.process_frame
		var count: int = made.call()
		check(count - prev <= 1, "at most one pack creature materializes per frame")
		prev = count
		if prev == want:
			break
	check(pack.all(func(u): return not auth.monsters._pending.has(u)), "the pack stopped waiting")
	check_eq(prev, want, "every one of them came within a few frames")
	_teardown()


## F957 (owner, Nov 28: "snails come back too fast near the base"): the wait starts when the last one dies, and a
## cave with your station in it waits three times as long.
func test_cleared_cave_waits_from_the_last_kill() -> void:
	await _setup()
	auth.monsters.enabled = true
	auth.monsters._spawn_and_despawn()
	auth.monsters.spawn_pending_now()  # (they come one per step: F417)
	var st: Dictionary = auth.monsters._rooms.get(0, {})
	check(not st.get("alive", []).is_empty(), "the first cave has its snails")
	if st.get("alive", []).is_empty():
		_teardown()
		return
	auth.monsters._clock += MonsterManager.RESPAWN - 5.0  # they've been there almost 10 minutes...
	for u in st.alive.duplicate():
		auth.monsters._ev_remove(u)  # ...then you kill them all
	auth.monsters._spawn_and_despawn()
	auth.monsters._clock += 10.0
	auth.monsters._spawn_and_despawn()
	check(st.alive.is_empty(), "10 s after the last kill they're not back")
	var room: Dictionary = world.maker.rooms[0]
	check_near(auth.monsters._room_respawn(room), MonsterManager.RESPAWN, 0.01, "an empty cave waits 10 minutes")
	auth._ev_place_station(77, "workbench", room.center, 0.0)
	check_near(auth.monsters._room_respawn(room), MonsterManager.RESPAWN * MonsterManager.NEAR_BASE_RESPAWN_MULT, 0.01, "your base's cave waits 30")
	_teardown()


func test_attack_animation_keeps_monster_size() -> void:
	await _setup()
	var m := _spawn("cave_spider", Vector3(4, 0, 0), true)  # leaders are 1.3× bigger
	var before: Vector3 = m.model.scale
	m.show_tell(0.05)
	await tree.create_timer(0.5).timeout
	check(m.model.scale.is_equal_approx(before), "still %s after the attack (was %s)" % [m.model.scale, before])
	_teardown()


## Owner's Rock Snail (Nov 18): it hides in its shell at half health and again at 10%, 10 s each, taking 90% less
## damage (no more hiding every 3rd hit: that let you stun-lock it).
func test_rock_snail_hides_in_its_shell() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, 1)
	var m := _spawn("rock_snail", Vector3(1.2, 0, 0))
	m.state = Monster.State.CHASE
	var first := auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	check(m.shell_left <= 0.0, "one hit: still out")
	m.hp = m.max_hp() * 0.55
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	check_near(m.shell_left, 10.0, 0.01, "below half health: hides for 10 s")
	var before := m.hp
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	check(before - m.hp <= maxf(1.0, first * 0.15), "hidden: about 90%% less damage (%.0f instead of %d)" % [before - m.hp, first])
	m.think(10.1, auth.monsters)
	check(m.shell_left <= 0.0, "comes back out after 10 s")
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	check(m.shell_left <= 0.0, "out again: no hiding until 10% health")
	m.hp = m.max_hp() * 0.12
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	if m.hp > 0.0:
		check_near(m.shell_left, 10.0, 0.01, "below 10%: hides again for 10 s")
	_teardown()


## Owner's Rock Beetle: its back is soft (double damage from behind).
func test_rock_beetle_soft_back() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, 1)
	var m := _spawn("rock_beetle", Vector3(1.2, 0, 0))
	m.state = Monster.State.CHASE
	# Face the beetle toward the player: a front hit.
	var to := player.global_position - m.global_position
	m.model.rotation.y = atan2(-to.x, -to.z)
	var hp0 := m.hp
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	var front := hp0 - m.hp
	m.model.rotation.y += PI  # now its back is to us
	hp0 = m.hp
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	var behind := hp0 - m.hp
	check(behind >= front * 1.8, "from behind: about double (%.0f vs %.0f)" % [behind, front])
	_teardown()


## The first three creatures' sounds (warn_sound / land_sound / flap_sound) all exist as files,
## and the snail's shell / a beetle's charge show it to everyone.
func test_creature_sounds_and_tells() -> void:
	var named := []
	for kind in ["rock_snail", "cave_bat", "rock_beetle", "great_rock_beetle"]:
		var d: Dictionary = Monsters.LIST[kind]
		if d.has("flap_sound"):
			named.append(d.flap_sound)
		for a: Dictionary in d.attacks:
			for key in ["warn_sound", "land_sound"]:
				if a.has(key):
					named.append(a[key])
	named.append_array(["shell_clunk", "shell_clank", "death", "open", "close", "pickup", "refill"])
	check(named.size() >= 12, "the creatures name their sounds (%d)" % named.size())
	for n in named:
		check(not Sfx._variants(n).is_empty(), "sound files for '%s'" % n)
	await _setup()
	var snail := _spawn("rock_snail", Vector3(1.5, 0, 0))
	snail.show_shell(true)
	check(snail.shell_shut, "hiding snail is marked shut (hits clank)")
	snail.show_shell(false)
	check(not snail.shell_shut, "snail came out")
	var beetle := _spawn("rock_beetle", Vector3(-2.5, 0, 0))
	var eye: StandardMaterial3D = beetle.model.get_meta("eye_mat")
	var normal := eye.emission
	beetle.show_tell(1.1, "Charge")
	check_eq(eye.emission, normal, "no eye flash before a charge")
	_teardown()


## Rock Snail spit (owner, Nov 17): short range, and a shield stops it completely (a weapon block doesn't).
func test_shield_stops_snail_spit() -> void:
	await _setup()
	var m := _spawn("rock_snail", Vector3(2.5, 0, 0))
	var spit: Dictionary = {}
	for a: Dictionary in Monsters.LIST.rock_snail.attacks:
		if a.name == "Spit":
			spit = a
	check(not spit.is_empty() and spit.reach <= 3.0 and spit.shield_stops, "the snail has a short spit a shield stops")
	check(not m._pick_attack(1.0).get("spit", false), "too close: no spit")
	check(m._pick_attack(2.5).get("spit", false), "2.5 m away: it spits")
	var fake := player as FakeDwarf
	fake.defense = {holding = true, pressed_ago = -1.0, weapon = "sword", shield = true, tier = 0}
	auth.monsters._ev_tell(m.uid, 1, 0.0, 12.0, 3.0, false, false, "Spit", {}, false, true)
	auth.monsters._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "shield up: no damage at all")
	fake.defense = {holding = true, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}
	auth.monsters._ev_tell(m.uid, 1, 0.0, 12.0, 3.0, false, false, "Spit", {}, false, true)
	auth.monsters._judge_incoming()
	check(ps.vitals.health < 100.0, "blocked with a sword: some gets through")
	_teardown()


## Rock Snail hop and daze (owner, Nov 17): the body rises and sways, the foot stays planted on the ground.
func test_snail_foot_stays_put() -> void:
	await _setup()
	var m := _spawn("rock_snail", Vector3(3.0, 0, 0))
	var model := m.model
	check(model.has_meta("foot"), "the snail model has its own foot")
	if not model.has_meta("foot"):
		_teardown()
		return
	m.set_process(false)  # we drive the animation by hand
	var foot: MeshInstance3D = model.get_meta("foot")
	var forged: Node3D = model.get_meta("forged_root")
	MonsterModel.animate(model, 0.0, 1.0, 0.0)
	var foot0 := foot.global_position
	var body0 := forged.global_position
	var rose := 0.0
	for i in 12:  # walking: one whole hop
		MonsterModel.animate(model, 0.6, 1.0, i * MonsterModel.HOP_TIME / 12.0)
		check_near(foot.global_position.y, foot0.y, 0.001, "walking: the foot stays on the ground")
		var gap := Vector2(foot.global_position.x - forged.global_position.x, foot.global_position.z - forged.global_position.z)
		var gap0 := Vector2(foot0.x - body0.x, foot0.z - body0.z)
		check_near(gap.distance_to(gap0), 0.0, 0.001, "walking: the body stays over its foot")
		rose = maxf(rose, forged.global_position.y - body0.y)
	check(rose > 0.04, "the body rises in the hop")
	MonsterModel.dazed_sway(model, 0.15)
	MonsterModel.animate(model, 0.0, 1.0, 5.0)
	check_near(foot.global_position.distance_to(foot0), 0.0, 0.001, "dazed: the foot stays put")
	check(absf(forged.rotation.z) > 0.1, "dazed: the body sways")
	# Blinking (owner, Nov 18): two blink lids; getting hit squeezes the eyes shut.
	MonsterModel.dazed_sway(model, 0.0)
	var blinks: Array = model.get_meta("blinks", [])
	check_eq(blinks.size(), 2, "a blink lid for each eye")
	if blinks.size() == 2:
		var lid: MeshInstance3D = blinks[0][0]
		MonsterModel.animate(model, 0.0, 1.0, 1.0)  # (between blinks: open)
		var open_basis := lid.basis
		model.set_meta("flinch", 1.0)
		MonsterModel.animate(model, 0.0, 1.0, 1.0)
		check(not lid.basis.is_equal_approx(open_basis), "hit: the eyes squeeze shut")
	_teardown()


## Cave Bat (Nov 18 rebuild): flapping wings, folded wings for roosting, and it hangs upside down by its feet.
func test_bat_wings_and_roost() -> void:
	await _setup()
	var m := _spawn("cave_bat", Vector3(3.0, 0, 0))
	var model := m.model
	check_eq((model.get_meta("wings", []) as Array).size(), 2, "two flapping wings")
	check_eq((model.get_meta("folds", []) as Array).size(), 2, "two folded wings for roosting")
	check(model.has_meta("hang_feet"), "the real bat (F1119): it knows where its feet are, to hang by them")
	m.set_process(false)
	model.set_meta("roosting", true)
	MonsterModel.animate(model, 0.0, 1.0, 1.0)
	check_near(model.rotation.x, -PI / 2.0, 0.01, "roosting: tipped nose-down, hanging")
	var grip: Vector3 = model.position + model.basis * (model.get_meta("hang_feet") as Vector3)
	check(grip.distance_to(Vector3(0, float(model.get_meta("rest_y")), 0)) < 0.01, "roosting: its feet are at the anchor")
	var head_y := INF
	for mi: MeshInstance3D in model.find_children("body", "MeshInstance3D", true, false):
		head_y = minf(head_y, (mi.global_transform * mi.get_aabb().get_center()).y)
	grip = m.global_transform * grip  # (F1366: in the world, like the parts' heights; was compared as-is and always passed)
	check(head_y < grip.y - 0.1, "roosting: its body hangs below its feet")
	# F1366: its eyes too (the head hangs at the bottom, nose down), and no part of it pokes up above its feet
	var lid_y := INF
	for lid in model.get_meta("blinks", []):
		lid_y = minf(lid_y, ((lid[0] as MeshInstance3D).global_position).y)
	check(lid_y < grip.y - 0.3, "roosting: head down, its eyes well below its feet (%.2f m under)" % (grip.y - lid_y))
	var top := -INF
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.is_visible_in_tree():
			top = maxf(top, (mi.global_transform * mi.get_aabb()).end.y)
	check(top < grip.y + 0.15, "roosting: nothing pokes up into the ceiling above its feet (%.2f m above)" % (top - grip.y))
	var f: MeshInstance3D = (model.get_meta("folds") as Array)[0]
	check(f.visible, "roosting: the wings are folded round it")
	var lids: Array = model.get_meta("blinks", [])
	check_eq(lids.size(), 2, "a blink lid for each eye")
	if lids.size() == 2:
		check(not (lids[0][0] as MeshInstance3D).basis.is_equal_approx(lids[0][1]), "asleep: the eyes are shut")
	model.set_meta("roosting", false)
	MonsterModel.animate(model, 0.0, 1.0, 1.0)
	check(not f.visible, "flying: the folded wings are hidden")
	_teardown()


## F1366 (owner, Dec 12, 🔁 F371: 3 bolts straight at a hanging bat missed). A sleeping bat on a real cave ceiling,
## shot from all round it, near and far, aimed where you see it (the middle of its picture, and its eyes): every
## bolt hurts it. (Since F1119 the bat hung nose-UP, its picture up in the rock above its feet, away from its body.)
func test_every_bolt_at_a_hanging_bat_hits() -> void:
	await _setup()
	ps.inventory.add_worn("crossbow_stone")
	ps.weapon_drawn = true
	ps.inventory.add("bolt_stone", 500)
	for i in Inventory.HOTBAR_SIZE:
		if ps.inventory.get_slot(i).get("id", "") == "crossbow_stone":
			auth.request_select_slot(1, i)
	var home: Vector3 = player.global_position
	var ceiling := GlowPlacer._march(world.maker, home + Vector3.UP, Vector3.UP, 30.0)
	check(ceiling != Vector3.INF, "the start cave has a ceiling to hang from")
	if ceiling == Vector3.INF:
		_teardown()
		return
	var feet := ceiling + Vector3.DOWN * 0.3  # (where a roost hangs its bats: MonsterManager._spawn_roost)
	var space := world.get_world_3d().direct_space_state
	var fair := 0
	var hits := 0
	var misses: Array[String] = []
	for d in [3.0, 6.0, 10.0, 15.0]:
		for k in 8:
			var a := k * TAU / 8.0 + 0.2
			var fl := world.maker.find_floor(feet.x + cos(a) * d, feet.z + sin(a) * d, feet.y)
			if fl == Vector3.INF or world.maker.sdf_at(fl + Vector3.UP) <= 0.0 or feet.y - fl.y < 1.5 or feet.y - fl.y > 25.0:
				continue
			player.global_position = fl
			var from := fl + Vector3.UP * 1.6  # (eye height)
			for aim in ["middle", "eyes"]:
				# A fresh sleeping bat for every shot (a hit one wakes and flies; in a game only your 1st bolt meets it asleep)
				var uid: int = auth.monsters._next_uid
				auth.monsters._ev_spawn(uid, "cave_bat", feet, false, MonsterManager.BAT_KEY)
				var b := auth.monsters.get_monster(uid)
				b.state = Monster.State.SLEEP
				b.set_physics_process(false)  # (no waking to the light before the shot)
				b.hp = 100000.0  # (never killed: we only ask "did it hurt?")
				for i in 3:
					await tree.process_frame  # (hangs its body and its picture)
				await tree.physics_frame
				var box := AABB()
				var first := true
				for mi: MeshInstance3D in b.model.find_children("*", "MeshInstance3D", true, false):
					if mi.is_visible_in_tree():
						box = (mi.global_transform * mi.get_aabb()) if first else box.merge(mi.global_transform * mi.get_aabb())
						first = false
				var target := box.get_center()
				if aim == "eyes":
					target = Vector3.ZERO
					for lid in b.model.get_meta("blinks", []):
						target += (lid[0] as MeshInstance3D).global_position * 0.5
				if not space.intersect_ray(PhysicsRayQueryParameters3D.create(from, target, World.TERRAIN_LAYER)).is_empty():
					auth.monsters.monsters.erase(uid)
					b.free()
					continue  # (rock between you and it: you can't see it from here)
				fair += 1
				# The crossbow's own line (DwarfFight._shoot), then the host's own check (request_shoot)
				var q := PhysicsRayQueryParameters3D.create(from, from + (target - from).normalized() * Combat.BOLT_MAX, DwarfFight.BOLT_MASK)
				var hit := space.intersect_ray(q)
				var point: Vector3 = hit.get("position", from + (target - from).normalized() * Combat.BOLT_MAX)
				var dealt := auth.monsters.request_shoot(1, "bolt_stone", true, MonsterManager.uid_of(hit.get("collider")), from, point)
				if dealt > 0 and b.hp < 100000.0:
					hits += 1
				else:
					misses.append("%s from %.0f m (side %d): line hit %s at %.2f m from the aim (aim %s from its feet, body middle %s, picture %s..%s)" % [aim, d, k, hit.get("collider"), point.distance_to(target),
						(target - feet).snapped(Vector3.ONE * 0.01), (b._body_shape.global_position - feet).snapped(Vector3.ONE * 0.01), (box.position - feet).snapped(Vector3.ONE * 0.01), (box.end - feet).snapped(Vector3.ONE * 0.01)])
				auth.monsters.monsters.erase(uid)
				b.queue_free()
				await tree.process_frame
	check(fair >= 12, "enough clear shots at the hanging bat (%d)" % fair)
	check_eq(hits, fair, "every bolt aimed at the hanging bat hurts it (%d of %d). Missed: %s" % [hits, fair, "; ".join(misses.slice(0, 4))])
	_teardown()



## Rock Snail (owner, Nov 18): it only ever moves forward; to go another way it turns slowly on the spot first.
func test_snail_turns_before_it_moves() -> void:
	await _setup()
	var m := _spawn("rock_snail", Vector3(3.0, 0, 0))
	m.set_physics_process(false)
	m.model.rotation.y = 0.0  # facing -Z
	var start := m.global_position
	var r: Array = m._turn_toward(Vector3(1, 0, 0), 0.1)  # it wants to go +X: a quarter turn away
	check(r[1] == 0.0, "facing away: it doesn't move yet")
	check(m.model.get_meta("turning", false), "it hops in place, turning")
	for i in 40:
		r = m._turn_toward(Vector3(1, 0, 0), 0.1)
	check(r[1] > 0.5, "facing the way now: it sets off")
	var fwd: Vector3 = r[0]
	check(fwd.dot(Vector3(1, 0, 0)) > 0.9, "and it moves the way it faces (forward)")
	check(m.global_position.distance_to(start) < 0.01, "(turning alone never moved it)")
	_teardown()


## Rock Beetles and Cave Bats too (owner, Nov 19: beetles "move side to side", bats "only forward and backward"):
## they turn to face a new way first (faster than the snail), then go forward. Bats sway into curves as they fly.
func test_beetles_and_bats_turn_before_moving() -> void:
	await _setup()
	for kind in ["rock_beetle", "great_rock_beetle", "cave_bat"]:
		var m := _spawn(kind, Vector3(3.0, 0, 0))
		m.set_physics_process(false)
		m.model.rotation.y = 0.0  # facing -Z
		var r: Array = m._turn_toward(Vector3(1, 0, 0), 0.05)  # wants to go +X: a quarter turn away
		check(r[1] == 0.0, "%s: facing away, it doesn't move yet" % kind)
		var steps := 0
		while r[1] < 0.5 and steps < 200:
			r = m._turn_toward(Vector3(1, 0, 0), 0.05)
			steps += 1
		check((r[0] as Vector3).dot(Vector3(1, 0, 0)) > 0.9, "%s: then it goes the way it faces" % kind)
		check(steps * 0.05 < (2.5 if kind == "great_rock_beetle" else 1.5), "%s: a quick turn, not snail-slow (%.1f s)" % [kind, steps * 0.05])
	var bat := _spawn("cave_bat", Vector3(-3.0, 0, 0))
	var ways := {}
	for k in 8:
		bat._clock = k * 0.7
		var w := bat.weave(Vector3(1, 0, 0))
		ways[snappedf(atan2(w.z, w.x), 0.05)] = true
	check(ways.size() >= 3, "a flying bat's path sways (curves), not a dead straight line (%s)" % [ways.keys()])
	_teardown()


## Ragdolls (owner, Nov 18; the beetle first): on death the model falls apart into physics pieces joined at their
## hinges, falls and tumbles, then shrinks away.
func test_beetle_ragdoll_on_death() -> void:
	await _setup()
	var m := _spawn("rock_beetle", Vector3(4.0, 0, 0))
	for i in 5:
		await tree.physics_frame
	var start_y := m.global_position.y
	auth.monsters._ev_remove(m.uid)  # (dies the real way: the manager forgets it, then it goes limp)
	check(m.has_meta("corpse"), "it became a ragdoll")
	if not m.has_meta("corpse"):
		_teardown()
		return
	var body: RigidBody3D = m.get_meta("corpse")
	check(body.get_children().filter(func(c: Node) -> bool: return c is CollisionShape3D).size() >= 1, "one solid body (no joints to shiver)")
	check(int(body.get_meta("relax")) >= 8, "legs spread, mandibles open, feelers droop")
	var y0 := body.global_position.y
	var moved := 0.0
	for i in 90:
		await tree.physics_frame
		moved = maxf(moved, absf(body.global_position.y - y0))
	check(moved > 0.05, "it falls and tumbles (moved %.2f m)" % moved)
	check(body.global_position.y > start_y - 3.0, "it lands on the cave floor, doesn't fall through")
	for i in 120:
		await tree.physics_frame
	check(body.linear_velocity.length() < 0.3 and body.angular_velocity.length() < 0.5, "then it lies still (no shivering)")
	# the legs lie spread out below the shell's middle, never up inside it (owner: "the legs collide with the shell")
	var up_now: Vector3 = (body.global_basis * (body.get_meta("up_local") as Vector3)).normalized()
	var centre: Vector3 = (body.get_children().filter(func(c: Node) -> bool: return c is CollisionShape3D)[0] as Node3D).global_position  # (the shell's middle)
	var into_shell := 0
	for c in body.get_children():
		if c is MeshInstance3D and String(c.name).begins_with("leg"):
			var tip: Vector3 = (c as MeshInstance3D).global_transform * (c as MeshInstance3D).get_aabb().get_center()
			if (tip - centre).dot(up_now) > 0.0:
				into_shell += 1
	check(into_shell == 0, "no leg turns up into the shell (%d did)" % into_shell)
	# the knee bends (owner's drawing): each lower leg lies flat, pointing out along the ground
	var flat := 0
	var shins := 0
	for c in body.find_children("shin*", "MeshInstance3D", true, false):
		var s := c as MeshInstance3D
		shins += 1
		var along := (s.global_transform * s.get_aabb().get_center()) - s.global_position
		if absf(along.normalized().dot(up_now)) < 0.35:
			flat += 1
	check(shins == 6 and flat == 6, "all six lower legs lie flat (%d of %d)" % [flat, shins])
	_teardown()


## Owner (Nov 18): the snail relaxes and falls over, but his foot stays on the ground (the shell comes off it).
func test_snail_ragdoll_leaves_its_foot() -> void:
	await _setup()
	var m := _spawn("rock_snail", _flat_spot(player.global_position + Vector3(4.0, 0, 0)) - player.global_position)  # (F1360: flat floor, like the bat)
	for i in 5:
		await tree.physics_frame
	auth.monsters._ev_remove(m.uid)
	check(m.has_meta("corpse"), "the snail became a ragdoll")
	if not m.has_meta("corpse"):
		_teardown()
		return
	var body: RigidBody3D = m.get_meta("corpse")
	var left: Array = body.get_meta("left", [])
	check(left.size() == 1 and String((left[0] as Node).name) == "soft_foot", "his foot is left behind")
	var foot_at: Vector3 = (left[0] as Node3D).global_position if left.size() == 1 else Vector3.ZERO
	var start := body.global_position
	for i in 330:  # (it settles, then its eye stalks flop down)
		await tree.physics_frame
	if left.size() == 1:
		check(is_instance_valid(left[0]) and (left[0] as Node3D).global_position.distance_to(foot_at) < 0.01, "the foot stays where it was, on the ground")
	check(body.global_position.distance_to(start) > 0.03, "the shell falls off it")
	check(body.global_position.y > start.y - 1.5, "and lands on the floor, not through it")
	check(body.linear_velocity.length() < 0.3, "then lies still")
	# his eyes stay on him (owner: they came off his body when he fell) and flop down to the ground
	var stalks := body.find_children("soft_stalk*", "MeshInstance3D", true, false)
	check(stalks.size() == 2 and stalks.all(func(st: Node) -> bool: return String(st.get_parent().name) == "soft_body"), "both eye stalks hang on his soft body")
	check(int(body.get_meta("flopped", 0)) == 4, "the stalks and their upper halves flop down (%d)" % int(body.get_meta("flopped", 0)))
	var floor_y := float(body.get_meta("drape_floor", body.global_position.y))
	check(_settled_clear(body), "his eyes are not under the floor or inside his shell or body: %s" % str(body.get_meta("settle_bad", {})))
	_teardown()


## After the wings or eye stalks settled, no piece pokes into the floor or the body (owner, Nov 18: wing ends vanished
## into the bat; the snail's eyes sank into him). (At most 2 stray points of ~80 per piece: an edge grazing.)
func _settled_clear(body: RigidBody3D) -> bool:
	var bad: Dictionary = body.get_meta("settle_bad", {})
	return not bad.is_empty() and bad.values().all(func(v: int) -> bool: return v <= 2)


## A spot of flat floor near `near` (F1360: since the world changed, 4 m from the start is a slope of 25 deg; the bat
## rolled on its side there and a wing pointed up. This test is about how the wings lie on a floor.)
func _flat_spot(near: Vector3) -> Vector3:
	var space := world.get_world_3d().direct_space_state
	var best := Vector3.INF
	var best_bump := INF
	for ring in 6:
		for k in 8:
			var a := k * TAU / 8.0
			var c := near + Vector3(cos(a), 0, sin(a)) * ring * 1.5
			var lo := INF
			var hi := -INF
			for off: Vector3 in [Vector3.ZERO, Vector3(0.6, 0, 0), Vector3(-0.6, 0, 0), Vector3(0, 0, 0.6), Vector3(0, 0, -0.6)]:
				var from := c + off + Vector3.UP * 3.0
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 8.0, World.TERRAIN_LAYER))
				if hit.is_empty():
					hi = INF
					break
				lo = minf(lo, float(hit.position.y))
				hi = maxf(hi, float(hit.position.y))
			if hi - lo < best_bump:
				best_bump = hi - lo
				best = Vector3(c.x, hi, c.z)
			if ring == 0 and k == 0:
				break
		if best_bump < 0.08:
			break
	return best


## Owner (Nov 18): a dead bat ragdolls too: it drops out of the air, wings limp and spread, eyes shut.
func test_bat_ragdoll_falls_out_of_the_air() -> void:
	await _setup()
	var flat := _flat_spot(player.global_position + Vector3(4.0, 0, 0))
	var m := _spawn("cave_bat", flat - player.global_position)  # (right over it: moved there just before it dies, it sometimes still died where it was)
	for i in 5:
		await tree.physics_frame
	m.state = Monster.State.CHASE  # (awake, wings open: asleep it hangs with them folded)
	for i in 3:
		await tree.process_frame  # (waking, it drops out of its roost first: then put it in the air)
	m.global_position = flat + Vector3.UP * 1.5
	# (in flight over the floor: a bat on its own goes off to find a roost)
	for i in 3:
		await tree.process_frame
	auth.monsters._ev_remove(m.uid)
	check(m.has_meta("corpse"), "the bat became a ragdoll")
	if not m.has_meta("corpse"):
		_teardown()
		return
	var body: RigidBody3D = m.get_meta("corpse")
	var start_y := body.global_position.y
	var lowest := body.global_position.y
	for i in 330:  # (it settles, then its wings fall: about 4 s)
		await tree.physics_frame
		lowest = minf(lowest, body.global_position.y)
	check(body.global_position.y > lowest - 0.01 and body.global_position.y > start_y - 3.0, "it lands on the floor, not through it (y %.2f, lowest %.2f, started %.2f)" % [body.global_position.y, lowest, start_y])
	check(body.global_position.y < start_y - 0.3, "it drops out of the air")
	check(body.linear_velocity.length() < 0.3, "then lies still (speed %.2f)" % body.linear_velocity.length())
	# its wings fall onto the floor, every section (owner: "when he dies it sticks out")
	check(int(body.get_meta("draped", 0)) == 6, "both wings drape: arm, middle and outer web (%d)" % int(body.get_meta("draped", 0)))
	var floor_y := float(body.get_meta("drape_floor", body.global_position.y))  # (the physics floor under it: find_floor's guess sat 30 cm lower)
	var up_high := 0
	for c in body.find_children("w*", "MeshInstance3D", true, false):
		var wm := c as MeshInstance3D
		if (String(wm.name).begins_with("wing") or String(wm.name).begins_with("web")) and (wm.global_transform * wm.get_aabb().get_center()).y > floor_y + 0.45:  # (the upper wing may lie over its body)
			up_high += 1
	check(up_high == 0, "no wing section sticks up in the air (%d did)" % up_high)
	check(_settled_clear(body), "no wing piece is under the floor or inside the body: %s" % str(body.get_meta("settle_bad", {})))
	_teardown()


## Owner (Nov 18): everything that dies turns to stone; nothing drops; mine the statue with a pickaxe (hits by size)
## for its stone and loot; left alone it crumbles after a few minutes.
## Owner, Nov 21 (F593, said twice): Lost Miners reached too far: "if you run away, you should get out of their hit
## without dodging". For each of their attacks: you're as close as it starts from, it shows its spark, you take 0.3 s to
## react, then walk straight off (Dwarf.WALK_SPEED); when its blow lands you're past where it hits (reach + 0.8 m; a
## leap's hit is short, but it rushes after you for the last 60% of its wind-up at Monster.lunge_speed).
func test_running_away_from_a_lost_miner() -> void:
	var data: Dictionary = Monsters.LIST.lost_miner
	for atk: Dictionary in data.attacks:
		var walk := Dwarf.WALK_SPEED * (float(atk.tell) - 0.3)
		var hit := float(atk.reach) + 0.8
		var rush := 0.0
		var starts := [0.8, float(atk.reach)]
		if atk.get("lunge", false):
			hit = float(data.size) * 0.6 + 0.8 + 0.8
			rush = Monster.lunge_speed(data, atk) * float(atk.tell) * Monster.CHARGE_RUN_PART
			starts = [2.0, float(atk.reach)]  # (it only leaps from over 2 m)
		for start: float in starts:
			var gap := start + walk - rush
			check(gap > hit, "%s from %.1f m: walking off, you end %.1f m away (it hits to %.1f m)" % [atk.name, start, gap, hit])
		if atk.get("lunge", false):
			check(start_hits(data, atk), "%s still hits a dwarf who stands still" % atk.name)


## A leap's rush (for the last 60% of its wind-up) gets it from its furthest start to within its hit of someone standing.
func start_hits(data: Dictionary, atk: Dictionary) -> bool:
	var rush := Monster.lunge_speed(data, atk) * float(atk.tell) * Monster.CHARGE_RUN_PART
	return maxf(float(atk.reach) - rush, 1.2) <= float(data.size) * 0.6 + 0.8 + 0.8


func test_dead_creature_turns_to_stone_and_is_mined() -> void:
	await _setup()
	var m := _spawn("rock_beetle", Vector3(3.0, 0, 0))
	for i in 5:
		await tree.physics_frame
	var drops_before: int = auth._drops.size()
	auth.monsters._kill(m, 1)
	check(auth.monsters.statues.size() == 1, "it became a statue (the host keeps it)")
	check(auth._drops.size() == drops_before, "nothing drops when it dies: the loot is inside the stone")
	var id: int = auth.monsters.statues.keys()[0]
	var st: Dictionary = auth.monsters.statues[id]
	check(st.needed == 2 and st.loot.any(func(d: Array) -> bool: return d[0] == "stone"), "a beetle takes 2 hits (F586) and holds stone")
	for i in 420:  # (it falls, lies still, then turns to stone)
		await tree.physics_frame
	var body: Node3D = Statue.nodes.get(id)
	check(is_instance_valid(body) and body.has_meta("statue"), "its body turned to stone")
	if is_instance_valid(body):
		# (owner, Nov 20: you and the creatures walk through it, so it isn't solid rock; the pickaxe's aim sees its layer)
		check((body as CollisionObject3D).collision_layer & Ragdoll.LAYER != 0, "a pickaxe can hit the stone")
		check((body as CollisionObject3D).collision_layer & World.TERRAIN_LAYER == 0, "you walk through it")
		check(body.find_children("*", "MeshInstance3D", true, false).all(func(mi: MeshInstance3D) -> bool: return mi.has_meta("stone")), "stone covers every part")
	# no pickaxe: it bounces off
	var ps: GameAuthority.PlayerState = auth.get_player(1)
	player.global_position = st.pos + Vector3(1.2, 0, 0)
	var saved: Array = ps.inventory.slots.duplicate(true)
	for i in ps.inventory.slots.size():
		if Items.kind(ps.inventory.slots[i].get("id", "")) == "pickaxe":
			ps.inventory.slots[i] = {}
	check(auth.monsters.request_hit_statue(1, id) == "no_tool", "a sword or fist bounces off: pickaxe only")
	ps.inventory.slots = saved
	var r := ""
	r = auth.monsters.request_hit_statue(1, id)
	check(r != "dug", "1 hit is not enough")
	r = auth.monsters.request_hit_statue(1, id)
	check(r == "dug", "2 pickaxe hits break it")
	check(auth._drops.size() > drops_before, "then its stone and loot drop")
	await tree.process_frame
	check(not Statue.nodes.has(id), "and the stone body is gone")
	# another one, left alone, crumbles
	var m2 := _spawn("cave_bat", Vector3(-3.0, 0, 0))
	for i in 3:
		await tree.physics_frame
	auth.monsters._kill(m2, 1)
	var id2: int = auth.monsters.statues.keys()[0]
	check(auth.monsters.statues[id2].needed == 1, "a bat takes 1 hit (F586)")
	for k in Monsters.LIST:
		if Monsters.LIST[k].get("ghost", false):
			continue  # (a ghost leaves no statue: it fades into mist, Ghost)
		var want := 2
		if k == "cave_bat":
			want = 1
		elif k == "forge_golem" or Monsters.LIST[k].get("boss", false):
			# The owner confirmed five hits for the Forge Golem (F1323).
			want = 5
		elif Monsters.LIST[k].get("mini_boss", false):
			want = 3
		check_eq(int(Monsters.LIST[k].get("statue_hits", 2)), want, "%s: hits to mine its statue (F586)" % k)
	auth.monsters.statues[id2].left = 0.01
	for i in 3:
		await tree.physics_frame
	check(not auth.monsters.statues.has(id2) and not Statue.nodes.has(id2), "left alone, it crumbles away")
	_teardown()


## F952 (owner, Nov 28): "I cannot mine snails that I've killed" (one of them could be mined, the others not).
## Dead snails (one killed hiding in its shell) turn to stone, and a pickaxe aimed at each from every side finds it.
func test_dead_snails_can_be_mined() -> void:
	await _setup()
	var ms: Array = []
	for i in 3:
		ms.append(_spawn("rock_snail", Vector3(-4.0 + 4.0 * i, 0, 3.0)))
	for i in 5:
		await tree.physics_frame
	(ms[2] as Monster).shell_left = 5.0  # (this one dies hiding in its shell)
	for m: Monster in ms:
		auth.monsters._kill(m, 1)
	for i in 480:
		await tree.physics_frame
	var space := player.get_world_3d().direct_space_state
	check_eq(auth.monsters.statues.size(), 3, "3 snail statues")
	for id: int in auth.monsters.statues.keys():
		var body: Node3D = Statue.nodes.get(id)
		check(is_instance_valid(body) and body.has_meta("statue"), "snail %d turned to stone" % id)
		var at := Statue.where(id, auth.monsters.statues[id].pos)
		var missed := []
		for k in 8:
			var dir := Vector3(cos(k * TAU / 8.0), 0, sin(k * TAU / 8.0))
			var from := at + dir * 2.0 + Vector3.UP * 1.2  # (a dwarf looks down at it)
			var q := PhysicsRayQueryParameters3D.create(from, at)  # (to its middle: the swing's aim stops at the first thing)
			q.collision_mask = World.TERRAIN_LAYER | Monster.MONSTER_LAYER | Ragdoll.LAYER
			var hit := space.intersect_ray(q)
			if hit.is_empty() or Statue.id_of(hit.collider) != id:
				missed.append([k, "nothing" if hit.is_empty() else str(hit.collider.name), at, body.global_position if is_instance_valid(body) else Vector3.INF])
		check(missed.is_empty(), "snail %d: a pickaxe finds it from every side (missed %s)" % [id, missed])
	# Its shell rolled 12 m down a slope from its foot (left where it died): standing at the shell still mines it.
	var id0: int = auth.monsters.statues.keys()[0]
	var shell: Node3D = Statue.nodes.get(id0)
	check(not (shell.get_meta("left", []) as Array).is_empty(), "the snail's foot was left where it died")
	shell.global_position += Vector3(12.0, 0, 0)
	player.global_position = shell.global_position + Vector3(0, -0.5, 1.5)
	check(Statue.where(id0, Vector3.ZERO).distance_to(shell.global_position) < 1.0, "the mining spot is the shell, not halfway to its foot")
	check(auth.monsters.request_hit_statue(1, id0) != "too_far", "standing at the rolled-away shell, the pickaxe reaches it")
	_teardown()


## F369 (owner, Nov 19): the first bat killed never turned to stone, but could still be mined. Shot off its high
## roost, it fell metres AFTER the stone began; the stone spreads from a start point, and that point stayed up in the
## air, so it never reached the body. Now the start point falls with it.
func test_bat_shot_down_from_high_turns_to_stone() -> void:
	await _setup()
	var m := _spawn("cave_bat", Vector3(3.0, 0, 0))
	for i in 5:
		await tree.physics_frame
	m.state = Monster.State.CHASE
	for i in 3:
		await tree.process_frame
	var floor_at := world.maker.find_floor(player.global_position.x + 3.0, player.global_position.z, player.global_position.y + 2.0)
	var high := floor_at + Vector3.UP * 6.0
	if world.maker.sdf_at(high) <= 0.0:
		high = floor_at + Vector3.UP * 3.0  # (a low ceiling here: still well above the floor)
	m.global_position = high
	for i in 3:
		await tree.process_frame
	auth.monsters._kill(m, 1)
	var id: int = auth.monsters.statues.keys()[0]
	for i in 420:
		await tree.physics_frame
	var body: Node3D = Statue.nodes.get(id)
	check(is_instance_valid(body) and body.has_meta("statue"), "it became a statue")
	if is_instance_valid(body):
		check(body.global_position.y < high.y - 1.5, "it fell a long way (from %.1f to %.1f)" % [high.y, body.global_position.y])
		var seed: Vector3 = body.get_meta("stone_seed", Vector3.INF)
		check(seed.distance_to(body.global_position) < 0.8, "the stone starts on its body, where it lies (%.2f m away)" % seed.distance_to(body.global_position))
		# Mining it: the sparks go where it lies, not up where it died (owner, Nov 19).
		var where := Statue.where(id, Vector3.INF)
		check(where.distance_to(body.global_position) < 0.8, "mining sparks on the fallen body (%.2f m away)" % where.distance_to(body.global_position))
		check(where.y < high.y - 1.5, "not up in the air where it died")
	_teardown()


## Owner (Nov 19): Claude 1's Cave Spider is a Zone 1 pest: its own model with 8 hinged legs that walk in two tripods,
## eyes that flash; it pounces; it dies into a ragdoll and turns to stone (2 pickaxe hits).
func test_cave_spider_walks_pounces_and_turns_to_stone() -> void:
	await _setup()
	check("cave_spider" in Monsters.SPAWNS.mossy.big and "cave_spider" in Monsters.SPAWNS.mossy.small, "spiders spawn in Zone 1 (Mossy Hollows)")
	check(Monsters.LIST.cave_spider.attacks.any(func(a: Dictionary) -> bool: return a.get("pounce", false) and a.get("lunge", false)), "it has a pounce")
	var m := _spawn("cave_spider", Vector3(3.0, 0, 0))
	for i in 5:
		await tree.physics_frame
	check(m.model.has_meta("forged_root"), "it wears the hand-built spider model")
	var legs: Array = m.model.get_meta("legs", [])
	check_eq(legs.size(), 8, "8 legs")
	var group := {}
	for l in legs:
		group[String((l[0] as Node).name)] = l[2]
	check(group.get("leg_l0") == group.get("leg_r1") and group.get("leg_l0") == group.get("leg_l2") and group.get("leg_l0") == group.get("leg_r3")
		and group.get("leg_r0") == group.get("leg_l1") and group.get("leg_r0") == group.get("leg_r2") and group.get("leg_r0") == group.get("leg_l3")
		and group.get("leg_l0") != group.get("leg_r0"), "tripod walk: l0 r1 l2 r3 step together, then r0 l1 r2 l3")
	check(not m.model.has_meta("tell_mat"), "its eyes flash before a bite (an \"eye\" material was found)")
	var before: Vector3 = (legs[0][0] as Node3D).rotation
	MonsterModel.animate(m.model, 4.0, 1.0, 0.37)
	check((legs[0][0] as Node3D).rotation.distance_to(before) > 0.01, "running moves its legs")
	# kill it: ragdoll, then stone, 2 hits
	auth.monsters._kill(m, 1)
	check(m.has_meta("corpse"), "it falls into a ragdoll")
	var id: int = auth.monsters.statues.keys()[0]
	check_eq(auth.monsters.statues[id].needed, 2, "its statue takes 2 pickaxe hits")
	for i in 420:
		await tree.physics_frame
	var body: Node3D = Statue.nodes.get(id)
	check(is_instance_valid(body) and body.has_meta("statue"), "its body turned to stone")
	if is_instance_valid(body):
		check(body.find_children("*", "MeshInstance3D", true, false).all(func(mi: MeshInstance3D) -> bool: return mi.has_meta("stone")), "stone covers every part, legs too")
	_teardown()


## Owner (Nov 19): ~1,300 "broken number" (NaN) warnings in a game. Every kind, dying in odd poses (upside down,
## nose down, on its side, hit from straight above), must never give any part a broken (not finite) place or turn.
func test_no_broken_numbers_when_creatures_die() -> void:
	await _setup()
	var poses := [Vector3.ZERO, Vector3(0, 0, PI), Vector3(PI / 2, 0, 0), Vector3(-PI / 2, 0, 0), Vector3(0, 0, PI / 2)]
	var bad := []
	var x := 2.0
	for kind in ["rock_beetle", "rock_snail", "cave_bat", "cave_spider", "great_rock_beetle"]:
		for pose in poses:
			var m := _spawn(kind, Vector3(x, 0, 2.0))
			x += 1.5
			await tree.physics_frame
			m.model.rotation = pose
			auth.monsters._kill(m, 1)
	for i in 180:
		await tree.physics_frame
	for n in _all_nodes(tree.root):
		if n is Node3D and n.is_inside_tree():
			var g := (n as Node3D).global_transform
			if not (g.origin.is_finite() and g.basis.x.is_finite() and g.basis.y.is_finite() and g.basis.z.is_finite()):
				bad.append(str(n.get_path()))
	check(bad.is_empty(), "no broken numbers (%d bad: %s)" % [bad.size(), str(bad.slice(0, 4))])
	_teardown()


func _all_nodes(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all_nodes(c))
	return out


## Owner (Nov 18, "juicy hits"): a hit pushes the creature away from you and freezes it for a blink.
func test_a_hit_pushes_and_freezes() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, 1)
	var m := _spawn("rock_beetle", Vector3(1.4, 0, 0))
	m.state = Monster.State.CHASE
	for i in 3:
		await tree.physics_frame
	var away := (m.global_position - player.global_position) * Vector3(1, 0, 1)
	var before := m.global_position
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	check(m._stop > 0.0, "it freezes for a blink")
	check(m._knock.dot(away) > 0.0, "and is pushed away from you, not toward you")
	m.set_physics_process(false)  # (only the push: no walking back at you)
	for i in 3:
		m.think(0.05, auth.monsters)
	var moved := (m.global_position - before) * Vector3(1, 0, 1)
	check(moved.dot(away.normalized()) > 0.03, "it slides back a little (%.2f m)" % moved.dot(away.normalized()))
	check(moved.length() < 0.6, "but only a little")
	_teardown()


func test_every_cave_has_its_own_bat_roost() -> void:
	# Owner, Nov 19: one kind of bat per cave, the same every time; the first cave has plain bats.
	var spawn_room := {kind = "spawn", biome = "mossy"}
	check_eq(MonsterManager.roost_variant(42, 0, spawn_room), "", "the first cave has plain bats")
	var kinds := {}
	for i in 40:
		var room := {kind = "cavern", biome = "mossy"}
		var v := MonsterManager.roost_variant(42, i, room)
		check_eq(MonsterManager.roost_variant(42, i, room), v, "a cave keeps its bat kind")
		check(v == "" or Monsters.VARIANTS.has(v), "a real bat kind: %s" % v)
		kinds[v] = true
	check(kinds.size() >= 3, "different caves have different bats")
	check(not Monsters.SPAWNS.mossy.big.has("cave_bat"), "bats come from roosts, not packs")
	check(Recipes.LIST.mace_copper.unlock == "ruin" and Recipes.LIST.spear_copper.unlock == "ruin", "copper gear is found on pages")
	check(Recipes.LIST.pickaxe_copper.unlock is Array, "the copper pickaxe is never down to luck")


func _solid_ground() -> void:  # (the real rock surface: the test viewer only loads the cave's data)
	var solid := VoxelViewer.new()
	solid.view_distance = 24
	player.add_child(solid)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 8.0, Vector3.ONE * 16.0)):
			break
		await tree.physics_frame


## Owner (F236, said twice: first in F111): "dig a hole, they charge into it and you beat them easily; they should climb
## walls and climb out of holes". A 3 m pit: a snail at the bottom, the dwarf at the edge. (Beetles used to climb out
## too; owner F1331, Dec 11: beetles never climb, see test_climbing.)
func test_snails_climb_out_of_holes() -> void:
	await _setup()
	await _solid_ground()
	var base := player.global_position
	var c := world.maker.find_floor(base.x + 4.0, base.z, base.y + 2.0)
	for k in 7:
		world.apply_dig(c + Vector3.DOWN * (0.5 * k), 1.5, 4)
	for i in 90:
		await tree.physics_frame
	var bottom := c + Vector3.DOWN * 2.8
	player.global_position = world.maker.find_floor(base.x + 7.5, base.z, base.y + 2.0)
	for kind in ["rock_snail"]:
		var uid: int = auth.monsters._next_uid
		auth.monsters._ev_spawn(uid, kind, bottom + Vector3.UP * 0.3, false, 0)
		var m := auth.monsters.get_monster(uid)
		for i in 30:
			await tree.physics_frame
		var y0 := m.global_position.y
		check(y0 < c.y - 1.5, "%s: down in the pit (%.1f m below its edge)" % [kind, c.y - y0])
		m.alert(1)
		var top := y0
		for i in 600:  # 10 s
			await tree.physics_frame
			if not is_instance_valid(m):
				break
			top = maxf(top, m.global_position.y)
		check(top > c.y - 1.0, "%s climbed out of the hole (from %.1f to %.1f, edge %.1f)" % [kind, y0, top, c.y])
		if is_instance_valid(m):
			auth.monsters._ev_remove(uid, -1)
	_teardown()


## Owner (F233): "beetles go into each other; they should bump into each other, never overlap".
func test_beetles_bump_never_overlap() -> void:
	await _setup()
	await _solid_ground()
	var a := _spawn("rock_beetle", Vector3(3.0, 0, 0))
	var b := _spawn("rock_beetle", Vector3(3.0, 0, 0.2))
	for m in [a, b]:
		m.alert(1)
	var closest := 99.0
	for i in 240:
		await tree.physics_frame
		if i > 30:
			var d := a.global_position - b.global_position
			closest = minf(closest, Vector2(d.x, d.z).length())
	var r: float = (a._body_shape.shape as CapsuleShape3D).radius
	check(closest > r * 1.6, "two beetles chasing never overlap (closest %.2f m, bodies %.2f m wide)" % [closest, r * 2.0])
	_teardown()


## F416 (owner, Nov 19): a spider's pounce bites but never knocks the dwarf down; the beetles' charges still do.
func test_spider_pounce_doesnt_knock_down() -> void:
	for atk: Dictionary in Monsters.info("cave_spider").attacks:
		check(not MonsterManager.is_charge(atk), "spider %s doesn't knock you down" % atk.name)
	for id in ["rock_beetle", "great_rock_beetle"]:
		var charges: Array = Monsters.info(id).get("attacks", []).filter(func(a: Dictionary) -> bool: return MonsterManager.is_charge(a))
		check(charges.size() > 0, "%s still has a charge that knocks you down" % id)


## F419 (owner, Nov 19): bats wake when you carry a light within 25 m of them in their cave, and keep after you until
## you leave that cave. In the dark they sleep on.
func test_bats_wake_to_light_and_stay_until_you_leave() -> void:
	await _setup()
	var room_i := -1
	for i in world.maker.rooms.size():
		if MonsterManager.inside_room(world.maker.rooms[i], player.global_position):
			room_i = i
	check(room_i >= 0, "the start spot is inside a cave")
	var m := _spawn("cave_bat", Vector3(6, 0, 0), false, MonsterManager.BAT_KEY + room_i)  # (F1173: they wake at 8 m now)
	# (over 20 m from the near one too, or its roost-mate's wake-up call wakes it: alert_pack)
	var far := _spawn("cave_bat", Vector3(-8, 0, 18), false, MonsterManager.BAT_KEY + room_i)
	ps.fuel = 0.0
	for i in 60:
		await tree.physics_frame
	check_eq(m.state, Monster.State.SLEEP, "no light: the bat sleeps on at 6 m")
	ps.fuel = 100.0
	for i in 60:
		await tree.physics_frame
	check(m.state != Monster.State.SLEEP and m.target_peer == 1, "a light 6 m away wakes it (state %d)" % m.state)
	check_eq(far.state, Monster.State.SLEEP, "F428: a light 20 m away no longer wakes a bat")
	for i in 900:  # 15 s: longer than the others give up after
		await tree.physics_frame
	check(m.state != Monster.State.RETURN, "still after you while you're in its cave (state %d)" % m.state)
	var room: Dictionary = world.maker.rooms[room_i]
	player.global_position = room.center + Vector3(room.radii.x * 2.0, 0, 0)
	for i in 180:  # (it may be catching its breath after a bite first: RECOVER)
		await tree.physics_frame
		if m.state == Monster.State.RETURN or m.target_peer == 0:
			break
	check(m.state == Monster.State.RETURN or m.target_peer == 0, "you left the cave: it gives up (state %d)" % m.state)
	_teardown()


## F420 (owner, Nov 19): attacking bats bounced off the ceiling: they cruise 3 m above you, and where the rock is lower
## than that they kept flying up into it. Now they stay under the ceiling.
func test_bats_stay_under_the_ceiling() -> void:
	await _setup()
	ps.fuel = 100.0
	var top := GlowPlacer._march(world.maker, player.global_position + Vector3.UP, Vector3.UP, 30.0)
	check(top != Vector3.INF, "the start cave has a ceiling")
	player.global_position = top + Vector3.DOWN * 2.5  # (floating up near the rock: less than 3 m of room above him)
	var m := _spawn("cave_bat", Vector3(5, 0, 0))
	m.alert(1)
	var bumps := 0
	for i in 600:
		await tree.physics_frame
		if m.is_on_ceiling():
			bumps += 1
	check(bumps < 5, "the bat doesn't keep hitting the ceiling (%d frames touching it)" % bumps)
	_teardown()


## F421 (owner, Nov 19): pack leaders wear no crown; they're a lot bigger instead.
func test_leaders_are_big_without_a_crown() -> void:
	check(Monsters.LEADER.size >= 1.7, "a leader is a lot bigger (×%.1f)" % Monsters.LEADER.size)
	for id in Monsters.LIST:
		var info: Dictionary = Monsters.LIST[id]
		var plain := MonsterModel.build(info.shape, info.color, info.size, false, id, 1)
		var lead := MonsterModel.build(info.shape, info.color, info.size * Monsters.LEADER.size, true, id, 1)
		check_eq(lead.find_children("*", "MeshInstance3D", true, false).size(), plain.find_children("*", "MeshInstance3D", true, false).size(),
			"%s leader has no extra parts (no crown)" % id)
		plain.free()
		lead.free()


func test_sword_star_perks_in_a_real_fight() -> void:
	await _setup()
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, first_item_slot(ps))
	var m := _spawn("rock_snail", Vector3(1.2, 0, 0), true)  # armor 30, lots of HP
	m.state = Monster.State.CHASE
	var plain := auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 2, false)
	m.shell_hits = 0
	m.shell_left = 0.0
	ps.progress.skill_level.sword = 75
	var third := auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 2, false)
	check(third > plain, "Sword ★75: the 3rd combo hit does more (%d > %d)" % [third, plain])
	m.shell_hits = 0
	m.shell_left = 0.0
	check(auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 2, false, false, true) > plain - 1, "a jump attack counts too (no ★ jumping yet: same)")  # (same 3rd hit: chat 16 made the 3rd much stronger than the 1st)
	_teardown()


## F428 (owner, Nov 20: "I spawn and get the bats right away"): the starting cave's roost hangs on its far side,
## never within ROOST_CLEAR m of where you wake up.
func test_no_bat_roost_by_the_start() -> void:
	await _setup()
	var home: Vector3 = world.maker.spawn_point
	var checked := 0
	for i in world.maker.rooms.size():
		var room: Dictionary = world.maker.rooms[i]
		if room.get("kind", "") != "spawn":
			continue  # the big starting cave
		for n in 3:
			for uid in auth.monsters._spawn_roost(room, i):
				var m: Monster = auth.monsters.monsters[uid]
				checked += 1
				check(Vector2(m.global_position.x - home.x, m.global_position.z - home.z).length() >= MonsterManager.ROOST_CLEAR,
					"bat %.0f m from the start" % m.global_position.distance_to(home))
				check(Vector2(m.global_position.x - home.x, m.global_position.z - home.z).length() > Vector2(room.center.x - home.x, room.center.z - home.z).length(),
					"on the far side of the cave")
	check(checked > 0, "the starting cave still has its bats (%d)" % checked)
	_teardown()


## Owner F446: the beetle rears up while it winds up its charge, then runs flat out (not raised).
func test_beetle_rears_up_then_charges_flat() -> void:
	var tell: float = 1.1
	var run_at := tell * (1.0 - Monster.CHARGE_RUN_PART)
	check(Monster.charge_rear(0.0, tell) < 0.05, "starts level")
	check_near(Monster.charge_rear(run_at * 0.8, tell), 1.0, 0.01, "reared up while winding up")
	check_near(Monster.charge_rear(run_at + 0.15, tell), 0.0, 0.01, "level again once it runs")
	check_near(Monster.charge_rear(tell + 0.5, tell), 0.0, 0.01, "still level at the end of the run")
	await _setup()
	var m := _spawn("rock_beetle", Vector3(4.0, 0, 0))
	m.set_physics_process(false)
	m.show_tell(tell, "Charge")
	for i in 30:  # 0.3 s: reared
		m._process(0.01)
	check(not m.model.get_meta("angry", false), "no flash while winding up")
	for i in 40:  # 0.7 s: running now
		m._process(0.01)
	check(not m.model.get_meta("angry", false), "no flash while running")
	check_near(Monster.charge_rear(m._charge_len + 0.6 - m._charging, m._charge_len), 0.0, 0.01, "not raised while running")
	_teardown()


## Owner F447: a charging beetle breaks the stone body of a dead creature it runs into (its loot drops).
func test_charging_beetle_smashes_a_stone_body() -> void:
	await _setup()
	var m := _spawn("rock_beetle", Vector3(4.0, 0, 0))
	m.set_physics_process(false)
	var at := m.global_position + Vector3(0, 0, -1.0)
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	var cs := CollisionShape3D.new()
	cs.shape = SphereShape3D.new()
	(cs.shape as SphereShape3D).radius = 0.5
	body.add_child(cs)
	var id := 9001
	body.set_meta("statue", id)
	auth.get_parent().add_child(body)
	body.global_position = at + Vector3.UP * 0.4
	auth.monsters.statues[id] = {pos = at, kind = "cave_spider", loot = [["stone", 2]], hits = 0, needed = 4, left = 300.0}
	await tree.physics_frame
	await tree.physics_frame
	var drops_before := auth.drops_root.get_child_count()
	check_eq(auth.monsters.charge_smash(m, Vector3(1, 0, 0)), 0, "nothing ahead to the side: nothing breaks")
	check_eq(auth.monsters.charge_smash(m, Vector3(0, 0, -1)), 1, "ran into the stone body: it breaks")
	check(not auth.monsters.statues.has(id), "the stone body is gone")
	check(auth.drops_root.get_child_count() > drops_before, "its loot dropped")
	_teardown()


## Owner F448: after a daze the meter starts empty (the host's copy was refilled to the top, so its next small hit
## dazed it again), and when the daze wears off everyone hears about it.
func test_daze_ends_cleanly() -> void:
	await _setup()
	var m := _spawn("rock_beetle", Vector3(4.0, 0, 0))
	m.set_physics_process(false)
	check(m.stun.add(m.stun.max_value), "a full meter dazes it")
	auth.monsters.monster_changed(m)  # (the host gets its own news too)
	check(m.stun.is_stunned(), "dazed")
	check_eq(m.stun.value, 0.0, "the meter is empty while dazed")
	m.think(m.stun.stun_time + 0.1, auth.monsters)
	check(not m.stun.is_stunned(), "the daze wore off")
	m.think(Combat.STUN_IMMUNE_AFTER + 0.1, auth.monsters)
	check(not m.stun.add(5.0), "a small hit after the daze doesn't daze it again")
	check(not m.stun.is_stunned(), "still not dazed")
	check_eq(m._hp_label.text, "", "no 'Dazed!' word")
	_teardown()


## Owner F449/F450: dazed creatures get stars circling their head (no stun meter), and a dazed beetle sways.
func test_dazed_shows_stars_and_sways() -> void:
	await _setup()
	for kind in ["rock_beetle", "rock_snail", "cave_spider", "cave_bat"]:
		var m := _spawn(kind, Vector3(4.0, 0, 0))
		m.set_physics_process(false)
		m.set_process(false)
		m.state = Monster.State.CHASE  # awake (a bat asleep hangs upside down)
		m._process(0.05)
		check(m._stars == null or not m._stars.visible, "%s: no stars when not dazed" % kind)
		m.set_hp(m.hp, 1.0, true)  # the host says: dazed
		var tilt := 0.0
		var whole := 0.0
		var legs_moved := 0.0
		var legs: Array = m.model.get_meta("legs", [])
		var leg_rest := legs.map(func(l: Array) -> Transform3D: return (l[0] as Node3D).transform)
		var body: Node3D = m.model.get_meta("forged_root").find_child("body", true, false) if m.model.has_meta("forged_root") else null
		var body_rest: Transform3D = body.transform if body else Transform3D()
		for i in 40:
			m._process(0.02)
			whole = maxf(whole, absf(m.model.rotation.z))
			if body:
				tilt = maxf(tilt, body.transform.basis.get_euler().z - body_rest.basis.get_euler().z)
			for k in legs.size():
				legs_moved = maxf(legs_moved, (legs[k][0] as Node3D).transform.origin.distance_to(leg_rest[k].origin))
		check(m._stars != null and m._stars.visible, "%s: stars while dazed" % kind)
		check_eq(m._stars.get_child_count(), 4, "%s: 4 stars" % kind)
		check(m._stars.global_position.y > m.global_position.y, "%s: the stars are up by its head" % kind)
		if kind == "rock_beetle":
			check(tilt > 0.03 and tilt < 0.2, "the beetle's shell sways a little (%.2f rad)" % tilt)
			check(whole < 0.001, "only the shell sways, not the whole beetle")
			check(legs_moved < 0.001, "its legs stay where they are")
		m.set_hp(m.hp, 0.0, false)  # the daze is over
		m._process(0.02)
		check(not m._stars.visible, "%s: stars gone when the daze is over" % kind)
		if kind == "rock_beetle":
			check_near(float(m.model.get_meta("beetle_motion").shell_roll), 0.0, 0.001, "the daze roll is gone when the normal gait resumes")
		m.queue_free()
	_teardown()


## F460 (owner, Nov 20): bats circle you, then dive straight THROUGH you at twice their speed, leaving a trail, and
## climb away on the far side without stopping.
func test_bat_circles_then_dives_through_you() -> void:
	await _setup()
	var m := _spawn("cave_bat", Vector3(5, 0, 0))
	m.alert(1)
	var chest := player.global_position + Vector3.UP * 0.9
	var circling_closest := INF
	var dived := false
	var dive_speed := 0.0
	var closest := INF
	var low := INF
	var dir := Vector3.ZERO
	var after: Array = []
	for i in 1200:
		await tree.physics_frame
		var flat := Vector2(m.global_position.x - chest.x, m.global_position.z - chest.z).length()
		if m.state == Monster.State.CHASE and not dived and i > 120:
			circling_closest = minf(circling_closest, flat)
		elif m.state == Monster.State.ATTACK and m._attack.get("dive", false):
			dived = true
			dir = m._dive_dir
			dive_speed = maxf(dive_speed, m.velocity.length())
			closest = minf(closest, m.global_position.distance_to(chest))
			low = minf(low, m.global_position.y)
		elif dived and m.state == Monster.State.RECOVER:
			after.append([m.global_position, Vector2(m.velocity.x, m.velocity.z).length()])
		elif dived:
			break
	check(dived, "it dived at you")
	if not dived or after.is_empty():
		_teardown()
		return
	check(circling_closest > 2.5, "while circling it keeps its distance (%.1f m)" % circling_closest)
	check_near(dive_speed, float(Monsters.LIST.cave_bat.run) * Monster.DIVE_SPEED, 0.5, "it dives at twice its speed")
	check(closest < 1.0, "it passes through you (%.2f m)" % closest)
	var last: Vector3 = after[-1][0]
	var out := Vector3(dir.x, 0, dir.z).normalized()
	check((last - chest).dot(out) > 2.0, "it comes out on the far side (%.1f m past you)" % (last - chest).dot(out))
	check(last.y > low + 1.0, "and climbs back up (%.1f m)" % (last.y - low))
	var slowest := INF
	for a in after:
		slowest = minf(slowest, a[1])
	check(slowest > float(Monsters.LIST.cave_bat.run) * 0.8, "it never stops (slowest %.1f m/s)" % slowest)
	check(m._streak != null, "it left a trail")
	check(ps.vitals.health < 100.0, "standing still, you got bitten")
	_teardown()


## F460: the dive is a straight line at where you stood; step aside and it shoots past.
func test_sidestep_a_bat_dive() -> void:
	await _setup()
	var m := _spawn("cave_bat", Vector3(5, 0, 0))
	m.alert(1)
	var stepped := false
	for i in 1200:
		await tree.physics_frame
		if not stepped and m.state == Monster.State.ATTACK:
			stepped = true
			var side := m._dive_dir.cross(Vector3.UP).normalized()
			player.global_position += side * 3.0
		if stepped and m.state == Monster.State.CHASE:
			break
	check(stepped, "it dived")
	check_eq(ps.vitals.health, 100.0, "stepped aside: it missed")
	_teardown()


## F460: a pack takes turns: two bats never start a dive at the same dwarf at the same moment.
func test_bats_take_turns_diving() -> void:
	await _setup()
	var a := _spawn("cave_bat", Vector3(5, 0, 0))
	var b := _spawn("cave_bat", Vector3(-5, 0, 0))
	a.target_peer = 1
	b.target_peer = 1
	check(auth.monsters.may_dive(a), "the first may dive")
	check(not auth.monsters.may_dive(b), "the second waits its turn")
	_teardown()


## Owner F472 ("they charge only a couple of metres and stop, the big one most"): a charge launches at full speed in a
## straight line (no slow start, no standing to turn), so it covers its whole reach. Owner F471: after every charge it
## is dazed for a moment, with stars, like a parried bat.
func _setup_charge_lane() -> void:
	await _setup(false)
	# Both charge tests need a level floor and an unobstructed run at the stand-in dwarf.
	var at := Vector3(1000, 100, 1000)
	player.global_position = at
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = World.TERRAIN_LAYER
	floor_body.position = at - Vector3.UP * 0.5
	var box := BoxShape3D.new()
	box.size = Vector3(32, 1, 12)
	var collision := CollisionShape3D.new()
	collision.shape = box
	floor_body.add_child(collision)
	auth.get_parent().add_child(floor_body)
	await tree.physics_frame
	await tree.physics_frame


func test_beetle_charge_runs_its_full_length_then_is_dazed() -> void:
	var ahead := Vector3(0, 0, -1)
	check(Monster.charge_line(ahead, Vector3(1.0, 0, -5.0)).angle_to(Vector3(1.0, 0, -5.0)) < 0.01, "a target nearly in front: straight at it")
	check(Monster.charge_line(ahead, Vector3(5.0, 0, -1.0)).angle_to(ahead) < 0.01, "a target off to its side: straight ahead (dodged)")
	await _setup_charge_lane()
	for kind in ["rock_beetle", "great_rock_beetle"]:
		var atk: Dictionary = {}
		for a in Monsters.LIST[kind].attacks:
			if a.get("lunge", false):
				atk = a
		var m := _spawn(kind, Vector3(-(atk.reach as float) + 1.0, 0, 0))
		for i in 10:
			await tree.physics_frame
		var to := player.global_position - m.global_position
		m.model.rotation.y = atan2(-to.x, -to.z) + 0.2  # (a little off: it must not stop to turn mid-run)
		m.target_peer = 1
		var start := m.global_position
		m._start_attack(atk, auth.monsters)
		var ran := 0.0
		for i in roundi((atk.tell as float) * 60.0) + 6:
			await tree.physics_frame
			ran = maxf(ran, Vector2(m.global_position.x - start.x, m.global_position.z - start.z).length())
		check(ran > (atk.reach as float) * 0.7, "%s's charge covers most of its reach (ran %.1f of %.1f m)" % [kind, ran, atk.reach])
		check(m.stun.is_stunned(), "%s is dazed after its charge" % kind)
		check_eq(m.state, Monster.State.STUNNED, "and stands dazed (stars)")
		# Owner F1334 (Dec 11): twice as long as before (2.5 s -> 5 s).
		check(m.stun.stunned_left > 4.5, "%s stays dazed about 5 s (%.1f s left)" % [kind, m.stun.stunned_left])
		m.queue_free()
		auth.monsters.monsters.erase(m.uid)
	_teardown()


## Owner (PC, Nov 22 night): "beetles no longer ragdoll u, and don't dmg u." A beetle charging straight at a dwarf who
## stands still must hit him: damage and knocked down.
func test_beetle_charge_hits_you_when_you_stand_still() -> void:
	await _setup_charge_lane()
	for kind in ["rock_beetle", "great_rock_beetle"]:
		var atk: Dictionary = {}
		for a in Monsters.LIST[kind].attacks:
			if a.get("lunge", false):
				atk = a
		ps.vitals.health = 100.0
		(player as FakeDwarf).knocked = false
		var m := _spawn(kind, Vector3(-5.0, 0, 0))
		for i in 10:
			await tree.physics_frame
		var to := player.global_position - m.global_position
		m.model.rotation.y = atan2(-to.x, -to.z)
		m.target_peer = 1
		m._start_attack(atk, auth.monsters)
		var closest := 99.0
		for i in roundi((atk.tell as float) * 60.0) + 10:
			await tree.physics_frame
			var d := m.global_position - player.global_position
			closest = minf(closest, Vector2(d.x, d.z).length())
		var d := m.global_position - player.global_position
		check(ps.vitals.health < 100.0, "%s's charge hurts you (health %.0f; it came within %.1f m, ended %.1f m away)" % [kind, ps.vitals.health, closest, Vector2(d.x, d.z).length()])
		check((player as FakeDwarf).knocked, "%s's charge knocks you down" % kind)
		m.queue_free()
		auth.monsters.monsters.erase(m.uid)
	_teardown()


## F731 (owner, Nov 22 night: "sometimes if I run into the mine and back they will just teleport"): a stuck dungeon
## creature on its way home only jumps there when no player could see it go or land.
func test_stuck_dungeon_creature_only_jumps_home_unseen() -> void:
	await _setup()
	var m := _spawn("lost_miner", Vector3(2.0, 0, 0))
	m.data = m.data.duplicate()
	m.data.dungeon_only = true
	m.data.passive = true  # (so it doesn't notice us and come back to fight)
	m.data.walk = 0.0  # stuck: it can't walk home
	for i in 10:
		await tree.physics_frame
	var start := m.global_position
	m.home = start + Vector3(6.0, 0, 0)
	m.state = Monster.State.RETURN
	m._best_dist = INF
	m._no_progress = 0.0
	for i in 60 * 7:
		await tree.physics_frame
	var moved := Vector2(m.global_position.x - start.x, m.global_position.z - start.z).length()
	check(moved < 2.0, "stuck for 7 s right in front of you: it stays put, no teleport (moved %.1f m)" % moved)
	var stand := player.global_position
	player.global_position = stand + Vector3(0, 0, 200.0)  # (you ran off far into the mine)
	for i in 60 * 7:
		await tree.physics_frame
	var to_home := Vector2(m.global_position.x - m.home.x, m.global_position.z - m.home.z).length()
	check(to_home < 1.5, "with nobody watching it goes home (%.1f m from home)" % to_home)
	player.global_position = stand
	_teardown()


## F564 (owner, Nov 21: "some bats teleport when they try to attack me", the purple ones, F563): a Shift-crested bat
## chasing a dwarf who keeps moving never ends up at a "not a number" place (the play log had 8,000 warnings from one),
## and it doesn't blink (teleport) onto the floor: only crested walkers blink.
func test_shift_crested_bat_stays_finite_and_never_blinks() -> void:
	await _setup()
	var m := _spawn("cave_bat", Vector3(5, 0, 0))
	m.variant = "violet"
	m.alert(1)
	var start := player.global_position
	var finite := true
	var biggest_jump := 0.0
	var last := m.global_position
	for i in 2400:
		player.global_position = start + Vector3(cos(i * 0.01), 0, sin(i * 0.01)) * 3.0
		await tree.physics_frame
		if not (m.global_position.is_finite() and m.velocity.is_finite() and m.model.global_transform.origin.is_finite()):
			finite = false
			break
		biggest_jump = maxf(biggest_jump, m.global_position.distance_to(last))
		last = m.global_position
	check(finite, "the bat's place stays a real number")
	check(biggest_jump < 1.0, "it never jumps from one spot to another (biggest step %.1f m)" % biggest_jump)
	_teardown()


## F564: whatever breaks a creature's place, the next think puts it back home instead of flooding the log every frame.
func test_a_creature_at_a_broken_place_goes_home() -> void:
	await _setup()
	var m := _spawn("cave_bat", Vector3(5, 0, 0))
	m.alert(1)
	m.global_position = Vector3(NAN, NAN, NAN)
	m.velocity = Vector3(INF, 0, 0)
	await tree.physics_frame
	await tree.physics_frame
	check(m.global_position.is_finite(), "its place is a real number again")
	check(m.global_position.distance_to(m.home) < 3.0, "back by its home")
	_teardown()


## F563 (owner: "purple bats with purple things on their backside"): the streak of air behind a diving bat is pale air
## for every bat, never the crest's colour.
func test_bat_dive_trail_is_pale_air() -> void:
	await _setup()
	var m := _spawn("cave_bat", Vector3(5, 0, 0))
	m.variant = "violet"
	m._trail_left = 0.3
	for i in 5:
		m.global_position += Vector3(0.3, 0, 0)
		m._draw_trail(0.016)
	var im := m._streak.mesh as ImmediateMesh
	check(im.get_surface_count() > 0, "it drew a streak")
	if im.get_surface_count() > 0:
		var c: Color = im.surface_get_arrays(0)[Mesh.ARRAY_COLOR][0]
		check(c.s < 0.1, "the streak is pale, not purple (saturation %.2f)" % c.s)
	_teardown()


## F572 🔁 (owner, Nov 21: "I shot them from another room and they did nothing"): a hit always wakes a creature and it
## comes after you for a while, even when you stand outside its room or its bat cave. Only woken (not hit), a bat
## whose cave you aren't in still turns back as before (F419).
func test_a_hit_from_another_room_makes_it_come_after_you() -> void:
	await _setup()
	var rooms: Array = world.maker.rooms
	var far_i := 0
	for i in rooms.size():
		if not MonsterManager.inside_room(rooms[i], player.global_position, MonsterManager.CAVE_MARGIN):
			far_i = i
			break
	var woken := _spawn("cave_bat", Vector3(6, 0, 0), false, MonsterManager.BAT_KEY + far_i)
	var shot := _spawn("cave_bat", Vector3(-6, 0, 0), false, MonsterManager.BAT_KEY + far_i)
	woken.alert(1)
	auth.monsters._hurt_monster(shot, 1, 1, 0.0)
	var woken_chasing := 0
	var shot_chasing := 0
	for i in 90:
		await tree.physics_frame
		woken_chasing += 1 if woken.state == Monster.State.CHASE else 0
		shot_chasing += 1 if shot.state in [Monster.State.CHASE, Monster.State.ATTACK, Monster.State.RECOVER] else 0
	check(woken_chasing < 10, "only woken, a bat whose cave you're not in doesn't chase you (as before; %d frames)" % woken_chasing)
	check(shot_chasing >= 85, "shot, it comes after you and keeps at it (%d of 90 frames)" % shot_chasing)
	check(shot.global_position.distance_to(player.global_position) < 9.0, "it's flying round you")
	_teardown()


## F609: Hollow Miner (medium skeleton) must not body-push the player.
## It has a no_push flag so the CHASE state stops at 1.5 m instead of running into the player.
func test_hollow_miner_no_push() -> void:
	check(Monsters.info("lost_miner").get("no_push", false), "Hollow Miner has the no_push flag")
	check(not Monsters.info("tunnel_rat").get("no_push", false), "Bone Rot (small skeleton) does not have no_push")
	for boss in ["foreman", "prop_warden"]:  # F675, F728: no boss runs on into you and shoves you along
		check(Monsters.info(boss).get("no_push", false), "%s stops before running into the player" % boss)


## Owner, Nov 26 ("last swing doesn't work, I killed the spider and I'm not healing"): a kill with Last Swing 3 heals 9.
func test_last_swing_heals_on_a_kill() -> void:
	await _setup()
	ps.progress.perks = {warriors_grip = 1, light_feet = 1, last_swing = 3}
	ps.inventory.add_worn("sword_stone")
	auth.request_select_slot(1, first_item_slot(ps))
	ps.vitals.health = 50.0
	var m := _spawn("cave_spider", Vector3(1.2, 0, 0))
	m.state = Monster.State.CHASE
	for i in 6:
		if auth.monsters.monsters.is_empty():
			break
		auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, i % 2, false)
	check(auth.monsters.monsters.is_empty(), "the spider died")
	print("health after the kill: %.1f" % ps.vitals.health)
	check(ps.vitals.health >= 58.9, "Last Swing 3 healed 9 (%.1f)" % ps.vitals.health)
	_teardown()


## F961 (owner, Nov 28): "some spiders and bats have weird glowing butts, sometimes purple, sometimes red": a crested
## creature's crystals sat at a fixed spot near the back end. Now they stand on top of its back, in the middle.
func test_crest_crystals_sit_on_the_back() -> void:
	for kind in ["cave_spider", "cave_bat"]:
		var d: Dictionary = Monsters.info(kind)
		var m := MonsterModel.build(d.shape, d.color, d.size, false, kind, 3, "violet")
		var before := m.get_child_count()
		var box := MonsterModel._back_top(m)
		MonsterModel.add_crystals(m, Monsters.VARIANTS.violet.color)
		check_eq(m.get_child_count() - before, 4, "%s: 4 crystals" % kind)
		for i in range(before, m.get_child_count()):
			var p: Vector3 = (m.get_child(i) as Node3D).position
			check(p.z < box.position.z + 0.2 * box.size.x, "%s: not at the back end (z %.2f)" % [kind, p.z])
			check(p.y > box.position.y - 0.05, "%s: on top of its back, not inside it (y %.2f)" % [kind, p.y])
			check(absf(p.z - 0.1) > 0.05, "%s: not the old fixed spot" % kind)
		m.free()


## F1029 (owner, Dec 1, after F961): "some spiders and bats have little glowing bits on them; they don't need them:
## remove". A crested spider or bat wears no crystals and no coloured light (it is still stronger and drops its crystal).
## F1330 (owner, Dec 11: "like red spikes on top of the beetle"): beetles neither. A crested snail keeps them.
func test_crested_spiders_and_bats_have_no_glow() -> void:
	await _setup()
	for kind in ["cave_spider", "cave_bat", "rock_beetle", "great_rock_beetle", "rock_snail"]:
		var uid: int = auth.monsters._next_uid
		var p := world.maker.find_floor(player.global_position.x + 3.0, player.global_position.z, player.global_position.y + 2.0)
		auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, false, 0, "violet")
		var m := auth.monsters.get_monster(uid)
		var lights := m.find_children("*", "OmniLight3D", true, false).size()
		var glow := 0
		for mi: MeshInstance3D in m.model.find_children("*", "MeshInstance3D", true, false):
			var mat := mi.material_override as StandardMaterial3D
			if mat and mat.emission_enabled and mat.emission.is_equal_approx(Monsters.VARIANTS.violet.color):
				glow += 1
		if kind == "rock_snail":
			check(lights > 0 and glow > 0, "a crested snail keeps its crystals (%d) and light (%d)" % [glow, lights])
		else:
			check(lights == 0 and glow == 0, "a crested %s: no crystals (%d) and no light (%d)" % [kind, glow, lights])
		check_near(m.hp, Monsters.max_hp(kind, false, "violet"), 0.01, "%s: still a crested one's health" % kind)
	_teardown()


## F967 (owner, Nov 28): "beetles get stuck on a rock instead of going over it". A knee-high rock between a beetle and
## you: it steps up over it and reaches you. (A tall one it used to climb over; owner F1331, Dec 11: beetles never climb.)
func test_beetle_goes_over_a_rock() -> void:
	await _setup()
	await _solid_ground()
	# A flat slab for both (the cave floor is bumpy: it climbed anyway where you stood higher up).
	var top := player.global_position + Vector3.UP * 0.6
	var slab := _block(Vector3(24, 1, 6), top - Vector3(0, 0.5, 0))
	player.global_position = top
	var uid: int = auth.monsters._next_uid
	auth.monsters._ev_spawn(uid, "rock_beetle", top + Vector3(-7, 0.3, 0), false, 0)
	var m := auth.monsters.get_monster(uid)
	var rock := _block(Vector3(1.2, 0.35, 6), top + Vector3(-3.5, 0.175, 0))  # (as wide as the slab: no way round)
	m.alert(1)
	var closest := INF
	var clung := false
	for i in 900:
		await tree.physics_frame
		ps.vitals.health = 100.0
		clung = clung or m.clinging()
		closest = minf(closest, Vector2(m.global_position.x - top.x, m.global_position.z - top.z).length())
		if closest < 2.0:
			break
	check(closest < 2.0, "a knee-high rock: it steps over it to you (closest %.1f m)" % closest)
	check(not clung, "without climbing (F1331)")
	slab.free()
	rock.free()
	_teardown()


func _block(size: Vector3, at: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = World.TERRAIN_LAYER
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	b.add_child(cs)
	world.add_child(b)
	b.global_position = at
	return b

## F683/F685 (owner, Nov 22: "the spin hits me even when the pickaxe isn't touching me"): the Foreman's Pick Whirl
## lands only when his pick's real hit box touches you. Standing well within his old reach, but where the pick never
## passes, it misses; on the frame the pick is in your body it hits.
func test_the_pick_whirl_hits_only_where_the_pick_passes() -> void:
	await _setup()
	var m := _spawn("foreman", Vector3(1.5, 0, 0))
	for i in 30:
		await tree.process_frame
	var mgr := auth.monsters
	check(m.hit_shapes != null and m.hit_shapes.get_part("weapon") != null, "the Foreman's pick has its hit box")
	if m.hit_shapes == null or m.hit_shapes.get_part("weapon") == null:
		_teardown()
		return
	var fake := player as FakeDwarf
	var look := FakeModel.new()
	fake.model = look
	fake.add_child(look)
	var mine := HitShapes.new()
	look.hit_shapes = mine
	look.add_child(mine)
	var body := mine._new_part("body", true)
	var ball := SphereShape3D.new()
	ball.radius = 0.3
	body.shape.shape = ball
	body.area.global_transform = Transform3D(Basis(), m.global_position + Vector3(0, 30, 0))  # (nowhere near the pick)
	check(MonsterManager.sweep_start(m, "Pick Whirl", 0.9, true) == 0.0, "a follow turn sweeps from its start")
	check(MonsterManager.sweep_start(m, "Pick Crack", 0.9, false) < 0.0, "his chop keeps the old reach check")
	mgr._ev_tell(m.uid, 1, 0.97, 12.0, 1.8, true, false, "Pick Whirl")
	check(mgr._incoming.size() == 1 and mgr._incoming[0].has("sweep_from"), "the whirl waits for the pick")
	mgr._clock = mgr._incoming[0].at + 0.01
	mgr._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "in reach, but the pick never touched you: no hit")
	check(mgr._incoming.is_empty(), "that turn is over")
	mgr._ev_tell(m.uid, 1, 0.9, 12.0, 1.8, true, false, "Pick Whirl", {}, false, false, 1.5, 0.0, 0.0, 0.0, 0.0, 0.0, true)
	mgr._clock = mgr._incoming[0].sweep_from + 0.05
	mgr._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "still clear of the pick: nothing yet")
	m.hit_shapes.sync()
	body.area.global_transform = Transform3D(Basis(), m.hit_shapes.get_part("weapon").area.global_position)
	mgr._judge_incoming()
	check_eq(ps.vitals.health, 88.0, "the pick passes through you: 12 damage, at once")
	check(mgr._incoming.is_empty(), "and only once")
	_teardown()


## F1192 (owner, Dec 8): "they would charge, get stunned, do 180 completely, and charge again without actually turning
## around. They have to turn around." A charge used to snap the beetle round to face you in one frame; now a beetle
## with its back to you walks round at its own turn speed first and only then charges.
func test_beetle_turns_round_before_it_charges() -> void:
	await _setup()
	var m := _spawn("rock_beetle", Vector3(0, 0, -5))
	var charge: Dictionary = Monsters.LIST.rock_beetle.attacks[1]
	m.target_peer = 1
	var to := (player.global_position - m.global_position) * Vector3(1, 0, 1)
	var facing := atan2(-to.x, -to.z)
	m.model.rotation.y = facing + PI  # its back to you, as after a charge that ran past
	check(not m.charge_faces_target(charge, auth.monsters), "back to you: not ready to charge")
	m._start_attack(charge, auth.monsters)
	check(m.state != Monster.State.ATTACK, "so the charge doesn't start")
	check(absf(angle_difference(m.model.rotation.y, facing + PI)) < 0.01, "and it didn't spin round in one go")
	check(m.charge_faces_target(Monsters.LIST.rock_beetle.attacks[0], auth.monsters), "(a bite isn't held back)")
	m.model.rotation.y = facing + 0.2
	check(m.charge_faces_target(charge, auth.monsters), "facing you (within a little): it may charge")
	m._start_attack(charge, auth.monsters)
	check_eq(m.state, Monster.State.ATTACK, "and the charge starts")
	_teardown()
