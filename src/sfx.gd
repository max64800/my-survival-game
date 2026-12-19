class_name Sfx
## Plays sound effects from assets/sfx (CC0 sounds by Kenney, see CREDITS.md).
## Each sound has a few variants (name_0.ogg, name_1.ogg…); one is picked at random with
## a small random pitch so repeated hits don't sound like a machine gun.
##   Sfx.play("dig_rock", where)  → a sound in the 3D world
##   Sfx.ui("open")               → a flat interface sound

const FOLDER := "res://assets/sfx/"
const MAX_VARIANTS := 4
## Sounds the owner cut on the fight sound page (F1328/F1329, Dec 11): their files are gone, so every call to them
## plays nothing. Old calls can stay; the sound checks skip these names. Never add their files back.
const CUT := ["thud", "hit_blunt"]
## Pre-mixed recordings. One player per cue, even for layered impacts.
const COMBAT := [
	"swing_light", "swing_heavy", "sword_cut", "hit", "hit_heavy", "hit_axe", "hit_axe_2h", "hit_spear",
	"hit_mace", "hit_warhammer", "block_thud", "parry_clash", "hurt", "bones_hurt",
	"bat_hit", "bat_hurt", "beetle_hurt", "snail_hurt", "spider_hurt", "shell_clank",
	"ghost_hit", "ghost_strike",
]
static var _last_take := {}

static var _streams := {}  ## name -> Array[AudioStream]
static var muted := false  ## tests and the autopilot can turn sounds off


static func _variants(name: String) -> Array:
	if not _streams.has(name):
		var t0 := Time.get_ticks_usec()
		var list := []
		for i in MAX_VARIANTS:
			var path := FOLDER + "%s_%d.ogg" % [name, i]
			if ResourceLoader.exists(path):
				list.append(load(path))
		_streams[name] = list
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		if ms > 20.0:  # F417: a sound read from the drive while playing (not warmed up at loading)
			print("SFX_SLOW_READ %s %.0f ms (%d files)" % [name, ms, list.size()])
	return _streams[name]


## F337: read these sounds' files now (while loading), not on the first time each one plays.
static func warm_up(names: Array) -> void:
	for n: String in names:
		_variants(n)


## Draw uniformly from all takes except the one just heard, without retrying.
static func _take(name: String, list: Array) -> AudioStream:
	if list.size() < 2 or name not in COMBAT:
		return list.pick_random()
	var last: int = _last_take.get(name, -1)
	var index := randi_range(0, list.size() - (2 if last >= 0 else 1))
	if last >= 0 and index >= last:
		index += 1
	_last_take[name] = index
	return list[index]


## A sound at a spot in the world (fades with distance).
## `reach`: metres away it can still be heard (owner, Nov 20: the crushers were heard all over the dungeon).
static func play(name: String, at: Vector3, volume_db: float = 0.0, pitch: float = 1.0, reach: float = 45.0) -> AudioStreamPlayer3D:  ## (returned so a caller can stop it early)
	var tree := Engine.get_main_loop() as SceneTree
	var list := _variants(name)
	if muted or list.is_empty() or tree == null or tree.root == null:
		return null
	var p := AudioStreamPlayer3D.new()
	p.stream = _take(name, list)
	p.volume_db = volume_db
	p.pitch_scale = pitch * randf_range(0.92, 1.08)
	p.bus = SoundSettings.EFFECTS_BUS
	p.unit_size = minf(6.0, reach * 0.4)
	p.max_distance = reach
	tree.root.add_child(p)
	p.global_position = at
	p.play()
	p.finished.connect(p.queue_free)
	return p


## Fade a playing sound out over `time` s, then drop it (a rolling boulder's rumble once it has landed).
static func fade_out(p: AudioStreamPlayer3D, time: float = 0.25) -> void:
	if not is_instance_valid(p):
		return
	var tw := p.create_tween()
	tw.tween_property(p, "volume_db", -60.0, time)
	tw.tween_callback(p.queue_free)


## Keep only the first `keep` s of a playing sound, then fade it (owner, Dec 1, F1028: the boulder's landing "thud" is
## a 3 s rumble; slowed for a deep boulder it rang on 6-8 s and sounded like it was still rolling).
static func cut(p: AudioStreamPlayer3D, keep: float, time: float = 0.3) -> void:
	if not is_instance_valid(p):
		return
	var tw := p.create_tween()
	tw.tween_interval(keep)
	tw.tween_property(p, "volume_db", -60.0, time)
	tw.tween_callback(p.queue_free)


## Is there a sound file by this name? (A new sound can be wired before its file is picked: play `fallback` until then.)
static func has(name: String) -> bool:
	return not _variants(name).is_empty()


## The name if its sound exists, else the fallback (sound round 12: cook / bitten / skill_up).
static func pick(name: String, fallback: String) -> String:
	return name if has(name) else fallback


## A flat sound (menus, your own pickups).
static func ui(name: String, volume_db: float = -4.0, pitch: float = 1.0) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var list := _variants(name)
	if muted or list.is_empty() or tree == null or tree.root == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = _take(name, list)
	p.volume_db = volume_db
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.bus = SoundSettings.EFFECTS_BUS
	tree.root.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
