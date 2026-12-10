class_name RuinPreload
extends Node
## F748 part 2 + F309: builds the world's ruins so you never see one appear.
## Every ruin still waiting to be built is paused, and this builds them one at a time: it gives that ruin a temporary
## VoxelViewer (an invisible "eye" that makes the rock load there) and runs its steps (RuinTower._process: wait ->
## carve -> build) itself, so it decides how much ruin work each frame gets.
## - Behind the loading screen: fast. main.gd lets you play once the ruins near a player stand (`nearby_done`).
## - While playing (owner, Dec 5: "build the ruins slowly while the player plays; if he gets close, speed up"): the ruin
##   a player is closest to reaching goes first; gentle (a few ms a frame, rock dug in small bites) while everyone is
##   far, full speed when someone heads toward it. A ruin must stand before anyone is SEEN_M from it (fog hides it).
## Any world with unbuilt ruins (also older saves, owner Dec 5). Host only: ruins are built by the host and sent to
## friends like any building. `noruinload` skips it (ruins then build when someone comes near, the old way).

const SEEN_M := 100.0    ## a ruin must stand before any player is this close (past ~90 m the cave's fog hides it)
const START_M := 160.0   ## the loading screen waits for the ruins this close to a player (owner, Dec 5)
const RUSH_M := 60.0     ## someone this far outside SEEN_M (~12 s of running): that ruin builds at full speed
const LOAD_MS := 50.0    ## ruin work per frame behind the loading screen
const PLAY_MS := 3.0     ## ... while playing, nobody near (gentle: one small step a frame)
const RUSH_MS := 16.0    ## ... while someone heads toward it
const PLAY_CARVE := 150  ## while playing: rock balls dug per step (a whole 16 m patch, up to 1,800, took 110-240 ms)
const STUCK_S := 60.0    ## a ruin whose rock never loads goes to the back of the line for this long
const GIVE_UP_S := 300.0 ## the loading screen stops waiting after this; what isn't built goes on while you play
const EYE_MARGIN := 4.0  ## the eye sees this far past the corners of the box each ruin waits for

var auth: GameAuthority
var players: Node        ## main's players_root: every dwarf (where they are decides which ruin goes first)
var playing := false     ## main.gd sets it when the loading screen goes
var done := false        ## every ruin stands
var _ruins: Array = []   ## [RuinTower, VoxelViewer or null, not before (msec)]
var _active: Array = []  ## the entry being built now ([] = none)
var _waited := 0.0       ## how long the active ruin has waited for its rock
var _start_left := -1    ## (loading bar) the most ruins near a player seen still unbuilt
var _total := 0
var _t0 := 0


func _init(p_auth: GameAuthority) -> void:
	auth = p_auth
	name = "RuinPreload"


func _ready() -> void:
	_t0 = Time.get_ticks_msec()
	for c in auth.get_children():
		var r := c as RuinTower
		if r == null or r.is_queued_for_deletion() or not r.is_processing() or r._state != "wait" or r.chest_only:
			continue
		r.set_process(false)  # (this runs its steps from now on)
		_ruins.append([r, null, 0])
	_total = _ruins.size()
	print("RUIN_PRELOAD %d ruins to build" % _total)
	if _total == 0:
		done = true
		set_process(false)


## One ruin at a time gets an eye. With all 12 at once, three ruins dug 7,000-11,000 balls of rock each at the
## same moment and the game froze for 53-63 s in one frame (finished game, Nov 29).
func _give_eye(e: Array) -> void:
	var r: RuinTower = e[0]
	var eye := VoxelViewer.new()
	eye.view_distance = int(ceilf(_reach_of(r) + EYE_MARGIN))
	eye.requires_visuals = true      # the ruin waits for its rock to be drawn (is_area_meshed)
	eye.requires_collisions = false  # (solid rock is the costly part; it comes when someone walks there)
	auth.world.terrain.add_child(eye)
	eye.global_position = r.origin
	e[1] = eye


static func _drop_eye(e: Array) -> void:
	if e[1] and is_instance_valid(e[1]):
		(e[1] as Node).queue_free()
	e[1] = null


## How far from its middle the rock must be loaded before the ruin starts: the far corner of the box it waits for
## (each ruin's REACH / HALF_X + 4 m round, its HEIGHT / WALL_TOP + ground over). Too small an eye and a ruin waits
## forever (first finished-game test: 9 of 12 never started).
static func _reach_of(r: RuinTower) -> float:
	var p: Dictionary = r.plan
	var k: Dictionary = r.get_script().get_script_constant_map()
	var half := maxf(maxf(float(p.get("radius", 18.0)), float(p.get("front", 0.0))), float(k.get("REACH", k.get("HALF_X", 0.0)))) + 4.0
	var up := maxf(maxf(float(p.get("height", 9.0)), float(k.get("HEIGHT", 0.0))), float(k.get("WALL_TOP", 0.0)))
	up += float(k.get("G", 0.0)) + 6.0
	return sqrt(2.0 * half * half + up * up)


## Where every dwarf is (none yet: nowhere, so no ruin counts as near).
func _spots() -> Array:
	var out := []
	if players:
		for d in players.get_children():
			if d is Node3D and is_instance_valid(d):
				out.append((d as Node3D).global_position)
	return out


## How far the nearest dwarf is from this ruin (INF: no dwarf).
static func _near(r: RuinTower, spots: Array) -> float:
	var best := INF
	for p: Vector3 in spots:
		best = minf(best, p.distance_to(r.origin))
	return best


## True once no unbuilt ruin is within START_M of a dwarf: the loading screen can go (or it waited GIVE_UP_S).
func nearby_done() -> bool:
	if done:
		return true
	var spots := _spots()
	var left := 0
	for e in _ruins:
		if is_instance_valid(e[0]) and e[0]._state != "done" and _near(e[0], spots) < START_M:
			left += 1
	_start_left = maxi(_start_left, left)
	if left > 0 and (Time.get_ticks_msec() - _t0) / 1000.0 > GIVE_UP_S:
		push_warning("RUIN_PRELOAD gave up waiting after %.0f s: %d near ruins build while you play" % [GIVE_UP_S, left])
		return true
	return left == 0


## 0..1: how many of the ruins the loading screen waits for stand (for the loading bar).
func progress() -> float:
	if done or _start_left <= 0:
		return 1.0 if done or _start_left == 0 else 0.0
	var left := 0
	var spots := _spots()
	for e in _ruins:
		if is_instance_valid(e[0]) and e[0]._state != "done" and _near(e[0], spots) < START_M:
			left += 1
	return 1.0 - float(left) / float(_start_left)


## Ruins still to build (main.gd prints it when you start playing).
func left() -> int:
	return _ruins.size()


## The ruin a dwarf will reach first (the nearest one); ruins that got stuck wait their turn.
func _most_urgent(spots: Array) -> Array:
	var now := Time.get_ticks_msec()
	var best: Array = []
	var best_d := INF
	for pass_ in 2:  # (second pass: only stuck ones are left, take one anyway)
		for e in _ruins:
			if pass_ == 0 and int(e[2]) > now:
				continue
			var d := _near(e[0], spots)
			if best.is_empty() or d < best_d:
				best = e
				best_d = d
		if not best.is_empty():
			break
	return best


func _process(delta: float) -> void:
	for i in range(_ruins.size() - 1, -1, -1):
		var r = _ruins[i][0]
		if not is_instance_valid(r) or r._state == "done":
			print("RUIN_PRELOAD %s stands after %.1f s%s" % [r.name if is_instance_valid(r) else "a ruin", (Time.get_ticks_msec() - _t0) / 1000.0, "" if playing else " (loading)"])
			_drop_eye(_ruins[i])
			if _ruins[i] == _active:
				_active = []
			_ruins.remove_at(i)
	if _ruins.is_empty():
		print("RUIN_PRELOAD all %d ruins built in %.1f s" % [_total, (Time.get_ticks_msec() - _t0) / 1000.0])
		done = true
		RuinTower.carve_cap = 0
		set_process(false)
		return
	var spots := _spots()
	var best := _most_urgent(spots)
	# A ruin someone is about to reach goes first, unless the one now building is already placing its pieces (they
	# share the Builder's batch: that one finishes first, a few seconds at full speed).
	if _active.is_empty() or (best != _active and _active[0]._state != "build"
			and _near(best[0], spots) - SEEN_M < RUSH_M and _near(_active[0], spots) - SEEN_M >= RUSH_M):
		if not _active.is_empty():
			_drop_eye(_active)
		_active = best
		_waited = 0.0
		_give_eye(_active)
	var r: RuinTower = _active[0]
	var gap := _near(r, spots) - SEEN_M
	var budget := LOAD_MS
	if playing:
		budget = RUSH_MS if gap < RUSH_M else PLAY_MS
	RuinTower.carve_cap = PLAY_CARVE if playing else 0
	if r._state == "wait":
		_waited += delta
		if _waited > STUCK_S and _ruins.size() > 1:
			push_warning("RUIN_PRELOAD %s: its rock didn't load in %.0f s, trying the others first" % [r.name, STUCK_S])
			_active[2] = Time.get_ticks_msec() + int(STUCK_S * 1000.0)
			_drop_eye(_active)
			_active = []
			return
	var t0 := Time.get_ticks_usec()
	var step_delta := delta
	while true:
		var was: String = r._state
		var ts := Time.get_ticks_usec()
		r._process(step_delta)
		if Time.get_ticks_usec() - ts > 500000:  # (F1320 speed check: which ruin step stops the game)
			print("RUIN_PRELOAD slow step: %s %s took %.1f s" % [r.name, was, (Time.get_ticks_usec() - ts) / 1e6])
		step_delta = 0.0
		if not is_instance_valid(r) or r._state == "wait" or r._state == "done":
			break
		if Time.get_ticks_usec() - t0 > budget * 1000.0:
			break
