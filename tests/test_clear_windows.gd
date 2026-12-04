extends TestCase
## F868 (owner, Nov 25: "you can't see outside at all"): window glass is clear, pale and easy to see through.


func test_brick_window_glass_is_clear() -> void:
	for piece in ["window_wall", "window_wide", "window_diagonal"]:
		var m := PieceNode.forged_mesh(piece, "clay_brick")
		check(m != null, "%s in brick has its model" % piece)
		if m == null:
			continue
		var panes := 0
		for si in m.get_surface_count():
			var mat := m.surface_get_material(si) as BaseMaterial3D
			if mat == null:
				continue
			if mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				panes += 1
				check(mat.albedo_color.a <= 0.2, "%s: the glass lets most light through (alpha %.2f)" % [piece, mat.albedo_color.a])
				check(mat.albedo_color.s < 0.15, "%s: the glass is nearly colourless, not green" % piece)
		check(panes >= 1, "%s: it still has a pane of glass" % piece)


func test_other_parts_stay_solid() -> void:
	var m := PieceNode.forged_mesh("window_wall", "clay_brick")
	var solid := 0
	for si in m.get_surface_count():
		var mat := m.surface_get_material(si) as BaseMaterial3D
		if mat and mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			solid += 1
	check(solid >= 5, "bricks, lime and lead stay solid (%d parts)" % solid)
