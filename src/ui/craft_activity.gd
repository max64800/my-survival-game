extends CanvasLayer
## A short, cancel-safe interaction before submitting the station's usual request.

const Stage := preload("res://src/ui/craft_activity_stage.gd")
const GROUP := "craft_activity"
const SEAR_SECONDS := 2.05
const CRUST_SECONDS := 2.85
const SPECS := {
	"roast": ["Turn over the coals", "Wait for the sizzle, then turn the skewer.", "Turn", 2],
	"stew": ["Scrape the pot", "Drag the ladle clockwise around the inside edge.", "Scrape", 1],
	"oven": ["Watch the crust", "Pull the tray when the crust turns golden.", "Pull tray", 1],
	"brew": ["Catch the foam", "Hold to pour, then release when the foam reaches the marked lip.", "Hold to pour", 1],
	"socket": ["Seat the gem", "Drag the loose gem from the bench to the marked setting.", "Place gem", 3],
	"remove": ["Rock the gem loose", "Press the highlighted side. Rock it back and forth three times.", "Loosen left", 3],
	"combine": ["Align the facets", "Click each outside gem until its mark lines up with the ring.", "Join gems", 1],
	"armor": ["Set the rivets", "Strike the marked rivet as its ring closes. Set all five.", "Strike", 5],
	"harvest": ["Twist and lift", "Grab the crop near its base and make a short twist.", "Twist", 1],
}

var kind: String
var item: String
var gem: String
var owner_node: Node
var submit: Callable
var _captured := false
var _finishing := false
var _time := 0.0
var _age := 0.0
var _rest := 0.0
var _impact := 0.0
var hits := 0
var _arranged := false
var _facets := Vector2(-3, 2)
var _stir := 0.0
var _twist := 0.0
var _lift := 0.0
var _fill := 0.0
var _held := false
var _dragging := false
var _last_pointer := Vector2.ZERO
var _lift_start := 0.0
var _play: SubViewportContainer
var _stage: Stage
var _cue: Label
var _tap: Button
var _steps: Label
var _meter: Control


static func cooking_kind(output: String) -> String:
	if Items.kind(output) in ["drink", "waterskin"] or output == "bugbane_oil":
		return "brew"
	if "pie" in output:
		return "oven"
	if "stew" in output or "broth" in output or "mash" in output or "risotto" in output or "hotpot" in output:
		return "stew"
	return "roast"


static func begin(anchor: Node, activity: String, item_id: String, gem_id: String, done: Callable) -> void:
	var tree := anchor.get_tree()
	if tree == null or tree.get_first_node_in_group(GROUP):
		return
	var game = load("res://src/ui/craft_activity.gd").new()
	game.kind = activity
	game.item = item_id
	game.gem = gem_id
	game.owner_node = anchor
	game.submit = done
	game.add_to_group(GROUP)
	tree.root.add_child(game)


func _ready() -> void:
	layer = 80
	_captured = Controls.captured()
	Controls.set_captured(false)
	_arranged = kind not in ["socket", "combine", "harvest"]
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.029, 0.032, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_to_group("cursor_menu")
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var panel := PanelContainer.new()
	UiKit.panel(panel, 14)
	panel.custom_minimum_size.x = minf(1060.0, get_viewport().get_visible_rect().size.x - 36.0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	var item_label := Items.display_name(item)
	if kind in ["socket", "remove"]:
		item_label += "  ·  Reverse side"
	var caption := UiKit.label(header, item_label, 15, UiKit.TEXT)
	caption.custom_minimum_size.x = clampf(panel.custom_minimum_size.x*.24, 110., 230.)
	caption.clip_text = true
	var title := UiKit.label(header, SPECS[kind][0], 29, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.heading_font())
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cancel := UiKit.dark_button(Button.new(), 14)
	cancel.custom_minimum_size.x = caption.custom_minimum_size.x
	cancel.text = "Cancel  [Esc]"
	cancel.pressed.connect(_close)
	header.add_child(cancel)
	_play = SubViewportContainer.new()
	_play.custom_minimum_size.y = clampf(get_viewport().get_visible_rect().size.y - 154.0, 165.0, 518.0)
	_play.stretch = true
	var edge := ShaderMaterial.new()
	edge.shader = preload("res://src/art/craft_falloff.gdshader")
	_play.material = edge
	_play.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_play.gui_input.connect(_work_input)
	box.add_child(_play)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_3d = Viewport.MSAA_2X
	_play.add_child(viewport)
	_stage = Stage.new()
	viewport.add_child(_stage)
	_stage.build(kind, item, gem)
	_play.resized.connect(_fit_view)
	_fit_view.call_deferred()
	if kind in ["roast","oven","armor","brew"]:
		_meter = Control.new()
		_meter.custom_minimum_size.y = 14
		_meter.draw.connect(_draw_meter)
		box.add_child(_meter)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 5)
	box.add_child(footer)
	_steps = UiKit.label(footer, "", 15, UiKit.AMBER)
	_steps.custom_minimum_size.x = 54
	_cue = UiKit.label(footer, SPECS[kind][1], 16, UiKit.TEXT)
	_cue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cue.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if kind == "combine":
		_turn_button(footer, "Turn left  [←]", _turn_left)
		_turn_button(footer, "Turn right  [→]", _turn_right)
	_tap = UiKit.gold_button(Button.new(), 16)
	_tap.custom_minimum_size = Vector2(162, 40)
	if kind == "brew":
		_tap.button_down.connect(_start_pour)
		_tap.button_up.connect(_stop_pour)
	else:
		_tap.pressed.connect(tap)
	footer.add_child(_tap)
	_update_steps()


func _draw_meter() -> void:
	var zone: Vector2 = {"roast": Vector2(.62,.94), "oven": Vector2(.74,1.),
		"armor": Vector2(.76,1.), "brew": Vector2(.77,.93)}[kind]
	var progress := _fill if kind == "brew" else _phase()
	var span := 1.0 if kind == "brew" else 1.14
	var width := _meter.size.x * .68 / span
	var left := _meter.size.x * .16
	var x := left + width * clampf(progress, 0., span)
	_meter.draw_rect(Rect2(left, 3, width * span, 8), Color("#543427"))
	_meter.draw_rect(Rect2(left, 4, x-left, 6), Color("#d68338"))
	_meter.draw_rect(Rect2(left + width * zone.x, 2, width * (zone.y-zone.x), 10), Color("#70b995"))
	_meter.draw_rect(Rect2(left, 3, width * span, 8), UiKit.AMBER, false)
	_meter.draw_colored_polygon(PackedVector2Array([Vector2(x,0),Vector2(x+6,7),
		Vector2(x,14),Vector2(x-6,7)]), Color("#fff1be"))


func _fit_view() -> void:
	var width := maxf(_play.size.x, 1.0)
	_stage.camera.size = maxf(_stage.view_height, _stage.view_width * _play.size.y / width)


func _turn_button(row: HBoxContainer, title: String, action: Callable) -> void:
	var button := UiKit.dark_button(Button.new(), 14)
	button.text = title
	button.pressed.connect(action)
	row.add_child(button)


func _turn_left() -> void:
	_turn_facet(true)


func _turn_right() -> void:
	_turn_facet(false)


func _turn_facet(left: bool) -> void:
	if _finishing:
		return
	if left:
		_facets.x = fposmod(_facets.x + 1.0, 8.0)
	else:
		_facets.y = fposmod(_facets.y - 1.0, 8.0)
	_arranged = _facets == Vector2.ZERO
	_cue.text = "Both facets lined up. Join the gems." if _arranged else SPECS[kind][1]
	_update_steps()


func _start_pour() -> void:
	if _finishing or _held:
		return
	_held = true
	_cue.text = "Keep pouring. Release at the marked lip."


func _stop_pour() -> void:
	if not _held:
		return
	_held = false
	if _fill >= 0.77 and _fill <= 0.93:
		_accept()
	elif _fill > 0.93:
		_cue.text = "The foam spilled. Let it settle and try again."
		_fill = 0.0
	else:
		_cue.text = "Below the mark. Hold to pour a little more."


func _engage_gesture(pos: Vector2) -> void:
	match kind:
		"socket":
			if _arranged:
				if _near(pos, _stage.socket_point(), 45.0):
					tap()
				return
			_dragging = _near(pos, _stage.point(_stage.tool.position), 59.0)
		"stew":
			_dragging = _near(pos, _stage.point(_stage.tool.position), 58.0)
		"harvest":
			var base := _stage.point(Stage.CROP)
			_dragging = _near(pos, base, 74.0)
			_lift_start = pos.y
	_last_pointer = pos


func _drag(pos: Vector2) -> void:
	if not _dragging or _finishing:
		return
	match kind:
		"socket":
			_stage.drag_gem(pos)
		"stew":
			var center := _stage.point(Stage.POT + Vector3.UP * 0.48)
			var arc := _arc(center, pos, 28.0, 150.0)
			_stir -= clampf(arc, 0.0, 0.42)
			if _stir <= -TAU * 0.77:
				_accept()
		"harvest":
			if _arranged:
				_lift = clampf((_lift_start - pos.y) / maxf(45.0, _play.size.y * 0.22), 0.0, 1.0)
				if _lift >= 1.0:
					_accept()
			else:
				var center := _stage.point(Stage.CROP)
				_twist = clampf(_twist + _arc(center, pos, 14.0, 85.0), -1.32, 1.32)
				if absf(_twist) >= 1.10:
					_arranged = true
					_lift_start = pos.y
					_cue.text = "Roots are loose. Drag straight up."
					_update_steps()
	_last_pointer = pos


func _arc(center: Vector2, pos: Vector2, low: float, high: float) -> float:
	var previous := _last_pointer - center
	var current := pos - center
	var scale_to := clampf(_play.size.y / 408.0, 0.50, 1.3)
	var distance := current.length() / scale_to
	if distance < low or distance > high or previous.length() < low * scale_to:
		return 0.0
	return previous.angle_to(current)


func _end_gesture(pos: Vector2) -> void:
	if kind == "socket" and _dragging and _near(pos, _stage.socket_point(), 45.0):
		_seat()
	if kind == "harvest" and not _finishing:
		_lift = 0.0
	_dragging = false


func _seat() -> void:
	_arranged = true
	_stage.start_socket_slide(_time)
	_rest = 0.20
	_cue.text = "Tap the gem three times to seat it."
	_update_steps()


func _near(pos: Vector2, center: Vector2, radius: float) -> bool:
	return pos.distance_to(center) <= radius * clampf(_play.size.y / 408.0, 0.58, 1.15)


func _work_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_drag(event.position)
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var pos: Vector2 = event.position
	if not event.pressed:
		if kind == "brew":
			_stop_pour()
		_end_gesture(pos)
		return
	if _finishing:
		return
	match kind:
		"socket", "stew", "harvest": _engage_gesture(pos)
		"brew":
			if _near(pos, _stage.point(Stage.CUP + Vector3.UP * 0.55), 104.0) or _near(pos, _stage.point(_stage.kettle.position), 90.0):
				_start_pour()
		"remove":
			var side := 0 if pos.x < _stage.socket_point().x else 1
			if _near(pos, _stage.point(_stage.marks[side].position), 54.0):
				_rock(side)
		"combine":
			if _near(pos, _stage.point(Stage.GEMS_AT[0]), 54.0):
				_turn_left()
			elif _near(pos, _stage.point(Stage.GEMS_AT[1]), 54.0):
				_turn_right()
			elif _near(pos, _stage.point(_stage.subject.position), 54.0):
				tap()
		"armor":
			if hits < _stage.rivets.size() and _near(pos, _stage.point(_stage.rivets[hits].position), 40.0):
				tap()
		"roast":
			if _near(pos, _stage.point(_stage.subject.position), 124.0) or _near(pos, _stage.point(_stage.marks[0].position), 46.0):
				tap()
		"oven":
			if _near(pos, _stage.point(_stage.subject.position), 124.0):
				tap()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if event.keycode == KEY_SPACE and not event.pressed and kind == "brew":
		_stop_pour()
	elif event.pressed:
		match event.keycode:
			KEY_ESCAPE: _close()
			KEY_SPACE:
				if kind == "brew":
					_start_pour()
				else:
					tap()
			KEY_LEFT, KEY_RIGHT:
				var left: bool = event.keycode == KEY_LEFT
				if kind == "combine":
					_turn_facet(left)
				elif kind == "remove":
					_rock(0 if left else 1)
			_: return
	else:
		return
	get_viewport().set_input_as_handled()


func _unhandled_input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()


func tap() -> void:
	if _rest > 0.0 or _finishing:
		return
	var phase := _phase()
	match kind:
		"roast":
			if phase >= 0.62 and phase <= 0.94:
				_accept()
			else:
				_cue.text = "Wait for the louder sizzle and bright coals."
		"oven":
			if phase >= 0.74 and phase <= 1.0:
				_accept()
			else:
				_cue.text = "The crust still needs a little color."
		"armor":
			if phase >= 0.76 and phase <= 1.0:
				_accept()
			else:
				_cue.text = "Strike when the ring reaches the rivet."
		"stew":
			_stir -= 1.31
			if _stir <= -TAU * 0.77:
				_accept()
		"remove": _rock(hits % 2)
		"socket":
			if _arranged:
				_accept()
			else:
				_seat()
		"combine":
			if _arranged:
				_accept()
		"harvest":
			if _arranged:
				_lift = 1.0
				_accept()
			else:
				_twist = 1.18
				_arranged = true
				_cue.text = "Roots are loose. Drag straight up."
				_update_steps()


func _rock(side: int) -> void:
	if _finishing or _rest > 0.0:
		return
	if side == hits % 2:
		_accept()
	else:
		_cue.text = "Use the other side of the setting."


func _accept() -> void:
	if _finishing:
		return
	hits += 1
	_impact = 1.0
	_age = 0.0
	var sound := "craft" if kind == "armor" else ("cook" if kind in ["roast", "stew", "oven", "brew"] else "pickup")
	Sfx.ui(sound, -19.0)
	_finishing = hits >= int(SPECS[kind][3])
	_rest = 0.61 if _finishing else 0.24
	_dragging = false
	_cue.text = "Done." if _finishing else {
		"roast": "One side done. Watch the coals for the second turn.",
		"socket": "Keep tapping the stone.",
		"remove": "Now press the %s side." % ("left" if hits % 2 == 0 else "right"),
		"armor": "Move to the next rivet.",
	}[kind]
	_update_steps()


func _update_steps() -> void:
	var total: int = SPECS[kind][3]
	_steps.text = "%d / %d" % [hits, total] if total > 1 else ""
	var action: String = SPECS[kind][2]
	match kind:
		"socket":
			action = "Tap gem" if _arranged else "Place gem"
		"harvest":
			action = "Lift crop" if _arranged else "Twist crop"
		"remove":
			action = "Loosen left" if hits % 2 == 0 else "Loosen right"
	_tap.text = "%s  [Space]" % action
	_tap.disabled = _finishing or (kind == "combine" and not _arranged)


func _phase() -> float:
	match kind:
		"roast": return _age / SEAR_SECONDS
		"oven": return _age / CRUST_SECONDS
		"armor": return _age / (1.05 + float(hits % 3) * 0.18)
	return 0.0


func _process(delta: float) -> void:
	if is_queued_for_deletion():
		return
	if not is_instance_valid(owner_node) or (owner_node is Control and not (owner_node as Control).is_visible_in_tree()):
		_close()
		return
	_time += delta
	if _meter:
		_meter.queue_redraw()
	_rest = maxf(0.0, _rest - delta)
	_impact = move_toward(_impact, 0.0, delta * 2.35)
	if _finishing and _rest <= 0.0:
		_close()
		if submit.is_valid():
			submit.call()
		return
	var step := minf(delta, 0.075)
	if _held and kind == "brew":
		var previous_fill := _fill
		_fill = minf(1.0, _fill + step * 0.44)
		if previous_fill < 0.77 and _fill >= 0.77:
			_cue.text = "At the mark. Release now."
		elif previous_fill <= 0.93 and _fill > 0.93:
			_cue.text = "Foam overflowing."
	if _rest <= 0.0:
		var previous := _phase()
		_age += step
		var phase := _phase()
		if kind == "roast" and previous < 0.62 and phase >= 0.62:
			_cue.text = "Sizzle. Turn now."
			Sfx.ui("cook", -21.0)
		elif kind == "oven" and previous < 0.74 and phase >= 0.74:
			_cue.text = "Golden. Pull the tray."
		if phase > 1.14:
			_age = 0.0
			_cue.text = "Let the heat build again." if kind != "armor" else "Wait for the ring to close again."
	var show_phase := minf(_phase(), 1.0)
	if kind == "oven" and _finishing:
		show_phase = 0.91
	_stage.animate(_time, show_phase, _impact, hits, _arranged, _facets * (TAU / 8.0),
		_stir, _lift if kind == "harvest" else _fill, _held or _dragging, _twist, hits % 2)


func _close() -> void:
	if is_queued_for_deletion():
		return
	Controls.set_captured(_captured)
	queue_free()
