class_name CaveWalk
## The cave walker (owner, Dec 1, F989: "some caves are not connected, I had to go through walls"). Layout 21's zone 1.
## The plan joins every cave with tunnels, but the real rock can still leave a cave cut off: mostly a tunnel that comes
## in 5-22 m above a cave's floor (you can jump down, never climb back). So once the cave is planned, a robot walks the
## REAL floor from the first cavern like a dwarf would (climbs a jump's height per step, drops a few metres, uses the
## ladder shafts), and every cave it can't walk to AND back from gets an old sloped mineshaft dug to where its floor
## comes closest to the walked floor (gentle slope, through solid rock so it has a real floor). Then it walks again.
## Same seed = same mineshafts on every computer (no dice). Saved in the plan cache: the walk takes a minute or two.

const CELL := 1.5  ## m: the robot's step (a floor spot every 1.5 m)
const UP := 1.9  ## m it can climb from one spot to the next (a jump up a 52-degree slope)
const DOWN := 8.0  ## m it may drop
const HEAD := 1.6  ## m of air a floor spot needs above it
const SLOPE := 0.34  ## a dug mineshaft's slope (rise per metre)
const R := 2.4  ## a dug mineshaft's r (its floor is r * 0.6 below the line)
const ROUNDS := 5
const PER_ROUND := 14
const LADDER_REACH := 12  ## cells: how far apart (flat) a ladder shaft's two ends may be (18 m)
const REACH := 16  ## cells: how far apart (flat) a mineshaft's two ends may be (24 m)...
const FAR_REACH := 40  ## ...or, when nothing is that close, this far (60 m)
const DETOUR := 90.0  ## m: the last resort, a long mineshaft bending round a dungeon to walked floor this far away

var m: CaveMaker
var _cols := {}  ## column (Vector2i) -> floor heights (PackedFloat32Array)
var _shaft_cols := {}  ## columns inside a ladder shaft -> its top floor height
var debug := false
var _why := ""


func _init(maker: CaveMaker) -> void:
	m = maker


## Plans and digs the mineshafts (rounds of walk + dig). Returns them as pieces for the plan cache: [a, b] = a sloped
## mineshaft piece, [top, bottom, dir] = a ladder shaft (dir: flat, from the top tunnel toward the bottom one).
static var loud := false

static func repair(maker: CaveMaker) -> Array:
	var w := CaveWalk.new(maker)
	w.debug = loud
	var dug: Array = []
	for _r in ROUNDS:
		var home := w.home()
		var lost := w.lost_rooms(home)
		if loud:
			print("walk round %d: home %d, lost %d %s" % [_r, home.size(), lost.size(), lost])
		if lost.is_empty():
			break
		var added := w._join(home, lost, dug)  # (each one already dug and walked)
		if added.is_empty():
			break
	return dug


## Adds the dug mineshafts to the cave (also when they come from the plan cache).
static func apply(maker: CaveMaker, pieces: Array) -> void:
	if pieces.is_empty():
		return
	var run_start := -1
	for pc: Array in pieces:
		var s0 := maker.segments.size()
		if pc.size() == 3:  # a ladder shaft (as _plan_shafts makes them)
			maker.segments.append({a = pc[0], b = pc[1], r = CaveMaker.SHAFT_HALF, k = CaveMaker.SHAFT, h = 0.0, dir = pc[2]})
			maker.shafts.append({top = pc[0], bottom = pc[1], dir = pc[2], seg = s0})
			run_start = -1
			continue
		maker.segments.append({a = pc[0], b = pc[1], r = R, k = CaveMaker.MINE, h = 0.0, walk = true})
		if run_start < 0 or (pc[0] as Vector3).distance_to(maker.segments[s0 - 1].b) > 0.01:
			maker.mine_runs.append(Vector3i(s0, s0 + 1, maker.mine_runs.size()))
			maker.mine_rooms.append(Vector2i(-1, -1))
			run_start = s0
		else:
			var last: Vector3i = maker.mine_runs[maker.mine_runs.size() - 1]
			maker.mine_runs[maker.mine_runs.size() - 1] = Vector3i(last.x, s0 + 1, last.z)
	maker._bake_shapes()
	maker._index_mines()
	maker._corner_cache.clear()


# ------------------------------------------------------------------ the walk

## Floor heights in a column: rock below, HEAD m of air above.
func floors(c: Vector2i) -> PackedFloat32Array:
	var got = _cols.get(c)
	if got != null:
		return got
	var out := _scan_column(c)
	_cols[c] = out
	return out


func _scan_column(c: Vector2i) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var x := (c.x + 0.5) * CELL
	var z := (c.y + 0.5) * CELL
	var y := CaveMaker.Y_MAX - 1.0
	var air_top := INF
	var was_air := false
	while y > CaveMaker.Y_MIN + 1.0:
		var s := m.sdf_at(Vector3(x, y, z))
		if s > 0.0:
			if not was_air:
				air_top = y
			was_air = true
			y -= clampf(s * 0.9, 0.25, 4.0)
		else:
			# Refinement can only raise the floor. A short gap cannot gain headroom.
			if was_air and air_top - y >= HEAD:
				var lo := y
				var hi := y + 0.5
				for k in 4:
					var mid := (lo + hi) * 0.5
					if m.sdf_at(Vector3(x, mid, z)) > 0.0:
						hi = mid
					else:
						lo = mid
				if air_top - hi >= HEAD:
					out.append(hi)
			was_air = false
			y -= clampf(-s * 0.9, 0.25, 4.0)
	return out


# Sample one breadth of the search together. Workers only read the frozen cave,
# each writes one preallocated slot. Only the caller touches the floor cache.
func _scan_frontier(todo: Array[Vector3i], dirs: Array) -> void:
	var missing := {}
	for t in todo:
		for d: Vector2i in dirs:
			var c := Vector2i(t.x, t.z) + d
			if not _cols.has(c) and _in_zone(c):
				missing[c] = true
	if missing.size() < 8:
		return
	var cells := missing.keys()
	var results := []
	results.resize(cells.size())
	var scan := func(i: int) -> void:
		results[i] = _scan_column(cells[i])
	var group := WorkerThreadPool.add_group_task(scan, cells.size(), 4)
	WorkerThreadPool.wait_for_group_task_completion(group)
	for i in cells.size():
		_cols[cells[i]] = results[i]


func _index_shafts() -> void:
	_shaft_cols.clear()
	for sh: Dictionary in m.shafts:
		var t: Vector3 = sh.top
		for gx in range(floori((t.x - 2.0) / CELL), floori((t.x + 2.0) / CELL) + 1):
			for gz in range(floori((t.z - 2.0) / CELL), floori((t.z + 2.0) / CELL) + 1):
				var cx := (gx + 0.5) * CELL
				var cz := (gz + 0.5) * CELL
				if absf(cx - t.x) < CaveMaker.SHAFT_HALF + 0.4 and absf(cz - t.z) < CaveMaker.SHAFT_HALF + 0.4:
					_shaft_cols[Vector2i(gx, gz)] = t.y


func _in_zone(c: Vector2i) -> bool:
	return CaveMaker.biome_at(Vector3((c.x + 0.5) * CELL, 0.0, (c.y + 0.5) * CELL)) == "mossy"


## Every floor spot reachable from `start` (back = every spot that can reach it). Spots in `stop` are not walked past.
func walk(start: Vector3i, back: bool, stop := {}, prime := false, within := {}) -> Dictionary:
	var seen := {start: true}
	if start.y < 0:
		return {}
	var todo: Array[Vector3i] = [start]
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var next_layer: Array[Vector3i] = []
	while not todo.is_empty() or not next_layer.is_empty():
		if todo.is_empty():
			todo = next_layer
			next_layer = []
			_scan_frontier(todo, dirs)
		var t: Vector3i = todo.pop_back()
		if stop.has(t):
			continue
		var c := Vector2i(t.x, t.z)
		var h: float = floors(c)[t.y]
		var ladder = _shaft_cols.get(c)
		for d: Vector2i in dirs:
			var n := c + d
			if not _in_zone(n):
				continue
			var nf := floors(n)
			var ladder2 = _shaft_cols.get(n)
			for i in nf.size():
				var dy := nf[i] - h
				if back:
					dy = -dy
				var up := UP
				if ladder != null or ladder2 != null:
					up = 30.0  # (a ladder: up or down)
				if dy <= up and dy >= -DOWN:
					var key := Vector3i(n.x, i, n.y)
					if not seen.has(key) and (within.is_empty() or within.has(key)):
						seen[key] = true
						if prime:
							next_layer.append(key)
						else:
							todo.append(key)
	return seen


## The floor spot nearest p (at or a little above p's height), or y = -1.
func spot(p: Vector3) -> Vector3i:
	var c := Vector2i(floori(p.x / CELL), floori(p.z / CELL))
	var fl := floors(c)
	var best := -1
	for i in fl.size():
		if fl[i] < p.y + 2.0 and (best < 0 or absf(fl[i] - p.y) < absf(fl[best] - p.y)):
			best = i
	return Vector3i(c.x, best, c.y)


func height(k: Vector3i) -> float:
	var fl := floors(Vector2i(k.x, k.z))
	return fl[k.y] if k.y >= 0 and k.y < fl.size() else -1e6  # (a spot from before a dig changed its column)


func pos(k: Vector3i) -> Vector3:
	return Vector3((k.x + 0.5) * CELL, height(k), (k.z + 0.5) * CELL)


## The floor you can walk to and back from, from the first cavern.
func home() -> Dictionary:
	_index_shafts()
	var s := spot(m.cavern_spawn)
	# Block rock mutates its corner cache, so keep that style on one thread.
	# Replay the original depth-first walk over cached heights to preserve tie order.
	if _cols.size() == 1 and CaveMaker._style != CaveMaker.BLOCKS and OS.get_processor_count() >= 4:
		walk(s, false, {}, true)
	var there := walk(s, false)
	# Any return path from a reachable spot stays inside the forward search:
	# the dwarf can get to each intermediate spot along that same path.
	var back := walk(s, true, {}, false, there)
	var both := {}
	for k in there:
		if back.has(k):
			both[k] = true
	return both


## Which zone 1 caves (rooms, shrines) have no walked floor in them.
func lost_rooms(home: Dictionary) -> Array[int]:
	var cols := {}
	for k: Vector3i in home:
		var c := Vector2i(k.x, k.z)
		if not cols.has(c):
			cols[c] = []
		cols[c].append(height(k))
	var out: Array[int] = []
	for i in m.rooms.size():
		if wanted(m, i) and not room_reached(m, cols, i):
			out.append(i)
	return out


## Rooms the walk must reach: zone 1, open, not a sealed geode, not part of another cavern.
static func wanted(maker: CaveMaker, i: int) -> bool:
	var rm: Dictionary = maker.rooms[i]
	return CaveMaker.biome_at(rm.center) == "mossy" and not rm.get("sealed", false) and rm.get("kind", "") != "geode" \
		and not rm.has("lobe_of")


## Does the walked floor (column -> heights) come into room i?
static func room_reached(maker: CaveMaker, cols: Dictionary, i: int) -> bool:
	var c: Vector3 = maker.rooms[i].center
	var r: Vector3 = maker.rooms[i].radii
	var reach := maxf(maxf(r.x, r.z) * 0.8, 4.0)
	for gx in range(floori((c.x - reach) / CELL), floori((c.x + reach) / CELL) + 1):
		for gz in range(floori((c.z - reach) / CELL), floori((c.z + reach) / CELL) + 1):
			var hs = cols.get(Vector2i(gx, gz))
			if hs == null:
				continue
			var px := (gx + 0.5) * CELL
			var pz := (gz + 0.5) * CELL
			var e := Vector2((px - c.x) / maxf(r.x, 5.0), (pz - c.z) / maxf(r.z, 5.0)).length()
			if e > 0.8:
				continue
			for h: float in hs:
				if h > c.y - r.y * 1.3 - 2.0 and h < c.y + r.y:
					return true
	return false


# ------------------------------------------------------------------ digging

## Digs one mineshaft for each cut-off group of caves. Returns the new pieces.
# Preserve x then z traversal for ties, including the stride-two distant search.
static func _floor_rows(columns: Dictionary) -> Dictionary:
	var rows := {}
	for c: Vector2i in columns:
		if not rows.has(c.x):
			rows[c.x] = []
		rows[c.x].append(c.y)
	for row: Array in rows.values():
		row.sort()
	return rows


func _join(home: Dictionary, lost: Array[int], dug: Array) -> Array:
	var added: Array = []
	var home_cols := {}
	for k: Vector3i in home:
		var c := Vector2i(k.x, k.z)
		if not home_cols.has(c):
			home_cols[c] = []
		home_cols[c].append(k)
	var rows := _floor_rows(home_cols)
	var covered := {}
	for i in lost:
		if covered.has(i) or added.size() >= PER_ROUND * 3:
			continue
		var area := _area_of(i, home)
		if area.is_empty():
			continue
		# (other lost caves in the same walked area get joined by this one mineshaft)
		var area_cols := {}
		for k: Vector3i in area:
			var c := Vector2i(k.x, k.z)
			if not area_cols.has(c):
				area_cols[c] = []
			area_cols[c].append(height(k))
		for j in lost:
			if j != i and room_reached(m, area_cols, j):
				covered[j] = true
		# Each try is dug, then walked both ways; one that leaves a dwarf stuck (a cliff it can't climb, a pit it
		# can't get out of: a mineshaft only takes rock away, it never adds floor) is filled in again.
		var done := false
		var up := Vector3.UP * R * 0.6
		if debug:
			print("  cave %d: area %d spots" % [i, area.size()])
		var lines := _best_path(area, home_cols, rows, REACH, 2)
		if lines.is_empty():
			lines = _best_path(area, home_cols, rows, FAR_REACH, 8)  # (a cave far from the walked floor: a long mineshaft)
		for line: Array in lines:
			var pcs: Array = []
			for n in range(1, line.size()):
				pcs.append([line[n - 1], line[n]])
			if _try(pcs, line[0] - up, line[line.size() - 1] - up):
				for pc in pcs:
					added.append(pc)
					dug.append(pc)
				done = true
				break
		if done:
			continue
		# Too steep for a ramp: a ladder shaft (owner, Dec 1: "I really like those").
		for lad: Array in _best_ladder(area, home_cols, rows):
			if _try(lad, (lad[0] as Array)[0] - up, (lad[2] as Array)[1] - up):
				for pc in lad:
					added.append(pc)
					dug.append(pc)
				done = true
				break
		if done:
			continue
		# Still nothing (a dungeon between the cave and every near bit of walked floor): a long mineshaft with a bend
		# out round it, to walked floor further away.
		for line: Array in _detour_path(area, home_cols):
			var pcs: Array = []
			for n in range(1, line.size()):
				pcs.append([line[n - 1], line[n]])
			if _try(pcs, line[0] - up, line[line.size() - 1] - up):
				for pc in pcs:
					added.append(pc)
					dug.append(pc)
				break
	return added


## The last resort: mineshafts from the cut-off area to walked floor up to DETOUR m away, spread out (one home spot
## per 12 m square, not just the nearest), each straight or with one bend through solid rock, keeping off dungeons.
## Up to 4 tries, best first.
func _detour_path(area: Dictionary, home_cols: Dictionary) -> Array:
	# (the walked floor nearest a cut-off cave is often a dungeon's own floor: a dwarf walks through it, but a mineshaft
	# may never be dug into it. So only floor that's clear of dungeons and ruins counts here.)
	var reps := {}  # 12 m square -> one clear home spot in it
	var lo := Vector2(INF, INF)
	var hi := -lo
	for k: Vector3i in area:
		lo = lo.min(Vector2(k.x, k.z) * CELL)
		hi = hi.max(Vector2(k.x, k.z) * CELL)
	lo -= Vector2.ONE * DETOUR
	hi += Vector2.ONE * DETOUR
	for c: Vector2i in home_cols:
		var sq := Vector2i(floori(c.x * CELL / 12.0), floori(c.y * CELL / 12.0))
		if reps.has(sq) or c.x * CELL < lo.x or c.x * CELL > hi.x or c.y * CELL < lo.y or c.y * CELL > hi.y:
			continue
		for o: Vector3i in home_cols[c]:
			var q := pos(o) + Vector3.UP * 1.5
			if not m.is_reserved(q, 4.0):
				reps[sq] = o
				break
	var keys := area.keys()
	var every := maxi(1, keys.size() / 50)
	var pairs: Array = []  # [flat, area pos, home pos]
	for n in range(0, keys.size(), every):
		var a := pos(keys[n])
		if m.in_dungeon_stone(a + Vector3.UP * 1.5):
			continue
		for o: Vector3i in reps.values():
			var b := pos(o)
			var flat := Vector2(b.x - a.x, b.z - a.z).length()
			if flat <= DETOUR and flat >= absf(b.y - a.y) / SLOPE + 3.0:
				pairs.append([flat, a, b])
	pairs.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var tried: Array = []
	var good: Array = []  # [badness, pts]
	for p: Array in pairs:
		if tried.size() >= 30 or good.size() >= 4:
			break
		var a: Vector3 = p[1]
		var b: Vector3 = p[2]
		var far := true
		for t: Array in tried:
			far = far and ((t[0] as Vector3).distance_to(a) > 8.0 or (t[1] as Vector3).distance_to(b) > 8.0)
		if not far:
			continue
		tried.append([a, b])
		var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
		var side := Vector3(-flat.z, 0.0, flat.x).normalized()
		var best := []
		var best_bad := 3.0
		for off: float in [0.0, 0.3, -0.3, 0.6, -0.6, 1.0, -1.0]:
			for along: float in ([0.5] if off == 0.0 else [0.3, 0.5, 0.7]):
				var pts := [a, b]
				if off != 0.0:
					var w := Vector3(a.x, 0.0, a.z).lerp(Vector3(b.x, 0.0, b.z), along) + side * flat.length() * off
					var l1 := Vector2(w.x - a.x, w.z - a.z).length()
					var l2 := Vector2(b.x - w.x, b.z - w.z).length()
					w.y = lerpf(a.y, b.y, l1 / (l1 + l2))  # (the same gentle slope all the way)
					if absf(b.y - a.y) / (l1 + l2) > SLOPE or m.sdf_at(w + Vector3.UP * R * 0.6) > -2.0 \
							or m.in_dungeon_stone(w):
						continue
					pts = [a, w, b]
				var bad := _badness(pts)
				if debug:
					print("    detour %s via %s -> %s: bad %.1f (%s)" % [a.round(), (pts[1] as Vector3).round(), b.round(), bad, _why])
				if bad <= best_bad:
					best_bad = bad
					best = pts
			if not best.is_empty() and off == 0.0:
				break  # (straight is best)
		if not best.is_empty():
			good.append([best_bad, best])
	good.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var up := Vector3.UP * R * 0.6
	var out: Array = []
	for g: Array in good:
		var pts: Array = []
		for q: Vector3 in g[1]:
			pts.append(q + up)
		out.append(pts)
	return out


## Digs the pieces, then walks: can a dwarf go from a to b AND back (near the dig)? If not, fills them in again.
func _try(pieces: Array, a: Vector3, b: Vector3) -> bool:
	var s0 := m.segments.size()
	var sh0 := m.shafts.size()
	var r0 := m.mine_runs.size()
	apply(m, pieces)
	var previous := {}
	_forget(pieces, previous)
	_index_shafts()
	var lo := Vector2(minf(a.x, b.x), minf(a.z, b.z))
	var hi := Vector2(maxf(a.x, b.x), maxf(a.z, b.z))
	for pc: Array in pieces:  # (a bent mineshaft: the box holds its bend too)
		for q in pc:
			if q is Vector3:
				lo = lo.min(Vector2(q.x, q.z))
				hi = hi.max(Vector2(q.x, q.z))
	lo -= Vector2.ONE * 14.0
	hi += Vector2.ONE * 14.0
	var sa := spot(a + Vector3.UP * 0.5)
	var sb := spot(b + Vector3.UP * 0.5)
	var ok := sa.y >= 0 and sb.y >= 0 and _reach(sa, sb, lo, hi) and _reach(sb, sa, lo, hi)
	if debug:
		print("    dug %s -> %s: %s" % [a.round(), b.round(), "walks" if ok else "still stuck, filled in"])
	if ok:
		return true
	m.segments.resize(s0)
	m.shafts.resize(sh0)
	m.mine_runs.resize(r0)
	m.mine_rooms.resize(r0)
	m._bake_shapes()
	m._index_mines()
	m._corner_cache.clear()
	_forget(pieces)
	_cols.merge(previous)  # A rejected shaft restores the original geometry and floors.
	_index_shafts()
	return false


## Can a dwarf walk from spot `from` to spot `to`, staying inside the flat box lo..hi?
func _reach(from: Vector3i, to: Vector3i, lo: Vector2, hi: Vector2) -> bool:
	var goal := pos(to)
	var seen := {from: true}
	var todo: Array[Vector3i] = [from]
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not todo.is_empty():
		var t: Vector3i = todo.pop_back()
		var c := Vector2i(t.x, t.z)
		var h := height(t)
		if c == Vector2i(to.x, to.z) and absf(h - goal.y) < 1.0:
			return true
		var ladder = _shaft_cols.get(c)
		for d: Vector2i in dirs:
			var n := c + d
			var nx := (n.x + 0.5) * CELL
			var nz := (n.y + 0.5) * CELL
			if nx < lo.x or nx > hi.x or nz < lo.y or nz > hi.y:
				continue
			var nf := floors(n)
			var up := 30.0 if ladder != null or _shaft_cols.has(n) else UP
			for i in nf.size():
				var dy := nf[i] - h
				if dy <= up and dy >= -DOWN:
					var key := Vector3i(n.x, i, n.y)
					if not seen.has(key):
						seen[key] = true
						todo.append(key)
	return false


## The floor of cave i that can be walked both ways inside it (stops at the home floor).
func _area_of(i: int, home: Dictionary) -> Dictionary:
	var c: Vector3 = m.rooms[i].center
	var r: Vector3 = m.rooms[i].radii
	var s := Vector3i(0, -1, 0)
	for off: Vector2 in [Vector2.ZERO, Vector2(0.4, 0), Vector2(-0.4, 0), Vector2(0, 0.4), Vector2(0, -0.4)]:
		s = spot(Vector3(c.x + off.x * r.x, c.y - r.y * 0.3, c.z + off.y * r.z))
		if s.y >= 0:
			break
	if s.y < 0:
		return {}
	var there := walk(s, false, home)
	var back := walk(s, true, home, false, there)
	var both := {}
	for k in there:
		if back.has(k) and not home.has(k):
			both[k] = true
	return both


## The best mineshafts from the cut-off area to the home floor, best first: [[a, b], ...] (a gentle straight slope
## through solid rock). Their two ends must be far enough apart for the height between them at SLOPE.
func _best_path(area: Dictionary, home_cols: Dictionary, rows: Dictionary, reach: int, stride: int) -> Array:
	var pairs: Array = []  # [length, area spot, home spot]
	var n := 0
	var every := stride if area.size() > 400 else 1  # (every other spot is plenty)
	for k: Vector3i in area:
		n += 1
		if n % every != 0:
			continue
		var h := height(k)
		var best := {}  # (the nearest home spot each of 8 ways: so a blocked way still leaves others to try)
		var step := 1 if reach <= REACH else 2
		for gx in range(-reach, reach + 1, step):
			if not rows.has(k.x + gx):
				continue
			var row: Array = rows[k.x + gx]
			for j in range(row.bsearch(k.z - reach), row.size()):
				var gz: int = row[j] - k.z
				if gz > reach:
					break
				if step == 2 and (gz + reach) % 2 != 0:
					continue
				var hc: Array = home_cols[Vector2i(k.x + gx, k.z + gz)]
				var flat := Vector2(gx, gz).length() * CELL
				var way := posmod(roundi(atan2(gz, gx) / (TAU / 8.0)), 8)
				for o: Vector3i in hc:
					var need := absf(height(o) - h) / SLOPE + 3.0
					if flat >= need and (not best.has(way) or flat < best[way][0]):
						best[way] = [flat, k, o]
		for way in best:
			pairs.append(best[way])
	pairs.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var tried: Array = []
	var good: Array = []  # [badness, line]
	for p: Array in pairs:
		if tried.size() >= 24:
			break
		var a := pos(p[1])
		var b := pos(p[2])
		var far := true
		for t: Array in tried:
			far = far and ((t[0] as Vector3).distance_to(a) > 5.0 or (t[1] as Vector3).distance_to(b) > 5.0)
		if not far:
			continue
		tried.append([a, b])
		var line := [a, b]
		var bad := _badness(line)
		if debug:
			print("    try %s -> %s: bad %.1f (%s)" % [line[0].round(), line[1].round(), bad, _why])
		if bad <= 3.0:
			good.append([bad, line])
	if good.is_empty():
		# Something built in the way (a dungeon, a ruin): a mineshaft with one bend, around it.
		for t: Array in tried.slice(0, 12):
			var a: Vector3 = t[0]
			var b: Vector3 = t[1]
			var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
			var side := Vector3(-flat.z, 0.0, flat.x).normalized()
			for off: float in [0.4, -0.4, 0.8, -0.8]:
				var w := a.lerp(b, 0.5) + side * flat.length() * off
				var pts := [a, w, b]
				var bad := _badness(pts)
				if debug:
					print("    bend %s via %s -> %s: bad %.1f" % [a.round(), w.round(), b.round(), bad])
				if bad <= 3.0:
					good.append([bad, pts])
	good.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var up := Vector3.UP * R * 0.6
	var out: Array = []
	for g: Array in good.slice(0, 6):
		var pts: Array = []
		for q: Vector3 in g[1]:
			pts.append(q + up)
		out.append(pts)
	return out


## A ladder shaft between the cut-off area and the home floor where they lie above each other (a short flat mineshaft
## from each into solid rock, the ladder between): up to 4 tries [[top stub, shaft, bottom stub], ...], best first.
func _best_ladder(area: Dictionary, home_cols: Dictionary, rows: Dictionary) -> Array:
	var pairs: Array = []  # [cost, area spot, home spot]
	var n := 0
	var max_dy := CaveMaker.SHAFT_DROP_V22.y if m.made_layout >= 22 else 24.0  # (F1121: "some go way too high")
	for k: Vector3i in area:
		n += 1
		if n % 2 == 1 and area.size() > 400:
			continue
		var h := height(k)
		var best := INF
		var bk := Vector3i.ZERO
		for gx in range(-LADDER_REACH, LADDER_REACH + 1):
			if not rows.has(k.x + gx):
				continue
			var row: Array = rows[k.x + gx]
			for j in range(row.bsearch(k.z - LADDER_REACH), row.size()):
				var gz: int = row[j] - k.z
				if gz > LADDER_REACH:
					break
				var hc: Array = home_cols[Vector2i(k.x + gx, k.z + gz)]
				var flat := Vector2(gx, gz).length() * CELL
				if flat < 9.0:
					continue  # (the ladder stands halfway: 4.5 m or more of rock from each cave)
				for o: Vector3i in hc:
					var dy := absf(height(o) - h)
					var cost := absf(flat - 12.0) + dy * 0.3
					if dy >= 3.0 and dy <= max_dy and cost < best:
						best = cost
						bk = o
		if best < INF:
			pairs.append([best, k, bk])
	pairs.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var tried: Array[Vector3] = []
	var out: Array = []
	var reach := CaveMaker.MINE_HALF - CaveMaker.SHAFT_HALF + 0.1
	var up := Vector3.UP * R * 0.6
	for p: Array in pairs:
		if tried.size() >= 16:
			break
		var a := pos(p[1])
		var far := true
		for t in tried:
			far = far and t.distance_to(a) > 4.0
		if not far:
			continue
		tried.append(a)
		var b := pos(p[2])
		var top := a if a.y > b.y else b
		var bot := b if a.y > b.y else a
		var dir := Vector2(bot.x - top.x, bot.z - top.z).normalized()
		var d3 := Vector3(dir.x, 0.0, dir.y)
		var c := Vector2(top.x, top.z).lerp(Vector2(bot.x, bot.z), 0.5)
		var st := Vector3(c.x, top.y, c.y)
		var sb := Vector3(c.x, bot.y, c.y)
		if m.made_layout >= 22 and m.near_shaft(st, CaveMaker.SHAFT_APART * 0.5):
			continue  # (F1121: never two ladders side by side in one pit)
		if not _ladder_fits(c, top.y, bot.y, dir):
			if debug:
				print("    ladder %s -> %s: no room" % [top.round(), bot.round()])
			continue
		var stub_top := [top + up, st - d3 * (reach - 0.2) + up]
		var stub_bot := [sb + d3 * reach + up, bot + up]
		var bad := _badness([top, st]) + _badness([sb, bot])
		if debug:
			print("    ladder %s -> %s: bad %.1f (%s)" % [top.round(), bot.round(), bad, _why])
		if bad < 2.0:
			out.append([stub_top, [st, sb, dir], stub_bot])
			if out.size() >= 4:
				break
	return out


## Room for the walker's ladder shaft at c (flat): solid rock all round it between the two floors, nothing built.
## (Lighter than _plan_shafts' own check, which also keeps 3 m from every cave: these join two caves on purpose.
## The dig-and-walk try has the last word.)
func _ladder_fits(c: Vector2, top_floor: float, bot_floor: float, dir: Vector2) -> bool:
	var side := Vector2(-dir.y, dir.x)
	for o: Vector2 in [Vector2.ZERO, dir * 1.6, -dir * 1.6, side * 1.6, -side * 1.6]:
		var y := bot_floor + 3.8
		while y < top_floor - 0.6:
			if m.sdf_at(Vector3(c.x + o.x, y, c.y + o.y)) > -0.8:
				return false
			y += 1.5
	for y: float in [top_floor + 1.0, (top_floor + bot_floor) * 0.5, bot_floor + 1.0]:
		var p := Vector3(c.x, y, c.y)
		if _built(p, true) or m.in_dungeon_stone(p) or m.on_bridge(p, 3.0) or m._in_column(p, 3.0) or m._near_start(p) \
				or m.on_trail(p, 2.0):
			return false
	return true


## How bad a mineshaft floor line is: points with no rock under the floor (it would hang in open air), points in
## something built, plus a little for its length.
func _badness(pts: Array) -> float:
	var bad := 0.0
	_why = ""
	var total := 0.0
	for n in range(1, pts.size()):
		total += (pts[n] as Vector3).distance_to(pts[n - 1])
	var along := 0.0
	for n in range(1, pts.size()):
		var a: Vector3 = pts[n - 1]
		var b: Vector3 = pts[n]
		var ln := a.distance_to(b)
		var steps := maxi(1, ceili(ln / 1.5))
		for s in steps + 1:
			var p := a.lerp(b, float(s) / steps)
			var d := along + ln * s / steps
			var mid := d > 3.0 and d < total - 3.0  # (the ends stand on the floors they join)
			if mid and m.sdf_at(p - Vector3.UP * 0.8) > 0.0:
				bad += 1.0
				_why += "air "
			if mid and m.on_trail(p, 1.5):
				bad += 10.0  # (it would cut a trench across the old path)
				_why += "path "
			var q := p + Vector3.UP * 1.5
			# (where the mineshaft only runs through air that's already open, it changes nothing: fine even on a
			# ruin's ground. Never near the start, columns or bridges.)
			var open := m.sdf_at(p + Vector3.UP * 0.3) > 0.0 and m.sdf_at(q) > 0.0 and m.sdf_at(p + Vector3.UP * 2.8) > 0.0
			if (not open and (_built(q, d > 3.0) or m.in_dungeon_stone(q))) or m._in_column(q, 2.0) or m.on_bridge(q, 2.0) \
					or m._near_start(q) or m.in_start_plug(q) or m._region_dist(q) < 3.0:
				bad += 10.0
				if debug:
					_why += "res%d dun%d col%d bri%d st%d edge%d " % [int(_built(q, d > 3.0)), int(m.in_dungeon_stone(q)), int(m._in_column(q, 2.0)), int(m.on_bridge(q, 2.0)), int(m._near_start(q) or m.in_start_plug(q)), int(m._region_dist(q) < 3.0)]
		along += ln
	return bad + total * 0.01


## Is q on ground kept for something built? Under a ruin's ground, deep in solid rock (3 m: the mineshaft's own
## width and some) is fine: it never opens into the ruin's cave (except at its first end, the cut-off cave's own floor).
## A dungeon's ground never: dungeons are dug into the solid rock.
func _built(q: Vector3, not_start: bool) -> bool:
	for dg in m.dungeons:
		if DungeonMap.covers(dg, q, 2.0):
			return true
	if not m.is_reserved(q, 2.0):
		return false
	return not_start and m.sdf_at(q) > -3.0


## Forget the floors where new mineshafts were dug (they changed).
func _forget(pieces: Array, previous: Variant = null) -> void:
	for pc: Array in pieces:
		var lo: Vector3 = (pc[0] as Vector3).min(pc[1]) - Vector3.ONE * 6.0
		var hi: Vector3 = (pc[0] as Vector3).max(pc[1]) + Vector3.ONE * 6.0
		for gx in range(floori(lo.x / CELL), floori(hi.x / CELL) + 1):
			for gz in range(floori(lo.z / CELL), floori(hi.z / CELL) + 1):
				var cell := Vector2i(gx, gz)
				if previous != null and _cols.has(cell):
					previous[cell] = _cols[cell]
				_cols.erase(cell)
