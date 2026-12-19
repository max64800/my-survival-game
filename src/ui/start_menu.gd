extends CanvasLayer
## The first screen (F87): your saved worlds (play, host for friends, delete), a new world
## with a name, joining a friend, and quitting.

signal play_alone(seed: int, world_name: String)
signal host_direct(seed: int, world_name: String)
signal join_direct(address: String)
signal host_steam(seed: int, world_name: String)
signal continue_game(data: Dictionary)
signal host_world(data: Dictionary)
signal quit_game
signal test_dungeon  ## dev builds only: a new world, standing at the first dungeon's door with the best gear
signal test_dungeon2  ## dev builds only: the same at the second dungeon, Lampwick Drift
signal test_dungeon3  ## dev builds only: the same at the third dungeon, Old Pell's Diggings
signal test_arena  ## dev builds only: a flat floor with one of every creature standing still (MonsterArena)
signal test_dungeon4  ## dev builds only: the same at the fourth dungeon, Mossprop Workings
signal test_dungeon5  ## dev builds only: the same at the fifth dungeon, the Tomb of Hald Ironbrow
signal test_dungeon6  ## dev builds only: the same at the sixth dungeon, the Quiet Barrows
signal test_dungeon7  ## dev builds only: the same at the seventh dungeon, the Brassgate Vault
signal test_dungeon8  ## dev builds only: the same at the eighth dungeon, the Hall of the Shieldbearers
signal test_dungeon9  ## dev builds only: the same at the ninth dungeon, the Vigil of Orrin Stonejaw
signal test_dungeon10  ## dev builds only: the same at the tenth dungeon, Emberdeep Forge
signal test_dungeon11  ## dev builds only: the same at the eleventh dungeon, the Hammerfall Works
signal test_dungeon12  ## dev builds only: the same at the twelfth dungeon, Cinderhold Foundry
signal test_ruin(key: String, wood: bool)  ## dev builds only: a cave with just that ruin (RuinTests), at its chest

var _status: Label
var _page: BoxContainer
var _seed_edit: LineEdit
var _name_edit: LineEdit
var _addr_edit: LineEdit
var _worlds_box: VBoxContainer
var _confirm: ColorRect  ## the "are you sure?" box in the kit look (F225)
var _confirm_text: Label
var _delete_path := ""
var _world_rules: WorldRulesPanel
var _new_box: VBoxContainer
var _scroll: ScrollContainer
var _shell_margin: MarginContainer
var _brand: Label
var _nav: GridContainer
var _content: VBoxContainer
var _screens := {}
var _nav_buttons := {}
var _rules_button: Button
var _join_box: HBoxContainer
var _settings: SettingsPanel


func _ready() -> void:
	Controls.set_captured(false)
	_build_backdrop()
	_scroll = ScrollContainer.new()
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(margin)
	_shell_margin = margin
	var shell := VBoxContainer.new()
	shell.add_theme_constant_override("separation", 22)
	margin.add_child(shell)
	var title := UiKit.label(shell, "DWARVES NEVER FALL", 58, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.heading_font())
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_color_override("font_outline_color", Color(0.035, 0.037, 0.04))
	_brand = title
	_page = BoxContainer.new()
	_page.add_theme_constant_override("separation", 22)
	shell.add_child(_page)
	_nav = GridContainer.new()
	_nav.custom_minimum_size.x = 205
	_nav.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_nav.add_theme_constant_override("h_separation", 8)
	_nav.add_theme_constant_override("v_separation", 8)
	_page.add_child(_nav)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	_page.add_child(content)
	_content = content
	for entry in [["worlds", "Your Worlds"], ["new", "New World"], ["join", "Join Friend"],
			["dwarf", "Your Dwarf"], ["settings", "Settings"]]:
		var id: String = entry[0]
		var nav_button := _button(_nav, entry[1], _show_screen.bind(id))
		nav_button.name = "Nav_" + id
		nav_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		nav_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_nav_buttons[id] = nav_button
	var quit_button := _button(_nav, "Quit Game", func(): quit_game.emit())
	quit_button.alignment = HORIZONTAL_ALIGNMENT_LEFT

	var worlds := _screen("worlds", "Your Worlds")
	_worlds_box = VBoxContainer.new()
	_worlds_box.add_theme_constant_override("separation", 10)
	worlds.add_child(_worlds_box)

	_new_box = _screen("new", "New World")
	UiKit.label(_new_box, "World name", 16, UiKit.TEXT)
	_name_edit = _field(_new_box, "Name your world")
	_name_edit.max_length = SaveGame.NAME_MAX
	UiKit.label(_new_box, "Cave seed", 16, UiKit.TEXT)
	_seed_edit = _field(_new_box, "Leave blank for a random seed")
	_world_rules = WorldRulesPanel.new()
	_rules_button = _button(_new_box, "World settings", _toggle_world_rules)
	_new_box.add_child(_world_rules)
	_world_rules.setup(WorldRules.DEFAULTS, true, true)
	_world_rules.hide()
	var new_row := HFlowContainer.new()
	new_row.add_theme_constant_override("h_separation", 8)
	new_row.add_theme_constant_override("v_separation", 8)
	_new_box.add_child(new_row)
	_gold(new_row, "Create and Play", func(): play_alone.emit(_seed(), _name()))
	_button(new_row, "Host for Friends", func(): host_direct.emit(_seed(), _name()))
	_button(new_row, "Host on Steam", func(): host_steam.emit(_seed(), _name()))

	var join := _screen("join", "Join Friend")
	UiKit.label(join, "Host's IP address", 16, UiKit.TEXT)
	_join_box = HBoxContainer.new()
	_join_box.add_theme_constant_override("separation", 8)
	join.add_child(_join_box)
	_addr_edit = _field(_join_box, "Host's IP address")
	_addr_edit.text = "127.0.0.1"
	_addr_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var connect_to_friend := func(): join_direct.emit(_addr_edit.text.strip_edges())
	_gold(_join_box, "Join", connect_to_friend).custom_minimum_size.x = 120
	_addr_edit.text_submitted.connect(func(_value: String): connect_to_friend.call())

	var picker := DwarfPicker.new()
	_screen("dwarf", "Choose Your Dwarf").add_child(picker)
	picker.selected.connect(func(_face: String): _refresh_dwarf())
	_settings = SettingsPanel.new()
	_screens["settings"] = _settings
	_content.add_child(_settings)
	_settings.dwarf_changed.connect(func(_face: String): _refresh_dwarf())
	_refresh_dwarf()
	if DevMenu.enabled():
		var dev := _button(_nav, "Developer Tests", _show_screen.bind("dev"))
		dev.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_nav_buttons["dev"] = dev
		_make_dev_tests(_screen("dev", "Developer Tests"))
	_status = UiKit.label(content, "", 16, UiKit.AMBER)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_make_confirm()
	_fill_worlds()
	_show_screen("worlds")
	get_viewport().size_changed.connect(_fit_layout)
	_fit_layout()


func _build_backdrop() -> void:
	var art := TextureRect.new()
	art.texture = preload("res://assets/ui/loading/tower_wide.jpg")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(art)
	var shade := TextureRect.new()
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color(0.035, 0.04, 0.05, 0.25), Color(0.035, 0.04, 0.05, 0.45),
		Color(0.035, 0.04, 0.05, 0.96)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.5, 0)
	texture.fill_to = Vector2(0.5, 1)
	shade.texture = texture
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)


func _screen(id: String, title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.menu_style("panel", 24))
	_content.add_child(panel)
	_screens[id] = panel
	var screen := VBoxContainer.new()
	screen.add_theme_constant_override("separation", 14)
	panel.add_child(screen)
	var heading := UiKit.label(screen, title, 32, UiKit.AMBER)
	heading.add_theme_font_override("font", UiKit.heading_font())
	UiKit.divider(screen)
	return screen


func _show_screen(id: String) -> void:
	for screen in _screens:
		_screens[screen].visible = screen == id
	for key in _nav_buttons:
		var button: Button = _nav_buttons[key]
		button.add_theme_stylebox_override("normal", UiKit.menu_style("active" if key == id else "card"))
		button.add_theme_color_override("font_color", UiKit.AMBER if key == id else UiKit.TEXT)
	if is_instance_valid(_status):
		_status.text = ""
	_scroll.scroll_vertical = 0


func _toggle_world_rules() -> void:
	_world_rules.visible = not _world_rules.visible
	_rules_button.text = "Hide world settings" if _world_rules.visible else "World settings"


func _refresh_dwarf() -> void:
	var button: Button = _nav_buttons["dwarf"]
	var face := DwarfFace.mine()
	button.text = "Dwarf  ·  %s" % DwarfFace.NAMES[face]
	button.tooltip_text = "Change your dwarf"
	button.icon = DwarfFace.portrait(face)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 36)


func _fit_layout() -> void:
	var visible_size := get_viewport().get_visible_rect().size
	var narrow := visible_size.x < 750.0
	var inset := maxi(16, roundi((visible_size.x - 1140.0) / 2.0))
	var top := 26 if narrow else clampi(roundi(visible_size.y * 0.11), 40, 94)
	_page.vertical = narrow
	_nav.columns = 2 if narrow else 1
	_brand.add_theme_font_size_override("font_size", 33 if narrow else 58)
	_settings.custom_minimum_size.y = clampf(visible_size.y - top - 112.0, 345.0, 550.0)
	_shell_margin.add_theme_constant_override("margin_left", inset)
	_shell_margin.add_theme_constant_override("margin_right", inset)
	_shell_margin.add_theme_constant_override("margin_top", top)
	_shell_margin.add_theme_constant_override("margin_bottom", 30)


func _make_dev_tests(box: VBoxContainer) -> void:
	var purple := StyleBoxFlat.new()
	purple.bg_color = Color(0.22, 0.08, 0.26)
	purple.set_corner_radius_all(8)
	# Owner, Nov 23: the Monster Arena is always the very first dev button.
	var abtn := _button(box, "Monster Arena (flat floor, all creatures)", func(): test_arena.emit())
	abtn.add_theme_stylebox_override("normal", purple)
	# Owner, Nov 21: dungeons in one column, ruins in another beside it.
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	box.add_child(cols)
	var dcol := VBoxContainer.new()
	dcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(dcol)
	UiKit.label(dcol, "Dev: Dungeons (copper gear, at the door)", 14, UiKit.AMBER)
	# Owner, Nov 20: "Dungeon 1" and "Dungeon 2" (F477: Dungeon 2 is Lampwick Drift, the planned second dungeon).
	for d in [["Dungeon 1, Moss Gate", test_dungeon], ["Dungeon 2, Lamp Tunnel", test_dungeon2],
			["Dungeon 3, Pell's Dig", test_dungeon3], ["Dungeon 4, Root Mine", test_dungeon4],
			["Dungeon 5, Hald's Tomb", test_dungeon5], ["Dungeon 6, Quiet Graves", test_dungeon6],
			["Dungeon 7, Brass Vault", test_dungeon7], ["Dungeon 8, Shield Hall", test_dungeon8],
			["Dungeon 9, Orrin's Watch", test_dungeon9], ["Dungeon 10, Ember Deep", test_dungeon10],
			["Dungeon 11, Hammer Works", test_dungeon11], ["Dungeon 12, Cinder Foundry", test_dungeon12]]:
		var sig: Signal = d[1]
		_button(dcol, d[0], func(): sig.emit()).add_theme_stylebox_override("normal", purple)
	# Ruins (owner, Nov 21): a cave with just that ruin; opening its Rebuilding Chest rebuilds it at once, in
	# stone (brick) or wood. One row per RuinTests.LIST entry.
	var rcol := VBoxContainer.new()
	rcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(rcol)
	UiKit.label(rcol, "Dev: Ruins (open the chest = rebuilt)", 14, UiKit.AMBER)
	for e in RuinTests.LIST:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		rcol.add_child(row)
		var key := String(e.key)
		var hard: String = e.get("hard", "Stone")
		var b1 := _button(row, "%s: %s" % [e.name, hard], func(): test_ruin.emit(key, false))
		b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b1.add_theme_stylebox_override("normal", purple)
		_button(row, "Wood", func(): test_ruin.emit(key, true)).add_theme_stylebox_override("normal", purple)


## One card per saved world: its name and when it was saved, then Play / Host / Delete.
func _fill_worlds() -> void:
	UiKit.clear(_worlds_box)
	var worlds := SaveGame.list_worlds()
	if worlds.is_empty():
		UiKit.label(_worlds_box, "No saved worlds yet.", 18, UiKit.DIM)
		_gold(_worlds_box, "Create a World", _show_screen.bind("new")).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		return
	for w in worlds:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiKit.menu_style("card", 12))
		_worlds_box.add_child(card)
		var row := HFlowContainer.new()
		row.name = "World_" + str(w.path).get_file().get_basename()
		row.add_theme_constant_override("h_separation", 8)
		row.add_theme_constant_override("v_separation", 8)
		row.alignment = FlowContainer.ALIGNMENT_BEGIN
		card.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.custom_minimum_size.x = 190
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)
		var name_lbl := UiKit.label(info, str(w.name), 20, UiKit.AMBER)
		name_lbl.add_theme_font_override("font", UiKit.heading_font())
		# F1188 (owner, Dec 8): "Rename" swaps the name for a box; Enter (or the button again) saves, Esc cancels.
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var name_edit := _field(info, "World name")
		name_edit.name = "NameEdit"
		name_edit.max_length = SaveGame.NAME_MAX
		name_edit.visible = false
		UiKit.label(info, "saved %s  ·  seed %d" % [str(w.saved_at).replace("T", " ").left(16), w.seed], 13, UiKit.DIM)
		if w.newer:
			UiKit.label(info, "Saved by a newer version of the game: update it to play this world.", 13, UiKit.MISSING)
		var path: String = w.path
		var play := _gold(row, "Play", func(): _open_world(path, false))
		play.name = "Play"
		play.custom_minimum_size = Vector2(96, 44)
		var host := _button(row, "Host", func(): _open_world(path, true))
		host.name = "Host"
		if not w.newer:
			var ren := _button(row, "Rename", func(): pass)
			ren.name = "Rename"
			ren.add_theme_font_size_override("font_size", 13)
			ren.pressed.connect(func(): _rename_toggle(path, name_lbl, name_edit, ren))
			name_edit.text_submitted.connect(func(_t: String): _rename_toggle(path, name_lbl, name_edit, ren))
			name_edit.gui_input.connect(func(e: InputEvent):
				if e.is_action_pressed("ui_cancel"):  # Esc: keep the old name
					name_edit.visible = false
					name_lbl.visible = true
					ren.text = "Rename"
					name_edit.accept_event())
		var del := _button(row, "Delete", func(): ask_delete(path, w.name))
		del.name = "Delete"
		del.add_theme_color_override("font_color", UiKit.MISSING)
		del.add_theme_font_size_override("font_size", 13)


## F1188: first press opens the name box (old name selected, ready to type over); second press (or Enter) saves it.
func _rename_toggle(path: String, lbl: Label, edit: LineEdit, btn: Button) -> void:
	if not edit.visible:
		edit.text = lbl.text
		lbl.visible = false
		edit.visible = true
		btn.text = "Save"
		edit.grab_focus()
		edit.select_all()
		return
	var err := SaveGame.rename_world(path, edit.text)
	if err != "":
		set_status(err)
		return
	lbl.text = edit.text.strip_edges().left(SaveGame.NAME_MAX)
	edit.visible = false
	lbl.visible = true
	btn.text = "Rename"
	set_status("World renamed to \"%s\"." % lbl.text)


func _open_world(path: String, host: bool) -> void:
	var data := SaveGame.load_world(path)
	if data.is_empty():
		set_status("That world's save is broken and has no good backup.")
		return
	if data.get("newer", false):
		set_status("That world was saved by a newer version of the game. Update the game to play it.")
		return
	if host:
		host_world.emit(data)
	else:
		continue_game.emit(data)


## Deleting asks first ("are you sure?").
func ask_delete(path: String, world_name: String) -> void:
	_delete_path = path
	_confirm_text.text ="Delete \"%s\" forever?\nIts cave, buildings and your dwarf's things will be gone." % world_name
	_confirm.visible = true


## The "are you sure?" box in the menu's own look (F225): a framed panel over a dark veil,
## "Keep it" (the safe choice, focused) and a red "Delete forever".
func _make_confirm() -> void:
	_confirm = ColorRect.new()
	_confirm.name = "ConfirmDelete"
	_confirm.color = Color(0, 0, 0, 0.6)
	_confirm.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm.mouse_filter = Control.MOUSE_FILTER_STOP  # clicks don't reach the menu behind
	_confirm.visible = false
	add_child(_confirm)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.menu_style("panel", 26))
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	UiKit.title(v, "Delete World?")
	_confirm_text = UiKit.label(v, "", 17, UiKit.TEXT)
	_confirm_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	_confirm_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.divider(v)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)
	var keep := _gold(row, "Keep it", func(): _confirm.visible = false)
	keep.name = "Keep"
	keep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var del := _button(row, "Delete forever", _delete_confirmed)
	del.name = "DeleteForever"
	del.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	del.custom_minimum_size.y = 50
	del.add_theme_color_override("font_color", UiKit.MISSING)
	del.add_theme_color_override("font_hover_color", Color(1.0, 0.6, 0.55))
	_confirm.visibility_changed.connect(func():
		if keep.is_visible_in_tree() and keep.focus_mode != Control.FOCUS_NONE:
			keep.grab_focus.call_deferred())


func _unhandled_input(event: InputEvent) -> void:
	if _confirm and _confirm.visible and event.is_action_pressed("ui_cancel"):
		_confirm.visible = false
		get_viewport().set_input_as_handled()


func _delete_confirmed() -> void:
	_confirm.visible = false
	SaveGame.delete_world(_delete_path)
	_delete_path = ""
	_fill_worlds()
	set_status("World deleted.")


func set_status(text: String) -> void:
	if _status:
		_status.text = text


func world_rules() -> Dictionary:
	return _world_rules.values()


func _seed() -> int:
	return _seed_edit.text.strip_edges().to_int()


func _name() -> String:
	return _name_edit.text.strip_edges().left(40)


func _field(parent: Node, hint: String) -> LineEdit:
	var e := UiKit.line_edit(LineEdit.new())
	e.placeholder_text = hint
	e.custom_minimum_size = Vector2(0, 44)
	parent.add_child(e)
	return e


## A dark kit button.
func _button(parent: Node, text: String, cb: Callable) -> Button:
	var b := UiKit.menu_button(Button.new(), 15)
	b.text = text
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


## A big gold kit button.
func _gold(parent: Node, text: String, cb: Callable) -> Button:
	var b := UiKit.menu_button(Button.new(), 19, true)
	b.text = text
	b.custom_minimum_size = Vector2(0, 50)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b
