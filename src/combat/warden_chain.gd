class_name WardenChain
extends Node3D
## The Chain Warden's chain and hook (F1305): a long chain of iron links held in his right hand
## (tools/asset_forge/builds/chain_warden_hook.py: chain_warden_link.glb + chain_warden_hook.glb), in the style of the
## crusher chains (owner loved them). Only looks: the blows themselves are judged by MonsterManager like any other.
## Every computer drives its own copy from the same messages (ChainWardenRig.attack, MonsterManager.throw_bolt and
## _ev_hook_drag), so everyone sees the same whirl, sweep, throw and drag.
##
## A small state machine of its own (an enum, not state nodes: five simple states, each only sets where the chain's end
## goes; the Warden's brain stays the usual Monster):
##   HANG    swings loose from his hand (a rope of points that falls and sways: verlet)
##   WHIRL   the wind-up: the hook whirls round over his hand, faster and glowing hotter, with a whirring sound
##   SWEEP   his 1-2 (F1315): the chain sweeps low round him, right to left, flies on round behind him (~185°),
##           then straight back left to right (combo_angle: the same path the hit check uses)
##   FLY     the throw: the hook flies after the thrown bolt (RuneBolt look "hook"), the chain paying out behind it
##   HOOKED  it caught a dwarf: the hook sits in his chest while he is dragged in
## When a state ends the chain reels back in to its hanging length.

enum State { HANG, WHIRL, SWEEP, FLY, HOOKED }

const LINK := "res://assets/models/monsters/chain_warden_link.glb"
const HOOK := "res://assets/models/monsters/chain_warden_hook.glb"
const POINTS := 18  ## the rope's points (the links are laid along it)
const HANG_LEN := 0.42  ## m of chain hanging from his hand (his fist is ~46 cm up: the hook dangles just over the floor)
const SPACING := 0.074  ## m from one link's middle to the next (11 cm long oval links, hooked through each other)
const MAX_LINKS := 220  ## (11 m: more than his longest throw)
const REEL := 14.0  ## m/s the chain reels back in after a sweep or a throw
const WHIRL_R := 0.5  ## m, the whirl's circle round over his hand
const WHIRL_UP := 0.4  ## m over his hand
const WHIRL_SPIN := 13.0  ## rad/s the hook whirls round
const COMBO_R := 3.2  ## m from his middle: the 1-2's reach (the page's 3.8 m of chain from his hand)
const COMBO_HIGH := 0.35  ## m over his feet at its end: knee height (jump it; owner Dec 10)
const COMBO_END := 2.55  ## s after the 1-2 starts: swing 2's follow-through is done
const COMBO_TURN := 1.55  ## s: the chain is round behind him, swing 1 turns into swing 2
const COMBO_STRIKES := [1.0, 2.0]  ## s: the chain passes straight in front of him (the page's strikes)
## The 1-2's path (journey/3d/chain_warden: swR + swL in one go): [s, degrees from straight ahead (+ = his left),
## ease into it]. Wind-up out to his right, speeding up through the front (strike 1), slowing as it flies round behind
## him on his left (185°), then the same back the other way (strike 2) round behind him on his right.
const COMBO_KEYS := [[0.0, -70.0, ""], [0.75, -115.0, "io"], [1.0, 0.0, "in"], [1.55, 185.0, "out"],
	[2.0, 0.0, "in"], [2.55, -185.0, "out"]]
const GLOW := Color(1.0, 0.42, 0.1)  ## the hook's heat in the wind-up
const GRAVITY := 9.8
const SETTLE := 3.5  ## 1/s: a heavy iron chain hanging still eases back to straight down (owner Dec 9: "his chain is
                     ## swinging around everywhere, even when he's not attacking")
const TAUT_SAG := 0.02  ## m the chain sags in its middle while it drags a dwarf (owner Dec 9: "not flimsy": it's tense)
const FLY_SAG := 0.12  ## m it sags while the thrown hook flies (it trails straight behind it)
const FLOOR_UP := 0.03  ## m over his feet: the lowest a hanging link goes (it lies on the floor, never in it)
const COIL_TURNS := 4.0  ## loops of chain wrapped round his right forearm (owner Dec 9: "no chain around his arm")
const COIL_R := 0.042  ## m from the forearm's middle (round his sleeve and skin)
const COIL_FROM := 0.12  ## share of the forearm (elbow 0 -> wrist 1) where the loops start
const COIL_TO := 0.8

var state := State.HANG
var hand: Node3D  ## his right hand (DwarfRig.grip): the chain's start
var warden: Node3D  ## his body (facing, height)
var tip := Vector3.ZERO  ## where the hook is now (for tests)
var turns := 0  ## whirrs so far (one each half turn: tests count them)
var _pts := PackedVector3Array()
var _old := PackedVector3Array()
var _len := HANG_LEN  ## the chain's length now
var _t := 0.0  ## s in this state
var _for := 0.0  ## s this state lasts (0 = until told)
var _bolt: WeakRef
var _target: WeakRef
var _ang := 0.0
var _glow := 0.0
var _glow_color := GLOW
var _mm: MultiMeshInstance3D
var _hook: Node3D
var _light: OmniLight3D
var _overlay: StandardMaterial3D
var _laid := false  ## laid out from where his hand really is (it moves into place after setup)


func setup(grip: Node3D, body: Node3D) -> void:
	hand = grip
	warden = body
	top_level = true  # (the rope's points are in the world)
	_build()
	_pts.resize(POINTS)
	_old.resize(POINTS)
	_lay_straight(_hand_at())
	_laid = false  # (his hand isn't posed yet: laid again on the first frame)


## The chain hanging still, straight down from `start` (at the start, and when he is moved far at once).
func _lay_straight(start: Vector3) -> void:
	_len = HANG_LEN
	for i in POINTS:
		_pts[i] = start + Vector3.DOWN * HANG_LEN * i / float(POINTS - 1)
		_old[i] = _pts[i]
	tip = _pts[POINTS - 1]
	_laid = true


func _build() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _first_mesh(LINK)
	mm.instance_count = MAX_LINKS
	mm.visible_instance_count = 0
	_mm = MultiMeshInstance3D.new()
	_mm.name = "Links"
	_mm.multimesh = mm
	_mm.extra_cull_margin = 12.0  # (its links move every frame: never culled by an old box)
	add_child(_mm)
	var ps := load(HOOK) as PackedScene
	_hook = ps.instantiate() as Node3D if ps != null else Node3D.new()
	_hook.name = "Hook"
	add_child(_hook)
	_overlay = StandardMaterial3D.new()
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_overlay.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_overlay.albedo_color = Color(0, 0, 0, 0)
	for mi: MeshInstance3D in _hook.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = _overlay
	_light = OmniLight3D.new()
	_light.light_color = GLOW
	_light.light_energy = 0.0
	_light.omni_range = 3.0
	_light.shadow_enabled = false
	_hook.add_child(_light)


static func _first_mesh(path: String) -> Mesh:
	var ps := load(path) as PackedScene
	if ps == null:
		return BoxMesh.new()
	var n := ps.instantiate()
	var found := n.find_children("*", "MeshInstance3D", true, false)
	var mesh: Mesh = (found[0] as MeshInstance3D).mesh if not found.is_empty() else BoxMesh.new()
	n.free()
	return mesh


# ------------------------------------------------------------------ orders (ChainWardenRig, MonsterManager)

## The wind-up: the hook whirls over his hand for `seconds`, glowing hotter (`color`: ember for a blow).
func whirl(seconds: float, color := GLOW) -> void:
	_enter(State.WHIRL, seconds)
	_glow_color = color


## His 1-2 (F1315): the chain sweeps low round him along combo_angle, then reels back in.
func combo() -> void:
	_enter(State.SWEEP, COMBO_END + 0.15)


## Where the 1-2's chain end is `t` s after it started: radians from straight ahead (+ = his left). Every computer
## shows it from this, and MonsterManager's hit check uses the same path (it hits when it passes your feet).
static func combo_angle(t: float) -> float:
	var k0: Array = COMBO_KEYS[0]
	if t <= float(k0[0]):
		return deg_to_rad(float(k0[1]))
	for i in range(1, COMBO_KEYS.size()):
		var a: Array = COMBO_KEYS[i - 1]
		var b: Array = COMBO_KEYS[i]
		if t <= float(b[0]):
			var k := (t - float(a[0])) / maxf(0.001, float(b[0]) - float(a[0]))
			match String(b[2]):
				"in": k = k * k  # (speeding up into the strike)
				"out": k = 1.0 - (1.0 - k) * (1.0 - k)  # (slowing after it)
				"io": k = k * k * (3.0 - 2.0 * k)
			return deg_to_rad(lerpf(float(a[1]), float(b[1]), k))
	return deg_to_rad(float(COMBO_KEYS[-1][1]))


## How far out the 1-2's chain reaches `t` s after it started (it pays out in the wind-up).
static func combo_reach(t: float) -> float:
	var k := clampf(t / 0.6, 0.0, 1.0)
	return lerpf(0.9, COMBO_R, k * k * (3.0 - 2.0 * k))


## The throw: the hook follows the flying bolt until it is gone (hit, wall or out of reach).
func fly(bolt: Node3D) -> void:
	_enter(State.FLY, 0.0)
	_bolt = weakref(bolt)


## It caught `who`: the hook sits in his chest for `seconds` while he is dragged in.
func hooked(who: Node3D, seconds: float) -> void:
	_enter(State.HOOKED, seconds)
	_target = weakref(who)


## Back to hanging loose (the chain reels in).
func hang() -> void:
	_enter(State.HANG, 0.0)


func _enter(s: State, seconds: float) -> void:
	state = s
	_t = 0.0
	_for = seconds


# ------------------------------------------------------------------ every frame

func _process(delta: float) -> void:
	if hand == null or not is_instance_valid(hand) or not hand.is_inside_tree():
		return
	delta = minf(delta, 0.05)
	_t += delta
	if _for > 0.0 and _t >= _for:
		hang()
	var start := _hand_at()
	if not _laid or start.distance_to(_pts[0]) > 2.0:
		_lay_straight(start)  # (his hand found its place, or he was put somewhere new)
	var end_at: Variant = _driven_end(start, delta)
	var want := HANG_LEN
	if end_at != null:
		want = maxf(HANG_LEN * 0.8, start.distance_to(end_at) * 1.02)
		_len = want if want > _len else move_toward(_len, want, REEL * delta)
	else:
		_len = move_toward(_len, HANG_LEN, REEL * delta)
	_rope(delta, start, end_at)
	match state:
		State.HOOKED:
			_pull_straight(start, end_at, TAUT_SAG, 0.008)
		State.FLY:
			_pull_straight(start, end_at, FLY_SAG, 0.0)
		State.HANG:
			_settle(start, delta)
	_glow = move_toward(_glow, 1.0 if state == State.WHIRL else 0.0, delta * (1.0 / maxf(0.2, _for) if state == State.WHIRL else 3.0))
	var g := _glow * _glow
	_overlay.albedo_color = Color(_glow_color.r, _glow_color.g, _glow_color.b, 0.9 * g)
	_light.light_color = _glow_color
	_light.light_energy = 2.2 * g
	_lay_links()


## Where the chain's end is held in this state, or null when it hangs free.
func _driven_end(start: Vector3, delta: float) -> Variant:
	match state:
		State.WHIRL:
			var spin := WHIRL_SPIN * clampf(0.45 + _t / maxf(0.2, _for), 0.45, 1.2)  # (it speeds up)
			var before := floori(_ang / PI)
			_ang += spin * delta
			if floori(_ang / PI) != before:  # (a whirr each half turn)
				turns += 1
				Sfx.play("swing_light", start, -6.0, 0.75 + 0.5 * clampf(_t / maxf(0.2, _for), 0.0, 1.0))  # the whirr
			return start + Vector3.UP * WHIRL_UP + Vector3(cos(_ang), 0.0, sin(_ang)) * WHIRL_R
		State.SWEEP:
			var fwd := _forward()
			var mid := warden.global_position if is_instance_valid(warden) else start
			return mid + Vector3.UP * COMBO_HIGH + fwd.rotated(Vector3.UP, combo_angle(_t)) * combo_reach(_t)
		State.FLY:
			var b: Node3D = _bolt.get_ref() as Node3D if _bolt != null else null
			if b == null or not b.is_inside_tree() or b.get("_done") == true:
				hang()
				return null
			return b.global_position
		State.HOOKED:
			var who: Node3D = _target.get_ref() as Node3D if _target != null else null
			if who == null or not who.is_inside_tree():
				hang()
				return null
			return who.global_position + Vector3.UP * 1.0
	return null


func _forward() -> Vector3:
	var f := -warden.global_basis.z if is_instance_valid(warden) else Vector3.FORWARD
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


## The rope: every point falls and keeps its swing (verlet), then the points are pulled back to their spacing; the
## first sits in his hand, the last on `end_at` when the chain is held there.
func _rope(delta: float, start: Vector3, end_at: Variant) -> void:
	var seg := _len / float(POINTS - 1)
	var g := Vector3.DOWN * GRAVITY * delta * delta
	for i in range(1, POINTS):
		var p := _pts[i]
		var v := (p - _old[i]) * 0.97
		_old[i] = p
		_pts[i] = p + v + g
	for _k in 8:
		_pts[0] = start
		if end_at != null:
			_pts[POINTS - 1] = end_at
		for i in POINTS - 1:
			var a := _pts[i]
			var b := _pts[i + 1]
			var d := b - a
			var l := d.length()
			if l < 0.0001:
				continue
			var fix := d * ((l - seg) / l)
			var a_free := i > 0
			var b_free := not (i + 1 == POINTS - 1 and end_at != null)
			if a_free and b_free:
				_pts[i] = a + fix * 0.5
				_pts[i + 1] = b - fix * 0.5
			elif b_free:
				_pts[i + 1] = b - fix
			elif a_free:
				_pts[i] = a + fix
	_pts[0] = start
	if end_at != null:
		_pts[POINTS - 1] = end_at
	tip = _pts[POINTS - 1]


## Held tight: every point on the straight line from his hand to the hook, a little sag in the middle and a
## tremble (the pull), and no swing kept for when it lets go.
func _pull_straight(start: Vector3, end_at: Variant, sag: float, tremble: float) -> void:
	if end_at == null:
		return
	var end: Vector3 = end_at
	var across := (end - start).cross(Vector3.UP)
	across = across.normalized() if across.length() > 0.001 else Vector3.RIGHT
	for i in POINTS:
		var f := i / float(POINTS - 1)
		var p := start.lerp(end, f) + Vector3.DOWN * sag * sin(PI * f)
		if tremble > 0.0 and i > 0 and i < POINTS - 1:
			p += across * tremble * sin(_t * 70.0 + i * 1.7) * sin(PI * f)
		_pts[i] = p
		_old[i] = p
	tip = _pts[POINTS - 1]


## Hanging: heavy iron swings a little, then eases back to straight down from his hand; never through the floor.
func _settle(start: Vector3, delta: float) -> void:
	var k := 1.0 - exp(-SETTLE * delta)
	var low := (warden.global_position.y if is_instance_valid(warden) else start.y - HANG_LEN) + FLOOR_UP
	for i in range(1, POINTS):
		var rest := start + Vector3.DOWN * _len * i / float(POINTS - 1)
		var p := _pts[i].lerp(rest, k)
		_old[i] = _old[i].lerp(p, k)  # (its swing calms down too)
		if p.y < low:
			p.y = low
			_old[i].y = low
		_pts[i] = p
	tip = _pts[POINTS - 1]


## A few loops of chain wrapped round his right forearm, from near the elbow to near the wrist (they move with the bone).
func coil_on(skeleton: Skeleton3D) -> void:
	var elbow := skeleton.find_bone("lowerarm_r")
	var wrist := skeleton.find_bone("hand_r")
	if elbow < 0 or wrist < 0:
		return
	var along := skeleton.get_bone_rest(wrist).origin  # (the wrist, in the forearm bone's own space)
	if along.length() < 0.0001:
		return
	var unit := 1.0 / maxf(0.0001, skeleton.global_basis.get_scale().x)  # (metres -> the bone's own units)
	if is_instance_valid(warden):
		unit *= warden.global_basis.get_scale().x
	var att := BoneAttachment3D.new()
	att.name = "ArmCoil"
	att.bone_name = "lowerarm_r"
	skeleton.add_child(att)
	var y := along.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	var length := along.length()
	var r := COIL_R * unit
	var step := SPACING * unit
	var pts: Array[Vector3] = []
	var a := 0.0
	var h := COIL_FROM * length
	var climb := (COIL_TO - COIL_FROM) * length / (COIL_TURNS * TAU)  # (along the arm per radian)
	while a < COIL_TURNS * TAU:
		pts.append(y * h + (x * cos(a) + z * sin(a)) * r)
		var da := step / sqrt(r * r + climb * climb)
		a += da
		h += climb * da
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mm.multimesh.mesh
	mm.instance_count = pts.size()
	for i in pts.size():
		var nxt: Vector3 = pts[i + 1] if i + 1 < pts.size() else pts[i] + (pts[i] - pts[i - 1])
		var b := _link_basis(nxt - pts[i], i % 2 == 1).scaled(Vector3.ONE * unit)
		mm.set_instance_transform(i, Transform3D(b, pts[i]))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Loops"
	mi.multimesh = mm
	att.add_child(mi)


## The links laid along the rope, SPACING apart, each turned a quarter round from the last (hooked through it), and
## the hook on the end, hanging on along the last bit of chain.
func _lay_links() -> void:
	var mm := _mm.multimesh
	var total := 0.0
	for i in POINTS - 1:
		total += _pts[i].distance_to(_pts[i + 1])
	var n := mini(MAX_LINKS, int(total / SPACING))
	var seg_i := 0
	var seg_from := 0.0  # (the length along the rope where segment seg_i starts)
	for k in n:
		var s := (k + 0.5) * SPACING
		while seg_i < POINTS - 2 and s > seg_from + _pts[seg_i].distance_to(_pts[seg_i + 1]):
			seg_from += _pts[seg_i].distance_to(_pts[seg_i + 1])
			seg_i += 1
		var a := _pts[seg_i]
		var b := _pts[seg_i + 1]
		var l := a.distance_to(b)
		var at := a.lerp(b, clampf((s - seg_from) / maxf(l, 0.0001), 0.0, 1.0))
		mm.set_instance_transform(k, Transform3D(_link_basis(b - a, k % 2 == 1), at))
	mm.visible_instance_count = n
	var last := _pts[POINTS - 1] - _pts[POINTS - 2]
	_hook.global_transform = Transform3D(_link_basis(-last, false), _pts[POINTS - 1])


## A link's turn: its long way (y) along the chain, every other one a quarter round about it.
static func _link_basis(along: Vector3, twist: bool) -> Basis:
	var y := along.normalized() if along.length() > 0.0001 else Vector3.DOWN
	var side := y.cross(Vector3.UP)
	if side.length() < 0.01:
		side = y.cross(Vector3.RIGHT)
	var x := side.normalized()
	var z := x.cross(y)
	var b := Basis(x, y, z)
	return b.rotated(y, PI / 2) if twist else b


func _hand_at() -> Vector3:
	return hand.global_position if is_instance_valid(hand) else global_position
