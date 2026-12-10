class_name UiKit
## The menu look for every panel, slot and button. Dec 10 (owner: the painted oak-and-gold kit "looks AI sloppy",
## picked "clean and dark"): flat dark slate, thin old-iron edges, and ember orange ONLY for what's picked.
## Drawn in code (StyleBoxFlat), no pictures. The old painted kit stays in assets/ui/kit/ (unused).

## Each piece's default space between its edge and what's inside (left, top, right, bottom).
const MARGINS := {
	panel = Vector4(22, 22, 22, 22), panel_title = Vector4(22, 22, 22, 22),
	slot = Vector4(6, 6, 6, 6), slot_selected = Vector4(6, 6, 6, 6),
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
		return t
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
	return s


const FORGE_SIZE := 384  ## the panel picture; big panels are about this size, so the grain barely stretches
const FORGE_EDGE := 22  ## corners (rivets, cut corners) keep this many pixels unstretched


## Dec 10 (owner: dark look "too simple", picked "handmade touches"): the panel picture, drawn once in code:
## soft slate grain, an uneven hand-forged iron rim, cut-off corners, a rivet in each corner, a soft shadow inside the rim.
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
			if mini(x, last - x) + mini(y, last - y) < 7:  # cut-off corners
				continue
			var rim := 5 + int(2.5 * (n.get_noise_1d((x + y) * 3.0) + 1.0) * 0.5)  # rim 5-7 px, uneven
			var c: Color
			if d == 0:
				c = Color(0.02, 0.02, 0.022)
			elif d < rim:
				c = IRON.lerp(IRON_LIGHT, 0.5 + 0.5 * n.get_noise_2d(x * 4.0, y * 4.0)).darkened(0.15 if d == rim - 1 else 0.0)
				c = c.darkened(0.2 * maxf(fine.get_noise_2d(x, y), 0.0))
			elif d == rim:
				c = Color(0.025, 0.025, 0.028)
			else:
				var g := 0.03 * n.get_noise_2d(x, y) + 0.012 * fine.get_noise_2d(x, y)
				c = Color(SLATE.r + g, SLATE.g + g, SLATE.b + g * 1.1)
				c = c.darkened(0.35 * clampf(1.0 - (d - rim) / 14.0, 0.0, 1.0))  # soft shadow inside the rim
			c.a = SLATE.a if d > rim else 1.0
			img.set_pixel(x, y, c)
	for corner in [Vector2(14, 14), Vector2(last - 14, 14), Vector2(14, last - 14), Vector2(last - 14, last - 14)]:
		for y in range(-6, 7):
			for x in range(-6, 7):
				var r := Vector2(x, y).length()
				if r <= 4.5:  # rivet head: lit from the top-left
					img.set_pixelv(corner + Vector2(x, y), IRON_LIGHT.lerp(Color(0.62, 0.59, 0.55), clampf(-(x + y) / 6.0, 0.0, 1.0)).darkened(0.35 * clampf((x + y) / 6.0, 0.0, 1.0)))
				elif r <= 5.6:
					img.set_pixelv(corner + Vector2(x, y), Color(0.02, 0.02, 0.022))
	return ImageTexture.create_from_image(img)


## A big framed panel (bag, crafting, chests...), with glowing runes along the inside of its rim.
static func panel(p: PanelContainer, pad: float = 22.0) -> void:
	p.add_theme_stylebox_override("panel", style("panel", pad))
	if pad >= 14.0 and not p.has_meta("runes"):  # panel() can be called again on the same panel
		p.set_meta("runes", true)
		p.draw.connect(_draw_runes.bind(p, pad))


const RUNE_GLOW := Color(0.45, 0.85, 0.92)  ## crystal blue (owner Dec 10: runes that "hum in and out, like crystals")
static var _glyphs: Array = []  ## our own made-up dwarf letters: each is a list of straight chisel strokes


## Builds the rune alphabet once: every letter has a straight stem and 1-3 straight branches, like
## marks chiselled into stone. Made up here, not copied from any real or game alphabet.
static func _rune_alphabet() -> Array:
	if _glyphs.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 1207
		var spots := [Vector2(0, 0), Vector2(1, 0), Vector2(0, 0.5), Vector2(1, 0.5), Vector2(0, 1), Vector2(1, 1)]
		for i in 24:
			var stem_x := 0.0 if i % 3 == 0 else 0.5
			var strokes: Array = [[Vector2(stem_x, 0), Vector2(stem_x, 1)]]
			for b in rng.randi_range(1, 3):
				var on_stem := Vector2(stem_x, [0.0, 0.33, 0.5, 0.66, 1.0][rng.randi() % 5])
				var to: Vector2 = spots[rng.randi() % spots.size()]
				if absf(to.x - stem_x) > 0.1:
					strokes.append([on_stem, to])
			_glyphs.append(strokes)
	return _glyphs


## Draws a ring of runes in the space between the iron rim and the panel's contents. Each letter glows on
## its own beat, so a slow wave of light runs round the panel. Redraws itself only while the panel is shown.
static func _draw_runes(p: Control, pad: float) -> void:
	var letters := _rune_alphabet()
	var h := clampf(pad * 0.42, 6.0, 10.0)
	var w := h * 0.55
	var step := w + h * 0.55
	var inset := (7.0 + pad) * 0.5  # middle of the empty strip
	var t := Time.get_ticks_msec() / 1000.0
	var corner := 32.0  # keep clear of the corner rivets
	var spots: Array = []  # [top-left of the letter, rotation]
	var x := corner
	while x + w < p.size.x - corner:
		spots.append(Vector2(x, inset - h * 0.5))
		spots.append(Vector2(p.size.x - x - w, p.size.y - inset - h * 0.5))
		x += step
	var y := corner
	while y + h < p.size.y - corner:
		spots.append(Vector2(inset - w * 0.5, y))
		spots.append(Vector2(p.size.x - inset - w * 0.5, p.size.y - y - h))
		y += h + h * 0.6
	for i in spots.size():
		if i % 13 == 12:
			continue  # a gap between "words"
		var glow := 0.5 + 0.5 * sin(t * 1.1 - i * 0.23)
		var a := 0.1 + 0.3 * glow * glow
		var at: Vector2 = spots[i]
		for stroke in letters[(i * 7 + i / 5) % letters.size()]:
			var p0: Vector2 = at + stroke[0] * Vector2(w, h)
			var p1: Vector2 = at + stroke[1] * Vector2(w, h)
			p.draw_line(p0, p1, Color(RUNE_GLOW, a * 0.3), 3.0, true)  # soft glow around the stroke
			p.draw_line(p0, p1, Color(RUNE_GLOW, a), 1.2, true)
	# Keep humming: redraw once next frame. (Not call_deferred: that re-queued itself inside the same
	# flush and crashed the game, Dec 10.) A hidden panel doesn't draw, so it stops by itself.
	var tree := p.get_tree()
	if tree and not tree.process_frame.is_connected(p.queue_redraw):
		tree.process_frame.connect(p.queue_redraw, CONNECT_ONE_SHOT)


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
