class_name AilmentBadges
extends HBoxContainer
## Round badges above the health bar for Burning / Chilled / Poisoned / Frozen (owner, Nov 20). A ring round each
## badge shrinks as the effect runs out; "x2" / "x3" shows the stacks.
## Dec 1 (owner, F1007/F1008): a green Healing circle (bandage or dungeon basin) with its seconds left, and your
## stun meter as a purple circle that fills up (it was a bar).

const SIZE := 44.0
const WARN_AT := StunFeel.WARN_AT  ## F1133: the stun circle throbs from this full (faster the fuller)
const ICONS := {"burn": "burn", "chill": "chill", "poison": "poison", "frozen": "frozen"}
const RING := {"burn": Color(1.0, 0.6, 0.2), "chill": Color(0.6, 0.8, 1.0), "poison": Color(0.55, 0.95, 0.35), "frozen": Color(0.85, 0.97, 1.0)}

const TIRED_RING := Color(1.0, 0.55, 0.2)  ## F1266: the Exhausted badge's orange
const ROLL_MARKS := ["L", "M", "H"]
const ARMOR_TILES := {leather = 3, copper = 4, bronze = 5}
const ROLL_FEEL := ["Travels farthest and recovers fastest.", "Standard roll distance and recovery.",
	"Travels the shortest distance and takes longest to recover."]

var _badges := {}  ## effect -> Badge


func _init() -> void:
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Call every frame with the dwarf's ailments.
func show_ailments(a: Ailments) -> void:
	for k in ICONS:
		var on := a.has(k)
		if on and not _badges.has(k):
			var b := Badge.new()
			b.icon = load("res://assets/icons/status/%s.png" % ICONS[k])
			b.ring = RING[k]
			b.custom_minimum_size = Vector2(SIZE, SIZE)
			add_child(b)
			_badges[k] = b
		elif not on and _badges.has(k):
			_badges[k].queue_free()
			_badges.erase(k)
		if on:
			var full: float = Ailments.FROZEN_TIME if k == "frozen" else Ailments.EFFECTS[k].time
			_badges[k].set_state(clampf(a.active[k] / full, 0.0, 1.0), a.stacks_of(k))


## Call every frame after show_ailments: the healing circle (F1007) and the stun circle (F1008).
func show_extras(v: Vitals, stun: StunMeter, fight: DwarfFight = null) -> void:
	var left := 0.0
	var full := 0.0
	for k in v.effects:
		var e: Dictionary = v.effects[k]
		if float(e.get("heal_per_s", 0.0)) > 0.0 or e.has("basin_left"):
			var l := float(e.get("basin_left", e.left))
			if l > left:
				left = l
				full = maxf(l, float(e.get("full", l)))
	_extra("heal", left > 0.0, left / maxf(full, 0.01), "")  # (F1049, owner Dec 2: no seconds, only the emptying ring like the buffs)
	var f := stun.fraction() if stun else 0.0
	var down := fight != null and fight.is_stunned()
	if down:  # F1133 round 2 (owner, Dec 2): while stunned it's the get-up circle: it fills, taps fill it faster
		f = 1.0 if fight.stun_phase == "rise" else maxf(fight.stun_wake, 0.02)
	_extra("stun", f > 0.0, f, "")
	# F1266 (owner, Dec 8 🔁 F1103: "it doesn't show as a debuff"): Exhausted gets its own badge like poison and cold:
	# a broken orange bolt that throbs, its ring filling as stamina comes back to where it ends (no words, Dec 11).
	_extra("tired", v.exhausted, v.stamina / maxf(v.max_stamina() * Vitals.EXHAUST_UNTIL, 0.01), "")
	if _badges.has("stun"):
		_badges.stun.stun_state = 2 if down else (1 if f >= WARN_AT else 0)
		_badges.stun.warn = StunFeel.warn(fight)


func _extra(k: String, on: bool, ring_left: float, text: String) -> void:
	if on and not _badges.has(k):
		var b := Badge.new()
		b.glyph = k
		b.ring = Color(0.45, 1.0, 0.45) if k == "heal" else TIRED_RING if k == "tired" else Color(0.72, 0.5, 1.0)
		b.custom_minimum_size = Vector2(SIZE, SIZE)
		add_child(b)
		if k == "heal":
			move_child(b, 0)  # (healing first, on the left)
		_badges[k] = b
	elif not on and _badges.has(k):
		_badges[k].queue_free()
		_badges.erase(k)
	if on:
		_badges[k].set_state(clampf(ring_left, 0.0, 1.0), 0, text)


static func roll_tip(roll: int, overloaded: bool, shiftstep: bool) -> String:
	if overloaded:
		return "Cannot roll while overloaded."
	var extra := roundi((ItemWeights.COMBAT_STAMINA[roll] - 1.0) * 100.0)
	var tip: String = "Dodge becomes a blink." if shiftstep else ROLL_FEEL[roll]
	if extra > 0:
		tip += "\n+%d%% stamina cost for attacks, sprints and dodges." % extra
	return tip


static func armor_tip(material: String) -> String:
	var profile: Dictionary = Combat.ARMOR_SETS[material]
	return "+%d%% physical damage with %s." % [roundi(Combat.ARMOR_SET_BONUS * 100.0), profile.description]


func show_gear(material: String, weapon_matches: bool, roll: int, overloaded: bool, shiftstep: bool) -> void:
	if roll >= 0:
		_gear_badge("roll", roll, "×" if overloaded else ROLL_MARKS[roll], roll_tip(roll, overloaded, shiftstep), overloaded)
	else:
		_gear_badge("roll")
	if material.is_empty():
		_gear_badge("armor_set")
		return
	_gear_badge("armor_set", ARMOR_TILES[material], "",
		armor_tip(material), not weapon_matches)


func _gear_badge(key: String, tile := -1, mark := "", tip := "", dimmed := false) -> void:
	var b: GearBadge = _badges.get(key)
	if tip.is_empty():
		if b:
			b.hide()
		return
	if b == null:
		b = GearBadge.new()
		b.name = "RollBadge" if key == "roll" else "ArmorSetBadge"
		b.custom_minimum_size = Vector2(SIZE, SIZE)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		add_child(b)
		_badges[key] = b
	b.show()
	var opacity := 0.60 if dimmed else 1.0
	if b.tooltip_text != tip or b.mark != mark or b.tile != tile or not is_equal_approx(b.modulate.a, opacity):
		b.tile = tile
		b.mark = mark
		b.tooltip_text = tip
		b.modulate.a = opacity
		b.queue_redraw()


class GearBadge extends Control:
	const ATLAS := preload("res://assets/icons/status/gear_badges.png")
	const TILE_SIZE := 256
	var tile := -1
	var mark := ""

	func _make_custom_tooltip(for_text: String) -> Object:
		return ItemTipSlot.make_tip(for_text)

	func _draw() -> void:
		if tile < 0:
			return
		var unit := minf(size.x, size.y) / 44.0
		draw_set_transform(size * 0.5, 0.0, Vector2.ONE * unit)
		var origin := Vector2(tile % 3, floori(tile / 3.0)) * TILE_SIZE
		var source := Rect2(origin, Vector2.ONE * TILE_SIZE)
		draw_texture_rect_region(ATLAS, Rect2(-22.0, -22.0, 44.0, 44.0), source)
		if mark.is_empty():
			return
		var pin := Vector2(13, 13)
		draw_circle(pin, 8.0, Color("946a38"), true, -1.0, true)
		draw_circle(pin, 6.8, Color("241a13"), true, -1.0, true)
		var font := get_theme_default_font()
		var width := font.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(font, pin + Vector2(-width * 0.5, 4.0), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("fff0cf"))


class Badge:
	extends Control
	var icon: Texture2D
	var ring := Color.WHITE
	var _left := 1.0
	var _stacks := 0
	var glyph := ""  ## "heal" = a green cross, "stun" = little stars, "tired" = a broken bolt (no picture file)
	var _text := ""  ## seconds left, in the middle
	var stun_state := 0  ## F1133: 0 = filling, 1 = nearly full (throbs), 2 = stunned (stars spin, bright)
	var warn := 0.0  ## 0..1: how close the stun is (it throbs faster and bigger the closer)
	var _throb := 0.0
	var _pop := 0.0  ## a little bounce when a tap fills the get-up circle

	func _process(d: float) -> void:
		_pop = maxf(0.0, _pop - d * 5.0)
		if glyph == "tired":  # F1266: a slow, heavy throb the whole time you're Exhausted
			_throb += d * 5.0
			pivot_offset = size * 0.5
			scale = Vector2.ONE * (1.0 + 0.1 * (0.5 + 0.5 * sin(_throb)))
			queue_redraw()
		elif glyph == "stun" and (stun_state > 0 or _pop > 0.0):
			_throb += d * (lerpf(3.0, 13.0, warn) if stun_state == 1 else 4.0)
			var pulse := 0.5 + 0.5 * sin(_throb)
			pivot_offset = size * 0.5
			scale = Vector2.ONE * (1.0 + (lerpf(0.06, 0.18, warn) if stun_state == 1 else 0.06) * pulse + 0.2 * _pop)
			queue_redraw()
		elif scale != Vector2.ONE:
			scale = Vector2.ONE
			queue_redraw()

	func set_state(left: float, stacks: int, text: String = "") -> void:
		if glyph == "stun" and stun_state == 2 and left > _left + 0.05:
			_pop = 1.0  # (a tap: much more than a frame's own filling)
		if not is_equal_approx(left, _left) or stacks != _stacks or text != _text:
			_left = left
			_stacks = stacks
			_text = text
			queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5 - 2.0
		if icon:
			draw_texture_rect(icon, Rect2(c - Vector2.ONE * (r - 3.0), Vector2.ONE * (r - 3.0) * 2.0), false)
		var tt := Time.get_ticks_msec() * 0.001
		if glyph != "":
			draw_circle(c, r - 2.0, Color(0, 0, 0, 0.45))
		if glyph == "stun" and stun_state > 0:  # F1133: a violet glow behind it when close, bright when stunned
			var pulse := 0.5 + 0.5 * sin(tt * (9.0 if stun_state == 1 else 4.0))
			draw_circle(c, r + 3.0, Color(0.72, 0.5, 1.0, (0.25 + 0.35 * pulse) if stun_state == 1 else 0.55))
			draw_circle(c, r - 2.0, Color(0.16, 0.08, 0.26, 0.9))
		if glyph == "heal":
			var a := r * 0.55
			var t := r * 0.2
			var g := Color(0.4, 0.9, 0.4, 0.9 if _text == "" else 0.45)
			draw_rect(Rect2(c.x - t, c.y - a, t * 2.0, a * 2.0), g)
			draw_rect(Rect2(c.x - a, c.y - t, a * 2.0, t * 2.0), g)
		elif glyph == "tired":  # F1266: a lightning bolt (stamina) snapped in two, orange on dark red
			draw_circle(c, r - 2.0, Color(0.3, 0.07, 0.04, 0.85))
			var k := r / 20.0
			var top := PackedVector2Array([Vector2(3, -15), Vector2(-7, 0), Vector2(-1, 0), Vector2(-3, 3), Vector2(6, -3), Vector2(0, -3), Vector2(7, -15)])
			var bot := PackedVector2Array([Vector2(1, 6), Vector2(-4, 16), Vector2(8, 3), Vector2(3, 3), Vector2(4, 5)])
			for poly in [top, bot]:
				var pts := PackedVector2Array()
				for q in poly:
					pts.append(c + q * k + (Vector2(1.5, 1.5) * k if poly == bot else Vector2.ZERO))
				draw_colored_polygon(pts, Color(1.0, 0.62, 0.22))
			# (F1300, owner Dec 11: no words; the screen edges show it instead: ScreenEdgeFlash.set_tired)
		elif glyph == "stun":
			var spin := tt * 3.0 if stun_state == 2 else 0.0  # (stunned: the stars go round)
			for i in 3:  # three little stars going round, like a dizzy head
				var at := c + Vector2.from_angle(TAU * i / 3.0 - PI * 0.5 + spin) * r * 0.42
				var pts := PackedVector2Array()
				for j in 10:
					pts.append(at + Vector2.from_angle(TAU * j / 10.0 - PI * 0.5) * (r * 0.26 if j % 2 == 0 else r * 0.11))
				draw_colored_polygon(pts, Color(1.0, 0.85, 0.35))
		draw_arc(c, r, 0.0, TAU, 48, Color(0, 0, 0, 0.55), 4.0, true)  # the empty track
		draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * _left, 48, ring, 3.0, true)  # time left, clockwise from the top
		if _text != "":
			var f2 := get_theme_default_font()
			var tw := f2.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			var p2 := Vector2(c.x - tw * 0.5, c.y + 7.0)
			draw_string_outline(f2, p2, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color.BLACK)
			draw_string(f2, p2, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		if _stacks > 1:
			var font := get_theme_default_font()
			var t := "x%d" % _stacks
			var at := Vector2(size.x - 16.0, size.y - 1.0)
			draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color.BLACK)
			draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
