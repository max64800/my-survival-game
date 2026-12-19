extends TestCase
## The menus (F87): the main menu lists your worlds and can delete them (after asking);
## new worlds get their own file and name; Escape shows Resume / Save / main menu / Quit.


func _fake_world(file: String, seed: int, world_name: String) -> String:
	DirAccess.make_dir_recursive_absolute(SaveGame.folder())
	var path := SaveGame.folder().path_join(file)
	var f := FileAccess.open_compressed(path, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	f.store_var({version = SaveGame.VERSION, seed = seed, name = world_name, saved_at = "2026-11-15T20:00:00",
		snap = {}, players = {}, map = {}}, false)
	f.close()
	return path


func _clean() -> void:
	if not DirAccess.dir_exists_absolute(SaveGame.folder()):
		return
	for f in DirAccess.get_files_at(SaveGame.folder()):
		if f.begins_with("world_77"):
			DirAccess.remove_absolute(SaveGame.folder().path_join(f))


func test_worlds_are_listed_and_deleted() -> void:
	_clean()
	var a := _fake_world("world_771_1.save", 771, "Mossy Home")
	var b := _fake_world("world_772_2.save", 772, "")
	var c := _fake_world("world_772_3.save", 772, "Second try")  # same seed, different world
	_fake_world("world_772_3.save.1", 772, "Second try")  # a backup: not its own world
	var names := {}
	for w in SaveGame.list_worlds():
		names[w.path] = w.name
	check_eq(names.get(a, ""), "Mossy Home", "a named world is listed by its name")
	check_eq(names.get(b, ""), "Cave 772", "an old save without a name gets one")
	check(names.has(c), "two worlds can share a cave seed")
	check(not names.has(c + ".1"), "backups aren't listed as worlds")
	check_eq(SaveGame.load_world(a).path, a, "playing a world saves back to its own file")
	SaveGame.delete_world(c)
	check(not FileAccess.file_exists(c) and not FileAccess.file_exists(c + ".1"), "deleting removes the world and its backups")
	check(FileAccess.file_exists(a), "and leaves the other worlds alone")
	SaveGame.delete_world("user://somewhere_else.save")  # never deletes outside the saves folder
	check(SaveGame.new_path(5) != SaveGame.path_for(5), "a new world never overwrites an old one with the same seed")
	_clean()


## F1188 (owner, Dec 8): a world can be renamed from the main menu; the backups get the new name too and nothing else changes.
func test_worlds_can_be_renamed() -> void:
	_clean()
	var a := _fake_world("world_774_1.save", 774, "Cave 774")
	_fake_world("world_774_1.save.1", 774, "Cave 774")
	check_eq(SaveGame.rename_world(a, "  Ironroot Home  "), "", "renaming works")
	check_eq(SaveGame.load_world(a).name, "Ironroot Home", "the world has its new name (spaces trimmed)")
	check_eq(int(SaveGame.load_world(a).seed), 774, "and keeps its cave")
	check_eq(str(SaveGame.read(a + ".1").get("name", "")), "Ironroot Home", "the backup has the new name too")
	check(SaveGame.rename_world(a, "   ") != "", "an empty name is refused")
	check_eq(SaveGame.load_world(a).name, "Ironroot Home", "and the old name stays")
	SaveGame.rename_world(a, "x".repeat(80))
	check_eq(String(SaveGame.load_world(a).name).length(), SaveGame.NAME_MAX, "very long names are cut short")
	check(SaveGame.rename_world("user://somewhere_else.save", "Hi") != "", "never touches files outside the saves folder")
	# The menu: Rename opens the box, Enter saves, the card shows the new name.
	SaveGame.rename_world(a, "Deep Rest")
	var menu: CanvasLayer = load("res://src/ui/start_menu.gd").new()
	tree.root.add_child(menu)
	await tree.process_frame
	var row: Node = menu.find_child("World_world_774_1", true, false)
	check(row != null and row.has_node("Rename"), "each world card has a Rename button")
	if row:
		var edit := row.find_child("NameEdit", true, false) as LineEdit
		(row.get_node("Rename") as Button).pressed.emit()
		check(edit.visible and edit.text == "Deep Rest", "Rename opens a box with the old name")
		edit.text = "Moss Haven"
		edit.text_submitted.emit(edit.text)
		check(not edit.visible, "Enter closes the box")
		check_eq(SaveGame.load_world(a).name, "Moss Haven", "and saves the new name")
	menu.queue_free()
	_clean()


func test_main_menu_rows_and_delete_asks_first() -> void:
	_clean()
	var a := _fake_world("world_773_1.save", 773, "Deep Hall")
	var menu: CanvasLayer = load("res://src/ui/start_menu.gd").new()
	tree.root.add_child(menu)
	await tree.process_frame
	var row: Node = menu.find_child("World_world_773_1", true, false)
	check(row != null, "the world has a row in the main menu")
	if row:
		check(row.has_node("Play") and row.has_node("Host") and row.has_node("Delete"), "with Play, Host and Delete")
	var played := []
	menu.connect("continue_game", func(d: Dictionary): played.append(d))
	if row:
		(row.get_node("Play") as Button).pressed.emit()
	check(played.size() == 1 and played[0].get("path", "") == a, "Play opens that world")
	menu.call("ask_delete", a, "Deep Hall")
	check(FileAccess.file_exists(a), "Delete only asks first")
	menu.call("_delete_confirmed")
	check(not FileAccess.file_exists(a), "and deletes after 'Delete forever'")
	menu.queue_free()
	_clean()


func test_escape_menu_buttons() -> void:
	var hud := Hud.new()
	tree.root.add_child(hud)
	await tree.process_frame
	hud.set_paused(true)
	check(hud.is_paused(), "Escape shows the pause screen")
	var box: Node = hud.find_child("PauseButtons", true, false)
	check(box != null, "with buttons")
	var got := []
	hud.pause_pressed.connect(func(w: String): got.append(w))
	for b in ["resume", "save", "menu", "quit"]:
		if box and box.has_node(b):
			(box.get_node(b) as Button).pressed.emit()
	check_eq(got, ["resume", "save", "menu", "quit"], "Resume, Save, main menu and Quit all work")
	check(tree.paused, "alone in your world, the pause screen freezes the game (F239)")
	(box.get_node("settings") as Button).pressed.emit()
	var panel := hud.find_child("Tab_dwarf", true, false) as Button
	check(panel != null and panel.is_visible_in_tree(), "Settings opens its own screen while paused")
	check(not (box as Control).is_visible_in_tree(), "Pause actions are hidden while settings are open")
	hud.set_paused(false)
	check(not tree.paused, "closing it lets the game run again")
	hud.queue_free()


## Owner F241: opening the bag keeps the hotbar (and body bars) at the bottom of the screen, uncovered.
func test_hotbar_stays_when_the_bag_opens() -> void:
	var old_size := tree.root.size
	tree.root.size = Vector2i(1600, 900)  # a real screen (the test window is tiny)
	var hud := Hud.new()
	tree.root.add_child(hud)
	await tree.process_frame
	hud.set_bag_open(true)
	for i in 3:
		await tree.process_frame
	var bar: Control = hud.get("_hotbar")
	var bag: Control = hud.get("_bag_panel")
	var vit: Control = hud.get("_vitals")
	check(bar.is_visible_in_tree() and not hud.is_hotbar_in_bag(), "open the bag: the hotbar is still at the bottom")
	check(not bag.get_global_rect().intersects(bar.get_global_rect()), "the bag doesn't cover the hotbar")
	check(not bag.get_global_rect().intersects(vit.get_global_rect()), "...or the health and stamina bars")
	hud.set_bag_open(false)
	tree.root.size = old_size
	hud.queue_free()


## F88: a pickaxe you carry (hotbar or bag) is found even when the pickaxe slot is empty.
func test_carried_pickaxe_is_found() -> void:
	var inv := Inventory.new()
	inv.is_player = true
	inv.slots[3] = {id = "pickaxe_stone", count = 1}
	inv.slots[Inventory.HOTBAR_SIZE + 5] = {id = "pickaxe_copper", count = 1}
	check_eq(inv.best_of_kind("pickaxe"), Inventory.HOTBAR_SIZE + 5, "the strongest carried pickaxe")
	inv.slots[Inventory.HOTBAR_SIZE + 5] = {}
	check_eq(inv.best_of_kind("pickaxe"), 3, "or the one on the hotbar")
	inv.slots[3] = {}
	check_eq(inv.best_of_kind("pickaxe"), -1, "none carried")


## F98: ready-made blueprints are hidden until an Old Blueprint page teaches one; your own files always show.
func test_blueprints_are_learned_from_pages() -> void:
	var ready := BlueprintMenu.ready_made_keys()
	check(ready.size() >= 4, "the ready-made buildings exist")
	var root := Node.new()
	tree.root.add_child(root)
	var auth := GameAuthority.new()
	root.add_child(auth)
	auth.world_state = {}
	for e in BlueprintMenu.entries():
		check(not e.name in ready and not str(e.name).get_basename() in ready, "%s isn't there before you find it" % e.name)
	auth.world_state = {blueprints = ["stone_hall"]}
	var names := BlueprintMenu.entries().map(func(e): return e.name)
	check(names.has("stone_hall"), "after reading its page, the Stone Hall is in the book")
	check_eq(BlueprintMenu.still_hidden(), ready.size() - 1, "and the rest are still waiting in ruins")
	root.queue_free()


## F92: crafting takes 1-3 s (by how much goes in); smelting/cooking keep their own station timer.
func test_crafting_takes_a_moment() -> void:
	check_eq(CraftPanel.craft_time("rope"), 1.0, "rope (3 fiber): 1 s")
	check(CraftPanel.craft_time("workbench") >= 2.5, "a workbench (16 things): about 3 s")
	check(CraftPanel.craft_time("sword_stone") > 1.0 and CraftPanel.craft_time("sword_stone") <= 3.0, "a stone sword: in between")
	for id in Recipes.LIST:
		var t := CraftPanel.craft_time(id)
		check(t == 0.0 or (t >= 1.0 and t <= 3.0), "%s takes 1-3 s" % id)
		if Recipes.LIST[id].get("seconds", 0) > 0:
			check_eq(t, 0.0, "%s already has its own station timer" % id)


## F955 (owner, Nov 28): the campfire says how long cooking takes, one and several, and the queue's time left.
func test_campfire_says_how_long_cooking_takes() -> void:
	var r := Recipes.get_recipe("moss_tea")
	check_eq(CraftPanel.timed_text(r, 1, null), "(cooks in 10 s)", "one: its time")
	check_eq(CraftPanel.timed_text(r, 3, null), "(cooks in 10 s each, 3 = 0:30)", "three: each and all")
	var st := Station.new()
	st.kind = "campfire"
	st.queue_job("waterskin_moss_tea", 1, 6.0)
	check_eq(st.busy_text(), "Cooking Waterskin (moss tea): 6s left", "one cooking")
	st.queue_job("waterskin_moss_tea", 1, 10.0)
	check_eq(st.busy_text(), "Cooking Waterskin (moss tea): 6s left · 1 more waiting · all done in 0:16", "...and one waiting")
	st.free()


## F127/F129: recipes sorted into tabs; "how many can I make" for the ×5 / ×10 / All buttons.
func test_crafting_tabs_and_amounts() -> void:
	check_eq(CraftPanel.tab_of("pickaxe_stone"), "Tools", "pickaxes under Tools")
	check_eq(CraftPanel.tab_of("crystal_torch"), "Tools", "crystal torches under Tools (F965)")
	check_eq(CraftPanel.tab_of("masons_shovel"), "Tools", "the Mason's Shovel under Tools (owner, Nov 20)")
	check_eq(CraftPanel.tab_of("sword_stone"), "Weapons", "swords under Weapons")
	check_eq(CraftPanel.tab_of("workbench"), "Stations", "stations under Stations")
	check_eq(CraftPanel.tab_of("plank_root"), "Materials", "planks under Materials")
	for id in Recipes.LIST:
		check(CraftPanel.tab_of(id) in CraftPanel.TABS, "%s has a tab" % id)
	var inv := Inventory.new()
	inv.add("rootwood", 7)
	check_eq(CraftPanel.can_make_count("plank_root", inv), 7, "7 rootwood: 7 planks crafts")
	check_eq(CraftPanel.can_make_count("pickaxe_stone", inv), 0, "no stone: no pickaxe")


## F387: the crafting words above the bar always take 2 rows, so the menu never changes height
## (and slides up and down) while you craft.
func test_craft_status_keeps_its_height() -> void:
	var panel := CraftPanel.new()
	tree.root.add_child(panel)
	var status: Label = panel.get("_status")
	status.text = ""
	var empty_h := status.get_combined_minimum_size().y
	status.text = "Making Stone Pickaxe…"
	var one_h := status.get_combined_minimum_size().y
	status.text = "Place a Dwarf's Anvil within 5 m to reach level 2. Place a Dwarf's Anvil within 5 m to reach level 2. Place a Dwarf's Anvil within 5 m."
	var long_h := status.get_combined_minimum_size().y
	check(empty_h > 20.0, "an empty status still keeps its space (%.0f px)" % empty_h)
	check_eq(one_h, empty_h, "one line of text: same height")
	check_eq(long_h, empty_h, "very long text: still the same height (cut at 2 rows)")
	panel.queue_free()


## F155: number keys 1-9 mean hotbar slots 0-8.
func test_number_keys_mean_hotbar_slots() -> void:
	check_eq(Hud.hotbar_key(KEY_1), 0, "1 = the first hotbar slot")
	check_eq(Hud.hotbar_key(KEY_9), 8, "9 = the last")
	check_eq(Hud.hotbar_key(KEY_A), -1, "letters don't count")


func test_menu_navigation_and_settings_fit_a_narrow_screen() -> void:
	var menu: CanvasLayer = load("res://src/ui/start_menu.gd").new()
	tree.root.add_child(menu)
	await tree.process_frame
	var page: BoxContainer = menu.get("_page")
	var old := tree.root.content_scale_factor
	tree.root.content_scale_factor = old * tree.root.get_visible_rect().size.x / 640.0
	await tree.process_frame
	check(page.vertical, "a narrow screen stacks navigation above the current page")
	(menu.find_child("Nav_settings", true, false) as Button).pressed.emit()
	check(menu.get("_settings").visible, "Settings occupies the visible content page")
	check(not menu.get("_screens").worlds.visible, "the worlds page leaves room for Settings")
	tree.root.content_scale_factor = old
	menu.queue_free()


func test_dwarf_picker_saves_and_refreshes_in_both_menus() -> void:
	var previous := DwarfFace.mine()
	var menu: CanvasLayer = load("res://src/ui/start_menu.gd").new()
	tree.root.add_child(menu)
	(menu.find_child("Nav_dwarf", true, false) as Button).pressed.emit()
	var first := menu.get("_screens").dwarf.find_child("Face_topknot", true, false) as Button
	var picker := first.get_parent().get_parent() as DwarfPicker
	first.pressed.emit()
	check_eq(DwarfFace.mine(), "topknot", "clicking a portrait saves the selected dwarf")
	check(picker.find_child("Face_topknot", true, false).button_pressed, "the new portrait is highlighted")
	check(not picker.find_child("Face_happy", true, false).button_pressed, "the old portrait is cleared")
	(menu.find_child("Nav_settings", true, false) as Button).pressed.emit()
	var settings: SettingsPanel = menu.get("_settings")
	settings.show_tab("dwarf")
	var other := settings.find_child("Face_oldsly", true, false) as Button
	other.pressed.emit()
	check_eq(DwarfFace.mine(), "oldsly", "Settings can change the same saved choice")
	(menu.find_child("Nav_dwarf", true, false) as Button).pressed.emit()
	check(picker.find_child("Face_oldsly", true, false).button_pressed, "main menu refreshes when it opens again")
	menu.queue_free()
	DwarfFace.remember(previous)
