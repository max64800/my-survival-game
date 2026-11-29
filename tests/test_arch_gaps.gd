extends TestCase
## F814 (owner, Nov 23, Twin Gate): dark slits where the round doorway's arch stones meet the wall. Two causes:
## the stones cut to the curve had folded front faces (fixed in stonehold_v2.py: _cut_by_circle drops in-between
## points, prism() never folds), and the dark backing stopped 4 cm short of the arch, so light came through
## between the wedge stones. This shines straight rays through the wall all round the arch: every one must hit stone.


## Every triangle of the model, in one searchable mesh.
func _tri_mesh(path: String) -> TriangleMesh:
	var root: Node3D = (load(path) as PackedScene).instantiate()
	var faces := PackedVector3Array()
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var it: Array = stack.pop_back()
		var n: Node3D = it[0]
		var t: Transform3D = it[1] * n.transform
		if n is MeshInstance3D and (n as MeshInstance3D).mesh:
			for v in (n as MeshInstance3D).mesh.get_faces():
				faces.append(t * v)
		for c in n.get_children():
			if c is Node3D:
				stack.append([c, t])
	root.free()
	var am := ArrayMesh.new()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = faces
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am.generate_triangle_mesh()


## The see-through spots round an arch centred (0, cy), opening radius r_in, ring outer radius r_out.
func _holes(path: String, cy: float, r_in: float, r_out: float, half_w: float, top: float) -> Array:
	var tm := _tri_mesh(path)
	check(tm.intersect_ray(Vector3(0, cy, 1), Vector3(0, 0, -1)).is_empty(), "%s: the opening itself is open" % path)
	check(not tm.intersect_ray(Vector3(half_w - 0.1, top - 0.1, 1), Vector3(0, 0, -1)).is_empty(), "%s: a ray hits the wall corner" % path)
	var holes := []
	var r := r_in + 0.012
	while r < r_out + 0.08:
		var a := 0.0
		while a <= PI:
			var p := Vector3(cos(a) * r, cy + sin(a) * r, 1.0)
			if p.y > 0.03 and absf(p.x) < half_w - 0.03 and p.y < top - 0.03:
				if tm.intersect_ray(p, Vector3(0, 0, -1)).is_empty():
					holes.append("r=%.3f a=%.0f°" % [r, rad_to_deg(a)])
			a += 0.003
		r += 0.01
	return holes


func test_light_never_shines_through_the_stone_doorway_arch() -> void:
	var holes := _holes("res://assets/models/build/doorway__cut_stone.glb", 0.70, 0.79, 0.94, 1.0, 2.0)
	check_eq(holes.size(), 0, "stone doorway: no see-through slit round the arch %s" % [holes.slice(0, 4)])


func test_light_never_shines_through_the_stone_gateway_arch() -> void:
	var holes := _holes("res://assets/models/build/gateway__cut_stone.glb", 2.0, 1.61, 1.81, 2.0, 4.0)
	check_eq(holes.size(), 0, "stone gateway: no see-through slit round the arch %s" % [holes.slice(0, 4)])
