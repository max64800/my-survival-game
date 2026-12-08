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
var _new_box: VBoxContainer
var _join_box: HBoxContainer
var _settings: SettingsPanel


func _ready() -> void:
	Controls.set_captured(false)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.05, 0.04)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bg.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	_page = BoxContainer.new()  # the menu, and Settings beside it when open (under it on a narrow screen: _process)
	var page := _page
	page.add_theme_constant_override("separation", 16)
	center.add_child(page)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(620, 0)
	page.add_child(box)
	_settings = SettingsPanel.new()
	_settings.visible = false
	_settings.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	page.add_child(_settings)

	# "Dwarf workshop" look (owner F187): the game's name, then one framed panel with your worlds.
	var title := UiKit.label(box, "Dwarves Never Fall", 64, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.heading_font())
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var panel := PanelContainer.new()
	UiKit.panel(panel, 24)
	box.add_child(panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	panel.add_child(pv)
	UiKit.title(pv, "Your Worlds")
	_worlds_box = VBoxContainer.new()
	_worlds_box.add_theme_constant_override("separation", 6)
	pv.add_child(_worlds_box)
	UiKit.divider(pv)
	_make_face_picker(pv)
	var big := HBoxContainer.new()
	big.add_theme_constant_override("separation", 12)
	pv.add_child(big)
	_gold(big, "New World", func(): _show_part(_new_box)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gold(big, "Join Friend", func(): _show_part(_join_box)).size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# New world: name and seed, then play alone or host (hidden until "New World").
	_new_box = VBoxContainer.new()
	_new_box.add_theme_constant_override("separation", 8)
	pv.add_child(_new_box)
	_name_edit = _field(_new_box, "World name (empty = \"Cave\" + its number)")
	_seed_edit = _field(_new_box, "Cave seed (empty = random)")
	var new_row := HBoxContainer.new()
	new_row.add_theme_constant_override("separation", 8)
	_new_box.add_child(new_row)
	_gold(new_row, "Create and Play", func(): play_alone.emit(_seed(), _name())).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(new_row, "Host for Friends", func(): host_direct.emit(_seed(), _name())).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(_new_box, "Host on Steam (friends join from Steam)", func(): host_steam.emit(_seed(), _name()))

	# Join a friend by IP (hidden until "Join Friend").
	_join_box = HBoxContainer.new()
	_join_box.add_theme_constant_override("separation", 8)
	pv.add_child(_join_box)
	_addr_edit = _field(_join_box, "Host's IP address")
	_addr_edit.text = "127.0.0.1"
	_addr_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gold(_join_box, "Join", func(): join_direct.emit(_addr_edit.text.strip_edges())).custom_minimum_size.x = 120

	var small := HBoxContainer.new()
	small.add_theme_constant_override("separation", 12)
	small.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(small)
	_button(small, "Settings", func():
		_settings.visible = not _settings.visible
		if _settings.visible and _page.vertical:  # (stacked under the menu: scroll down to it)
			(_page.get_parent().get_parent() as ScrollContainer).ensure_control_visible.call_deferred(_settings)
	).custom_minimum_size.x = 190
	_button(small, "Quit", func(): quit_game.emit()).custom_minimum_size.x = 190
	if DevMenu.enabled():  # (owner, Nov 19) never in the game players get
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
	_status = UiKit.label(box, "", 15, UiKit.AMBER)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.custom_minimum_size = Vector2(620, 40)

	_make_confirm()
	_fill_worlds()


## "New World" / "Join Friend" open their part of the panel (one at a time; again = close).
func _show_part(part: Control) -> void:
	var open := not part.visible
	_new_box.visible = false
	_join_box.visible = false
	part.visible = open


## One card per saved world: its name and when it was saved, then Play / Host / Delete.
func _fill_worlds() -> void:
	UiKit.clear(_worlds_box)
	var worlds := SaveGame.list_worlds()
	_join_box.visible = false
	_new_box.visible = worlds.is_empty()  # no worlds yet: show "make one" straight away
	if worlds.is_empty():
		var none := UiKit.label(_worlds_box, "No saved worlds yet. Make your first one!", 16, UiKit.DIM)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	for w in worlds:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiKit.style("card", 10, 14))
		_worlds_box.add_child(card)
		var row := HBoxContainer.new()
		row.name = "World_" + str(w.path).get_file().get_basename()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 0)
		row.add_child(info)
		var name_lbl := UiKit.label(info, str(w.name), 20, UiKit.AMBER)
		name_lbl.add_theme_font_override("font", UiKit.heading_font())
		# F1188 (owner, Dec 8): "Rename" swaps the name for a box; Enter (or the button again) saves, Esc cancels.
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
	UiKit.panel(panel, 26)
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


## (F737, owner Nov 29) "Your Dwarf": one picture button per face, only one pressed at a time. The game remembers the
## last one (DwarfFace), so it counts for a new world, joining a friend and playing a saved world.
func _make_face_picker(parent: Node) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(row)
	var l := UiKit.label(row, "Your Dwarf", 18, UiKit.AMBER)
	l.custom_minimum_size.x = 110
	var group := ButtonGroup.new()
	var mine := DwarfFace.mine()
	for f in DwarfRig.FACES:
		var b := UiKit.dark_button(Button.new(), 14)
		b.name = "Face_" + f
		b.toggle_mode = true
		b.button_group = group
		b.text = DwarfFace.NAMES[f]
		b.icon = DwarfFace.portrait(f)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.custom_minimum_size = Vector2(108, 128)
		b.button_pressed = f == mine
		var face: String = f
		b.toggled.connect(func(on: bool):
			if on:
				DwarfFace.remember(face))
		row.add_child(b)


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
	var b := UiKit.dark_button(Button.new(), 15)
	b.text = text
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


## A big gold kit button.
func _gold(parent: Node, text: String, cb: Callable) -> Button:
	var b := UiKit.gold_button(Button.new(), 19)
	b.text = text
	b.custom_minimum_size = Vector2(0, 50)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


## F763 (Steam Deck): the menu and Settings side by side need 1256 px; on a narrower screen (a Deck at a bigger
## interface size) Settings goes under the menu instead of off the edge.
func _process(_delta: float) -> void:
	if _page:
		_page.vertical = get_viewport().get_visible_rect().size.x < 1280.0
