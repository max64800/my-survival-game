class_name KingsGuardProbe
extends RefCounted
## Measures a King's Guard's hold, frame by frame (F985 round 6, owner Nov 30: "his hand doesn't hold the axe", "the
## shaft floats above his wrist", "the axe goes into his body"). Dev only: `kingsguard guardexport=<dir> guardprobe=1`.
## Each probe gives, in metres:
##   fist_r / fist_l: the fist's hole (DwarfFist.fist_center / left_center) to the weapon's handle line
##   hand_r: the middle of the visible right hand (skin or gauntlet) to the handle line, and its nearest point to it
##   inside_skin / inside_plate: how deep the weapon's deepest point sits inside his body / his armour

const HAND_WORDS := ["hand_r", "index", "middle", "ring", "pinky", "thumb"]
const SKIP := ["arm", "hand", "index", "middle", "ring", "pinky", "thumb", "clavicle"]


static func probe(g: KingsGuard) -> Dictionary:
	var rig := g.dm.dwarf_rig
	var sk := rig.skeleton
	var sk_world := sk.global_transform
	var own: Node3D = null
	for n in rig.grip.find_children("*", "Node3D", true, false):
		if n.has_meta("guard_own"):
			own = n
	if own == null:
		return {}
	var xf := Transform3D.IDENTITY
	var n: Node = own
	while n and not n is BoneAttachment3D:
		xf = (n as Node3D).transform * xf
		n = n.get_parent()
	if n == null:
		return {}
	var own_world := sk_world * sk.get_bone_global_pose((n as BoneAttachment3D).bone_idx) * xf
	var to_own := own_world.affine_inverse()
	var out := {}
	out.keep_push = rig.fist.keep_push
	out.fist_r = _off_axis(to_own * rig.fist.fist_center)
	out.fist_l = _off_axis(to_own * rig.fist.left_center)
	# the handle line against the fist's hole (degrees): 0 = the handle runs straight through the fist
	var shaft := own_world.basis.y.normalized()
	out.tilt = rad_to_deg(minf(shaft.angle_to(rig.fist.fist_axis), shaft.angle_to(-rig.fist.fist_axis)))
	# the weapon's points (world), every 6th
	var wpts: Array[Vector3] = []
	var wys: Array[float] = []
	for mi: MeshInstance3D in own.find_children("*", "MeshInstance3D", true, false):
		var mx := Transform3D.IDENTITY
		var m: Node = mi
		while m != own:
			mx = (m as Node3D).transform * mx
			m = m.get_parent()
		for sf in mi.mesh.get_surface_count():
			var vs: PackedVector3Array = mi.mesh.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
			for i in range(0, vs.size(), 6):
				wpts.append(own_world * (mx * vs[i]))
				wys.append((mx * vs[i]).y)
	var hand := Vector3.ZERO
	var hn := 0
	var hand_near := INF
	var grid := {}  # Vector3i cell -> [[point, normal, plate?], ...]
	var helm: Array[Vector3] = []  # (round 7: his helmet's points, for helm_in)
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", false, false):
		if not mi.is_visible_in_tree() or mi.skin == null or mi.mesh == null:
			continue
		var plate := String(mi.name).begins_with("armor")
		var skin := mi.skin
		var bx: Array[Transform3D] = []
		for i in skin.get_bind_count():
			var bi := sk.find_bone(skin.get_bind_name(i)) if skin.get_bind_name(i) != &"" else skin.get_bind_bone(i)
			bx.append(sk_world * sk.get_bone_global_pose(maxi(bi, 0)) * skin.get_bind_pose(i))
		for e: Array in _picks(mi, sk):
			var vs: PackedVector3Array = e[0]
			var ns: PackedVector3Array = e[1]
			var bones: PackedInt32Array = e[2]
			var wts: PackedFloat32Array = e[3]
			var kinds: PackedByteArray = e[4]  # (1 right hand, 2 body)
			var per: int = bones.size() / maxi(vs.size(), 1)
			for v in vs.size():
				var p := Vector3.ZERO
				var nn := Vector3.ZERO
				for k in per:
					var w := wts[v * per + k]
					if w <= 0.0:
						continue
					var tx := bx[bones[v * per + k]]
					p += (tx * vs[v]) * w
					nn += (tx.basis * ns[v]) * w
				if kinds[v] == 1:
					hand += p
					hn += 1
					hand_near = minf(hand_near, _off_axis(to_own * p).x)
				else:
					if String(mi.name).begins_with("armor_head_plate"):
						helm.append(p)
					var c := Vector3i((p / CELL).floor())
					if not grid.has(c):
						grid[c] = []
					grid[c].append([p, nn.normalized(), plate, String(mi.name)])
	out.hand_r = _off_axis(to_own * (hand / maxf(hn, 1))).x if hn > 0 else -1.0
	out.hand_near = hand_near if hn > 0 else -1.0
	var deep := {true: 0.0, false: 0.0}
	var where := {true: "", false: ""}
	for wi in wpts.size():
		var wp := wpts[wi]
		var best := INF
		var bb: Array = []
		var c0 := Vector3i((wp / CELL).floor())
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				for dz in range(-1, 2):
					for b: Array in grid.get(c0 + Vector3i(dx, dy, dz), []):
						var d := wp.distance_squared_to(b[0])
						if d < best:
							best = d
							bb = b
		if bb.is_empty():
			continue
		var into := -(wp - (bb[0] as Vector3)).dot(bb[1])
		if into > 0.0:
			if into > deep[bb[2]]:
				deep[bb[2]] = into
				where[bb[2]] = "%s@%.2f" % [bb[3], wys[wi]]
	# (round 7, owner Nov 30: "the axe handle goes through the middle of his helmet") helm_in: how deep (m) the weapon
	# goes into his helmet, the helmet taken as the egg that fits its points in his head bone's space. ball_gap: the
	# weapon's nearest distance to the hand guard's own head balls (DwarfFist._shapes; below 0 = inside them).
	out.helm_in = 0.0
	var hb := sk.find_bone("Head")
	if hb < 0:
		hb = sk.find_bone("head")
	if hb >= 0 and helm.size() > 10:
		var hx := sk_world * sk.get_bone_global_pose(hb)
		var hinv := hx.affine_inverse()
		var hbox := AABB(hinv * helm[0], Vector3.ZERO)
		for hp in helm:
			hbox = hbox.expand(hinv * hp)
		var half := hbox.size * 0.5
		var hmin := minf(half.x, minf(half.y, half.z))
		for wp in wpts:
			var q := (hinv * wp - hbox.get_center()) / half
			var r := q.length()
			if r < 1.0:
				out.helm_in = maxf(out.helm_in, (1.0 - r) * hmin)
		var gap := INF
		var hbe := sk.find_bone("Head_even")  # (his head's keep-out balls hang on the even-head twin bone)
		for shape: Array in rig.fist._shapes:
			if int(shape[0]) != hbe:
				continue
			var c: Vector3 = sk_world * sk.get_bone_global_pose(hbe) * (shape[1] as Vector3)
			for wp in wpts:
				gap = minf(gap, wp.distance_to(c) - float(shape[2]))
		out.ball_gap = gap if gap < INF else -9.0
	out.inside_skin = deep[false]
	out.inside_plate = deep[true]
	out.skin_where = where[false]
	out.plate_where = where[true]
	return out


const CELL := 0.06  ## m: body points sorted into cubes this big (a weapon point looks only in the cubes round it)
const BODY_EVERY := 1500  ## about this many body points kept per mesh
static var _cache := {}  # mesh instance id -> [[points, normals, bones, weights, kinds], ...]


## The points of a skinned mesh worth measuring, picked once: every right-hand point, and about BODY_EVERY body
## points (not his arms or hands: they hold the weapon).
static func _picks(mi: MeshInstance3D, sk: Skeleton3D) -> Array:
	var id := mi.get_instance_id()
	if _cache.has(id):
		return _cache[id]
	var names: Array[String] = []
	for i in mi.skin.get_bind_count():
		var bi := sk.find_bone(mi.skin.get_bind_name(i)) if mi.skin.get_bind_name(i) != &"" else mi.skin.get_bind_bone(i)
		names.append(sk.get_bone_name(bi) if bi >= 0 else "")
	var total := 0
	for sf in mi.mesh.get_surface_count():
		total += mi.mesh.surface_get_array_len(sf)
	var step := maxi(1, total / BODY_EVERY)
	var out := []
	for sf in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(sf)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		if vs.is_empty() or bones.size() < vs.size() or ns.size() < vs.size():
			continue
		var per := bones.size() / vs.size()
		var e := [PackedVector3Array(), PackedVector3Array(), PackedInt32Array(), PackedFloat32Array(), PackedByteArray()]
		for v in vs.size():
			var top := 0
			for k in per:
				if wts[v * per + k] > wts[v * per + top]:
					top = k
			var bn := names[bones[v * per + top]]
			var kind := 2
			for word: String in HAND_WORDS:
				if word in bn and (bn.ends_with("_r") or word == "hand_r"):
					kind = 1
			if kind == 2:
				for word: String in SKIP:
					if word in bn:
						kind = 0
			if kind == 0 or (kind == 2 and v % step != 0):
				continue
			e[0].append(vs[v])
			e[1].append(ns[v])
			for k in per:
				e[2].append(bones[v * per + k])
				e[3].append(wts[v * per + k])
			e[4].append(kind)
		out.append(e)
	_cache[id] = out
	return out


## A point in the weapon's own space: (how far from the handle line, how far up it).
static func _off_axis(p: Vector3) -> Vector2:
	return Vector2(Vector2(p.x, p.z).length(), p.y)
