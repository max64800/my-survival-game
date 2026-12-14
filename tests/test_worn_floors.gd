extends TestCase
## Worn cave floors (owner, Dec 2, F1120: "some caves are still hard to walk through"). Layout 24: on tunnel and cavern
## floors the step-making rock (slab tiles, layer ledges, sharp facets) is worn down; walls and ceilings stay rough.
## A probe on seed 42 counted floor spots with a knee-high ledge (more than a 0.64 m rise in a 0.5 m step):
## tunnels 20% -> 3.4%, caverns 8.6% -> 2.2% (the old path, already calm, stayed 1.8%). Walking along the middle of
## tunnel floors (below): layout 22 had 4.09% ledge steps, layout 24 has 1.25%.

static var _cave: CaveMaker


static func _latest() -> CaveMaker:
	if _cave == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.LAYOUT_LATEST)
		_cave = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _cave

const STEP := 0.5
const LEDGE := 0.64  ## the dwarf steps up 0.5 m and walks 52-degree slopes: more than this in 0.5 m means a jump


func _floor(m: CaveMaker, x: float, z: float, from_y: float) -> float:
	var y := from_y
	if m.sdf_at(Vector3(x, y, z)) <= 0.0:
		return NAN
	while y > from_y - 4.0:
		y -= 0.1
		if m.sdf_at(Vector3(x, y, z)) <= 0.0:
			return y + 0.05
	return NAN


## Walks along the middle of tunnels' floors (every 2nd plain tunnel piece, 6 m each) and counts ledge steps.
func _ledges(m: CaveMaker) -> Vector2i:
	var steps := 0
	var ledges := 0
	for i in range(0, m.segments.size(), 2):
		var sg: Dictionary = m.segments[i]
		if m._seg_k[i] == CaveMaker.MINE or m._seg_k[i] == CaveMaker.SHAFT:
			continue
		var a: Vector3 = sg.a
		var b: Vector3 = sg.b
		var flat := Vector2(b.x - a.x, b.z - a.z)
		if flat.length() < 8.0 or absf(b.y - a.y) / flat.length() > 0.3:
			continue  # (short or steep pieces: their floor is a slope by design)
		var dir := Vector3(flat.x, 0.0, flat.y).normalized()
		var mid := (a + b) * 0.5
		var base := mid - dir * 3.0
		var last := NAN
		for k in 13:
			var p := base + dir * (k * STEP)
			var fy := a.y + (b.y - a.y) * (((p - a).dot(b - a)) / (b - a).length_squared()) - float(sg.r) * 0.6
			if m.is_reserved(p) or m.on_trail(p, 2.0):
				last = NAN
				continue
			var h := _floor(m, p.x, p.z, fy + 2.0)
			if not is_nan(h) and not is_nan(last):
				steps += 1
				if absf(h - last) > LEDGE:
					ledges += 1
			last = h
	return Vector2i(ledges, steps)


func test_tunnel_floors_are_worn() -> void:
	var now := _ledges(_latest())
	var now_pc := 100.0 * now.x / maxf(now.y, 1)
	print("WORN FLOORS: ledge steps %.2f%% along tunnel floors (%d steps; layout 22 had 4.09%%)" % [now_pc, now.y])
	check(now.y > 300, "enough tunnel floor walked (%d steps)" % now.y)
	check(now_pc < 2.0, "under 2%% of steps along a tunnel floor need a jump (%.2f%%, was 4.09%%)" % now_pc)


## The walls keep their rough rock (F109: "the caves are too round"): 2.5 m above a tunnel's floor the wear is gone.
func test_walls_stay_rough() -> void:
	var m := _latest()
	var none := PackedInt32Array()
	var high := 0.0
	var low := 0.0
	var n := 0
	for i in range(0, m.segments.size(), 3):
		var sg: Dictionary = m.segments[i]
		if m._seg_k[i] == CaveMaker.MINE or m._seg_k[i] == CaveMaker.SHAFT:
			continue
		var mid: Vector3 = (sg.a + sg.b) * 0.5
		var fy := mid.y - float(sg.r) * 0.6
		# Test this tunnel's wear. At a crossing the same point can be on another tunnel's floor.
		var seg := PackedInt32Array([i])
		low += m._floor_wear(Vector3(mid.x, fy, mid.z), none, seg)
		high += m._floor_wear(Vector3(mid.x, fy + 2.6, mid.z), none, seg)
		n += 1
	check(n > 50, "enough tunnels (%d)" % n)
	check(low / n > 0.6, "the middle of tunnel floors is worn (%.2f)" % (low / n))
	check(high / n < 0.15, "2.6 m up a tunnel the rock is as rough as before (%.2f)" % (high / n))
