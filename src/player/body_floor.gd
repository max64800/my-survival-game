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
var _task := -1
var _prepared := {}


## Snapshot the visible skin on the main thread at player spawn. Only numeric
## data goes to the worker. Publication and cache access stay on the main thread.
func prepare(rig: DwarfRig) -> void:
	if rig == null or rig.skeleton == null or _task >= 0:
		return
	var jobs := {}
	for child in rig.skeleton.get_children():
		var mi := child as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.skin == null:
			continue
		var key := mi.mesh.get_instance_id()
		if not _memo.has(key) and not jobs.has(key):
			jobs[key] = _snapshot(mi, rig.skeleton)
	if not jobs.is_empty():
		_task = WorkerThreadPool.add_task(_calculate.bind(jobs), false, "Dwarf floor contacts")


func _calculate(jobs: Dictionary) -> void:
	for key in jobs:
		_prepared[key] = _extremes(jobs[key])


func finish(wait := false) -> bool:
	if _task == -1:
		return true
	if not wait and not WorkerThreadPool.is_task_completed(_task):
		return false
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_memo.merge(_prepared)
	_prepared.clear()
	return true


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
	_memo[key] = _extremes(_snapshot(mi, sk))
	return _memo[key]


static func _snapshot(mi: MeshInstance3D, sk: Skeleton3D) -> Dictionary:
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
		var b := sk.find_bone(skin.get_bind_name(i)) if skin.get_bind_bone(i) < 0 else skin.get_bind_bone(i)
		bind_bone.append(-1 if b < 0 or b >= sk.get_bone_count() or _soft(sk.get_bone_name(b)) else b)
		bind_pose.append(skin.get_bind_pose(i))
	var surfaces := []
	for s in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(s)
		surfaces.append([arr[Mesh.ARRAY_VERTEX], arr[Mesh.ARRAY_BONES], arr[Mesh.ARRAY_WEIGHTS]])
	return {surfaces = surfaces, bones = bind_bone, poses = bind_pose}


static func _extremes(job: Dictionary) -> Dictionary:
	var bind_bone: PackedInt32Array = job.bones
	var bind_pose: Array[Transform3D] = job.poses
	var best := {}
	for arr in job.surfaces:
		var verts: PackedVector3Array = arr[0]
		var bones = arr[1]
		var weights = arr[2]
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
	return out


static func _soft(bone_name: String) -> bool:
	for s in SOFT:
		if bone_name.begins_with(s):
			return true
	return false
