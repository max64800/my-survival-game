class_name ShieldArm
extends SkeletonModifier3D
## The Prop Warden's plank shield held up in front of him (owner, Nov 21, F548: "no shield showed"). His shield blocks
## most hits from the front (MonsterManager._shield_blocks); this shows it: while he walks at you, stands guard or
## charges, his left arm (the shield is fixed to its forearm) holds the pose of the pack's "Block" move, over whatever
## his legs and right arm are doing. CreatureRig fades it in and out with `influence` (down for his two-handed moves).
##
## The pattern: a SkeletonModifier3D (like the dwarf's DwarfFist) that writes a few bones after the AnimationPlayer.
## (Not an AnimationTree with a filtered blend: the rest of the creature is played straight from code by CreatureRig.)

const CLIP := "Block"
const HOLD_AT := 0.6  ## part of the Block move to hold: the arm is up and steady from about 0.4 on (measured)
const BONES := ["upperarm.l", "lowerarm.l", "wrist.l", "hand.l", "handslot.l"]

var _pose := {}  ## bone index -> rotation from the Block move (the forearm, wrist and hand: in their own space)
var _upper := -1  ## the upper arm: held at the Block move's direction in the body's space (Block also turns his
var _upper_q := Quaternion.IDENTITY  ## chest; copying only the arm's own turn left the shield out at his side)
## The Captain's guard controls both arms. The combat check follows the shield through a sweep.
var _front := false
var _shield_only := false
var _parent := -1  ## the bone above the upper arm (the chest)
var _lower := -1
var _player: AnimationPlayer
var charge_time := 0.0
var brace := 0.0
var _right: Array[int] = []
var _rest: Array[Basis] = []
var _shield_basis: Basis
var _chest_rest: Basis
var _face := Vector3.BACK  ## where the shield's face points now, in the skeleton's space (+Z = where he looks)


## Fixes the arm pose from the model's Block move. False when the model has no Block move or no left arm.
func setup(ap: AnimationPlayer, sk: Skeleton3D) -> bool:
	_player = ap
	if not ap.has_animation(CLIP):
		return false
	var a := ap.get_animation(CLIP)
	var rot := {}  ## bone index -> its rotation in the Block move at HOLD_AT
	for t in a.get_track_count():
		if a.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var i := sk.find_bone(String(a.track_get_path(t).get_concatenated_subnames()))
		if i >= 0:
			rot[i] = a.rotation_track_interpolate(t, a.length * HOLD_AT)
	for bone: String in BONES:
		var i := sk.find_bone(bone)
		if i >= 0 and rot.has(i):
			_pose[i] = rot[i]
	_upper = sk.find_bone(BONES[0])
	if _upper < 0 or not _pose.has(_upper):
		return false
	_pose.erase(_upper)
	var q := Quaternion.IDENTITY  # the upper arm's turn in the skeleton's space: every bone above it, in the Block move
	var b := _upper
	while b >= 0:
		q = Quaternion(rot.get(b, sk.get_bone_rest(b).basis.get_rotation_quaternion())) * q
		b = sk.get_bone_parent(b)
	_upper_q = q
	_face_front(sk)
	influence = 0.0
	return true


## The plank lies flat along his forearm (in the Block move its face pointed up: from the front you saw only its edge).
## Turn the forearm about its own length so the plank's face points straight ahead (+Z: where he looks).
func _face_front(sk: Skeleton3D) -> void:
	var lower := sk.find_bone(BONES[1])
	var mesh := sk.find_child("shield", false, false) as MeshInstance3D
	if lower < 0 or not _pose.has(lower) or mesh == null or mesh.mesh == null:
		return
	var mid := Vector3.ZERO  # the middle of the plank (the mesh is in the skeleton's bind space)
	var verts: PackedVector3Array = mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in verts:
		mid += v
	mid /= maxf(verts.size(), 1)
	var rest := sk.get_bone_global_rest(lower)
	var out := rest.basis.inverse() * (mid - rest.origin)  # from the forearm out to the plank, in the forearm's space
	out.y = 0.0  # (only across the arm: along its length doesn't matter)
	if out.length() < 0.001:
		return
	var g := (_upper_q * Quaternion(_pose[lower])).normalized()  # the forearm in the body's space, held up
	var axis := (g * Vector3.UP).normalized()
	var now := g * out.normalized()
	var want := Vector3.BACK  # (+Z)
	now -= axis * now.dot(axis)
	want -= axis * want.dot(axis)
	if now.length() < 0.001 or want.length() < 0.001:
		return
	_pose[lower] = Quaternion(_pose[lower]) * Quaternion(Vector3.UP, now.signed_angle_to(want, axis))


## Centre a guard. Only the Captain also needs the axe arm's bind axes.
func front_guard(shield_only := false) -> bool:
	var sk := get_skeleton() if is_inside_tree() else get_parent() as Skeleton3D
	if sk == null or _upper < 0:
		return false
	var lower := sk.find_bone(BONES[1])
	var wrist := sk.find_bone(BONES[2])
	var parent := sk.get_bone_parent(_upper)
	var mesh := sk.find_child("shield", false, false) as MeshInstance3D
	if lower < 0 or wrist < 0 or parent < 0 or mesh == null or mesh.mesh == null:
		return false
	# In the Captain's bind pose the plank lies across X/Z, brass facing +Y.
	# The axe haft runs along +Z with its cutting edge on +Y.
	if not shield_only:
		_right.clear()
		_rest.clear()
		for bone in ["upperarm.r", "lowerarm.r", "wrist.r", "hand.r", "handslot.r"]:
			var index := sk.find_bone(bone)
			if index < 0:
				return false
			_right.append(index)
			_rest.append(sk.get_bone_global_rest(index).basis.orthonormalized())
	_parent = parent
	_lower = lower
	_chest_rest = sk.get_bone_global_rest(parent).basis.orthonormalized()
	_shield_basis = sk.get_bone_global_rest(lower).basis.orthonormalized()
	for i: int in _pose:
		_pose[i] = sk.get_bone_rest(i).basis.get_rotation_quaternion()
	_shield_only = shield_only
	_front = true
	return true


## Where the shield's face points now, in the world (flat on the ground). Front guard only (else his look direction).
func facing() -> Vector3:
	var sk := get_skeleton()
	if sk == null:
		return Vector3.ZERO
	return (sk.global_basis * _face) * Vector3(1, 0, 1)


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or _upper < 0:
		return
	if _front:
		_guard_pose(sk)
		return
	var parent := sk.get_bone_parent(_upper)
	var above := sk.get_bone_global_pose(parent).basis.get_rotation_quaternion() if parent >= 0 else Quaternion.IDENTITY
	sk.set_bone_pose_rotation(_upper, above.inverse() * _upper_q)
	for i: int in _pose:
		sk.set_bone_pose_rotation(i, _pose[i])


func is_front_guard() -> bool:
	# The Captain alone has the permanent guard and custom axe timing.
	return _front and not _shield_only


func _guard_pose(sk: Skeleton3D) -> void:
	var chest := sk.get_bone_global_pose(_parent).basis.orthonormalized()
	var clip := _player.current_animation
	var t := _player.current_animation_position if clip != "" else 0.0
	var spin := clip == "2H_Melee_Attack_Spin"
	var chop := clip == "1H_Melee_Attack_Chop"
	# Only the sweep takes the guard around with the chest. Strip roll and pitch.
	var turn := (chest * _chest_rest.inverse()).get_euler().y if spin else 0.0
	var frame := Basis(Vector3.UP, turn)
	_face = frame.z
	var coil := smoothstep(0.04, 0.44, t) * (1.0 - smoothstep(0.78, 1.1, t)) if spin else 0.0
	var sweep := smoothstep(0.55, 0.84, t) * (1.0 - smoothstep(1.25, 1.62, t)) if spin else 0.0
	var strike := smoothstep(0.39, 0.58, t) * (1.0 - smoothstep(0.67, _player.get_animation(clip).length, t)) if chop else 0.0
	# Drop the elbow and cross the forearm below the chin. Make room for the chop.
	var elbow := Vector3(0.04 + 0.51 * strike, -0.74, 0.74).normalized()
	elbow = elbow.slerp(Vector3(-0.03, -0.69, 0.78).normalized(), brace)
	# Keep the shield forward of the belt while the axe crosses in front.
	var fold := coil * (1.0 - sweep)
	elbow = elbow.slerp(Vector3(0.32, -0.39, 0.87).normalized(), fold)
	var upper := frame * Basis(Quaternion(Vector3.UP, elbow))
	var across := Vector3(-1.0, -0.06, 0).normalized().slerp(Vector3(-1.0, -0.16, 0).normalized(), brace)
	var tilt := Basis(Vector3.UP, 0.15 - 0.03 * brace + 0.04 * fold)
	var lower := frame * tilt * Basis(across, Vector3.BACK, across.cross(Vector3.BACK)) * _shield_basis
	sk.set_bone_pose_rotation(_upper, (chest.inverse() * upper).get_rotation_quaternion())
	sk.set_bone_pose_rotation(_lower, (upper.inverse() * lower).get_rotation_quaternion())
	for i: int in _pose:
		if i != _lower:
			sk.set_bone_pose_rotation(i, _pose[i])

	if _shield_only:
		return # Keep the Warden and Halfhelm's original attack arm.
	# Drive the elbow and forearm separately. The wrist stays in line with the fist.
	var lift := 0.0
	if chop:
		lift = smoothstep(0.0, 0.35, t) * (1.0 - smoothstep(0.39, 0.57, t))
	var arm_angle := -1.25 - 0.75 * brace + 1.95 * lift + 1.17 * strike
	var grip_angle := 0.17 + 0.61 * brace + 1.13 * lift - 0.93 * strike
	var arm := frame * Basis(Vector3.RIGHT, -arm_angle) * Basis(Vector3.UP, PI / 2.0 - 0.40) * _rest[0]
	var grip := frame * Basis(Vector3.UP, -0.19 + 0.54 * strike) * Basis(Vector3.RIGHT, -grip_angle) * Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.LEFT, PI / 2.0)
	var flex := Basis(Vector3.DOWN, 0.44 * strike)
	if spin:
		# Lead forward with the elbow and carry the fist across the shield.
		# The haft points back over the shield side before unwinding into the turn.
		var tucked := Basis(Vector3.RIGHT, 0.24) * Basis(Vector3.UP, 1.62) * _rest[0]
		var curled := Basis(Vector3.UP, 2.16) * Basis(Vector3.BACK, 0.06)
		arm = arm.slerp(frame * tucked, coil)
		grip = grip.slerp(frame * curled, coil)
		# Keep a soft elbow and turn the entire forearm to align the wrist with the fist.
		var reach := Basis(Vector3.UP, -0.11) * Basis(Vector3.BACK, 0.20) * _rest[0]
		arm = arm.slerp(frame * reach, sweep)
		grip = grip.slerp(frame * Basis(Vector3.UP, 0.27), sweep)
	var forearm := grip * _rest[1]
	sk.set_bone_pose_rotation(_right[0], (chest.inverse() * arm).get_rotation_quaternion())
	sk.set_bone_pose_rotation(_right[1], (arm.inverse() * forearm).get_rotation_quaternion())
	var hand := grip * flex * _rest[2]
	sk.set_bone_pose_rotation(_right[2], (forearm.inverse() * hand).get_rotation_quaternion())
	sk.set_bone_pose_rotation(_right[3], sk.get_bone_rest(_right[3]).basis.get_rotation_quaternion())
	# Rotate just the slot around the haft so the edge leads without twisting the fist.
	var axe := grip * flex * Basis(Vector3.BACK, PI / 2.0) * _rest[4]
	sk.set_bone_pose_rotation(_right[4], ((grip * flex * _rest[3]).inverse() * axe).get_rotation_quaternion())
