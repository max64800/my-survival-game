class_name HitArrows
extends Control
## F765 (research, owner asked Nov 22): when a creature you can't see winds up to hit you (behind you, or off the side of
## the screen), a small arrow at the screen edge points at it. Gold = you can parry it with your weapon; red = you
## can't (a shield blow or one nothing parries, the same as the red outline, Monster.show_tell). It throbs faster as the
## blow gets close. Creatures you can see already warn you themselves (the wind-up, the pick glint, F518).

const NEAR := 18.0     ## m from the camera: only things close enough to reach you soon
const MARGIN := 46.0   ## px from the screen edge
const BOTTOM := 220.0  ## px kept clear at the bottom: the hotbar and the health bars
const SIZE := 34.0     ## arrow length in px
const GOLD := Color(1.0, 0.8, 0.35)
const RED := Color(0.95, 0.18, 0.12)


func _init() -> void:
	name = "HitArrows"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	z_index = 20  # over the hotbar and bars: an arrow at the bottom edge must not hide under them


func _process(_delta: float) -> void:
	queue_redraw()


## Which way on the screen a spot points, from where it sits in front of (or behind) the camera.
static func arrow_dir(local: Vector3) -> Vector2:
	var d := Vector2(local.x, -local.y)
	if d.length() < 0.001:
		return Vector2.DOWN  # straight behind: point down, "behind you"
	return d.normalized()


## Where on a screen of this size an arrow pointing `dir` from the middle sits, MARGIN in from the edge (BOTTOM at the bottom).
static func edge_pos(screen: Vector2, dir: Vector2) -> Vector2:
	var half := screen * 0.5 - Vector2(MARGIN, BOTTOM if dir.y > 0.0 else MARGIN)
	var t := minf(half.x / maxf(absf(dir.x), 0.001), half.y / maxf(absf(dir.y), 0.001))
	return screen * 0.5 + dir * t


func _draw() -> void:
	var auth := GameAuthority.instance
	var cam := get_viewport().get_camera_3d()
	if auth == null or auth.monsters == null or cam == null:
		return
	var screen := size
	var view := Rect2(Vector2.ZERO, screen)
	var t := Time.get_ticks_msec() / 1000.0
	for m: Monster in auth.monsters.monsters.values():
		if m._flash <= 0.0 or not m.is_alive() or not m.is_inside_tree():
			continue
		var p := m.global_position + Vector3.UP
		if cam.global_position.distance_to(p) > NEAR:
			continue
		if not cam.is_position_behind(p) and view.grow(-MARGIN).has_point(cam.unproject_position(p)):
			continue  # on screen: you can see it wind up
		var dir := arrow_dir(cam.global_transform.affine_inverse() * p)
		var at := edge_pos(screen, dir)
		var pulse := 0.65 + 0.35 * sin(t * (22.0 if m._flash < 0.3 else 11.0))
		var col := Color(RED if m.tell_red else GOLD, pulse)
		var side := dir.orthogonal() * SIZE * 0.6
		var tip := at + dir * SIZE * 0.5
		var back := at - dir * SIZE * 0.5
		var pts := PackedVector2Array([tip, back + side, back + dir * SIZE * 0.15, back - side])
		draw_colored_polygon(pts, col)
		pts.append(tip)
		draw_polyline(pts, Color(0, 0, 0, 0.8 * pulse), 2.0, true)
