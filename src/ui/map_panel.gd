class_name MapPanel
extends PanelContainer
## The map screen (M). Shows one floor page at a time; arrows flip floors.
## F970 part 4 (owner, Nov 29: "Old path you walked" + "Places once seen"): the old path shows as a dirt line on the
## parts you have explored, and the places (ruins, dungeons, shrines, the Great Hall) show once their spot is on your
## map: hollow while not found yet, filled once found. Point at one with the mouse to read its name.

var data: MapData
var floor := 0
var _tex := TextureRect.new()
var _overlay := Control.new()
var _player_pos := Vector3.ZERO
var _player_yaw := 0.0
var _stations: Array = []
var _biome := "mossy"
const BIOME_NAMES := {"mossy": "Mossy Hollows", "fungal": "Fungal Jungle"}
const PATH_COLOR := Color(0.5, 0.33, 0.18)  ## the old path's dirt line
const PLACE_ICON := 20.0  ## a place's symbol on the map (px)


var _floor_label: Label
var _depth: Label


## "Dwarf workshop" look (owner F187): the map in a frame, and beside it the floor switcher and a legend.
func _ready() -> void:
	UiKit.panel(self)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	UiKit.title(box, "Map")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.style("card", 8))
	row.add_child(frame)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(540, 540)  # fits a 900 px tall window with the frame and title
	holder.clip_contents = true  # marks stop at the map's edge
	frame.add_child(holder)
	_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tex.stretch_mode = TextureRect.STRETCH_SCALE
	_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(_tex)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.draw.connect(_draw_marks)
	_overlay.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			_overlay.queue_redraw())  # (the name of the place under the mouse)
	holder.add_child(_overlay)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(210, 0)
	side.add_theme_constant_override("separation", 8)
	row.add_child(side)
	var floors := PanelContainer.new()
	floors.add_theme_stylebox_override("panel", UiKit.style("card", 10))
	side.add_child(floors)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 6)
	floors.add_child(fv)
	var up := UiKit.dark_button(Button.new(), 16)
	up.text = "▲  Floor above"
	up.pressed.connect(func(): show_floor(floor + 1))
	fv.add_child(up)
	_floor_label = UiKit.label(fv, "", 18, UiKit.AMBER)
	_floor_label.add_theme_font_override("font", UiKit.heading_font())
	_floor_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_depth = UiKit.label(fv, "", 13, UiKit.DIM)
	_depth.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_depth.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_depth.custom_minimum_size = Vector2(190, 0)  # a wrapping label needs a width, or it grows very tall
	var down := UiKit.dark_button(Button.new(), 16)
	down.text = "▼  Floor below"
	down.pressed.connect(func(): show_floor(floor - 1))
	fv.add_child(down)
	var legend := PanelContainer.new()
	legend.add_theme_stylebox_override("panel", UiKit.style("card", 10))
	side.add_child(legend)
	var lv := VBoxContainer.new()
	legend.add_child(lv)
	var lt := UiKit.label(lv, "Legend", 17, UiKit.AMBER)
	lt.add_theme_font_override("font", UiKit.heading_font())
	lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.divider(lv)
	for entry in [["▲", Color(0.75, 0.1, 0.1), "You are here"], ["●", Color(0.9, 0.4, 0.15), "Your stations"],
			["▲▼", Color(0.85, 0.7, 0.5), "Way up / down"],
			["━", PATH_COLOR, "The old path"], ["◆", Color(0.95, 0.8, 0.45), "Places (point at one)"],
			["▒", Color(0.62, 0.53, 0.38), "Not explored yet"]]:
		var r := HBoxContainer.new()
		lv.add_child(r)
		var sym := UiKit.label(r, entry[0], 20, entry[1])
		sym.custom_minimum_size = Vector2(34, 0)
		sym.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiKit.label(r, entry[2], 14, UiKit.TEXT)
	var foot := UiKit.label(box, "M close", 13, UiKit.DIM)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func open(p_data: MapData, player_pos: Vector3, yaw: float, stations: Array) -> void:
	data = p_data
	_player_pos = player_pos
	_player_yaw = yaw
	_stations = stations
	_biome = CaveMaker.biome_at(player_pos)
	show_floor(MapData.floor_of(player_pos.y))


func show_floor(f: int) -> void:
	if data == null:
		return
	floor = clampi(f, 0, MapData.floor_count() - 1)
	var parchment := Image.create(MapData.page_size(_biome), MapData.page_size(_biome), false, Image.FORMAT_RGBA8)
	parchment.fill(Color(0.62, 0.53, 0.38))
	var page: Image = data.pages[_biome][floor]
	parchment.blend_rect(page, Rect2i(0, 0, MapData.page_size(_biome), MapData.page_size(_biome)), Vector2i.ZERO)
	_draw_old_path(parchment, page)
	_tex.texture = ImageTexture.create_from_image(parchment)
	var top := CaveMaker.Y_MIN + (floor + 1) * MapData.FLOOR_HEIGHT
	var here := " (you are here)" if floor == MapData.floor_of(_player_pos.y) else ""
	_floor_label.text = "Floor %d of %d" % [floor + 1, MapData.floor_count()]
	_depth.text = "%s\n%d to %d m%s" % [BIOME_NAMES.get(_biome, _biome), top - MapData.FLOOR_HEIGHT, top, here]
	_overlay.queue_redraw()


## The old path, only where this floor's page is already drawn in (you have been near it).
func _draw_old_path(parchment: Image, page: Image) -> void:
	var auth := GameAuthority.instance
	if auth == null or auth.world == null or auth.world.maker == null:
		return
	var n := page.get_width()
	for t in auth.world.maker.trail:
		if MapData.floor_of(t.y) != floor or CaveMaker.biome_at(t) != _biome:
			continue
		var px := data.to_pixel(t, _biome)
		if px.x < 1 or px.y < 1 or px.x >= n - 1 or px.y >= n - 1 or page.get_pixelv(px).a == 0.0:
			continue
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				parchment.set_pixel(px.x + ox, px.y + oy, PATH_COLOR)


## A place shows on the map once its spot is drawn in on this floor's page (you have seen it).
func _places_seen() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var lm := Landmarks.instance
	if lm == null or data == null:
		return out
	var page: Image = data.pages[_biome][floor]
	var n := page.get_width()
	for s in lm.spots:
		var p: Vector3 = s.pos
		if MapData.floor_of(p.y) != floor or CaveMaker.biome_at(p) != _biome:
			continue
		var px := data.to_pixel(p, _biome)
		if px.x < 0 or px.y < 0 or px.x >= n or px.y >= n or page.get_pixelv(px).a == 0.0:
			continue
		out.append(s)
	return out


func _draw_marks() -> void:
	if data == null:
		return
	var scale := _overlay.size / float(MapData.page_size(_biome))
	_draw_places(scale)
	var font := ThemeDB.fallback_font
	for m in data.markers:
		if m.floor != floor or m.get("biome", "mossy") != _biome:
			continue
		var at := Vector2(data.to_pixel(m.pos, _biome)) * scale
		_overlay.draw_string(font, at - Vector2(7, -7), "▲" if m.up else "▼", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.25, 0.15, 0.08))
	for st in _stations:
		if MapData.floor_of(st.global_position.y) == floor and CaveMaker.biome_at(st.global_position) == _biome:
			_overlay.draw_circle(Vector2(data.to_pixel(st.global_position, _biome)) * scale, 5, Color(0.9, 0.4, 0.15))
	if MapData.floor_of(_player_pos.y) == floor and CaveMaker.biome_at(_player_pos) == _biome:
		var c := Vector2(data.to_pixel(_player_pos, _biome)) * scale
		var fwd := Vector2(-sin(_player_yaw), -cos(_player_yaw))
		var side := Vector2(-fwd.y, fwd.x)
		_overlay.draw_colored_polygon(PackedVector2Array([c + fwd * 12, c - fwd * 7 + side * 7, c - fwd * 7 - side * 7]), Color(0.75, 0.1, 0.1))


func _draw_places(scale: Vector2) -> void:
	var lm := Landmarks.instance
	var mouse := _overlay.get_local_mouse_position()
	var hover := {}
	var best := PLACE_ICON * 0.7
	for s in _places_seen():
		var found := lm.is_found(int(s.id))
		var tex := Landmarks.icon(s.kind, not found)
		if tex == null:
			continue
		var at := Vector2(data.to_pixel(s.pos, _biome)) * scale
		var r := Rect2(at - Vector2.ONE * PLACE_ICON * 0.5, Vector2.ONE * PLACE_ICON)
		var col: Color = Landmarks.COLORS.get(s.kind, Landmarks.COLORS.ruin)
		_overlay.draw_texture_rect(tex, r.grow(1.5), false, Color(0.15, 0.09, 0.04, 0.85))  # (a dark rim on the parchment)
		_overlay.draw_texture_rect(tex, r, false, col if found else Color(col, 0.85))
		if at.distance_to(mouse) < best:
			best = at.distance_to(mouse)
			hover = {at = at, text = String(s.get("name", "")) if found else "Not found yet"}
	if hover.is_empty() or hover.text == "":
		return
	var font := UiKit.heading_font() if UiKit.heading_font() else ThemeDB.fallback_font
	var w := font.get_string_size(hover.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var pos: Vector2 = hover.at + Vector2(-w * 0.5, -PLACE_ICON * 0.5 - 8.0)
	pos.x = clampf(pos.x, 4.0, _overlay.size.x - w - 4.0)
	_overlay.draw_rect(Rect2(pos + Vector2(-6, -17), Vector2(w + 12, 23)), Color(0.1, 0.07, 0.04, 0.85))
	_overlay.draw_string(font, pos, hover.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiKit.AMBER)
