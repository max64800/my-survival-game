class_name BossBar
extends Control
## The boss's name and a long health bar at the top of the screen (owner, Nov 20, F237). Owner, Dec 1 (F1031: "a more
## epic boss bar, not like a regular one, with the dwarf bar's effect"; picked "Iron frame"): a wide bar in a dark iron
## frame with rivets and pointed end caps, the name big in gold over a thin gold line. The part a hit takes turns white,
## waits a moment, then shrinks away (like the dwarf's own bar, Hud._update_ghost_bar).
## It finds its boss itself: the nearest boss or mini boss (Monsters.LIST `boss` / `mini_boss`, F1091) that is fighting, within NEAR m of the camera.
## That boss's little bar over its head is hidden (Monster._update_label).

const WIDTH := 720.0      ## the bar itself
const BAR_H := 22.0
const FRAME := 5.0        ## the iron round the bar
const CAP := 20.0         ## each pointed end cap
const BAR_TOP := 46.0     ## (the name above it)
const NAME_SIZE := 30
const NEAR := 35.0        ## m: a fighting boss this close shows its bar
const GHOST_HOLD := 0.6   ## s the white part waits after the last hit (the dwarf bar's GHOST_HOLD_MS)
const GHOST_DRAIN := 8.0  ## how fast it then shrinks (about 0.4 s, like the dwarf bar)

const IRON := Color(0.15, 0.14, 0.14)
const IRON_LIGHT := Color(0.42, 0.38, 0.33)
const RIVET := Color(0.62, 0.55, 0.44)
const GOLD := Color(0.96, 0.78, 0.4)
const RED := Color(0.74, 0.13, 0.1)
const RED_DARK := Color(0.46, 0.05, 0.05)
const WHITE := Color(1.0, 0.97, 0.9)
const EMPTY := Color(0.06, 0.04, 0.04, 0.9)

var target: Monster
var boss_name := ""
var frac := 1.0   ## health shown in red (0..1)
var ghost := 1.0  ## the white part's end (0..1, never below frac)
var _hold := 0.0
var _pinned := false  ## given by track(): keep it till it dies, wherever it is


func _init() -> void:
	name = "BossBar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	var w := WIDTH + (CAP + FRAME) * 2.0
	offset_left = -w * 0.5
	offset_right = w * 0.5
	# under the compass strip (owner, Dec 1: the name sat on the compass), and under the orange test banner in Claude's runs
	var top := Compass.TOP + Compass.TALL + 44.0 + (34.0 if ClaudeTest.active() else 0.0)
	offset_top = top
	offset_bottom = top + BAR_TOP + BAR_H + FRAME * 2.0
	visible = false


## Follow this boss (else the bar picks the nearest fighting boss itself).
func track(m: Monster, p_name: String = "") -> void:
	target = m
	boss_name = p_name if p_name != "" else String(m.data.get("name", ""))
	frac = clampf(m.hp / m.max_hp(), 0.0, 1.0)
	ghost = frac
	_hold = 0.0
	_pinned = p_name != ""
	visible = true


## One step of the bar's look: `f` = the boss's health now (0..1). A drop leaves a white part that waits GHOST_HOLD s
## after the latest hit, then shrinks to the red; healing has no white part.
var _told := false  ## (F1041: the sliver line is printed once per boss)


func follow(f: float, delta: float) -> void:
	if f < frac - 0.0001:
		_hold = GHOST_HOLD
	frac = f
	if frac <= 0.0:  # (F1041 🔁, owner Dec 2: a white sliver stayed after the kill: a dead boss's bar is empty at once)
		ghost = 0.0
		_hold = 0.0
		return
	if frac >= ghost:
		ghost = frac
	elif _hold > 0.0:
		_hold -= delta
	else:
		ghost = lerpf(ghost, frac, 1.0 - exp(-GHOST_DRAIN * delta))
		if ghost - frac < 0.002:
			ghost = frac


func _process(delta: float) -> void:
	if not _still_on(target):
		target = null
		_pinned = false
		var m := _find()
		if m:
			track(m)
			_pinned = false
	if target != null:
		follow(clampf(target.hp / target.max_hp(), 0.0, 1.0), delta)
		if frac < 0.02 and not _told:  # (F1041 🔁 3x, Dec 2: not caught in a test yet: the play log says why next time)
			_told = true
			print("BOSS_BAR sliver: %s hp %.2f of %.1f, state %d, ghost %.3f, rig dead %s" % [target.kind, target.hp,
				target.max_hp(), target.state, ghost, target.rig.get("dead") if target.rig != null else "-"])
	elif visible or frac > 0.0 or ghost > 0.0:
		_clear()
	# (F1041, 4th look Dec 2: an empty bar is never shown, and it repaints every frame it shows: a Dec 2 edit had left
	# the repaint inside the "hidden" branch, so a shown bar kept the picture it had when it appeared)
	visible = target != null and frac > 0.0
	if visible:
		queue_redraw()


## Gone (its boss died, or no boss near): wipe the old health, so nothing can ever show a stale sliver again (F1041).
func _clear() -> void:
	target = null
	_pinned = false
	_told = false
	frac = 0.0
	ghost = 0.0
	_hold = 0.0
	visible = false


static func fighting(m: Monster) -> bool:
	return m.hp < m.max_hp() or m.state in [Monster.State.CHASE, Monster.State.ATTACK, Monster.State.RECOVER, Monster.State.STUNNED]


func _eye() -> Vector3:
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	return cam.global_position if cam else Vector3.INF


## (F1041 🔁 4th time, Dec 8, caught in the play log: `m` was typed Monster, and passing the boss after its body was
## freed is a script error, so _process stopped every frame right here and the bar froze on its last picture, a
## sliver of health. Untyped, a freed boss is just "gone".)
func _still_on(o) -> bool:
	if not is_instance_valid(o) or not o is Monster:
		return false
	var m := o as Monster
	if not m.is_alive() or (m.rig != null and m.rig.get("dead") == true) or m.is_queued_for_deletion():
		return false  # (F1041 🔁: gone, dead, or its body already falling apart)
	if _pinned:
		return true
	if not m.is_inside_tree():
		return false
	var eye := _eye()
	return fighting(m) and (eye == Vector3.INF or eye.distance_to(m.global_position) < NEAR * 1.5)


func _find() -> Monster:
	var auth := GameAuthority.instance
	if auth == null or auth.monsters == null:
		return null
	var eye := _eye()
	if eye == Vector3.INF:
		return null
	var best: Monster = null
	var best_d := NEAR
	for m: Monster in auth.monsters.monsters.values():
		if not m.big_bar() or not m.is_alive() or not fighting(m):
			continue
		var d := eye.distance_to(m.global_position)
		if d < best_d:
			best = m
			best_d = d
	return best


func _draw() -> void:
	var x0 := CAP + FRAME
	var bar := Rect2(x0, BAR_TOP + FRAME, WIDTH, BAR_H)
	var mid := size.x * 0.5
	# the name, big and gold, with a thin gold line and a little diamond under it
	var font := UiKit.heading_font()
	var title := boss_name.to_upper()
	draw_string_outline(font, Vector2(0, 30), title, HORIZONTAL_ALIGNMENT_CENTER, size.x, NAME_SIZE, 8, Color(0, 0, 0, 0.85))
	draw_string(font, Vector2(0, 30), title, HORIZONTAL_ALIGNMENT_CENTER, size.x, NAME_SIZE, GOLD)
	var ly := 38.0
	draw_line(Vector2(mid - 230, ly), Vector2(mid - 8, ly), Color(GOLD, 0.8), 1.5, true)
	draw_line(Vector2(mid + 8, ly), Vector2(mid + 230, ly), Color(GOLD, 0.8), 1.5, true)
	draw_colored_polygon(PackedVector2Array([Vector2(mid, ly - 5), Vector2(mid + 5, ly), Vector2(mid, ly + 5), Vector2(mid - 5, ly)]), GOLD)
	# the iron frame and its pointed end caps
	var outer := bar.grow(FRAME)
	var cy := bar.get_center().y
	var left := PackedVector2Array([Vector2(outer.position.x + 1, outer.position.y), Vector2(outer.position.x - CAP, cy),
		Vector2(outer.position.x + 1, outer.end.y)])
	var right := PackedVector2Array([Vector2(outer.end.x - 1, outer.position.y), Vector2(outer.end.x + CAP, cy),
		Vector2(outer.end.x - 1, outer.end.y)])
	draw_rect(outer.grow(1.5), Color(0, 0, 0, 0.6))  # (a dark edge so it reads on bright rock)
	for cap: PackedVector2Array in [left, right]:
		draw_colored_polygon(cap, IRON)
		draw_polyline(cap, IRON_LIGHT, 1.5, true)
	draw_rect(outer, IRON)
	draw_line(outer.position, Vector2(outer.end.x, outer.position.y), IRON_LIGHT, 1.5)  # (light catches its top edge)
	draw_circle(Vector2(outer.position.x - CAP * 0.45, cy), 2.6, RIVET)
	draw_circle(Vector2(outer.end.x + CAP * 0.45, cy), 2.6, RIVET)
	var rx := x0 + 40.0
	while rx < x0 + WIDTH - 20.0:
		draw_circle(Vector2(rx, outer.position.y + FRAME * 0.5), 1.8, RIVET)
		draw_circle(Vector2(rx, outer.end.y - FRAME * 0.5), 1.8, RIVET)
		rx += 80.0
	# inside: empty, then the white part a hit took, then the red that's left (darker along its bottom)
	draw_rect(bar, EMPTY)
	if ghost > frac:
		draw_rect(Rect2(bar.position.x + WIDTH * frac, bar.position.y, WIDTH * (ghost - frac), BAR_H), WHITE)
	if frac > 0.0:
		draw_rect(Rect2(bar.position, Vector2(WIDTH * frac, BAR_H)), RED)
		draw_rect(Rect2(bar.position.x, bar.position.y + BAR_H * 0.6, WIDTH * frac, BAR_H * 0.4), RED_DARK)
		draw_line(bar.position + Vector2(0, 2), bar.position + Vector2(WIDTH * frac, 2), Color(1.0, 0.45, 0.35, 0.5), 2.0)
	for q: float in [0.25, 0.5, 0.75]:  # (quarter marks: how far into the fight you are)
		var qx := bar.position.x + WIDTH * q
		draw_line(Vector2(qx, bar.position.y), Vector2(qx, bar.end.y), Color(0, 0, 0, 0.45), 1.5)
