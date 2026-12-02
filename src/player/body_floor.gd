class_name BodyFloor
extends RefCounted
## F1133 (owner, Dec 2: "he still falls through the ground"): how low the dwarf's skin reaches in the pose he's in
## right now. The pack's falls were made for a thinner body, so lying down our chunky dwarf's back, seat and legs
## sank into the floor; one fixed lift (33 cm) helped his back but not his legs. DwarfModel lifts him by exactly
## what this says, every frame he's down.
## Round 3 (owner, Dec 2: "now he's floating a little above the ground. He can sink in a little bit"): his long hair
## hung 13 cm below his back and lifted his whole body off the floor. Soft bits (hair, braids, beard, cloth) now
## squash on the floor instead, so they're left out here.
## How: once per body piece, the skin's outermost points around each bone (in 26 directions, every few corners),
## kept in that bone's own space. Each frame those few points ride their bones, and the lowest one wins.

const SOFT := ["hair", "braid", "beard", "cloth"]  ## bones whose skin may squash on the floor (start of the name)
const STEP := 3  ## look at every 3rd corner of the skin (plenty for the outermost points, 3x quicker)
static var _memo := {}  ## mesh id -> {bone index: PackedVector3Array}
static var _dirs: Array[Vector3] = []


## The lowest point of the dwarf's skin, as a height above the floor under his feet (the rig's own height left out).
## Standing that's about 0; lying on his back after a fall it's well below 0.
static func lowest(rig: DwarfRig) -> float:
	var sk := rig.skeleton if rig else null
	if sk == null or not sk.is_inside_tree():
		return 0.0
	var to_floor := Transform3D(rig.transform.basis, Vector3.ZERO) * (rig.global_transform.affine_inverse() * sk.global_transform)
	var low := INF
	for c in sk.get_children():
		var mi := c as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.skin == null:
			continue
		var pts := _points(mi, sk)
		for b: int in pts:
			var t := to_floor * sk.get_bone_global_pose(b)
			for p: Vector3 in pts[b]:
				low = minf(low, (t * p).y)
	return 0.0 if low == INF else low


static func _points(mi: MeshInstance3D, sk: Skeleton3D) -> Dictionary:
	var key := mi.mesh.get_instance_id()
	if _memo.has(key):
		return _memo[key]
	if _dirs.is_empty():
		for x in [-1, 0, 1]:
			for y in [-1, 0, 1]:
				for z in [-1, 0, 1]:
					if x != 0 or y != 0 or z != 0:
						_dirs.append(Vector3(x, y, z).normalized())
	var skin := mi.skin
	var bind_bone := PackedInt32Array()
	var bind_pose: Array[Transform3D] = []
	for i in skin.get_bind_count():
		bind_bone.append(sk.find_bone(skin.get_bind_name(i)) if skin.get_bind_bone(i) < 0 else skin.get_bind_bone(i))
		bind_pose.append(skin.get_bind_pose(i))
	var best := {}  # bone -> [scores, points], one per direction
	for s in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bones = arr[Mesh.ARRAY_BONES]
		var weights = arr[Mesh.ARRAY_WEIGHTS]
		if verts.is_empty() or bones == null or weights == null or bones.size() < verts.size():
			continue
		var per: int = bones.size() / verts.size()
		for v in range(0, verts.size(), STEP):
			var top := 0
			var w := -1.0
			for j in per:
				if weights[v * per + j] > w:
					w = weights[v * per + j]
					top = bones[v * per + j]
			if top >= bind_bone.size() or bind_bone[top] < 0:
				continue
			var bone := bind_bone[top]
			if _soft(sk.get_bone_name(bone)):
				continue
			var p: Vector3 = bind_pose[top] * verts[v]  # (where this corner sits in its bone's own space)
			if not best.has(bone):
				var sc := []
				sc.resize(_dirs.size())
				sc.fill(-INF)
				var pp := []
				pp.resize(_dirs.size())
				pp.fill(Vector3.ZERO)
				best[bone] = [sc, pp]
			var sc2: Array = best[bone][0]
			var pp2: Array = best[bone][1]
			for d in _dirs.size():
				var score := p.dot(_dirs[d])
				if score > sc2[d]:
					sc2[d] = score
					pp2[d] = p
	var out := {}
	for bone in best:
		var keep := PackedVector3Array()
		for p in best[bone][1]:
			if not keep.has(p):
				keep.append(p)
		out[bone] = keep
	_memo[key] = out
	return out


static func _soft(bone_name: String) -> bool:
	for s in SOFT:
		if bone_name.begins_with(s):
			return true
	return false
