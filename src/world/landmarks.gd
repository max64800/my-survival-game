class_name Landmarks
extends Node3D
## Landmark beacons (F970 part 1, owner, Nov 29): an old dwarf Fire Bowl stands beside the old path where it reaches
## each place (every ruin, dungeon door, rune shrine and the Great Hall), burning in that kind of place's own colour.
## Its light washes the cave walls, so you see the glow from down a tunnel before you see the place. Real light only:
## never through rock. Once anyone in the group has been near it, it burns small and calm (bright = still to find).
##
## Co-op: the spots come from the cave plan (same world number = same spots on every computer, no dice). The host
## notices who walks up to one (GameAuthority._check_landmarks), adds its id to world_state.found and sends it to
## everyone (_ev_state -> set_found). Saved with the world.

const MODEL := "res://assets/models/build/beacon_bowl__cut_stone.glb"
## The colour of each kind of place (owner, Nov 29: one colour per kind).
const COLORS := {
	"ruin": Color(1.0, 0.62, 0.22),        # warm amber
	"dungeon": Color(1.0, 0.2, 0.12),      # deep red
	"shrine": Color(0.3, 0.6, 1.0),        # blue
	"great_hall": Color(1.0, 0.84, 0.35),  # gold
}
const POI_KINDS := ["shrine", "great_hall"]
const WALL_OUT := 0.9  ## a shrine's own fire (no bowl): this far out from its wall
const BOWL_R := 1.0  ## the Fire Bowl's half width (m) and a little
const SIDE := [2.4, 3.2, 1.8]  ## how far beside the path's middle the bowl may stand (m), tried in this order
const LOOK := 14.0  ## path spots up to this far (flat) from a place's edge are tried
const FOUND_REACH := 9.0  ## walk this close (flat) to a beacon and the place counts as found
const BRIGHT := {range = 20.0, energy = 3.2, fire = 1.5}
const DIM := {range = 8.0, energy = 1.1, fire = 0.6}
const MINE_FIRE := {range = 11.0, energy = 1.6, fire = 1.0, color = Color(1.0, 0.55, 0.2)}  ## by the mineshafts (F992)
const MINE_FIRES := 28  ## at most this many Fire Bowls by mineshafts (one end of a mineshaft each)
const SEE_LIGHT := 110.0  ## the light fades out beyond this (m): a beacon is seen from far off

static var instance: Landmarks
signal discovered(ids: Array[int])  ## places someone in the group just found (not the ones a loaded save had)
var _loaded := false

var spots: Array[Dictionary] = []  ## {id, kind, pos (floor under the bowl), place (the place's middle)}
var _found := {}
var _lights: Array[OmniLight3D] = []
var _fires: Array[Node3D] = []


func _init() -> void:
	instance = self


func _exit_tree() -> void:
	if instance == self:
		instance = null


## Where the beacons stand. Layout 20 worlds only (older worlds keep their look). Called by the Cave Maker right
## after the old path is planned, so it can keep the ground clear (CaveMaker.reserve: nothing grows on a beacon).
static func plan(maker: CaveMaker) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if maker.made_layout < 20 or maker.trail.is_empty():
		return out
	var places: Array = []  # [kind, middle, how wide it is]
	var doors: Array[Vector3] = []
	for di in maker.dungeons.size():
		var d: Dictionary = maker.dungeons[di]
		var map: Dictionary = d.map
		var door := DungeonMap.to_world(d, Vector3(map.mouth.x, 0.0, map.mouth.y + float(d.entry_out) + 1.0))
		doors.append(door)
		places.append(["dungeon", door, 4.5, Vector3.UP, di])
	for z: Dictionary in maker.reserved:
		var c: Vector3 = z.pos
		var is_door := false
		for door in doors:
			is_door = is_door or door.distance_to(c) < 0.5
		if is_door or Vector2(c.x - maker.spawn_point.x, c.z - maker.spawn_point.z).length() < 30.0:
			continue  # (a dungeon door, or something built in the cave you wake up in)
		places.append(["ruin", c, float(z.r)])
	for p: Dictionary in maker.pois:
		if not POI_KINDS.has(p.type):
			continue
		var room: int = int(p.get("room", -1))
		if room >= 0 and room < maker.rooms.size() and maker.rooms[room].get("sealed", false):
			continue
		places.append([String(p.type), p.pos, 3.0, p.get("normal", Vector3.UP)])
	var missed_halls: Array[Vector3] = []
	for pl: Array in places:
		var at := _spot(maker, pl[1], float(pl[2]), out)
		if maker.made_layout >= 21 and pl[0] == "ruin":
			at = _edge_spot(maker, pl[1], float(pl[2]), out)
		elif pl[0] == "dungeon" and at != Vector3.INF:
			# F1138 (owner, Dec 4: the lamp stood far from the dungeon): right beside its door instead. (Only where it
			# had a spot before, so the beacons' numbers in older saves stay the same.)
			var by_door := _door_spot(maker, maker.dungeons[int(pl[4])], out)
			if by_door != Vector3.INF:
				at = by_door
		if at != Vector3.INF:
			out.append({id = out.size(), kind = pl[0], pos = at, place = pl[1], name = place_name(maker, pl[0], pl[1])})
			if pl.size() > 4:
				out[-1].dungeon = int(pl[4])  # (F1116: stepping inside this dungeon finds it too)
		elif pl[0] == "shrine":
			# (most shrines are in narrow tunnels with no room for a bowl beside the path: the blue fire burns in the
			# shrine's own wall nook instead)
			var n: Vector3 = pl[3]
			n = Vector3(n.x, 0.0, n.z).normalized() if Vector2(n.x, n.z).length() > 0.2 else Vector3.ZERO
			out.append({id = out.size(), kind = pl[0], pos = (pl[1] as Vector3) + n * WALL_OUT, place = pl[1], wall = true, name = place_name(maker, pl[0], pl[1])})
		elif pl[0] == "great_hall" and maker.made_layout >= CaveMaker.WALKABLE_LEDGES:
			missed_halls.append(pl[1])
	# Add a fallback after the regular beacons so saved IDs stay stable.
	for hall in missed_halls:
		for i in 16:
			var offset := Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0)) * 6.0
			var floor := _floor_at(maker, hall + offset, hall.y)
			if absf(floor.y - hall.y) <= 1.8 and _fits(maker, floor, floor.y, out):
				out.append({id = out.size(), kind = "great_hall", pos = floor, place = hall, name = place_name(maker, "great_hall", hall)})
				break
	return out


## The ruins' names, by where the Cave Maker put each one (F970 part 3: the compass shows it once found).
const RUIN_NAMES := {
	"outpost_spot": "Fallen Outpost", "brewhall_spot": "Brick Brewhall", "spire_spot": "Lantern Spire",
	"manor_spot": "Hearth Manor", "prow_hall_spot": "Stone Hall", "twin_gate_spot": "Twin Gate",
	"smeltery_spot": "Smeltery Forge", "brickcrown_spot": "Crown Keep", "minehead_spot": "West Mine",
	"cliff_galleries_spot": "Cliff Galleries", "pillar_spiral_spot": "Pillar Spiral",
}


## What a place is called: a dungeon's own name, the ruin built there, "Rune Shrine", "The Great Hall".
static func place_name(maker: CaveMaker, kind: String, c: Vector3) -> String:
	match kind:
		"dungeon":
			for d: Dictionary in maker.dungeons:
				var map: Dictionary = d.map
				var door := DungeonMap.to_world(d, Vector3(map.mouth.x, 0.0, map.mouth.y + float(d.entry_out) + 1.0))
				if door.distance_to(c) < 1.0:
					return String(map.get("name", "Old Dungeon"))
			return "Old Dungeon"
		"shrine":
			return "Rune Shrine"
		"great_hall":
			return "Great Hall"
	var best := "Old Tower"  # (the tower has no spot of its own on the Cave Maker)
	var bd := 30.0
	for v: String in RUIN_NAMES:
		var sp: Dictionary = maker.get(v)
		if sp.is_empty() or not sp.has("pos"):
			continue
		var p: Vector3 = sp.pos
		var d := Vector2(p.x - c.x, p.z - c.z).length()
		if d < bd:
			bd = d
			best = RUIN_NAMES[v]
	return best


## A floor spot beside the old path where it comes up to a place (middle c, about r wide), or INF.
static func _spot(maker: CaveMaker, c: Vector3, r: float, taken: Array[Dictionary]) -> Vector3:
	var near: Array = []  # [how good, path spot index]: the nearest path spots first
	for i in maker.trail.size():
		var t: Vector3 = maker.trail[i]
		var flat := Vector2(t.x - c.x, t.z - c.z).length()
		if flat < r + LOOK and absf(t.y - c.y) < 30.0:
			near.append([flat + absf(t.y - c.y) * 0.5, i])
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for k in mini(near.size(), 40):
		var i: int = near[k][1]
		var t: Vector3 = maker.trail[i]
		var a: Vector3 = maker.trail_along[i] if i < maker.trail_along.size() else Vector3.FORWARD
		var side := Vector3(-a.z, 0.0, a.x).normalized()
		for off: float in SIDE:
			for s: float in [1.0, -1.0]:
				var q := t + side * off * s
				if _fits(maker, q, t.y, taken):
					return _floor_at(maker, q, t.y)
	return Vector3.INF


## Layout 21 (owner, Dec 1, F992: "near the ruins, but not in the middle of the room"): a ruin's beacon stands
## beside the path where it comes up to the ruin's edge, on the side nearer the cave wall. Or INF.
static func _edge_spot(maker: CaveMaker, c: Vector3, r: float, taken: Array[Dictionary]) -> Vector3:
	var near: Array = []
	for i in maker.trail.size():
		var t: Vector3 = maker.trail[i]
		var flat := Vector2(t.x - c.x, t.z - c.z).length()
		if flat > r - 3.0 and flat < r + LOOK and absf(t.y - c.y) < 30.0:
			near.append([absf(flat - (r + 1.0)) + absf(t.y - c.y) * 0.5, i])
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var best := Vector3.INF
	var best_score := INF
	for k in mini(near.size(), 40):
		var i: int = near[k][1]
		var t: Vector3 = maker.trail[i]
		var a: Vector3 = maker.trail_along[i] if i < maker.trail_along.size() else Vector3.FORWARD
		var side := Vector3(-a.z, 0.0, a.x).normalized()
		for off: float in SIDE:
			for s: float in [1.0, -1.0]:
				var q := t + side * off * s
				if not _fits(maker, q, t.y, taken):
					continue
				var fl := _floor_at(maker, q, t.y)
				var score: float = float(near[k][0]) + wall_dist(maker, fl) * 1.5
				if score < best_score:
					best_score = score
					best = fl
	return best


## F1138: a floor spot just outside a dungeon's door, a little to one side (never in the way in), or INF.
static func _door_spot(maker: CaveMaker, d: Dictionary, taken: Array[Dictionary]) -> Vector3:
	var map: Dictionary = d.map
	var eo := float(d.entry_out)
	var door := DungeonMap.to_world(d, Vector3(map.mouth.x, 0.0, map.mouth.y + eo + 1.0))
	var out := DungeonMap.to_world(d, Vector3(map.mouth.x, 0.0, map.mouth.y + eo + 2.0)) - door
	out = Vector3(out.x, 0.0, out.z).normalized()
	var side := Vector3(-out.z, 0.0, out.x)
	var tries: Array[Vector3] = []  # (nearest to the door first, up to about 8 m out)
	for fwd: float in [0.5, 1.5, 2.5, 3.5, 4.5, 5.5]:
		for off: float in [2.6, 3.2, 3.8, 4.6, 5.4]:
			for s: float in [1.0, -1.0]:
				tries.append(out * fwd + side * off * s)
	tries.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.length() < b.length())
	for t: Vector3 in tries:
		if _fits(maker, door + t, door.y, taken, door):
			return _floor_at(maker, door + t, door.y)
	if maker.made_layout >= CaveMaker.CAVE_APPROACH_FIXES:
		# A narrow porch can have a safe spot farther to the side at the same height as the door.
		for off: float in [5.75, 6.25, 6.75, 7.25, 7.75]:
			for forward: float in [0.0, 0.5, 1.5, 2.5, 3.5]:
				for direction: float in [1.0, -1.0]:
					var t := side * off * direction + out * forward
					if t.length_squared() < 8.25 * 8.25 and _fits(maker, door + t, door.y, taken, door):
						return _floor_at(maker, door + t, door.y)
	return Vector3.INF


## How far (flat, m) from the floor spot p to the nearest rock wall at chest height (8 ways, up to 8 m).
static func wall_dist(maker: CaveMaker, p: Vector3) -> float:
	var best := 8.0
	for n in 8:
		var ang := TAU * n / 8.0
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var x := 1.0
		while x < best:
			if maker.sdf_at(p + Vector3.UP * 1.3 + d * x) <= 0.0:
				best = x
				break
			x += 0.75
	return best


## Layout 21 (owner, Dec 1, F992: "those big braziers should appear near the mine shafts"): an old Fire Bowl beside
## the opening of mineshafts (one end each, up to MINE_FIRES), against the cave wall. Only for the look: never a
## place to find. [{id = -1, kind = "mine", pos}]
static func plan_mine_fires(maker: CaveMaker) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if maker.made_layout < 21 or maker.made_layout >= CaveMaker.DUNGEON_ONLY:
		return out
	var taken: Array[Dictionary] = maker.landmarks.duplicate()
	var order: Array = []
	for run: Vector3i in maker.mine_runs:
		order.append([maker._hash01(Vector3i(run.x, run.y, 9921)), run])
	order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for o: Array in order:
		if out.size() >= MINE_FIRES:
			break
		var run: Vector3i = o[1]
		var first: Dictionary = maker.segments[run.x]
		var last: Dictionary = maker.segments[run.y - 1]
		var ends := [[first.a, first.b, float(first.r)], [last.b, last.a, float(last.r)]]
		if float(o[0]) > 0.5:
			ends.reverse()  # (which end tries first: its own dice)
		for e: Array in ends:
			var at := _mine_mouth_spot(maker, e[0], e[1], e[2], taken)
			if at != Vector3.INF:
				var f := {id = -1, kind = "mine", pos = at}
				out.append(f)
				taken.append(f)
				break
	return out


## A spot for a Fire Bowl beside where the mineshaft from `end` toward `inward` opens into the cave, or INF.
static func _mine_mouth_spot(maker: CaveMaker, end: Vector3, inward: Vector3, r: float, taken: Array[Dictionary]) -> Vector3:
	var along := Vector3(inward.x - end.x, 0.0, inward.z - end.z)
	var ln := along.length()
	if ln < 4.0:
		return Vector3.INF
	along /= ln
	var side := Vector3(-along.z, 0.0, along.x)
	# The mouth: the first spot from the end with rock close on both sides (inside the shaft), one step back.
	var mouth := Vector3.INF
	var x := 0.0
	while x < minf(ln, 40.0):
		var c := end.lerp(inward, x / ln)
		var fy := c.y - r * 0.6
		var p := Vector3(c.x, fy + 1.5, c.z)
		if maker.sdf_at(p + side * (CaveMaker.MINE_HALF + 1.2)) <= 0.0 and maker.sdf_at(p - side * (CaveMaker.MINE_HALF + 1.2)) <= 0.0:
			mouth = Vector3(c.x, fy, c.z) - along * 1.0
			break
		x += 1.0
	if mouth == Vector3.INF or x < 1.0:
		return Vector3.INF
	for back: float in [1.8, 2.8, 3.8]:
		for off: float in [CaveMaker.MINE_HALF + 1.4, CaveMaker.MINE_HALF + 2.4]:
			for s: float in [1.0, -1.0]:
				var q := mouth - along * back + side * off * s
				if _fits(maker, q, mouth.y, taken):
					return _floor_at(maker, q, mouth.y)
	return Vector3.INF


static func _floor_at(maker: CaveMaker, q: Vector3, y: float) -> Vector3:
	return OldTrail._floor(maker, Vector3(q.x, y + 1.5, q.z))


## Room for a Fire Bowl at q: solid level floor, open air around and above, nothing built or growing-kept there.
static func _fits(maker: CaveMaker, q: Vector3, path_y: float, taken: Array[Dictionary], door := Vector3.INF) -> bool:
	if maker.sdf_at(Vector3(q.x, path_y + 1.5, q.z)) <= 0.0:
		return false  # (rock beside the path)
	var fl := _floor_at(maker, q, path_y)
	if absf(fl.y - path_y) > 1.0:
		return false
	for d: Vector3 in [Vector3(BOWL_R, 0, 0), Vector3(-BOWL_R, 0, 0), Vector3(0, 0, BOWL_R), Vector3(0, 0, -BOWL_R)]:
		if absf(_floor_at(maker, fl + d, fl.y).y - fl.y) > 0.35:
			return false  # (not level)
		if maker.sdf_at(fl + d + Vector3.UP * 1.0) <= 0.3:
			return false  # (a wall right beside it)
	if maker.sdf_at(fl + Vector3.UP * 3.0) <= 0.5:
		return false  # (no room for the flame)
	if maker.sdf_at(fl - Vector3.UP * 0.6) > 0.0:
		return false  # (a thin lip, not solid floor)
	if door != Vector3.INF:
		if _reserved_but(maker, fl, BOWL_R + 0.3, door) or maker._in_column(fl, BOWL_R + 0.3) or maker.in_dungeon_stone(fl):
			return false
	elif maker.is_reserved(fl, BOWL_R + 0.3) or maker._in_column(fl, BOWL_R + 0.3) or maker.in_dungeon_stone(fl):
		return false
	if maker.in_mineshaft(fl, BOWL_R) or maker.on_trail(fl, BOWL_R - 0.6):
		return false
	for o: Dictionary in taken:
		if (o.pos as Vector3).distance_to(fl) < 4.0:
			return false
	return true


## Puts the beacons in the world (every computer).
func build(maker: CaveMaker) -> void:
	spots = maker.landmarks
	if spots.is_empty() and maker.mine_fires.is_empty():
		return
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	body.add_to_group(RuinKit.GROUP)  # (the pickaxe doesn't dig through it)
	add_child(body)
	var scene: PackedScene = load(MODEL) if ResourceLoader.exists(MODEL) else null
	for s in spots:
		var spin := float(s.id) * 2.39996  # (each one turned a little differently)
		var at: Vector3 = s.pos
		var holder := Node3D.new()
		holder.position = at
		holder.rotation.y = spin
		add_child(holder)
		var fire_at := Vector3(0, 1.65, 0)
		if s.get("wall", false):
			fire_at = Vector3(0, 0.2, 0)  # (in the shrine's nook: no bowl, nothing to bump into)
		elif scene:
			var m := scene.instantiate() as Node3D
			preload("res://src/art/hand_wear.gd").dress(m)
			holder.add_child(m)
			for n: Node in m.find_children("fire_spot_*", "", true, false):
				if n is Node3D:
					fire_at = DungeonBuild._rel_xform(m, n as Node3D).origin
					break
		if not s.get("wall", false):
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = 0.9
			cyl.height = 1.6
			cs.shape = cyl
			cs.position = at + Vector3.UP * 0.8
			cs.set_meta("surface", "stone")
			body.add_child(cs)
		var col: Color = COLORS.get(s.kind, COLORS.ruin)
		var fire := Fire.new(BRIGHT.fire)
		fire.tint = col
		fire.position = fire_at
		holder.add_child(fire)
		_fires.append(fire)
		var l := OmniLight3D.new()
		GraphicsSettings.cheap_light(l, SEE_LIGHT)
		l.light_color = col
		l.position = fire_at + Vector3.UP * 0.8
		Darkness.mark(l)
		holder.add_child(l)
		_lights.append(l)
	for i in spots.size():
		_show(i)
	_build_mine_fires(maker, body, scene)
	print("LANDMARKS: %d beacons, %d mineshaft fires" % [spots.size(), maker.mine_fires.size()])


## The calm Fire Bowls by the mineshafts (layout 21, F992): warm, always lit, never a place to find.
func _build_mine_fires(maker: CaveMaker, body: StaticBody3D, scene: PackedScene) -> void:
	for n in maker.mine_fires.size():
		var s: Dictionary = maker.mine_fires[n]
		var holder := Node3D.new()
		holder.position = s.pos
		holder.rotation.y = float(n) * 1.913
		add_child(holder)
		var fire_at := Vector3(0, 1.65, 0)
		if scene:
			var m := scene.instantiate() as Node3D
			preload("res://src/art/hand_wear.gd").dress(m)
			holder.add_child(m)
			for f: Node in m.find_children("fire_spot_*", "", true, false):
				if f is Node3D:
					fire_at = DungeonBuild._rel_xform(m, f as Node3D).origin
					break
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.9
		cyl.height = 1.6
		cs.shape = cyl
		cs.position = (s.pos as Vector3) + Vector3.UP * 0.8
		cs.set_meta("surface", "stone")
		body.add_child(cs)
		var fire := Fire.new(float(MINE_FIRE.fire))
		fire.tint = MINE_FIRE.color
		fire.position = fire_at
		holder.add_child(fire)
		var l := OmniLight3D.new()
		GraphicsSettings.cheap_light(l, SEE_LIGHT * 0.5)
		l.light_color = MINE_FIRE.color
		l.omni_range = MINE_FIRE.range
		l.light_energy = MINE_FIRE.energy
		l.position = fire_at + Vector3.UP * 0.8
		Darkness.mark(l)
		holder.add_child(l)


## The places someone in the group has found (from world_state.found): their beacons burn small.
func set_found(ids: Array) -> void:
	var fresh: Array[int] = []  # (just found: the compass shows the name big, F970 part 3)
	for id in ids:
		if not _found.has(int(id)):
			fresh.append(int(id))
	var first := not _loaded
	_loaded = true
	_found.clear()
	for id in ids:
		_found[int(id)] = true
	if not first and not fresh.is_empty():
		discovered.emit(fresh)
	for i in spots.size():
		_show(i)
	if Signposts.instance:
		Signposts.instance.refresh()  # (F970 part 2: the wayposts point on to the next place not found yet)
	if Breadcrumbs.instance:
		Breadcrumbs.instance.refresh()  # (F987: and so do the breadcrumbs' arrows; dim once nothing new lies that way)


func is_found(id: int) -> bool:
	return _found.has(id)


func _show(i: int) -> void:
	if i < 0 or i >= _lights.size():
		return
	var look: Dictionary = DIM if _found.has(i) else BRIGHT
	_lights[i].omni_range = look.range
	_lights[i].light_energy = look.energy
	var old := _fires[i] as Fire
	if is_equal_approx(old.size, float(look.fire)):
		return
	var fire := Fire.new(float(look.fire))  # (a new fire: particles don't shrink nicely with scale)
	fire.tint = old.tint
	fire.position = old.position
	old.get_parent().add_child(fire)
	old.queue_free()
	_fires[i] = fire


static var _icon_cache := {}


## The place symbol of a kind ("ruin", "dungeon", "shrine", "great_hall", "bed"), white: tint it (F970 parts 2-4:
## wayposts, compass, map). `outline` = the hollow one (close but not found yet). tools/art/make_place_icons.py.
static func icon(kind: String, outline := false) -> Texture2D:
	var key := kind + ("_outline" if outline else "")
	if not _icon_cache.has(key):
		var path := "res://assets/icons/places/%s.png" % key
		_icon_cache[key] = load(path) if ResourceLoader.exists(path) else null
	return _icon_cache[key]


## Like CaveMaker.is_reserved, but the ground kept clear in front of this dungeon's own door doesn't count (its bowl
## stands at the side of it).
static func _reserved_but(maker: CaveMaker, p: Vector3, margin: float, door: Vector3) -> bool:
	for z: Dictionary in maker.reserved:
		var c: Vector3 = z.pos
		if c.distance_to(door) < 0.5:
			continue
		if p.y > c.y - 1.5 and p.y < c.y + float(z.h) + 6.0 and Vector2(p.x - c.x, p.z - c.z).length() < float(z.r) + margin:
			return true
	for d: Dictionary in maker.dungeons:
		if DungeonMap.covers(d, p, margin):
			return true
	return false


## Host: the ids of beacons someone stands near that weren't found yet. A dungeon also counts as found the moment
## someone stands inside one of its rooms (F1116, owner Dec 2: in through a shaft or a side way, it said nothing).
static func newly_found(list: Array[Dictionary], found: Array, where: Array[Vector3], dungeons: Array = []) -> Array[int]:
	var out: Array[int] = []
	for s in list:
		if found.has(s.id):
			continue
		var b: Vector3 = s.pos
		var di: int = int(s.get("dungeon", -1))
		var d: Dictionary = dungeons[di] if di >= 0 and di < dungeons.size() else {}
		for p in where:
			# F1138 (owner, Dec 4: "discovered" popped up at the lamp, not when going in): a dungeon is found only
			# once someone is inside it; other places when someone comes up to their fire.
			var near_fire: bool = Vector2(p.x - b.x, p.z - b.z).length() < FOUND_REACH and absf(p.y - b.y) < 6.0
			if (near_fire and s.get("kind", "") != "dungeon") or (not d.is_empty() and DungeonMap.sdf(d, p) > 0.0):
				out.append(int(s.id))
				break
	return out
