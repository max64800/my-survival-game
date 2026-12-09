class_name GolemRig
extends CreatureRig
## The Forge Golem's moves (F1305, owner Dec 9). He has no skeleton: his model is stone parts that turn round their own
## hinges (body, head, arms, forearms, legs, shins, feet). These are the moves the owner OK'd on the 3D page
## (journey/3d/forge_golem), copied pose for pose: a heavy walk with knees, slow breathing, the right and left
## haymakers (a fast diagonal slap down across his body) and the Two-Fist Slam. Only looks: like every rig, each
## computer plays them from what it sees and from the host's attack events.
##
## The pattern: poses as plain numbers (how far each joint turns), blended between keys with easing, written onto the
## parts every frame by a small helper node (GolemTicker) that lives in his model, so his fall keeps playing after the
## Monster is gone (Statue.from_rig). An AnimationPlayer was not used: the moves need the page's
## feet-on-the-floor lift and the slam's "fists reach the floor" fit, which are worked out from the model itself.

## Every number a pose can set (radians, dip in metres). dip = how far the body sinks, bx/by/bz = body lean, twist and
## roll, hx/hy = head nod and turn, L*/R* = whole arm at the shoulder (x forward-back, y twist, z out to the side),
## Le/Re = elbow bend (minus = forearm comes forward), Lt/Rt = forearm twist, llx/lrx = leg at the hip,
## lk/rk = knee bend (plus = the foot goes back).
const FIELDS := ["dip", "bx", "by", "bz", "hx", "hy", "Lx", "Ly", "Lz", "Rx", "Ry", "Rz", "Le", "Re", "Lt", "Rt", "llx", "lrx", "lk", "rk"]
const PARTS := {body = "body", head = "g_head", arm_l = "g_arm_l", arm_r = "g_arm_r", fore_l = "g_fore_l", fore_r = "g_fore_r",
	leg_l = "g_leg_l", leg_r = "g_leg_r", shin_l = "g_shin_l", shin_r = "g_shin_r", foot_l = "g_foot_l", foot_r = "g_foot_r"}

const HAY_UP := {by = 0.42, bz = -0.08, dip = 0.05, bx = -0.06, Rz = 1.95, Ry = 0.55, Rx = -0.35, Re = -1.1, Rt = 1.0, Lz = -0.2, Lx = -0.25, Le = -0.3, llx = -0.12, lrx = 0.12, lk = 0.08, rk = 0.05, hy = 0.12, hx = -0.08}
const HAY_HIT := {by = -0.45, bz = 0.08, dip = 0.13, bx = 0.22, Rz = -0.3, Ry = -0.25, Rx = -0.75, Re = -0.1, Rt = -0.8, Lz = -0.25, Lx = 0.25, Le = -0.35, llx = -0.25, lrx = 0.15, lk = 0.2, rk = 0.06, hy = -0.18, hx = 0.18}
const SLAM_UP := {Rx = -2.85, Lx = -2.85, Rz = 0.5, Lz = -0.5, Re = -0.75, Le = -0.75, Rt = 0.5, Lt = -0.5, bx = -0.2, dip = -0.03, hx = -0.22, llx = -0.12, lrx = 0.1, lk = 0.05, rk = 0.05}
const SLAM_HIT := {Rx = -0.55, Lx = -0.55, Rz = 0.3, Lz = -0.3, Re = -0.2, Le = -0.2, Rt = 0.35, Lt = -0.35, bx = 0.42, dip = 0.2, hx = 0.25, llx = -0.3, lrx = -0.3, lk = 0.45, rk = 0.45}
const SLAM_FIT := -0.04  ## m: in SLAM_HIT his body sinks until the fists' lowest point is this far under the floor
## Worn out and powered down: he sags forward onto bent knees, arms hanging, head down (a stun and his death).
const SLUMP := {dip = 0.26, bx = 0.38, hx = 0.45, llx = -0.32, lrx = -0.3, lk = 0.55, rk = 0.5, Lx = 0.12, Rx = 0.1, Lz = -0.12, Rz = 0.12, Le = -0.15, Re = -0.15}
## When each attack's blow lands, in seconds into its move (the move is sped up or slowed so this comes at the tell's end).
const GOLEM_IMPACT := {fg_hay_r = 1.15, fg_hay_l = 1.15, fg_slam = 2.2}
const WALK_T := 2.0       ## s for one full walk cycle (two steps)
const WALK_SPEED := 0.85  ## m/s he covers walking that cycle at normal speed
const FALL_TIME := 1.6    ## s his death slump takes

var forged: Node3D
var p := {}           ## the parts by short name (PARTS)
var hips: Node3D
var hip_y := 0.0
var leg_base := 0.0
var moves := {}       ## name -> {keys: [[t, pose, ease], ...]}; keys' poses filled in with every field
var _mv := ""         ## the one-off move playing ("" = idle or walk)
var _mt := 0.0        ## s into it
var _rate := 1.0      ## its playing speed
var _from := {}       ## the pose it started from
var _last := {}       ## the pose shown last frame
var _walk_t := 0.0
var _walk_k := 0.0    ## 0 = standing breathing, 1 = walking
var _speed := 0.0
var _frozen := false
var _flinch := 0.0    ## s left of a hit's jolt
var _step_n := 0
var _feet_pts: Array = []   ## [node, PackedVector3Array]: the lowest points of shins and feet (feet on the floor)
var _fist_pts: Array = []   ## [node, PackedVector3Array]: points all over both forearms (the slam fit)
var _clock := 0.0
var _swing: PackedVector3Array = []  ## F1310: where the swinging fist went in its blow (world points), for fist_passed
const SWING_FROM := 0.9   ## s into a haymaker: the fist's path is kept from here...
const SWING_TO := 1.5     ## ...to here (the blow lands at 1.15)
const FIST_TOUCH := 0.75  ## m: a fist point this close to the dwarf's middle line hits him


## The rig of a Forge Golem model (the holder MonsterModel.build made), or null when its parts aren't all there.
static func make_golem(model: Node3D) -> GolemRig:
	var root: Node3D = model.get_meta("forged_root", null)
	if root == null:
		return null
	var rig := GolemRig.new()
	rig.forged = root
	for k in PARTS:
		var n := root.find_child(PARTS[k], true, false) as Node3D
		if n == null:
			return null
		rig.p[k] = n
	rig._build()
	var ticker := GolemTicker.new()
	ticker.rig = rig
	ticker.name = "GolemTicker"
	root.add_child(ticker)
	return rig


## Hips at the leg hinges' height; the body hangs from them, the head and arms from the body (like the page).
func _build() -> void:
	var top: Node3D = p.leg_l.get_parent()
	hips = Node3D.new()
	hips.name = "hips"
	top.add_child(hips)
	hips.position = Vector3(0.0, p.leg_l.position.y, 0.0)
	hip_y = hips.position.y
	leg_base = p.leg_l.position.y
	p.body.reparent(hips, true)
	for k in ["head", "arm_l", "arm_r"]:
		(p[k] as Node3D).reparent(p.body, true)
	for k in ["head", "arm_l", "arm_r", "fore_l", "fore_r", "leg_l", "leg_r", "shin_l", "shin_r", "foot_l", "foot_r"]:
		(p[k] as Node3D).set_meta("rest", (p[k] as Node3D).quaternion)
	_feet_pts = [[p.shin_l, _low_points(p.shin_l)], [p.shin_r, _low_points(p.shin_r)], [p.foot_l, _low_points(p.foot_l)], [p.foot_r, _low_points(p.foot_r)]]
	_fist_pts = [[p.fore_l, _some_points(p.fore_l, 400)], [p.fore_r, _some_points(p.fore_r, 400)]]
	_make_moves()
	_last = full({})
	_from = _last
	pose(_last)


## Up to 60 of a part's lowest corners (its own space): the points that can touch the floor.
static func _low_points(n: Node3D) -> PackedVector3Array:
	var mi := n as MeshInstance3D
	var out := PackedVector3Array()
	if mi == null or mi.mesh == null:
		return out
	var faces := mi.mesh.get_faces()
	var lo := INF
	for v in faces:
		lo = minf(lo, v.y)
	var seen := {}
	for v in faces:
		if v.y < lo + 0.12 and not seen.has(v):
			seen[v] = true
			out.append(v)
	var keep := PackedVector3Array()
	var every := maxi(1, out.size() / 60)
	for i in range(0, out.size(), every):
		keep.append(out[i])
	return keep


## About `most` points spread over a part (its own space).
static func _some_points(n: Node3D, most: int) -> PackedVector3Array:
	var mi := n as MeshInstance3D
	var out := PackedVector3Array()
	if mi == null or mi.mesh == null:
		return out
	var faces := mi.mesh.get_faces()
	var every := maxi(1, faces.size() / most)
	for i in range(0, faces.size(), every):
		out.append(faces[i])
	return out


static func full(pose_in: Dictionary) -> Dictionary:
	var o := {}
	for f in FIELDS:
		o[f] = float(pose_in.get(f, 0.0))
	return o


static func with(base: Dictionary, more: Dictionary) -> Dictionary:
	var o := base.duplicate()
	o.merge(more, true)
	return o


## The same pose for the other side (the left haymaker from the right one).
static func mirror(q: Dictionary) -> Dictionary:
	return {dip = q.dip, bx = q.bx, by = -q.by, bz = -q.bz, hx = q.hx, hy = -q.hy, Lx = q.Rx, Ly = -q.Ry, Lz = -q.Rz,
		Rx = q.Lx, Ry = -q.Ly, Rz = -q.Lz, Le = q.Re, Re = q.Le, Lt = -q.Rt, Rt = -q.Lt, llx = q.lrx, lrx = q.llx, lk = q.rk, rk = q.lk}


static func mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var o := {}
	for f in FIELDS:
		o[f] = lerpf(a[f], b[f], k)
	return o


static func ease_k(kind: String, t: float) -> float:
	match kind:
		"in":
			return t * t * t
		"out":
			return 1.0 - pow(1.0 - t, 3.0)
		"lin":
			return t
	return 4.0 * t * t * t if t < 0.5 else 1.0 - pow(-2.0 * t + 2.0, 3.0) / 2.0


func _make_moves() -> void:
	var hay := [[0.0, {}, "io"], [0.75, HAY_UP, "io"], [0.95, with(HAY_UP, {Rz = 2.02, Ry = 0.62, Re = -1.18, by = 0.46}), "io"],
		[1.05, with(HAY_UP, {by = 0.05, bx = 0.06, Rz = 1.2, Ry = 0.2, Rx = -0.6, Re = -0.6, Rt = 0.2, dip = 0.09}), "in"],
		[1.15, HAY_HIT, "lin"], [1.45, with(HAY_HIT, {by = -0.52, Rz = -0.36, Ry = -0.38, Re = -0.35}), "out"],
		[1.9, with(HAY_HIT, {by = -0.45, Re = -0.4}), "io"], [2.7, {}, "io"]]
	var slam := [[0.0, {}, "io"], [1.5, SLAM_UP, "io"], [1.95, with(SLAM_UP, {Rx = -3.0, Lx = -3.0, bx = -0.24, hx = -0.26}), "io"],
		[2.2, SLAM_HIT, "in"], [3.1, SLAM_HIT, "lin"],
		[3.7, {Rx = -0.7, Lx = -0.7, Rz = 0.25, Lz = -0.25, Re = -0.5, Le = -0.5, bx = 0.25, dip = 0.12, llx = -0.15, lrx = -0.15, lk = 0.2, rk = 0.2}, "out"],
		[4.7, {}, "io"]]
	# F1308 (owner, Dec 9: "his death animation is horrible, he bends forward; he should fall back, then turn into his
	# stone"): a stagger, his knees buckle, and he topples onto his back with his arms flung out.
	var fall := [[0.0, {}, "io"], [0.35, {dip = 0.06, bx = 0.1, hx = 0.15, lk = 0.15, rk = 0.15, Lx = -0.2, Rx = -0.2}, "out"],
		[0.9, {dip = 0.45, bx = -0.35, hx = -0.25, llx = -0.55, lrx = -0.5, lk = 0.85, rk = 0.8, Lx = 0.35, Rx = 0.3, Lz = -0.45, Rz = 0.45, Le = -0.3, Re = -0.3}, "in"],
		[FALL_TIME, {dip = 0.9, bx = -1.15, hx = -0.35, llx = -1.05, lrx = -0.95, lk = 0.55, rk = 0.5, Lx = 0.7, Rx = 0.65, Lz = -1.0, Rz = 1.0, Le = -0.2, Re = -0.25}, "out"]]
	var slump := [[0.0, {}, "io"], [0.7, SLUMP, "out"]]
	var stand := [[0.0, {}, "io"], [1.1, {}, "io"]]
	moves = {fg_hay_r = _keys(hay, false), fg_hay_l = _keys(hay, true), fg_slam = _keys(slam, false), fall = _keys(fall, false),
		slump = _keys(slump, false), stand = _keys(stand, false)}
	# The slam's fit (page: solveKeys): sink his body in the hit pose until the fists just reach into the floor.
	for k in moves.fg_slam:
		if k[1].has("fit"):
			pose(k[1])
			k[1].dip += _lowest(_fist_pts) - SLAM_FIT
			k[1].erase("fit")
	pose(full({}))


func _keys(src: Array, mirrored: bool) -> Array:
	var out := []
	for k in src:
		var q := full(k[1])
		if mirrored:
			q = mirror(q)
		if k[1] == SLAM_HIT:
			q.fit = true
		out.append([float(k[0]), q, String(k[2])])
	return out


# ------------------------------------------------------------------ CreatureRig's calls (from Monster)

func lie() -> void:
	pass  # (he never lies in pieces: he stands dormant until you come near)


func rise() -> void:
	pass


func rise_time() -> float:
	return 0.0


func stands_dazed() -> bool:
	return false  # (a stun: knock_down -> he slumps, get_up -> he straightens)


## A blow whose hit lands `tell` seconds from now: the move plays at the speed that brings its impact there.
func attack(clip: String, tell: float, _red := false, _again := false) -> void:
	if dead or knocked_down or not moves.has(clip):
		return
	var hit_at: float = GOLEM_IMPACT.get(clip, 1.0)
	_play(clip, clampf(hit_at / maxf(0.05, tell), 0.6, 1.8))
	_swing = PackedVector3Array()
	_busy = hit_at / _rate + 0.4
	_busy_kind = "attack"


## Hit: a short jolt back (on top of whatever he does; it never stops a blow).
func hit() -> void:
	if not dead:
		_flinch = 0.25


func die() -> float:
	dead = true
	knocked_down = false
	_play("fall", 1.0)
	return FALL_TIME


func knock_down() -> void:
	if dead or knocked_down:
		return
	knocked_down = true
	_play("slump", 1.0)
	_busy_kind = "hit"


func get_up() -> void:
	if dead or not knocked_down:
		return
	knocked_down = false
	_play("stand", 1.0)
	_busy = 1.1
	_busy_kind = "rise"


func daze() -> void:
	knock_down()


func undaze() -> void:
	get_up()


## Every frame from Monster: how fast he goes (his walk), and a hit's freeze-blink. The moving is done in tick().
func step(delta: float, speed: float, _run: float, _alert: bool, frozen: bool) -> void:
	_speed = speed
	_frozen = frozen
	if _busy > 0.0:
		_busy -= delta
		if _busy <= 0.0 and _busy_kind != "hit":
			_busy_kind = ""


func _play(name: String, rate: float) -> void:
	_mv = name
	_mt = 0.0
	_rate = rate
	_from = _last.duplicate()


# ------------------------------------------------------------------ every frame (GolemTicker)

func tick(delta: float) -> void:
	if forged == null or not is_instance_valid(forged):
		return
	if _frozen and not dead:
		return
	_clock += delta
	var q: Dictionary
	_walk_k = move_toward(_walk_k, 1.0 if _speed > 0.15 and not dead and not knocked_down else 0.0, delta * 3.0)
	if _walk_k > 0.0:
		_walk_t += delta * clampf(_speed / WALK_SPEED, 0.5, 2.2) * _walk_k
	var base := mix(idle_pose(_clock), walk_pose(_walk_t), _walk_k)
	if _mv != "":
		_mt += delta * _rate
		var keys: Array = moves[_mv]
		q = sample(keys, _mt, _from)
		if _mt >= float(keys[-1][0]):
			if _mv in ["slump", "fall"]:
				q = keys[-1][1]
				_mt = float(keys[-1][0])  # (hold the slump until he gets up; the fall for good)
			else:
				_mv = ""
				_from = q
				_mt = 0.0
	else:
		q = base
		if _from.size() > 0:  # (blend out of the last move into breathing or walking)
			_mt += delta
			q = mix(_from, base, ease_k("io", clampf(_mt / 0.5, 0.0, 1.0)))
			if _mt >= 0.5:
				_from = {}
	if _flinch > 0.0:
		_flinch -= delta
		var j := sin(clampf(_flinch / 0.25, 0.0, 1.0) * PI)
		q = q.duplicate()
		q.bx -= 0.07 * j
		q.hx -= 0.12 * j
		q.dip += 0.03 * j
	_last = q
	pose(q)
	_feet_on_floor(_walk_k > 0.0 and _mv == "")
	if _mv in ["fg_hay_r", "fg_hay_l"] and _mt >= SWING_FROM and _mt <= SWING_TO:
		_keep_swing(p.fore_r if _mv == "fg_hay_r" else p.fore_l)
	_footsteps()


## A key list at time t (the first key blends from `from`, the pose shown when the move started).
static func sample(keys: Array, t: float, from: Dictionary) -> Dictionary:
	var i := 1
	while i < keys.size() - 1 and t > float(keys[i][0]):
		i += 1
	var a: Dictionary = from if i == 1 and from.size() > 0 else keys[i - 1][1]
	var b: Dictionary = keys[i][1]
	var t0 := float(keys[i - 1][0])
	var t1 := float(keys[i][0])
	return mix(a, b, ease_k(String(keys[i][2]), clampf((t - t0) / maxf(0.001, t1 - t0), 0.0, 1.0)))


## Standing: slow breathing (3.4 s), the arms swaying a little out of step.
static func idle_pose(t: float) -> Dictionary:
	var s := sin(t * TAU / 3.4)
	var c := sin(t * TAU / 3.4 + 1.2)
	return full({dip = 0.018 * s, bx = 0.02 * s, Lz = -0.04 - 0.03 * s, Rz = 0.04 + 0.03 * s, Lx = 0.03 * c, Rx = -0.03 * c,
		Le = -0.12 - 0.03 * c, Re = -0.12 + 0.03 * c, lk = 0.03, rk = 0.03, hx = 0.03 * c, hy = 0.04 * sin(t * 0.7)})


## The heavy walk (owner, Dec 9: "no knee at all" -> the knee bends as the foot lifts and swings forward, the leg
## straightens and plants, the body drops onto it and sways over the standing leg).
static func walk_pose(t: float) -> Dictionary:
	var ph := t * TAU / WALK_T
	var s := sin(ph)
	var l := _leg(ph)
	var r := _leg(ph + PI)
	var land := pow(maxf(0.0, cos(2.0 * ph - PI - 0.3)), 6.0)
	return full({llx = l.x, lrx = r.x, lk = l.y, rk = r.y, dip = 0.84 * (1.0 - cos(0.34 * s)) + 0.035 * land,
		bz = 0.075 * sin(ph + PI / 2.0), by = 0.07 * s, bx = 0.05, Lx = 0.26 * s, Rx = -0.26 * s,
		Le = -0.3 - 0.18 * maxf(0.0, -s), Re = -0.3 - 0.18 * maxf(0.0, s), Lz = -0.08, Rz = 0.08, hy = -0.05 * s})


static func _leg(f: float) -> Vector2:
	var s := sin(f)
	var c := cos(f)
	return Vector2(-0.36 * s, 0.08 + 1.05 * pow(maxf(0.0, c), 1.6) * (1.0 if s < 0.6 else maxf(0.0, 1.0 - (s - 0.6) * 3.0)))


## Puts pose q on the parts (the page's pose()).
func pose(q: Dictionary) -> void:
	hips.position.y = hip_y - float(q.dip)
	p.leg_l.position.y = leg_base
	p.leg_r.position.y = leg_base
	hips.quaternion = Basis.from_euler(Vector3(q.bx, q.by, q.bz), EULER_ORDER_YXZ).get_rotation_quaternion()
	_turn(p.head, Basis.from_euler(Vector3(q.hx, q.hy, 0.0), EULER_ORDER_YXZ).get_rotation_quaternion())
	_turn(p.arm_l, _arm(q.Lx, q.Ly, q.Lz))
	_turn(p.arm_r, _arm(q.Rx, q.Ry, q.Rz))
	var kl := maxf(0.0, q.lk)
	var kr := maxf(0.0, q.rk)
	_turn(p.leg_l, Quaternion(Vector3.RIGHT, q.llx))
	_turn(p.leg_r, Quaternion(Vector3.RIGHT, q.lrx))
	_turn(p.shin_l, Quaternion(Vector3.RIGHT, kl))
	_turn(p.shin_r, Quaternion(Vector3.RIGHT, kr))
	_turn(p.foot_l, Quaternion(Vector3.RIGHT, -(q.llx + kl)))  # (each foot stays flat to the floor)
	_turn(p.foot_r, Quaternion(Vector3.RIGHT, -(q.lrx + kr)))
	_turn(p.fore_l, Quaternion(Vector3.RIGHT, minf(0.05, q.Le)) * Quaternion(Vector3.UP, q.Lt))
	_turn(p.fore_r, Quaternion(Vector3.RIGHT, minf(0.05, q.Re)) * Quaternion(Vector3.UP, q.Rt))


static func _arm(x: float, y: float, z: float) -> Quaternion:
	return Quaternion(Vector3.UP, y) * Quaternion(Vector3.BACK, z) * Quaternion(Vector3.RIGHT, x)


static func _turn(n: Node3D, q: Quaternion) -> void:
	n.quaternion = q * (n.get_meta("rest") as Quaternion)


## F1310: a few points of the swinging forearm's far half (the fist), in the world, added to this blow's path.
func _keep_swing(fore: Node3D) -> void:
	var pts: PackedVector3Array = _fist_pts[1 if fore == p.fore_r else 0][1]
	var xf := fore.global_transform
	var every := maxi(1, pts.size() / 40)
	for i in range(0, pts.size(), every):
		if pts[i].length() > 0.35:  # (the far half: the fist, not the elbow)
			_swing.append(xf * pts[i])


## F1310 (owner, Dec 9: "even though I dodged, it doesn't register a hit, but then it sends me flying"): did this
## haymaker's fist really pass through a dwarf standing at `feet`? (within FIST_TOUCH of his middle line, between his
## feet and the top of his head)
func fist_passed(feet: Vector3, tall := 1.5) -> bool:
	for w in _swing:
		if w.y > feet.y - 0.2 and w.y < feet.y + tall + 0.2 and Vector2(w.x - feet.x, w.z - feet.z).length() < FIST_TOUCH:
			return true
	return false


## The lowest of these points, in the model's own space (above or below its floor, y 0).
func _lowest(sets: Array) -> float:
	var lo := INF
	var inv := forged.global_transform.affine_inverse()
	for s in sets:
		var xf: Transform3D = inv * (s[0] as Node3D).global_transform
		for v: Vector3 in s[1]:
			lo = minf(lo, (xf * v).y)
	return lo


## The page's feetOnFloor: the long feet tip at toe or heel as the legs swing, so lift him until the lowest point is
## on the floor (walking: also never floating).
func _feet_on_floor(walking: bool) -> void:
	var lo := _lowest(_feet_pts)
	if lo < 0.0 or walking:
		hips.position.y -= lo
		p.leg_l.position.y -= lo
		p.leg_r.position.y -= lo


## A heavy thud and a puff of dust at each footfall (page: one step every half cycle).
func _footsteps() -> void:
	if _walk_k < 0.5 or dead:
		return
	var n := int(floor(_walk_t / (WALK_T * 0.5) + 0.5))
	if n <= _step_n:
		return
	_step_n = n
	var leg: Node3D = p.leg_l if n % 2 == 1 else p.leg_r
	var at := leg.global_position
	at.y = forged.global_position.y
	Sfx.play("thud", at, -6.0, randf_range(0.5, 0.6), 30.0)
	var parent := forged.get_parent()
	if parent and parent.is_inside_tree():
		Fx.dust(parent.get_parent() if parent.get_parent() else parent, at + Vector3.UP * 0.1, Color(0.55, 0.47, 0.38), 3, 0.5, Vector3(0.3, 0.05, 0.3))


## Drives the golem's moves every frame (it lives in his model, so it stops with it).
class GolemTicker extends Node:
	var rig: GolemRig

	func _process(delta: float) -> void:
		if rig:
			rig.tick(delta)
