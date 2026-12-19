class_name UiKit
## The menu look for every panel, slot and button. Dec 10 (owner: the painted oak-and-gold kit "looks AI sloppy",
## picked "clean and dark"): flat dark slate, thin old-iron edges, and ember orange ONLY for what's picked.
## Drawn in code (StyleBoxFlat), no pictures. The old painted kit stays in assets/ui/kit/ (unused).

## Each piece's default space between its edge and what's inside (left, top, right, bottom).
const MARGINS := {
	panel = Vector4(22, 22, 22, 22), panel_title = Vector4(22, 22, 22, 22),
	slot = Vector4(6, 6, 6, 6), slot_selected = Vector4(6, 6, 6, 6), bar = Vector4(6, 6, 6, 6),
	button_gold = Vector4(16, 8, 16, 8), button_gold_hover = Vector4(16, 8, 16, 8),
	button_gold_pressed = Vector4(16, 8, 16, 8), button_dark = Vector4(16, 8, 16, 8),
	tab = Vector4(16, 6, 16, 6), tab_selected = Vector4(16, 6, 16, 6),
	slider_track = Vector4(8, 0, 8, 0), slider_fill = Vector4(8, 0, 8, 0),
	card = Vector4(8, 8, 8, 8), tooltip = Vector4(12, 10, 12, 10), divider = Vector4(0, 5, 0, 5),
}
const SLATE := Color(0.075, 0.078, 0.085, 0.94)  ## big panels
const INSET := Color(0.05, 0.052, 0.058, 0.9)  ## slots: a step darker than the panel
const RAISED := Color(0.11, 0.112, 0.12, 0.95)  ## tabs, dark buttons, cards
const IRON := Color(0.3, 0.29, 0.28)  ## thin edges
const IRON_LIGHT := Color(0.44, 0.42, 0.39)
const EMBER := Color(0.95, 0.52, 0.18)  ## the one accent: picked slot, picked tab, the Make button
const AMBER := Color(0.94, 0.86, 0.72)  ## titles and headings (warm white, not gold)
const TEXT := Color(0.88, 0.85, 0.8)  ## normal text
const DIM := Color(0.6, 0.58, 0.55)  ## hints
const DARK_TEXT := Color(0.18, 0.1, 0.04)  ## on light/ember plates
const MISSING := Color(1.0, 0.45, 0.4)  ## not enough of something

static var _styles := {}
static var _heading: Font
static var _forge: ImageTexture  ## the panel picture, drawn once
static var _menu_focus: StyleBoxFlat
static var _menu_styles := {}


static func menu_focus(control: Control) -> void:
	if _menu_focus == null:
		_menu_focus = StyleBoxFlat.new()
		_menu_focus.draw_center = false
		_menu_focus.border_color = AMBER
		_menu_focus.set_border_width_all(2)
		_menu_focus.set_corner_radius_all(3)
	control.focus_mode = Control.FOCUS_ALL
	control.add_theme_stylebox_override("focus", _menu_focus)


static func menu_style(kind: String, pad := 12) -> StyleBoxFlat:
	var key := "%s:%d" % [kind, pad]
	if _menu_styles.has(key):
		return _menu_styles[key]
	var surface := StyleBoxFlat.new()
	surface.set_content_margin_all(pad)
	surface.set_corner_radius_all(5)
	surface.set_border_width_all(1)
	surface.bg_color = Color(0.075, 0.088, 0.095, 0.97)
	surface.border_color = Color(0.20, 0.25, 0.26)
	match kind:
		"panel":
			surface.bg_color = Color(0.04, 0.054, 0.061, 0.97)
			surface.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
			surface.shadow_size = 12
		"hover":
			surface.bg_color = Color(0.13, 0.15, 0.15)
			surface.border_color = Color(0.44, 0.46, 0.43)
		"active":
			surface.bg_color = Color(0.17, 0.12, 0.087)
			surface.border_color = EMBER
			surface.border_width_left = 3
		"primary", "primary_hover":
			surface.bg_color = EMBER.lightened(0.10) if kind == "primary_hover" else EMBER
			surface.border_color = surface.bg_color
	_menu_styles[key] = surface
	return surface


static func menu_button(button: Button, font_size := 16, primary := false) -> Button:
	button.add_theme_stylebox_override("normal", menu_style("primary" if primary else "card"))
	button.add_theme_stylebox_override("hover", menu_style("primary_hover" if primary else "hover"))
	button.add_theme_stylebox_override("pressed", menu_style("primary" if primary else "active"))
	button.add_theme_stylebox_override("hover_pressed", menu_style("primary_hover" if primary else "active"))
	button.add_theme_stylebox_override("disabled", menu_style("card"))
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(key, DARK_TEXT if primary else TEXT)
	button.add_theme_color_override("font_disabled_color", DIM)
	button.add_theme_font_override("font", heading_font())
	button.add_theme_font_size_override("font_size", font_size)
	menu_focus(button)
	return button


## Titles and buttons: Alegreya Sans Bold, the same family as all other text (project setting gui/theme/custom_font).
## Dec 10: the fancy Cinzel capitals were part of the "AI fantasy menu" look.
const HEADING_FONT := "res://assets/fonts/AlegreyaSans-Bold.ttf"

static func heading_font() -> Font:
	if _heading == null:
		_heading = load(HEADING_FONT)
	return _heading


## The style for one piece. `pad` = space between the edge and what's inside;
## `pad_x` (if set) = the space left and right instead.
static func style(piece: String, pad: float = -1.0, pad_x: float = -1.0) -> StyleBox:
	var key := "%s|%s|%s" % [piece, pad, pad_x]
	if not _styles.has(key):
		var s := _make(piece)
		var m: Vector4 = MARGINS[piece]
		s.content_margin_left = m.x
		s.content_margin_top = m.y
		s.content_margin_right = m.z
		s.content_margin_bottom = m.w
		if pad >= 0.0:
			s.set_content_margin_all(pad)
		if pad_x >= 0.0:
			s.content_margin_left = pad_x
			s.content_margin_right = pad_x
		_styles[key] = s
	return _styles[key]


static func _make(piece: String) -> StyleBox:
	if piece == "divider":
		var line := StyleBoxLine.new()
		line.color = IRON
		line.thickness = 1
		return line
	if piece == "panel" or piece == "panel_title":
		var t := StyleBoxTexture.new()
		if _forge == null:
			_forge = _forged_panel()
		t.texture = _forge
		t.set_texture_margin_all(FORGE_EDGE)
		return _iron("panel", t, false)
	var s := StyleBoxFlat.new()
	s.set_corner_radius_all(3)
	s.border_color = IRON
	s.set_border_width_all(1)
	match piece:
		"slot":
			s.bg_color = INSET
			s.border_width_bottom = 2  # a slightly heavier lower lip: sits in the panel like a pocket
		"slot_selected":
			s.bg_color = Color(0.13, 0.085, 0.055, 0.95)
			s.border_color = EMBER
			s.set_border_width_all(2)
		"card", "button_dark", "tab":
			s.bg_color = RAISED
		"tab_selected":
			s.bg_color = RAISED
			s.border_color = EMBER
			s.border_width_bottom = 2
		"tooltip":
			s.bg_color = SLATE
			s.border_color = IRON_LIGHT
		"button_gold":
			s.bg_color = EMBER.darkened(0.5)
			s.border_color = EMBER.darkened(0.1)
		"button_gold_hover":
			s.bg_color = EMBER.darkened(0.35)
			s.border_color = EMBER
		"button_gold_pressed":
			s.bg_color = EMBER.darkened(0.6)
			s.border_color = EMBER.darkened(0.2)
		"slider_track":
			s.bg_color = INSET
		"slider_fill":
			s.bg_color = EMBER.darkened(0.25)
			s.set_border_width_all(0)
		"bar":
			s.bg_color = INSET
	# Dec 10 (owner OK'd the artifact): slots, bars, tabs and buttons sit in a worn forged-iron rim.
	if piece in ["slot", "slot_selected", "bar"]:
		s.set_border_width_all(0)
		return _iron("bar" if piece == "bar" else "slot", s, piece == "slot_selected")
	if piece in ["tab", "tab_selected", "button_dark"] or piece.begins_with("button_gold"):
		s.set_border_width_all(0)
		s.border_width_bottom = 2 if piece == "tab_selected" else 0  # the picked tab keeps its ember underline
		return _iron("button", s, false)
	return s


static func _iron(kind: String, fill: StyleBox, ember: bool) -> IronStyle:
	var st := IronStyle.new()
	st.kind = kind
	st.fill = fill
	st.ember = ember
	return st


const FORGE_SIZE := 384  ## the panel picture; big panels are about this size, so the grain barely stretches
const FORGE_EDGE := 22  ## corners (rivets, cut corners) keep this many pixels unstretched


## Dec 10 (owner: dark look "too simple", picked "handmade touches"): the panel picture, drawn once in code:
## soft slate grain with a shadow round the edge. The forged iron frame on top is drawn by IronStyle.
static func _forged_panel() -> ImageTexture:
	var n := FastNoiseLite.new()
	n.seed = 7
	n.frequency = 0.035
	var fine := FastNoiseLite.new()
	fine.seed = 11
	fine.frequency = 0.4
	var img := Image.create(FORGE_SIZE, FORGE_SIZE, false, Image.FORMAT_RGBA8)
	var last := FORGE_SIZE - 1
	for y in FORGE_SIZE:
		for x in FORGE_SIZE:
			var d := mini(mini(x, y), mini(last - x, last - y))  # pixels from the nearest edge
			if mini(x, last - x) + mini(y, last - y) < 9:  # cut-off corners, under the iron's corners
				continue
			var g := 0.03 * n.get_noise_2d(x, y) + 0.012 * fine.get_noise_2d(x, y)
			var c := Color(SLATE.r + g, SLATE.g + g, SLATE.b + g * 1.1, SLATE.a)
			img.set_pixel(x, y, c.darkened(0.35 * clampf(1.0 - (d - 6) / 14.0, 0.0, 1.0)))  # soft shadow inside the iron
	return ImageTexture.create_from_image(img)


## A big framed panel (bag, crafting, chests...): iron frame, and now and then a dwarf rune burns into an empty spot.
static func panel(p: PanelContainer, pad: float = 22.0) -> void:
	p.add_theme_stylebox_override("panel", style("panel", pad))
	if pad >= 14.0 and not p.has_meta("runes"):  # panel() can be called again on the same panel
		p.set_meta("runes", true)
		p.add_child(RuneBurner.new(), false, Node.INTERNAL_MODE_FRONT)  # internal: drawn under the contents, never in get_children()


## A panel's title, centred at the top, standing on a thin iron line (no plate: Dec 10, "handmade touches").
static func title(parent: Node, text: String) -> Label:
	var plate := PanelContainer.new()
	var under := StyleBoxFlat.new()
	under.bg_color = Color(0, 0, 0, 0)
	under.border_color = IRON_LIGHT
	under.border_width_bottom = 1
	under.content_margin_bottom = 4
	under.content_margin_left = 26
	under.content_margin_right = 26
	plate.add_theme_stylebox_override("panel", under)
	plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	plate.custom_minimum_size = Vector2(170, 0)
	parent.add_child(plate)
	var l := label(plate, text, 21, AMBER)
	l.add_theme_font_override("font", heading_font())
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	return l


static func label(parent: Node, text: String = "", size: int = 15, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l


## The main action button (Craft, Upgrade...): dark ember.
static func gold_button(b: Button, font_size: int = 16) -> Button:
	b.add_theme_stylebox_override("normal", style("button_gold", 8))
	b.add_theme_stylebox_override("hover", style("button_gold_hover", 8))
	b.add_theme_stylebox_override("pressed", style("button_gold_pressed", 8))
	b.add_theme_stylebox_override("disabled", style("button_dark", 8))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, AMBER)
	b.add_theme_color_override("font_disabled_color", DIM)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_font_override("font", heading_font())
	b.focus_mode = Control.FOCUS_NONE
	return b


## A dark button; toggle buttons (×1 ×5 All, tabs) get an ember underline while picked.
static func dark_button(b: Button, font_size: int = 14) -> Button:
	b.add_theme_stylebox_override("normal", style("tab", 6, 22))
	b.add_theme_stylebox_override("hover", style("tab_selected", 6, 22))
	b.add_theme_stylebox_override("pressed", style("tab_selected", 6, 22))
	b.add_theme_stylebox_override("hover_pressed", style("tab_selected", 6, 22))
	b.add_theme_stylebox_override("disabled", style("tab", 6, 22))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(c, TEXT)
	b.add_theme_color_override("font_pressed_color", AMBER)
	b.add_theme_color_override("font_hover_pressed_color", AMBER)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_font_override("font", heading_font())
	b.focus_mode = Control.FOCUS_NONE
	return b


## A slider: ember fill, dark track, a plain ember knob.
static func slider(s: HSlider) -> HSlider:
	var track := style("slider_track")
	track.content_margin_top = 7
	track.content_margin_bottom = 7
	var fill := style("slider_fill")
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	var img := Image.create(12, 22, false, Image.FORMAT_RGBA8)  # a plain ember knob
	img.fill(EMBER.darkened(0.1))
	var knob := ImageTexture.create_from_image(img)
	s.add_theme_icon_override("grabber", knob)
	s.add_theme_icon_override("grabber_highlight", knob)
	s.focus_mode = Control.FOCUS_NONE
	s.custom_minimum_size.y = 30
	return s


## A text box: dark inset, amber when you're typing in it.
static func line_edit(e: LineEdit) -> LineEdit:
	e.add_theme_stylebox_override("normal", style("card", 10, 14))
	e.add_theme_stylebox_override("focus", style("slot_selected", 10, 14))
	e.add_theme_color_override("font_color", TEXT)
	e.add_theme_color_override("font_placeholder_color", DIM)
	e.add_theme_font_size_override("font_size", 16)
	return e


## A thin iron line between parts of a panel.
static func divider(parent: Node) -> Control:
	var d := Panel.new()
	d.add_theme_stylebox_override("panel", style("divider", 0))
	d.custom_minimum_size = Vector2(0, 11)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(d)
	return d


## Empties a box right away. Plain queue_free() leaves the old children in place until the next
## frame, so a panel refilled in the same frame briefly holds old + new, grows, and never shrinks
## back (owner: "the build menu keeps expanding every time I click").
static func clear(parent: Node) -> void:
	for c in parent.get_children():
		parent.remove_child(c)
		c.queue_free()


## Shrinks a floating panel back to just what it holds (after its content got smaller).
static func fit(panel: Control) -> void:
	panel.reset_size.call_deferred()


## Half hearts for healing (food cards): `halves` 1 = ½ heart, 2 = 1 heart ... 10 = 5 hearts.
static func hearts(halves: int, size: int = 18) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in ceili(halves / 2.0):
		var t := TextureRect.new()
		t.texture = load("res://assets/ui/heart_half.png" if i * 2 + 1 == halves else "res://assets/ui/heart.png")
		t.custom_minimum_size = Vector2(size, size)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(t)
	return box
