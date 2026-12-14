class_name DwarfOneSwing
extends RefCounted
## How the dwarf swings the sword and the mace (F389, owner Nov 20: "do the same for the sword and the mace", he didn't
## like their old moves). The moves are the KayKit Skeletons warrior's one-handed ones (CC0, the same pack as the great
## axe's: DwarfGreatSwing), copied onto the dwarf's bones by tools/asset_forge/one_kaykit_bake.gd into BAKED:
##   Chop, SliceDiag, SliceFlat, Stab, JumpChop, BlockAttack (1H_Melee_Attack_*, Block_Attack).
## Not mirrored (the pack holds one-handed weapons in the right hand too). Each frame: every big bone's turn
## (whole-skeleton space), the hips' place, which way the handle points and which way the blade's edge faces.
## DwarfRig.one_pose plays them ("o/" clips) and DwarfFist lays the weapon in the right fist by them; standing, walking
## and blocking stay the dwarf's own (only the swings are the pack's). The game's hit lands at HIT_AT of a swing: each
## clip is sped up or slowed down so its strike (the weapon tip's fastest moment, found by the bake) lands right there.
## By the dwarf-animations Claude, chat 12, Nov 20, 2026.

## The owner's OWN filmed combos (F389 chat 13, owner Nov 20: "copy my videos"; IMG_4428 sword, IMG_4429 mace), copied
## by tools/mocap/one_hand_targets.py (his tracked moves -> bone directions) + tools/asset_forge/one_video_bake.gd into
## BAKED_VIDEO: SwordHit1-3, MaceHit1-3 (one light combo: click, click, click). The same frame layout.
const BAKED := "res://assets/anim/one_kaykit.json"
const BAKED_VIDEO := "res://assets/anim/one_video.json"
const BAKED_UAL := "res://assets/anim/one_ual.json"  ## Quaternius UAL 2 sword moves (chat 14, tools/asset_forge/one_ual_bake.gd)
const MOVES := ["Chop", "SliceDiag", "SliceFlat", "Stab", "JumpChop", "BlockAttack",
	"SwordHit1", "SwordHit2", "SwordHit3", "MaceHit1", "MaceHit2", "MaceHit3", "UalCombo", "UalA", "UalB", "UalC", "UalHeavy",
	"UalHit1", "UalHit2", "UalHit3", "UalHeavyHit", "UalMace1", "UalMace2", "UalMace3", "UalMace4"]
const HIT_AT := 0.40
const BLEND_IN := 0.12  ## share of a swing spent easing in from wherever his arms were
const BLEND_OUT := 0.18  ## s easing back to his own arms after a swing

static var _clips := {}  ## name -> [length (s), frames per second, strike (s), [pose, ...]]


static func _load() -> void:
	if not _clips.is_empty():
		return
	for file: String in [BAKED, BAKED_VIDEO, BAKED_UAL]:
		_load_file(file)


static func _load_file(file: String) -> void:
	if not FileAccess.file_exists(file):
		return
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not all is Dictionary:
		return
	var fps := float((all as Dictionary).get("fps", 30.0))
	for clip: String in all:
		if not all[clip] is Dictionary:
			continue
		var poses: Array = []
		for f: Dictionary in all[clip].frames:
			var bones := {}
			for b: String in f.bones:
				var q: Array = f.bones[b]
				bones[b] = Quaternion(q[0], q[1], q[2], q[3]).normalized()
			var h: Array = f.handle
			var e: Array = f.edge
			var pp: Array = f.pelvis
			var pose := {bones = bones, pelvis = Vector3(pp[0], pp[1], pp[2]),
				handle = Vector3(h[0], h[1], h[2]).normalized(), edge = Vector3(e[0], e[1], e[2]).normalized()}
			if f.has("tip"):  # (the owner's filmed moves: the weapon tip's spot against his body, chat 13)
				var r: Array = f.tip
				pose["tip"] = Vector3(r[0], r[1], r[2])
			poses.append(pose)
		_clips[clip] = [float(all[clip].length), fps, float(all[clip].strike), poses]


static func has_move(move: String) -> bool:
	_load()
	return _clips.has(move)


## A baked clip's own length (s; 1 if it isn't there).
static func clip_length(clip: String) -> float:
	_load()
	return float(_clips[clip][0]) if _clips.has(clip) else 1.0


## The swing `move` at `t` (0..1 of the swing): the clip's strike lands at HIT_AT.
static func swing(move: String, t: float, steady_arc := false) -> Dictionary:
	_load()
	if not _clips.has(move):
		return {}
	var c: Array = _clips[move]
	var length := float(c[0])
	var sec := DwarfGreatSwing.rhythm_time(float(c[2]), length, t, HIT_AT)
	var poses: Array = c[3]
	var f := clampf(sec, 0.0, length) * float(c[1])
	if steady_arc and move.begins_with("Ual"):
		f = _arc_frame(move, poses, float(c[2]) * float(c[1]), t)
	var i := clampi(int(floor(f)), 0, poses.size() - 1)
	var j := mini(i + 1, poses.size() - 1)
	return DwarfGreatSwing.blend(poses[i], poses[j], f - float(i))


# The baked combo clips can rotate through most of a cut in two game frames.
# Distribute the motion on either side of contact separately. A small time
# component preserves anticipation even when the weapon barely moves.
static var _arcs := {}


static func _arc_frame(move: String, poses: Array, contact: float, t: float) -> float:
	if not _arcs.has(move):
		var cumulative := PackedFloat32Array([0.0])
		for i in range(1, poses.size()):
			var prev: Vector3 = poses[i - 1].handle
			cumulative.append(cumulative[i - 1] + 0.06 + prev.angle_to(poses[i].handle))
		_arcs[move] = cumulative
	var arc: PackedFloat32Array = _arcs[move]
	var hit := clampi(roundi(contact), 0, arc.size() - 1)
	var distance: float
	if t <= HIT_AT:
		var wind := clampf(t / HIT_AT, 0.0, 1.0)
		distance = arc[hit] * wind * (0.68 + 0.32 * wind)
	else:
		var settle := clampf((t - HIT_AT) / (1.0 - HIT_AT), 0.0, 1.0)
		distance = lerpf(arc[hit], arc[-1], settle * (1.45 - 0.45 * settle))
	var end := clampi(arc.bsearch(distance), 1, arc.size() - 1)
	return end - 1 + inverse_lerp(arc[end - 1], arc[end], distance)
