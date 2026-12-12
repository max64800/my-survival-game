extends TestCase
## F1364 (owner, Dec 12: "opening ANY menu drops the FPS a lot"). Measured in a test game on world 26776: the
## world drew ~4,100 jobs a frame; with the bag open 27,000 (FPS 115 -> 28), and hiding the menus took it back.
## The cause was the forged-iron frame (IronStyle) round every panel, slot and button: each rust speck, scratch,
## rivet and dot went to the graphics card as its own drawing job, every frame. Now one box = one triangle list.


## Every shape of a box ends up in one list (nothing is sent on its own), and the list is whole and tidy.
func test_one_box_is_one_drawing_job() -> void:
	var ci := RenderingServer.canvas_item_create()
	IronStyle._cache.clear()
	for kind in ["panel", "slot", "bar", "button"]:
		var st: IronStyle = UiKit._iron(kind, null, kind == "slot")
		var rect := Rect2(10, 20, 420, 520) if kind == "panel" else Rect2(5, 5, 300, 18) if kind == "bar" else Rect2(0, 0, 64, 64)
		st.draw(ci, rect)
		var mesh: Array = IronStyle._cache.values().back()
		var idx: PackedInt32Array = mesh[0]
		var pts: PackedVector2Array = mesh[1]
		var cols: PackedColorArray = mesh[2]
		check(idx.size() > 0 and idx.size() % 3 == 0, "%s: whole triangles (%d)" % [kind, idx.size()])
		check_eq(cols.size(), pts.size(), "%s: a colour for every point" % kind)
		var bad := 0
		for i in idx:
			if i < 0 or i >= pts.size():
				bad += 1
		check_eq(bad, 0, "%s: every triangle points at real points" % kind)
		var inside := 0
		for q in pts:
			if rect.grow(16.0).has_point(q):
				inside += 1
		check(inside == pts.size(), "%s: the iron stays on its box (%d of %d points)" % [kind, inside, pts.size()])
	# a big panel really is a lot of little shapes: proof it would have been hundreds of jobs
	var panel_tris: int = (IronStyle._cache.values()[0][0] as PackedInt32Array).size() / 3
	print("MENU_DRAW panel frame = %d triangles in 1 job" % panel_tris)
	check(panel_tris > 2000, "the panel frame is still the rich forged look (%d triangles)" % panel_tris)
	RenderingServer.free_rid(ci)


## Drawing the same box again reuses its list (same look, no new dice rolls); another box gets its own.
func test_same_box_reuses_its_list() -> void:
	var ci := RenderingServer.canvas_item_create()
	IronStyle._cache.clear()
	var st: IronStyle = UiKit._iron("slot", null, false)
	st.draw(ci, Rect2(0, 0, 64, 64))
	var first: Array = IronStyle._cache.values()[0]
	st.draw(ci, Rect2(0, 0, 64, 64))
	check_eq(IronStyle._cache.size(), 1, "the same box is not worked out twice")
	check(is_same(IronStyle._cache.values()[0][1], first[1]) or IronStyle._cache.values()[0][1] == first[1], "same list")
	st.draw(ci, Rect2(70, 0, 64, 64))
	check_eq(IronStyle._cache.size(), 2, "a box somewhere else gets its own list")
	RenderingServer.free_rid(ci)


## Nobody sneaks a one-shape-one-job call back in: in iron_style.gd every direct drawing call sits behind
## "if not batched" (the old way, kept only for comparing), except the one list sent in _draw.
func test_no_shape_is_sent_on_its_own() -> void:
	var lines := FileAccess.get_file_as_string("res://src/ui/iron_style.gd").split("\n")
	var loose: Array = []
	for i in lines.size():
		if not "RenderingServer.canvas_item_add_" in lines[i]:
			continue
		if "mesh[0], mesh[1], mesh[2]" in lines[i]:
			continue
		if i >= 1 and "if not batched" in lines[i - 1]:
			continue
		loose.append("line %d" % (i + 1))
	check(loose.is_empty(), "shapes drawn one by one again: %s" % [loose])


## The burning runes on the panels (also part of F1364, ~1.6 ms a frame per panel): a rune that has finished
## burning in keeps its lines (worked out once, not every frame); one still burning gets longer as time goes.
func test_burned_runes_keep_their_lines() -> void:
	var p := PanelContainer.new()
	p.size = Vector2(520, 640)
	tree.root.add_child(p)
	var rb := RuneBurner.new()
	p.add_child(rb)
	var r := {}
	for i in 100:
		r = rb.try_spawn(p)
		if not r.is_empty():
			break
	check(not r.is_empty(), "a rune found a spot")
	if r.is_empty():
		p.queue_free()
		return
	r.born = 0.0
	rb._clock = r.draw_t * 0.3
	var early := 0
	for l in rb._drawn_lines(r):
		early += (l[0] as PackedVector2Array).size()
	rb._clock = r.draw_t * 0.9
	var later := 0
	for l in rb._drawn_lines(r):
		later += (l[0] as PackedVector2Array).size()
	check(later > early, "a burning rune grows (%d -> %d points)" % [early, later])
	rb._clock = r.draw_t + 0.5
	var done: Array = rb._drawn_lines(r)
	rb._clock = r.draw_t + 2.0
	check(is_same(rb._drawn_lines(r), done), "a burned-in rune's lines are kept, not worked out again")
	p.queue_free()
