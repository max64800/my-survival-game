class_name IronKingBrain
extends RefCounted
## The Iron King's fight brain (F981, owner Nov 29: "because he's big, I want his attacks to be telegraphed. And a
## little bit slower."). Design: docs/design/combat-and-monsters.md 8.2.
##
## Co-op: ONLY THE HOST runs this. It picks the phase, the attack, who he aims at and where the blow will land, and
## hands out one plain Dictionary per attack (a "move order", see order()). Every computer gives that same order to
## its own IronKing (IronKing.play), so everyone sees the same wind-up, the same marker on the floor and the same blow.
## Who a blow hits is judged by his REAL weapon (owner Nov 29: "every blow must use the real weapon hitbox"): the
## weapon's hit box (HitShapes) touching a player's hurt bubbles while it swings (IronKing._judge). Each computer
## judges its own player and asks the host for the damage. The floor shapes are only the warning.
##
## Pattern: two small enum state machines, one inside the other (godot-prompter state-machine, enum-based):
##   phase:  GUARD (hammer + shield) -> AXE (greataxe, from 75%) -> RAGE (sword + ghost rage, from 25%)
##   act:    CHASE -> ATTACK (the IronKing plays WINDUP -> HOLD -> STRIKE (-> AGAIN -> STRIKE) -> RECOVER) -> REST -> ...
##           and once per phase change: CHANGE (he melts into ghost bubbles and comes back elsewhere with the next
##           weapon, owner Nov 29), nothing else happens meanwhile.
## Every attack is one row of numbers in MOVES, so tuning his timing is changing numbers, not code.

enum Phase { GUARD, AXE, RAGE }
enum Act { CHASE, ATTACK, REST, CHANGE }

## Each attack: the dwarf move it reuses, how long each stage takes (s), where the blow lands (the floor marker), and
## what hurts. windup + hold = the tell: at least 0.9 s for the hammer and the axe (slower than any monster's, owner
## Nov 29); the rage sword is quicker (owner: "faster than his shield bash, slower than the player's dwarf"), >= MIN_TELL.
##   anim: "bash" / "smash" = the dwarf's one-handed moves, "great_chop" / "great_spin" = the great axe's,
##         "dash" = UAL 2 Shield_Dash, "slash" = the dwarf's sword combo (hit 1, hit 2), "sword_dash" = UAL 2
##         Sword_Dash (a stepping lunge).  peak: how far through the move his wind-up is at its top.
##   arms: what he holds ("shield" = hammer + shield, "axe", "sword").  hurts: his hit shapes that do the hurting
##         ("weapon", "shield", "body"; HitShapes parts).  combo: blows in a row (the 2nd's wind-up takes `gap` s).
##   run: m he moves forward during the blow (the charge: up to you, `reach` at most).
##   hit: how far through the move the blow lands (the dwarf's swings: 0.40; Sword_Dash stabs at 0.215, the spin's
##        circle ends at 0.60). Measured with `ironhits` (DEBUG_REACH), Nov 29.
##   lands: where his hurting part really is when the blow lands, from where he stood (m, x = to his right, y = ahead;
##          a run adds to `ahead`). He turns so THIS spot is on you, not his nose (the axe lands 0.9 m to his right).
##   shape: the floor warning, drawn round where it really lands: "wedge" (`deg` wide, `reach` long), "lane" (`wide`,
##          from him to `reach` past the landing spot), "circle" (`reach` round the landing spot), "ring" (all round
##          him, `reach`).  parry "roll" = it can't be blocked: its mark is RED.
const MOVES := {
	"bash": {name = "Shield Bash", phase = [Phase.GUARD], arms = "shield", anim = "bash", peak = 0.30,
		windup = 0.55, hold = 0.45, strike = 0.22, recover = 0.85, run = 1.0, hurts = ["shield"], lands = Vector2(0.4, 0.85),
		shape = "wedge", reach = 2.6, deg = 80.0, damage = 20, type = "blunt", push = 3.0, parry = "any",
		want = [0.6, 2.2]},
	"charge": {name = "Shield Charge", phase = [Phase.GUARD], arms = "shield", anim = "dash", peak = 0.10,
		windup = 0.5, hold = 0.75, strike = 0.8, recover = 1.0, hurts = ["shield", "body"],
		lands = Vector2(-0.35, 1.5), shape = "lane", reach = 0.5, wide = 1.8, run_max = 8.0, damage = 30, type = "blunt", kd = true, parry = "roll",
		want = [5.0, 12.0]},
	"slam": {name = "Hammer Slam", phase = [Phase.GUARD], arms = "shield", anim = "smash", peak = 0.30,
		windup = 0.7, hold = 0.65, strike = 0.18, recover = 1.25, hurts = ["weapon"],
		lands = Vector2(0.0, 3.2), shape = "circle", reach = 1.3, damage = 35, type = "blunt", kd = true,
		parry = "shield", want = [2.6, 4.0]},
	"chop": {name = "Greataxe Chop", phase = [Phase.AXE], arms = "axe", anim = "great_chop", peak = 0.31,
		windup = 0.6, hold = 0.45, strike = 0.2, recover = 1.0, hurts = ["weapon"],
		hit = 0.41, lands = Vector2(0.9, 2.3), shape = "lane", reach = 0.7, wide = 1.4, damage = 40, type = "slash",
		parry = "any", want = [1.6, 3.0]},
	"spin": {name = "Greataxe Spin", phase = [Phase.AXE], arms = "axe", anim = "great_spin", peak = 0.31,
		windup = 0.7, hold = 0.6, strike = 0.9, recover = 1.3, hurts = ["weapon"],  # (F1299: strike was 0.45, "far too fast")
		hit = 0.60, lands = Vector2.ZERO, shape = "ring", reach = 3.0, damage = 30, type = "slash", parry = "shield",
		want = [1.0, 2.8]},
	# Phase 3, the sword (owner Nov 29: one-handed but big; two quick side slashes, then a stepping lunge).
	"slash": {name = "Sword Slashes", phase = [Phase.RAGE], arms = "sword", anim = "slash", peak = 0.25,
		windup = 0.45, hold = 0.25, strike = 0.18, recover = 0.9, combo = 2, gap = 0.4, hurts = ["weapon"],
		lands = Vector2(0.0, 1.5), shape = "wedge", reach = 2.5, deg = 150.0, damage = 25, type = "slash", parry = "any",
		want = [0.4, 2.2]},
	"lunge": {name = "Sword Lunge", phase = [Phase.RAGE], arms = "sword", anim = "sword_dash", peak = 0.16,
		windup = 0.5, hold = 0.3, strike = 0.3, recover = 1.0, run = 2.2, run_max = 3.2, hurts = ["weapon"],
		hit = 0.215, lands = Vector2(0.3, 1.8), shape = "lane", reach = 0.6, wide = 1.3, damage = 35, type = "pierce",
		parry = "any", want = [2.0, 5.0]},
	# He breaks into ghost dots, gathers RUSH_FROM m behind you, then lunges at once (a short tell).
	"rush": {name = "Fade and Rush", phase = [Phase.RAGE], arms = "sword", anim = "sword_dash", peak = 0.16,
		windup = 0.35, hold = 0.25, strike = 0.42, recover = 1.0, fade = 1.2, run = 2.2, run_max = 6.0, hurts = ["weapon"],
		hit = 0.215, lands = Vector2(0.3, 1.8), shape = "lane", reach = 0.6, wide = 1.3, damage = 35, type = "pierce",
		parry = "any",
		want = [0.0, 30.0]},
}
const ORDERS := {Phase.GUARD: ["bash", "slam", "charge"], Phase.AXE: ["chop", "spin"], Phase.RAGE: ["slash", "lunge"]}
const AXE_AT := 0.75  ## health share where he vanishes and comes back with the greataxe
const RAGE_AT := 0.25  ## ... and with the sword, in ghost rage
const MIN_TELL := 0.5  ## no tell is ever shorter (design 8.2)
const RUSH_EVERY := 0.08  ## phase 3: a Fade and Rush after every 8% of his health
const RUSH_FROM := 7.0  ## m behind you he gathers again (his lunge reaches you from there; F1303: was 3.2, "he should dash a lot further")
const WALK := 3.0  ## m/s (phase 3: RAGE_WALK; F1302: was 2.2 / 2.8, "quite slow")
const RAGE_WALK := 3.6
const REST := 0.6  ## s he stands between attacks (after the recovery)
const CHANGE_TIME := 2.6  ## s the phase change takes (no harm meanwhile)
const CHANGE_FROM := 6.0  ## m from you he comes back after a phase change (to one side)
const RING_TIME := 4.0  ## phase 3: the ghost-fire ring left where a sword blow lands
const RING_RADIUS := 1.6
const RING_DPS := 10.0

var phase := Phase.GUARD
var act := Act.CHASE
var health := 1.0  ## 0..1 (the host's real number comes from his hits; the moves test sets it)
var _timer := 0.0
var _turn := 0  ## which attack is next in its phase's order
var _rush_mark := RAGE_AT  ## health at the last Fade and Rush
var _uid := 0
var _side := 1.0  ## which side of you he comes back on after a phase change (takes turns)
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
		_timer = CHANGE_TIME
		_turn = 0
		_uid += 1
		var to := change_spot(me, target, _side)
		_side = -_side
		return {uid = _uid, what = "phase", phase = phase, pos = me, to = to, yaw = _yaw_to(to, target)}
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
	var list: Array = ORDERS[phase]
	return list[_turn % list.size()]


static func phase_for(h: float) -> Phase:
	if h <= RAGE_AT:
		return Phase.RAGE
	if h <= AXE_AT:
		return Phase.AXE
	return Phase.GUARD


## The move order everyone plays: which attack, where he stands and faces (he never turns during it: a blow you see
## coming must not follow you round), and each stage's seconds (phase 3's tells already shortened).
func order(what: String, me: Vector3, target: Vector3) -> Dictionary:
	var m: Dictionary = MOVES[what]
	_uid += 1
	var o := {uid = _uid, what = what, phase = phase, pos = me, yaw = 0.0,
		windup = float(m.windup), hold = float(m.hold), strike = float(m.strike), recover = float(m.recover),
		fade = float(m.get("fade", 0.0)), floor_y = target.y}  # (floor_y: the dwarf's feet, the lunge aims from there)
	if what == "rush":  # (he gathers RUSH_FROM m BEHIND you: past you, on the far side from where he was;
		# owner Nov 30: "he should appear behind you")
		var on := (target - me) * Vector3(1, 0, 1)
		on = on.normalized() if on.length() > 0.1 else Vector3.FORWARD
		o.from = me
		o.pos = target + on * RUSH_FROM
	var dist := (target - Vector3(o.pos)) * Vector3(1, 0, 1)
	if what == "charge":  # (he runs right up to you and his shield goes 1 m past you, never more than run_max)
		o.run = clampf(dist.length() + 1.0 - float(m.lands.y), 3.0, float(m.run_max))
	elif m.has("run_max"):  # (the lunge: he steps just far enough that the stab lands on you)
		# (at least half a metre: robots Nov 30, from 2 m away his old 0.8 m step took him so close you stood inside
		# the blade's near end, and it missed)
		o.run = clampf(dist.length() - float(m.lands.y), 0.5, float(m.run_max))
	elif m.has("run"):
		o.run = float(m.run)
	# He turns so the spot his weapon really lands on is on you (owner Nov 29: the real weapon hit box decides).
	o.yaw = _yaw_to(o.pos, target) + aim_turn(what, float(o.get("run", 0.0)))
	if m.has("combo"):
		o.combo = int(m.combo)
		o.gap = float(m.gap)
	o.rings = phase == Phase.RAGE
	return o


static func tell(o: Dictionary) -> float:
	return float(o.windup) + float(o.hold)


## Seconds from the order to the (first) blow landing.
static func hit_time(o: Dictionary) -> float:
	return float(o.get("fade", 0.0)) + tell(o) + float(o.strike)


## The combo's later blows: their wind-up and the blow again.
static func more(o: Dictionary) -> float:
	return (int(o.get("combo", 1)) - 1) * (float(o.get("gap", 0.0)) + float(o.strike))


## Seconds the whole order takes, the recovery included.
static func length(o: Dictionary) -> float:
	if o.what == "phase":
		return CHANGE_TIME
	return hit_time(o) + more(o) + float(o.recover)


## Where he comes back after a phase change: CHANGE_FROM m from you, off to one side of the line between you.
static func change_spot(me: Vector3, target: Vector3, side: float) -> Vector3:
	var d := (me - target) * Vector3(1, 0, 1)
	d = d.normalized() if d.length() > 0.1 else Vector3.BACK
	var across := Vector3(-d.z, 0.0, d.x) * side
	return target + (d * 0.5 + across).normalized() * CHANGE_FROM


## A blow that can't be blocked or parried (only rolled out of): its warning is red (owner Nov 29).
static func unblockable(what: String) -> bool:
	return MOVES.has(what) and MOVES[what].parry == "roll"


static func forward(o: Dictionary) -> Vector3:
	return Vector3(-sin(float(o.yaw)), 0.0, -cos(float(o.yaw)))


## How far he turns left so a blow landing to his right lands on you (radians).
static func aim_turn(what: String, run: float) -> float:
	var l: Vector2 = MOVES[what].get("lands", Vector2.ZERO)
	if l.length() < 0.05:
		return 0.0
	return atan2(l.x, l.y + run)


## The way from him to where his blow lands (yaw, dir) and how far (m).
static func aim(o: Dictionary) -> Dictionary:
	var run := float(o.get("run", 0.0))
	var l: Vector2 = MOVES[o.what].get("lands", Vector2.ZERO)
	var yaw := float(o.yaw) - aim_turn(o.what, run)
	return {yaw = yaw, dir = Vector3(-sin(yaw), 0.0, -cos(yaw)), far = Vector2(l.x, l.y + run).length()}


## How far through the move its blow lands (the clip's share).
static func hit_at(what: String) -> float:
	return float(MOVES[what].get("hit", 0.40)) if MOVES.has(what) else 0.40


## Where the blow's floor marker sits: its middle, size (m: x across, y along), shape, and which way it points (yaw).
static func marker(o: Dictionary) -> Dictionary:
	var mk := _marker(o)
	mk.red = unblockable(o.what)
	return mk


static func _marker(o: Dictionary) -> Dictionary:
	var m: Dictionary = MOVES[o.what]
	var a := aim(o)
	var reach := float(m.reach)
	var pos: Vector3 = o.pos
	match String(m.shape):
		"lane":
			var lane := float(a.far) + reach
			return {shape = "lane", at = pos + a.dir * (lane * 0.5), size = Vector2(float(m.wide), lane), grow_from = pos, yaw = a.yaw}
		"circle":
			return {shape = "circle", at = pos + a.dir * float(a.far), size = Vector2.ONE * reach * 2.0, yaw = a.yaw}
		"wedge":
			return {shape = "wedge", at = pos, size = Vector2.ONE * reach * 2.0, deg = float(m.deg), yaw = a.yaw}
	return {shape = "circle", at = pos, size = Vector2.ONE * reach * 2.0, yaw = a.yaw}


## Phase 3: where the ghost-fire ring is left (where the sword lands).
static func ring_spot(o: Dictionary) -> Vector3:
	var a := aim(o)
	return Vector3(o.pos) + a.dir * float(a.far)


static func _yaw_to(me: Vector3, target: Vector3) -> float:
	var d := (target - me) * Vector3(1, 0, 1)
	return atan2(-d.x, -d.z) if d.length() > 0.05 else 0.0
