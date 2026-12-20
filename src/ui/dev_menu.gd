class_name DevMenu
extends PanelContainer
## The owner's dev menu (P, Nov 16): place ANY ready-made blueprint to preview it (learned or not, no hammer
## needed), and P while a Builder's Chest is open fills it with everything that building still needs, so you
## can watch it build itself. F796 (Nov 23): teleport to any place in the world, and fast forward (timers, growing,
## smelting all run faster). Only in dev builds (running from Godot / the dev icon), never in a shipped game.

var mode: BuildMode
var _list: VBoxContainer
var _tools: HFlowContainer
const FAST := 5.0  ## fast forward: the whole game runs this many times faster
const CraftActivity := preload("res://src/ui/craft_activity.gd")
const CRAFT_PREVIEWS := [
	["roast", "Skewer and roast", "dish_glowcap_skewer", ""],
	["stew", "Soup and stew", "dish_hearth_stew", ""],
	["oven", "Pie and oven", "dish_jungle_pie", ""],
	["brew", "Brew and tea", "drink_moss_ale", ""],
	["socket", "Socket a gem", "sword_bronze", "ember"],
	["remove", "Remove a gem", "helm_bronze", "ember"],
	["combine", "Combine gems", "gem_keen", "keen"],
	["armor", "Upgrade armor", "mail_bronze", ""],
	["harvest", "Harvest a crop", "root_tuber", ""],
]



## Dev tools exist only in debug builds (the exported game for players is a release build).
static func enabled() -> bool:
	return OS.is_debug_build()


## Every ready-made blueprint, learned or not: [{name, json}].
static func all_blueprints() -> Array:
	var out := []
	for id in BlueprintLibrary.IDS:
		out.append({name = BlueprintLibrary.NAMES[id], json = BlueprintLibrary.make(id).to_json()})
	for path in BlueprintMenu.all_files():
		if path.begins_with("res://"):
			out.append({name = path.get_file().get_basename().capitalize(), json = FileAccess.get_file_as_string(path)})
	return out


func _ready() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.04, 0.12, 0.95)  # purple: clearly not part of the real game
	bg.set_corner_radius_all(10)
	bg.set_content_margin_all(14)
	add_theme_stylebox_override("panel", bg)
	var v := VBoxContainer.new()
	add_child(v)
	var title := Label.new()
	title.text = "Dev menu  ·  P to close"
	title.add_theme_font_size_override("font_size", 20)
	v.add_child(title)
	var tabs := TabContainer.new()
	tabs.custom_minimum_size.x = 540
	v.add_child(tabs)
	var world_page := ScrollContainer.new()
	world_page.name = "World and building"
	world_page.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	world_page.custom_minimum_size.y = clampf(get_viewport_rect().size.y - 206.0, 200.0, 540.0)
	tabs.add_child(world_page)
	var world_tools := VBoxContainer.new()
	world_tools.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world_page.add_child(world_tools)
	var note := UiKit.label(world_tools, "Jump to a place or pick a blueprint to preview. Aim, Q / E to turn, left click to place. Press P at its Builder's Chest to fill it.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tools = HFlowContainer.new()
	world_tools.add_child(_tools)
	_list = VBoxContainer.new()
	world_tools.add_child(_list)
	if enabled():
		var games := VBoxContainer.new()
		games.name = "Minigames"
		games.add_theme_constant_override("separation", 6)
		tabs.add_child(games)
		UiKit.label(games, "Playtest an activity with sample gear and ingredients.", 14)
		var buttons := GridContainer.new()
		buttons.columns = 3
		buttons.add_theme_constant_override("h_separation", 7)
		buttons.add_theme_constant_override("v_separation", 7)
		games.add_child(buttons)
		for spec: Array in CRAFT_PREVIEWS:
			var button := UiKit.dark_button(Button.new(), 15)
			button.name = "CraftPreview_" + spec[0]
			button.text = spec[1]
			var card := TextureRect.new()
			card.texture = load("res://assets/ui/craft/card_%s.png" % spec[0])
			card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			card.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(card)
			card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
			card.offset_bottom = -31
			button.custom_minimum_size.y = clampf((get_viewport_rect().size.y - 196.) / 3., 60., 116.)
			for state in ["normal", "hover", "pressed", "hover_pressed"]:
				var frame := button.get_theme_stylebox(state).duplicate() as StyleBox
				frame.content_margin_top = button.custom_minimum_size.y - 29
				button.add_theme_stylebox_override(state, frame)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(_open_craft_preview.bind(spec))
			buttons.add_child(button)
	tabs.tab_changed.connect(func(_tab: int): reset_size.call_deferred())


func _open_craft_preview(spec: Array) -> void:
	if not enabled() or not is_visible_in_tree():
		return
	CraftActivity.begin(self, spec[0], spec[2], spec[3], func(): pass)


## Every place worth jumping to: {name: where}. The start, your bed, and each place the world grew (CaveMaker's *_spot).
static func places(maker: CaveMaker, bed := Vector3.INF) -> Dictionary:
	var out := {"Start": maker.spawn_point}
	if bed != Vector3.INF:
		out["Your bed"] = bed
	for p in maker.get_property_list():
		var n: String = p.name
		if n.ends_with("_spot") and maker.get(n) is Dictionary and maker.get(n).get("pos") is Vector3:
			out[n.trim_suffix("_spot").capitalize()] = maker.get(n).pos
	# F1143: the small Root Trees (you land in open air beside each one)
	var k := 0
	for t in RootPillars.plan(maker):
		if not t.get("small", false):
			continue
		k += 1
		var b: Vector3 = (t.bottom as Vector3) + Vector3.UP * 0.3
		for i in 8:
			var a := TAU * i / 8.0
			var p := b + Vector3(cos(a), 0.0, sin(a)) * (float(t.width) * 0.5 + 1.5)
			if maker.sdf_at(p + Vector3.UP * 1.0) > 0.6:
				out["Small Root Tree %d" % k] = p
				break
	return out


func refresh() -> void:
	UiKit.clear(_tools)
	var fast := Button.new()
	fast.text = "Fast forward: ON (x%d)" % FAST if Engine.time_scale > 1.0 else "Fast forward: off"
	fast.pressed.connect(func():
		Engine.time_scale = 1.0 if Engine.time_scale > 1.0 else FAST
		refresh())
	_tools.add_child(fast)
	var auth := GameAuthority.instance
	var me = auth.get_player(auth.local_peer_id()) if auth else null
	if me and auth.world and auth.world.maker:
		var at := places(auth.world.maker, me.bed_pos)
		for name in at:
			var b := Button.new()
			b.text = "Go: " + name
			var where: Vector3 = at[name]
			b.pressed.connect(func():
				me.node.global_position = where + Vector3.UP * 1.5
				if me.node is CharacterBody3D:
					me.node.velocity = Vector3.ZERO
				visible = false
				Controls.set_captured(true))
			_tools.add_child(b)
	UiKit.clear(_list)
	for e in all_blueprints():
		var r := Blueprint.from_json(e.json)
		var b := Button.new()
		b.custom_minimum_size = Vector2(520, 40)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if not r.ok:
			b.text = "%s  (broken: %s)" % [e.name, r.error]
			b.disabled = true
		else:
			var bp: Blueprint = r.blueprint
			b.text = "%s  ·  %d pieces  ·  %s" % [e.name, bp.pieces.size(), BuildMenu._cost_text(bp.cost())]
			var json: String = e.json
			b.pressed.connect(func():
				mode.start_blueprint(json, true)
				visible = false
				Controls.set_captured(true))
		_list.add_child(b)
