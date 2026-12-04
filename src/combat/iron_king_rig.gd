class_name IronKingRig
extends CreatureRig
## The Iron King in the real fight (F988 step 3, Cinderhold's Throne Hall; his moves: F981, IronKing). Only looks: the
## host's Monster brain (IronKingBrain, Monster._king_think) decides; every computer plays the same move orders
## (MonsterManager._ev_king -> IronKing.play). His Monster body is the capsule the host moves; his look (IronKing, set
## `top_level`) follows that body between blows, and the body follows HIM while a move carries him (the charge, the
## lunge, the Fade and Rush), so the two never drift apart.
##   Throne:  he sits on his iron throne like a statue, stock still (owner Dec 4), until someone comes within 12 m.
##   Wake:    a creak, the two braziers by his throne light green, he stands up (STAND) and walks down the steps (DOWN).
##   Fight:   his own moves (IronKing.play), his weapon's real hit box hurts (MonsterManager._king_hit).
##   Beaten:  he staggers, then breaks into his ghost dots, which drift up and fade (no stone statue: he is a ghost).

## Where his throne seat is from his feet spot at the foot of the dais (the throne model's own numbers:
## tools/asset_forge/builds/iron_throne.py; make_cinderhold.py stands the throne SEAT_BACK m behind him).
const SEAT_BACK := 3.35  ## m behind him (along the way he faces) his seated feet spot is
const SEAT_UP := 1.22  ## m above the hall floor: the seat's top (1.70 m) less his seated hips (0.24 x 2)
const DAIS_UP := 0.75  ## m: the top step he stands on before he walks down
const STAND_FWD := 0.75  ## m in front of his seated spot he stands up to
const BRAZIER := Vector3(2.8, 1.25, 1.5)  ## each brazier's bowl: m to his side (+/-), up, and behind him
const STAND := 1.5  ## s he takes to rise off his throne
const DOWN := 1.7  ## s he takes to walk down the three steps
const WAKE := STAND + DOWN + 0.2  ## s from waking until he fights
const FOLLOW := 10.0  ## how quickly his look catches up with his body between blows
const DIE_STAGGER := 1.4  ## s he staggers before he breaks apart
const DIE_FADE := 3.0  ## s his ghost dots take to drift up and fade

var king: IronKing
var holder: Node3D
var braziers: Array[OmniLight3D] = []
var _wake := -1.0  ## s since he started waking (-1 = not waking)
var _stand_from := Vector3.ZERO
var _daze := 0.0  ## s until the dazed stagger plays again


## His Monster's model: an empty holder (the body turns it), with his look inside, free of it (top_level).
static func build_model() -> Node3D:
	var h := Node3D.new()
	h.name = "Model"
	h.set_meta("iron_king_model", true)
	h.set_meta("eye_mat", StandardMaterial3D.new())
	var k := IronKing.new()
	k.top_level = true
	h.add_child(k)
	return h


static func make(model: Node3D) -> IronKingRig:
	for c in model.get_children():
		if c is IronKing:
			var r := IronKingRig.new()
			r.king = c
			r.holder = model
			return r
	return null


## Where he sits: SEAT_BACK m behind the body (at the dais's foot), up on the seat.
static func seat_spot(foot: Vector3, yaw: float) -> Vector3:
	return foot - _fwd(yaw) * SEAT_BACK + Vector3.UP * SEAT_UP


static func _fwd(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


func waking() -> bool:
	return _wake >= 0.0


## On his throne: seated, still.
func lie() -> void:
	lying = true
	_wake = -1.0


func rise() -> void:
	if dead or not lying:
		return
	lying = false
	_wake = 0.0
	_busy = WAKE
	_busy_kind = "rise"
	if king == null or not king.is_inside_tree():
		return
	_stand_from = king.global_position
	var at := king.global_position + Vector3.UP * 2.0
	Sfx.play("open", at, 0.0, 0.45)  # (a long, deep iron creak)
	Sfx.play("ghost_notice", at, 3.0, 0.6)
	Fx.dust(holder.get_parent(), at, Color(0.55, 0.5, 0.42), 14, 0.6, Vector3(0.6, 0.5, 0.4))
	_light_braziers()


## The two braziers by his throne flare up green as he wakes (owner Dec 4). Their light goes out with him.
func _light_braziers() -> void:
	var yaw := holder.global_rotation.y
	var f := _fwd(yaw)
	var side := Vector3(-f.z, 0.0, f.x)
	for s in [-1.0, 1.0]:
		var l := OmniLight3D.new()
		l.light_color = IronKing.GLOW
		l.omni_range = 7.0
		l.light_energy = 0.0
		l.shadow_enabled = false
		holder.add_child(l)
		l.top_level = true
		l.global_position = holder.global_position - f * BRAZIER.z + side * BRAZIER.x * s + Vector3.UP * BRAZIER.y
		braziers.append(l)
		var t := l.create_tween()
		t.tween_property(l, "light_energy", 2.4, 0.5)
		Sfx.play("warn_ghost", l.global_position, -4.0, 0.7)
		Fx.dust(holder.get_parent(), l.global_position, IronKing.GLOW, 10, 0.35, Vector3(0.2, 0.2, 0.2))


func rise_time() -> float:
	return WAKE


## A flinch only between blows (a big king does not stop his swing for a scratch).
func hit() -> void:
	if dead or lying or waking() or king == null or king.busy > 0.0:
		return
	king.dm.react("hit")


## Dazed (his stun meter filled): he staggers on his feet (a boss is never knocked over), once his move is done.
func knock_down() -> void:
	if dead or knocked_down:
		return
	knocked_down = true
	_daze = 0.0


func get_up() -> void:
	knocked_down = false


## Beaten: he staggers, then breaks into his ghost dots, which drift up out of the hall and fade.
func die() -> float:
	dead = true
	return DIE_STAGGER + DIE_FADE


## Plays his end, then frees his Monster (called from Monster.die_visual).
func vanish(m: Monster) -> void:
	dead = true
	if king == null or not is_instance_valid(king) or not king.is_inside_tree():
		m.queue_free.call_deferred()
		return
	king.dm.react("stunned", DIE_STAGGER)
	king.walk(0.0)
	Sfx.play("ghost_boss_death", king.global_position + Vector3.UP * 2.0, 3.0, 0.8)
	var t := m.create_tween()
	t.tween_interval(DIE_STAGGER)
	t.tween_callback(func() -> void:
		if not is_instance_valid(king):
			return
		Sfx.play("ghost_notice", king.global_position + Vector3.UP, 4.0, 0.5)
		IronKingFade.play(king, king.global_position + Vector3.UP * 6.0, king.rotation.y, DIE_FADE, func() -> void:
			if is_instance_valid(king):
				king.visible = false))  # (gone: only his dots gather up there, and melt away)
	for l in braziers:
		t.parallel().tween_property(l, "light_energy", 0.0, DIE_STAGGER + DIE_FADE)
	t.tween_interval(DIE_FADE + 0.2)
	t.tween_callback(m.queue_free)


func step(delta: float, speed: float, _run: float, _alert: bool, frozen: bool) -> void:
	if dead or king == null or not is_instance_valid(king) or king.dm.dwarf_rig == null:
		return
	for l in braziers:  # (a little flicker, like fire)
		l.light_energy = 2.2 + 0.35 * sin(Time.get_ticks_msec() * 0.011 + l.position.x) * sin(Time.get_ticks_msec() * 0.004)
	var yaw := holder.global_rotation.y
	var foot := holder.global_position
	if lying:
		king.global_position = seat_spot(foot, yaw)
		king.rotation.y = yaw
		king.dm.set_sitting(true, 1.0)
		king.walk(0.0)
		return
	if _wake >= 0.0:
		_wake += delta
		_busy = maxf(0.0, _busy - delta)
		var stand_at := seat_spot(foot, yaw) + _fwd(yaw) * STAND_FWD + Vector3.UP * (DAIS_UP - SEAT_UP)
		king.rotation.y = yaw
		if _wake < STAND:  # he rises off the seat (slowly: a big old king)
			var k := smoothstep(0.2, STAND, _wake)
			king.dm.set_sitting(false, delta * 0.6)
			king.global_position = seat_spot(foot, yaw).lerp(stand_at, k)
			king.walk(0.0)
			return
		if _wake < STAND + DOWN:  # ...and walks down the steps to his body at the dais's foot
			var k := (_wake - STAND) / DOWN
			king.dm.set_sitting(false, delta)
			king.global_position = stand_at.lerp(foot, k)
			king.walk(stand_at.distance_to(foot) / DOWN)
			return
		_wake = -1.0
		_busy = 0.0
	king.dm.set_sitting(false, delta)
	if king.busy > 0.0 or is_instance_valid(king.fading):
		return  # (a move plays: it moves him itself, and the host's body follows him)
	if king.global_position.distance_to(foot) > 4.0:
		king.global_position = foot  # (a jump: put somewhere new)
	else:
		king.global_position = king.global_position.lerp(foot, minf(1.0, delta * FOLLOW))
	king.rotation.y = lerp_angle(king.rotation.y, yaw, minf(1.0, delta * 8.0))
	if knocked_down:
		_daze -= delta
		if _daze <= 0.0:
			king.dm.react("stunned", 1.1)
			_daze = 1.1
		king.walk(0.0)
		return
	king.walk(0.0 if frozen else speed)
