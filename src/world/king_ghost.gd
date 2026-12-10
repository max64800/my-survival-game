class_name KingGhost
extends Node3D
## F1131 (owner, Dec 10: docs/design/zone1-quest.md "F1131 owner's picks"): the Iron King's calm ghost. Beaten, the
## cursed king breaks apart; a few seconds later the host writes world_state.king_ghost and the group has the King's
## Key (GameAuthority.king_freed). Every computer's KingdomDoor makes one of these and it reads world_state alone:
##   following  he forms where he fell and floats after his leader (the dwarf who beat him; the nearest one if that
##              dwarf left), through rock: he's a ghost. Far behind (a Homing Stone, a long run) he fades out and
##              back in beside you.
##   home       the door opened: he floats to the door, waits while it rolls away, then walks in first and rests in
##              the hall behind it. A world loaded "home" shows him resting there.
## Looks only: no hit bubbles, nothing to fight. Each computer moves its own copy from the same synced players.

const CALM := Color(0.62, 0.82, 1.0)
const ALPHA := 0.5
const SPEED := 5.0  ## m/s, a calm float (a dwarf runs faster: he catches up when you stop)
const BEHIND := 2.6  ## m behind his leader
const TOO_FAR := 30.0  ## m: farther than this he fades out and back in beside you
const FADE := 1.2  ## s to fade in or out
const RISE := 2.5  ## s he takes to form where he fell
const LIFT := 0.25  ## m he floats above the floor
## The door's frame (KingdomDoor: +z out into the start hall, -z behind the door, into the rock / the Great Hall).
const DOOR_FRONT := Vector3(0.0, 0.0, 3.5)
const DOOR_IN := Vector3(0.0, 1.2, -1.0)  ## the doorway (on top of the door's steps): he walks up and through it...
const REST := Vector3(0.0, CaveMaker.GH_Y, -14.0)  ## ...to his rest in the Great Hall behind the door

var door: KingdomDoor
var king: IronKing
var state := ""
var _mat: StandardMaterial3D
var _alpha := 0.0
var _fade_to := 1.0
var _fade_speed := 1.0 / RISE
var _jump := false  ## fading out to come back beside his leader


func _ready() -> void:
	top_level = true
	visible = false
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(CALM, 0.0)
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	_mat.emission_enabled = true
	_mat.emission = CALM
	_mat.emission_energy_multiplier = 0.9
	_mat.rim_enabled = true
	_mat.rim = 1.0
	_mat.roughness = 1.0
	var glow := OmniLight3D.new()
	glow.light_color = CALM
	glow.light_energy = 1.2
	glow.omni_range = 5.0
	glow.position = Vector3.UP * 2.0
	add_child(glow)


func _make_king() -> void:
	king = IronKing.new()
	king.set_meta("ghost_model", true)  # (DwarfModel then gives him no hit bubbles: nothing can hit him)
	king.twists = false
	add_child(king)
	_calm.call_deferred()


## His own body and crown, pale blue and see-through, no weapons (owner's pick). His look dresses a few frames late.
func _calm() -> void:
	if king == null or king.dm == null or king.dm.dwarf_rig == null:
		get_tree().create_timer(0.2).timeout.connect(_calm)
		return
	king.dm.dwarf_rig.grip.visible = false
	king.dm.dwarf_rig.shield_grip.visible = false
	for mi: MeshInstance3D in king.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for l: OmniLight3D in king.find_children("*", "OmniLight3D", true, false):
		l.visible = false  # (his fight glows)


func _process(delta: float) -> void:
	var auth := GameAuthority.instance
	if auth == null or door == null:
		return
	var g: Dictionary = auth.world_state.get("king_ghost", {})
	var now := String(g.get("state", ""))
	if now == "":
		return
	if state == "":
		_appear(g, now)
	state = now
	_fade(delta)
	if state == "following":
		_follow(auth, int(g.get("leader", 0)), delta)
	else:
		_go_home(delta)


func _appear(g: Dictionary, now: String) -> void:
	_make_king()
	visible = true
	if now == "home":
		global_position = door.to_global(REST) + Vector3.UP * LIFT
		var out := door.global_basis.z
		global_rotation.y = atan2(-out.x, -out.z)  # (facing out of the hall, at the door)
		_alpha = 1.0
		return
	var at: Array = g.get("at", [0.0, 0.0, 0.0])
	global_position = Vector3(at[0], at[1], at[2]) + Vector3.UP * LIFT
	_fade_speed = 1.0 / RISE  # (he forms slowly where he fell)


func _fade(delta: float) -> void:
	_alpha = move_toward(_alpha, _fade_to, delta * _fade_speed)
	_mat.albedo_color.a = _alpha * ALPHA
	_mat.emission_energy_multiplier = 0.9 * _alpha


## The dwarf he follows: the leader if still here, else the nearest one to him.
func _leader(auth: GameAuthority, peer: int) -> Node3D:
	var ps = auth.get_player(peer)
	if ps and ps.node:
		return ps.node
	var best: Node3D = null
	for pid in auth.players:
		var n: Node3D = auth.players[pid].node
		if n and (best == null or n.global_position.distance_to(global_position) < best.global_position.distance_to(global_position)):
			best = n
	return best


func _follow(auth: GameAuthority, peer: int, delta: float) -> void:
	var who := _leader(auth, peer)
	if who == null:
		return
	var back := (global_position - who.global_position) * Vector3(1, 0, 1)  # (he trails on the side he's on)
	var spot := who.global_position + (back.normalized() if back.length() > 0.01 else Vector3.BACK) * BEHIND + Vector3.UP * LIFT
	if _jump:
		if _alpha <= 0.0:  # faded out: back in beside you
			global_position = spot
			_jump = false
			_fade_to = 1.0
		return
	if global_position.distance_to(spot) > TOO_FAR and _alpha >= 1.0:
		_jump = true
		_fade_to = 0.0
		_fade_speed = 1.0 / FADE
		return
	_move_to(spot, delta, who.global_position)


## The door is open: to the door, wait while it rolls away, then in first, to his rest spot.
func _go_home(delta: float) -> void:
	_fade_to = 1.0
	_jump = false
	var front := door.to_global(DOOR_FRONT) + Vector3.UP * LIFT
	var rest := door.to_global(REST) + Vector3.UP * LIFT
	if not door.is_open() and global_position.distance_to(rest) > 1.0:
		_move_to(front, delta, door.global_position)
		return
	if door.to_local(global_position).z > DOOR_IN.z + 0.3:
		_move_to(door.to_global(DOOR_IN) + Vector3.UP * LIFT, delta, rest)
		return
	_move_to(rest, delta, rest + door.global_basis.z)


func _move_to(spot: Vector3, delta: float, look: Vector3) -> void:
	var to := spot - global_position
	var step := minf(to.length(), SPEED * delta)
	var moving := to.length() > 0.3
	if moving:
		global_position += to.normalized() * step
		look = global_position + to * Vector3(1, 0, 1)
	var flat := (look - global_position) * Vector3(1, 0, 1)
	if flat.length() > 0.05:
		global_rotation.y = lerp_angle(global_rotation.y, atan2(-flat.x, -flat.z), minf(1.0, delta * 4.0))
	if king and king.dm:
		king.walk(SPEED if moving else 0.0)


## Tests: how see-through he is now (0 = gone, 1 = fully formed).
func shown() -> float:
	return _alpha
