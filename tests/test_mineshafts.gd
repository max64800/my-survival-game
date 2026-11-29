extends TestCase
## Old mineshafts (owner, Nov 29, F983): about 1 in 4 room-to-room tunnels are dug-out mineshafts with timber frames,
## junk and now and then something to search, and a few ladder shafts go down to a lower tunnel.
## Layout 20 worlds take about a minute to plan, so each seed is made once and shared.

const SEEDS := [42, 7]
static var _made := {}


func _maker(sd: int) -> CaveMaker:
	if CaveMaker.layout < 20:
		return null
	if not _made.has(sd):
		_made[sd] = CaveMaker.new(sd)
	return _made[sd]


## Owner: "25-30%" of the tunnels. Each tunnel has its own dice, so a world gets roughly that.
func test_about_a_quarter_of_tunnels_are_mineshafts() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var runs := 0
		for rr in m.mine_rooms:
			if rr.x >= 0:
				runs += 1
		var share := float(runs) / maxf(1.0, float(m.passages_dug))
		print("        seed %d: %d of %d tunnels are mineshafts (%.0f%%)" % [sd, runs, m.passages_dug, share * 100.0])
		check(share > 0.17 and share < 0.4, "seed %d: about a quarter of tunnels are mineshafts (got %.2f)" % [sd, share])


## 2-4 ladder shafts per zone, each a real drop with air all the way down (a dwarf fits) and its ladder.
func test_ladder_shafts_fit_a_dwarf() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		check(m.shafts.size() >= 2 and m.shafts.size() <= 4, "seed %d: 2-4 ladder shafts (got %d)" % [sd, m.shafts.size()])
		var plan := MineshaftField.plan(m)
		check_eq(plan.ladders.size(), m.shafts.size(), "seed %d: every shaft has a ladder" % sd)
		for sh in m.shafts:
			var top: Vector3 = sh.top
			var bot: Vector3 = sh.bottom
			check(top.y - bot.y >= 7.0, "seed %d: shaft at %s drops at least 7 m" % [sd, top])
			var y := bot.y + 0.5
			var blocked := 0
			while y < top.y + 1.2:
				if m.sdf_at(Vector3(top.x, y, top.z)) <= 0.0:
					blocked += 1
				y += 0.5
			check(blocked == 0, "seed %d: shaft at %s is open all the way (%d spots of rock)" % [sd, top, blocked])
			# you can walk to its top and away from its bottom
			var d := Vector3((sh.dir as Vector2).x, 0.0, (sh.dir as Vector2).y)
			check(m.sdf_at(top - d * 2.2 + Vector3.UP * 1.0) > 0.0, "seed %d: room to stand at the top of %s" % [sd, top])
			check(m.sdf_at(bot + d * 2.2 + Vector3.UP * 1.0) > 0.0, "seed %d: room to stand at the bottom of %s" % [sd, top])


## Timber stands in the mineshafts, and never on something built (placement rule: ruins, places, dungeons, bridges).
func test_frames_keep_off_built_things() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var plan := MineshaftField.plan(m)
		var frames := 0
		for out: Dictionary in plan.runs:
			for model in out:
				for xf: Transform3D in out[model]:
					var p := xf.origin
					if String(model).begins_with("dungeon/mine_frame"):
						frames += 1
					check(not m.is_reserved(p, 1.0), "seed %d: %s at %s is not on a built place" % [sd, model, p])
					check(not m.on_bridge(p, 1.0) and not m.in_dungeon_stone(p), "seed %d: %s at %s off bridges and dungeons" % [sd, model, p])
					check(m.in_mineshaft(p + Vector3.UP, 0.5), "seed %d: %s at %s is in a mineshaft" % [sd, model, p])
		print("        seed %d: %d frames, %d searchable" % [sd, frames, plan.loot.size()])
		check(frames >= 40, "seed %d: plenty of frames (got %d)" % [sd, frames])


## Growers keep out (in_mineshaft): inside a mineshaft is true, the rock 6 m to the side is not.
func test_in_mineshaft_knows_inside_from_outside() -> void:
	var m := _maker(42)
	if m == null:
		return
	var inside := 0
	var outside := 0
	for run: Vector3i in m.mine_runs:
		var sg: Dictionary = m.segments[run.x + (run.y - run.x) / 2]
		var mid: Vector3 = (sg.a + sg.b) * 0.5
		var along: Vector3 = sg.b - sg.a
		var side := Vector3(-along.z, 0.0, along.x).normalized()
		if m.in_mineshaft(mid, 0.0):
			inside += 1
		if m.in_mineshaft(mid + side * 6.0, 0.0):
			outside += 1
	check(inside >= m.mine_runs.size() * 0.8, "mineshaft middles count as inside (%d of %d)" % [inside, m.mine_runs.size()])
	check(outside <= m.mine_runs.size() * 0.1, "6 m to the side is outside (%d of %d)" % [outside, m.mine_runs.size()])
