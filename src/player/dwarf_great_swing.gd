class_name DwarfGreatSwing
extends RefCounted
## How the dwarf holds and swings the great axe and the great maul (F389, owner's decision Nov 20: "use the Lampwick
## Foreman's moves"). The moves are the Foreman's own (the CC0 KayKit Skeletons pack: 2H_Melee_Idle, 2H_Melee_Attack_Chop,
## 2H_Melee_Attack_Spin), copied onto the dwarf's bones by tools/asset_forge/great_kaykit_bake.gd into BAKED:
##  - Stance (standing still, a slow loop), Chop (the light attack), Spin (the heavy attack): owner's pick, chat 11.
##  - Mirrored left <-> right (owner: the LEFT fist at the end of the handle, the RIGHT fist high up near the head; the
##    Foreman holds the end in his right hand), so he winds up over his right shoulder.
##  - Each frame gives every big bone its turn (whole-skeleton space), the hips' place, which way the handle points and
##    which way the blade faces. DwarfFist plays them and then puts both fists on the handle: the left at the end, the
##    right slid up it as far as his short arm reaches (the Foreman's fists are bunched and his left hand lets go in the
##    spin), and keeps the handle out of his body (the keep-out guard).
##  - The game's hit lands at 0.40 of a swing (DwarfFight._impact): each clip is sped up or slowed down so its strike
##    (the axe head's fastest moment, found by the bake) lands right there.
## Walking or running without swinging, the great weapon rests on his right shoulder in one hand (owner, round 3).
## Our own hand-made swings (chats 6-10) are gone; their tools/blender_poses/ files stay, unused.
## By the dwarf-animations Claude, chat 11, Nov 20, 2026.

const BAKED := "res://assets/anim/great_kaykit.json"
const MOVES := ["Chop", "Spin", "Slice", "Stab", "Spinning"]  # (the last 3: the great maul's, owner chat 17)
## The clip second the strike lands (the end of the fastest frames, great_kaykit_bake.gd prints them; the Chop's
## whole downward strike is 2 frames, 0.80-0.87 s): it lands on HIT_AT of the swing.
const STRIKE := {"Chop": 0.87, "Spin": 0.73, "Slice": 0.43, "Stab": 0.40}
## Looping moves: played this many times over the swing (the great maul's whirl, owner chat 17: three turns).
const LOOPS := {"Spinning": 3}
const HIT_AT := 0.40
## Bones the moves turn, parents first (each one's turn is set after its parent's).
const ORDER := ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "Head", "clavicle_l", "upperarm_l",
	"lowerarm_l", "hand_l", "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r", "thigh_l", "calf_l", "foot_l", "ball_l",
	"thigh_r", "calf_r", "foot_r", "ball_r"]
## Walking, these keep the walk (the swing only moves his top half).
const LEGS := ["pelvis", "thigh_l", "calf_l", "foot_l", "ball_l", "thigh_r", "calf_r", "foot_r", "ball_r"]
const BLEND_IN := 0.10  ## share of a swing spent easing in from wherever he was
const RETURN := 6.0  ## how fast he eases back to the stance after a swing (per second)
## The fists: the right one as far up the handle as this, if his arm reaches (owner: "high up, near the head").
const GAP := 0.46

static var _clips := {}  ## name -> [length (s), frames per second, [pose, ...]]


static func _load() -> void:
	if not _clips.is_empty() or not FileAccess.file_exists(BAKED):
		return
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(BAKED))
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
			var w: Array = f.weapon
			var pp: Array = f.pelvis
			poses.append({bones = bones, pelvis = Vector3(pp[0], pp[1], pp[2]),
				handle = Vector3(w[3], w[4], w[5]).normalized(), edge = -Vector3(w[0], w[1], w[2]).normalized()})
		_clips[clip] = [float(all[clip].length), fps, poses]


static func has_moves() -> bool:
	_load()
	return _clips.has("Stance")


## A baked clip's own length (s; 1 if it isn't there).
static func clip_length(clip: String) -> float:
	_load()
	return float(_clips[clip][0]) if _clips.has(clip) else 1.0


## The pose `sec` seconds into a baked clip (between two frames).
static func clip_pose(clip: String, sec: float) -> Dictionary:
	_load()
	if not _clips.has(clip):
		return {}
	var c: Array = _clips[clip]
	var poses: Array = c[2]
	var f := clampf(sec, 0.0, float(c[0])) * float(c[1])
	var i := clampi(int(floor(f)), 0, poses.size() - 1)
	var j := mini(i + 1, poses.size() - 1)
	return blend(poses[i], poses[j], f - float(i))


## The standing stance, `clock` seconds into its slow loop.
static func stance(clock: float) -> Dictionary:
	_load()
	if not _clips.has("Stance"):
		return {}
	return clip_pose("Stance", fposmod(clock, float(_clips["Stance"][0])))


## The swing `move` at `t` (0..1 of the swing): the clip's strike lands at HIT_AT.
static func swing(move: String, t: float) -> Dictionary:
	_load()
	if not _clips.has(move):
		return {}
	if LOOPS.has(move):  # (round and round: no single strike moment)
		var length := float(_clips[move][0])
		return clip_pose(move, fposmod(clampf(t, 0.0, 0.999) * float(LOOPS[move]) * length, length))
	return clip_pose(move, clip_time(move, t))


## F1345 (owner, Dec 11, Root Mine: "I click and then he only starts spinning with a good 1 second delay"): the
## dwarf's own great-axe spin skips the clip's slow lean-back (its first `skip` s) and moves from the first frame,
## at an even speed into the blow, which lands at `hit_at` of the swing (not HIT_AT). The Iron King keeps the full
## slow wind-up: his is a warning you need to see (DwarfRig.quick_great = false).
const QUICK := {"Spin": {skip = 0.40, hit_at = 0.22}}


## The share of the swing the blow lands at, for the dwarf's own swings (DwarfFight times its hit with it).
static func hit_share(move: String) -> float:
	return float(QUICK[move].hit_at) if QUICK.has(move) else HIT_AT


## Like swing(), but the quick version of a QUICK move (else the same as swing()).
static func swing_quick(move: String, t: float) -> Dictionary:
	_load()
	if not QUICK.has(move) or not _clips.has(move):
		return swing(move, t)
	return clip_pose(move, quick_time(move, t))


## Where in the clip (s) the quick swing's share `t` falls: from `skip` to the strike at an even speed, then the rest.
static func quick_time(move: String, t: float) -> float:
	var q: Dictionary = QUICK[move]
	var length := float(_clips[move][0]) if _clips.has(move) else 1.0
	var hit := float(STRIKE.get(move, length * HIT_AT))
	var skip := float(q.skip)
	var at := float(q.hit_at)
	if t <= at:
		return lerpf(skip, hit, clampf(t / at, 0.0, 1.0))
	var v := clampf((t - at) / (1.0 - at), 0.0, 1.0)
	return hit + (length - hit) * (v + SETTLE * v * (1.0 - v))


## Where in the clip (s) the swing's share `t` falls: up to the strike, then the rest of the clip.
static func clip_time(move: String, t: float) -> float:
	var length := float(_clips[move][0]) if _clips.has(move) else 1.0
	return rhythm_time(float(STRIKE.get(move, length * HIT_AT)), length, t, HIT_AT)


## F786 (owner, Nov 23): swings with rhythm. The blow still lands at `hit_at` of the swing (game timing unchanged), but
## the wind-up starts slow and speeds into a very fast strike, and the recovery follows through at 1.5x, then settles to
## half speed (not to a stop: the ease back to his own arms then starts without a jolt, test_ghost's mace check).
const RHYTHM := 2.0  ## 1 = the old even speed; 2 = the strike plays twice as fast as an even swing
const SETTLE := 0.5  ## 0 = the old even recovery; 0.5 = 1.5x right after the blow, 0.5x at its end
static func rhythm_time(hit: float, length: float, t: float, hit_at: float) -> float:
	if t <= hit_at:
		return hit * pow(clampf(t / hit_at, 0.0, 1.0), RHYTHM)
	var v := clampf((t - hit_at) / (1.0 - hit_at), 0.0, 1.0)
	return hit + (length - hit) * (v + SETTLE * v * (1.0 - v))


## A pose part of the way from `a` to `b` (k 0..1): every bone turns the short way.
static func blend(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	if a.is_empty():
		return b
	if b.is_empty():
		return a
	var bones := {}
	for n: String in b.bones:
		bones[n] = (a.bones.get(n, b.bones[n]) as Quaternion).slerp(b.bones[n], k)
	var out := {bones = bones, pelvis = (a.pelvis as Vector3).lerp(b.pelvis, k),
		handle = (a.handle as Vector3).slerp(b.handle, k).normalized(), edge = (a.edge as Vector3).slerp(b.edge, k).normalized()}
	if a.has("tip") or b.has("tip"):  # (the one-handed video moves' weapon tip spot: DwarfFist._one_aim)
		out["tip"] = (a.get("tip", b.get("tip")) as Vector3).lerp(b.get("tip", a.get("tip")), k)
	return out
