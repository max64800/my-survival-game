class_name DwarfFight
extends Node
## The dwarf's fighting controls (combat doc 1.5), used while a weapon or shield is in hand:
##   Left click = one light attack · click again for a follow-up near the end of recovery
##   Right click hold = block · tap right before a hit = PERFECT PARRY · left click while blocking (shield) = shield bash
##   Great axe / great maul: right click = heavy spin, middle click held = block (one-handed weapons have no heavy)
##   Left Ctrl (+ direction) = dodge-roll; equipped combat gear sets the roll class
##   Crossbow: right click hold = aim (no spread, zoom) · left click = shoot · R = reload

signal message(text: String, color: Color)

var dwarf: Dwarf
var clock := 0.0
var _busy := 0.0  ## seconds until we can attack again
var _strike_yaw := 0.0
var _strike_id := 0
const ROLL_CANCEL_TAIL := 0.12
const Motion=preload("res://src/player/delver_motion.gd")
var _combo_weapon:=""
var _queued_until:=-1.
var _queued_heavy:=false
var _swing_length:=0.
var _combo_step := 0
var _combo_until := 0.0
var _block_pressed_at := -100.0
var _last_press := -100.0
var _riposte_until := 0.0
var _lantern_hint_at := -100.0
var _dodge_t := -1.0
var _blink := false  ## this dodge is a Shiftstep blink (F1184)
var _dodge_dir := Vector3.ZERO
var _roll_class := ItemWeights.Roll.LIGHT
var _dodge_held_grace := 0.0  ## seconds of slack so one dropped input frame doesn't end a held dash early (F702)
const DODGE_RELEASE_GRACE := 0.1
const TRIAL_ROLL := .68
const TRIAL_LONG := .87
var _committed_dash:=false
var _counter_until:=-1.
var _dodge_delta:=1./60.

# Shared early path, a push over the shoulder and a planted brake.
static func roll_distance(t:float,extended:bool) -> float:
	var base:=Combat.DODGE_DISTANCE*smoothstep(0.,TRIAL_ROLL,t)
	if extended:
		base+=2.*smoothstep(.26,TRIAL_LONG,t)
	return base
var stagger := 0.0  ## guard break / knockdown: can't act
var _heavy_until := 0.0  ## a heavy swing is still going until this clock time
var loaded := true  ## crossbow: a bolt is in it
const WHIRL_WALK := 0.5  ## walking speed share during the great maul's whirl (owner, chat 17)
const SPEAR_SPIN_STEP := 2  ## Legacy rig animation index only.
const KNOCK_DOWN_TIME := 2.0  ## down 0.85 s, then 1.1 s getting up
## Your own stun meter (owner, chat 15: "you should have your own stun meter as well"): hits fill it, blocked hits a
## little; full = stunned (UAL 2's Shield broken move, no fighting or walking), then it can't fill for 2 s.
const STUN_MAX := 160.0  ## (F1093, owner Dec 2: "knocked down too easily": was 100, about 3 guard hits; now about 5)
const STUN_TIME := 1.5  ## s stunned
const STUN_PER_HIT := 2.5  ## stun per point of damage you take
const STUN_PER_BLOCK := 1.0  ## per point of damage your block stopped
## What a crossbow bolt can hit: rock, creatures, built pieces, dwarves, and chests/stations (owner, Nov 21, F585:
## "shooting the trapped chest does nothing": the bolt flew straight through chests, they weren't in this list).
const BOLT_MASK := World.TERRAIN_LAYER | Monster.MONSTER_LAYER | PieceNode.PIECE_LAYER | Dwarf.BODY_LAYER | Storage.BOX_LAYER
const DIE_TIME := 1.6  ## s of the death fall (F1181: Death01) before you wake at your bed
var stun_meter := StunMeter.new(STUN_MAX, STUN_TIME)
var reload_left := -1.0  ## crossbow: seconds of reloading left (-1 = not reloading)
var reload_total := 1.0  ## crossbow: how long this reload takes in all (for the bar in the middle of the screen)
## F956 (owner, Nov 28): holding R with the crossbow loaded opens a wheel of your bolt types; the mouse points at
## one, letting go of R picks it. The host still checks you carry the bolt you shoot (MonsterManager.request_shoot).
var chosen_bolt := ""
var wheel_open := false
var wheel_aim := Vector2.ZERO  ## px the mouse has pushed since the wheel opened (the camera holds still meanwhile)
var _r_hold := -1.0  ## s R has been held with a loaded crossbow (-1 = not)
const WHEEL_HOLD := 0.25


func item() -> String:
	var ps := _ps()
	return ps.selected_item() if ps else ""


## True while a weapon or shield is selected (then the mouse fights instead of digging).
func weapon_mode() -> bool:
	return Items.kind(item()) in ["weapon", "shield"]


func weapon() -> String:
	return Combat.weapon_of(item())


func tier() -> int:
	return maxi(Items.tier(item()), 0)


## A shield helps if one is on your hotbar, your weapon is one-handed, and the hand lantern
## isn't in your off hand (doc 3.4: the back lantern frees both hands; so does putting the
## hand lantern away with L, or having no lantern yet).
func has_shield() -> bool:
	var ps := _ps()
	if ps == null or Combat.WEAPONS[weapon()].hands == 2 or not off_hand_free(ps):
		return false
	if Durability.broken(ps.inventory.get_slot(ps.inventory.worn_slot("shield"))):
		return false  # a broken shield doesn't block until it's repaired
	if Items.kind(item()) == "shield" or ps.inventory.equipped("shield") != "":
		return true
	for i in Inventory.HOTBAR_SIZE:
		if Items.kind(ps.inventory.get_slot(i).get("id", "")) == "shield":
			return true
	return false


## The shield shown on the left arm ("" = none): while one can be used (has_shield) and a weapon or shield is selected.
## The selected shield, else the equipped one, else the best on the hotbar.
## Tools you can hold with the shield still on your arm (owner F829, Nov 24: "a pickaxe or any other tools").
const SHIELD_TOOLS := ["pickaxe", "axe", "hammer", "shovel"]


func shield_item() -> String:
	var ps0 := _ps()
	if ps0 and not ps0.equip_job.is_empty() and Items.kind(str(ps0.equip_job.id)) == "weapon" \
			and Combat.WEAPONS.get(Combat.weapon_of(str(ps0.equip_job.id)), {}).get("hands", 1) == 1 \
			and ps0.inventory.equipped("shield") != "" and off_hand_free(ps0):
		return ps0.inventory.equipped("shield")  # swapping to a one-hand weapon: the shield stays on (owner F829)
	if not (weapon_mode() or Items.kind(item()) in SHIELD_TOOLS) or not has_shield():
		return ""
	if Items.kind(item()) == "shield":
		return item()
	var ps := _ps()
	var best: String = ps.inventory.equipped("shield")
	if best != "":
		return best
	for i in Inventory.HOTBAR_SIZE:
		var id: String = ps.inventory.get_slot(i).get("id", "")
		if Items.kind(id) == "shield" and (best == "" or Items.rank(id) > Items.rank(best)):
			best = id
	return best


static func off_hand_free(ps: GameAuthority.PlayerState) -> bool:
	return Lantern.hands_free(ps) or ps.lantern_stowed or not Lantern.has_lantern(ps)


## A shield you carry, but the hand lantern is in your other hand (so it can't be used).
func shield_blocked_by_lantern() -> bool:
	var ps := _ps()
	if ps == null or off_hand_free(ps):
		return false
	if Durability.broken(ps.inventory.get_slot(ps.inventory.worn_slot("shield"))):
		return false  # a broken shield doesn't block until it's repaired
	if Items.kind(item()) == "shield" or ps.inventory.equipped("shield") != "":
		return true
	for i in Inventory.HOTBAR_SIZE:
		if Items.kind(ps.inventory.get_slot(i).get("id", "")) == "shield":
			return true
	return false


func shield_tier() -> int:
	var ps := _ps()
	var best := maxi(Items.tier(ps.inventory.equipped("shield")), 0)
	for i in Inventory.HOTBAR_SIZE:
		var id: String = ps.inventory.get_slot(i).get("id", "")
		if Items.kind(id) == "shield":
			best = maxi(best, Items.tier(id))
	return best


func is_crossbow() -> bool:
	return weapon() == "crossbow"


func aiming() -> bool:
	return is_crossbow() and stagger <= 0.0 and Input.is_action_pressed("use") and Controls.captured()


## The button that blocks: right click, but the middle click for great weapons (their right click is the heavy spin).
func block_action() -> String:
	if tool_blocks():  # (owner F836: hammer and shovel already use right click, so they block with the middle one)
		return "use" if Items.kind(item()) in ["pickaxe", "axe"] else "heavy_attack"
	return "heavy_attack" if has_heavy() else "use"


## A tool in hand can block too, like a one-hand weapon but weaker (its `block` in Combat.WEAPONS; with a shield
## worn, the shield blocks) (owner F836, Nov 24).
func tool_blocks() -> bool:
	return Items.kind(item()) in SHIELD_TOOLS


func can_guard() -> bool:
	return (weapon_mode() or tool_blocks()) and not is_crossbow() and stagger <= 0.0 and _dodge_t < 0.0


func is_blocking() -> bool:
	return _busy <= 0.0 and not is_stunned() and _guard_requested()


func _guard_requested() -> bool:
	return can_guard() and Input.is_action_pressed(block_action()) and Controls.captured()



func dodging() -> bool:
	return _dodge_t >= 0.0


## A Shiftstep blink is on (F1184): the dwarf passes through monsters.
func blinking() -> bool:
	return _blink and dodging()


## The roll's actual, locked travel direction (world space) for this whole roll (F702: so the body can be made to
## face exactly this, instead of chasing wherever the camera/input happens to point mid-roll).
func dodge_dir() -> Vector3:
	return _dodge_dir


func invulnerable() -> bool:
	if blinking():
		return true
	var safe_until := 0.36 if not DwarfRig.iron_trial and _roll_class == ItemWeights.Roll.HEAVY else Combat.DODGE_IFRAME.y
	return _dodge_t >= Combat.DODGE_IFRAME.x and _dodge_t <= safe_until


## For the monster manager: is the player blocking, and when did they press it?
func defense_state() -> Dictionary:
	var holding := is_blocking()
	return {holding = holding, pressed_ago = clock - _block_pressed_at if holding and _block_pressed_at >= 0.0 else -1.0,
		weapon = weapon(), shield = has_shield(), shield_id = shield_item(), tier = shield_tier() if has_shield() else tier()}


## Fills your stun meter; full: stunned — falls down and gets back up (owner, Nov 22: "just freezing" was wrong).
## F1133 (owner, Dec 2: "it teleports you, then you fall over ... no warning"): one clock for the whole stun: he tips
## back (STUN_FALL), lies dazed, then gets up (STUN_RISE); you get him back exactly when he's standing. (It gave control
## back at 1.2 s while he was still rising.) Round 2 (owner, Dec 2: "I can only tap the space once ... a circle, once
## it's completed he gets up, tap to get up faster"): the get-up circle (stun_wake) fills by itself over the fall and
## STUN_LIE; every tap of Space or a move key fills STUN_TAP more. Full: he gets up (never before the fall is done).
const STUN_FALL := 0.8  ## the knock-back clip (0.83 s long)
const STUN_LIE := 1.4  ## lying dazed if you never tap (the circle fills by itself over STUN_FALL + STUN_LIE)
const STUN_TAP := 0.1  ## how much of the get-up circle one tap fills
const STUN_RISE := 0.8  ## the get-up (LayToIdle, 1.53 s clip played quicker)
var stun_phase := ""  ## "" / "fall" / "lie" / "rise"
var stun_wake := 0.0  ## the get-up circle, 0..1 (the stun badge shows it)
var _stun_phase_left := 0.0
var stun_total := 0.0  ## how long this stun lasts (shrinks with taps)
var stun_left := 0.0


func take_stun(amount: float) -> void:
	if stun_meter.add(amount):
		_start_stun()


func _start_stun() -> void:
	_strike_id += 1
	_queued_until = -1.0
	stagger = 0.0
	_dodge_t = -1.0
	dwarf.model.react("stun_fall", STUN_FALL)
	stun_phase = "fall"
	_stun_phase_left = STUN_FALL
	if dwarf.is_local:  # (a heavy thud and a jolt, so the moment itself lands; the ringing comes from StunFeel)
		dwarf.add_shake(0.7)
		dwarf.fov_kick(DwarfFeel.FOV_KICK_BIG)  # (F785)
		Sfx.play("thud", dwarf.global_position, -2.0, 0.8)
	stun_wake = 0.0
	_stun_sync()
	message.emit("Stunned! Tap SPACE to get up", Color(0.78, 0.6, 1.0))


## A tap of Space or a move key while stunned (Dwarf calls it): fills the get-up circle faster.
func stun_tap() -> void:
	if stun_phase != "fall" and stun_phase != "lie":
		return
	stun_wake = minf(1.0, stun_wake + STUN_TAP)
	_stun_sync()


func is_stunned() -> bool:
	return stun_phase != ""


func _stun_sync() -> void:
	var down := (1.0 - stun_wake) * (STUN_FALL + STUN_LIE)  # (how long the circle still takes to fill by itself)
	match stun_phase:
		"fall": stun_left = maxf(_stun_phase_left, down) + STUN_RISE
		"lie": stun_left = down + STUN_RISE
		"rise": stun_left = _stun_phase_left
		_: stun_left = 0.0
	if stun_phase == "fall" and _stun_phase_left >= STUN_FALL:
		stun_total = stun_left
	stun_total = maxf(stun_total, stun_left)
	stagger = stun_left
	stun_meter.stunned_left = maxf(stun_left, 0.001) if stun_phase != "" else 0.0


func _stun_step(delta: float) -> void:
	if stun_phase == "fall" or stun_phase == "lie":
		stun_wake = minf(1.0, stun_wake + delta / (STUN_FALL + STUN_LIE))
	_stun_phase_left -= delta
	match stun_phase:
		"fall":
			if _stun_phase_left <= 0.0:
				stun_phase = "lie"
		"lie":
			if stun_wake >= 1.0:
				stun_phase = "rise"
				_stun_phase_left = STUN_RISE
				dwarf.model.react("get_up", STUN_RISE)
		_:
			if _stun_phase_left <= 0.0:
				stun_phase = ""
				stun_total = 0.0
				stagger = 0.0
				stun_meter.stunned_left = 0.0001  # (its tick ends the stun and starts the short no-stun time after)
				return
	_stun_sync()


func guard_break() -> void:
	_strike_id += 1
	_queued_until = -1.0
	dwarf.model.react("stunned", 1.2)  # (UAL 2's Shield broken, owner chat 15)
	if not is_stunned():
		stagger = maxf(stagger, 1.2)
	message.emit("Guard broken!", Color(1.0, 0.4, 0.3))


## Knocked down (owner, Nov 19, F234: "fly a couple of metres at most, go limp, then get back up"): he falls back,
## lies a moment, then gets up; no fighting or walking meanwhile.
func knock_down() -> void:
	if stagger > 0.5 or stun_phase != "":
		return  # (already down)
	if clock < _heavy_until and weapon() == "mace_2h" and _ps() and _ps().progress.has_star("warhammer", 25):
		return  # Warhammer ★25: heavy swings can't be interrupted
	_strike_id += 1
	_queued_until = -1.0
	_dodge_t = -1.0
	dwarf.model.react("knock")
	stagger = KNOCK_DOWN_TIME
	dwarf.get_tree().create_timer(0.85).timeout.connect(func() -> void:
		if is_instance_valid(dwarf) and stagger > 0.0 and not is_stunned():
			dwarf.model.react("get_up"))
	message.emit("Knocked down!", Color(1.0, 0.4, 0.3))


func got_parry() -> void:
	_riposte_until = clock + Combat.RIPOSTE_TIME
	if not has_shield():
		dwarf.model.react("parry")  # F1181: the blade knocks the blow aside (was only a camera shake)
	if has_shield() and _ps() and _ps().progress.has_star("shield", 100):
		_ps().vitals.stamina = minf(_ps().vitals.max_stamina(), _ps().vitals.stamina + 20.0)  # Shield ★100: stamina back
	# (F870: no parry words on screen: the spark star and the ringing blade show it, MonsterManager._parry_feel)


## Called every physics frame by the dwarf. Returns a speed multiplier for walking.
var _step_weapon := ""
var _step_basis := Basis.IDENTITY
var _step_power := false
var _step_index := 0
var _mirror_cut := false
var _next_left := false
var attack_velocity := Vector3.ZERO

func _advance_step(delta:float,playing:bool) -> void:
	attack_velocity=Vector3.ZERO
	if _step_weapon.is_empty():return
	if not playing or _swing_length<=0. or _busy<=0. or stagger>0. or is_stunned() or dodging() or not dwarf.is_on_floor():
		_step_weapon=""
		return
	var t:=1.-_busy/_swing_length
	var a:=Motion.footwork(_step_weapon,_step_power,_step_index,t,_mirror_cut)
	var b:=Motion.footwork(_step_weapon,_step_power,_step_index,t+delta/_swing_length,_mirror_cut)
	attack_velocity=_step_basis*Vector3(b.x-a.x,0.,a.y-b.y)/maxf(.0001,delta)

func step(delta: float, playing: bool, move_dir: Vector3) -> float:
	clock += delta
	if item()!=_combo_weapon:
		_strike_id += 1
		_combo_weapon=item()
		_combo_until=0.
		_queued_until=-1.
		_swing_length=0.
		if reload_left>=0.:
			reload_left=-1.
			dwarf.model.react("reload_stop")
	if stun_phase != "":
		_stun_step(delta)
	stun_meter.tick(delta)
	if DwarfRig.iron_trial:_advance_step(delta,playing)
	_busy = maxf(0.0, _busy - delta)
	if _busy <= 0.0:
		_swing_length = 0.0
	if stun_phase != "":
		return 0.0
	if stagger > 0.0:
		stagger -= delta
		return 0.0
	_dodge_delta=delta
	if _dodge_t >= 0.0:
		_dodge_t += delta
		if DwarfRig.iron_trial and not _blink:
			if _dodge_t>=.26 and Input.is_action_pressed("dodge"):_committed_dash=true
			if _dodge_t>=(TRIAL_LONG if _committed_dash else TRIAL_ROLL):
				_dodge_t=-1.
				_busy=maxf(_busy,.055)
				_counter_until=clock+.42
				_combo_until=0.
			elif _dodge_t>=(TRIAL_LONG if _committed_dash else TRIAL_ROLL)-.15 and Input.is_action_just_pressed("dig"):
				_queued_heavy=false
				_queued_until=clock+.26
			return 0.
		# Still holding the button past the usual roll keeps the dash going, up to DASH_HOLD_MAX (F702). A little
		# grace so one dropped input frame on a real keyboard doesn't end the dash early (owner, PC, Nov 22: a held
		# "big dodge" was cutting out partway, then just sprinting the rest of the way instead of dashing).
		_dodge_held_grace = DODGE_RELEASE_GRACE if Input.is_action_pressed("dodge") else maxf(0.0, _dodge_held_grace - delta)
		var still_held := _dodge_held_grace > 0.0 and _dodge_t < _roll_hold_max()
		if _blink and _dodge_t >= Combat.BLINK_TIME:
			still_held = false  # a blink is one fixed jump, never a held dash
		if _dodge_t >= (Combat.BLINK_TIME if _blink else ItemWeights.ROLL_TIME[_roll_class]) and not still_held:
			_dodge_t = -1.0
			_busy = maxf(_busy, ItemWeights.ROLL_RECOVERY[_roll_class] if not _blink else 0.15)
		return 0.0
	if not playing:
		return 1.0
	var ps := _ps()
	var blink: bool = ps != null and ps.vitals.gear.get("shiftstep", 0.0) > 0.0
	var can_roll := _busy <= 0.0 or (_swing_length > 0.0 and _busy <= ROLL_CANCEL_TAIL)
	if (Input.is_action_just_pressed("dodge") or dwarf.bot_dodge) and can_roll and not dwarf.is_overloaded() and ps:
		var gear_class := roll_class(ps)
		var cost := Combat.DODGE_STAMINA * ps.progress.dodge_stamina_mult() * gear_stamina(ps)
		if blink:
			cost += Combat.BLINK_STAMINA
		if ps.vitals.use_stamina(cost, true):
			_start_dodge(blink, move_dir, gear_class)
			return 0.0
	if not weapon_mode():
		if not tool_blocks():
			return 1.0
		if Input.is_action_just_pressed(block_action()) and clock - _last_press >= Combat.PARRY_COOLDOWN and _busy <= 0.0:
			_block_pressed_at = clock  # (the same parry window as a weapon, F836; none mid-swing, F1340)
			_last_press = clock
		elif Input.is_action_just_pressed(block_action()):
			_last_press = clock
		return (_ps().progress.guard_walk_mult(false) if _ps() else 0.6) if is_blocking() else 1.0
	if is_crossbow():
		return _crossbow_step(delta, move_dir)
	if Input.is_action_just_pressed("use") and clock - _lantern_hint_at > 4.0 and shield_blocked_by_lantern():
		_lantern_hint_at = clock  # say why the shield isn't raised (owner, Nov 17: "I cannot use the shield")
		message.emit("Your lantern is in your other hand: press L to put it away and raise the shield.", Color.WHITE)
	# F1340: a press during a swing opens no parry window. Held guard raises after recovery.
	if Input.is_action_just_pressed(block_action()) and clock - _last_press >= Combat.PARRY_COOLDOWN and _busy <= 0.0:
		_block_pressed_at = clock  # anti-spam: a new parry window only every 0.5 s
		_last_press = clock
	elif Input.is_action_just_pressed(block_action()):
		_last_press = clock
	var light := Input.is_action_just_pressed("dig")
	var power:=Input.is_action_just_pressed("use") and has_heavy()
	if _busy>0. and _busy<.16 and (power or light):
		_queued_until=clock+.17
		_queued_heavy=power
	if _guard_requested():
		_queued_until=-1.
		if light and is_blocking() and has_shield():
			_shield_bash()
	elif power or (clock<_queued_until and _queued_heavy):
		_attack(true)
	elif light or clock<_queued_until:
		_attack(false)
	if _step_weapon!="" and _busy>0.:
		return lerpf(1.,.19,smoothstep(0.,.29,_busy/_swing_length))
	if clock < _heavy_until and weapon() == "mace_2h":
		return WHIRL_WALK
	if _busy>0. and _swing_length>0. and not is_blocking():
		var plant:=smoothstep(0.,.4,_busy/_swing_length)
		return lerpf(1.,.44 if weapon() in ["axe_2h","mace_2h"] else .74,plant)
	return (_ps().progress.guard_walk_mult(false) if _ps() else 0.6) if is_blocking() else 1.0  # Shield ★25


## Only the great (two-handed) weapons have a heavy attack (owner, chat 16).
## (and not the stone ones: owner, chat 16; a stone great weapon blocks with right click like the rest)
func has_heavy() -> bool:
	return Combat.has_heavy(weapon(), tier())


static func weapon_has_heavy(w: String) -> bool:
	return Combat.WEAPONS[w].hands == 2


## Left click while blocking with a shield (owner, chat 16): a quick push with the shield.
## Hits like the shield's own light attack (its stun, its tier).
func _shield_bash() -> void:
	var ps := _ps()
	var wd: Dictionary = Combat.WEAPONS["shield"]
	if _busy > 0.0 or ps == null or ps.vitals.stamina < 1.0:
		return
	ps.vitals.spend_stamina(wd.light_sta * ps.progress.attack_stamina_mult("shield") * gear_stamina(ps) * ps.vitals.action_stamina_scale)
	var speed:=Motion.duration("shield",false,0,wd.light_speed)
	_swing_length=speed
	_busy = speed
	_combo_until = 0.0  # a bash ends the combo
	if DwarfRig.iron_trial and dwarf.is_on_floor():
		_step_weapon="shield"
		_step_index=0
		_step_power=false
		_step_basis=Basis(Vector3.UP,dwarf._yaw)
	dwarf.model.attack(speed, false, 0, "shield")
	dwarf.face_camera()
	_strike_yaw = dwarf.model.rotation.y
	_strike_id += 1
	_block_pressed_at = -100.0
	var strike := _strike_id
	dwarf.get_tree().create_timer(speed*Motion.hit("shield",false,0)).timeout.connect(func():
		if is_instance_valid(dwarf) and strike == _strike_id:
			_impact(false, 0, false, false, true))


func _start_dodge(blink: bool, move_dir: Vector3, gear_class: ItemWeights.Roll) -> void:
	dwarf.bot_dodge = false
	_blink = blink
	_roll_class = gear_class
	_committed_dash = false
	_dodge_t = 0.0
	_dodge_held_grace = 0.0
	_strike_id += 1
	_busy = 0.0
	_swing_length = 0.0
	_heavy_until = 0.0
	_queued_until = -1.0
	_combo_until = 0.0
	_block_pressed_at = -100.0
	_dodge_dir = move_dir.normalized() if move_dir.length() > 0.1 else Basis(Vector3.UP, dwarf.model.rotation.y) * Vector3.FORWARD


func _roll_hold_max() -> float:
	return Combat.DASH_HOLD_MAX + ItemWeights.ROLL_TIME[_roll_class] - Combat.DODGE_TIME


func gear_stamina(ps: GameAuthority.PlayerState = null) -> float:
	if ps == null:
		ps = _ps()
	if ps == null:
		return 1.0
	return ItemWeights.COMBAT_STAMINA[roll_class(ps)]


func roll_class(ps: GameAuthority.PlayerState) -> ItemWeights.Roll:
	return _roll_class if dodging() else ItemWeights.combat_roll(ps.inventory, item(), shield_item())


## Where a roll moves you this frame. Same speed the whole way, tap or held (owner, Nov 23: "the entire speed at
## the beginning of the dodge and the end of the dodge should be exactly the same... he's traveling too fast at
## the end of the long dodge" — an earlier version sped up toward DASH_HOLD_MAX; removed). Holding goes farther
## only because it keeps going longer (toward DASH_HOLD_MAX), never because it moves faster.
func dodge_velocity() -> Vector3:
	if _blink:
		return _dodge_dir * (Combat.BLINK_DISTANCE / Combat.BLINK_TIME)
	if DwarfRig.iron_trial and _dodge_t>=0.:
		var delta:=maxf(.0001,_dodge_delta)
		return _dodge_dir*(roll_distance(_dodge_t+delta,_committed_dash)-roll_distance(_dodge_t,_committed_dash))/delta
	return _dodge_dir * (ItemWeights.ROLL_DISTANCE[_roll_class] / ItemWeights.ROLL_TIME[_roll_class])


## How long the roll is on track to last (s), updated live so the roll animation can be stretched or shortened to
## match it instead of always playing the same length (F702). The usual tap: DODGE_TIME. Held past that: grows
## toward DASH_HOLD_MAX while the button's still down, then settles the moment you let go or hit the cap.
func dodge_expected_duration() -> float:
	if DwarfRig.iron_trial and not _blink:return TRIAL_LONG if _committed_dash else TRIAL_ROLL
	if _dodge_t < 0.0:
		return Combat.DODGE_TIME
	if _blink:
		return Combat.BLINK_TIME
	var hold_max := _roll_hold_max()
	var still_held := _dodge_held_grace > 0.0 and _dodge_t < hold_max
	# A held dash is still actively moving right up to DASH_HOLD_MAX (F702), so the roll clip can't be done "stood
	# up" by then like a tap roll is: give it its recovery tail on top, to play out after he's done moving instead
	# of while he's still mid-dash (F798: "after my animation of the dodge is done, he propels me forward").
	return (hold_max + Combat.DASH_RECOVERY_TAIL if still_held
			else maxf(_dodge_t, ItemWeights.ROLL_TIME[_roll_class]))


func _attack(heavy: bool) -> void:
	if _busy > 0.0 or is_blocking():
		return
	var ps := _ps()
	var wd: Dictionary = Combat.WEAPONS[weapon()]
	var cost: float = (wd.heavy_sta if heavy else wd.light_sta) * (1.0 - Gems.bonus(ps.inventory.get_slot(ps.hand_slot())).get("stamina", 0.0)) \
		* ps.progress.attack_stamina_mult(weapon()) * gear_stamina(ps)
	if heavy:
		if not ps.vitals.use_stamina(cost, true):
			message.emit("Too tired for a heavy attack", Color(0.9, 0.9, 0.9))
			return
	else:
		if ps.vitals.stamina < 1.0:
			return
		ps.vitals.spend_stamina(cost * ps.vitals.action_stamina_scale)  # a light swing can use the last of the bar
	# Alternate independently of the damage combo, which may have an odd length.
	if DwarfRig.iron_trial and clock>=_combo_until:_next_left=false
	_combo_step = (_combo_step + 1) % Combat.combo_hits(weapon(), tier()) if clock < _combo_until else 0  # (stone: no finisher)
	var speed:=Motion.duration(weapon(),heavy,_combo_step,wd.heavy_speed if heavy else wd.light_speed)
	_swing_length=speed
	_queued_until=-1.
	_busy = speed
	if heavy:
		_heavy_until = clock + speed  # (Warhammer ★25: a heavy swing can't be knocked out of)
	if _combo_step == 0 and Progression.weapon_skill(weapon()) == "sword" and ps.progress.has_star("sword", 25):
		dwarf.shove(Basis(Vector3.UP, dwarf.model.rotation.y) * Vector3.FORWARD * 4.0)  # Sword ★25: a quick step in
	_combo_until = clock + speed + Combat.COMBO_WINDOW
	var step := _combo_step
	var riposte := clock < _riposte_until
	if DwarfRig.iron_trial:
		_mirror_cut=(_combo_step%2==1)!=_next_left
		_next_left=false if (weapon()=="sword" or weapon()=="spear") and step==2 else not _next_left
		if dwarf.model.dwarf_rig:
			dwarf.model.dwarf_rig.style.mirror_cut=_mirror_cut
			dwarf.model.dwarf_rig.style.select_entry(weapon(),step,riposte,clock<_counter_until)
		_counter_until=-1.
	dwarf.model.attack(speed, heavy, step)  # (the combo's hits look different: DwarfRig.ATTACKS)
	if dwarf.model.combat_pose and dwarf.model.combat_pose.opening_cut():
		GameAuthority.instance.share_opening_cut()
	var airborne := not dwarf.is_on_floor()  # Jumping ★75: hits in the air
	var hit_share:=Motion.hit(weapon(),heavy,step)
	var striking_item:=item()
	_strike_id += 1
	var strike := _strike_id
	_block_pressed_at = -100.0
	dwarf.get_tree().create_timer(speed * hit_share).timeout.connect(func():
		if is_instance_valid(dwarf) and strike == _strike_id and item() == striking_item and not is_stunned() and stagger <= 0.0:
			_impact(heavy,step,riposte,airborne))
	dwarf.face_camera()
	var cam_yaw := dwarf.model.rotation.y
	_strike_yaw = soft_lock_yaw(dwarf.global_position, cam_yaw, _lock_targets())
	if DwarfRig.iron_trial and weapon() in Motion.STEP_LENGTH and not airborne:
		_step_weapon=weapon()
		_step_index=step
		_step_power=heavy
		_step_basis=Basis(Vector3.UP, _strike_yaw)


## The camera sets the starting aim. The chosen swing direction stays fixed through recovery.
func swing_yaw(cam_yaw: float) -> float:
	return _strike_yaw if _busy > 0.0 and _swing_length > 0.0 else cam_yaw


## Living enemies near enough to lean toward: [position, how far it may be (m)] each.
func _lock_targets() -> Array:
	var out := []
	var auth := GameAuthority.instance
	if auth == null or auth.monsters == null:
		return out
	var prog: Progression = _ps().progress if _ps() else Progression.new()
	var reach: float = Combat.WEAPONS[weapon()].reach * prog.reach_mult(weapon()) + 0.5
	for m: Monster in auth.monsters.monsters.values():
		if m.is_alive():
			out.append([m.global_position, reach + m.data.size * 0.4 + DwarfFeel.LOCK_EXTRA_RANGE])
	return out


## F790: the yaw a swing should face. Only enemies inside the cone in front of `yaw` (DwarfFeel.LOCK_CONE) and in range
## count; the best is the one nearest your aim (and closest). It turns you toward it by at most LOCK_MAX_TURN.
## No enemy in front = `yaw` unchanged (it never turns you toward one beside or behind you).
## targets: [[position, range], ...]. Pure maths, so the tests can check it.
static func soft_lock_yaw(from: Vector3, yaw: float, targets: Array) -> float:
	var best := INF
	var best_turn := 0.0
	for t in targets:
		var to: Vector3 = t[0] - from
		var flat := Vector3(to.x, 0, to.z)
		var dist := flat.length()
		if dist < 0.3 or dist > float(t[1]) or absf(to.y) > 2.0:
			continue
		var turn := angle_difference(yaw, atan2(-flat.x, -flat.z))
		var off := rad_to_deg(absf(turn))
		if off > DwarfFeel.LOCK_CONE:
			continue
		var score := off + dist * DwarfFeel.LOCK_DIST_WEIGHT
		if score < best:
			best = score
			best_turn = turn
	var most := deg_to_rad(DwarfFeel.LOCK_MAX_TURN)
	return yaw + clampf(best_turn, -most, most)


static func strike_arc(w:String,heavy:bool,step:int) -> float:
	# The third spear thrust stays forward. Only the rotating finishers
	# sweep around the player. The separate trial still owns its own arcs.
	if not DwarfRig.iron_trial and not heavy:
		if (w=="axe_2h" and step==2) or (w=="mace_2h" and step==1):
			return 360.
	return 160. if Combat.WEAPONS[w].get("sweep",false) else 70.


## The swing lands: find monsters in front of us within reach.
func _impact(heavy: bool, combo_step: int, riposte: bool, airborne: bool = false, bash: bool = false) -> void:
	var auth := GameAuthority.instance
	if auth == null or auth.monsters == null:
		return
	var w := "shield" if bash else weapon()
	var wd: Dictionary = Combat.WEAPONS[w]
	var prog: Progression = _ps().progress if _ps() else Progression.new()
	# F789 (owner, Dec 4): a swing lands up to 40 cm past where the weapon looks to reach (FairReach, measured from the
	# swings); before, it hit 1-1.5 m past the blade. Spear: +1.5% reach per 10 levels.
	var fair := FairReach.dwarf_reach(w, heavy)
	var reach: float = fair * prog.reach_mult(w) if fair > 0.0 else wd.reach * prog.reach_mult(w) + 0.5
	var arc := strike_arc(w, heavy, combo_step)
	if w == "mace_2h" and heavy:
		arc = 360.0
		reach = 2.5 * (1.25 if prog.has_star("warhammer", 50) else 1.0)  # Warhammer ★50: wider ground slam
	if DwarfRig.iron_trial:
		arc=Motion.trial_arc(w,combo_step,heavy,arc)
		if dwarf.model.dwarf_rig and dwarf.model.dwarf_rig.style.weapon==w:
			arc=dwarf.model.dwarf_rig.style.reach_arc(arc)
		if w=="spear" and arc>90.:
			reach*=.87
	var fwd := Basis(Vector3.UP, swing_yaw(dwarf.model.rotation.y)) * Vector3.FORWARD
	if DwarfRig.iron_trial and w=="mace_2h" and heavy and dwarf.is_on_floor():
		var aim_floor:=dwarf.global_position+fwd*1.24
		var ray:=PhysicsRayQueryParameters3D.create(aim_floor+Vector3.UP*.42,aim_floor-Vector3.UP*.5,1,[dwarf.get_rid()])
		var floor_hit:=dwarf.get_world_3d().direct_space_state.intersect_ray(ray)
		if not floor_hit.is_empty():
			var point:Vector3=floor_hit.position+Vector3.UP*.05
			Fx.dust(dwarf.get_parent(),point,Color("867765"),9,.30,Vector3(.16,.02,.16))
			Sfx.play("thud",point,-3.,.72)
			dwarf.add_shake(.19)
	var found := []
	for m: Monster in auth.monsters.monsters.values():
		if not m.is_alive():
			continue
		var to := m.global_position - dwarf.global_position
		var flat := Vector3(to.x, 0, to.z)
		var kd := m.rig != null and m.rig.knocked_down
		var eff_reach: float = reach + FairReach.body(m.kind, m.data.size, m.leader) + (m.data.height * 0.5 if kd else 0.0)
		if flat.length() > eff_reach or absf(to.y) > 2.0:
			continue
		if (not kd or DwarfRig.iron_trial) and arc < 360.0 and flat.length() > 0.3 and rad_to_deg(fwd.angle_to(flat.normalized())) > arc * 0.5:
			continue
		found.append([flat.length(), m.uid])
	found.sort()
	var uids := PackedInt32Array()
	for f in found:
		uids.append(f[1])
	if not uids.is_empty():
		auth.monsters.ask_attack(uids, heavy, combo_step, riposte, airborne, bash)
		dwarf.add_shake(0.3 if heavy else 0.15)
		# F621: also break smash/rubble furniture in the same arc even when monsters were hit.
		if DungeonBuild.instance != null:
			for id: int in DungeonBuild.instance.things.keys():
				var th: Dictionary = DungeonBuild.instance.things[id]
				if th.kind not in ["smash", "rubble"] or DungeonBuild.instance.is_broken(id):
					continue
				var centre: Vector3 = th.centre
				var to_th := centre - dwarf.global_position
				var flat_th := Vector3(to_th.x, 0, to_th.z)
				if flat_th.length() > reach + float(th.radius) or absf(to_th.y) > 2.0:
					continue
				if arc < 360.0 and rad_to_deg(fwd.angle_to(flat_th.normalized())) > arc * 0.5:
					continue
				DungeonBuild.instance.ask_hit(id)
	else:
		# A dungeon thing under the crosshair (rubble, the cracked wall, the hidden boulder, furniture): weapons break
		# them too (owner, Nov 20: "ANY hit must break it"; tools go through Dwarf._on_swing_impact).
		var aimed: Dictionary = dwarf.aim()
		var thing_id := DungeonBuild.id_of(aimed.get("collider"))
		if thing_id >= 0 and DungeonBuild.instance:
			DungeonBuild.instance.ask_hit(thing_id)
			dwarf.add_shake(0.3 if heavy else 0.15)
			return
		var dummy: Station = auth.station_near(dwarf.global_position + fwd * 1.2, reach)
		if dummy and dummy.kind == "training_dummy":
			auth.ask_train(dummy.station_id)
			dwarf.add_shake(0.1)
	# Friendly fire (doc 2.7): friends standing in the swing get hit too.
	if auth.friendly_fire():
		for pid in auth.players:
			var other: Node3D = auth.players[pid].node
			if pid == dwarf.peer_id or other == null:
				continue
			var to := other.global_position - dwarf.global_position
			var flat := Vector3(to.x, 0, to.z)
			if flat.length() > reach or absf(to.y) > 2.0:
				continue
			if arc < 360.0 and rad_to_deg(fwd.angle_to(flat.normalized())) > arc * 0.5:
				continue
			auth.monsters.ask_hit_friend(pid, heavy)


# ---------------------------------------------------------------- crossbow (doc 3.6)

## Reloading needs you to stand still (owner, Nov 20): walking or running away stops it, and the next reload starts
## from the beginning.
func _crossbow_step(delta: float, move_dir := Vector3.ZERO) -> float:
	if reload_left >= 0.0:
		if dwarf.running or move_dir.length() > 0.1:
			reload_left = -1.0
			dwarf.model.react("reload_stop")  # the reload move stops too
			message.emit("Reload stopped: stand still to reload", Color(0.9, 0.9, 0.9))
		else:
			reload_left -= delta
			if reload_left < 0.0:
				loaded = true
				Sfx.play("crossbow_reload", dwarf.global_position + Vector3.UP, -4.0)
	var r_wheel := _bolt_wheel_step(delta)
	if not r_wheel and Input.is_action_just_pressed("reload") and _busy <= 0.0:  # R reloads (F938)
		start_reload()
	elif Input.is_action_just_pressed("dig") and _busy <= 0.0 and not wheel_open:
		if loaded:
			_shoot(aiming())
		else:
			start_reload()
	if reload_left >= 0.0:
		return 0.0  # standing still while reloading (moving stopped it above)
	if aiming():
		_watch_aim_for_ghosts(delta)
	return (_ps().progress.guard_walk_mult(true) if _ps() else 0.6) if aiming() else 1.0  # Crossbow ★25


## F1369 (owner's idea, Dec 13): a ghost under the aimed crosshair blinks behind you (the host decides:
## MonsterManager.request_ghost_dodge). A few looks a second; the same ghost is asked about at most twice a second.
var _aim_look := 0.0
var _aim_asked := {}  ## uid -> msec we last asked
func _watch_aim_for_ghosts(delta: float) -> void:
	_aim_look -= delta
	var auth := GameAuthority.instance
	if _aim_look > 0.0 or auth == null or auth.monsters == null:
		return
	_aim_look = 0.08
	var cam := dwarf.camera
	var dir := -cam.global_basis.z
	var from := Dwarf.ray_start(cam.global_position, dir, dwarf.global_position + Vector3.UP)
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * Combat.BOLT_MAX)
	q.collision_mask = BOLT_MASK
	q.exclude = [dwarf.get_rid()]
	var uid := MonsterManager.uid_of(dwarf.get_world_3d().direct_space_state.intersect_ray(q).get("collider"))
	var m: Monster = auth.monsters.monsters.get(uid)
	if m == null or not auth.monsters.dodges_aim(m) or Ghost.hidden(m):
		return
	var now := Time.get_ticks_msec()
	if now - int(_aim_asked.get(uid, -100000)) < 500:
		return
	_aim_asked[uid] = now
	auth.monsters.ask_ghost_dodge(uid)


## R, or clicking while the crossbow is empty (F938: R is back on reload).
func start_reload() -> void:
	if not is_crossbow() or loaded or reload_left >= 0.0:
		return
	if bolt() == "":
		message.emit("No bolts! Craft some at a Workbench.", Color(1.0, 0.6, 0.4))
		return
	var fx: Dictionary = _ps().vitals.effects.get("rapid_volley", {}) if _ps() else {}
	if fx.get("free_reloads", 0.0) >= 1.0:  # Rapid Volley perk: no wait for the next few bolts
		fx.free_reloads -= 1.0
		reload_left = 0.05
		reload_total = 0.05
		return
	reload_left = Combat.RELOAD[clampi(tier(), 0, 4)] * (_ps().progress.crossbow_reload_mult() if _ps() else 1.0)
	reload_total = reload_left
	dwarf.model.react("reload", reload_total)  # the reload move lasts exactly as long as the reload (owner, Nov 20)
	message.emit("Reloading…", Color(0.9, 0.9, 0.9))


## F956: R with the crossbow loaded: held a moment, the bolt wheel opens; letting go picks the bolt the mouse
## points at. True = R belongs to the wheel this frame (no reload).
func _bolt_wheel_step(delta: float) -> bool:
	if Input.is_action_just_pressed("reload") and loaded:
		_r_hold = 0.0
		return true
	if _r_hold < 0.0:
		return false
	if Input.is_action_pressed("reload"):
		_r_hold += delta
		if _r_hold >= WHEEL_HOLD and not wheel_open and not bolt_choices().is_empty():
			wheel_open = true
			wheel_aim = Vector2.ZERO
		return true
	if wheel_open:
		var ch := bolt_choices()
		var i := BoltWheel.slice_of(wheel_aim, ch.size())
		if i >= 0:
			chosen_bolt = ch[i]
			message.emit("Shooting %s" % Items.display_name(chosen_bolt), Color(0.9, 0.9, 0.9))
	wheel_open = false
	_r_hold = -1.0
	return true


## The bolt types we carry, in Combat.BOLT_ORDER (the wheel's slices).
func bolt_choices() -> Array:
	var out := []
	var ps := _ps()
	if ps:
		for id in Combat.BOLT_ORDER:
			if ps.inventory.count_of(id) > 0:
				out.append(id)
	return out


## The bolt the next shot uses: the one picked on the wheel (F956) while we carry it, else the first one in
## Combat.BOLT_ORDER that we carry.
func bolt() -> String:
	var ps := _ps()
	if ps:
		if chosen_bolt != "" and ps.inventory.count_of(chosen_bolt) > 0:
			return chosen_bolt
		for id in Combat.BOLT_ORDER:
			if ps.inventory.count_of(id) > 0:
				return id
	return ""


func _shoot(aimed: bool) -> void:
	var ps := _ps()
	var b := bolt()
	if ps == null or b == "":
		message.emit("No bolts! Craft some at a Workbench.", Color(1.0, 0.6, 0.4))
		return
	ps.vitals.spend_stamina(Combat.WEAPONS.crossbow.light_sta * gear_stamina(ps) * ps.vitals.action_stamina_scale)
	loaded = false
	Sfx.play("crossbow_shot", dwarf.global_position + Vector3.UP)
	dwarf.model.react("shoot")
	_busy = Combat.WEAPONS.crossbow.heavy_speed if aimed else Combat.WEAPONS.crossbow.light_speed
	var cam := dwarf.camera
	var dir := -cam.global_basis.z
	# F1376: start level with him, not at the camera (it may sit inside the wall behind him: the bolt hit that wall)
	var from := Dwarf.ray_start(cam.global_position, dir, dwarf.global_position + Vector3.UP)
	if not aimed:
		# Hip shot: up to 3° off.
		var spread := deg_to_rad(Combat.HIP_SPREAD) * sqrt(randf())
		dir = dir.rotated(cam.global_basis.y, cos(randf() * TAU) * spread).rotated(cam.global_basis.x, sin(randf() * TAU) * spread)
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * Combat.BOLT_MAX)
	q.collision_mask = BOLT_MASK
	q.exclude = [dwarf.get_rid()]
	var hit := dwarf.get_world_3d().direct_space_state.intersect_ray(q)
	var point: Vector3 = hit.get("position", from + dir * Combat.BOLT_MAX)
	var uid := MonsterManager.uid_of(hit.get("collider"))
	dwarf.face_camera()
	dwarf.model.attack(0.3, false)
	var auth := GameAuthority.instance
	var thing_id := DungeonBuild.id_of(hit.get("collider"))
	if thing_id >= 0 and DungeonBuild.instance:  # a bolt brings a dungeon stalactite down (decisions round 2)
		DungeonBuild.instance.ask_hit(thing_id, true)
	elif Storage.box_id_of(hit.get("collider")) >= 0 and DungeonBuild.instance:  # Lampwick's vault chest: its spikes go off
		var spikes := DungeonBuild.instance.mine.spikes_near(point)
		if spikes >= 0:
			DungeonBuild.instance.ask_hit(spikes, true)
	if auth and auth.monsters:
		auth.monsters.ask_shoot(b, aimed, uid, from, point)
		var friend = hit.get("collider")
		if friend is Dwarf and auth.friendly_fire():
			auth.monsters.ask_hit_friend(friend.peer_id, aimed, b, from.distance_to(point))  # bolts hit the first body in line


func _ps() -> GameAuthority.PlayerState:
	var auth := GameAuthority.instance
	return auth.get_player(dwarf.peer_id) if auth else null
