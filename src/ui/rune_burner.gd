class_name RuneBurner
extends Node2D
## Dec 10 (owner OK'd the artifact): now and then a big dwarf rune burns itself into an empty spot of a panel,
## stroke by stroke, white-hot, cools to a crystal-blue glow, hums for a few seconds, then fades in a puff of
## smoke and leaves a dark scorch that slowly goes. Three kinds: a word (a row of letters on a line), a bind
## (two letters joined in brackets) and a seal (an octagon ring with letters round it and a bind in the middle).
## The letters are our own made-up alphabet: straight chisel strokes only. Lives inside UiKit.panel().

const GLOW := Color(0.45, 0.85, 0.92)  ## crystal blue (owner: runes that "hum in and out, like crystals")
const HOT := Color(1.0, 0.957, 0.863)
const EMBER := Color(1.0, 0.478, 0.133)
const W := 0.62  ## letter width, as a share of its height
const FADE := 1.7
const SCORCH_TAIL := 2.2
const EDGE := 16.0  ## keep this far in from the panel's edge (the iron band and its corner plates)
const CLEAR := 8.0  ## and this far from anything in the panel

static var _glyphs: Array = []  ## letters with a diamond dot sometimes (seed 1207)
static var _plain: Array = []  ## letters without (seed 9157)

var _clock := 0.0
var _next := 1.2
var _runes: Array = []  ## {strokes: Array[PackedVector2Array], width, cum: PackedFloat32Array, total, born, draw_t, life, box, seal}
var _smoke: Array = []  ## {p, v, born, life, r}
var _sparks: Array = []
var _glow: Node2D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # the pause menu has runes too
	_rng.randomize()
	_glow = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = mat
	_glow.draw.connect(_draw_glow)
	add_child(_glow)


func _process(delta: float) -> void:
	var host := get_parent() as Control
	if host == null or not host.is_visible_in_tree():
		_runes.clear()
		_smoke.clear()
		_sparks.clear()
		return
	delta = minf(delta, 0.1)
	_clock += delta
	_next -= delta
	var cap := clampi(int(host.size.x * host.size.y / 120000.0) + 1, 1, 3)
	if _next <= 0.0:
		_next = _rng.randf_range(0.5, 1.6)
		if _runes.size() < cap:
			var r := try_spawn(host)
			if not r.is_empty():
				_runes.append(r)
	_runes = _runes.filter(func(r): return _clock - r.born < r.life + FADE + SCORCH_TAIL)
	for r in _runes:
		var age: float = _clock - r.born
		if age < r.draw_t and _rng.randf() < delta * 14.0:  # sparks fly off the pen head
			_sparks.append({p = _pen(r, age / r.draw_t), v = Vector2(_rng.randf_range(-40, 40), _rng.randf_range(-70, -10)), born = _clock, life = _rng.randf_range(0.4, 0.9)})
		var f: float = (age - r.life) / FADE
		if f > 0.0 and f < 1.0 and _rng.randf() < delta * 10.0:  # smoke rises while it fades
			_smoke.append({p = _pen(r, _rng.randf()), v = Vector2(_rng.randf_range(-6, 6), _rng.randf_range(-30, -14)), born = _clock, life = _rng.randf_range(1.6, 2.8), r = _rng.randf_range(3, 6)})
	for list in [_smoke, _sparks]:
		for q in list:
			q.p += q.v * delta
			if is_same(list, _sparks):
				q.v.y += 120.0 * delta
	_smoke = _smoke.filter(func(q): return _clock - q.born < q.life)
	_sparks = _sparks.filter(func(q): return _clock - q.born < q.life)
	queue_redraw()
	_glow.queue_redraw()


## Picks an empty spot and makes a rune for it ({} when nothing fits). Public so the tests can call it.
func try_spawn(host: Control) -> Dictionary:
	var room := Rect2(Vector2.ZERO, host.size).grow(-EDGE)
	if room.size.x < 40.0 or room.size.y < 40.0:
		return {}
	var blocked := blockers(host)
	for r in _runes:
		blocked.append((r.box as Rect2).grow(14.0))
	for _try in 40:
		var pick := _rng.randf()
		var r: Dictionary
		if pick < 0.3:
			var rad := _rng.randf_range(28.0, 75.0)
			r = {box = Rect2(Vector2.ZERO, Vector2.ONE * rad * 2.34), kind = "seal", size = rad}
		elif pick < 0.7:
			var gh := _rng.randf_range(20.0, 30.0)  # (F1352: the small ones read as a blur)
			var n := _rng.randi_range(3, 6)
			r = {box = Rect2(0, 0, gh * (0.5 + n * W + (n - 1) * 0.32), gh * 1.62), kind = "word", size = gh, n = n}
		else:
			var u := _rng.randf_range(30.0, 40.0)
			r = {box = Rect2(0, 0, u * 1.28, u * 1.34), kind = "bind", size = u}
		var box: Rect2 = r.box
		if box.size.x > room.size.x or box.size.y > room.size.y:
			continue
		box.position = room.position + Vector2(_rng.randf() * (room.size.x - box.size.x), _rng.randf() * (room.size.y - box.size.y))
		box.position = box.position.snapped(Vector2(6, 6))
		if not room.encloses(box) or blocked.any(func(b: Rect2): return b.intersects(box)):
			continue
		return _make(r.kind, box, r.size, int(r.get("n", 0)))
	return {}


## Where things are in the panel (in the panel's own space), each grown by CLEAR. Plain layout boxes and
## spacers don't count, only what draws; a label counts only as wide as its text.
static func blockers(host: Control) -> Array:
	var out: Array = []
	var to_host := host.get_global_transform_with_canvas().affine_inverse()
	var stack: Array = host.get_children()
	while not stack.is_empty():
		var c = stack.pop_back()
		if not (c is Control) or not c.visible:
			continue
		stack.append_array(c.get_children())
		if (c is Container and not c is PanelContainer) or c.get_class() == "Control":
			continue
		var rect := Rect2(Vector2.ZERO, c.size)
		if c is Label and c.text != "":
			var font: Font = c.get_theme_font("font")
			var tw: float = minf(c.size.x, font.get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x + 4.0)
			var off: float = 0.0 if c.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT else (c.size.x - tw) * (0.5 if c.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else 1.0)
			rect = Rect2(off, 0, tw, c.size.y)
		out.append((to_host * c.get_global_transform_with_canvas() * rect).grow(CLEAR))
	return out


func _make(kind: String, box: Rect2, size: float, n: int) -> Dictionary:
	var strokes: Array = []
	var width := 2.2
	match kind:
		"word":
			width = maxf(2.2, 0.1 * size)
			strokes = _word(box.position + Vector2(size * 0.25, 0), size, n)
		"bind":
			width = maxf(2.2, 0.1 * size)
			strokes = _bind(box.position + Vector2(size * 0.33, size * 0.17), size)
		"seal":
			width = maxf(2.0, 0.05 * size)
			strokes = _seal(box.get_center(), size)
	var cum := PackedFloat32Array()
	var total := 0.0
	for s in strokes:
		cum.append(total)
		for i in range(1, s.size()):
			total += s[i - 1].distance_to(s[i])
	var draw_t := minf(3.6 if kind == "seal" else 2.2, 0.8 + total / 480.0)
	return {strokes = strokes, width = width, cum = cum, total = total, born = _clock, draw_t = draw_t,
		life = draw_t + _rng.randf_range(3.0, 5.0), box = box, phase = _rng.randf() * TAU, seal = kind == "seal"}


# --- the letters -------------------------------------------------------------------------------------

## One letter in a 0..W by 0..1 box: a stem with a chisel foot and a wedge head, then 2-4 straight branches,
## sometimes a diamond dot. Made up here, not copied from any real or game alphabet.
static func _glyph(rng: RandomNumberGenerator, dots: bool) -> Array:
	var sx := 0.0 if rng.randf() < 0.6 else W * 0.5
	var ox := W if sx == 0.0 else 0.0  # the far side the branches reach to
	var out: Array = [PackedVector2Array([Vector2(sx - 0.07, 0.1), Vector2(sx, 0), Vector2(sx + 0.07, 0.1)]),
		PackedVector2Array([Vector2(sx, 0), Vector2(sx, 1)]), PackedVector2Array([Vector2(sx - 0.09, 1), Vector2(sx + 0.09, 1)])]
	for _b in rng.randi_range(2, 4):
		var a := rng.randf_range(0.15, 0.7)
		match rng.randi() % 7:
			0: out.append(PackedVector2Array([Vector2(sx, a), Vector2(ox, a + 0.3)]))  # diagonal
			1: out.append(PackedVector2Array([Vector2(sx, a), Vector2(ox, a), Vector2(ox, a + 0.25)]))  # bar + drop
			2: out.append(PackedVector2Array([Vector2(0, a + 0.2), Vector2(W * 0.5, a), Vector2(W, a + 0.2)]))  # pointed roof
			3: out.append(PackedVector2Array([Vector2(ox, a), Vector2(sx, a + 0.15), Vector2(ox, a + 0.3)]))  # chevron
			4:  # connector + diamond
				var e := Vector2(lerpf(sx, ox, 0.65), a)
				out.append(PackedVector2Array([Vector2(sx, a), e]))
				out.append(_diamond(e + Vector2(signf(ox - sx) * 0.09, 0), 0.08))
			5: out.append(PackedVector2Array([Vector2(sx, a), Vector2(sx + signf(ox - sx + 0.01) * 0.18, a - 0.12)]))  # thorn
			6: out.append(PackedVector2Array([Vector2(sx, a), Vector2(sx + signf(ox - sx + 0.01) * 0.2, a + 0.12), Vector2(sx + signf(ox - sx + 0.01) * 0.3, a + 0.1)]))  # kick
	if dots and rng.randf() < 0.4:
		out.append(_diamond(Vector2(ox * 0.7 + sx * 0.3, 0.12), 0.06))
	return out


static func _alphabet(plain: bool) -> Array:
	var list := _plain if plain else _glyphs
	if list.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 9157 if plain else 1207
		for _i in 40:
			list.append(_glyph(rng, not plain))
	return list


static func _diamond(at: Vector2, r: float) -> PackedVector2Array:
	return PackedVector2Array([at + Vector2(0, -r), at + Vector2(r * 0.7, 0), at + Vector2(0, r), at + Vector2(-r * 0.7, 0), at + Vector2(0, -r)])


static func _placed(strokes: Array, xf: Transform2D) -> Array:
	return strokes.map(func(s: PackedVector2Array): return xf * s)


func _word(at: Vector2, gh: float, n: int) -> Array:
	var out: Array = []
	var letters := _alphabet(false)
	var x := 0.0
	for _i in n:
		out.append_array(_placed(letters[_rng.randi() % letters.size()], Transform2D(0, Vector2(gh, gh), 0, at + Vector2(x, 0))))
		x += (W + 0.32) * gh
	var y := at.y + 1.55 * gh - 0.1 * gh
	var x1 := at.x + x - 0.32 * gh
	out.append(PackedVector2Array([Vector2(at.x - 0.1 * gh, y), Vector2(x1 + 0.1 * gh, y)]))
	out.append(_diamond(Vector2(at.x - 0.2 * gh, y), 0.1 * gh))
	out.append(_diamond(Vector2(x1 + 0.2 * gh, y), 0.1 * gh))
	return out


## Two letters bound into one: a plain letter, the last strokes of another mirrored over it, brackets, a diamond on top.
func _bind(at: Vector2, u: float) -> Array:
	var a: Array = _alphabet(true)[_rng.randi() % 40]
	var b: Array = _alphabet(true)[_rng.randi() % 40]
	var raw: Array = a.duplicate()
	for s in b.slice(-3):
		raw.append(Transform2D(0, Vector2(-1, 1), 0, Vector2(W, 0)) * s)
	raw.append(PackedVector2Array([Vector2(-0.12, 0.05), Vector2(-0.24, 0.12), Vector2(-0.24, 0.88), Vector2(-0.12, 0.95)]))
	raw.append(PackedVector2Array([Vector2(W + 0.12, 0.05), Vector2(W + 0.24, 0.12), Vector2(W + 0.24, 0.88), Vector2(W + 0.12, 0.95)]))
	raw.append(_diamond(Vector2(W * 0.5, -0.13), 0.07))
	return _placed(raw, Transform2D(0, Vector2(u, u), 0, at))


## An octagon seal: two rings with notches, letters (or diamonds when small) between them, four spikes, a bind in the middle.
func _seal(c: Vector2, r: float) -> Array:
	var out: Array = []
	for rr in [r, 0.8 * r]:
		var ring := PackedVector2Array()
		for k in 9:
			ring.append(c + Vector2.from_angle(PI / 8 + k * TAU / 8) * rr)
		out.append(ring)
	for k in 8:  # notches on the outer ring's corners
		var d := Vector2.from_angle(PI / 8 + k * TAU / 8)
		out.append(PackedVector2Array([c + d * r * 0.93, c + d * r]))
	for k in 4:  # spikes
		var d := Vector2.from_angle(k * TAU / 4)
		out.append(PackedVector2Array([c + d * r * 1.0 + d.orthogonal() * r * 0.06, c + d * r * 1.13, c + d * r * 1.0 - d.orthogonal() * r * 0.06]))
	if r >= 46.0:
		var gh := 0.12 * r
		var letters := _alphabet(false)
		for k in 12:
			var ang := k * TAU / 12 + PI / 12
			var xf := Transform2D(ang + PI / 2, Vector2(gh, gh), 0, c + Vector2.from_angle(ang) * (0.9 * r)) * Transform2D(0, Vector2(-W * 0.5, -0.5))
			out.append_array(_placed(letters[_rng.randi() % letters.size()], xf))
	else:
		for k in 8:
			out.append(_diamond(c + Vector2.from_angle(k * TAU / 8) * 0.9 * r, 0.05 * r))
	var u := 0.62 * r
	out.append_array(_bind(c - Vector2(W * u * 0.5, u * 0.5), u))
	return out


# --- drawing -----------------------------------------------------------------------------------------

## Where the pen is when `share` (0..1) of the rune has been drawn.
func _pen(r: Dictionary, share: float) -> Vector2:
	var want: float = clampf(share, 0.0, 1.0) * r.total
	for si in r.strokes.size():
		var s: PackedVector2Array = r.strokes[si]
		var at: float = r.cum[si]
		for i in range(1, s.size()):
			var l := s[i - 1].distance_to(s[i])
			if at + l >= want:
				return s[i - 1].lerp(s[i], (want - at) / maxf(l, 0.001))
			at += l
	var last: PackedVector2Array = r.strokes[-1]
	return last[-1]


## Calls fn(a, b, burned_at) for every drawn piece of a rune (pieces cut where the pen has got to).
func _each_drawn(r: Dictionary, fn: Callable) -> void:
	var age: float = _clock - r.born
	var done: float = clampf(age / r.draw_t, 0.0, 1.0) * r.total
	for si in r.strokes.size():
		var s: PackedVector2Array = r.strokes[si]
		var at: float = r.cum[si]
		for i in range(1, s.size()):
			if at >= done:
				return
			var l := s[i - 1].distance_to(s[i])
			var b := s[i] if at + l <= done else s[i - 1].lerp(s[i], (done - at) / maxf(l, 0.001))
			fn.call(s[i - 1], b, r.born + (at / r.total) * r.draw_t)
			at += l


## F1352 (owner, Dec 11: "the runes on the menus are quite blurry"): each stroke drawn so far as one line, with the
## time each of its points burned: drawn whole, the glow no longer piles up into soft blobs where short pieces overlap.
## F1364 (menus cost FPS): worked out once per frame (the scorch and the glow share it), and once a rune is fully
## burned in its lines never change again, so they're kept (it was ~1.6 ms a frame per panel, every frame).
func _drawn_lines(r: Dictionary) -> Array:
	if r.get("lines_full", false) or r.get("lines_at", -1.0) == _clock:
		return r.lines
	r.lines = _work_out_lines(r)
	r.lines_at = _clock
	r.lines_full = _clock - r.born >= r.draw_t
	return r.lines


func _work_out_lines(r: Dictionary) -> Array:
	var st := {out = [], pts = PackedVector2Array(), times = PackedFloat32Array()}  # (a lambda can't reassign locals)
	_each_drawn(r, func(p0: Vector2, p1: Vector2, burned: float):
		var pts: PackedVector2Array = st.pts
		if pts.is_empty() or not pts[pts.size() - 1].is_equal_approx(p0):
			if pts.size() >= 2:
				st.out.append([st.pts, st.times])
			st.pts = PackedVector2Array([p0])
			st.times = PackedFloat32Array([burned])
		var p2: PackedVector2Array = st.pts  # (append to a copy and put it back: packed arrays are values)
		p2.append(p1)
		st.pts = p2
		var t2: PackedFloat32Array = st.times
		t2.append(burned)
		st.times = t2)
	if (st.pts as PackedVector2Array).size() >= 2:
		st.out.append([st.pts, st.times])
	return st.out


func _draw() -> void:  # scorch marks and smoke (normal blend)
	for r in _runes:
		var gone: float = _clock - r.born - r.life - FADE
		var a := 0.6 * (1.0 - clampf(gone / SCORCH_TAIL, 0.0, 1.0))
		var w: float = r.width + 2.0  # (a thin dark rim round the glowing line: a sharp edge, F1352)
		for l: Array in _drawn_lines(r):
			draw_polyline(l[0], Color(0.03, 0.02, 0.015, a), w, true)
	for q in _smoke:
		var t: float = (_clock - q.born) / q.life
		var rad: float = q.r + 16.0 * t
		var a := 0.1 * sin(PI * t)
		draw_circle(q.p, rad, Color(0.45, 0.45, 0.47, a * 0.5))
		draw_circle(q.p, rad * 0.6, Color(0.5, 0.5, 0.52, a))


func _draw_glow() -> void:  # the burning strokes and sparks (added light)
	for r in _runes:
		var age: float = _clock - r.born
		var f: float = clampf((age - r.life) / FADE, 0.0, 1.0)
		var hum := 0.74 + 0.26 * sin(_clock * 1.6 + r.phase)
		var alpha := hum * (1.0 - f)
		if f > 0.0:
			alpha *= 0.8 + 0.2 * sin(_clock * 31.0 + r.phase) + 0.35 * sin(PI * f)  # flicker and a last dying pulse
		if alpha <= 0.01:
			continue
		var w: float = r.width
		for l: Array in _drawn_lines(r):
			var pts: PackedVector2Array = l[0]
			var times: PackedFloat32Array = l[1]
			if _clock - times[times.size() - 1] >= 1.2:  # all cooled to crystal blue: one colour, no per-point lists (F1364)
				_glow.draw_polyline(pts, Color(GLOW, 0.16 * alpha), w + 3.0, true)
				_glow.draw_polyline(pts, Color(GLOW, alpha), w, true)
				_glow.draw_polyline(pts, Color(HOT, 0.35 * alpha), maxf(1.0, w * 0.35), true)
				continue
			var halo := PackedColorArray()
			var core := PackedColorArray()
			var hot := PackedColorArray()
			for burned: float in l[1]:
				var heat := 1.0 - clampf((_clock - burned) / 1.2, 0.0, 1.0)
				var col := GLOW.lerp(EMBER, heat * 2.0) if heat < 0.5 else EMBER.lerp(HOT, heat * 2.0 - 1.0)
				halo.append(Color(col, 0.16 * alpha))
				core.append(Color(col, alpha))
				hot.append(Color(HOT, clampf(heat * 1.6 - 0.4, 0.0, 1.0) * alpha + 0.35 * alpha))  # (a pale-hot centre line: crisp)
			_glow.draw_polyline_colors(pts, halo, w + 3.0, true)  # (one tight glow, not 10 px of haze)
			_glow.draw_polyline_colors(pts, core, w, true)
			_glow.draw_polyline_colors(pts, hot, maxf(1.0, w * 0.35), true)
	for q in _sparks:
		var t: float = (_clock - q.born) / q.life
		_glow.draw_circle(q.p, 1.2 * (1.0 - t) + 0.4, Color(EMBER.lerp(HOT, 1.0 - t), 1.0 - t))
