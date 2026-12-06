class_name Structure
extends RefCounted
## Everything that's been built, and how steady each piece is (world doc 5.6).
##  - A piece touching rock is 100% steady ("anchored").
##  - Every other piece takes the best steadiness of a piece it touches, minus a loss:
##    the "up" loss if that neighbour is below it, the "sideways" loss otherwise.
##    Wood loses fast, stone slower, metal slowest.
##  - Below 10% a piece falls apart.

var pieces := {}  ## uid -> {piece, family, pos, rot, hp, anchored, stability}
var version := 0  ## goes up whenever a piece is added or removed (the hammer's colors refresh)
## Pieces by 4 m cell, so a piece only checks the pieces near it (checking every piece against every other piece
## took many seconds once a ruin of 700 pieces stood in the world). Neighbour lists are kept until something changes.
const CELL := 4.0
var _cells := {}   ## Vector3i -> Array of uids
var _nb := {}      ## uid -> its neighbours (kept up to date as pieces come and go)
var _boxes := {}   ## uid -> its box (F1176: worked out once, not every time a strength check looks at it)
var _log: Array = []  ## [version, box] of the last pieces added or taken away (F1176: a build site re-checks only near them)
const LOG_MAX := 512


func add(uid: int, piece: String, family: String, pos: Vector3, rot: int, anchored: bool) -> void:
	anchored = anchored or is_foundation(piece)  # foundations are always steady (spec §5)
	var old := AABB()
	if pieces.has(uid):
		old = box_of(uid)
		_leave_neighbors(uid)
		_unindex(uid)
	pieces[uid] = {piece = piece, family = family, pos = pos, rot = rot, hp = Pieces.hp(piece, family),
		anchored = anchored, stability = 1.0 if anchored else 0.0}
	_boxes[uid] = Pieces.box(piece, pos, rot)
	for c in _cells_of(Pieces.box(piece, pos, rot)):
		if not _cells.has(c):
			_cells[c] = []
		_cells[c].append(uid)
	_join_neighbors(uid)
	version += 1
	_note(_boxes[uid])
	if old.has_volume():
		_note(old)


## Only the pieces near a changed one have new neighbours (F565). F1176: their lists are kept and only told about the
## new or gone piece: forgetting them made every rebuilt piece work out ~30 lists again (17 ms a piece at the tower).
func _join_neighbors(uid: int) -> void:
	_nb.erase(uid)
	var me: Dictionary = pieces[uid]
	for other in near(box_of(uid)):
		if other != uid and _nb.has(other):
			var o: Dictionary = pieces[other]
			if _touching(o.piece, o.pos, o.rot, me):
				_nb[other].append(uid)


func _leave_neighbors(uid: int) -> void:
	_nb.erase(uid)
	for other in near(box_of(uid)):
		if _nb.has(other):
			_nb[other].erase(uid)


func _cells_of(b: AABB) -> Array:
	var lo := Vector3i(((b.position - Vector3.ONE * 0.25) / CELL).floor())
	var hi := Vector3i(((b.end + Vector3.ONE * 0.25) / CELL).floor())
	var out := []
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for z in range(lo.z, hi.z + 1):
				out.append(Vector3i(x, y, z))
	return out


## The pieces whose grid cells this box's cells touch (everything that could touch or overlap it). F565: checking
## only these instead of every piece in the world made the tower rebuild freeze for up to 0.7 s.
func near(b: AABB) -> Array:
	var out := []
	var seen := {}
	for c in _cells_of(b):
		for uid in _cells.get(c, []):
			if not seen.has(uid):
				seen[uid] = true
				out.append(uid)
	return out


func _unindex(uid: int) -> void:
	var p: Dictionary = pieces[uid]
	for c in _cells_of(Pieces.box(p.piece, p.pos, p.rot)):
		if _cells.has(c):
			_cells[c].erase(uid)


static func is_foundation(piece: String) -> bool:
	return Pieces.LIST.get(piece, {}).get("foundation", false)


## The hammer's strength colors (spec §5): blue ≥ 0.75, green ≥ 0.5, yellow ≥ 0.25, red below.
static func strength_color(s: float) -> Color:
	if s >= 0.75:
		return Color(0.35, 0.6, 1.0)
	if s >= 0.5:
		return Color(0.35, 0.9, 0.4)
	if s >= 0.25:
		return Color(1.0, 0.85, 0.25)
	return Color(1.0, 0.3, 0.25)


func remove(uid: int) -> void:
	var was := box_of(uid) if pieces.has(uid) else AABB()
	if pieces.has(uid):
		_leave_neighbors(uid)
		_unindex(uid)
	pieces.erase(uid)
	_boxes.erase(uid)
	version += 1
	_note(was)


## F1176 (owner, Dec 6: "the FPS dropped with every piece" while the tower rebuilt): takes a piece away and works out
## again only the pieces that could have leaned on it: ones weaker than it, joined to it through ones weaker than it
## (strength only flows from stronger to weaker, so nothing stronger got its strength through it). Same result as
## recompute(), without going over every piece in the world (~9,700 with all the ruins). Returns the pieces among them
## that are now too shaky (they should fall).
func remove_settled(uid: int) -> Array:
	if not pieces.has(uid):
		return []
	if not _settle_seed.is_empty() or not _settle_todo.is_empty():
		remove(uid)  # (a ruin still settling over a few frames: its strengths aren't final yet, so check everything)
		return recompute()
	var hit := {}
	var todo := [uid]
	while not todo.is_empty():
		var a: int = todo.pop_back()
		var a_box := box_of(a)
		var a_s: float = pieces[a].stability
		for other in near(a_box):
			if other == a or hit.has(other) or other == uid:
				continue
			var o: Dictionary = pieces[other]
			if o.anchored or o.stability > a_s:
				continue
			# (only if its strength is exactly what it gets through this one: one that gets as much from elsewhere keeps it)
			if absf(a_s - _loss(o.family, a_box, box_of(other), o.piece) - o.stability) > 0.0002 or not neighbors(other).has(a):
				continue
			hit[other] = true
			todo.append(other)
	remove(uid)
	var leans_on := {}  ## (among them: piece -> the ones that lean on it)
	for h in hit:  # (each starts from what the pieces around it that kept their strength give it)
		var me: Dictionary = pieces[h]
		var my_box := box_of(h)
		me.stability = 0.0
		for other in neighbors(h):
			if hit.has(other):
				if not leans_on.has(other):
					leans_on[other] = []
				leans_on[other].append(h)
			else:
				me.stability = maxf(me.stability, pieces[other].stability - _loss(me.family, box_of(other), my_box, me.piece))
	# Then it spreads among them, strongest first (so each is done once; going round in any order did them again and
	# again: 48 ms at the tower).
	var heap := _Heap.new()
	for h in hit:
		if pieces[h].stability > 0.0:
			heap.push(pieces[h].stability, h)
	while not heap.is_empty():
		var top_s := heap.top_value()
		var a: int = heap.pop()
		if top_s < pieces[a].stability - 0.00001 or not leans_on.has(a):
			continue  # (an old entry: it got stronger since)
		var a_box := box_of(a)
		for other in leans_on[a]:
			var o: Dictionary = pieces[other]
			var st: float = top_s - _loss(o.family, a_box, box_of(other), o.piece)
			if st > o.stability + 0.0001:
				o.stability = st
				heap.push(st, other)
	var falling := []
	for h in hit:
		if pieces[h].stability < Pieces.MIN_STABILITY:
			falling.append(h)
	return falling


func _note(b: AABB) -> void:
	_log.append([version, b])
	if _log.size() > LOG_MAX:
		_log = _log.slice(LOG_MAX / 2)


## The boxes of every piece added or taken away since `since` (a `version`), or null when that's too long ago to know.
func changed_since(since: int) -> Variant:
	if since == version:
		return []
	if since < 0 or since > version or _log.is_empty() or int(_log[0][0]) > since + 1:
		return null
	var out := []
	for e in _log:
		if int(e[0]) > since:
			out.append(e[1])
	return out


func box_of(uid: int) -> AABB:
	if _boxes.has(uid):
		return _boxes[uid]
	var p: Dictionary = pieces[uid]
	return Pieces.box(p.piece, p.pos, p.rot)


## Would a new piece overlap something already built? Outlines are shrunk a little first, so
## pieces that just touch (a wall on a floor's edge, two walls meeting at a corner, two triangles
## side by side) are fine. Uses the real outline seen from above (triangles, 30°/60° turns).
func overlaps(piece: String, pos: Vector3, rot: int) -> bool:
	var mine_y := _y_range(piece, pos, -0.16)
	var mine := _overlap_outline(piece, pos, rot)
	for uid in near(Pieces.box(piece, pos, rot)):
		var o: Dictionary = pieces[uid]
		if fits_inside(piece, o.piece) or fits_inside(o.piece, piece):
			continue  # a door goes inside a doorway
		if fits_under_stairs(piece, pos, rot, o) or fits_under_stairs(o.piece, o.pos, o.rot, {piece = piece, pos = pos, rot = rot}):
			continue  # F169: a chest, barrel or table in the open space under the stairs
		if halves_fit(piece, pos, rot, o):
			continue  # F733: a sloped wall and an upside-down one fill one wall spot together (any two materials)

		var oy := _y_range(o.piece, o.pos, -0.16)
		if mine_y.y <= oy.x or oy.y <= mine_y.x:
			continue
		if Pieces.outlines_overlap(mine, _overlap_outline(o.piece, o.pos, o.rot)):
			return true
	return false


## The outline used to test for overlaps: shrunk 16 cm all round, and walls (edge pieces) 30 cm at each end.
## Owner, Nov 20: walls sit fully on top of a triangle (15 cm in from its sides), so at its 60° corners the
## walls' middle lines cross 26 cm from the corner; they only touch there, so that mustn't count.
static func _overlap_outline(piece: String, pos: Vector3, rot: int) -> PackedVector2Array:
	var info: Dictionary = Pieces.LIST[piece]
	if info.has("overlap_rect"):  # only this part of it takes room (the corner turret: what juts past the tower)
		var r: Rect2 = info.overlap_rect
		var rb := Basis(Vector3.UP, Pieces.yaw_of(rot))
		var ro := PackedVector2Array()
		for q in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var w := rb * Vector3(q.x, 0, q.y)
			ro.append(Vector2(pos.x + w.x, pos.z + w.z))
		return ro
	if info.place != "edge":
		return Pieces.footprint(piece, pos, rot, -0.16)
	var s: Vector3 = info.size
	var hx := maxf(s.x * 0.5 - 0.3, 0.005)
	var hz := maxf(s.z * 0.5 - 0.16, 0.005)
	var b := Basis(Vector3.UP, Pieces.yaw_of(rot))
	var out := PackedVector2Array()
	for q in [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(hx, hz), Vector2(-hx, hz)]:
		var w := b * Vector3(q.x, 0, q.y)
		out.append(Vector2(pos.x + w.x, pos.z + w.z))
	return out


## The pieces in the way of placing `piece` there (the same test as overlaps()). (Rebuilding ruins, F350.)
func overlapping(piece: String, pos: Vector3, rot: int) -> Array:
	var out := []
	var mine_y := _y_range(piece, pos, -0.16)
	var mine := _overlap_outline(piece, pos, rot)
	for uid in near(Pieces.box(piece, pos, rot)):
		var o: Dictionary = pieces[uid]
		if fits_inside(piece, o.piece) or fits_inside(o.piece, piece):
			continue
		if fits_under_stairs(piece, pos, rot, o) or fits_under_stairs(o.piece, o.pos, o.rot, {piece = piece, pos = pos, rot = rot}):
			continue  # F169: a chest, barrel or table in the open space under the stairs
		if halves_fit(piece, pos, rot, o):
			continue  # F733: a sloped wall and an upside-down one fill one wall spot together (any two materials)
		var oy := _y_range(o.piece, o.pos, -0.16)
		if mine_y.y <= oy.x or oy.y <= mine_y.x:
			continue
		if Pieces.outlines_overlap(mine, _overlap_outline(o.piece, o.pos, o.rot)):
			out.append(uid)
	return out


## Bottom and top of a piece, grown (or shrunk, never past its middle).
static func _y_range(piece: String, pos: Vector3, grow: float) -> Vector2:
	var h: float = Pieces.LIST[piece].size.y
	var g := maxf(grow, -(h * 0.5 - 0.01))
	return Vector2(pos.y - g, pos.y + h + g)


## Do two pieces touch (or nearly: 6 cm)?
func _touching(piece: String, pos: Vector3, rot: int, other: Dictionary) -> bool:
	var a := _y_range(piece, pos, 0.06)
	var b := _y_range(other.piece, other.pos, 0.0)
	if a.y < b.x or b.y < a.x:
		return false
	return Pieces.outlines_overlap(Pieces.footprint(piece, pos, rot, 0.06), Pieces.footprint(other.piece, other.pos, other.rot, 0.0))


## Pieces made to sit inside another one's opening (and the roof window on its steep roof, F479).
## F169 (owner, Nov 22): stairs are open underneath, so a piece fits under one when every spot of it (seen from
## above) has room up to its top under the stairs' underside (PieceMesh.stair_underside).
static func fits_under_stairs(piece: String, pos: Vector3, rot: int, stair: Dictionary) -> bool:
	if not (stair.piece in ["stairs", "stairs_corner", "stairs_spiral"]) or piece.begins_with("stairs"):
		return false
	var top: float = pos.y + Pieces.LIST[piece].size.y - stair.pos.y
	if pos.y < stair.pos.y - 0.05:
		return false
	var s: Vector3 = Pieces.LIST[stair.piece].size
	var inv := Basis(Vector3.UP, Pieces.yaw_of(stair.rot)).inverse()
	var fp := Pieces.footprint(piece, pos, rot, -0.03)
	var lo := fp[0]
	var hi := fp[0]
	for q in fp:
		lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
		hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	const N := 8
	for ix in N + 1:
		for iz in N + 1:
			var q := Vector2(lerpf(lo.x, hi.x, float(ix) / N), lerpf(lo.y, hi.y, float(iz) / N))
			if ix > 0 and ix < N and iz > 0 and iz < N and not Geometry2D.is_point_in_polygon(q, fp):
				continue
			var l := inv * Vector3(q.x - stair.pos.x, 0, q.y - stair.pos.z)
			if PieceMesh.stair_underside(stair.piece, s, Vector2(l.x, l.z)) < top:
				return false
	return true


## F733 (owner, Nov 22: "a half wall that is stone and the other half wall that is wood... counted as the half wall,
## so you can combine them"): a Sloped Wall (full along the bottom) and a Sloped Wall (down) (full along the top) on
## the same wall spot, turned the same way, are the two halves of one square wall: they never overlap. (Half a turn
## apart they cross: both would fill the same side.)
const WALL_HALVES := ["sloped_wall", "sloped_wall_down"]


static func halves_fit(piece: String, pos: Vector3, rot: int, o: Dictionary) -> bool:
	if not (piece in WALL_HALVES and o.piece in WALL_HALVES) or piece == o.piece:
		return false
	if pos.distance_to(o.pos) > 0.05:
		return false
	var turn := fposmod(Pieces.yaw_of(rot) - Pieces.yaw_of(int(o.rot)), TAU)
	return turn < 0.01 or turn > TAU - 0.01


static func fits_inside(inner: String, outer: String) -> bool:
	return (inner == "door" and outer in ["doorway", "arch_doorway"]) or (inner == "gate_leaf" and outer == "gateway") 		or (inner == "dormer" and outer == "roof_45")


## Shrinks a box on every side, but never past its middle (thin walls stay valid boxes).
static func _shrunk(b: AABB, amount: float) -> AABB:
	var d := Vector3(minf(amount, b.size.x * 0.5 - 0.01), minf(amount, b.size.y * 0.5 - 0.01), minf(amount, b.size.z * 0.5 - 0.01))
	return AABB(b.position + d, b.size - d * 2.0)


func neighbors(uid: int) -> Array:
	if _nb.has(uid):
		return _nb[uid]
	var me: Dictionary = pieces[uid]
	var out := []
	var seen := {}
	for c in _cells_of(box_of(uid)):
		for other in _cells.get(c, []):
			if other != uid and not seen.has(other):
				seen[other] = true
				if _touching(me.piece, me.pos, me.rot, pieces[other]):
					out.append(other)
	_nb[uid] = out
	return out


## How steady a piece WOULD be if placed here (for the green/red ghost).
func preview_stability(piece: String, family: String, pos: Vector3, rot: int, anchored: bool) -> float:
	if anchored or is_foundation(piece):
		return 1.0
	var b := Pieces.box(piece, pos, rot)
	var best := 0.0
	for uid in near(b):
		var nb := box_of(uid)
		if not _touching(piece, pos, rot, pieces[uid]):
			continue
		best = maxf(best, pieces[uid].stability - _loss(family, nb, b, piece))
	return best


## Recomputes every piece's steadiness. Returns the uids that are now too shaky (they should fall).
func recompute() -> Array:
	for uid in pieces:
		pieces[uid].stability = 1.0 if pieces[uid].anchored else 0.0
	var changed := true
	var guard := 0
	while changed and guard < 500:
		changed = false
		guard += 1
		for uid in pieces:
			var me: Dictionary = pieces[uid]
			if me.anchored:
				continue
			var my_box := box_of(uid)
			for other in neighbors(uid):
				var s: float = pieces[other].stability - _loss(me.family, box_of(other), my_box, me.piece)
				if s > me.stability + 0.0001:
					me.stability = s
					changed = true
	var falling := []
	for uid in pieces:
		if pieces[uid].stability < Pieces.MIN_STABILITY:
			falling.append(uid)
	return falling


## F565: after one piece is added, only it and what it now helps hold up get steadier (adding a piece never makes
## anything weaker, so nothing new can fall). Spreads its strength out from it, instead of recompute() over every piece
## in the world (that took 40-150 ms per piece while rebuilding the tower). Same result as recompute().
func settle_added(uid: int) -> void:
	if not pieces.has(uid):
		return
	var me: Dictionary = pieces[uid]
	if not me.anchored:
		var my_box := box_of(uid)
		for other in neighbors(uid):
			me.stability = maxf(me.stability, pieces[other].stability - _loss(me.family, box_of(other), my_box, me.piece))
	var todo := [uid]
	var guard := 0
	while not todo.is_empty() and guard < 100000:
		guard += 1
		var a: int = todo.pop_back()
		var a_box := box_of(a)
		for other in near(a_box):
			var o: Dictionary = pieces[other]
			if other == a or o.anchored or not neighbors(other).has(a):
				continue
			var s: float = pieces[a].stability - _loss(o.family, a_box, box_of(other), o.piece)
			if s > o.stability + 0.0001:
				o.stability = s
				todo.append(other)


## F417 (Nov 27): settle_added for many new pieces at once (a ruin's 1000): each gets the best strength its neighbours
## give it, then strength spreads out from them only. Same result as recompute() after adding (nothing gets weaker),
## but it doesn't go over every piece in the world again and again (that was 335 ms after the Brickcrown went up).
## settle_start + settle_step(budget) do it a little each frame.
func settle_many(uids: Array) -> void:
	settle_start(uids)
	settle_step()


var _settle_seed: Array = []
var _settle_todo: Array = []


func settle_start(uids: Array) -> void:
	_settle_seed.append_array(uids)


## Goes on with the settling; `budget_ms` > 0 stops after about that long and returns false (call again). True = done.
func settle_step(budget_ms: float = -1.0) -> bool:
	var t0 := Time.get_ticks_usec()
	var n := 0
	while not _settle_seed.is_empty():
		n += 1
		if budget_ms > 0.0 and n % 8 == 0 and Time.get_ticks_usec() - t0 > budget_ms * 1000.0:
			return false
		var uid: int = _settle_seed.pop_back()
		if not pieces.has(uid):
			continue
		var me: Dictionary = pieces[uid]
		if not me.anchored:
			var my_box := box_of(uid)
			for other in neighbors(uid):
				me.stability = maxf(me.stability, pieces[other].stability - _loss(me.family, box_of(other), my_box, me.piece))
		_settle_todo.append(uid)
	var guard := 0
	while not _settle_todo.is_empty() and guard < 1000000:
		guard += 1
		if budget_ms > 0.0 and guard % 8 == 0 and Time.get_ticks_usec() - t0 > budget_ms * 1000.0:
			return false
		var a: int = _settle_todo.pop_back()
		if not pieces.has(a):
			continue
		var a_box := box_of(a)
		for other in near(a_box):
			var o: Dictionary = pieces[other]
			if other == a or o.anchored or not neighbors(other).has(a):  # (as recompute: what `other` itself touches)
				continue
			var st: float = pieces[a].stability - _loss(o.family, a_box, box_of(other), o.piece)
			if st > o.stability + 0.0001:
				o.stability = st
				_settle_todo.append(other)
	_settle_todo.clear()
	return true


## Loss for `family` sitting next to a neighbour box: "up" if the neighbour is underneath.
## Pillars and columns carry weight straight down very well (spec §5: only 0.02 going up).
static func _loss(family: String, neighbor: AABB, me: AABB, piece: String = "") -> float:
	var f: Dictionary = Pieces.FAMILIES[family]
	var below := neighbor.end.y <= me.position.y + 0.05
	if below and piece in ["pillar", "column"]:
		return minf(Pieces.PILLAR_UP_LOSS, f.up)
	return f.up if below else f.side


func to_data() -> Array:
	var out := []
	for uid in pieces:
		var p: Dictionary = pieces[uid]
		out.append([uid, p.piece, p.family, p.pos, p.rot, p.anchored, p.get("open", false)])
	return out


## A pile that always gives back its biggest value first (for remove_settled).
class _Heap:
	var v: PackedFloat64Array = []
	var u: PackedInt64Array = []

	func is_empty() -> bool:
		return v.is_empty()

	func top_value() -> float:
		return v[0]

	func push(value: float, uid: int) -> void:
		v.append(value)
		u.append(uid)
		var i := v.size() - 1
		while i > 0:
			var up := (i - 1) / 2
			if v[up] >= v[i]:
				break
			_swap(i, up)
			i = up

	func pop() -> int:
		var out := u[0]
		var last := v.size() - 1
		_swap(0, last)
		v.resize(last)
		u.resize(last)
		var i := 0
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var big := i
			if l < last and v[l] > v[big]:
				big = l
			if r < last and v[r] > v[big]:
				big = r
			if big == i:
				break
			_swap(i, big)
			i = big
		return out

	func _swap(a: int, b: int) -> void:
		var tv := v[a]
		v[a] = v[b]
		v[b] = tv
		var tu := u[a]
		u[a] = u[b]
		u[b] = tu
