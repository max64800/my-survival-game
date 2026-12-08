class_name StunPrompt
extends Control
## F1271 (owner, Dec 8: "nothing tells you that you have to press a button to shorten the stun"; owner picked a big
## key prompt in the middle): while you lie stunned, a big "TAP [SPACE]" sits in the middle of the screen, a little
## below the centre. The key box squashes and the words jump each time a tap fills the get-up circle; it fades in as
## you fall and out as you get up. (Any move key works too: DwarfFight.stun_tap.)

const GOLD := Color(1.0, 0.86, 0.45)
const VIOLET := Color(0.72, 0.5, 1.0)  ## (the stun circle's colour)

var _alpha := 0.0
var _pop := 0.0
var _last_wake := 0.0
var _down := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Call every frame with the local dwarf's fight (null = nobody).
func show_for(fight: DwarfFight) -> void:
	var down := fight != null and fight.is_stunned() and fight.stun_phase != "rise"
	if down and _down and fight.stun_wake > _last_wake + 0.05:
		_pop = 1.0  # (a tap: much more than a frame's own filling)
	_down = down
	_last_wake = fight.stun_wake if fight != null else 0.0


func _process(d: float) -> void:
	_alpha = move_toward(_alpha, 1.0 if _down else 0.0, d * (5.0 if _down else 3.0))
	_pop = maxf(0.0, _pop - d * 6.0)
	visible = _alpha > 0.0
	if visible:
		queue_redraw()


func _draw() -> void:
	var f := get_theme_default_font()
	var key := Controls.key_name("jump")
	var c := Vector2(size.x * 0.5, size.y * 0.62)
	var big := 46
	var t := Time.get_ticks_msec() * 0.001
	var bob := sin(t * 7.0) * 3.0 - 10.0 * _pop
	var tap := "TAP"
	var tap_w := f.get_string_size(tap, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
	var key_w := f.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, big - 8).x
	var box := Vector2(maxf(key_w + 36.0, 80.0), 64.0)
	var gap := 18.0
	var whole := tap_w + gap + box.x
	var x0 := c.x - whole * 0.5
	var a := _alpha
	# "TAP"
	var tp := Vector2(x0, c.y + big * 0.35 + bob)
	draw_string_outline(f, tp, tap, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 8, Color(0, 0, 0, a))
	draw_string(f, tp, tap, HORIZONTAL_ALIGNMENT_LEFT, -1, big, Color(GOLD, a))
	# the key: a chunky keycap that squashes down on each tap
	var squash := 1.0 - 0.22 * _pop
	var kb := Rect2(Vector2(x0 + tap_w + gap, c.y - box.y * 0.5 + box.y * (1.0 - squash)), Vector2(box.x, box.y * squash))
	draw_rect(Rect2(kb.position + Vector2(0, 6), kb.size), Color(0.1, 0.06, 0.16, 0.85 * a))  # (its side, under it)
	draw_rect(kb, Color(0.2, 0.13, 0.3, 0.92 * a))
	draw_rect(kb, Color(VIOLET, a), false, 3.0)
	var kp := Vector2(kb.position.x + (kb.size.x - key_w) * 0.5, kb.position.y + kb.size.y * 0.5 + (big - 8) * 0.35)
	draw_string_outline(f, kp, key, HORIZONTAL_ALIGNMENT_LEFT, -1, big - 8, 6, Color(0, 0, 0, a))
	draw_string(f, kp, key, HORIZONTAL_ALIGNMENT_LEFT, -1, big - 8, Color(1, 1, 1, a))
	# a small line under it
	var sub := "to get up faster"
	var sw := f.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	var sp := Vector2(c.x - sw * 0.5, c.y + box.y * 0.5 + 34.0)
	draw_string_outline(f, sp, sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 5, Color(0, 0, 0, a))
	draw_string(f, sp, sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.9 * a))
