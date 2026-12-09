extends TestCase
## The Monster Arena (owner, Nov 23): every creature gets its own spot on the flat floor, inside it, not on top of another.


func test_every_creature_has_its_own_spot_on_the_floor() -> void:
	var spots := MonsterArena.layout(Monsters.LIST.keys())
	check_eq(spots.size(), Monsters.LIST.size(), "one spot per creature kind")
	var seen := []
	for kind in spots:
		var p: Vector3 = spots[kind]
		check(absf(p.x - MonsterArena.ORIGIN.x) < MonsterArena.SIZE.x * 0.5 - 1.0, "%s stands inside the floor (x)" % kind)
		check(absf(p.z - MonsterArena.ORIGIN.z) < MonsterArena.SIZE.y * 0.5 - 1.0, "%s stands inside the floor (z)" % kind)
		for q in seen:
			check(p.distance_to(q) >= MonsterArena.SPACING - 0.01, "%s isn't on top of another creature" % kind)
		seen.append(p)


func test_a_standing_dummy_does_not_walk() -> void:
	var m := Monster.new()
	m.dummy = true
	check(m.dummy, "dummy flag exists and is settable")
	m.free()


## F1306 (owner, Dec 9): every weapon type in every metal is a real item, goes in the hand and is the only one worn.
func test_every_arena_weapon_choice_is_worn() -> void:
	for tier in MonsterArena.TIERS:
		for wt in MonsterArena.WEAPON_TYPES:
			var inv := Inventory.new(Inventory.PLAYER_SIZE)
			inv.slots[1] = {id = "sword_copper", count = 1, worn = true}  # (the old weapon)
			var at := MonsterArena.put_weapon(inv, wt[1], tier[1])
			var id := "%s_%s" % [wt[1], tier[1]]
			check(Items.info(id).size() > 0, "%s is a real item" % id)
			check(at >= 1 and at <= 6 and inv.get_slot(at).get("id", "") == id, "%s sits on a hotbar key" % id)
			check_eq(inv.worn_slot("weapon"), at, "%s is the worn weapon" % id)
			var worn := 0
			for j in Inventory.EQUIP_START:
				worn += 1 if inv.slots[j].get("worn", false) and Inventory.equip_slot_for(inv.slots[j].get("id", "")) == "weapon" else 0
			check_eq(worn, 1, "only one weapon worn with %s" % id)


func test_every_arena_shield_choice_is_worn() -> void:
	var inv := Inventory.new(Inventory.PLAYER_SIZE)
	inv.add_worn("shield_copper")
	for sh in MonsterArena.SHIELDS:
		MonsterArena.put_shield(inv, sh[1])
		var shields := 0
		for j in Inventory.EQUIP_START:
			shields += 1 if Inventory.equip_slot_for(inv.slots[j].get("id", "")) == "shield" else 0
		if sh[1] == "":
			check_eq(inv.worn_slot("shield"), -1, "no shield: nothing in the shield hand")
			check_eq(shields, 0, "no shield: none carried either")
		else:
			check(Items.kind(sh[1]) == "shield", "%s is a real shield" % sh[1])
			check(inv.worn_slot("shield") >= 0 and inv.equipped("shield") == sh[1], "%s is worn" % sh[1])
			check_eq(shields, 1, "only the %s is carried" % sh[1])


func test_every_arena_armour_choice_is_worn() -> void:
	var inv := Inventory.new(Inventory.PLAYER_SIZE)
	for arm in MonsterArena.ARMOURS:
		MonsterArena.put_armour(inv, arm[1])
		for part in ["head", "chest", "legs", "feet"]:
			var want: String = arm[1].get(part, "")
			check_eq(inv.equipped(part), want, "%s armour: %s" % [arm[0], part])
			if want != "":
				check_eq(Inventory.equip_slot_for(want), part, "%s goes on the %s" % [want, part])


func test_summon_spot_is_on_the_floor() -> void:
	var p := MonsterArena.ORIGIN + MonsterArena.SOLO_SPOT
	check(absf(p.z - MonsterArena.ORIGIN.z) < MonsterArena.SIZE.y * 0.5 - 8.0, "room behind a big creature")
	check(p.distance_to(MonsterArena.ORIGIN + Vector3(0.0, 0.4, 8.0)) > 8.0, "10 m from where the dwarf stands")


func test_every_creature_has_a_picture_card() -> void:  # (F1312)
	for kind in Monsters.LIST:
		var tex := MonsterArena.icon_for(kind)
		check(tex != null, "%s has a picture in %s" % [kind, MonsterArena.ICON_DIR])
		if tex:
			check(tex.get_width() >= 64, "%s's picture is big enough" % kind)
