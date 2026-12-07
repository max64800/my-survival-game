class_name MapPanel
extends PanelContainer
## The map screen (M). F1127 (owner, Dec 2): one hand-drawn parchment map of the biome (MapView): scroll to zoom,
## drag to move, all depths on one page with the one you look at drawn strongest. Beside the map, "Look higher /
## deeper" picks the depth to draw strongest, shown in metres.
## F1169 (owner, Dec 5): a header with the zone's number and name, and 12 "?" for its dungeons and 12 for its ruins
## that fill in as the group finds them (point at a found one: its name, a dungeon's level and boss, F1168).
## F1170: the legend is short and big. F1167: no automatic marks on the paper, only the group's own markers.

var data: MapData
var floor := 0  ## the depth drawn strongest
var view := MapView.new()
var _player_pos := Vector3.ZERO
var _biome := "mossy"
const BIOME_NAMES := {"mossy": "Mossy Hollows", "fungal": "Fungal Jungle"}
const SLOTS := 12  ## dungeons and ruins per zone (owner: 12 each)
const SLOT := 28.0  ## one slot's size (px)
const UNKNOWN_COLOR := Color(0.55, 0.47, 0.36)

var _zone: Label
var _rows := {}  ## "dungeon"/"ruin" -> {count: Label, slots: HBoxContainer}
var _depth_label: Label
var _depth: Label
var _fly_note: Label


## "Dwarf workshop" look (owner F187): the header, the map in a frame, and beside it the depth picker and a legend.
func _ready() -> void:
	UiKit.panel(self)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	_build_header(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style("card", 8))
	row.add_child(frame)
	view.custom_minimum_size = Vector2(640, 500)  # fits a 900 px tall window with the frame and the header
	frame.add_child(view)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(220, 0)
	side.add_theme_constant_override("separation", 8)
	row.add_child(side)
	var depths := PanelContainer.new()
	depths.add_theme_stylebox_override("panel", UiKit.style("card", 10))
	side.add_child(depths)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 6)
	depths.add_child(fv)
	var up := UiKit.dark_button(Button.new(), 17)
	up.text = "▲  Look higher"
	up.pressed.connect(func(): show_floor(floor + 1))
	fv.add_child(up)
	_depth_label = UiKit.label(fv, "", 19, UiKit.AMBER)
	_depth_label.add_theme_font_override("font", UiKit.heading_font())
	_depth_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_depth = UiKit.label(fv, "", 15, UiKit.DIM)
	_depth.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var down := UiKit.dark_button(Button.new(), 17)
	down.text = "▼  Look deeper"
	down.pressed.connect(func(): show_floor(floor - 1))
	fv.add_child(down)
	# F1170 (owner, Dec 5: "the legend is too small"): three big lines, nothing to decode
	var legend := PanelContainer.new()
	legend.add_theme_stylebox_override("panel", UiKit.style("card", 12))
	side.add_child(legend)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 6)
	legend.add_child(lv)
	var lt := UiKit.label(lv, "Legend", 20, UiKit.AMBER)
	lt.add_theme_font_override("font", UiKit.heading_font())
	lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.divider(lv)
	for entry in [["you", "You"], ["pin", "Markers"], ["faint", "Faint: other depths"]]:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		lv.add_child(r)
		r.add_child(_legend_symbol(entry[0]))
		var t := UiKit.label(r, entry[1], 18, UiKit.TEXT)
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiKit.divider(lv)
	var how := UiKit.label(lv, "Right-click the map to place a marker. Everyone in your group sees it, on the map and on the compass.", 15, UiKit.DIM)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.custom_minimum_size = Vector2(196, 0)  # a wrapping label needs a width, or it grows very tall
	_fly_note = UiKit.label(side, "Flying: the whole map and every place are shown.", 15, UiKit.AMBER)
	_fly_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fly_note.custom_minimum_size = Vector2(210, 0)
	_fly_note.visible = false
	var foot := UiKit.label(box, "Scroll: zoom    Drag: move    Right-click: marker    Double-click: back to you    M: close", 15, UiKit.DIM)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## A legend symbol drawn the same way as on the map (the font's ▲ and ● came out tiny), 34 px.
func _legend_symbol(kind: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(34, 34)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(_draw_symbol.bind(c, kind))
	return c


static func _draw_symbol(c: Control, kind: String) -> void:
	var m := Vector2(17, 17)
	if kind == "you":
		var tri := MapView.player_triangle(m + Vector2(0, 2), 0.0)
		for i in tri.size():
			tri[i] = m + (tri[i] - m) * 1.5
		c.draw_colored_polygon(tri, MapView.PLAYER_COLOR)
		c.draw_polyline(tri + PackedVector2Array([tri[0]]), Color(0.1, 0.05, 0.02), 1.5)
	elif kind == "pin":
		MapPins.draw_pin(c, m + Vector2(0, 12), 9.0, 1.0)
	else:
		c.draw_rect(Rect2(4, 6, 26, 22), Color(0.86, 0.78, 0.6, 0.35))
		for k in range(10, 28, 5):  # (faint stripes, like the other depths on the map)
			c.draw_line(Vector2(6, k), Vector2(28, k), Color(0.45, 0.37, 0.28, 0.6), 1.0)
		c.draw_rect(Rect2(4, 6, 26, 22), Color(0.62, 0.53, 0.38), false, 1.0)


## F1169: "Zone 1 · Mossy Hollows" and a row of 12 slots each for dungeons and ruins.
func _build_header(box: VBoxContainer) -> void:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 24)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(head)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UiKit.style("tab", 8, 22))
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(plate)
	_zone = UiKit.label(plate, "", 24, UiKit.AMBER)
	_zone.add_theme_font_override("font", UiKit.heading_font())
	_zone.add_theme_constant_override("outline_size", 4)
	_zone.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.02))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	head.add_child(rows)
	for kind in ["dungeon", "ruin"]:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 3)
		rows.add_child(r)
		var count := UiKit.label(r, "", 16, UiKit.TEXT)
		count.custom_minimum_size = Vector2(130, 0)
		var slots := HBoxContainer.new()
		slots.add_theme_constant_override("separation", 3)
		r.add_child(slots)
		_rows[kind] = {count = count, slots = slots}


## The zone's places of `kind` in slot order: [{spot (or {}), found}]. Dungeons sit in their level's slot (1-12),
## ruins fill in from the left as they are found. Always at least SLOTS slots.
func slots_of(kind: String) -> Array[Dictionary]:
	var spots: Array[Dictionary] = []
	var lm := Landmarks.instance
	if lm:
		for s in lm.spots:
			if s.kind == kind and CaveMaker.biome_at(s.pos) == _biome:
				spots.append(s)
	var out: Array[Dictionary] = []
	if kind == "dungeon" and _biome == "mossy":
		for d in DungeonList.LIST:
			var at := {}
			for s in spots:
				if MapView.dungeon_id(s) == d.id:
					at = s
			out.append({spot = at, found = not at.is_empty() and lm.is_found(int(at.id))})
	else:
		for s in spots:
			if lm.is_found(int(s.id)):
				out.append({spot = s, found = true})
		while out.size() < maxi(SLOTS, spots.size()):
			out.append({spot = {}, found = false})
	while out.size() < SLOTS:
		out.append({spot = {}, found = false})
	return out


## Fills in the header for the zone you are in.
func refresh_header() -> void:
	var zone := 1
	for i in CaveMaker.BIOMES.size():
		if CaveMaker.BIOMES[i].id == _biome:
			zone = i + 1
	_zone.text = "Zone %d · %s" % [zone, BIOME_NAMES.get(_biome, _biome)]
	for kind in _rows:
		var slots: HBoxContainer = _rows[kind].slots
		for c in slots.get_children():
			slots.remove_child(c)
			c.queue_free()
		var list := slots_of(kind)
		var n := 0
		for i in list.size():
			var e: Dictionary = list[i]
			n += 1 if e.found else 0
			slots.add_child(_slot(kind, e, i))
		_rows[kind].count.text = "%s  %d / %d" % ["Dungeons" if kind == "dungeon" else "Ruins", n, list.size()]


## One slot: a "?" until found, then the place's symbol; pointing at it tells what it is.
func _slot(kind: String, e: Dictionary, i: int) -> Control:
	var c := PanelContainer.new()
	var box := StyleBoxFlat.new()  # (a plain dark tile: the card art's corner studs hid the "?")
	box.bg_color = Color(0.13, 0.09, 0.06)
	box.border_color = Color(0.45, 0.34, 0.2) if not e.found else Landmarks.COLORS.get(kind, Landmarks.COLORS.ruin)
	box.set_border_width_all(2)
	box.set_corner_radius_all(5)
	box.set_content_margin_all(2)
	c.add_theme_stylebox_override("panel", box)
	c.custom_minimum_size = Vector2.ONE * SLOT
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	if e.found:
		var t := TextureRect.new()
		t.texture = Landmarks.icon(kind)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.modulate = Landmarks.COLORS.get(kind, Landmarks.COLORS.ruin)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(t)
		c.tooltip_text = "\n".join(MapView.place_lines(e.spot))
	else:
		var q := UiKit.label(c, "?", 18, UNKNOWN_COLOR)
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		c.tooltip_text = ("Dungeon level %d: not found yet" % (i + 1)) if kind == "dungeon" and _biome == "mossy" \
				else ("A %s not found yet" % ("dungeon" if kind == "dungeon" else "ruin"))
	return c


## `yaw`: where you look (the camera, radians turned left from north). `flying`: dev fly (F6) shows everything.
func open(p_data: MapData, player_pos: Vector3, yaw: float, flying := false) -> void:
	data = p_data
	_player_pos = player_pos
	_biome = CaveMaker.biome_at(player_pos)
	view.show_map(data, _biome, player_pos, yaw, flying)
	_fly_note.visible = flying
	refresh_header()
	show_floor(MapData.floor_of(player_pos.y))


## Picks the depth drawn strongest (0 = the deepest).
func show_floor(f: int) -> void:
	if data == null:
		return
	floor = clampi(f, 0, MapData.floor_count() - 1)
	view.set_focus(floor)
	var top := CaveMaker.Y_MIN + (floor + 1) * MapData.FLOOR_HEIGHT
	var mine := floor == MapData.floor_of(_player_pos.y)
	_depth_label.text = "Your depth" if mine else ("Higher up" if floor > MapData.floor_of(_player_pos.y) else "Deeper down")
	_depth.text = "%d to %d m" % [top - MapData.FLOOR_HEIGHT, top]


## Places shown on the depth you look at (robots and tests).
func _places_seen() -> Array[Dictionary]:
	return view.places_seen(floor)
