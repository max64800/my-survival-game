class_name MapPanel
extends PanelContainer
## The map screen (M). F1127 (owner, Dec 2): one hand-drawn parchment map of the biome (MapView): scroll to zoom,
## drag to move, all depths on one page with the one you look at drawn strongest. No "Floor 2 of 4" pages: beside
## the map, "Look higher / deeper" picks the depth to draw strongest, shown in metres.
## F970 part 4 (owner, Nov 29): the old path and the places once seen show on the parts you have explored.

var data: MapData
var floor := 0  ## the depth drawn strongest
var view := MapView.new()
var _player_pos := Vector3.ZERO
var _biome := "mossy"
const BIOME_NAMES := {"mossy": "Mossy Hollows", "fungal": "Fungal Jungle"}

var _depth_label: Label
var _depth: Label


## "Dwarf workshop" look (owner F187): the map in a frame, and beside it the depth picker and a legend.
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
	view.custom_minimum_size = Vector2(640, 540)  # fits a 900 px tall window with the frame and title
	frame.add_child(view)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(210, 0)
	side.add_theme_constant_override("separation", 8)
	row.add_child(side)
	var depths := PanelContainer.new()
	depths.add_theme_stylebox_override("panel", UiKit.style("card", 10))
	side.add_child(depths)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 6)
	depths.add_child(fv)
	var up := UiKit.dark_button(Button.new(), 16)
	up.text = "▲  Look higher"
	up.pressed.connect(func(): show_floor(floor + 1))
	fv.add_child(up)
	_depth_label = UiKit.label(fv, "", 18, UiKit.AMBER)
	_depth_label.add_theme_font_override("font", UiKit.heading_font())
	_depth_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_depth = UiKit.label(fv, "", 13, UiKit.DIM)
	_depth.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_depth.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_depth.custom_minimum_size = Vector2(190, 0)  # a wrapping label needs a width, or it grows very tall
	var down := UiKit.dark_button(Button.new(), 16)
	down.text = "▼  Look deeper"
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
			["▼", Color(0.85, 0.7, 0.5), "Ladder down"], ["▲", Color(0.85, 0.7, 0.5), "Ladder up"],
			["━", MapView.PATH_COLOR, "The old path"], ["◆", Color(0.95, 0.8, 0.45), "Places (point at one)"],
			["░", Color(0.62, 0.53, 0.38), "Faint: other depths"]]:
		var r := HBoxContainer.new()
		lv.add_child(r)
		var sym := UiKit.label(r, entry[0], 20, entry[1])
		sym.custom_minimum_size = Vector2(34, 0)
		sym.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiKit.label(r, entry[2], 14, UiKit.TEXT)
	var foot := UiKit.label(box, "Scroll: zoom    Drag: move    Double-click: back to you    M: close", 13, UiKit.DIM)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func open(p_data: MapData, player_pos: Vector3, yaw: float, stations: Array) -> void:
	data = p_data
	_player_pos = player_pos
	_biome = CaveMaker.biome_at(player_pos)
	view.show_map(data, _biome, player_pos, yaw, stations)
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
	_depth.text = "%s\n%d to %d m" % [BIOME_NAMES.get(_biome, _biome), top - MapData.FLOOR_HEIGHT, top]


## Places shown on the depth you look at (robots and tests).
func _places_seen() -> Array[Dictionary]:
	return view.places_seen(floor)
