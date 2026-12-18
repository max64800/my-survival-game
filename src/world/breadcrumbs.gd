class_name Breadcrumbs
extends Node3D
## Breadcrumbs along the old path (F752, owner Nov 30: "mix, about every 40 m, along the whole old path"). About every
## 30 seconds of walking something small glows beside the path, so you always know you're still on the old road:
##   - mostly a dwarf rune carved into the cave wall beside the path, its grooves glowing faintly warm;
##   - now and then (every fourth one, or where no wall is close) a little amber crystal cluster on the floor beside
##     the path, set in a carved rune ring so it reads as "put there by dwarves" (not mined: the pickaxe leaves it).
## The runes are drawn in code (decals on the rock, no model); the crystals are the cave crystal model, tinted.
## Wayposts at the forks still say which way to go; the Fire Bowl beacons still mark the places.
##
## Co-op: the spots come from the cave plan (same world number = same breadcrumbs on every computer, no dice).

const CRYSTAL_MODEL := "res://assets/models/cave/crystal.glb"
const APART := 34.0  ## two breadcrumbs at least this far apart (straight line): about 40 m of winding path
const NEAR_BEACON := 16.0  ## none this close to a Fire Bowl (its fire already lights the way there)
const NEAR_POST := 6.0  ## nor this close to a waypost
const TRY_EVERY := 3  ## path spots tried (they're about 1.5 m apart)
const WAIT_FOR_WALL := 3  ## path spots tried further on for a wall (about 13 m) before a crystal goes there instead
const WALL_REACH := 6.5  ## a rune's wall at most this far from the path's middle (flat), so you see it from the path
const WALL_MIN := 1.4  ## and at least this far (not the path's own edge)
const RUNE_Y := 1.5  ## a rune's middle this high over the path
const RUNE_SIZE := 0.75  ## a rune's width and height (m)
const CRYSTAL_SIDE := [1.9, 2.5, 1.6]  ## a crystal's distance from the path's middle (m), tried in this order
const CRYSTAL_R := 0.45  ## a crystal cluster's half width (and nothing grows this close)
const COLOR := Color(1.0, 0.74, 0.4)  ## warm pale gold: softer than a ruin beacon's amber fire
const SEE_LIGHT := 45.0  ## a breadcrumb's little light fades out beyond this (m)

var crumbs: Array[Dictionary] = []  ## {id, kind ("rune"/"crystal"), pos, normal (out of the wall / up), glyph}
static var _tex := {}


## Where the breadcrumbs go. Layout 20 worlds only. Called by the Cave Maker after the beacons and wayposts, so it
## keeps clear of them.
static func plan(maker: CaveMaker) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if maker.made_layout < 20 or maker.trail.is_empty():
		return out
	var beacons: Array[Vector3] = []
	for s in maker.landmarks:
		beacons.append(s.pos)
	var posts: Array[Vector3] = []
	for s in maker.signposts:
		posts.append(s.pos)
	var waited := 0
	for i in range(0, maker.trail.size(), TRY_EVERY):
		var t: Vector3 = maker.trail[i]
		if _near(t, out.map(func(c: Dictionary) -> Vector3: return c.pos), APART) \
				or _near(t, beacons, NEAR_BEACON) or _near(t, posts, NEAR_POST):
			continue
		var along: Vector3 = maker.trail_along[i] if i < maker.trail_along.size() else Vector3.FORWARD
		along.y = 0.0
		if along.length() < 0.01:
			along = Vector3.FORWARD
		var side := Vector3(-along.z, 0.0, along.x).normalized()
		var crystal_first := out.size() % 4 == 3  # (the mix: every fourth one a crystal, and where no wall is close)
		var c := {}
		if crystal_first:
			c = _crystal_spot(maker, t, side)
		if c.is_empty():
			c = _rune_spot(maker, t, side)
		if c.is_empty() and not crystal_first and waited < WAIT_FOR_WALL:
			waited += 1  # (no wall here: walk on a little and look again before settling for a crystal)
			continue
		if c.is_empty():
			c = _crystal_spot(maker, t, side)
		if c.is_empty():
			continue
		waited = 0
		c.id = out.size()
		c.glyph = (i * 7 + out.size()) % GLYPHS.size()
		c.path = t
		if _near(c.pos, beacons, NEAR_BEACON - 2.0) or _near(c.pos, posts, NEAR_POST - 1.0) 				or _near(c.pos, out.map(func(o: Dictionary) -> Vector3: return o.pos), APART):
			continue
		out.append(c)
	_aim(maker, out)
	return out


const AIM_WALK := 6.0  ## an arrow aims at the path this far on (m, along the path) toward its place

## F987 (owner, Nov 30: "arrow rune pointing the way, dim once found"): for each breadcrumb, every place it can reach
## along the old path, nearest first, and which way to walk for it: c.ways = [[metres, beacon id, flat dir], ...].
## One walk out from each beacon over the path's web (the same web the wayposts use) gives its distance to every
## path spot; an arrow then follows the falling distance a few metres on, so it points along the path, not through rock.
static func _aim(maker: CaveMaker, crumbs: Array[Dictionary]) -> void:
	for c in crumbs:
		c.ways = []
	if crumbs.is_empty() or maker.trail_roads.is_empty() or maker.landmarks.is_empty():
		return
	var web := Signposts.road_web(maker.trail_roads, func(a: Vector3, b: Vector3) -> bool: return maker.sdf_at((a + b) * 0.5) > 0.3)
	var pts: PackedVector3Array = web.pts
	var adj: Array = web.adj
	var at := PackedInt32Array()  # each breadcrumb's spot on the web
	for c in crumbs:
		at.append(Signposts._nearest(pts, c.path))
	for s in maker.landmarks:
		var dist := _walk_all(pts, adj, Signposts._nearest(pts, s.pos))
		for k in crumbs.size():
			var a := at[k]
			if a < 0 or dist[a] == INF:
				continue
			var cur := a  # (downhill toward the place, AIM_WALK metres)
			var walked := 0.0
			while walked < AIM_WALK:
				var nxt := cur
				for v: int in adj[cur]:
					if dist[v] < dist[nxt]:
						nxt = v
				if nxt == cur:
					break
				walked += pts[cur].distance_to(pts[nxt])
				cur = nxt
			var d := pts[cur] - pts[a]
			d.y = 0.0
			if d.length() < 0.5:
				continue  # (the place is right here: nothing to point at)
			(crumbs[k].ways as Array).append([dist[a], int(s.id), d.normalized()])
	for c in crumbs:
		(c.ways as Array).sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])


## How far along the path from spot a to every spot (INF = not joined).
static func _walk_all(pts: PackedVector3Array, adj: Array, a: int) -> PackedFloat64Array:
	var dist := PackedFloat64Array()
	dist.resize(pts.size())
	dist.fill(INF)
	if a < 0:
		return dist
	dist[a] = 0.0
	var heap: Array = [[0.0, a]]
	while not heap.is_empty():
		var top: Array = OldTrail._pop(heap)
		var u: int = top[1]
		if float(top[0]) > dist[u]:
			continue
		for v: int in adj[u]:
			var w := dist[u] + pts[u].distance_to(pts[v])
			if w < dist[v]:
				dist[v] = w
				OldTrail._push(heap, [w, v])
	return dist


## Which way breadcrumb c points now, and whether it glows bright: toward the nearest place not found yet (bright),
## or, once every place it reaches is found, toward the nearest one (dim). {dir (Vector3.ZERO = no way), bright}
static func aim_of(c: Dictionary, found: Callable) -> Dictionary:
	var ways: Array = c.get("ways", [])
	for w: Array in ways:
		if not found.call(int(w[1])):
			return {dir = w[2], bright = true, id = int(w[1])}
	if ways.is_empty():
		return {dir = Vector3.ZERO, bright = true, id = -1}
	return {dir = ways[0][2], bright = false, id = int(ways[0][1])}


static func _near(p: Vector3, list: Array, r: float) -> bool:
	for q: Vector3 in list:
		if q.distance_to(p) < r:
			return true
	return false


## A wall beside path spot t that faces the path, flat enough to carve a rune on, not part of anything built.
static func _rune_spot(maker: CaveMaker, t: Vector3, side: Vector3) -> Dictionary:
	for y: float in [RUNE_Y, RUNE_Y - 0.4, RUNE_Y + 0.4]:
		var r := _rune_at(maker, t, side, t + Vector3.UP * y)
		if not r.is_empty():
			return r
	return {}


static func _rune_at(maker: CaveMaker, t: Vector3, side: Vector3, from: Vector3) -> Dictionary:
	if maker.sdf_at(from) <= 0.3:
		return {}
	for s: float in [1.0, -1.0]:
		var dir := side * s
		var hit := GlowPlacer._march(maker, from, dir, WALL_REACH)
		if hit == Vector3.INF:
			continue
		var flat := Vector2(hit.x - t.x, hit.z - t.z).length()
		if flat < WALL_MIN:
			continue
		var n := GlowPlacer.normal_at(maker, hit)
		if absf(n.y) > 0.5 or n.dot(-dir) < 0.35:
			continue  # (an overhang, a floor bump, or a wall seen side-on)
		n.y = 0.0
		n = n.normalized()
		if _wall_ok(maker, hit, n):
			return {kind = "rune", pos = hit, normal = n}
	return {}


## Solid rock right behind the rune and open air in front of it, all across its face (a real wall, not a corner).
static func _wall_ok(maker: CaveMaker, w: Vector3, n: Vector3) -> bool:
	var tan := Vector3.UP.cross(n).normalized()
	var h := RUNE_SIZE * 0.5
	if maker.sdf_at(w + n * 0.3) <= 0.05 or maker.sdf_at(w - n * 0.3) > 0.0:
		return false
	var off := 0  # (the chunky rock may step back at one edge: the decal still reaches it)
	for o: Vector3 in [tan * h, -tan * h, Vector3.UP * h, Vector3.DOWN * h]:
		if maker.sdf_at(w + o + n * 0.3) <= 0.05 or maker.sdf_at(w + o - n * 0.4) > 0.0:
			off += 1
	if off > 1:
		return false
	if maker.is_reserved(w, 1.0) or maker.in_dungeon_stone(w) or maker.in_dungeon_stone(w - n * 0.3) or maker.in_dungeon_stone(w + n * 0.3):
		return false
	if maker.in_mineshaft(w, 1.0) or maker._in_column(w, 0.6):
		return false
	return true


## Level floor beside path spot t with room for a little crystal cluster, off the path, nothing built there.
static func _crystal_spot(maker: CaveMaker, t: Vector3, side: Vector3) -> Dictionary:
	for off: float in CRYSTAL_SIDE:
		for s: float in [1.0, -1.0]:
			var q := t + side * off * s
			if maker.sdf_at(Vector3(q.x, t.y + 1.0, q.z)) <= 0.3:
				continue
			var fl := OldTrail._floor(maker, Vector3(q.x, t.y + 1.2, q.z))
			if absf(fl.y - t.y) > 0.6:
				continue
			var level := true
			for d: Vector3 in [Vector3(CRYSTAL_R, 0, 0), Vector3(-CRYSTAL_R, 0, 0), Vector3(0, 0, CRYSTAL_R), Vector3(0, 0, -CRYSTAL_R)]:
				level = level and absf(OldTrail._floor(maker, fl + d + Vector3.UP * 0.8).y - fl.y) < 0.3
			if not level or maker.sdf_at(fl - Vector3.UP * 0.5) > 0.0 or maker.sdf_at(fl + Vector3.UP * 1.2) <= 0.3:
				continue
			if maker.on_trail(fl, CRYSTAL_R) or maker.is_reserved(fl, CRYSTAL_R + 0.3) or maker.in_dungeon_stone(fl):
				continue
			if maker.in_mineshaft(fl, CRYSTAL_R + 0.4) or maker._in_column(fl, CRYSTAL_R + 0.2):
				continue
			return {kind = "crystal", pos = fl, normal = Vector3.UP}
	return {}


# ---------------------------------------------------------------- in the world (every computer)

static var instance: Breadcrumbs
var _parts: Array = []  ## per breadcrumb: {holder (the rune's frame), glow (Decal), light (OmniLight3D)}
const DIM_GLOW := 0.3  ## a breadcrumb whose places are all found glows this much as bright (F987)


func _init() -> void:
	instance = self


func _exit_tree() -> void:
	if instance == self:
		instance = null


## F987: point every arrow on toward the nearest place not found yet; dim the ones with nothing new down their way.
## Called by Landmarks.set_found (on every computer, from the group's found places).
func refresh() -> void:
	var lm := Landmarks.instance
	var found := func(id: int) -> bool: return lm != null and lm.is_found(id)
	for k in mini(crumbs.size(), _parts.size()):
		var c := crumbs[k]
		var p: Dictionary = _parts[k]
		var aim := aim_of(c, found)
		var n: Vector3 = c.normal if c.kind == "rune" else Vector3.UP
		(p.holder as Node3D).basis = _frame(n, aim.dir)
		var f := 1.0 if aim.bright else DIM_GLOW
		(p.glow as Decal).emission_energy = 1.6 * f
		(p.glow as Decal).modulate = COLOR if aim.bright else COLOR.darkened(0.35)
		(p.light as OmniLight3D).light_energy = float(p.energy) * f


## A rune's frame on a surface facing n: its arrow (the picture's +x) along `point` where it can, its -Y into the rock.
static func _frame(n: Vector3, point: Vector3) -> Basis:
	var x := point - n * point.dot(n)
	if x.length() < 0.2:  # (the way runs straight into the wall: point along it, the side nearer the way)
		x = (Vector3.FORWARD if absf(n.y) > 0.9 else Vector3.UP).cross(n)
		if x.dot(point) < 0.0:
			x = -x
	x = x.normalized()
	var z := x.cross(n).normalized()
	return Basis(x, n, z)


func build(maker: CaveMaker) -> void:
	crumbs = maker.breadcrumbs
	_parts.clear()
	if crumbs.is_empty():
		return
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	body.add_to_group(RuinKit.GROUP)  # (the pickaxe doesn't dig the crystals)
	add_child(body)
	var crystal: PackedScene = load(CRYSTAL_MODEL) if ResourceLoader.exists(CRYSTAL_MODEL) else null
	for c in crumbs:
		var at: Vector3 = c.pos
		var n: Vector3 = c.normal
		if c.kind == "rune":
			var p := _rune(at, n, int(c.glyph), RUNE_SIZE)
			p.light = _light(at + n * 0.45, 3.2, 0.55)
			p.energy = 0.55
			_parts.append(p)
		else:
			var p := _rune(at, Vector3.UP, RING, RING_SIZE)  # (the carved ring the crystals stand in, its arrow cut beside it)
			if crystal:
				_crystals(crystal, at, int(c.id))
			p.light = _light(at + Vector3.UP * 0.6, 3.8, 0.7)
			p.energy = 0.7
			_parts.append(p)
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = CRYSTAL_R * 0.7
			cyl.height = 0.6
			cs.shape = cyl
			cs.position = at + Vector3.UP * 0.3
			cs.set_meta("surface", "stone")
			body.add_child(cs)
	print("BREADCRUMBS: %d (%d runes)" % [crumbs.size(), crumbs.filter(func(c: Dictionary) -> bool: return c.kind == "rune").size()])


## A carved rune: a dark groove, and inside it a thinner line that glows.
func _rune(at: Vector3, n: Vector3, glyph: int, size: float) -> Dictionary:
	var holder := Node3D.new()
	holder.transform = Transform3D(_frame(n, Vector3.ZERO), at)  # (a decal shines along its own -Y: into the rock)
	add_child(holder)
	var out := {holder = holder}
	for groove in [true, false]:
		var d := Decal.new()
		d.texture_albedo = _glyph_tex(glyph, groove)
		if groove:
			d.modulate = Color(0.12, 0.09, 0.07, 0.85)
			d.albedo_mix = 1.0
		else:
			d.texture_emission = d.texture_albedo
			d.emission_energy = 1.6
			d.modulate = COLOR
			d.albedo_mix = 0.9
		d.size = Vector3(size, 0.5, size)
		d.upper_fade = 0.3
		d.lower_fade = 0.3
		d.cull_mask = 0xFFFFF & ~DwarfModel.VISUAL_LAYER  # (on the rock only: not on a dwarf walking past)
		d.distance_fade_enabled = true
		d.distance_fade_begin = SEE_LIGHT
		d.distance_fade_length = 10.0
		holder.add_child(d)
		if not groove:
			out.glow = d
	return out


## Three crystals leaning out of one spot (all touching at the foot), tinted warm gold.
func _crystals(scene: PackedScene, at: Vector3, id: int) -> void:
	var holder := Node3D.new()
	holder.position = at
	holder.rotation.y = float(id) * 2.39996
	add_child(holder)
	var parts := [[0.55, Vector3(0, 0, 0)], [0.38, Vector3(0.45, 0, 0.1)], [0.3, Vector3(-0.35, 0, 0.5)]]
	for k in parts.size():
		var m := scene.instantiate() as Node3D
		preload("res://src/art/hand_wear.gd").dress(m)
		var s: float = parts[k][0]
		var lean: Vector3 = parts[k][1]
		m.scale = Vector3.ONE * s
		m.rotation = Vector3(lean.x, float(k) * 2.1, lean.z)
		m.position = Vector3(lean.z, -0.04, -lean.x) * 0.25  # (the foot sunk a little into the floor)
		holder.add_child(m)
		for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(i) as StandardMaterial3D
				if mat and mat.resource_name.begins_with("glow_"):
					mi.set_surface_override_material(i, _glow_mat(mat))


static var _mats := {}
static func _glow_mat(m: StandardMaterial3D) -> StandardMaterial3D:
	if not _mats.has(m):
		var t := m.duplicate() as StandardMaterial3D
		t.albedo_color = Color.from_hsv(COLOR.h, minf(1.0, COLOR.s * 1.5), 0.7)
		t.emission_enabled = true
		t.emission = Color.from_hsv(COLOR.h, minf(1.0, COLOR.s * 1.3), 1.0)
		t.emission_texture = m.albedo_texture
		t.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		t.emission_energy_multiplier = 0.55  # (brighter = a white blob)
		_mats[m] = t
	return _mats[m]


func _light(at: Vector3, r: float, energy: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	GraphicsSettings.cheap_light(l, SEE_LIGHT)
	l.light_color = COLOR
	l.omni_range = r
	l.light_energy = energy
	l.position = at
	add_child(l)
	return l


# ---------------------------------------------------------------- the rune pictures (made once, in code)

## Our own dwarf arrow runes: straight cuts, like they were chiselled (lines in a 0..1 square). Every one points to
## the picture's +x (F987: the frame turns it along the path toward the next place not found yet).
const GLYPHS := [
	[[0.1, 0.5, 0.88, 0.5], [0.88, 0.5, 0.62, 0.24], [0.88, 0.5, 0.62, 0.76]],  # a stave with an arrowhead
	[[0.15, 0.15, 0.5, 0.5], [0.5, 0.5, 0.15, 0.85], [0.5, 0.15, 0.85, 0.5], [0.85, 0.5, 0.5, 0.85]],  # two chevrons
	[[0.12, 0.5, 0.88, 0.5], [0.88, 0.5, 0.64, 0.26], [0.88, 0.5, 0.64, 0.74], [0.12, 0.3, 0.28, 0.5], [0.12, 0.7, 0.28, 0.5]],  # a fletched arrow
	[[0.2, 0.18, 0.2, 0.82], [0.42, 0.18, 0.84, 0.5], [0.84, 0.5, 0.42, 0.82]],  # a stave and a chevron
	[[0.1, 0.5, 0.6, 0.5], [0.6, 0.2, 0.9, 0.5], [0.9, 0.5, 0.6, 0.8], [0.6, 0.2, 0.6, 0.8], [0.3, 0.32, 0.3, 0.68]],  # a cut arrowhead on a ticked stave
]
const RING := -1  ## the ring the crystals stand in
const RING_SIZE := 1.6  ## its decal's width (m): the ring itself ~1 m across, the arrowhead just outside it
const TEX := 128


static func _glyph_tex(glyph: int, groove: bool) -> Texture2D:
	var key := "%d%s" % [glyph, groove]
	if _tex.has(key):
		return _tex[key]
	var img := Image.create(TEX, TEX, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0) if groove else Color(0, 0, 0, 0))
	var lines: Array = []
	if glyph == RING:
		for k in 12:  # a ring of short cuts, four little marks round it, and an arrowhead cut on its +x side (F987)
			var a0 := TAU * k / 12.0
			var a1 := TAU * (k + 0.6) / 12.0
			lines.append([0.5 + cos(a0) * 0.29, 0.5 + sin(a0) * 0.29, 0.5 + cos(a1) * 0.29, 0.5 + sin(a1) * 0.29])
		for k in 4:
			var a := TAU * (k + 0.5) / 4.0
			lines.append([0.5 + cos(a) * 0.33, 0.5 + sin(a) * 0.33, 0.5 + cos(a) * 0.39, 0.5 + sin(a) * 0.39])
		lines.append_array([[0.82, 0.36, 0.95, 0.5], [0.95, 0.5, 0.82, 0.64], [0.84, 0.5, 0.9, 0.5]])
	else:
		lines = GLYPHS[glyph]
	var r := 6.0 if groove else 2.6
	for l: Array in lines:
		var a := Vector2(l[0], l[1]) * TEX
		var b := Vector2(l[2], l[3]) * TEX
		var steps := maxi(1, int(a.distance_to(b) / 2.0))
		for s in steps + 1:
			var p := a.lerp(b, float(s) / steps)
			for y in range(int(p.y - r - 1), int(p.y + r + 2)):
				for x in range(int(p.x - r - 1), int(p.x + r + 2)):
					if x < 0 or y < 0 or x >= TEX or y >= TEX:
						continue
					var f := clampf(r + 0.5 - Vector2(x, y).distance_to(p), 0.0, 1.0)
					if f > img.get_pixel(x, y).a:
						var v := 1.0 if groove else f  # (the glow picture is black outside its lines: a decal's glow ignores see-through)
						img.set_pixel(x, y, Color(v, v, v, f))
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_tex[key] = t
	return t
