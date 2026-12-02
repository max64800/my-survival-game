class_name StunFeel
extends Node
## F1133 (owner, Dec 2: "there is no warning"): what you feel as your own stun meter fills.
## - The screen edges go hazy (ScreenEdgeFlash.set_daze): a little from WARN_AT full, all the way while stunned.
## - Your ears ring (ear_ring_0, made from our real sword-clash recording): faint from RING_FROM full, louder near
##   the top, loud the moment you're stunned, then it fades as you get up.
## Only your own dwarf (the HUD calls it for the local player).

const WARN_AT := 0.5  ## the meter share where the purple edges start (the stun circle throbs from here too)
const WARN_HAZE := 0.65  ## how purple/hazy at a nearly full meter (stunned = 1, the whole look)
## (Round 2, owner Dec 2: "I can only see the outer layer at 85% ... the closer to 100%, the faster, the more purple
## you see, and at 100% the entire debuff": it starts at half, grows the closer it gets, and beats faster.)
const BEAT_HZ := Vector2(1.2, 6.0)  ## how fast the purple beats at WARN_AT .. a full meter
const BEAT_STUNNED_HZ := 1.0
const RING_FROM := 0.55
const RING_DB := Vector2(-34.0, -16.0)  ## ringing volume at RING_FROM .. a full meter
const RING_STUNNED_DB := -9.0
const RING_FADE := 18.0  ## dB per second it moves toward the volume it should have

var _player: AudioStreamPlayer
var _db := -80.0


static func daze_level(fight: DwarfFight) -> float:
	if fight == null:
		return 0.0
	if fight.is_stunned():
		return 1.0
	return pow(warn(fight), 1.4) * WARN_HAZE


## 0 below WARN_AT, 1 at a full meter: how close the stun is.
static func warn(fight: DwarfFight) -> float:
	if fight == null:
		return 0.0
	return clampf((fight.stun_meter.fraction() - WARN_AT) / (1.0 - WARN_AT), 0.0, 1.0)


## How fast the purple edges beat (per second).
static func beat_hz(fight: DwarfFight) -> float:
	if fight != null and fight.is_stunned():
		return BEAT_STUNNED_HZ
	return lerpf(BEAT_HZ.x, BEAT_HZ.y, warn(fight))


## How loud the ringing should be (dB, -80 = off).
static func ring_db(fight: DwarfFight) -> float:
	if fight == null:
		return -80.0
	if fight.is_stunned():
		# loud at the fall, fading away as he gets up
		var k := clampf(fight.stun_left / maxf(fight.stun_total, 0.01), 0.0, 1.0)
		return lerpf(RING_DB.x, RING_STUNNED_DB, k)
	var f := fight.stun_meter.fraction()
	if f < RING_FROM:
		return -80.0
	return lerpf(RING_DB.x, RING_DB.y, (f - RING_FROM) / (1.0 - RING_FROM))


func update(dwarf: Dwarf, delta: float) -> void:
	var want := ring_db(dwarf.fight if dwarf != null else null)
	_db = move_toward(_db, want, RING_FADE * delta * (3.0 if want > _db else 1.0))
	if _db <= -60.0:
		if _player and _player.playing:
			_player.stop()
		return
	if _player == null:
		_player = AudioStreamPlayer.new()
		_player.name = "EarRing"
		var s: AudioStream = load("res://assets/sfx/ear_ring_0.ogg")
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
		_player.stream = s
		_player.bus = SoundSettings.EFFECTS_BUS
		add_child(_player)
	_player.volume_db = _db
	if not _player.playing:
		_player.play()
