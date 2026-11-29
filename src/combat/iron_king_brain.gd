class_name IronKingBrain
extends RefCounted
## The Iron King's fight brain (F981, owner Nov 29: "because he's big, I want his attacks to be telegraphed. And a
## little bit slower."). Design: docs/design/combat-and-monsters.md 8.2.
##
## Co-op: ONLY THE HOST runs this. It picks the phase, the attack, who he aims at and where the blow will land, and
## hands out one plain Dictionary per attack (a "move order", see order()). Every computer gives that same order to
## its own IronKing (IronKing.play), so everyone sees the same wind-up, the same marker on the floor and the same blow.
## Whether a blow hit you is then judged from the order alone (covers()), so it needs nothing else from the host.
##
## Pattern: two small enum state machines, one inside the other (godot-prompter state-machine, enum-based):
##   phase:  GUARD (hammer + shield) -> BROKEN (greataxe, from 60%) -> RAGE (ghost rage, from 25%)
##   act:    CHASE -> ATTACK (the IronKing plays WINDUP -> HOLD -> STRIKE -> RECOVER) -> REST -> CHASE ...
##           and once per phase change: CHANGE (the shield breaking, the rage), nothing else happens meanwhile.
## Every attack is one row of numbers in MOVES, so tuning his timing is changing numbers, not code.

enum Phase { GUARD, BROKEN, RAGE }
enum Act { CHASE, ATTACK, REST, CHANGE }

## Each attack: the dwarf move it reuses, how long each stage takes (s), where the blow lands (the floor marker), and
## the hit. windup + hold = the tell: always at least 0.9 s (slower than any monster's, owner Nov 29).
##   anim: "bash" / "smash" = the dwarf's one-handed moves, "great_chop" / "great_spin" = the great axe's,
##         "dash" = UAL 2 Shield_Dash (whole body).  peak: how far through the move his wind-up is at its top.
##   shape: "wedge" (in front, `deg` wide), "lane" (straight ahead, `wide`), "circle" (round a spot `ahead` of him),
##          "ring" (all round him). reach: m.  wave: the Hammer Slam's shockwave out to this far (m).
const MOVES := {
	"bash": {name = "Shield Bash", phase = [Phase.GUARD], anim = "bash", peak = 0.30,
		windup = 0.55, hold = 0.45, strike = 0.22, recover = 0.85,
		shape = "wedge", reach = 3.2, deg = 80.0, ahead = 0.0, damage = 20, type = "blunt", push = 3.0, parry = "any",
		want = [0.0, 3.0]},
	"charge": {name = "Shield Charge", phase = [Phase.GUARD], anim = "dash", peak = 0.10,
		windup = 0.5, hold = 0.75, strike = 0.8, recover = 1.0,
		shape = "lane", reach = 8.0, wide = 1.8, ahead = 0.0, damage = 30, type = "blunt", kd = true, parry = "roll",
		want = [5.0, 12.0]},
	"slam": {name = "Hammer Slam", phase = [Phase.GUARD], anim = "smash", peak = 0.30,
		windup = 0.7, hold = 0.65, strike = 0.18, recover = 1.25,
		shape = "circle", reach = 2.5, ahead = 1.7, wave = 6.0, damage = 35, wave_damage = 15, type = "blunt", kd = true,
		parry = "shield", want = [0.0, 4.0]},
	"chop": {name = "Greataxe Chop", phase = [Phase.BROKEN, Phase.RAGE], anim = "great_chop", peak = 0.31,
		windup = 0.6, hold = 0.45, strike = 0.2, recover = 1.0,
		shape = "lane", reach = 4.0, wide = 1.4, ahead = 0.4, damage = 40, type = "slash", parry = "any",
		want = [0.0, 4.0]},
	"spin": {name = "Greataxe Spin", phase = [Phase.BROKEN, Phase.RAGE], anim = "great_spin", peak = 0.31,
		windup = 0.7, hold = 0.6, strike = 0.45, recover = 1.0,
		shape = "ring", reach = 3.2, ahead = 0.0, damage = 30, type = "slash", parry = "shield",
		want = [0.0, 3.2]},
	# Phase 3: he breaks into ghost dots, gathers RUSH_FROM m from you, then chops at once (a short tell).
	"rush": {name = "Fade and Rush", phase = [Phase.RAGE], anim = "great_chop", peak = 0.31,
		windup = 0.35, hold = 0.25, strike = 0.2, recover = 1.0, fade = 1.0,
		shape = "lane", reach = 4.0, wide = 1.4, ahead = 0.4, damage = 40, type = "slash", parry = "any",
		want = [0.0, 30.0]},
}
const GUARD_ORDER := ["bash", "slam", "charge"]  ## phase 1 takes turns through these (when you're in reach)
const AXE_ORDER := ["chop", "spin"]
const BROKEN_AT := 0.60  ## health share where the shield breaks
const RAGE_AT := 0.25
const RAGE_TELL := 0.85  ## phase 3: all tells x0.85 ...
const MIN_TELL := 0.5  ## ... but never under this (design 8.2)
const RUSH_EVERY := 0.08  ## phase 3: a Fade and Rush after every 8% of his health
const RUSH_FROM := 4.0  ## m from you he gathers again
const WALK := 2.2  ## m/s (phase 3: RAGE_WALK)
const RAGE_WALK := 2.8
const REST := 0.9  ## s he stands between attacks (after the recovery)
const CHANGE_TIME := {Phase.BROKEN: 2.6, Phase.RAGE: 2.0}  ## s the phase change takes (no harm meanwhile)
const RING_TIME := 4.0  ## phase 3: the ghost-fire ring left where an axe blow lands
const RING_RADIUS := 1.6
const RING_DPS := 10.0

var phase := Phase.GUARD
var act := Act.CHASE
var health := 1.0  ## 0..1 (the host's real number comes from his hits; the moves test sets it)
var _timer := 0.0
var _turn := 0  ## which attack is next in its phase's order
var _rush_mark := RAGE_AT  ## health at the last Fade and Rush
var _uid := 0
var step := 0  ## while chasing: +1 = walk at the target, -1 = back off (the Shield Charge needs a run-up), 0 = stand


## Back to the start (a new fight: the moves test loops through the phases).
func reset() -> void:
	phase = Phase.GUARD
	act = Act.CHASE
	health = 1.0
	_timer = 0.0
	_turn = 0
	_rush_mark = RAGE_AT
	step = 0


func walk_speed() -> float:
	return RAGE_WALK if phase == Phase.RAGE else WALK


## One step of the brain. `me` = where he stands, `target` = the player he aims at.
## Returns a new order to send to everyone, or {} (keep doing what you're doing).
func think(delta: float, me: Vector3, target: Vector3) -> Dictionary:
	_timer -= delta
	var want_phase := phase_for(health)
	if want_phase > phase and act != Act.ATTACK:
		phase = want_phase
		act = Act.CHANGE
		_timer = CHANGE_TIME[phase]
		_uid += 1
		return {uid = _uid, what = "phase", phase = phase, pos = me, yaw = _yaw_to(me, target)}
	step = 0
	match act:
		Act.ATTACK, Act.CHANGE, Act.REST:
			if _timer > 0.0:
				return {}
			if act == Act.REST:
				act = Act.CHASE
			else:
				act = Act.REST
				_timer = REST
			return {}
		Act.CHASE:
			var dist := me.distance_to(target)
			var what := next_attack(dist)
			if what == "":
				var w: Array = MOVES[_next_name()].want
				step = 1 if dist > float(w[1]) else -1
				return {}
			var o := order(what, me, target)
			act = Act.ATTACK
			_timer = length(o)
			if what != "rush":
				_turn += 1
			return o
	return {}


## Which attack comes next ("" = walk closer first).
func next_attack(dist: float) -> String:
	if phase == Phase.RAGE and _rush_mark - health >= RUSH_EVERY:
		_rush_mark = health
		return "rush"
	var what := _next_name()
	var w: Array = MOVES[what].want
	if dist > float(w[1]) or dist < float(w[0]):
		return ""
	return what


func _next_name() -> String:
	var list: Array = GUARD_ORDER if phase == Phase.GUARD else AXE_ORDER
	return list[_turn % list.size()]


static func phase_for(h: float) -> Phase:
	if h <= RAGE_AT:
		return Phase.RAGE
	if h <= BROKEN_AT:
		return Phase.BROKEN
	return Phase.GUARD


## The move order everyone plays: which attack, where he stands and faces (he never turns during it: a blow you see
## coming must not follow you round), and each stage's seconds (phase 3's tells already shortened).
func order(what: String, me: Vector3, target: Vector3) -> Dictionary:
	var m: Dictionary = MOVES[what]
	_uid += 1
	var o := {uid = _uid, what = what, phase = phase, pos = me, yaw = _yaw_to(me, target),
		windup = float(m.windup), hold = float(m.hold), strike = float(m.strike), recover = float(m.recover),
		fade = float(m.get("fade", 0.0))}
	if what == "rush":  # (he gathers RUSH_FROM m from you, on the side he came from)
		var back := (me - target) * Vector3(1, 0, 1)
		back = back.normalized() if back.length() > 0.1 else Vector3.BACK
		o.from = me
		o.pos = target + back * RUSH_FROM
		o.yaw = _yaw_to(o.pos, target)
	if phase == Phase.RAGE:
		var tell: float = o.windup + o.hold
		var k: float = maxf(tell * RAGE_TELL, minf(tell, MIN_TELL)) / tell
		o.windup *= k
		o.hold *= k
	if what == "charge":  # (he runs right up to you, never more than the lane)
		o.run = clampf(me.distance_to(target) + 1.0, 3.0, float(m.reach))
	o.rings = phase == Phase.RAGE and what in ["chop", "spin", "rush"]
	return o


static func tell(o: Dictionary) -> float:
	return float(o.windup) + float(o.hold)


## Seconds from the order to the blow landing.
static func hit_time(o: Dictionary) -> float:
	return float(o.get("fade", 0.0)) + tell(o) + float(o.strike)


## Seconds the whole order takes, the recovery included.
static func length(o: Dictionary) -> float:
	if o.what == "phase":
		return CHANGE_TIME.get(o.phase, 2.0)
	return float(o.get("fade", 0.0)) + tell(o) + float(o.strike) + float(o.recover)


static func forward(o: Dictionary) -> Vector3:
	return Vector3(-sin(float(o.yaw)), 0.0, -cos(float(o.yaw)))


## Does the blow of order `o` reach a player standing at `p`? (Every computer can judge its own player with this.)
## Returns 0 = no, 1 = the blow, 2 = only the Hammer Slam's shockwave.
static func covers(o: Dictionary, p: Vector3) -> int:
	if o.what == "phase":
		return 0
	var m: Dictionary = MOVES[o.what]
	var fwd := forward(o)
	var pos: Vector3 = o.pos
	var rel := (p - pos) * Vector3(1, 0, 1)
	var along := rel.dot(fwd)
	var side := absf(rel.dot(Vector3(-fwd.z, 0, fwd.x)))
	var reach := float(m.reach)
	match String(m.shape):
		"wedge":
			if rel.length() <= reach and (rel.length() < 0.6 or rad_to_deg(fwd.angle_to(rel.normalized())) <= float(m.deg) * 0.5):
				return 1
		"lane":
			var lane := float(o.get("run", reach)) + (1.0 if o.what == "charge" else 0.0)
			if along >= -0.3 and along <= float(m.ahead) + lane and side <= float(m.wide) * 0.5:
				return 1
		"circle":
			var d := (p - (pos + fwd * float(m.ahead))) * Vector3(1, 0, 1)
			if d.length() <= reach:
				return 1
			if d.length() <= float(m.get("wave", 0.0)):
				return 2
		"ring":
			if rel.length() <= reach:
				return 1
	return 0


## Where the blow's floor marker sits: its middle, size (m: x across, y along), shape.
static func marker(o: Dictionary) -> Dictionary:
	var m: Dictionary = MOVES[o.what]
	var fwd := forward(o)
	var reach := float(m.reach)
	match String(m.shape):
		"lane":
			var lane := float(o.get("run", reach)) + (1.0 if o.what == "charge" else 0.0)
			return {shape = "lane", at = o.pos + fwd * (float(m.ahead) + lane * 0.5), size = Vector2(float(m.wide), lane + float(m.ahead)), grow_from = o.pos}
		"circle":
			return {shape = "circle", at = o.pos + fwd * float(m.ahead), size = Vector2.ONE * reach * 2.0, wave = float(m.get("wave", 0.0))}
		"wedge":
			return {shape = "wedge", at = o.pos, size = Vector2.ONE * reach * 2.0, deg = float(m.deg)}
	return {shape = "circle", at = o.pos, size = Vector2.ONE * reach * 2.0}


## Phase 3: where the ghost-fire ring is left (the axe's landing spot).
static func ring_spot(o: Dictionary) -> Vector3:
	if o.what == "spin":
		return o.pos
	return o.pos + forward(o) * 2.4


static func _yaw_to(me: Vector3, target: Vector3) -> float:
	var d := (target - me) * Vector3(1, 0, 1)
	return atan2(-d.x, -d.z) if d.length() > 0.05 else 0.0
