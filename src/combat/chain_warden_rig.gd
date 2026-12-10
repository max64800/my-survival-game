class_name ChainWardenRig
extends KingsGuardRig
## The Chain Warden's looks in a fight (F1305): played on every computer from the host's orders (Monster.show_tell ->
## attack). He is a dwarf body like the King's Guards, so getting hit, falling, getting up, dying and turning to
## stone are theirs (KingsGuardRig); only his three attacks and his stumble are his own. F1315 (owner Dec 10: the moves
## of his 3D page, journey/3d/chain_warden):
##   "cw_punch"    his LEFT fist: pulled back, then punched forward (the shield-push arm move, his left arm)
##   "cw_combo"    the 1-2: wound up to his right, he whips the chain low round him right to left (strike at 1.0 s),
##                 it flies round behind him and he brings it straight back left to right (strike at 2.0 s); his
##                 body turns with each swing (WardenChain.combo draws the chain)
##   "cw_throw"    the chain whirls, he leans back, then throws the hook (the player's overhand throw);
##                 MonsterManager.throw_bolt sends the hook flying and the chain after it
## stumble(): a thrown hook that missed pulls him forward off balance: he staggers, a blue glow says "hit him now".

const PUNCH_TIME := 0.5  ## s of the left arm's punch (DwarfRig "bash"); its fist lands PUNCH_HIT into it
const PUNCH_HIT := 0.55
const PUNCH_TURN := 0.45  ## rad he turns his left shoulder back in the punch's wind-up (the page's pWind by)
const SWING_TIME := 0.75  ## s of the arm's swing (DwarfRig "attack_a"/"attack_b")
const SWING_HIT := 0.45  ## share of the swing where the arm comes through
const THROW_TIME := 0.6  ## s of the arm's throw (DwarfRig "throw")
const THROW_HIT := 0.55  ## share of the throw where the hook leaves his hand
const COIL := 0.6  ## rad he turns away in the wind-up (his body says which way the blow comes)
const STUMBLE_LEAN := -0.32  ## rad more forward lean while he stumbles
const BLUE := Color(0.35, 0.6, 1.0)  ## the punish glow

var warden: ChainWarden
var stumbles := 0  ## (tests)
var _stumble := 0.0  ## s of stumbling left
var _stumble_for := 1.0
var _blue: OmniLight3D


static func make_warden(model: Node3D) -> ChainWardenRig:
	var w: ChainWarden = null
	for c in model.get_children():
		if c is ChainWarden:
			w = c
	if w == null:
		return null
	var r := ChainWardenRig.new()
	r.dm = w.dm
	r.dm.whoosh_db = 8.0
	r.warden = w
	r.guard = 2  # (KingsGuardRig's sword guard: no shield, never blocks)
	r._wake = -1.0
	return r


func attack(clip: String, tell: float, _red := false, _again := false) -> void:
	if dead or knocked_down or dm == null or dm.dwarf_rig == null:
		return
	if _busy_kind == "rise" and _busy > 0.0:
		return
	_stumble = 0.0
	_busy_kind = "attack"
	match clip:
		"cw_punch":
			_punch(tell)
		"cw_combo":
			_combo()
		_:
			_throw(tell)


## His left fist (F1315): turns his left shoulder back, then punches as the wind-up ends (`tell`).
func _punch(tell: float) -> void:
	_busy = tell + PUNCH_TIME * 0.6
	var arm_at := maxf(0.0, tell - PUNCH_TIME * PUNCH_HIT)
	var t := dm.create_tween()
	t.tween_property(dm, "rotation:y", PUNCH_TURN, maxf(0.05, arm_at)).set_trans(Tween.TRANS_SINE)
	t.tween_property(dm, "rotation:y", -PUNCH_TURN * 0.9, PUNCH_TIME * PUNCH_HIT).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_property(dm, "rotation:y", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	_later(arm_at, func(r: ChainWardenRig) -> void:
		r.dm.dwarf_rig.play_upper("bash", PUNCH_TIME)
		Sfx.play("swing_light", r.warden.global_position + Vector3.UP, -2.0, 0.7))


## The 1-2 (F1315): one flowing move, no stop between the swings: swing 1's follow-through is swing 2's wind-up.
func _combo() -> void:
	_busy = WardenChain.COMBO_END
	if warden.chain:
		warden.chain.combo()
	var s1: float = WardenChain.COMBO_STRIKES[0]
	var s2: float = WardenChain.COMBO_STRIKES[1]
	var t := dm.create_tween()  # (his body: wound to his right, through to his left, back through to his right)
	t.tween_property(dm, "rotation:y", -COIL, 0.75).set_trans(Tween.TRANS_SINE)
	t.tween_property(dm, "rotation:y", COIL, WardenChain.COMBO_TURN - 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(dm, "rotation:y", -COIL, WardenChain.COMBO_END - WardenChain.COMBO_TURN).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(dm, "rotation:y", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	for k in 2:
		var at: float = [s1, s2][k] - SWING_TIME * SWING_HIT
		var clip: String = ["attack_a", "attack_b"][k]
		_later(at, func(r: ChainWardenRig) -> void:
			r.dm.dwarf_rig.play_upper(clip, SWING_TIME))
		_later([s1, s2][k] - 0.12, func(r: ChainWardenRig) -> void:
			Sfx.play("swing_heavy", r.warden.global_position + Vector3.UP * 0.5, 0.0, 0.8))


## The hook throw: the chain whirls over his hand while he leans back, then the hook flies as the wind-up ends.
func _throw(tell: float) -> void:
	var arm_at := maxf(0.0, tell - THROW_TIME * THROW_HIT)
	_busy = tell + THROW_TIME * 0.6
	if warden.chain:
		warden.chain.whirl(tell)
	var coil := 0.55 * -COIL
	var t := dm.create_tween()
	t.tween_property(dm, "rotation:y", coil, maxf(0.05, arm_at)).set_trans(Tween.TRANS_SINE)
	t.tween_property(dm, "rotation:y", -coil * 0.7, THROW_TIME * 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(dm, "rotation:y", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	_later(arm_at, func(r: ChainWardenRig) -> void:
		r.dm.dwarf_rig.play_upper("throw", THROW_TIME))


## Runs `what` after `seconds` if he is still up and able (not dead, knocked down or gone).
func _later(seconds: float, what: Callable) -> void:
	var held: WeakRef = weakref(self)
	dm.get_tree().create_timer(maxf(0.0, seconds)).timeout.connect(func() -> void:
		var r: ChainWardenRig = held.get_ref()
		if r == null or r.dead or r.knocked_down or not is_instance_valid(r.dm) or r.dm.dwarf_rig == null or not is_instance_valid(r.warden):
			return
		what.call(r))


## The thrown hook missed: he stumbles forward off balance for `seconds` (blue glow: the punish window).
func stumble(seconds: float) -> void:
	if dead or knocked_down or dm == null:
		return
	stumbles += 1
	_stumble = seconds
	_stumble_for = maxf(0.1, seconds)
	_busy = seconds
	_busy_kind = "hit"
	dm.react("stunned", seconds)
	if is_instance_valid(warden):
		if warden.chain:
			warden.chain.hang()
		if _blue == null or not is_instance_valid(_blue):
			_blue = OmniLight3D.new()
			_blue.light_color = BLUE
			_blue.omni_range = 2.6
			_blue.shadow_enabled = false
			_blue.position = Vector3(0, 1.0, 0)
			warden.add_child(_blue)
		Sfx.play("shell_clank", warden.global_position + Vector3.UP * 0.6, -4.0, 0.7)
		Fx.dust(warden.get_parent(), warden.global_position, DUST, 8, 0.5, Vector3(0.4, 0.1, 0.4))


## Is he off balance right now (stumbling after a missed throw)?
func off_balance() -> bool:
	return _stumble > 0.0


func knock_down() -> void:
	_stumble = 0.0
	super.knock_down()


func die() -> float:
	_stumble = 0.0
	if is_instance_valid(warden) and warden.chain:
		warden.chain.hang()
	return super.die()


func step(delta: float, speed: float, run: float, alert: bool, frozen: bool) -> void:
	super.step(delta, speed, run, alert, frozen)
	if dead or dm == null or not is_instance_valid(dm) or lying:
		return
	_stumble = maxf(0.0, _stumble - delta)
	var k := clampf(_stumble / minf(0.4, _stumble_for), 0.0, 1.0)
	if not knocked_down and not frozen:
		dm.rotation.x = ChainWarden.HUNCH + STUMBLE_LEAN * k
	if _blue and is_instance_valid(_blue):
		_blue.light_energy = 3.0 * k * (0.8 + 0.2 * sin(_stumble * 18.0))
