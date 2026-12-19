extends TestCase
## The owner's tower-rebuild play (Nov 21), the HUD part Claude 3 fixed: F504, F570, F571, F573, F574.


class HudDwarf extends Dwarf:
	func _ready() -> void:
		# Exercise the HUD and roll calculation without building a 3D rig on the dummy renderer.
		fight = DwarfFight.new()
		fight.dwarf = self
		add_child(fight)
		process_mode = Node.PROCESS_MODE_DISABLED


func test_gear_status_updates_hud_and_equipment_menu() -> void:
	Controls.setup()
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 720)
	var root := Node3D.new()
	tree.root.add_child(root)
	var auth := GameAuthority.new()
	root.add_child(auth)
	var dwarf := HudDwarf.new()
	root.add_child(dwarf)
	var ps := auth.add_player(auth.local_peer_id(), dwarf)
	for id in ["cap_leather", "tunic_leather", "trousers_leather"]:
		ps.inventory.slots[Inventory.equip_index(Inventory.equip_slot_for(id))] = {id = id, count = 1}
	ps.inventory.add_worn("spear_copper")
	ps.weapon_drawn = true
	var hud := Hud.new()
	root.add_child(hud)
	hud.set_process(false)
	await tree.process_frame
	hud._show_gear_status(ps, dwarf)
	var armor_badge := hud._ailment_badges.get_node("ArmorSetBadge") as AilmentBadges.GearBadge
	var roll_badge := hud._ailment_badges.get_node("RollBadge") as AilmentBadges.GearBadge
	check(armor_badge.visible and armor_badge.tile == 3, "shows the leather medallion for worn leather")
	check_eq(armor_badge.tooltip_text, "+10% physical damage with spear & crossbow.", "armor hover contains just the buff")
	check(roll_badge.tile == 0 and roll_badge.mark == "L", "the wing medallion identifies light roll on the HUD")
	check_eq(roll_badge.tooltip_text, "Travels farthest and recovers fastest.", "light roll hover contains just the roll effect")

	hud.set_bag_open(true)
	for id in ["helm_bronze", "mail_bronze", "greaves_bronze", "boots_bronze"]:
		ps.inventory.slots[Inventory.equip_index(Inventory.equip_slot_for(id))] = {id = id, count = 1}
	hud._show_gear_status(ps, dwarf)
	for i in 3:
		await tree.process_frame
	var gear_roll := hud._equipment_badges.get_node("RollBadge") as AilmentBadges.GearBadge
	var gear_set := hud._equipment_badges.get_node("ArmorSetBadge") as AilmentBadges.GearBadge
	check_eq(hud._equipment_badges.get_child_count(), 2, "Gear has a single current roll and set badge")
	check_eq(gear_set.get_child_count() + gear_roll.get_child_count(), 0, "no always-visible description labels in Gear")
	check(gear_roll.mark == "H" and gear_roll.tooltip_text.contains("+25%") and gear_roll.tooltip_text.contains("Travels the shortest distance"), "heavy roll details are in the tooltip")
	check_eq(gear_set.tooltip_text, "+10% physical damage with two-handed melee.", "Gear describes the worn set's bonus only")
	check(gear_set.tile == 5 and armor_badge.tile == 5, "both locations use the bronze breastplate artwork")
	check(gear_roll.tile == 2 and roll_badge.tile == 2, "both locations use the heavy roll artwork")
	check(gear_set.modulate.a < 1.0, "bronze badge dims with a mismatched weapon")
	check_eq(gear_set.tooltip_text, armor_badge.tooltip_text, "HUD and Gear show matching worn set help")
	check_eq(gear_roll.tooltip_text, roll_badge.tooltip_text, "HUD and Gear show matching roll help")
	var gear_end := hud._gear_panel.get_global_rect().end.y
	var badges_top := hud._ailment_badges.get_global_rect().position.y
	check(gear_end <= badges_top + 1.0, "Gear leaves the HUD badges clear at 720p, bottom %.1f vs badges %.1f" % [gear_end, badges_top])
	ps.inventory.add_worn("mace_2h_bronze")
	hud._show_gear_status(ps, dwarf)
	check(is_equal_approx(gear_set.modulate.a, 1.0), "drawing a matching weapon lights the set badge")
	for part in ["chest", "legs"]:
		ps.inventory.slots[Inventory.equip_index(part)] = {}
	hud._show_gear_status(ps, dwarf)
	check(not gear_set.visible and gear_roll.visible and not armor_badge.visible, "an incomplete set leaves only the current roll visible")
	hud.set_bag_open(false)
	dwarf.carry = {load = ItemWeights.Load.OVERLOADED}
	hud._show_gear_status(ps, dwarf)
	check(not armor_badge.visible, "the incomplete set stays hidden after closing the bag")
	check(roll_badge.mark == "×" and roll_badge.tooltip_text == "Cannot roll while overloaded.", "overloaded hover states the effect only")
	root.queue_free()
	await tree.process_frame
	tree.root.size = old_size


## F504 (said 2×): durability shows under the tool, inside the slot's frame but never touching it.
func test_durability_bar_sits_inside_the_frame() -> void:
	for s in [48.0, 64.0, 80.0]:
		var inset := roundf(s * 0.17)
		var r := Hud.wear_bar_rect(s)
		check(r.position.x > inset and r.position.y > inset, "%d px slot: clear of the frame's top-left rim" % s)
		check(r.end.x < s - inset and r.end.y < s - inset, "%d px slot: clear of the frame's bottom-right rim" % s)
		check(r.size.y >= 5.0, "%d px slot: thick enough to read (%.0f px)" % [s, r.size.y])
		check(r.position.y > s * 0.55, "%d px slot: under the picture's middle" % s)
	check(Hud.wear_color(1.0) != Hud.wear_color(0.1), "full and nearly broken look different")
	var src := FileAccess.get_file_as_string("res://src/ui/hud.gd")
	check(src.contains("var wears := not s.is_empty() and Durability.wears(s.id)\n"), "a brand-new tool shows its bar too")


## F570: the bandage cooldown is much darker, has a gold edge and counts the seconds down.
func test_bandage_cooldown_is_easy_to_see() -> void:
	check(Hud.COOLDOWN_SHADE.a >= 0.8, "a dark shade (was 0.68 grey)")
	var auth := GameAuthority.new()
	check_eq(Hud.cooldown_seconds(auth, "bandage"), 0.0, "nothing cooling: 0 s")
	auth._cooldown_started("bandage", 30.0)
	check_near(Hud.cooldown_seconds(auth, "bandage"), 30.0, 0.5, "just used: 30 s to count down")
	auth.free()


## F574: no progress bar on anything you mine. F573: the reload bar has no "Reloading" word.
func test_no_mining_bar_and_no_reloading_word() -> void:
	var src := FileAccess.get_file_as_string("res://src/ui/hud.gd")
	check(not src.contains("_dig_bar"), "the mining bar is gone")
	check(not src.contains('"Reloading'), "no \"Reloading\" text over the crossbow bar")
	check(src.contains('_reload_box.add_theme_stylebox_override("panel", UiKit.style("slot"'), "the reload bar sits in the wood-and-brass frame")


## F571: every weapon (and a tool or shield you can hit with) shows its damage; other things don't.
func test_weapons_show_their_damage() -> void:
	var sword := Combat.damage_text({id = "sword_copper"})
	check(sword.begins_with("Damage %d" % Combat.damage("sword", false, Items.tier("sword_copper"), {armor = 0})), "a sword: %s" % sword)
	check(Combat.damage_text({id = "mace_2h_copper"}).contains("heavy"), "a great weapon shows its heavy hit too")
	check(Combat.damage_text({id = "crossbow_stone"}).contains("aimed"), "the crossbow: hip and aimed shots")
	check(Combat.damage_text({id = "pickaxe_stone"}) != "", "a pickaxe hits too")
	check_eq(Combat.damage_text({id = "stone"}), "", "a rock shows no damage")
	var plus := Combat.damage_text({id = "sword_copper", up = 3})
	check(Upgrades.bonus({id = "sword_copper", up = 3}) <= 0.0 or plus != sword, "an upgraded one hits harder")
	var hud := FileAccess.get_file_as_string("res://src/ui/hud.gd")
	var craft := FileAccess.get_file_as_string("res://src/ui/craft_panel.gd")
	check(hud.contains("Combat.damage_text(s)"), "the slot's tooltip says it")
	check(craft.contains("Combat.damage_text({id = item})"), "the crafting card says it")


func test_no_offscreen_attack_prompts() -> void:
	var hud := FileAccess.get_file_as_string("res://src/ui/hud.gd")
	check(not hud.contains("HitArrows.new()"), "offscreen attacks give no directional or timing cue")
