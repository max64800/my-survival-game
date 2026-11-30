class_name KingsGuardShieldProbe
extends RefCounted
## Finds guard 1's armour that pokes into or through his shield (F985 round 7, owner Nov 30: "a round lump pokes
## through the shield's face" and "a shoulder plate edge sticks through behind it"). Dev only:
## `kingsguard guardshield=1`. For each armour mesh it prints how many of its points sit inside the shield (between
## its back and front faces, inside its rim) or in front of it, and where they are in the Blender build (x, y, z), so
## `tools/asset_forge/builds/kings_guard.py` can drop exactly those bits.


static func probe(g: KingsGuard, label: String) -> void:
	var rig := g.dm.dwarf_rig
	var sk := rig.skeleton
	var own: Node3D = null
	for n in rig.shield_grip.find_children("*", "Node3D", true, false):
		if n.has_meta("guard_own"):
			own = n
	if own == null:
		print("SHIELD_PROBE no shield")
		return
	# the shield's box in its own space (its thin side is its face's way)
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in own.find_children("*", "MeshInstance3D", true, false):
		var to_own := own.global_transform.affine_inverse() * mi.global_transform
		var b: AABB = to_own * mi.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	var thin := 0
	for i in 3:
		if box.size[i] < box.size[thin]:
			thin = i
	var a1 := (thin + 1) % 3
	var a2 := (thin + 2) % 3
	var mid := box.get_center()
	# its real faces: per 2 cm patch across it, its back (lowest) and front (highest) along the thin side
	var face := {}  # Vector2i -> [back, front]
	for mi: MeshInstance3D in own.find_children("*", "MeshInstance3D", true, false):
		var to_own := own.global_transform.affine_inverse() * mi.global_transform
		for sf in mi.mesh.get_surface_count():
			for sv: Vector3 in mi.mesh.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]:
				var s := to_own * sv
				var key := Vector2i(floori(s[a1] / 0.02), floori(s[a2] / 0.02))
				var f: Array = face.get(key, [INF, -INF])
				face[key] = [minf(f[0], s[thin]), maxf(f[1], s[thin])]
	print("SHIELD_PROBE %s box %s thin axis %d" % [label, box, thin])
	var inv := own.global_transform.affine_inverse()
	var sk_world := sk.global_transform
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", false, false):
		if not mi.is_visible_in_tree() or mi.skin == null or mi.mesh == null:
			continue
		var skin := mi.skin
		var bx: Array[Transform3D] = []
		for i in skin.get_bind_count():
			var bi := sk.find_bone(skin.get_bind_name(i)) if skin.get_bind_name(i) != &"" else skin.get_bind_bone(i)
			bx.append(sk_world * sk.get_bone_global_pose(maxi(bi, 0)) * skin.get_bind_pose(i))
		var counts := {"in": 0, "front": 0, "back": 0}
		var cells := {}  # build cell (5 cm) -> [count, kind]
		for sf in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(sf)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones = arr[Mesh.ARRAY_BONES]
			var wts = arr[Mesh.ARRAY_WEIGHTS]
			if bones == null or wts == null or vs.is_empty():
				continue
			var per: int = (bones as PackedInt32Array).size() / vs.size()
			for v in vs.size():
				var p := Vector3.ZERO
				for k in per:
					var w: float = wts[v * per + k]
					if w > 0.0:
						p += (bx[bones[v * per + k]] * vs[v]) * w
				var q := inv * p
				var e1 := (q[a1] - mid[a1]) / (box.size[a1] * 0.5)
				var e2 := (q[a2] - mid[a2]) / (box.size[a2] * 0.5)
				if e1 * e1 + e2 * e2 > 1.1:
					continue  # (outside his shield's rim)
				var kind := ""
				var f: Array = face.get(Vector2i(floori(q[a1] / 0.02), floori(q[a2] / 0.02)), [])
				if f.is_empty() or (float(f[1]) - float(f[0]) > 0.05 and vs[v].x > 0.45):
					continue  # (no shield there, or its boss / handle: thick, not a face)
				if q[thin] > float(f[0]) + 0.002 and q[thin] < float(f[1]) - 0.002:
					kind = "in"
				elif q[thin] >= float(f[1]) - 0.002 and q[thin] < float(f[1]) + 0.12:
					kind = "front"
				if kind == "":
					continue
				counts[kind] += 1
				var r := vs[v]  # (rest place; Blender: x, -z, y)
				var key := "%s (%.2f, %.2f, %.2f)" % [kind, snappedf(r.x, 0.05), snappedf(-r.z, 0.05), snappedf(r.y, 0.05)]
				cells[key] = int(cells.get(key, 0)) + 1
		if counts["in"] + counts["front"] + counts["back"] == 0:
			continue
		var keys := cells.keys()
		keys.sort_custom(func(x, y): return cells[x] > cells[y])
		var top := []
		for k in keys.slice(0, 8):
			top.append("%s x%d" % [k, cells[k]])
		print("SHIELD_PROBE %s %s in=%d end_side=%d start_side=%d  %s" % [label, mi.name, counts["in"], counts["front"], counts["back"], ", ".join(top)])
