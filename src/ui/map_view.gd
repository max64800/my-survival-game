class_name MapView
extends Control
## The map's paper (F1127, owner Dec 2): one hand-drawn parchment page for the whole biome, all depths on it at once.
## The depth you look at (`focus`, at first the one you stand on) is drawn in strong ink, the others faint under it.
## Scroll = zoom (where the mouse points), drag = move, double-click = back to you.
## F1167 (owner, Dec 5: "no automatic marks, players mark it themselves like in Valheim"): the paper shows only the
## cave you drew in, you, and the group's own markers (MapPins). Right-click = place a marker and name it; right-click
## a marker = rename or delete it. Pointing at a marker shows its name.
## F1170: while dev-flying (F6) the whole biome is drawn in and every place shows (pointing at one says what it is:
## a dungeon's level and whether its boss is beaten, F1168).

const ZOOM_MAX := 12.0  ## px per metre, closest
const ZOOM_OPEN := 3.0  ## px per metre when the map opens
const ZOOM_STEP := 1.15
const MIN_FILL := 0.9  ## farthest out: the whole page fills 90 % of the view
const INK := Color(0.2, 0.12, 0.05)
const PAPER := Color(0.93, 0.86, 0.7)
const PLAYER_COLOR := Color(0.75, 0.1, 0.1)
const PLACE_ICON := 20.0  ## a place's symbol on the map (px)
const PIN := 7.0  ## a marker's round head (px)
const SHADER := preload("res://src/ui/map_parchment.gdshader")

var data: MapData
var biome := "mossy"
var focus := 0  ## the depth drawn strongest
var zoom := ZOOM_OPEN  ## px per metre
var center := Vector2.ZERO  ## the page spot (m) in the middle of the view
var player_pos := Vector3.ZERO
var player_yaw := 0.0  ## radians turned left from north (-z), like the compass: the camera's way
var full := false  ## dev-flying: the whole biome drawn in, every place shown (F1170)
var _paper := ColorRect.new()
var _ink := Control.new()
var _mat := ShaderMaterial.new()
var _dragging := false
var _pins_seen := []  ## the markers last drawn (redraw when the host sends new ones)
var _full_wait := 0.0
var _edit: PanelContainer  ## the little "name your marker" card
var _edit_name: LineEdit
var _edit_title: Label
var _edit_delete: Button
var _edit_id := -1  ## the marker being renamed (-1 = a new one)
var _edit_at := Vector3.ZERO  ## where a new marker goes (world)


func _init() -> void:  # (not _ready: the paper belongs to the view even before it is on screen)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_mat.shader = SHADER
	_paper.material = _mat
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_paper)
	_ink.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.draw.connect(_draw_ink)
	add_child(_ink)
	_build_edit()
	resized.connect(refresh)


## Opens on `p_biome`'s page, looking at the depth you stand on, centred on you. `yaw`: where you look (camera).
## `p_full`: dev-flying, the whole biome drawn in.
func show_map(p_data: MapData, p_biome: String, pos: Vector3, yaw: float, p_full := false) -> void:
	data = p_data
	biome = p_biome
	player_pos = pos
	player_yaw = yaw
	full = p_full
	close_edit()
	_upload_pages()
	zoom = ZOOM_OPEN
	center = Vector2(data.to_pixel(pos, biome))
	set_focus(MapData.floor_of(pos.y))


func _upload_pages() -> void:
	var pages: Array = data.shown_pages(biome, full)
	_mat.set_shader_parameter("floors", pages.size())
	_mat.set_shader_parameter("page_m", page_m())
	for i in mini(pages.size(), 4):
		# (the page is drawn in 2 m squares: at half size each square is one dot, and the paper's smooth
		# blending between dots turns the staircase edges into soft hand-drawn curves)
		var img: Image = (pages[i] as Image).duplicate()
		img.resize(img.get_width() / MapData.STEP, img.get_height() / MapData.STEP, Image.INTERPOLATE_BILINEAR)
		_mat.set_shader_parameter("floor%d" % i, ImageTexture.create_from_image(img))


func _process(delta: float) -> void:
	if data == null or not is_visible_in_tree():
		return
	var pins: Array = _pins()
	if pins != _pins_seen:  # (a marker someone placed, renamed or deleted: the host sent it)
		_pins_seen = pins.duplicate(true)
		_ink.queue_redraw()
	if full and not data.full_done(biome):  # (flying: the whole map is still being drawn in, show it coming)
		_full_wait -= delta
		if _full_wait <= 0.0:
			_full_wait = 0.4
			_upload_pages()


func set_focus(f: int) -> void:
	focus = clampi(f, 0, MapData.floor_count() - 1)
	_mat.set_shader_parameter("focus", focus)
	refresh()


func page_m() -> float:
	return float(MapData.page_size(biome))


## Farthest out you can zoom: the whole page fits.
func min_zoom() -> float:
	var view := minf(size.x, size.y)
	return minf(ZOOM_OPEN, view / page_m() * MIN_FILL) if view > 0.0 else 0.5


## Keeps the zoom between whole-page and close-up, and the middle of the view on the page.
func clamp_view() -> void:
	zoom = clampf(zoom, min_zoom(), ZOOM_MAX)
	center = center.clamp(Vector2.ZERO, Vector2.ONE * page_m())


## Page metres -> view pixels, and back.
func to_view(page: Vector2) -> Vector2:
	return (page - center) * zoom + size * 0.5


func to_page(view: Vector2) -> Vector2:
	return (view - size * 0.5) / zoom + center


## A world spot -> view pixels (the middle of its 1 m square).
func world_to_view(p: Vector3) -> Vector2:
	return to_view(Vector2(data.to_pixel(p, biome)) + Vector2.ONE * 0.5)


## A view pixel on depth `f` -> a world spot (at your own height on your depth, else the middle of that depth).
func view_to_world(view: Vector2, f: int) -> Vector3:
	var page := to_page(view)
	var y := player_pos.y if f == MapData.floor_of(player_pos.y) else CaveMaker.Y_MIN + (f + 0.5) * MapData.FLOOR_HEIGHT
	return Vector3(page.x - page_m() * 0.5 + MapData.center_x(biome), y, page.y - page_m() * 0.5)


## Zoom by `factor`, keeping the page spot under `at` (view px) where it is.
func zoom_at(factor: float, at: Vector2) -> void:
	var before := to_page(at)
	zoom *= factor
	clamp_view()
	center += before - to_page(at)
	clamp_view()
	refresh()


func pan_by(view_px: Vector2) -> void:
	center -= view_px / zoom
	clamp_view()
	refresh()


func refresh() -> void:
	if data == null:
		return
	clamp_view()
	_paper.position = to_view(Vector2.ZERO)
	_paper.size = Vector2.ONE * page_m() * zoom
	_ink.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if data == null:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		zoom_at(ZOOM_STEP if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / ZOOM_STEP, event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var pin := pin_at(event.position)
		if pin.is_empty():
			open_edit(-1, view_to_world(event.position, focus), "", event.position)
		else:
			open_edit(int(pin.id), pin.pos, String(pin.name), event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		close_edit()
		if event.double_click:
			center = Vector2(data.to_pixel(player_pos, biome))
			set_focus(MapData.floor_of(player_pos.y))
		_dragging = event.pressed
		accept_event()
	elif event is InputEventMouseMotion:
		if _dragging:
			pan_by(event.relative)
		else:
			_ink.queue_redraw()  # (the name of the marker or place under the mouse)


## Is `p` on depth `f` of this page, and already drawn in there?
func seen(p: Vector3, f: int) -> bool:
	if data == null or MapData.floor_of(p.y) != f or CaveMaker.biome_at(p) != biome:
		return false
	var img: Image = data.shown_pages(biome, full)[f]
	var px := data.to_pixel(p, biome)
	return px.x >= 0 and px.y >= 0 and px.x < img.get_width() and px.y < img.get_height() and img.get_pixelv(px).a > 0.0


func _maker() -> CaveMaker:
	var auth := GameAuthority.instance
	if auth == null or auth.world == null:
		return null
	return auth.world.maker


## The group's markers (from the world state the host sends).
func _pins() -> Array:
	var auth := GameAuthority.instance
	return MapPins.list(auth.world_state) if auth else []


## The markers on this biome's page: [{pin, at (view px), f (depth)}].
func pins_shown() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if data == null:
		return out
	for p: Dictionary in _pins():
		if CaveMaker.biome_at(p.pos) == biome:
			out.append({pin = p, at = world_to_view(p.pos), f = MapData.floor_of((p.pos as Vector3).y)})
	return out


## The marker whose head is under view pixel `at` ({} = none). Markers on the depth you look at win.
func pin_at(at: Vector2) -> Dictionary:
	var best := {}
	var best_d := PIN * 2.2
	for s in pins_shown():
		var d: float = (s.at + Vector2.UP * PIN * 1.9).distance_to(at) - (1.0 if s.f == focus else 0.0)
		if d < best_d:
			best_d = d
			best = s.pin
	return best


## Places drawn on depth `f`: none (F1167), except every place while dev-flying (F1170: "F6 puts all pins on the map").
func places_seen(f: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var lm := Landmarks.instance
	if lm == null or not full:
		return out
	for s in lm.spots:
		if MapData.floor_of((s.pos as Vector3).y) == f and CaveMaker.biome_at(s.pos) == biome:
			out.append(s)
	return out


## What pointing at a place says (F1168): its name, a dungeon's level (1-12, the order the zone's dungeons get
## harder) and whether its boss is beaten.
static func place_lines(s: Dictionary) -> PackedStringArray:
	var out := PackedStringArray([String(s.get("name", ""))])
	var did := dungeon_id(s)
	if did != "":
		var level := 0
		for i in DungeonList.LIST.size():
			if DungeonList.LIST[i].id == did:
				level = i + 1
		if level > 0:
			out.append("Dungeon level %d of %d" % [level, DungeonList.LIST.size()])
		out.append("Boss beaten ✓" if boss_beaten(did) else "Boss not beaten yet")
	elif s.get("kind", "") == "ruin":
		var lm := Landmarks.instance  # (owner, Dec 5: ruins have no boss, so they only say "found")
		out.append("Ruin: found ✓" if lm and s.has("id") and lm.is_found(int(s.id)) else "Ruin: not found yet")
	return out


## The dungeon-list id of a dungeon place ("" for other places).
static func dungeon_id(s: Dictionary) -> String:
	var auth := GameAuthority.instance
	var i := int(s.get("dungeon", -1))
	if s.get("kind", "") != "dungeon" or auth == null or auth.world == null or auth.world.maker == null:
		return ""
	var list: Array = auth.world.maker.dungeons
	return String(list[i].get("id", "")) if i >= 0 and i < list.size() else ""


static func boss_beaten(did: String) -> bool:
	var auth := GameAuthority.instance
	if auth == null:
		return false
	var q: Dictionary = auth.world_state.get("quest", {})
	return did in q.get("beaten", [])


## The player's triangle (3 points, view px): its tip points the way you look (F1170: it pointed backwards).
static func player_triangle(c: Vector2, yaw: float) -> PackedVector2Array:
	var fwd := Vector2(-sin(yaw), -cos(yaw))  # (north = -z = up on the page; yaw turns left from north)
	var side := Vector2(-fwd.y, fwd.x)
	return PackedVector2Array([c + fwd * 14, c - fwd * 8 + side * 9, c - fwd * 8 - side * 9])


func _draw_ink() -> void:
	if data == null:
		return
	var hover := {}
	for f in MapData.floor_count():
		if f != focus:
			_draw_depth(f, 0.4)
	hover = _draw_depth(focus, 1.0)
	var a := 1.0 if MapData.floor_of(player_pos.y) == focus else 0.45
	var tri := player_triangle(world_to_view(player_pos), player_yaw)
	_ink.draw_colored_polygon(tri, Color(PLAYER_COLOR, a))
	tri.append(tri[0])
	_ink.draw_polyline(tri, Color(INK, a), 1.5, true)
	_draw_hover(hover)


## Places (flying only) and markers on depth `f` at strength `a`; returns what is under the mouse (focus depth
## only): {at, lines}.
func _draw_depth(f: int, a: float) -> Dictionary:
	var mouse := get_local_mouse_position()
	var hover := {}
	var best := PLACE_ICON * 0.7
	for s in places_seen(f):
		var tex := Landmarks.icon(s.kind)
		if tex == null:
			continue
		var at := world_to_view(s.pos)
		var r := Rect2(at - Vector2.ONE * PLACE_ICON * 0.5, Vector2.ONE * PLACE_ICON)
		var col: Color = Landmarks.COLORS.get(s.kind, Landmarks.COLORS.ruin)
		_ink.draw_texture_rect(tex, r.grow(1.5), false, Color(0.15, 0.09, 0.04, 0.85 * a))  # (a dark rim)
		_ink.draw_texture_rect(tex, r, false, Color(col, a))
		if f == focus and at.distance_to(mouse) < best:
			best = at.distance_to(mouse)
			hover = {at = at, lines = place_lines(s)}
	for s in pins_shown():
		if s.f != f:
			continue
		MapPins.draw_pin(_ink, s.at, PIN, a)
		var head: Vector2 = s.at + Vector2.UP * PIN * 1.9
		if f == focus and head.distance_to(mouse) < best:
			best = head.distance_to(mouse)
			hover = {at = head, lines = PackedStringArray([String(s.pin.name), "Right-click: rename or delete"])}
	return hover


func _draw_hover(hover: Dictionary) -> void:
	if hover.is_empty() or (hover.lines as PackedStringArray).is_empty() or _edit.visible:
		return
	var font := UiKit.heading_font() if UiKit.heading_font() else ThemeDB.fallback_font
	var lines: PackedStringArray = hover.lines
	var sizes := []
	var w := 0.0
	for i in lines.size():
		sizes.append(18 if i == 0 else 15)
		w = maxf(w, font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, sizes[i]).x)
	var h := 6.0 + 22.0 * lines.size()
	var pos: Vector2 = hover.at + Vector2(-w * 0.5 - 8.0, -PLACE_ICON * 0.5 - 10.0 - h)
	pos.x = clampf(pos.x, 4.0, size.x - w - 20.0)
	pos.y = maxf(pos.y, 4.0)
	_ink.draw_rect(Rect2(pos, Vector2(w + 16, h)), Color(0.1, 0.07, 0.04, 0.88))
	for i in lines.size():
		_ink.draw_string(font, pos + Vector2(8, 22 + 22 * i), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, sizes[i],
				UiKit.AMBER if i == 0 else UiKit.TEXT)


# --- the "name your marker" card ---

func _build_edit() -> void:
	_edit = PanelContainer.new()
	_edit.add_theme_stylebox_override("panel", UiKit.style("card", 10))
	_edit.visible = false
	add_child(_edit)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_edit.add_child(box)
	_edit_title = UiKit.label(box, "New marker", 17, UiKit.AMBER)
	_edit_name = LineEdit.new()
	_edit_name.max_length = MapPins.MAX_NAME
	_edit_name.placeholder_text = "Name it (iron, camp, danger...)"
	_edit_name.custom_minimum_size = Vector2(230, 0)
	_edit_name.add_theme_font_size_override("font_size", 16)
	_edit_name.text_submitted.connect(func(_t): _save_edit())
	_edit_name.gui_input.connect(_edit_keys)
	box.add_child(_edit_name)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var ok := UiKit.dark_button(Button.new(), 15)
	ok.text = "Save"
	ok.pressed.connect(_save_edit)
	row.add_child(ok)
	_edit_delete = UiKit.dark_button(Button.new(), 15)
	_edit_delete.text = "Delete"
	_edit_delete.pressed.connect(_delete_edit)
	row.add_child(_edit_delete)
	var no := UiKit.dark_button(Button.new(), 15)
	no.text = "Cancel"
	no.pressed.connect(close_edit)
	row.add_child(no)


## Opens the card: `id` < 0 = a new marker at `at`, else marker `id` (rename or delete). `near` = view px.
func open_edit(id: int, at: Vector3, text: String, near: Vector2) -> void:
	_edit_id = id
	_edit_at = at
	_edit_title.text = "New marker" if id < 0 else "Marker"
	_edit_delete.visible = id >= 0
	_edit_name.text = text
	_edit.visible = true
	_edit.reset_size()
	_edit.position = (near + Vector2(14, 14)).clamp(Vector2.ZERO, (size - _edit.size).max(Vector2.ZERO))
	_edit_name.grab_focus()
	_edit_name.select_all()


func close_edit() -> void:
	if _edit and _edit.visible:
		_edit.visible = false
		_edit_name.release_focus()


func edit_open() -> bool:
	return _edit.visible


func _save_edit() -> void:
	var auth := GameAuthority.instance
	if auth:
		auth.ask_pin(_edit_id, _edit_at, _edit_name.text)
	close_edit()


func _delete_edit() -> void:
	var auth := GameAuthority.instance
	if auth and _edit_id >= 0:
		auth.ask_pin(_edit_id, Vector3.ZERO, "", true)
	close_edit()


func _edit_keys(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close_edit()
		_edit_name.accept_event()
