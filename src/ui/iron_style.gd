class_name IronStyle
extends StyleBox
## Dec 10 (owner, artifact rounds: "dwarven strong and rough", "rusted, scratched"): old forged iron round every
## panel, slot, bar and button. Drawn in code each time its box draws: a hammered iron band with bevels, rust
## (worst low down, where damp gathers), scratches, gouges and chips; big panels get rough corner plates with a
## square bolt, a strap in the middle of each side and an engraved line; big slots get corner rivets; long thin
## boxes (the health/stamina bars) get an iron clamp at each end. Same seed for the same box, so it never flickers.

const IRON_TOP := Color(0.353, 0.333, 0.31)
const IRON_MID := Color(0.263, 0.247, 0.227)
const IRON_LOW := Color(0.176, 0.169, 0.157)
const RUST := Color(0.5, 0.245, 0.1)
const RUST_SPECKS := [Color(0.54, 0.28, 0.125), Color(0.66, 0.345, 0.15), Color(0.36, 0.18, 0.086), Color(0.745, 0.43, 0.2)]
const RAW := Color(0.85, 0.78, 0.67)  ## bright fresh metal on scratches and broken edges

var kind := "slot"  ## "panel", "slot", "bar" (long health/stamina bars) or "button"
var fill: StyleBox  ## drawn first, inside the iron
var ember := false  ## picked: a hot orange line glows just inside the iron


## F1364 (owner, Dec 12: "opening any menu drops the FPS a lot"): all those little shapes used to go to the card one
## by one, ~100-1000 drawing jobs per box, every frame (the bag alone: 16,000). Now every shape of one box goes
## into one triangle list, sent as ONE job, and the list is kept (same box, same place = same list) so a redraw
## doesn't roll all the rust and scratches again. Lines and dots keep their soft edges (a thin fading rim).
static var batched := true  ## false = the old way, one job per shape (kept only to compare the two in the test)
static var _cache := {}  ## box key -> [indices, points, colours]
static var _idx := PackedInt32Array()
static var _pts := PackedVector2Array()
static var _cols := PackedColorArray()
const FEATHER := 0.5  ## the soft rim on lines and dots (pixels each side), like Godot's own antialiasing
const CACHE_MAX := 600


func _draw(ci: RID, rect: Rect2) -> void:
	if fill:
		fill.draw(ci, rect)
	if not batched:
		_paint(ci, rect)
		return
	var key := "%s|%s|%s|%d" % [kind, ember, rect, ci.get_id()]
	var mesh: Array = _cache.get(key, [])
	if mesh.is_empty():
		_idx = PackedInt32Array()
		_pts = PackedVector2Array()
		_cols = PackedColorArray()
		_paint(ci, rect)
		mesh = [_idx, _pts, _cols]
		if _cache.size() >= CACHE_MAX:
			_cache.clear()  # (boxes that moved or resized leave old lists behind; start again now and then)
		_cache[key] = mesh
	if not (mesh[0] as PackedInt32Array).is_empty():
		RenderingServer.canvas_item_add_triangle_array(ci, mesh[0], mesh[1], mesh[2])


## Draws (or, batched, collects) the whole iron look of one box.
func _paint(ci: RID, rect: Rect2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([kind, int(rect.size.x), int(rect.size.y), ci.get_id()])
	var s := rect.size
	var big := minf(s.x, s.y) >= 50.0
	var bar := kind == "bar"
	var b := 6.0 if kind == "panel" else 4.5 if bar else 4.0 if big else 3.5 if kind == "button" else 3.0
	var ch := 9.0 if kind == "panel" else 3.0 if bar else 4.0 if big else 3.0
	var ring := _band(ci, rect, b, ch, rng, kind == "panel")
	if ember:
		var inner: PackedVector2Array = ring[1].duplicate()
		inner.append(inner[0])
		_polyline(ci, inner, [Color(UiKit.EMBER, 0.25)], 5.0, true)
		_polyline(ci, inner, [UiKit.EMBER], 1.6, true)
	var p := rect.position
	if kind == "panel":
		_panel_dress(ci, rect, b, rng)
	elif bar:
		var t := 70.0
		while t < s.x - 40.0:
			rivet(ci, p + Vector2(t + rng.randf_range(-3, 3), b * 0.5), 1.2)
			t += 90.0
		for side in [-1.0, 1.0]:  # a rough end clamp with a bolt, just outside each end
			var ex := p.x if side < 0 else p.x + s.x
			var cl := PackedVector2Array()
			for uv in [Vector2(2, -4), Vector2(-10, -4), Vector2(-11, s.y * 0.5), Vector2(-10, s.y + 4), Vector2(2, s.y + 4)]:
				cl.append(Vector2(ex - side * uv.x, p.y + uv.y) + _jit(rng, 0.7))  # uv.x < 0 = outside the end
			plate(ci, cl)
			dents(ci, cl, 6, rng)
			bolt(ci, Vector2(ex + side * 4.5, p.y + s.y * 0.5), minf(3.0, s.y * 0.12), rng.randf_range(-0.25, 0.25))
	elif big:
		for c in [Vector2(1, 1), Vector2(s.x - 1, 1), Vector2(1, s.y - 1), Vector2(s.x - 1, s.y - 1)]:
			rivet(ci, p + c + Vector2(signf(s.x * 0.5 - c.x), signf(s.y * 0.5 - c.y)) * (b * 0.5 + 0.5), 1.3)
	elif kind == "button":
		for x in [p.x + b * 0.5, p.x + s.x - b * 0.5]:
			bolt(ci, Vector2(x, p.y + s.y * 0.5), minf(2.6, s.y * 0.1), rng.randf_range(-0.25, 0.25))


## The iron band: outer and inner outlines with the same number of points, filled quad by quad (light on top,
## dark and rusty low down), then rust patches, hammer marks and scratches laid along it. Returns [outer, inner].
func _band(ci: RID, r: Rect2, b: float, ch: float, rng: RandomNumberGenerator, heavy: bool) -> Array:
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var oc := _octagon(r, ch)
	var ic := _octagon(r.grow(-b), maxf(1.0, ch - b * 0.6))
	for i in 8:
		var n := maxi(1, roundi(oc[i].distance_to(oc[(i + 1) % 8]) / 14.0))
		for k in n:
			var t := float(k) / n
			outer.append(oc[i].lerp(oc[(i + 1) % 8], t) + (_jit(rng, 0.6 if heavy else 0.35) if k else Vector2.ZERO))
			inner.append(ic[i].lerp(ic[(i + 1) % 8], t) + (_jit(rng, 0.25) if k else Vector2.ZERO))
	var m := outer.size()
	# shadow under the band
	var sh := PackedVector2Array()
	for q in outer:
		sh.append(q + Vector2(0, 2.0 if heavy else 1.2))
	_poly(ci, sh, [Color(0, 0, 0, 0.45)])
	for i in m:
		var j := (i + 1) % m
		var quad := PackedVector2Array([outer[i], outer[j], inner[j], inner[i]])
		var cols := PackedColorArray()
		for q in quad:
			cols.append(_iron_at(r, q.y))
		_poly(ci, quad, cols)
	# rust patches: a stain along a stretch of the band, thickest in its middle, mostly low down
	var patches := int((r.size.x + r.size.y) / (55.0 if heavy else 70.0)) + 1
	for _p in patches:
		var at := _low_index(outer, r, rng)
		var spread := rng.randf_range(1.0, 2.6)
		var strength := rng.randf_range(0.55, 1.0)
		for d in range(-3, 4):
			var i := posmod(at + d, m)
			var j := (i + 1) % m
			var a0 := strength * 0.55 * clampf(1.0 - absf(d) / spread, 0.0, 1.0)
			var a1 := strength * 0.55 * clampf(1.0 - absf(d + 1) / spread, 0.0, 1.0)
			if a0 + a1 > 0.01:
				_poly(ci, PackedVector2Array([outer[i], outer[j], inner[j], inner[i]]),
					[Color(RUST, a0), Color(RUST, a1), Color(RUST, a1), Color(RUST, a0)])
		for _s in int(14 * spread * strength):  # flaky specks
			var q := _band_pt(outer, inner, at + rng.randf_range(-spread, spread), rng.randf_range(0.1, 0.9))
			var c: Color = RUST_SPECKS[rng.randi() % RUST_SPECKS.size()]
			_circle(ci, q, rng.randf_range(0.3, 1.1), Color(c, rng.randf_range(0.35, 0.85) * strength), true)
	if heavy:  # fine hammer marks (a few hundred, not thousands: this redraws with the panel)
		for _h in int((r.size.x + r.size.y) * 0.5):
			var q := _band_pt(outer, inner, rng.randf() * m, rng.randf_range(0.15, 0.85))
			var rr := rng.randf_range(0.5, 1.6)
			_circle(ci, q + Vector2(0.4, 0.4), rr, Color(0, 0, 0, 0.22), true)
			_circle(ci, q - Vector2(0.3, 0.3), rr * 0.8, Color(1, 0.93, 0.84, 0.06), true)
	# scratches: short pale lines with a dark lower lip
	for _s in int((r.size.x + r.size.y) * (0.6 if heavy else 0.3)):
		var u := rng.randf() * m
		var ln := rng.randf_range(0.2, 0.8)
		var v0 := rng.randf_range(0.05, 0.95)
		var a := _band_pt(outer, inner, u, v0)
		var e := _band_pt(outer, inner, u + ln * (1.0 if rng.randf() < 0.5 else -1.0), clampf(v0 + rng.randf_range(-0.6, 0.6), 0.05, 0.95))
		_line(ci, a + Vector2(0.4, 0.4), e + Vector2(0.4, 0.4), Color(0, 0, 0, 0.45), 0.7, true)
		_line(ci, a, e, Color(RAW, rng.randf_range(0.2, 0.45)), 0.7, true)
	if heavy:  # deep gouges right across the band
		for _g in 6:
			var u := rng.randf() * m
			var a := _band_pt(outer, inner, u, 0.0)
			var e := _band_pt(outer, inner, u + rng.randf_range(-0.3, 0.3), 1.0)
			_line(ci, a + Vector2(0.6, 0.6), e + Vector2(0.6, 0.6), Color(0, 0, 0, 0.65), 1.5, true)
			_line(ci, a, e, Color(RAW, 0.55), 0.7, true)
	_bevel(ci, outer, 1.2 if heavy else 0.9, false)
	_bevel(ci, inner, 1.0 if heavy else 0.8, true)
	return [outer, inner]


## Corner plates, middle straps, the engraved line, chips and cracks: only on the big panels.
func _panel_dress(ci: RID, r: Rect2, b: float, rng: RandomNumberGenerator) -> void:
	var p := r.position
	var s := r.size
	var h2 := b * 0.5
	var mid := p + s * 0.5
	var gap := 48.0
	var runs := [[Vector2(p.x + gap, p.y + h2), Vector2(mid.x - 26, p.y + h2)], [Vector2(mid.x + 26, p.y + h2), Vector2(p.x + s.x - gap, p.y + h2)],
		[Vector2(p.x + gap, p.y + s.y - h2), Vector2(mid.x - 26, p.y + s.y - h2)], [Vector2(mid.x + 26, p.y + s.y - h2), Vector2(p.x + s.x - gap, p.y + s.y - h2)],
		[Vector2(p.x + h2, p.y + gap), Vector2(p.x + h2, mid.y - 26)], [Vector2(p.x + h2, mid.y + 26), Vector2(p.x + h2, p.y + s.y - gap)],
		[Vector2(p.x + s.x - h2, p.y + gap), Vector2(p.x + s.x - h2, mid.y - 26)], [Vector2(p.x + s.x - h2, mid.y + 26), Vector2(p.x + s.x - h2, p.y + s.y - gap)]]
	for run in runs:
		_engrave(ci, run[0], run[1])
	for _c in 12:  # small bits knocked off the outer edge
		var side := rng.randi() % 4
		var t := rng.randf_range(0.1, 0.9)
		if absf(t - 0.5) < 0.07:
			continue  # keep the middle straps whole
		var at: Vector2 = [Vector2(p.x + s.x * t, p.y), Vector2(p.x + s.x * t, p.y + s.y), Vector2(p.x, p.y + s.y * t), Vector2(p.x + s.x, p.y + s.y * t)][side]
		var nrm: Vector2 = [Vector2.DOWN, Vector2.UP, Vector2.RIGHT, Vector2.LEFT][side]
		_chip(ci, at, nrm, rng)
	for c in [[p, Vector2(1, 1)], [Vector2(p.x + s.x, p.y), Vector2(-1, 1)], [Vector2(p.x, p.y + s.y), Vector2(1, -1)], [p + s, Vector2(-1, -1)]]:
		_corner(ci, c[0], c[1], rng)
	for st in [[Vector2(mid.x, p.y + h2), false], [Vector2(mid.x, p.y + s.y - h2), false], [Vector2(p.x + h2, mid.y), true], [Vector2(p.x + s.x - h2, mid.y), true]]:
		_strap(ci, st[0], st[1], rng)
	_rust_run(ci, Vector2(mid.x - 6, p.y + 4), 8.0, rng)
	_rust_run(ci, Vector2(p.x + h2, mid.y + 8), 10.0, rng)


## A thick, rough, hammered iron plate (stubby L) held by one big square bolt and two rivets. No curls.
func _corner(ci: RID, at: Vector2, d: Vector2, rng: RandomNumberGenerator) -> void:
	var pts := PackedVector2Array()
	for uv in [Vector2(0, 3), Vector2(3, 0), Vector2(25, 0), Vector2(27, 3), Vector2(27, 10), Vector2(24, 12), Vector2(12, 12), Vector2(12, 24), Vector2(10, 27), Vector2(3, 27), Vector2(0, 25)]:
		pts.append(at + (uv + _jit(rng, 1.1)) * d)
	plate(ci, pts)
	dents(ci, pts, 26, rng)
	_rust_blob(ci, at + Vector2(rng.randf_range(6, 20), rng.randf_range(6, 9)) * d, rng.randf_range(4, 6), rng)
	if rng.randf() < 0.5:  # a crack running in from the plate's end
		var q := at + Vector2(rng.randf_range(18, 24), 1) * d
		var line := PackedVector2Array([q])
		var ang := atan2(d.y, d.x * 0.3)
		for _i in 4:
			ang += rng.randf_range(-0.55, 0.55)
			q += Vector2.from_angle(ang) * 2.3
			line.append(q)
		_polyline(ci, line, [Color(0, 0, 0, 0.8)], 0.9, true)
	bolt(ci, at + Vector2(6.5, 6.5) * d, 3.6, rng.randf_range(-0.25, 0.25))
	if d.y > 0 and rng.randf() < 0.7:
		_rust_run(ci, at + Vector2(6.5 * d.x, 10), 9.0, rng)
	rivet(ci, at + Vector2(6, 21.5) * d, 1.9)
	if rng.randf() < 0.35:
		hole(ci, at + Vector2(21.5, 6) * d, 1.9)  # this rivet fell out
	else:
		rivet(ci, at + Vector2(21.5, 6) * d, 1.9)


## Middle of a side: a short, rough iron strap with two rivets.
func _strap(ci: RID, at: Vector2, vertical: bool, rng: RandomNumberGenerator) -> void:
	var pts := PackedVector2Array()
	for uv in [Vector2(-11, -4), Vector2(-9, -6), Vector2(9, -6), Vector2(11, -4), Vector2(11, 4), Vector2(9, 6), Vector2(-9, 6), Vector2(-11, 4)]:
		pts.append(at + (Vector2(uv.y, uv.x) if vertical else uv) + _jit(rng, 0.8))
	plate(ci, pts)
	dents(ci, pts, 10, rng)
	var off := Vector2(0, 6) if vertical else Vector2(6, 0)
	rivet(ci, at - off, 1.9)
	rivet(ci, at + off, 1.9)


## Engraved line along the band's middle: little diamonds and chisel nicks, a stud now and then.
func _engrave(ci: RID, a: Vector2, b: Vector2) -> void:
	var ln := a.distance_to(b)
	if ln < 20.0:
		return
	var u := (b - a) / ln
	var n := Vector2(-u.y, u.x)
	var t := 11.0
	var i := 0
	while t < ln - 5.5:
		var q := a + u * t
		if i % 6 == 3:
			rivet(ci, q, 1.6)
		else:
			for pass_ in 2:
				var off := Vector2(0.5, 0.5) if pass_ == 0 else Vector2.ZERO
				var col := Color(0.88, 0.83, 0.75, 0.22) if pass_ == 0 else Color(0, 0, 0, 0.6)
				if i % 2 == 0:
					var dm := PackedVector2Array([q + off + Vector2(-1.5, 0), q + off + Vector2(0, -2.1), q + off + Vector2(1.5, 0), q + off + Vector2(0, 2.1), q + off + Vector2(-1.5, 0)])
					_polyline(ci, dm, [col], 0.8, true)
				else:
					_line(ci, q + off - n * 1.8, q + off + n * 1.8, col, 1.0, true)
		t += 11.0
		i += 1


## A small bit knocked off the outer edge: a sunken dark bite with a bright raw-metal rim.
func _chip(ci: RID, at: Vector2, nrm: Vector2, rng: RandomNumberGenerator) -> void:
	var tg := Vector2(-nrm.y, nrm.x)
	var w := rng.randf_range(3, 7)
	var dp := rng.randf_range(1.5, 3.5)
	var edge := PackedVector2Array([at - tg * w, at - tg * w * 0.4 + nrm * dp * 0.8, at + tg * w * 0.1 + nrm * dp, at + tg * w * 0.6 + nrm * dp * 0.5, at + tg * w])
	var bite := edge.duplicate()
	bite.append(at + tg * w - nrm * 0.5)
	bite.append(at - tg * w - nrm * 0.5)
	_poly(ci, bite, [Color(0.06, 0.055, 0.05)])
	_polyline(ci, edge, [Color(RAW, 0.6)], 0.7, true)


func _rust_blob(ci: RID, at: Vector2, rad: float, rng: RandomNumberGenerator) -> void:
	_soft_dot(ci, at, rad, Color(RUST, 0.5))
	for _s in int(rad * 4):
		var q := at + Vector2.from_angle(rng.randf() * TAU) * rad * pow(rng.randf(), 1.6)
		var c: Color = RUST_SPECKS[rng.randi() % RUST_SPECKS.size()]
		_circle(ci, q, rng.randf_range(0.3, 1.0), Color(c, rng.randf_range(0.4, 0.85)), true)


## Rust that has run down from a bolt.
func _rust_run(ci: RID, at: Vector2, ln: float, rng: RandomNumberGenerator) -> void:
	for _k in 2:
		var x := at.x + rng.randf_range(-1.5, 1.5)
		var l := ln * rng.randf_range(0.6, 1.0)
		var line := PackedVector2Array([Vector2(x, at.y), Vector2(x + rng.randf_range(-1, 1), at.y + l * 0.5), Vector2(x + rng.randf_range(-1, 1), at.y + l)])
		_polyline(ci, line, [Color(0.55, 0.27, 0.11, 0.55), Color(0.55, 0.27, 0.11, 0.3), Color(0.55, 0.27, 0.11, 0)], rng.randf_range(1.0, 2.4), true)


## A raised iron plate: soft shadow, top-lit fill, bevelled edge.
static func plate(ci: RID, pts: PackedVector2Array) -> void:
	var box := _bounds(pts)
	var sh := PackedVector2Array()
	for q in pts:
		sh.append(q + Vector2(0.8, 1.6))
	_poly(ci, sh, [Color(0, 0, 0, 0.6)])
	var cols := PackedColorArray()
	for q in pts:
		cols.append(Color(0.54, 0.51, 0.467).lerp(Color(0.216, 0.2, 0.18), (q.y - box.position.y) / maxf(box.size.y, 1.0)))
	_poly(ci, pts, cols)
	_bevel(ci, pts, 1.0, false)


static func dents(ci: RID, pts: PackedVector2Array, n: int, rng: RandomNumberGenerator) -> void:
	var box := _bounds(pts).grow(-2.5)
	for _i in n:
		var q := box.position + Vector2(rng.randf(), rng.randf()) * box.size
		if not Geometry2D.is_point_in_polygon(q, pts):
			continue
		var r := rng.randf_range(0.6, 1.8)
		_circle(ci, q + Vector2(0.5, 0.5), r, Color(0, 0, 0, 0.3), true)
		_circle(ci, q - Vector2(0.4, 0.4), r * 0.8, Color(1, 0.93, 0.84, 0.08), true)


## Domed rivet on a dark washer, lit from the top-left.
static func rivet(ci: RID, at: Vector2, r: float) -> void:
	_circle(ci, at + Vector2(r * 0.18, r * 0.28), r + 1.6, Color(0, 0, 0, 0.55), true)
	_circle(ci, at, r + 1.2, Color(0.15, 0.137, 0.12), true)
	_circle(ci, at, r, Color(0.3, 0.28, 0.26), true)
	_circle(ci, at - Vector2(r, r) * 0.18, r * 0.72, Color(0.61, 0.576, 0.525), true)
	_circle(ci, at - Vector2(r * 0.38, r * 0.42), r * 0.26, Color(1, 0.98, 0.94, 0.85), true)


static func hole(ci: RID, at: Vector2, r: float) -> void:
	_circle(ci, at, r + 1.4, Color(0.47, 0.23, 0.094, 0.6), true)
	_circle(ci, at, r * 0.85, Color(0.043, 0.04, 0.035), true)


## Square-headed bolt, slightly turned: four bevelled faces, lit from the top-left.
static func bolt(ci: RID, at: Vector2, s: float, rot: float) -> void:
	var c := PackedVector2Array()
	for k in 4:
		c.append(at + Vector2.from_angle(rot + k * PI / 2 + PI / 4) * s * 1.41)
	var sh := PackedVector2Array()
	for q in c:
		sh.append(q + Vector2(1, 1.6))
	_poly(ci, sh, [Color(0, 0, 0, 0.6)])
	for k in 4:
		var a := c[k]
		var b := c[(k + 1) % 4]
		var lit := -(((a + b) * 0.5 - at).x + ((a + b) * 0.5 - at).y)
		var col := Color(0.59, 0.557, 0.51) if lit > s * 0.5 else Color(0.43, 0.404, 0.37) if lit > 0 else Color(0.27, 0.255, 0.23) if lit > -s * 0.5 else Color(0.17, 0.16, 0.15)
		_poly(ci, PackedVector2Array([at, a, b]), [col])
	var top := PackedVector2Array()
	for q in c:
		top.append(at + (q - at) * 0.55)
	_poly(ci, top, [Color(0.357, 0.333, 0.3)])
	var edge := c.duplicate()
	edge.append(c[0])
	_polyline(ci, edge, [Color(0, 0, 0, 0.7)], 0.8, true)


## Edge light: faces turned to the top-left catch light, the others fall dark (flip = a sunken edge).
static func _bevel(ci: RID, pts: PackedVector2Array, w: float, flip: bool) -> void:
	var centre := _bounds(pts).get_center()
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var n := Vector2(b.y - a.y, a.x - b.x).normalized()
		if n.dot((a + b) * 0.5 - centre) < 0:
			n = -n
		var lit := -(n.x + n.y) * 0.7071 * (-1.0 if flip else 1.0)
		var col := Color(0.88, 0.83, 0.75, 0.65 * lit) if lit > 0 else Color(0, 0, 0, -0.7 * lit)
		_line(ci, a, b, col, w, true)


static func _soft_dot(ci: RID, at: Vector2, rad: float, col: Color) -> void:
	var pts := PackedVector2Array([at])
	var cols := PackedColorArray([col])
	for k in 13:
		pts.append(at + Vector2.from_angle(k * TAU / 12) * rad)
		cols.append(Color(col, 0))
	_tris(ci, _fan(13), pts, cols)


static func _fan(n: int) -> PackedInt32Array:
	var idx := PackedInt32Array()
	for k in range(1, n):
		idx.append_array([0, k, k + 1])
	return idx


static func _bounds(pts: PackedVector2Array) -> Rect2:
	var r := Rect2(pts[0], Vector2.ZERO)
	for q in pts:
		r = r.expand(q)
	return r


static func _octagon(r: Rect2, ch: float) -> PackedVector2Array:
	var x := r.position.x
	var y := r.position.y
	var w := r.size.x
	var h := r.size.y
	return PackedVector2Array([Vector2(x + ch, y), Vector2(x + w - ch, y), Vector2(x + w, y + ch), Vector2(x + w, y + h - ch),
		Vector2(x + w - ch, y + h), Vector2(x + ch, y + h), Vector2(x, y + h - ch), Vector2(x, y + ch)])


## A point on the band: u runs along it (in outline points, wraps round), v goes across (0 outer, 1 inner).
static func _band_pt(outer: PackedVector2Array, inner: PackedVector2Array, u: float, v: float) -> Vector2:
	var m := outer.size()
	var i := posmod(floori(u), m)
	var j := (i + 1) % m
	var f := u - floorf(u)
	return outer[i].lerp(outer[j], f).lerp(inner[i].lerp(inner[j], f), v)


## Iron colour by height: lighter on top, darker and rust-stained near the bottom (damp gathers low).
static func _iron_at(r: Rect2, y: float) -> Color:
	var t := clampf((y - r.position.y) / maxf(r.size.y, 1.0), 0.0, 1.0)
	var c := IRON_TOP.lerp(IRON_MID, t / 0.45) if t < 0.45 else IRON_MID.lerp(IRON_LOW, (t - 0.45) / 0.55)
	return c.lerp(RUST, 0.4 * clampf((t - 0.55) / 0.45, 0.0, 1.0))


## An outline point in the lower part of the box, where rust likes to sit (now and then anywhere).
static func _low_index(outer: PackedVector2Array, r: Rect2, rng: RandomNumberGenerator) -> int:
	for _t in 6:
		var i := rng.randi() % outer.size()
		if outer[i].y > r.position.y + r.size.y * 0.4 or rng.randf() < 0.25:
			return i
	return rng.randi() % outer.size()


static func _jit(rng: RandomNumberGenerator, j: float) -> Vector2:
	return Vector2(rng.randf_range(-j, j), rng.randf_range(-j, j))


# --- the pen: one shape at a time (old way) or into the box's one triangle list (F1364) ---

static func _add(idx: PackedInt32Array, pts: PackedVector2Array, cols: PackedColorArray) -> void:
	var base := _pts.size()
	_pts.append_array(pts)
	_cols.append_array(cols)
	for i in idx:
		_idx.append(base + i)


static func _poly(ci: RID, pts: PackedVector2Array, cols: PackedColorArray) -> void:
	if not batched:
		RenderingServer.canvas_item_add_polygon(ci, pts, cols)
		return
	var tri := Geometry2D.triangulate_polygon(pts)
	if tri.is_empty():
		return  # (Godot's own polygon draws nothing for a shape it can't cut into triangles either)
	var c := cols
	if cols.size() != pts.size():
		c = PackedColorArray()
		c.resize(pts.size())
		c.fill(cols[0])
	_add(tri, pts, c)


static func _tris(ci: RID, idx: PackedInt32Array, pts: PackedVector2Array, cols: PackedColorArray) -> void:
	if not batched:
		RenderingServer.canvas_item_add_triangle_array(ci, idx, pts, cols)
		return
	_add(idx, pts, cols)


## A straight stroke from a to b, colour ca at a and cb at b, with a soft rim.
static func _stroke(a: Vector2, b: Vector2, ca: Color, cb: Color, w: float) -> void:
	var d := b - a
	if d.length_squared() < 0.0001:
		return
	var n := Vector2(-d.y, d.x).normalized()
	var h := w * 0.5
	var o := n * (h + FEATHER)
	var k := n * h
	var base := _pts.size()
	# rows across the stroke: faded edge, solid, solid, faded edge (at a, then at b)
	_pts.append_array([a + o, a + k, a - k, a - o, b + o, b + k, b - k, b - o])
	_cols.append_array([Color(ca, 0), ca, ca, Color(ca, 0), Color(cb, 0), cb, cb, Color(cb, 0)])
	for r in 3:
		_idx.append_array([base + r, base + r + 1, base + 4 + r + 1, base + r, base + 4 + r + 1, base + 4 + r])


static func _line(ci: RID, a: Vector2, b: Vector2, col: Color, w: float, aa: bool) -> void:
	if not batched:
		RenderingServer.canvas_item_add_line(ci, a, b, col, w, aa)
		return
	_stroke(a, b, col, col, w)


static func _polyline(ci: RID, pts: PackedVector2Array, cols: PackedColorArray, w: float, aa: bool) -> void:
	if not batched:
		RenderingServer.canvas_item_add_polyline(ci, pts, cols, w, aa)
		return
	for i in pts.size() - 1:
		_stroke(pts[i], pts[i + 1], cols[mini(i, cols.size() - 1)], cols[mini(i + 1, cols.size() - 1)], w)


## A filled dot: a solid middle and a rim that fades out, together as wide as the asked size.
static func _circle(ci: RID, at: Vector2, r: float, col: Color, aa: bool) -> void:
	if not batched:
		RenderingServer.canvas_item_add_circle(ci, at, r, col, aa)
		return
	var seg := clampi(int(r * 2.5) + 5, 6, 20)  # (specks are 1-2 px: 6 sides read as round)
	var inner := maxf(r - FEATHER, 0.0)
	var outer := r + FEATHER
	var base := _pts.size()
	_pts.append(at)
	_cols.append(col)
	for k in seg:
		var u := Vector2.from_angle(k * TAU / seg)
		_pts.append(at + u * inner)
		_cols.append(col)
		_pts.append(at + u * outer)
		_cols.append(Color(col, 0))
	for k in seg:
		var i0 := base + 1 + k * 2
		var i1 := base + 1 + ((k + 1) % seg) * 2
		_idx.append_array([base, i0, i1, i0, i0 + 1, i1 + 1, i0, i1 + 1, i1])
