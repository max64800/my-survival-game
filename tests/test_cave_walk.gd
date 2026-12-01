extends TestCase
## The cave walker (owner, Dec 1, F989: "some caves are not connected, I had to go through walls"). A robot walks the
## REAL floor (the rock as built, not the plan) from the first cavern like a dwarf: a jump's height up per step, a few
## metres down, ladders. Every zone 1 cave must be walkable to AND back from. (Slow: about 2 minutes a seed.)

const SEEDS := [42, 7]


func test_every_cave_walkable_there_and_back() -> void:
	for sd in SEEDS:
		CaveMaker.use_layout(CaveMaker.LAYOUT_DEFAULT)
		var m := CaveMaker.new(sd)
		var w := CaveWalk.new(m)
		var home := w.home()
		check(home.size() > 5000, "seed %d: the walk got going from the first cavern (%d floor spots)" % [sd, home.size()])
		var lost := w.lost_rooms(home)
		var what := []
		for i in lost:
			what.append("room %d (%s) at %s" % [i, m.rooms[i].get("kind", ""), (m.rooms[i].center as Vector3).round()])
		check(lost.is_empty(), "seed %d: every cave can be walked to and back from the first cavern; cut off: %s" % [sd, what])


## The walker's own mineshafts keep off everything built: dungeons, ruins' open ground, the start, columns, bridges.
func test_walker_mineshafts_keep_clear() -> void:
	CaveMaker.use_layout(CaveMaker.LAYOUT_DEFAULT)
	var m := CaveMaker.new(42)
	var bad := []
	for pc: Array in m.walkfix_pieces:
		if pc.size() == 3:
			continue  # (a ladder: its stubs are checked)
		var a: Vector3 = pc[0]
		var b: Vector3 = pc[1]
		var n := maxi(1, ceili(a.distance_to(b) / 1.5))
		for s in range(1, n):
			var q := a.lerp(b, float(s) / n)
			if m.in_dungeon_stone(q) or m._near_start(q) or m.in_start_plug(q) or m.on_bridge(q, 1.0):
				bad.append(q.round())
	check(bad.is_empty(), "the walker's mineshafts keep off dungeons, the start and bridges: %s" % [bad])
	check(m.walkfix_pieces.size() < 80, "a few mineshafts, not a maze (%d pieces)" % m.walkfix_pieces.size())
