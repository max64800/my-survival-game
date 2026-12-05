extends TestCase
## F1123 (owner, Dec 2): the rock dug round a ruin was a neat square pit. RuinTower.rough_box digs the building's own
## space fully, and only part of the margin round it (round corners, a wobbly edge, a bank at its foot).


func test_the_building_space_is_all_dug_and_nothing_outside_the_old_box() -> void:
	var origin := Vector3(10, 0, -4)
	var outer := Rect2(-10.0, -10.0, 20.0, 19.0)
	var need := Rect2(-8.5, -8.5, 17.0, 17.5)
	var balls := RuinTower.rough_box(origin, Basis.IDENTITY, outer, need, 0.9, 9.0, 8.0)
	var full := 0
	var missing := 0
	var outside := 0
	var dug := {}
	for b: Vector3 in balls:
		dug[Vector3i((b * 10.0).round())] = true
		var l := b - origin
		if l.x < outer.position.x - 0.01 or l.x > outer.end.x + 0.01 or l.z < outer.position.y - 0.01 or l.z > outer.end.y + 0.01 or l.y > 9.01:
			outside += 1
	var y := 0.9
	while y <= 9.0:
		var x := -10.0
		while x <= 10.0:
			var z := -10.0
			while z <= 9.0:
				full += 1
				if need.has_point(Vector2(x, z)) and y <= 8.0 and not dug.has(Vector3i(((origin + Vector3(x, y, z)) * 10.0).round())):
					missing += 1
				z += 1.2
			x += 1.2
		y += 1.2
	check_eq(missing, 0, "every ball over the building's own space is dug")
	check_eq(outside, 0, "nothing dug outside the old box")
	check(balls.size() < full, "the margin is only partly dug (%d of %d balls)" % [balls.size(), full])
	# The bottom corner of the margin is kept (a bank, not a square pit).
	check(not dug.has(Vector3i(((origin + Vector3(-10.0, 0.9, -10.0)) * 10.0).round())), "the low corner is left as rock")
