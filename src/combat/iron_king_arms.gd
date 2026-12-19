class_name IronKingArms
extends SkeletonModifier3D
## The Iron King's arms (F981, owner's look at page v4, Nov 30). The owner: the moves "were fine as plain dwarf clips,
## now they're all broken": turning his weapon round his hand pulled it out of his fists and spun the sword like a
## toothpick. And the owner's idea: "a hitbox for the king and one for the sword, and make sure they don't go into
## each other: very close, but never inside". So the weapon never turns in his hand; his arm moves and the weapon
## goes with the fist:
##   the sword  its blade (guard to point) keeps ROOM off his body and head bubbles (HitShapes): the sword arm swings
##              out round the shoulder just enough, starting from last frame's push (so it never jumps or flips)
##   the lunge  his elbow and wrist bend so the blade points at `aim_at` (in the wrist's own bending plane)
##   the spin   his chest leans `lean` into the sweep (both fists stay on the haft)
## A modifier on his skeleton, after DwarfFist (which closed the fists and laid the weapon in them).

const ROOM := 0.07  ## m (world) between the blade and his body bubbles (the bubbles sit just inside his plate)
const ROUNDS := 6  ## pushes per frame at most
const STEP_MOST := 0.35  ## rad one push may turn the arm
const EASE := 0.85  ## share of last frame's push kept as this frame's start
const ELBOW_SHARE := 0.4  ## of the lunge's bend: the elbow's part (the wrist does the rest)
const WRIST_MOST := 1.6  ## rad the lunge bends his arm at most
const SHOULDER_MOST := 0.9  ## rad the lunge lowers his arm at most (step 1)
const WRIST_LAST := 0.6  ## rad of the lunge's last straightening turn at most (step 3)
const HAFT_FRONT := 0.37  ## m (dwarf size) his fists stay in front of his chest bone with the greataxe (plate + beard ~0.35)
const CHEST_HALF := 0.3  ## m (dwarf size) a fist this near his middle (sideways) is in front of his chest
const CHEST_UP := 0.22  ## m (dwarf size) ... and this near his chest bone's height (up), or CHEST_DOWN below it
const CHEST_DOWN := 0.3
const SIDE_COST := 1.5  ## F1301: going out sideways must be this much shorter than forward to be picked (forward looks best)
const FADE := 0.08  ## m (dwarf size) the reach fades out over this past those edges (no jump)

var king: IronKing
var sword := false  ## the sword is in his hand: keep its blade out of him
var aim_w := 0.0  ## 0..1: how much the lunge's bend is in
var aim_at := Vector3.ZERO  ## world: where the lunge's point goes
var lean := 0.0  ## rad: the spin's lean into the sweep
var push := 0.0  ## rad his sword arm turned out this frame (the tests)
var haft_push := 0.0  ## m (world) his fists reached forward this frame with the greataxe (the tests)
var fists := [Vector3.ZERO, Vector3.ZERO]  ## his fists after _haft_out: side, up, ahead of his chest bone (dwarf sizes)
var _bones := {}
var _carry := Quaternion.IDENTITY  ## last frame's arm turn (skeleton space)
var _last_bend := 0.0
var _model: Node3D
var _tip := 0.0  ## m: the sword's point along its +Y


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or king == null or king.dm == null or king.dm.dwarf_rig == null:
		return
	var model := king.held_model()
	if lean > 0.0 and model:
		_lean(sk, model)
	haft_push = 0.0
	if king.weapons == "axe" and model:
		_haft_out(sk)
	if not sword or model == null:
		_carry = Quaternion.IDENTITY
		push = 0.0
		return
	if model != _model:
		_model = model
		_tip = _length(model)
	# (the model inside the grip, from last frame: the same now, only the hand moved)
	var rig := king.dm.dwarf_rig
	var in_hand := (rig.right_hand.transform * rig.grip.transform) * (rig.grip.global_transform.affine_inverse() * model.global_transform)
	if aim_w > 0.0:
		_aim(sk, in_hand)
	else:
		_last_bend = 0.0
	_clear(sk, in_hand)


func _bone(sk: Skeleton3D, n: String) -> int:
	if not _bones.has(n):
		_bones[n] = sk.find_bone(n)
	return _bones[n]


func _world(sk: Skeleton3D, b: int) -> Transform3D:
	return sk.global_transform * sk.get_bone_global_pose(b)


## The blade, guard to point (world), with the bones as they are now.
func _blade(sk: Skeleton3D, in_hand: Transform3D) -> Array:
	var m := _world(sk, _bone(sk, "hand_r")) * in_hand
	return [m * Vector3(0, _tip * 0.13, 0), m * Vector3(0, _tip, 0)]


static func _length(model: Node3D) -> float:
	var top := 0.0
	var inv := model.global_transform.affine_inverse()
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh:
			var bb := (inv * mi.global_transform) * mi.get_aabb()
			top = maxf(top, bb.end.y)
	return top if top > 0.1 else 1.0


## Turns bone `b` round a world axis through its own joint.
func _turn(sk: Skeleton3D, b: int, axis: Vector3, angle: float) -> Quaternion:
	var ax := (sk.global_basis.inverse() * axis).normalized()
	var q := Quaternion(ax, angle)
	var g := sk.get_bone_global_pose(b)
	g.basis = Basis(q) * g.basis
	sk.set_bone_global_pose(b, g)
	return q


## The lunge: the blade points at aim_at. The stab clip punches straight out at his own chest height with the blade
## standing up out of his fist, so on its own it passed 2-3 m up, over a dwarf's head (robots Nov 30: Lunge and Rush
## always "Missed you!"). So, in three steps, each one small enough to stay a natural arm:
##   1. the shoulder lowers the arm so the fist points at aim_at (he is twice as tall: he stabs down)
##   2. the elbow and wrist bend the blade in the plane of his forearm and the blade (a wrist bends that way), the
##      same way round as last frame (near half a turn the short way could flip sides)
##   3. the wrist turns the last bit straight onto aim_at (short: steps 1-2 already did nearly all of it)
func _aim(sk: Skeleton3D, in_hand: Transform3D) -> void:
	var ua := _bone(sk, "upperarm_r")
	var shoulder := _world(sk, ua).origin
	var fist := _world(sk, _bone(sk, "hand_r")).origin - shoulder
	var to := aim_at - shoulder
	var lower := fist.cross(to)
	if lower.length() > 1e-4:
		_turn(sk, ua, lower.normalized(), minf(fist.angle_to(to), SHOULDER_MOST) * aim_w)
	for part: Array in [["lowerarm_r", ELBOW_SHARE], ["hand_r", 1.0]]:
		var b := _bone(sk, String(part[0]))
		var hand := _world(sk, _bone(sk, "hand_r")).origin
		var fore := hand - _world(sk, _bone(sk, "lowerarm_r")).origin
		var bl := _blade(sk, in_hand)
		var d := ((bl[1] as Vector3) - (bl[0] as Vector3)).normalized()
		var axis := fore.cross(d)
		if axis.length() < 1e-3:
			break
		axis = axis.normalized()
		var want := aim_at - hand
		want -= axis * want.dot(axis)
		if want.length() < 0.05:
			break
		var bend := d.signed_angle_to(want.normalized(), axis)
		if part[0] == "lowerarm_r":
			if absf(bend - _last_bend) > PI:  # (the same way round as last frame)
				bend -= signf(bend - _last_bend) * TAU
			_last_bend = bend
			bend = clampf(bend, -WRIST_MOST, WRIST_MOST)
		_turn(sk, b, axis, bend * float(part[1]) * aim_w)
	var hand := _world(sk, _bone(sk, "hand_r")).origin
	var bl := _blade(sk, in_hand)
	var d := ((bl[1] as Vector3) - (bl[0] as Vector3)).normalized()
	var want := (aim_at - hand).normalized()
	var axis := d.cross(want)
	if axis.length() > 1e-4:
		_turn(sk, _bone(sk, "hand_r"), axis.normalized(), minf(d.angle_to(want), WRIST_LAST) * aim_w)


## The blade out of his body: the sword arm swings out round the shoulder.
func _clear(sk: Skeleton3D, in_hand: Transform3D) -> void:
	var hs := king.dm.hit_shapes
	if hs == null:
		return
	var caps := []
	for n: String in ["head", "body"]:
		var p := hs.get_part(n)
		if p == null or p.a < 0 or p.b < 0:
			continue
		var pa := _world(sk, p.a).origin
		var pb := _world(sk, p.b).origin
		caps.append([pa + (pb - pa) * p.ta, pa + (pb - pa) * p.tb, p.r + ROOM])
	var boxes := head_boxes(sk, ROOM / IronKing.SIZE)  # (the arm doesn't move his head: once per frame)
	if caps.is_empty() and boxes.is_empty():
		return
	# (out of his head the arm swings out to his sword side: the nearest box side was often his chest or face,
	# so the blade stayed upright through his face in the Lunge's recovery, page v6)
	var head := _world(sk, _bone(sk, "Head")).origin
	var side := king.global_basis.x
	if (_world(sk, _bone(sk, "hand_r")).origin - head).dot(side) < 0.0:
		side = -side
	var ua := _bone(sk, "upperarm_r")
	var made := Quaternion.IDENTITY.slerp(_carry, EASE)
	if made.get_angle() > 1e-3:
		var g := sk.get_bone_global_pose(ua)
		g.basis = Basis(made) * g.basis
		sk.set_bone_global_pose(ua, g)
	for _round in ROUNDS:
		var bl := _blade(sk, in_hand)
		var worst := 0.0
		var away := Vector3.ZERO
		var at := Vector3.ZERO
		for c: Array in caps:
			var near := _closest(bl[0], bl[1], c[0], c[1])
			var off: Vector3 = near[0] - near[1]
			var need := float(c[2]) - off.length()
			if need > worst:
				worst = need
				at = near[0]
				away = off.normalized() if off.length() > 1e-3 else -king.global_basis.z
		for i in 9:
			var p: Vector3 = (bl[0] as Vector3).lerp(bl[1], i / 8.0)
			for b: Array in boxes:
				var dep := box_depth(b[0], b[1], p)
				if float(dep[0]) > worst:
					worst = dep[0]
					at = p
					away = side
		if worst <= 0.005:
			break
		var shoulder := _world(sk, ua).origin
		var arm := at - shoulder
		var axis := arm.cross(away)
		if axis.length() < 1e-3:
			break
		made = _turn(sk, ua, axis.normalized(), minf(worst / maxf(arm.length(), 0.3), STEP_MOST)) * made
	_carry = made
	push = made.get_angle()


## His head pieces as boxes, where they are now: [world transform, box in the piece's own space, ROOM grown].
## Page v6, Nov 30, owner: "the sword goes into his head" (Lunge wind-up, Fade and Rush): the head bubble (HitShapes)
## is a dwarf's skull ball, so the blade passed through his beard, face plate and crown. Each piece is skinned to his
## head bone; its box follows that bone (skin bind pose: the same way the GPU places it).
static func head_boxes(sk: Skeleton3D, grow := 0.0) -> Array:
	var out := []
	for mi: MeshInstance3D in sk.get_parent().find_children("*", "MeshInstance3D", true, false):
		var nm := String(mi.name)
		if not mi.visible or mi.mesh == null or mi.skin == null or not (nm.contains("armor_head") or nm.contains("beard")):
			continue
		for i in mi.skin.get_bind_count():
			var bn := String(mi.skin.get_bind_name(i))  # ("Head_even": DwarfRig's unskewed twin of his Head bone)
			if bn == "Head" or bn == "Head_even":
				var b := sk.find_bone(bn)
				if b >= 0:
					out.append([sk.global_transform * sk.get_bone_global_pose(b) * mi.skin.get_bind_pose(i),
							mi.get_aabb().abs().grow(grow), nm])
				break
	return out


## How deep point p (world) is inside a box from head_boxes, and the way out (world): [depth, away].
static func box_depth(xf: Transform3D, bb: AABB, p: Vector3) -> Array:
	var q := xf.affine_inverse() * p
	if not bb.has_point(q):
		return [0.0, Vector3.ZERO]
	var c := bb.get_center()
	var best := INF
	var out := Vector3.ZERO
	for ax in 3:
		var lo := q[ax] - bb.position[ax]
		var hi := bb.end[ax] - q[ax]
		var n := Vector3.ZERO
		n[ax] = 1.0 if q[ax] > c[ax] else -1.0
		var d := minf(lo, hi)
		if d < best:
			best = d
			out = n
	var w := xf.basis * out  # (his model is scaled: the box's units are not metres)
	return [best * w.length(), w.normalized()]


## The closest points of two segments (a0-a1, b0-b1): [on a, on b].
static func _closest(a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3) -> Array:
	var d1 := a1 - a0
	var d2 := b1 - b0
	var r := a0 - b0
	var a := d1.dot(d1)
	var e := d2.dot(d2)
	var f := d2.dot(r)
	var s := 0.0
	var t := 0.0
	if e < 1e-6:
		s = clampf(-d1.dot(r) / maxf(a, 1e-6), 0.0, 1.0)
	else:
		var c := d1.dot(r)
		var b := d1.dot(d2)
		var den := a * e - b * b
		s = clampf((b * f - c * e) / den, 0.0, 1.0) if den > 1e-6 else 0.0
		t = (b * s + f) / e
		if t < 0.0:
			t = 0.0
			s = clampf(-c / maxf(a, 1e-6), 0.0, 1.0)
		elif t > 1.0:
			t = 1.0
			s = clampf((b - c) / maxf(a, 1e-6), 0.0, 1.0)
	return [a0 + d1 * s, b0 + d2 * t]


## The greataxe (page v8, Nov 30, owner, 3rd time: "the axe attack is still in the body, same with the axe spin").
## The dwarf's chop and spin hold the haft across the chest, fists on it: right for a dwarf in a shirt, but his
## breastplate and mist beard stand ~0.35 m (dwarf size) out, so the haft ran through them (his right fist sat inside
## his shoulder plate). So both arms reach forward by the SAME amount (the haft moves with the right fist and the left
## fist stays on it) until both fists are HAFT_FRONT in front of his chest bone. Only for a fist that is in front of
## his chest (CHEST_HALF, CHEST_UP/DOWN, fading out past them): an axe held down by his side is left as it is.
func _haft_out(sk: Skeleton3D) -> void:
	var sp := _world(sk, _bone(sk, "spine_03")).origin
	var fwd := king.global_basis.z * Vector3(1, 0, 1)
	var toes := Vector3.ZERO
	for s in ["l", "r"]:
		toes += _world(sk, _bone(sk, "ball_" + s)).origin - _world(sk, _bone(sk, "foot_" + s)).origin
	if fwd.length() < 1e-3:
		return
	fwd = fwd.normalized() * (1.0 if toes.dot(fwd) >= 0.0 else -1.0)  # (his front: the way his toes point)
	var side := fwd.cross(Vector3.UP)
	var k := IronKing.SIZE
	# F1301 (owner, Dec 8, 🔁: "his hands still go into his body when he winds up the axe"): robots measured his upper
	# fist 8-9 cm (dwarf size) behind his chest front all through the Chop's hold: the push asked his arm for up to
	# 0.8 m forward, past its length. Now each fist leaves his chest by the SHORTER way: forward, or out to its own side.
	# (A fist whose arm is already stretched can't go forward: then it goes out to its side the next round.)
	var stuck := {}
	for _round in 10:
		var by := Vector3.ZERO
		var was := {}
		for s in ["l", "r"]:
			var h := _world(sk, _bone(sk, "hand_" + s)).origin - sp
			var sd := h.dot(side)
			var w := clampf(((CHEST_UP + FADE) * k - h.y) / (FADE * k), 0.0, 1.0) * clampf(((CHEST_DOWN + FADE) * k + h.y) / (FADE * k), 0.0, 1.0)
			var ahead := HAFT_FRONT * k - h.dot(fwd)
			var out := (CHEST_HALF + FADE) * k - absf(sd)
			if w <= 0.0 or ahead <= 0.0 or out <= 0.0:
				continue
			var go_fwd := ahead <= out * SIDE_COST and not stuck.has(s)
			var v := fwd * ahead * w if go_fwd else side * signf(sd if absf(sd) > 0.01 else 1.0) * out * w
			if v.length() > by.length():
				by = v
				was = {"s": s, "at": h, "fwd": go_fwd}
		if by.length() <= 0.005:
			break
		haft_push += by.length()
		for s in ["r", "l"]:  # (both fists the same way: the haft slides, it never bends)
			_reach(sk, s, by)
		var moved := _world(sk, _bone(sk, "hand_" + str(was.s))).origin - sp - Vector3(was.at)
		if bool(was.fwd) and moved.dot(fwd) < by.length() * 0.8:
			stuck[was.s] = true
	for i in 2:  # (the robots read where his fists ended up: side, up, ahead of his chest bone, dwarf sizes)
		var h := _world(sk, _bone(sk, "hand_" + ["l", "r"][i])).origin - sp
		fists[i] = Vector3(h.dot(side), h.y, h.dot(fwd)) / k


## Two-bone reach: arm `s` ("l"/"r") moves its fist by `by` (world), the elbow bending in its own plane, the fist
## keeping its turn (so the weapon in it only slides, never tips).
func _reach(sk: Skeleton3D, s: String, by: Vector3) -> void:
	var ua := _bone(sk, "upperarm_" + s)
	var la := _bone(sk, "lowerarm_" + s)
	var hd := _bone(sk, "hand_" + s)
	if ua < 0 or la < 0 or hd < 0:
		return
	var keep := sk.get_bone_global_pose(hd).basis
	var a := _world(sk, ua).origin
	var b := _world(sk, la).origin
	var c := _world(sk, hd).origin
	var l1 := a.distance_to(b)
	var l2 := b.distance_to(c)
	var to := c + by
	var d := clampf(a.distance_to(to), absf(l1 - l2) + 0.001, (l1 + l2) * 0.999)
	var u := (to - a).normalized()
	var v := (b - a) - u * (b - a).dot(u)  # (the elbow stays on its own side)
	if v.length() < 1e-4:
		v = u.cross(Vector3.UP)
	v = v.normalized()
	var ca := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	_point(sk, ua, b - a, (u * ca + v * sqrt(1.0 - ca * ca)) * l1)
	var b2 := _world(sk, la).origin
	_point(sk, la, _world(sk, hd).origin - b2, a + u * d - b2)
	var g := sk.get_bone_global_pose(hd)
	g.basis = keep
	sk.set_bone_global_pose(hd, g)


## Turns bone `b` so the world direction `from` (out of its joint) points along `to`.
func _point(sk: Skeleton3D, b: int, from: Vector3, to: Vector3) -> void:
	var ax := from.cross(to)
	if ax.length() < 1e-7:
		return
	_turn(sk, b, ax.normalized(), from.angle_to(to))


## The spin: his chest leans into the sweep, the way the haft points (it goes down there).
func _lean(sk: Skeleton3D, model: Node3D) -> void:
	var d := model.global_basis.y * Vector3(1, 0, 1)
	if d.length() < 0.1:
		return
	_turn(sk, _bone(sk, "spine_02"), d.normalized().cross(Vector3.UP), -lean)
