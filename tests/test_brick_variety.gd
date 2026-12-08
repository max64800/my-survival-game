extends TestCase
## F1269 (owner, Dec 8: "brick dungeons need more variety: the walls all look the same; add windows and moss on some"):
## about 1 plain brick wall in 4 is mossy or has a barred window, in all 4 brick dungeons (tools/dungeons/brick_variety.py).

const DUNGEONS := ["hammerfall", "cinderhold", "emberdeep", "orrin"]
const AGED := ["wall_mossy", "wall_barred"]


func test_some_brick_walls_are_mossy_or_barred() -> void:
	for id in DUNGEONS:
		var plan := DungeonBuild.load_plan(id)
		var plain := 0
		var kinds := {}
		for p in plan.pieces:
			if String(p.id) == "wall" and String(p.mat) == "clay_brick":
				plain += 1
			elif String(p.id) in AGED:
				kinds[String(p.id)] = int(kinds.get(String(p.id), 0)) + 1
		var aged: int = kinds.values().reduce(func(a, b): return a + b, 0)
		check(aged > (plain + aged) * 0.25 and aged < (plain + aged) * 0.6, "%s: about 2 walls in 5 aged, moss in damp patches: F1280 (%d of %d)" % [id, aged, plain + aged])
		check(int(kinds.get("wall_mossy", 0)) > int(kinds.get("wall_barred", 0)) and kinds.get("wall_barred", 0) > 0, "%s: mostly moss, some windows %s" % [id, kinds])


func test_nothing_hangs_on_an_aged_wall() -> void:
	for id in DUNGEONS:
		var plan := DungeonBuild.load_plan(id)
		var bad := []
		for p in plan.pieces:
			if not String(p.id) in AGED:
				continue
			var mid := Vector3(p.pos[0], float(p.pos[1]) + 1.0, p.pos[2])
			for q in plan.props:
				if mid.distance_to(Vector3(q.pos[0], q.pos[1], q.pos[2])) < 1.2:
					bad.append("%s at %s" % [q.model, p.pos])
		check(bad.is_empty(), "%s: no torch or trap on a mossy or barred wall %s" % [id, bad.slice(0, 3)])


func test_every_look_has_a_model() -> void:
	for piece in AGED:
		check_eq(Pieces.LIST[piece].families, ["clay_brick"], "%s comes in clay brick" % piece)
		for v in int(Pieces.LIST[piece].get("versions", 1)):
			var path := "res://assets/models/build/%s__clay_brick%s.glb" % [piece, "_v%d" % v if v else ""]
			check(ResourceLoader.exists(path), "%s exists" % path)
