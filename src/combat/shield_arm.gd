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
## F1387 (owner, Dec 13: the Vault Captain's shield "hangs beside him"; the Block move held it out at his left side,
## edge on). front_guard(): elbow forward, forearm straight up, the shield flat in front of his chest. Held in the
## chest's own space (it follows his chest, so in the Shield Sweep it swings round with him), and facing() says where
## its face points now, so "blocked" (MonsterManager._shield_blocks) is decided by where the shield really is.
var _front := false
var _parent := -1  ## the bone above the upper arm (the chest)
var _lower := -1
var _upper_l := Quaternion.IDENTITY  ## front guard: the upper arm in the chest's space
var _lower_l := Quaternion.IDENTITY  ## front guard: the forearm in the upper arm's space
var _out := Vector3.BACK  ## from the forearm out through the shield's face, in the forearm's own space
var _face := Vector3.BACK  ## where the shield's face points now, in the skeleton's space (+Z = where he looks)


## Fixes the arm pose from the model's Block move. False when the model has no Block move or no left arm.
func setup(ap: AnimationPlayer, sk: Skeleton3D) -> bool:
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


## The Vault Captain's guard (F1387): the shield held flat in front of his chest instead of the Block move's pose.
## Worked out once from the rest pose and the shield mesh: the elbow goes forward and down from the shoulder, the
## forearm stands straight up, and the shield's face looks straight ahead.
func front_guard() -> bool:
	var sk := get_skeleton() if is_inside_tree() else get_parent() as Skeleton3D
	if sk == null or _upper < 0:
		return false
	var lower := sk.find_bone(BONES[1])
	var wrist := sk.find_bone(BONES[2])
	var parent := sk.get_bone_parent(_upper)
	var mesh := sk.find_child("shield", false, false) as MeshInstance3D
	if lower < 0 or wrist < 0 or parent < 0 or mesh == null or mesh.mesh == null:
		return false
	var mid := Vector3.ZERO  # the middle of the shield (bind space)
	var verts: PackedVector3Array = mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in verts:
		mid += v
	mid /= maxf(verts.size(), 1)
	var lr := sk.get_bone_global_rest(lower)
	var ql := lr.basis.get_rotation_quaternion()
	var along := ql.inverse() * (sk.get_bone_global_rest(wrist).origin - lr.origin)  # forearm -> wrist, its own space
	var out := ql.inverse() * (mid - lr.origin)  # forearm -> shield middle
	if along.length() < 0.001:
		return false
	along = along.normalized()
	out -= along * out.dot(along)
	if out.length() < 0.001:
		return false
	out = out.normalized()
	# The upper arm: from the shoulder, forward and down, a little in toward his middle.
	var ur := sk.get_bone_global_rest(_upper)
	var qu := ur.basis.get_rotation_quaternion()
	var inward := -signf(ur.origin.x) if absf(ur.origin.x) > 0.001 else 0.0
	var elbow_dir := Vector3(inward * 0.3, -0.45, 0.85).normalized()
	var now := (qu * sk.get_bone_rest(lower).origin).normalized()  # where the elbow is now, seen from the shoulder
	var qu_want := (Quaternion(now, elbow_dir) * qu).normalized()
	# The forearm: straight up, the shield's face looking straight ahead (+Z).
	var src := Basis(along, out, along.cross(out))
	var dst := Basis(Vector3.UP, Vector3.BACK, Vector3.UP.cross(Vector3.BACK))
	var ql_want := Quaternion(dst * src.inverse()).normalized()
	var qp := sk.get_bone_global_rest(parent).basis.get_rotation_quaternion()
	_upper_l = (qp.inverse() * qu_want).normalized()
	_lower_l = (qu_want.inverse() * ql_want).normalized()
	_parent = parent
	_lower = lower
	_out = out
	_face = Vector3.BACK
	for i: int in _pose.keys():  # (the wrist and hand straight on from the forearm, no Block twist)
		if i != lower:
			_pose[i] = sk.get_bone_rest(i).basis.get_rotation_quaternion()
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
		var qp := sk.get_bone_global_pose(_parent).basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(_upper, _upper_l)
		sk.set_bone_pose_rotation(_lower, _lower_l)
		for i: int in _pose:
			if i != _lower:
				sk.set_bone_pose_rotation(i, _pose[i])
		_face = qp * _upper_l * _lower_l * _out
		return
	var parent := sk.get_bone_parent(_upper)
	var above := sk.get_bone_global_pose(parent).basis.get_rotation_quaternion() if parent >= 0 else Quaternion.IDENTITY
	sk.set_bone_pose_rotation(_upper, above.inverse() * _upper_q)
	for i: int in _pose:
		sk.set_bone_pose_rotation(i, _pose[i])
