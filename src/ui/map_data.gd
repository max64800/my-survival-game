class_name MapData
extends RefCounted
## The explored map: one parchment page per "floor" (20 m of height) in each biome, 1 pixel = 1 meter.
## As you walk around, the area around you gets drawn in: open cave = light parchment,
## rock = darker. ▲/▼ marks show where you climbed to another floor.
## shortcut: each player keeps their own map; the doc's "shared co-op map" comes with saving (Step 7).

const FLOOR_HEIGHT := 20.0
const REVEAL_RADIUS := 13
const STEP := 2  ## sample every 2 m (fast enough to run twice a second)

const UNSEEN := Color(0, 0, 0, 0)
const OPEN := Color(0.86, 0.78, 0.6)
const ROCK := Color(0.45, 0.37, 0.28)

var size := int(CaveMaker.HALF_SIZE * 2)  ## the biggest page (each biome's page is its own size: page_size)
var pages := {}  ## biome id -> Array[Image], one per floor
var markers: Array[Dictionary] = []  ## {pos: Vector3, up: bool, floor, biome}
var _last_floor := -1


func _init() -> void:
	for b in CaveMaker.BIOMES:
		var list: Array[Image] = []
		for i in floor_count():
			var img := Image.create(page_size(b.id), page_size(b.id), false, Image.FORMAT_RGBA8)
			img.fill(UNSEEN)
			list.append(img)
		pages[b.id] = list


## The floor pages of the biome at `p` (or of a biome id).
func floors_at(p: Vector3) -> Array[Image]:
	return pages[CaveMaker.biome_at(p)]


static func center_x(biome: String) -> float:
	for b in CaveMaker.BIOMES:
		if b.id == biome:
			return b.cx
	return 0.0


## A biome's page is as wide as the biome (layout 20: zone 1 is 500 m, zone 2 800 m; F972).
static func page_size(biome: String) -> int:
	return int(CaveMaker.half_of(biome) * 2.0)


static func floor_count() -> int:
	return ceili((CaveMaker.Y_MAX - CaveMaker.Y_MIN) / FLOOR_HEIGHT)


static func floor_of(y: float) -> int:
	return clampi(floori((y - CaveMaker.Y_MIN) / FLOOR_HEIGHT), 0, floor_count() - 1)


## Pixel for a world position, on the page of `biome` (default: the biome p is in).
func to_pixel(p: Vector3, biome: String = "") -> Vector2i:
	var b := biome if biome != "" else CaveMaker.biome_at(p)
	var half := CaveMaker.half_of(b)
	return Vector2i(int(p.x - center_x(b) + half), int(p.z + half))


## Draws in the area around `p`. `sdf` is a Callable(Vector3) -> float (negative = rock).
func reveal(p: Vector3, sdf: Callable) -> void:
	var f := floor_of(p.y)
	var biome := CaveMaker.biome_at(p)
	if _last_floor >= 0 and f != _last_floor:
		markers.append({pos = p, up = f > _last_floor, floor = _last_floor, biome = biome})
		markers.append({pos = p, up = f < _last_floor, floor = f, arrived = true, biome = biome})
	_last_floor = f
	var img: Image = pages[biome][f]
	var center := to_pixel(p, biome)
	var size := page_size(biome)
	for dz in range(-REVEAL_RADIUS, REVEAL_RADIUS + 1, STEP):
		for dx in range(-REVEAL_RADIUS, REVEAL_RADIUS + 1, STEP):
			if dx * dx + dz * dz > REVEAL_RADIUS * REVEAL_RADIUS:
				continue
			var px := center + Vector2i(dx, dz)
			if px.x < 0 or px.y < 0 or px.x >= size - STEP or px.y >= size - STEP:
				continue
			# Open if there's air at the dwarf's height (± 2 m) at this spot.
			var w := Vector3(p.x + dx, p.y, p.z + dz)
			var open := false
			for h in [0.5, 2.0, -1.5]:
				if sdf.call(w + Vector3.UP * h) > 0.0:
					open = true
					break
			var col := OPEN if open else ROCK
			for oy in STEP:
				for ox in STEP:
					img.set_pixel(px.x + ox, px.y + oy, col)


## F1170 (owner, Dec 5: "when I start to fly all maps reveal"): while dev-flying (F6) a second set of pages is drawn
## in from the cave plan itself, the whole biome, a few rows per frame (your depth first, the rows near you first).
## Never saved: landing shows your own explored map again.
var full_pages := {}  ## biome id -> Array[Image], like `pages`
var _fill := {}  ## the drawing-in job: {biome, order: Array[[floor, row]], next}


## The pages of `biome` to draw: everything while flying (`full`), else what you explored.
func shown_pages(biome: String, full: bool) -> Array:
	return full_pages[biome] if full and full_pages.has(biome) else pages[biome]


## Is the whole-biome drawing of `biome` finished?
func full_done(biome: String) -> bool:
	return full_pages.has(biome) and _fill.get("biome", "") != biome


## Draws in more of the whole biome around `p` for at most `budget_ms`. `sdf` = the cave plan's (CaveMaker.sdf_at:
## it knows rock that isn't loaded yet). Returns true while there is more to draw.
func fill_full(p: Vector3, sdf: Callable, budget_ms: float) -> bool:
	var biome := CaveMaker.biome_at(p)
	if full_done(biome):
		return false
	if _fill.get("biome", "") != biome:
		_start_fill(p, biome)
	var size := page_size(biome)
	var list: Array = full_pages[biome]
	var end := Time.get_ticks_usec() + int(budget_ms * 1000.0)
	while int(_fill.next) < _fill.order.size():
		var job: Array = _fill.order[_fill.next]
		_fill.next = int(_fill.next) + 1
		var f: int = job[0]
		var py: int = job[1]
		var img: Image = list[f]
		var y0 := CaveMaker.Y_MIN + f * FLOOR_HEIGHT
		for px in range(0, size - STEP, STEP):
			var w := Vector3(px - size * 0.5 + center_x(biome), 0.0, py - size * 0.5)
			var open := false
			for h in [4.0, 10.0, 16.0]:  # (open if there is air somewhere in this 20 m slice)
				w.y = y0 + h
				if sdf.call(w) > 0.0:
					open = true
					break
			img.fill_rect(Rect2i(px, py, STEP, STEP), OPEN if open else ROCK)
		if Time.get_ticks_usec() > end:
			return true
	_fill = {}
	return false


func _start_fill(p: Vector3, biome: String) -> void:
	var size := page_size(biome)
	var list: Array[Image] = []
	for i in floor_count():
		var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
		img.fill(UNSEEN)
		list.append(img)
	full_pages[biome] = list
	var here := floor_of(p.y)
	var row := clampi(to_pixel(p, biome).y / STEP * STEP, 0, size - STEP)
	var order := []
	for f in [here] + range(floor_count()).filter(func(x): return x != here):
		for k in range(0, size, STEP):  # (rows nearest you first: here, one above, one below, two above...)
			for r in ([row + k, row - k] if k > 0 else [row]):
				if r >= 0 and r < size - STEP:
					order.append([f, r])
	_fill = {biome = biome, order = order, next = 0}


## For saving: each floor page as a PNG, plus the ▲/▼ marks.
## Mossy pages stay under "pages" (saves from before the Jungle still load).
func to_data() -> Dictionary:
	var out := {markers = markers.duplicate(true), last = _last_floor}
	for b in pages:
		var list := []
		for img in pages[b]:
			list.append(img.save_png_to_buffer())
		out["pages" if b == "mossy" else "pages_" + b] = list
	return out


func load_data(d: Dictionary) -> void:
	for b in pages:
		var saved: Array = d.get("pages" if b == "mossy" else "pages_" + b, [])
		var list: Array[Image] = pages[b]
		for i in mini(saved.size(), list.size()):
			var img := Image.new()
			if img.load_png_from_buffer(saved[i]) == OK and img.get_size() == list[i].get_size():
				img.convert(Image.FORMAT_RGBA8)
				list[i] = img
	markers.assign(d.get("markers", []))
	_last_floor = d.get("last", -1)


func seen_fraction(f: int, biome: String = "mossy") -> float:
	var n := 0
	var img: Image = pages[biome][f]
	var size := page_size(biome)
	for y in range(0, size, 4):
		for x in range(0, size, 4):
			if img.get_pixel(x, y).a > 0.0:
				n += 1
	return n / float((size / 4) * (size / 4))
