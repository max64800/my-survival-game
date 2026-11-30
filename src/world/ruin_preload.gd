class_name RuinPreload
extends Node
## F748 part 2 (owner, Nov 29: "build ruins and the tower during the loading screen, like dungeons"): in a brand-new
## world, every ruin still waiting to be built gets a temporary VoxelViewer (an invisible "eye" that makes the rock
## load there). Each ruin then builds itself the normal way (RuinTower._process: wait -> carve -> build), all behind
## the loading screen, and main.gd waits for `done` before the look warm-up (so the ruins' looks get warmed too).
## Older worlds are left alone (owner: new worlds only): their ruins still build when someone comes near.
## Host only (ruins are built by the host and sent to friends like any building). `noruinload` skips it (to compare).

const GIVE_UP_S := 300.0  ## after this, stop waiting: what isn't built yet builds when someone comes near (as before)
const EYE_MARGIN := 4.0  ## the eye sees this far past the corners of the box each ruin waits for

var auth: GameAuthority
var done := false
var _ruins: Array = []   ## [RuinTower, VoxelViewer]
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
		_ruins.append([r, null])  # (its eye comes when it's this ruin's turn: _give_eye)
	_total = _ruins.size()
	print("RUIN_PRELOAD %d ruins to build behind the loading screen" % _total)
	if _total == 0:
		done = true
		set_process(false)


## F748: one ruin at a time gets an eye. With all 12 at once, three ruins dug 7,000-11,000 balls of rock each at the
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


## 0..1: how many of the ruins are built (for the loading bar).
func progress() -> float:
	if _total == 0:
		return 1.0
	return 1.0 - float(_ruins.size()) / float(_total)


func _process(_delta: float) -> void:
	for i in range(_ruins.size() - 1, -1, -1):
		var r = _ruins[i][0]
		if not is_instance_valid(r) or r._state == "done":
			print("RUIN_PRELOAD %s stands after %.1f s" % [r.name if is_instance_valid(r) else "a ruin", (Time.get_ticks_msec() - _t0) / 1000.0])
			if _ruins[i][1]:
				(_ruins[i][1] as Node).queue_free()  # this ruin stands: its eye can go
			_ruins.remove_at(i)
	if not _ruins.is_empty() and _ruins[0][1] == null:
		_give_eye(_ruins[0])
	var secs := (Time.get_ticks_msec() - _t0) / 1000.0
	if _ruins.is_empty() or secs > GIVE_UP_S:
		if not _ruins.is_empty():
			var left := []
			for e in _ruins:
				left.append("%s (%s)" % [(e[0] as Node).name, e[0]._state])
			push_warning("RUIN_PRELOAD gave up after %.0f s: %s build when someone comes near" % [secs, ", ".join(left)])
		for e in _ruins:
			if e[1]:
				(e[1] as Node).queue_free()
		_ruins.clear()
		print("RUIN_PRELOAD %d ruins built in %.1f s" % [_total, secs])
		done = true
		set_process(false)

