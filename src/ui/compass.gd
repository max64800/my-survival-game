class_name Compass
extends Control
## The compass strip at the top of the screen (F970 part 3, owner, Nov 29: "compass like skyrim, when u get close to a
## poi it lights up but not filled, once you discover it the name appears similar to valheim when u unlock the new
## zone. It should also show you your bed/spawn"). It turns with your view and shows:
##  - N, E, S and W (and small marks between),
##  - your bed (or the world start, if you have no bed), always,
##  - a place you haven't found yet, as a hollow symbol in its beacon colour, once you are near it,
##  - a found place as a filled symbol, from further away; looking straight at one shows its name under it.
## When anyone in the group finds a place near you, its name comes up big in the middle of the screen.
## Everything here is only drawn on this computer: it reads the found places that the host sends (Landmarks).

const WIDE := 820.0  ## (F1161, owner Dec 5: "bigger") the strip's width (px)
const TALL := 46.0
const TOP := 14.0  ## from the top of the screen
const VIEW := deg_to_rad(200.0)  ## how much of the way round the strip shows
const ICON := 32.0
const NEAR_NEW := 45.0  ## a place you haven't found shows up this close (flat m)
const NEAR_FOUND := 160.0  ## a found place shows up this close
const LEVEL := 6.0  ## more than this above or below you: a little arrow says up or down
const BED_COLOR := Color(0.95, 0.88, 0.72)
const TITLE_REACH := 40.0  ## a place found this close to you: its name comes up big
const LETTERS := {0: "N", 90: "W", 180: "S", 270: "E"}  # (degrees turned left from north)

var hud: Node  ## the HUD (its peer_id and _local_dwarf)
var _title: RichTextLabel
var _sub: Label
var _tween: Tween
var _font: Font
var _reveal := {}  ## the place name being read out: {text, color, t0} (empty when none)

# Rune decode (owner, Dec 2): each letter flickers through runes, then lands with a soft flash.
const PER_LETTER := 0.325  ## seconds between one letter starting and the next
const FLICKS := 7  ## runes shown before the real letter
const FLICK_TIME := 0.12
const LAND_FLASH := 0.45
const REVEAL_DELAY := 0.3  ## after the box fades in
const HOLD := 3.5  ## the whole name stays this long before fading
const RUNES := "ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ"
const RUNE_COLOR := Color(0.62, 0.82, 1.0)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = -WIDE * 0.5
	offset_right = WIDE * 0.5
	var top := TOP + (34.0 if ClaudeTest.active() else 0.0)  # (under the orange test banner in Claude's test runs)
	offset_top = top
	offset_bottom = top + TALL + 40.0
	_font = UiKit.heading_font()
	if _font == null:
		_font = ThemeDB.fallback_font
	# the big name when a place is found (like a new land's name coming up)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	box.offset_top = 150.0
	box.offset_bottom = 300.0
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.modulate.a = 0.0
	get_parent().add_child.call_deferred(box)
	_sub = _make_label(box, 20, UiKit.DIM)
	_title = RichTextLabel.new()
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.bbcode_enabled = true
	_title.fit_content = true
	_title.scroll_active = false
	_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	_title.add_theme_font_override("normal_font", _title_font())
	_title.add_theme_font_size_override("normal_font_size", 56)
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_title.add_theme_constant_override("outline_size", 8)
	box.add_child(_title)
	if Landmarks.instance:
		Landmarks.instance.discovered.connect(_on_discovered)


func _make_label(parent: Node, size_px: int, col: Color) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 8)
	parent.add_child(l)
	return l


func _process(_delta: float) -> void:
	if Landmarks.instance and not Landmarks.instance.discovered.is_connected(_on_discovered):
		Landmarks.instance.discovered.connect(_on_discovered)  # (the beacons are made after the HUD)
	if not _reveal.is_empty():
		_title.text = reveal_bbcode(_reveal.text, _reveal.color, Time.get_ticks_msec() / 1000.0 - float(_reveal.t0))
	queue_redraw()


func _me() -> Dwarf:
	return hud._local_dwarf() as Dwarf if hud else null


## Where the strip puts something at bearing b (radians turned left from north), or NAN when it is off the strip.
static func strip_x(b: float, yaw: float) -> float:
	var rel := wrapf(b - yaw, -PI, PI)
	if absf(rel) > VIEW * 0.5:
		return NAN
	return WIDE * 0.5 - rel / (VIEW * 0.5) * (WIDE * 0.5)


## Bearing from a to b: radians turned left from north (north = -z, the way a new dwarf faces).
static func bearing(a: Vector3, b: Vector3) -> float:
	return atan2(-(b.x - a.x), -(b.z - a.z))


func _draw() -> void:
	var me := _me()
	if me == null:
		return
	var yaw: float = me._yaw
	var mid := TALL * 0.5
	# the band: dark wood-brown, fading out at both ends, a thin gold line along it
	var steps := 24
	for k in steps:
		var x0 := WIDE * k / steps
		var x1 := WIDE * (k + 1) / steps
		var fade := 1.0 - absf((x0 + x1) * 0.5 / WIDE * 2.0 - 1.0)
		fade = clampf(fade * 2.2, 0.0, 1.0)
		draw_rect(Rect2(x0, 0.0, x1 - x0, TALL), Color(0.07, 0.05, 0.035, 0.62 * fade))
		draw_rect(Rect2(x0, TALL - 1.5, x1 - x0, 1.5), Color(UiKit.AMBER, 0.5 * fade))
	# marks every 15 degrees, letters on the four ways
	for deg in range(0, 360, 15):
		var x := strip_x(deg_to_rad(deg), yaw)
		if is_nan(x):
			continue
		var a := _edge_fade(x)
		if LETTERS.has(deg):
			var t: String = LETTERS[deg]
			var fs := 27 if t == "N" else 22
			var col := Color(0.95, 0.45, 0.3) if t == "N" else UiKit.TEXT
			var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
			draw_string_outline(_font, Vector2(x - w * 0.5, mid + fs * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.8 * a))
			draw_string(_font, Vector2(x - w * 0.5, mid + fs * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col, a))
		else:
			var h := 10.0 if deg % 45 == 0 else 6.0
			draw_line(Vector2(x, mid - h), Vector2(x, mid + h), Color(UiKit.DIM, 0.7 * a), 2.0)
	# the middle (where you look)
	draw_line(Vector2(WIDE * 0.5, 1.0), Vector2(WIDE * 0.5, 9.0), Color(UiKit.AMBER, 0.9), 3.0)
	var at := me.global_position
	# your bed, or the world start
	var bed := _bed()
	if bed != Vector3.INF:
		_marker(Landmarks.icon("bed"), bed, at, yaw, BED_COLOR, 1.0, "")
	_draw_pins(at, yaw)  # F1167: the group's own map markers
	# the places
	var lm := Landmarks.instance
	if lm == null:
		return
	var facing := ""
	var best := 0.06  # (radians: looking this straight at a found place shows its name)
	for s in lm.spots:
		var p: Vector3 = s.pos
		var flat := Vector2(p.x - at.x, p.z - at.z).length()
		var found := lm.is_found(int(s.id))
		if flat > (NEAR_FOUND if found else NEAR_NEW) or absf(p.y - at.y) > 40.0:
			continue
		var col: Color = Landmarks.COLORS.get(s.kind, Landmarks.COLORS.ruin)
		var near := 1.0 - clampf(flat / (NEAR_FOUND if found else NEAR_NEW), 0.0, 1.0)
		var alpha := 0.55 + 0.45 * near
		if not found:
			alpha *= 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.004)  # (a soft glow: something to find)
		_marker(Landmarks.icon(s.kind, not found), p, at, yaw, col, alpha, "")
		var rel := absf(wrapf(bearing(at, p) - yaw, -PI, PI))
		if found and rel < best:
			best = rel
			facing = String(s.get("name", ""))
	if facing != "":
		var fs := 18
		var w := _font.get_string_size(facing, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		var pos := Vector2(WIDE * 0.5 - w * 0.5, TALL + 21.0)
		draw_string_outline(_font, pos, facing, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
		draw_string(_font, pos, facing, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.TEXT)


func _edge_fade(x: float) -> float:
	return clampf((1.0 - absf(x / WIDE * 2.0 - 1.0)) * 4.0, 0.0, 1.0)


func _marker(tex: Texture2D, p: Vector3, at: Vector3, yaw: float, col: Color, alpha: float, _label: String) -> void:
	if tex == null:
		return
	var x := strip_x(bearing(at, p), yaw)
	if is_nan(x):
		return
	var a := alpha * _edge_fade(x)
	var r := Rect2(x - ICON * 0.5, TALL * 0.5 - ICON * 0.5, ICON, ICON)
	draw_texture_rect(tex, r.grow(1.5), false, Color(0, 0, 0, 0.6 * a))  # (a dark rim so it reads on the band)
	draw_texture_rect(tex, r, false, Color(col, a))
	var dy := p.y - at.y
	if absf(dy) > LEVEL:  # a little arrow: it is on a floor above (or below) you
		var up := dy > 0.0
		var y := r.position.y - 3.0 if up else r.end.y + 3.0
		var s := 4.0 if up else -4.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, y - s), Vector2(x - 4.0, y), Vector2(x + 4.0, y)]), Color(col, a))


## F1167 (owner, Dec 5: "their markers also show on the compass"): every marker the group placed on the map, as a
## blue pin (a little arrow under/over it when it is on another depth); looking straight at one shows its name.
func _draw_pins(at: Vector3, yaw: float) -> void:
	var auth := GameAuthority.instance
	if auth == null:
		return
	var best := 0.05
	var said := ""
	for p: Dictionary in MapPins.list(auth.world_state):
		var pos: Vector3 = p.pos
		var x := strip_x(bearing(at, pos), yaw)
		if is_nan(x) or Vector2(pos.x - at.x, pos.z - at.z).length() < 2.0:
			continue
		var a := _edge_fade(x)
		var r := ICON * 0.22
		MapPins.draw_pin(self, Vector2(x, TALL * 0.5 + r * 1.3), r, a)
		var dy := pos.y - at.y
		if absf(dy) > LEVEL:
			var y := TALL * 0.5 - r * 2.0 - 6.0 if dy > 0.0 else TALL * 0.5 + r * 1.3 + 5.0
			var s := 4.0 if dy > 0.0 else -4.0
			draw_colored_polygon(PackedVector2Array([Vector2(x, y - s), Vector2(x - 4.0, y), Vector2(x + 4.0, y)]), Color(MapPins.COLOR.lightened(0.4), a))
		var rel := absf(wrapf(bearing(at, pos) - yaw, -PI, PI))
		if rel < best:
			best = rel
			said = "%s  %d m" % [p.name, roundi(Vector2(pos.x - at.x, pos.z - at.z).length())]
	if said != "":
		var fs := 16
		var w := _font.get_string_size(said, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		var spot := Vector2(WIDE * 0.5 - w * 0.5, TALL + 20.0)  # (where a place's name goes)
		draw_string_outline(_font, spot, said, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
		draw_string(_font, spot, said, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MapPins.COLOR.lightened(0.5))


## Your bed, or the world start if you have none (where you'd wake up).
func _bed() -> Vector3:
	var auth := GameAuthority.instance
	if auth == null or hud == null:
		return Vector3.INF
	var ps: GameAuthority.PlayerState = auth.get_player(hud.peer_id)
	if ps and ps.bed_pos != Vector3.INF:
		return ps.bed_pos
	if auth.world and auth.world.maker:
		return auth.world.maker.spawn_point
	return Vector3.INF


func _on_discovered(ids: Array[int]) -> void:
	var me := _me()
	var lm := Landmarks.instance
	if me == null or lm == null:
		return
	for id in ids:
		if id < 0 or id >= lm.spots.size():
			continue
		var s: Dictionary = lm.spots[id]
		if (s.pos as Vector3).distance_to(me.global_position) > TITLE_REACH:
			continue  # (someone else found it, far away: the compass shows it filled in now)
		show_title(String(s.get("name", "")), s.kind)
		return


## F1114 (owner, Dec 2): no "Ruin found" / "Shrine found" line over the name any more, just the name.


## The big name in the middle of the screen: the name is read out letter by letter
## (each one flickers through runes first), stays a little, and fades out.
## `sub` (F1128): a small line over the name ("New quest"), "" = none.
func show_title(text: String, kind: String, sub := "") -> void:
	if _title == null or text == "":
		return
	_sub.text = sub
	_sub.visible = sub != ""
	var col := (Landmarks.COLORS.get(kind, UiKit.AMBER) as Color).lerp(UiKit.AMBER, 0.45)
	_reveal = {text = text, color = col, t0 = Time.get_ticks_msec() / 1000.0}
	_title.text = reveal_bbcode(text, col, 0.0)
	var box := _title.get_parent() as Control
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(box, "modulate:a", 1.0, 0.5)
	_tween.tween_interval(reveal_time(text) - 0.5 + HOLD)
	_tween.tween_property(box, "modulate:a", 0.0, 1.6)
	_tween.tween_callback(func(): _reveal = {})


## Seconds from the popup starting until the last letter has landed.
static func reveal_time(text: String) -> float:
	return REVEAL_DELAY + maxf(text.length() - 1, 0) * PER_LETTER + FLICKS * FLICK_TIME + LAND_FLASH


## The name as it looks t seconds in: letters not started yet are there but see-through (so the name doesn't
## jump about), a started one shows a rune that changes every FLICK_TIME, then its real letter with a fading glow.
static func reveal_bbcode(text: String, col: Color, t: float) -> String:
	var out := "[center]"
	for i in text.length():
		var ch := text[i]
		var local := t - REVEAL_DELAY - i * PER_LETTER
		var flick := floori(local / FLICK_TIME)
		var shown := ch
		var c := col
		if ch == " " or local >= FLICKS * FLICK_TIME + LAND_FLASH:
			pass
		elif local < 0.0:
			out += "[outline_color=#00000000][color=#00000000]%s[/color][/outline_color]" % _safe(ch)
			continue
		elif flick < FLICKS:
			shown = RUNES[(i * 7 + flick * 13) % RUNES.length()]
			c = RUNE_COLOR
		else:  # just landed: a white flash cooling to its own colour
			c = Color(1.0, 0.97, 0.85).lerp(col, (local - FLICKS * FLICK_TIME) / LAND_FLASH)
		out += "[color=#%s]%s[/color]" % [c.to_html(false), _safe(shown)]
	return out + "[/center]"


static func _safe(ch: String) -> String:
	return "[lb]" if ch == "[" else ch


## IM FELL English for the place name, with the rune font behind it for the flickering runes.
static func _title_font() -> Font:
	var f := FontVariation.new()
	f.base_font = load("res://assets/fonts/IMFellEnglishSC.ttf")
	f.fallbacks = [load("res://assets/fonts/NotoSansRunic.ttf")]
	return f
