class_name SpinGrip
extends SkeletonModifier3D
## The Bell-Ringer's Hammer Whirl (F1233, owner Dec 8: "the hammer is just above his head"). The pack's
## 2H_Melee_Attack_Spin holds the weapon upright, so his long bell-hammer stood straight up over his head while he
## turned. While that move plays, this turns his weapon hand so the hammer points straight out from his body (level,
## a little down): it sweeps round him like a real spin. Faded in and out by how far into the move he is.
##
## The pattern: a SkeletonModifier3D (like ShieldArm) that writes one bone (handslot.r) after the AnimationPlayer.

const CLIP := "2H_Melee_Attack_Spin"
const FULL := Vector2(0.45, 1.35)  ## s into the move it holds the hammer fully out (the whirl is 0.62-1.25: CreatureRig.WHIRL)
const FADE := 0.25  ## s it takes to turn the hammer out before FULL.x and back after FULL.y
const DROOP := 0.12  ## how far below level the head points (0 = level)

var ap: AnimationPlayer
var _hand := -1
var _hips := -1
var _axis := Vector3.UP  ## the hammer's shaft (hand to head) in the hand socket's own space


## False when the model has no weapon hand or no hammer to measure.
func setup(player: AnimationPlayer, sk: Skeleton3D, tips: Array[Vector3]) -> bool:
	ap = player
	_hand = sk.find_bone("handslot.r")
	_hips = sk.find_bone("hips")
	if _hand < 0 or tips.is_empty() or not ap.has_animation(CLIP):
		return false
	var mid := Vector3.ZERO
	for t in tips:
		mid += t
	if mid.length() < 0.001:
		return false
	_axis = mid.normalized()
	return true


## How much it turns the hammer out at `t` s into the spin (0..1).
static func weight_at(t: float) -> float:
	if t < FULL.x - FADE or t > FULL.y + FADE:
		return 0.0
	if t < FULL.x:
		return smoothstep(FULL.x - FADE, FULL.x, t)
	if t > FULL.y:
		return 1.0 - smoothstep(FULL.y, FULL.y + FADE, t)
	return 1.0


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or ap == null or _hand < 0 or ap.current_animation != CLIP:
		return
	var w := weight_at(ap.current_animation_position)
	if w <= 0.0:
		return
	var g := sk.get_bone_global_pose(_hand)
	var centre := sk.get_bone_global_pose(_hips).origin if _hips >= 0 else Vector3.ZERO
	var out := g.origin - centre
	out.y = 0.0
	if out.length() < 0.05:
		out = Vector3(0, 0, 1)
	var want := (out.normalized() + Vector3.DOWN * DROOP).normalized()
	var now := (g.basis * _axis).normalized()
	var turn := Quaternion(now, want) if now.dot(want) > -0.999 else Quaternion(Vector3.UP, PI)
	turn = Quaternion.IDENTITY.slerp(turn, w)
	sk.set_bone_global_pose(_hand, Transform3D(Basis(turn) * g.basis, g.origin))
