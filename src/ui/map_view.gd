class_name MapView
extends Control
## The map's paper (F1127, owner Dec 2): one hand-drawn parchment page for the whole biome, all depths on it at once.
## The depth you look at (`focus`, at first the one you stand on) is drawn in strong ink, the others faint under it.
## Scroll = zoom (where the mouse points), drag = move, double-click = back to you.
## Ladder shafts show as drawn ▼ (a way down) at their top and ▲ (a way up) at their foot, once that spot is on
## your map. The old path, your stations and the places you have seen (F970) are drawn on top.

const ZOOM_MAX := 12.0  ## px per metre, closest
const ZOOM_OPEN := 3.0  ## px per metre when the map opens
const ZOOM_STEP := 1.15
const MIN_FILL := 0.9  ## farthest out: the whole page fills 90 % of the view
const INK := Color(0.2, 0.12, 0.05)
const PAPER := Color(0.93, 0.86, 0.7)
const PATH_COLOR := Color(0.5, 0.33, 0.18)  ## the old path's dirt line
const PLACE_ICON := 20.0  ## a place's symbol on the map (px)
const SHADER := preload("res://src/ui/map_parchment.gdshader")

var data: MapData
var biome := "mossy"
var focus := 0  ## the depth drawn strongest
var zoom := ZOOM_OPEN  ## px per metre
var center := Vector2.ZERO  ## the page spot (m) in the middle of the view
var player_pos := Vector3.ZERO
var player_yaw := 0.0
var stations: Array = []
var _paper := ColorRect.new()
var _ink := Control.new()
var _mat := ShaderMaterial.new()
var _dragging := false
var _path: Array[PackedVector2Array] = []  ## the old path on the focus depth, page metres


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
	resized.connect(refresh)


## Opens on `p_biome`'s page, looking at the depth you stand on, centred on you.
func show_map(p_data: MapData, p_biome: String, pos: Vector3, yaw: float, p_stations: Array) -> void:
	data = p_data
	biome = p_biome
	player_pos = pos
	player_yaw = yaw
	stations = p_stations
	var pages: Array = data.pages[biome]
	_mat.set_shader_parameter("floors", pages.size())
	_mat.set_shader_parameter("page_m", page_m())
	for i in mini(pages.size(), 4):
		# (the page is drawn in 2 m squares: at half size each square is one dot, and the paper's smooth
		# blending between dots turns the staircase edges into soft hand-drawn curves)
		var img: Image = (pages[i] as Image).duplicate()
		img.resize(img.get_width() / MapData.STEP, img.get_height() / MapData.STEP, Image.INTERPOLATE_BILINEAR)
		_mat.set_shader_parameter("floor%d" % i, ImageTexture.create_from_image(img))
	zoom = ZOOM_OPEN
	center = Vector2(data.to_pixel(pos, biome))
	set_focus(MapData.floor_of(pos.y))


func set_focus(f: int) -> void:
	focus = clampi(f, 0, MapData.floor_count() - 1)
	_mat.set_shader_parameter("focus", focus)
	_path = _old_path()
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
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.double_click:
			center = Vector2(data.to_pixel(player_pos, biome))
			set_focus(MapData.floor_of(player_pos.y))
		_dragging = event.pressed
		accept_event()
	elif event is InputEventMouseMotion:
		if _dragging:
			pan_by(event.relative)
		else:
			_ink.queue_redraw()  # (the name of the place under the mouse)


## Is `p` on depth `f` of this page, and already drawn in there?
func seen(p: Vector3, f: int) -> bool:
	if data == null or MapData.floor_of(p.y) != f or CaveMaker.biome_at(p) != biome:
		return false
	var img: Image = data.pages[biome][f]
	var px := data.to_pixel(p, biome)
	return px.x >= 0 and px.y >= 0 and px.x < img.get_width() and px.y < img.get_height() and img.get_pixelv(px).a > 0.0


func _maker() -> CaveMaker:
	var auth := GameAuthority.instance
	if auth == null or auth.world == null:
		return null
	return auth.world.maker


## The old path on the focus depth, only where it is drawn in, as lines (cut where it leaves what you saw).
func _old_path() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var maker := _maker()
	if maker == null or data == null:
		return out
	var line := PackedVector2Array()
	for t in maker.trail:
		var ok := seen(t, focus)
		var at := Vector2(data.to_pixel(t, biome)) + Vector2.ONE * 0.5
		if ok and not line.is_empty() and line[line.size() - 1].distance_to(at) > 4.0:
			out.append(line)  # (a jump to the next stretch of path: start a new line)
			line = PackedVector2Array([at])
			continue
		if ok:
			line.append(at)
		elif line.size() > 0:
			out.append(line)
			line = PackedVector2Array()
	if line.size() > 0:
		out.append(line)
	return out


## Places (ruins, dungeons, shrines, the Great Hall) on depth `f` whose spot is drawn in.
func places_seen(f: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var lm := Landmarks.instance
	if lm == null:
		return out
	var marked := _marked_doors()
	for s in lm.spots:
		if seen(s.pos, f) or (_marked(s, marked) and MapData.floor_of(s.pos.y) == f and CaveMaker.biome_at(s.pos) == biome):
			out.append(s)
	return out


## F1130: the doors of the dungeons the king's pages marked (drawn even before anyone walked there).
func _marked_doors() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var maker := _maker()
	var auth := GameAuthority.instance
	if maker == null or auth == null:
		return out
	var ids := Quest.marks(auth.world_state)
	for d: Dictionary in maker.dungeons:
		if DungeonBuild.list_id(d) in ids:
			out.append(DungeonMap.to_world(d, Vector3(d.map.mouth.x, 0.0, d.map.mouth.y + float(d.entry_out) + 1.0)))
	return out


static func _marked(s: Dictionary, doors: Array[Vector3]) -> bool:
	if s.kind != "dungeon":
		return false
	for door in doors:
		if door.distance_to(s.place) < 1.0:
			return true
	return false


## Ladder shafts on depth `f`: [{at: page metres, down: bool, up: bool}]: ▼ (a way down) at a shaft's top, ▲ (a way
## up) at its foot, both in one mark when the whole shaft is inside this depth.
func ladders_seen(f: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var maker := _maker()
	if maker == null:
		return out
	for sh: Dictionary in maker.shafts:
		var down := seen(sh.top, f)
		var up := seen(sh.bottom, f)
		if down or up:
			out.append({at = Vector2(data.to_pixel(sh.top if down else sh.bottom, biome)), down = down, up = up})
	return out


func _draw_ink() -> void:
	if data == null:
		return
	var w := clampf(zoom * 0.7, 1.5, 4.0)
	for line in _path:
		var pts := PackedVector2Array()
		for p in line:
			pts.append(to_view(p))
		if pts.size() >= 2:
			_ink.draw_polyline(pts, PATH_COLOR, w, true)
	for f in MapData.floor_count():
		if f != focus:
			_draw_depth(f, 0.4)
	var hover := _draw_depth(focus, 1.0)
	var c := to_view(Vector2(data.to_pixel(player_pos, biome)) + Vector2.ONE * 0.5)
	var fwd := Vector2(-sin(player_yaw), -cos(player_yaw))
	var side := Vector2(-fwd.y, fwd.x)
	var a := 1.0 if MapData.floor_of(player_pos.y) == focus else 0.45
	var tri := PackedVector2Array([c + fwd * 13, c - fwd * 7 + side * 8, c - fwd * 7 - side * 8])
	_ink.draw_colored_polygon(tri, Color(0.75, 0.1, 0.1, a))
	tri.append(tri[0])
	_ink.draw_polyline(tri, Color(INK, a), 1.5, true)
	_draw_hover(hover)


## Marks on depth `f` at strength `a`; returns the place under the mouse (focus depth only).
func _draw_depth(f: int, a: float) -> Dictionary:
	var ar := clampf(zoom * 2.4, 10.0, 18.0)  # (arrow size: bigger when zoomed in)
	for l in ladders_seen(f):
		_arrow(to_view(l.at + Vector2.ONE * 0.5), l.up, l.down, a, ar)
	for m in data.markers:
		if m.floor == f and m.get("biome", "mossy") == biome:
			_arrow(to_view(Vector2(data.to_pixel(m.pos, biome)) + Vector2.ONE * 0.5), m.up, not m.up, a * 0.8, ar * 0.7)
	for st in stations:
		if is_instance_valid(st) and seen(st.global_position, f):
			var at := to_view(Vector2(data.to_pixel(st.global_position, biome)) + Vector2.ONE * 0.5)
			_ink.draw_circle(at, 5.5, Color(INK, a))
			_ink.draw_circle(at, 4.0, Color(0.9, 0.4, 0.15, a))
	var lm := Landmarks.instance
	var mouse := get_local_mouse_position()
	var hover := {}
	var best := PLACE_ICON * 0.7
	var marked := _marked_doors()
	for s in places_seen(f):
		var found := lm.is_found(int(s.id)) or _marked(s, marked)  # (a marked place shows its name: the king wrote it)
		var tex := Landmarks.icon(s.kind, not found)
		if tex == null:
			continue
		var at := to_view(Vector2(data.to_pixel(s.pos, biome)) + Vector2.ONE * 0.5)
		var r := Rect2(at - Vector2.ONE * PLACE_ICON * 0.5, Vector2.ONE * PLACE_ICON)
		var col: Color = Landmarks.COLORS.get(s.kind, Landmarks.COLORS.ruin)
		_ink.draw_texture_rect(tex, r.grow(1.5), false, Color(0.15, 0.09, 0.04, 0.85 * a))  # (a dark rim)
		_ink.draw_texture_rect(tex, r, false, Color(col, (1.0 if found else 0.85) * a))
		if f == focus and at.distance_to(mouse) < best:
			best = at.distance_to(mouse)
			hover = {at = at, text = String(s.get("name", "")) if found else "Not found yet"}
	return hover


## A drawn arrow in a little paper circle: ▲ a way up, ▼ a way down, both heads when it goes both ways.
## `r` = the circle's size in px.
func _arrow(at: Vector2, up: bool, down: bool, a: float, r: float) -> void:
	var ink := Color(INK, a)
	var w := clampf(r * 0.16, 1.8, 3.0)
	_ink.draw_circle(at, r, Color(PAPER, 0.9 * a))
	_ink.draw_arc(at, r, 0.0, TAU, 24, ink, w * 0.75, true)
	_ink.draw_line(at + Vector2.UP * r * 0.65, at + Vector2.DOWN * r * 0.65, ink, w, true)
	for d: Vector2 in ([Vector2.UP] if up else []) + ([Vector2.DOWN] if down else []):
		var tip := at + d * r * 0.65
		_ink.draw_line(tip, tip - d * r * 0.42 + Vector2(r * 0.38, 0), ink, w, true)
		_ink.draw_line(tip, tip - d * r * 0.42 - Vector2(r * 0.38, 0), ink, w, true)


func _draw_hover(hover: Dictionary) -> void:
	if hover.is_empty() or hover.text == "":
		return
	var font := UiKit.heading_font() if UiKit.heading_font() else ThemeDB.fallback_font
	var w := font.get_string_size(hover.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var pos: Vector2 = hover.at + Vector2(-w * 0.5, -PLACE_ICON * 0.5 - 8.0)
	pos.x = clampf(pos.x, 4.0, size.x - w - 4.0)
	_ink.draw_rect(Rect2(pos + Vector2(-6, -17), Vector2(w + 12, 23)), Color(0.1, 0.07, 0.04, 0.85))
	_ink.draw_string(font, pos, hover.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiKit.AMBER)
