class_name KingsGuardRig
extends CreatureRig
## How a King's Guard moves in a fight (F985, owner Nov 30): the guard's own approved moves (KingsGuard.MOVES) on the
## dwarf's skeleton, like GhostRig does for the ghosts. Only looks: the host's Monster brain decides (it is a skeleton
## kind in Monsters.LIST, shape "kings_guard"), every computer plays this from what it sees and the host's events.
##   Statue:  he starts as old armour on display: stock still (his rig stops moving), until someone comes near.
##   Wake:    creak, dust shaken off his shoulders, a shudder, then he staggers loose and comes at you (RISE_TIME).
##   Fight:   his own swings and combos, the blow landing exactly when the host's attack lands (HIT_AT of the move).
##   Stunned: he falls over and lies there, then gets up, the player's own moves (F1205 🔁, owner Dec 8).
##   Beaten:  he falls the way the player falls when he dies (F1278), then lies still and turns to stone.

var dm: DwarfModel
var guard := 1
var _blocks := false  ## guard 1: his shield up while he comes at you (front_shield), down after each swing
var _wake := 0.0  ## s since he started waking (-1 = not waking)
var _daze := -1.0  ## s he has been dazed (-1 = not dazed). F1237 (owner, Dec 8: "he plays his hurt animation when I'm no
## longer hitting him"): the stagger clip played again every 1.1 s for the whole daze, so it looked like more hits.
## Now it plays once, then he only sways slowly (DAZE_SWAY) until he gets up.
const DAZE_SWAY := 0.07  ## radians he rocks side to side while dazed
var _base_y := 0.0
var _charging := 0.0  ## s his Shield Charge still runs (the Crucible Captain: shield up, leaning in, no swing)
var _lean := 0.0
var dust_puffs := 0  ## (the tests count them)
const SLOW := 1.35  ## his swings run this much slower than the player's own (so you can see them coming)
const SWORD_SLOW := 1.3  ## the sword guard's swings slower still (F1064, owner Dec 2: "way too fast")
## ...and the mace (1) and spear (4) guards' too (F1078, owner Dec 2: "way too fast", same as F1064)
const GUARD_SLOW := {1: SWORD_SLOW, 2: SWORD_SLOW, 4: SWORD_SLOW}
const SHUDDER := 0.9  ## s of creaking shudder before he moves
const DUST := Color(0.55, 0.5, 0.42)


static func make(model: Node3D) -> KingsGuardRig:
	var g: KingsGuard = null
	for c in model.get_children():
		if c is KingsGuard:
			g = c
	if g == null:
		return null
	var r := KingsGuardRig.new()
	r.dm = g.dm
	r.dm.whoosh_db = 8.0  # (F1242, owner Dec 8: "no or very faint whoosh when a King's Guard swings his axe or spins")
	r.guard = g.guard
	r._wake = -1.0
	return r


func hold_shield() -> void:
	_blocks = KingsGuard.MOVES[guard].get("blocks", false)


func lower_shield(seconds: float) -> void:
	_lowered = maxf(_lowered, seconds)


func shield_lowered() -> bool:
	if _charging > 0.0:
		return false  # (charging behind it: only a shield of your own stops him)
	return not _blocks or _lowered > 0.0 or (_busy > 0.0 and _busy_kind == "attack")


## A statue: he stands stock still (his whole rig stops: no breathing, no cape swing) until he wakes.
func lie() -> void:
	lying = true
	_wake = -1.0
	if dm:
		# (one frame first, so his bones are in his standing pose and his weapon in his hand)
		dm.get_tree().create_timer(0.3).timeout.connect(func() -> void:
			if lying and is_instance_valid(dm):
				dm.process_mode = Node.PROCESS_MODE_DISABLED)


func rise() -> void:
	if dead or not lying:
		return
	lying = false
	_wake = 0.0
	_busy = Monster.RISE_TIME
	_busy_kind = "rise"
	if dm and dm.is_inside_tree():
		_base_y = dm.position.y
		var at := dm.global_position + Vector3.UP * 1.1
		Sfx.play("open", at, -2.0, 0.55)  # (a long rusty creak)
		Sfx.play("shell_clank", at, -6.0, 0.7)
		Fx.dust(dm.get_parent(), at, DUST, 10, 0.5, Vector3(0.35, 0.25, 0.2))
		dust_puffs += 1


func rise_time() -> float:
	return Monster.RISE_TIME


## clip: "kg_light_<step>" (his combo's hit) or "kg_heavy". The move lasts SLOW x its own length; when the host's
## warning is longer than the wind-up to the blow, he waits in his ready pose first (a combo's next hit lets the last
## one finish), when it is shorter, the move runs faster: either way the blow lands as the host's attack does.
func attack(clip: String, tell: float, _red := false, _again := false) -> void:
	if dead or knocked_down or dm == null or dm.dwarf_rig == null:
		return
	if _busy_kind == "rise" and _busy > 0.0:
		return
	if clip == "charge":
		# The Crucible Captain's Shield Charge (owner, Dec 4): no swing, he crouches behind his shield, then leans in and
		# runs at you. Its warning is the red outline (only a shield stops it).
		_charging = tell + 0.3
		_busy = tell
		_busy_kind = "attack"
		return
	var heavy := clip == "kg_heavy"
	var step := 0 if heavy else clip.trim_prefix("kg_light_").to_int()
	var dur := KingsGuard.move_seconds(guard, heavy, step) * SLOW * float(GUARD_SLOW.get(guard, 1.0))
	var skip := KingsGuard.COMBO_SKIP if (KingsGuard.MOVES[guard].get("combo", false) and step == 1) else 0.0
	var lead := (DwarfOneSwing.HIT_AT - skip) * dur  # (s from the move's start to its blow)
	var wait := 0.0
	if tell >= lead:
		wait = tell - lead
	else:
		dur = tell / maxf(DwarfOneSwing.HIT_AT - skip, 0.1)
	_busy = tell + dur * (1.0 - DwarfOneSwing.HIT_AT)
	_busy_kind = "attack"
	if not _red:
		_glint_later(glint_wait(tell))
	var go := func() -> void:
		if dead or knocked_down or not is_instance_valid(dm) or dm.dwarf_rig == null:
			return
		if skip > 0.0:
			dm.dwarf_rig.one_skip = skip
		dm.attack(dur, heavy, step)
	if wait <= 0.01:
		go.call()
	else:
		dm.get_tree().create_timer(wait).timeout.connect(go)


## The star + "clink" on his weapon a moment before the blow lands (like every other creature's).
func _glint_later(wait: float) -> void:
	var grip := dm.dwarf_rig.grip if dm and dm.dwarf_rig else null
	if grip == null or not grip.is_inside_tree():
		return
	var held: WeakRef = weakref(grip)
	var go := func() -> void:
		var g: Node3D = held.get_ref() as Node3D
		if g == null or not g.is_inside_tree() or dead or knocked_down:
			return
		# F1245 (owner, Dec 8: "the spear guard's star sits above his head"): on his own weapon's tip, measured: the spear
		# points along the hand's -Z (as the dwarf's does), the mace, sword and axe up the grip (was a fixed 0.6 m up).
		var axis := Vector3.FORWARD if guard == 4 else Vector3.UP
		var tip := axis * WeaponTrail._tool_length(g, axis) * 0.92
		PickGlint.on(g, tip)
		Sfx.play("clink", g.global_transform * tip, -3.0, 0.9)
	if wait <= 0.01:
		go.call()
		return
	grip.get_tree().create_timer(wait).timeout.connect(go)


func hit() -> void:
	if dead or lying or knocked_down or (_busy > 0.0 and _busy_kind != "hit") or dm == null:
		return
	dm.react("hit")
	_busy = 0.35
	_busy_kind = "hit"


## Stunned (his stun meter filled). F1205 🔁 (owner, Dec 8, Cinderhold: "they stay in place; they should fall down like
## the player does"): he falls over backwards with the player's own stun fall and lies there for the whole stun
## (stun_hold), then gets up with the player's get-up move (was: one stagger, then he swayed on his feet, F1237).
const STUN_LIE := 60.0  ## s he may lie at most (get_up always comes first)


func knock_down() -> void:
	if dead or knocked_down:
		return
	knocked_down = true
	_busy = 0.0
	_busy_kind = "hit"
	_daze = 0.0
	_charging = 0.0
	if dm:
		dm.rotation = Vector3.ZERO
		dm.stun_hold = STUN_LIE
		dm.react("stun_fall", DwarfFight.STUN_FALL)


func get_up() -> void:
	if dead or not knocked_down:
		return
	knocked_down = false
	_busy = DwarfFight.STUN_RISE
	_busy_kind = "getup"  # (not "rise": an attack the host starts now still shows its swing)
	_daze = -1.0
	if dm:
		dm.rotation.z = 0.0
		dm.react("get_up", DwarfFight.STUN_RISE)


## Beaten. F1278 (owner, Dec 8: "a dying King's Guard should fall the same way the playable dwarf falls when he
## dies"): the player's own death fall (F1181: Death01, DwarfFight.DIE_TIME), and he stays lying there. (F1106's
## loose DwarfRagdoll body is gone.) F1288 (owner, Dec 8: "dead King's Guards keep moving after they turn to stone"):
## once he lies still (STILL_AT) his whole body stops: no breathing, no cape or beard swing, no bones settling.
## Statue.from_guard then lets the stone creep over him slowly. fall_push is no longer used (kept for old callers).
func die() -> float:
	dead = true
	knocked_down = false
	_charging = 0.0
	if dm:
		dm.rotation = Vector3.ZERO
		dm.position.x = 0.0
		dm.position.z = 0.0
		if dm.dwarf_rig == null:  # (no skeleton: his joints just lock; Statue.from_guard tips him over)
			dm.process_mode = Node.PROCESS_MODE_DISABLED
			return FALL_TIME
		fell = true
		dm.stun_hold = STUN_LIE
		dm.react("die")  # F1181: the player's own death fall (Death01)
		var body: Node = dm.get_parent() if dm.get_parent() is KingsGuard else dm
		var held: WeakRef = weakref(body)
		dm.get_tree().create_timer(STILL_AT).timeout.connect(func() -> void:
			var b: Node = held.get_ref() as Node
			if b != null:
				b.process_mode = Node.PROCESS_MODE_DISABLED)
	return FALL_TIME


const FALL_TIME := 3.0  ## s from his death until the stone starts creeping
const STILL_AT := 2.0  ## s from his death until he lies still for good (the fall, then the floor lift settles)
var fell := false  ## he fell with the player's death fall (not tipped over stiff)
var ragdoll: DwarfRagdoll
var fall_push := Vector3.ZERO


func step(delta: float, speed: float, run: float, alert: bool, frozen: bool) -> void:
	if dead or dm == null or not is_instance_valid(dm):
		return
	if lying:
		return  # (a statue: nothing moves)
	if frozen:
		return
	if _busy > 0.0:
		_busy -= delta
	_lowered = maxf(0.0, _lowered - delta)
	if _wake >= 0.0:
		_wake += delta
		if _wake < SHUDDER:
			# creaking: a stiff shudder in place, still frozen in his pose
			dm.position.x = sin(_wake * 70.0) * 0.012
			dm.position.z = cos(_wake * 53.0) * 0.008
			return
		dm.position = Vector3(0, _base_y, 0)
		dm.process_mode = Node.PROCESS_MODE_INHERIT
		dm.react("stunned", Monster.RISE_TIME - SHUDDER)  # (his old joints work loose)
		_wake = -1.0
		return
	_charging = maxf(0.0, _charging - delta)
	_lean = move_toward(_lean, 1.0 if _charging > 0.0 else 0.0, delta * 4.0)
	dm.rotation.x = -0.28 * _lean  # (leaning in behind his shield)
	if knocked_down:
		_daze += delta  # (lying on the floor: no sway, F1205)
		dm.set_motion(0.0, true, false)
		dm.set_pose(false, false, false)
		return
	# Guards 1 and 2 only run (KingsGuard.MOVES walks = false): when he moves at all, he runs.
	var s := speed if alert else minf(speed, 1.2)
	if not KingsGuard.MOVES[guard].get("walks", true) and s > 0.3:
		s = maxf(s, Dwarf.RUN_SPEED * 0.8)
	if _charging > 0.0 and speed > 0.5:
		s = maxf(s, Dwarf.RUN_SPEED)  # (his legs run flat out once the charge starts; crouched still before that)
	dm.set_motion(s, true, false)
	if _blocks:
		dm.set_pose(alert and not shield_lowered(), false, true)
