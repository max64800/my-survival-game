class_name RuinBrickcrown
extends RuinTower
## Brickcrown Keep (owner, Nov 25, F895): the eleventh ruin, an old Stonehold stone fort built higher in Hearthbrick
## brick: a keep with a brick top, a round tower on each side (the right one on a rock lump), a curtain wall with an
## open gate, a stone bridge over a dip in front of it, and behind the gate a courtyard carved into the cave's rock,
## with two small rooms dug further in. Its plan is blueprints/ruins/brickcrown_ruin.json
## (tools/ruins/make_brickcrown_ruin.py: the owner-approved 3D page's breakage, made sound for the game). Works like the
## Smeltery (ruin_smeltery.gd): the world remembers "brickcrown: pending" and builds it the first time someone comes
## close. Built into a natural cave (F657): it finds a cave whose own rock stands behind the keep and over the
## courtyard. Its box: the cave floor is 2.25 m up (the dip goes down to 0), so its origin is 2.25 m under the ground.
## It digs the blueprint's own air cells, the yard in front, the dip and the courtyard (owner, Nov 25: "natural, lumpy,
## never square": a wobbly outline and an uneven dome, see courtyard_points). It grows one thing: the rock lump the
## right tower stands on (owner OK'd it on the 3D page), as saved rock edits. Rebuilt in cut stone or in wood.

const PLAN_PATH := "res://blueprints/ruins/brickcrown_ruin.json"
const BLUEPRINT := "brickcrown_keep"
const WANT_DIST := 260.0   ## how far from the start (m)
const CHECK_EVERY := 1.0
const REACH := 23.0        ## its far ends (the towers' outsides, the terrace's corners) are about 22.6 m from the middle
const HEIGHT := 21.0       ## the whole keep's chimney top is about 20 m over its ground
const TRIES := 10
const G := 2.25            ## its ground in its box (BlueprintLibrary.BRICK_SHIFT.y)
const FILL_R := 1.6        ## the balls of rock the lump is grown from
const FILLS_PER_FRAME := 20
static var built_origin := Vector3.INF
static var built_turn := 0

var room := -1
var _check := 0.0
var _fill: Array = []


## Its caverns, best first: Mossy's plain big caverns (not the start's, nor a grand ruin's), the tallest first, then
## the widest, each lot nearest 260 m from the start. Only the seed.
static func rooms_to_try(maker: CaveMaker) -> Array[int]:
	var c0 := maker.cavern_spawn
	var taken := [int(maker.manor_spot.get("room", -1)), int(maker.prow_hall_spot.get("room", -1)),
		int(maker.twin_gate_spot.get("room", -1)), int(maker.smeltery_spot.get("room", -1))]
	var found: Array = []
	for i in maker.rooms.size():
		var rm: Dictionary = maker.rooms[i]
		if (i in taken and maker.made_layout < 20) or not maker.ruin_room_free(i) or not rm.big or rm.get("biome", "mossy") != "mossy" or rm.get("kind", "") not in ["cavern", "ruin", "nest_cavern"]:
			continue
		var d := Vector2(rm.center.x - c0.x, rm.center.z - c0.z).length()
		if d < 80.0 * maker.dist_scale():
			continue
		var r: Vector3 = rm.radii
		var tall := 0 if r.y >= 12.0 else (1 if r.y >= 10.0 else 2)
		var wide := 0 if maxf(r.x, r.z) >= 24.0 else 1
		found.append([tall, wide, absf(d - WANT_DIST * maker.dist_scale()), i])
	found.sort()
	var out: Array[int] = []
	for f in found:
		out.append(int(f[3]))
	return out


# ---------------------------------------------------------------- its own frame (box metres; keep in step with make_brickcrown_ruin.py)
static func _smooth(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## Where the cave's own rock is meant to be: behind the keep, and round the courtyard behind the curtain wall (not the
## right tower, which stands in front of the rock on its lump). x, z: its box, after the shift.
static func in_rock_zone(x: float, z: float) -> bool:
	var lx := x - BlueprintLibrary.BRICK_SHIFT.x
	var lz := z - BlueprintLibrary.BRICK_SHIFT.z
	if lz < -11.2:
		return true
	return lx > 7.4 and lz < -5.8 and Vector2(lx - BlueprintLibrary.BRICK_RIGHT.x, lz - BlueprintLibrary.BRICK_RIGHT.z).length() > 4.2


const DIP_X := Vector2(4.8, 9.2)   ## the blueprint's dip (x 10.8..15.2, z -2.9..3.1 before the shift)
const DIP_Z := Vector2(3.1, 9.1)


## The dip in front of the gate: how deep the floor goes under its ground (0 elsewhere, -2.25 where the bridge's
## columns stand), with 1 m smooth edges round the blueprint's.
static func dip_at(x: float, z: float) -> float:
	return -G * _smooth(x - DIP_X.x + 0.5) * _smooth(DIP_X.y - x + 0.5) * _smooth(z - DIP_Z.x + 0.5) * _smooth(DIP_Z.y - z + 0.5)


## The rock lump under the right tower: how high it stands over the ground (2.25 under the tower, sloping to 0 at 5 m).
static func lump_at(x: float, z: float) -> float:
	var d := Vector2(x - BlueprintLibrary.BRICK_SHIFT.x - BlueprintLibrary.BRICK_RIGHT.x,
		z - BlueprintLibrary.BRICK_SHIFT.z - BlueprintLibrary.BRICK_RIGHT.z).length()
	return BlueprintLibrary.BRICK_LUMP * _smooth((5.0 - d) / 1.05)


## The ground in its box at (x, z): 2.25, down in the dip, up on the lump.
static func ground_at(x: float, z: float) -> float:
	return G + dip_at(x, z) + lump_at(x, z)


## A smooth bumpy number (-1..1) for the courtyard's rock: the same in every world.
static func _n(a: float, b: float) -> float:
	return sin(a * 1.7 + b * 0.6) * 0.5 + sin(a * 0.63 - b * 1.31 + 1.3) * 0.35 + sin(b * 2.3 + a * 0.2 + 4.1) * 0.15


## The courtyard cave (before the shift): its middle, half-widths (back and front), its front edge (inside the
## curtain wall's back half, so the wall hides the cut) and its sides (never into the rock round the two rooms on its
## left, whose stone front stands at x 8; never past the short wall from the right tower to the rock). Its paving
## is x 9..23.7, z -20..-5: the wobbly outline always reaches past it.
const YARD_C := Vector2(16.4, -12.4)
const YARD_HX := 8.6
const YARD_HZ_BACK := 8.4
const YARD_HZ_FRONT := 16.0
const YARD_FRONT := -4.4
const YARD_X := Vector2(8.2, 24.6)


## The courtyard's rock ceiling at (x, z) of its box (its ground + 3.6 m at the edge, up to about + 9 m in the middle,
## bumpy), or -1 outside its wobbly outline.
static func yard_ceiling(x: float, z: float) -> float:
	var lx := x - BlueprintLibrary.BRICK_SHIFT.x
	var lz := z - BlueprintLibrary.BRICK_SHIFT.z
	if lz > YARD_FRONT or lx < YARD_X.x or lx > YARD_X.y:
		return -1.0
	var dx := (lx - YARD_C.x) / YARD_HX
	var dz := (lz - YARD_C.y) / (YARD_HZ_BACK if lz < YARD_C.y else YARD_HZ_FRONT)
	var edge := 1.0 + 0.13 * _n(atan2(dz, dx) * 2.0, 0.7)   # (its outline wobbles in and out)
	var u := sqrt(dx * dx + dz * dz) / edge
	if u >= 1.0:
		return -1.0
	return G + 3.6 + 4.8 * sqrt(1.0 - u * u) + 0.8 * _n(lx * 0.45, lz * 0.45)


static var _ground: Array = []
static var _tops := {}   ## Vector2i 2 m cell -> how high its pieces reach there over its ground (m)
static var _clear := PackedFloat32Array()  ## how far each 1 m cell of its frame is from its ground (see clear_at)
const CLEAR_X := 36   ## that map covers x -36..36, z -32..32
const CLEAR_Z := 32


## Its ground in its own frame, every 2 m: under every piece (the courtyard and its rooms too), the courtyard cave and
## the yard in front of the terrace (to z 16). [Vector2, ...]
static func ground() -> Array:
	if _ground.is_empty():
		var cells := {}
		for p in BlueprintLibrary.make(BLUEPRINT).pieces:
			var c := Vector2i(roundi(p.pos.x / 2.0), roundi(p.pos.z / 2.0))
			cells[c] = true
			_tops[c] = maxf(float(_tops.get(c, 0.0)), p.pos.y)   # (its top over the ground: y - 2.25 + a piece's 2.25)
		for x in range(-11, 12):
			for z in range(-8, 9):
				if yard_ceiling(x * 2.0, z * 2.0) > 0.0:
					cells[Vector2i(x, z)] = true  # the courtyard cave
				if z >= 7 and absi(x) <= 10:
					cells[Vector2i(x, z)] = true  # the yard in front (z 14..16, x -20..20: what it digs)
		for c in cells:
			_ground.append(Vector2(c.x * 2.0, c.y * 2.0))
		_ground.sort()
	return _ground


## How high its pieces reach over the 2 m cell at (x, z) of its own frame (0 = only ground there).
static func top_at(x: float, z: float) -> float:
	ground()
	return float(_tops.get(Vector2i(roundi(x / 2.0), roundi(z / 2.0)), 0.0))


## How far (m) the point (x, z) of its own frame is from its ground (a quick map, made once; 99 off the map).
static func clear_at(x: float, z: float) -> float:
	var w := CLEAR_X * 2 + 1
	var h := CLEAR_Z * 2 + 1
	if _clear.is_empty():
		_clear.resize(w * h)
		_clear.fill(999.0)
		for g: Vector2 in ground():
			_clear[(roundi(g.y) + CLEAR_Z) * w + roundi(g.x) + CLEAR_X] = 0.0
		var d2 := sqrt(2.0)
		for pass_i in 2:  # (two sweeps: a quick distance map)
			var zs: Array = range(h) if pass_i == 0 else range(h - 1, -1, -1)
			var xs: Array = range(w) if pass_i == 0 else range(w - 1, -1, -1)
			var s: int = 1 if pass_i == 0 else -1
			for zi in zs:
				for xi in xs:
					var i: int = zi * w + xi
					var best := _clear[i]
					for o in [[-s, 0, 1.0], [0, -s, 1.0], [-s, -s, d2], [s, -s, d2]]:
						var nx: int = xi + int(o[0])
						var nz: int = zi + int(o[1])
						if nx >= 0 and nx < w and nz >= 0 and nz < h:
							best = minf(best, _clear[nz * w + nx] + float(o[2]))
					_clear[i] = best
	var cx := roundi(x)
	var cz := roundi(z)
	if absi(cx) > CLEAR_X or absi(cz) > CLEAR_Z:
		return 99.0
	return _clear[(cz + CLEAR_Z) * w + cx + CLEAR_X]


## Where the cave's own rock should be (x, z in its box, y over its ground): behind the keep (its back is at z -6),
## over the courtyard's dome, behind the courtyard and on its right, past the wall from the right tower to the rock.
const BACK := [
	[-11.0, -7.5, 3.0], [-7.0, -7.5, 3.0], [-3.0, -7.5, 3.0], [-11.0, -7.5, 7.0], [-7.0, -7.5, 7.0], [-3.0, -7.5, 7.0],
	[-11.0, -7.5, 11.0], [-7.0, -7.5, 11.0], [-3.0, -7.5, 11.0], [-11.0, -10.0, 3.0], [-7.0, -10.0, 3.0], [-3.0, -10.0, 3.0],
	[-11.0, -10.0, 7.0], [-7.0, -10.0, 7.0], [-3.0, -10.0, 7.0], [-11.0, -10.0, 11.0], [-7.0, -10.0, 11.0], [-3.0, -10.0, 11.0],
	[3.0, -3.0, 10.8], [8.0, -3.0, 10.8], [13.0, -3.0, 10.8], [3.0, -8.0, 10.8], [8.0, -8.0, 10.8], [13.0, -8.0, 10.8],
	[3.0, -3.0, 13.5], [8.0, -3.0, 13.5], [13.0, -3.0, 13.5], [3.0, -8.0, 13.5], [8.0, -8.0, 13.5], [13.0, -8.0, 13.5],
	[4.0, -17.0, 2.0], [9.0, -17.0, 2.0], [14.0, -17.0, 2.0], [4.0, -17.0, 6.0], [9.0, -17.0, 6.0], [14.0, -17.0, 6.0],
	[19.5, -8.0, 2.0], [19.5, -12.0, 2.0], [19.5, -8.0, 6.0], [19.5, -12.0, 6.0],
]
const BACK_ALL := 40
const BACK_MISS := 3.0   ## how much each back sample that's open air counts against a spot
const FRONT_COST := 8.0  ## and a way in that has to be dug out


## How many of the back samples are rock at this spot (p: its ground line under its middle).
static func back_rock(maker: CaveMaker, p: Vector3, basis: Basis) -> int:
	var n := 0
	for b in BACK:
		if maker.sdf_at(p + basis * Vector3(b[0], b[2], b[1])) < 0.0:
			n += 1
	return n


## The way in: in front of the terrace's grand stair (z 12) and the bridge's steps (x 6..8, z 10) (the owner rule F350).
## The yard is dug out to z 16, so rock there only costs a little digging: 0 = open, level ground already; 1 = rock or
## a bump to dig out; 2 = a drop (no spot for it). p: its ground line under its middle.
static func front_state(maker: CaveMaker, p: Vector3, basis: Basis) -> int:
	var st := 0
	for z in [16.0, 19.0, 22.0]:
		for x in [-14.0, -6.0, 1.0, 7.0, 16.0]:
			var at: Vector3 = p + basis * Vector3(x, 0, z)
			if maker.sdf_at(Vector3(at.x, p.y + 4.0, at.z)) <= 0.0:
				st = 1
				continue
			var f := maker.find_floor(at.x, at.z, p.y + 4.0).y
			if f < p.y - 1.5:
				return 2
			if f > p.y + 1.1:
				st = 1
	return st


## The spot (in the tallest caverns) with the flattest floor under its open parts, no column or other ruin on any of
## its ground, the least rock in the way of its pieces out in the open (up to each piece's own height), the cave's own
## rock behind the keep and round the courtyard, and the way in open; its front turned toward the way you come from if
## it fits that way. Besides a grid round the cavern's middle, it tries spots slid straight back until its back meets
## the cave wall (like the Smeltery, F866). past_columns = its second try (see columns_in).
## Returns {room, pos (its ground line under its middle), turn}.
static func pick(maker: CaveMaker, past_columns := false) -> Dictionary:
	var c0 := maker.cavern_spawn
	var best := {}
	var best_score := [INF]
	var pts := ground()
	for best_room in rooms_to_try(maker).slice(0, TRIES):
		var rc: Vector3 = maker.rooms[best_room].center
		var cols := []  # (only the columns near this cavern: quick)
		for o in maker._cols:
			if Vector2(o.x - rc.x, o.y - rc.z).length() < 80.0:
				cols.append(o)
		var tries := []  # [p, turn, how far from the middle (m)]
		for gx in range(-4, 5):
			for gz in range(-4, 5):
				var p := rc + Vector3(gx * 4.0, 0, gz * 4.0)
				for t in 4:
					tries.append([p, t, Vector2(gx, gz).length() * 4.0])
		for t in 4:  # slid back to the wall
			var basis := Basis(Vector3.UP, t * PI / 2.0)
			for lx in [-8.0, -4.0, 0.0, 4.0, 8.0]:
				var d := 0.0
				while d <= 44.0:
					var p: Vector3 = rc + basis * Vector3(lx, 0, -d)
					if maker.sdf_at(p + Vector3(0, 2.0, 0)) < 0.0:
						break  # (into the rock itself)
					var fy := maker.find_floor(p.x, p.z, rc.y + 4.0).y
					var n := 0
					for x in [-10.0, -6.0, -2.0, 4.0, 9.0, 14.0]:
						for y in [3.0, 7.0]:
							var bz := -7.5 if x < 0.0 else -4.0  # (behind the keep, in the courtyard)
							if maker.sdf_at(p + basis * Vector3(x, 0, bz) + Vector3(0, fy - p.y + y, 0)) < 0.0:
								n += 1
					if n >= 8:  # its back meets the wall here
						tries.append([p, t, Vector2(lx, d).length() * 0.5])
						break
					d += 2.0
		for tr in tries:
			var p: Vector3 = tr[0]
			var to: Vector3 = c0 - p  # its front (local +z) faces the way you come from, if it can
			var facing := posmod(roundi(atan2(to.x, to.z) / (PI / 2.0)), 4)
			var pen: float = [0, 5, 10, 5][posmod(int(tr[1]) - facing, 4)] + float(tr[2]) * 0.075
			var sc := _score(maker, p, int(tr[1]), pen, cols, pts, rc, past_columns, best_score[0])
			if sc < best_score[0]:
				best_score[0] = sc
				best = {room = best_room, pos = Vector3(p.x, _last_base, p.z), turn = int(tr[1])}
	return best


static var _last_base := 0.0  ## where its ground line goes at the spot _score last passed


## How bad a spot is (lower = better; INF = no good, or no better than `beat`).
static func _score(maker: CaveMaker, p: Vector3, turn: int, pen: float, cols: Array, pts: Array, rc: Vector3,
		past_columns: bool, beat: float) -> float:
	var basis := Basis(Vector3.UP, turn * PI / 2.0)
	var inv := basis.inverse()
	if not past_columns:  # (its second try: the columns in the way are taken out after, see columns_in)
		for o in cols:
			if _column_in(o, p, inv):
				return INF  # a stone column would stand in it (the placement rule)
	var mid := maker.find_floor(p.x, p.z, rc.y)
	var ys := []
	var lo := INF
	var hi := -INF
	for i in range(0, pts.size(), 4):
		var g: Vector2 = pts[i]
		var w: Vector3 = p + basis * Vector3(g.x, 0, g.y)
		if maker.is_reserved(Vector3(w.x, mid.y + 0.3, w.z), 2.0):
			return INF  # another ruin's (or a dungeon's) ground
		if in_rock_zone(g.x, g.y):
			continue  # (the rock is wanted there: the courtyard is dug out of it)
		var q := Vector3(w.x, mid.y + 4.0, w.z)  # (its floor, looked for only 3 m below the middle's: quick)
		while q.y > mid.y - 3.25 and maker.sdf_at(q) > 0.0:
			q.y -= 0.75
		if q.y > mid.y - 3.25:
			while maker.sdf_at(q + Vector3(0, 0.25, 0)) <= 0.0 and q.y < mid.y + 4.0:
				q.y += 0.25  # (back up to the floor's top, 0.25 m at a time)
		if q.y < mid.y - 3.0 and dip_at(g.x, g.y) > -0.5:
			return INF  # a drop or a chasm under it
		ys.append(q.y)
		lo = minf(lo, q.y)
		hi = maxf(hi, q.y)
		if (hi - lo) * 4.0 + pen >= beat:
			return INF  # already worse than the best spot so far (quick)
	if ys.size() < 8:
		return INF
	ys.sort()
	var base: float = ys[0] - 0.05
	var rock := 0
	for i in range(0, pts.size(), 3):  # rock in the way of its pieces out in the open, up to their own height
		var g: Vector2 = pts[i]
		if in_rock_zone(g.x, g.y):
			continue
		var top := top_at(g.x, g.y)
		for h in [2.0, 6.0, 10.0, 14.0, 18.0]:
			if h > top:
				break
			if maker.sdf_at(Vector3(p.x, base, p.z) + basis * Vector3(g.x, h, g.y)) < 0.0:
				rock += 1
	var score: float = (ys[-1] - ys[0]) * 4.0 + rock * 1.0 + pen
	if score >= beat:
		return INF
	var at := Vector3(p.x, base, p.z)
	var front := front_state(maker, at, basis)
	if front == 2:
		return INF  # a drop in front of the terrace
	score += front * FRONT_COST
	score += (BACK.size() - back_rock(maker, at, basis)) * BACK_MISS
	if score >= beat:
		return INF
	_last_base = base
	return score


static func _column_in(o: Vector4, p: Vector3, inv: Basis) -> bool:
	var l: Vector3 = inv * (Vector3(o.x, 0, o.y) - Vector3(p.x, 0, p.z))
	return clear_at(l.x, l.z) - 0.75 < o.z * 1.4 + 1.5


## The stone columns that would stand in it at this spot (its second try takes them out: the placement rule).
static func columns_in(maker: CaveMaker, spot: Dictionary) -> Array[int]:
	var inv := Basis(Vector3.UP, int(spot.turn) * PI / 2.0).inverse()
	var out: Array[int] = []
	for i in maker._cols.size():
		if _column_in(maker._cols[i], spot.pos, inv):
			out.append(i)
	return out


func _init(p_auth: GameAuthority) -> void:
	super(p_auth)
	name = "RuinBrickcrown"
	drop_rubble = false   # (its rubble lies where the plan says: on the floors it fell onto)
	stone_key = "brickcrown_keep"
	wood_key = "wooden_brickcrown"
	ruin_name = "brickcrown"
	hard_mat = "cut_stone"
	reach = REACH
	ground_y = G


## The Rebuilding Chest stands in front of the terrace, beside its grand stair (x -8..-4) and the bridge's steps (x 6..8).
func _chest_spots(_rad: float) -> Array[Vector2]:
	return [Vector2(-1.5, 13.5), Vector2(-10.5, 13.5), Vector2(11.0, 12.0), Vector2(2.5, 13.5), Vector2(-13.0, 14.5)]


func _path_z(_rad: float) -> float:
	return 15.0


func _ready() -> void:
	var st: String = auth.world_state.get("brickcrown", "")
	plan = load_plan(PLAN_PATH)
	if st == "" or plan.is_empty() or auth.world == null:
		queue_free()  # an older world (or no plan): no Brickcrown Keep
		return
	var spot: Dictionary = auth.world.maker.brickcrown_spot
	if spot.is_empty():
		spot = pick(auth.world.maker)
	if spot.is_empty():
		push_warning("RuinBrickcrown: no cavern for Brickcrown Keep")
		queue_free()
		return
	room = spot.room
	auth.world.maker.rooms[room].kind = "ruin"  # rock beetles guard it (every run, also after it's built)
	origin = spot.pos - Vector3(0, G, 0)   # (its box's bottom: the ground is 2.25 m up it)
	turn = spot.turn
	if st != "pending":
		built_origin = origin
		built_turn = turn
		set_process(false)
		return
	_carve = carve_points(origin, turn)


## The rock lump the right tower stands on (world space): balls of rock from its top down to the ground, every metre.
## F993 (owner, Dec 1: "the right circular tower had no rock underneath it"): where the cave's floor under it is
## lower than its ground, the balls go on down until they meet the cave's own rock (up to 12 m), so it never floats.
## sdf: the world's rock (World.sdf_at, read before any of it is grown); none = only down to its ground.
static func lump_points(at: Vector3, trn: int, sdf := Callable()) -> Array:
	var basis := Basis(Vector3.UP, trn * PI / 2.0)
	var out := []
	var c := Vector2(BlueprintLibrary.BRICK_SHIFT.x + BlueprintLibrary.BRICK_RIGHT.x, BlueprintLibrary.BRICK_SHIFT.z + BlueprintLibrary.BRICK_RIGHT.z)
	for ix in range(-5, 6):
		for iz in range(-5, 6):
			var x := c.x + ix
			var z := c.y + iz
			var h := lump_at(x, z)
			if h < 0.3:
				continue
			var y := G + h - FILL_R + 0.1 * _n(x, z)
			while y > G - FILL_R + 0.3:
				out.append(at + basis * Vector3(x, y, z))
				y -= 1.0
			var deep := 0
			while sdf.is_valid() and deep < 12 and float(sdf.call(at + basis * Vector3(x, y + 1.0 - FILL_R - 0.2, z))) > 0.0:
				out.append(at + basis * Vector3(x, y, z))  # (air under the last ball: one more, lower down)
				y -= 1.0
				deep += 1
	return out


## The courtyard cave (box metres): every metre inside its wobbly outline, from 0.9 m over the ground up to its bumpy
## dome, leaving the lump's rock alone.
static func courtyard_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for x in range(2, 19):
		for z in range(-17, 2):
			var top := yard_ceiling(x, z)
			if top < 0.0:
				continue
			var y := ground_at(x, z) + 0.9
			while y <= top - 0.6:
				out.append(Vector3(x, y, z))
				y += 1.0
	return out


## What it digs (ordinary digs: saved and sent to friends), in world space: the blueprint's own air cells (only round
## its pieces, never below its ground), the yard in front, the courtyard cave and the dip in front of the gate.
static func carve_points(at: Vector3, trn: int) -> Array:
	var basis := Basis(Vector3.UP, trn * PI / 2.0)
	var out := []
	var bp := BlueprintLibrary.make(BLUEPRINT)
	var sx := int(bp.size.x)
	var sz := int(bp.size.z)
	var i := 0
	for cy in int(bp.size.y):
		for cz in sz:
			for cx in sx:
				if bp.air[i] == 1:
					var c := Vector3(cx + 0.5 - sx * 0.5, cy + 0.5, cz + 0.5 - sz * 0.5)
					if c.y >= ground_at(c.x, c.z) + 0.9:
						out.append(at + basis * c)
				i += 1
	var y := G + 0.9
	while y <= G + 4.5:  # the yard in front of the terrace (dug down to its ground: the Rebuilding Chest stands there)
		for x in range(-20, 21):
			for z in range(12, 17):
				out.append(at + basis * Vector3(x, y, z))
		y += 1.2
	for c in courtyard_points():
		out.append(at + basis * c)
	var x := DIP_X.x - 1.0
	while x <= DIP_X.y + 1.0:  # the dip in front of the gate
		var z := DIP_Z.x - 1.0
		while z <= DIP_Z.y + 1.0:
			var h := dip_at(x, z)
			if h < -0.3:
				y = G + h + 1.0
				while y <= G + 1.5:
					out.append(at + basis * Vector3(x, y, z))
					y += 1.0
			z += 0.5
		x += 0.5
	var inv := basis.inverse()
	return out.filter(func(w: Vector3) -> bool: return not _bites_tower_rock(inv * (w - at)))


## F993 (owner, Dec 1: the right tower "had no rock underneath it"): a ball dug here (box space) would bite the rock
## lump under the right tower. Its balls are RuinTower.CARVE_RADIUS (1.1 m): over the lump's top (4.6 m round the
## tower's middle, its footings reach 3.6 m) they stay that far over it. (Its foot further out stays as dug before:
## the low rooms where the curtain walls meet the tower.)
static func _bites_tower_rock(c: Vector3) -> bool:
	var d := Vector2(c.x - BlueprintLibrary.BRICK_SHIFT.x - BlueprintLibrary.BRICK_RIGHT.x,
		c.z - BlueprintLibrary.BRICK_SHIFT.z - BlueprintLibrary.BRICK_RIGHT.z).length()
	return d < 4.6 and c.y < G + lump_at(c.x, c.z) + CARVE_RADIUS + 0.1


func _process(delta: float) -> void:
	if _state == "wait":
		_check -= delta
		if _check > 0.0:
			return
		_check = CHECK_EVERY
		var half: float = REACH + 4.0
		var box := AABB(origin + Vector3(-half, -2.0, -half), Vector3(half * 2.0, HEIGHT + 6.0, half * 2.0))
		if auth.world.terrain.is_area_meshed(box) and auth.world.is_ready_at(box.get_center(), half):
			_fill = lump_points(origin, turn, auth.world.sdf_at)
			print("RUIN_BRICKCROWN growing the lump under its right tower: %d balls" % _fill.size())
			_state = "fill"
		return
	if _state == "fill":
		var n := 0
		while not _fill.is_empty() and n < FILLS_PER_FRAME:
			auth.host_fill(_fill.pop_back(), FILL_R, Mat.STONE)
			n += 1
		if _fill.is_empty():
			_state = "carve"
		return
	if _state == "build":
		if not _build():
			return  # (a little each frame, F417)
		auth.world_state["brickcrown"] = "built"
		built_origin = origin
		built_turn = turn
		print("RUIN_BRICKCROWN built at %s (turn %d)" % [origin, turn])
		_state = "done"
		set_process(false)
		return
	super(delta)
