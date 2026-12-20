class_name GlowPlacer
## Glow Placer: picks spots on cave surfaces for things you can harvest:
## glowing crystals (walls, ceilings), roots (breaking out of floors, the first wood!), and mushrooms
## and fiber tufts (floors). Same seed = same spots, so every co-op player sees the
## same things, and each spot has an id the host can refer to.
##
## How: shoot pretend rays from inside each room/tunnel until they hit rock
## (using the Cave Maker's distance numbers), then put something there.

const CRYSTAL := "crystal"
const MUSHROOM := "glowcap"  ## the glowing blue mushroom
const ROOT := "root"
const MIN_SPACING := 2.5

## What each kind is. tool: "hand" (anything, even bare hands), "pickaxe", or "axe"
## (axe at full power, pickaxe at 0.6: F550). hardness uses the ×10 dig scale.
## chops: a root can be chopped through this many times before it's gone.
const KINDS := {
	"crystal": {item = "crystal_blue", count = [2, 4], tool = "pickaxe", hardness = 18, glow = true, color = Color(0.35, 0.75, 1.0), xp = 4, skill = "mining"},
	"crystal_green": {item = "crystal_green", count = [2, 4], tool = "pickaxe", hardness = 18, glow = true, color = Color(0.35, 1.0, 0.5), xp = 4, skill = "mining"},
	"glowcap": {item = "glowcap", count = [1, 1], tool = "hand", glow = true, color = Color(0.25, 0.95, 0.85), xp = 1, skill = "gathering"},
	"hollowcap": {item = "hollowcap", count = [1, 1], tool = "hand", color = Color(0.55, 0.38, 0.26), xp = 1, skill = "gathering"},
	"bellcap": {item = "bellcap", count = [1, 1], tool = "hand", color = Color(0.55, 0.7, 1.0), xp = 1, skill = "gathering"},
	"firecap": {item = "firecap", count = [1, 1], tool = "hand", glow = true, color = Color(1.0, 0.35, 0.2), xp = 1, skill = "gathering"},
	"fiber": {item = "fiber", count = [4, 6], tool = "hand", color = Color(0.5, 0.65, 0.3), xp = 1, skill = "gathering"},  # F575: was 2-3
	# Twigs lying on the floor: pick them up (E or a hit) for a bit of wood (owner, Nov 17: "missing a ton of wood").
	"twig": {item = "rootwood", count = [1, 1], tool = "hand", color = Color(0.36, 0.25, 0.15), xp = 1, skill = "gathering"},
	"root": {item = "rootwood", count = [3, 3], extra = "fiber", tool = "axe", hardness = 30, chops = 4, color = Color(0.42, 0.29, 0.18), xp = 3, skill = "woodcutting"},
	# Fungal Jungle. Giant mushrooms are the jungle's wood: tall stalks that need a copper axe
	# (or copper pickaxe at half power), and each chop also drops some flesh.
	# rare: [item, chance per chop] (a Bloomheart Core for the Silver Pickaxe, owner Nov 19).
	"giant_mushroom": {item = "mushroom_wood", count = [3, 3], extra = "mushroom_flesh", rare = ["bloomheart_core", 0.1], tool = "axe", hardness = 40, min_tier = 1, chops = 4, color = Color(0.72, 0.5, 0.78), xp = 4, skill = "woodcutting"},
	"drip": {item = "", tool = "none", color = Color(0.55, 0.75, 0.95)},
	# Thin roots in the starting room: pull them by hand for your first pickaxe handle (feedback F11).
	"root_dangle": {item = "rootwood", count = [1, 1], extra = "fiber", tool = "hand", color = Color(0.45, 0.31, 0.19), xp = 1, skill = "gathering"},
	"crystal_amber": {item = "crystal_amber", count = [2, 3], tool = "pickaxe", hardness = 22, glow = true, color = Color(1.0, 0.72, 0.28), xp = 5, skill = "mining"},
	# More colours (owner, Nov 17: "so many crystals are just blue"; picked: real crystals, the strong ones rare).
	"crystal_violet": {item = "crystal_violet", count = [2, 3], tool = "pickaxe", hardness = 20, glow = true, color = Color(0.68, 0.42, 1.0), xp = 5, skill = "mining"},
	"crystal_white": {item = "crystal_white", count = [1, 2], tool = "pickaxe", hardness = 26, glow = true, color = Color(0.92, 0.95, 1.0), xp = 8, skill = "mining"},
	"crystal_red": {item = "crystal_red", count = [1, 2], tool = "pickaxe", hardness = 24, glow = true, color = Color(1.0, 0.32, 0.28), xp = 7, skill = "mining"},
	"spore_truffle": {item = "spore_truffle", count = [1, 2], tool = "hand", color = Color(0.45, 0.33, 0.52), xp = 1, skill = "gathering"},
	"ember_morel": {item = "ember_morel", count = [1, 1], tool = "hand", glow = true, color = Color(1.0, 0.45, 0.15), xp = 2, skill = "gathering"},
}
const GIANT := "giant_mushroom"
## Dripping stalactites: not harvestable, they mark where a Drip Bucket collects water (doc 6.4).
const DRIP := "drip"
const DRIP_REACH := 3.0  ## a bucket within this many meters (sideways) of a drip fills up
## Kinds that stand tall (or hang long): their size is `length`, not `scale`.
const TALL := ["root", "giant_mushroom", "root_dangle"]
const ROOT_DANGLE := "root_dangle"

static var _placed := {}  ## "seed:layout" -> spots (copied out, because a GlowField changes its own copy)


## Returns an Array of {id, pos, normal, kind, color, scale, spin, length}.
static func place(maker: CaveMaker) -> Array[Dictionary]:
	var key := maker.generation_key
	if not _placed.has(key):
		_placed[key] = PlanCache.get_or_make("glow", maker, "res://src/world/glow_placer.gd", func() -> Array: return _place(maker))
	var out: Array[Dictionary] = []
	for s in _placed[key]:
		out.append(s.duplicate())
	return out


static func _place(maker: CaveMaker) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 777
	var spots: Array[Dictionary] = []
	var near := {}  # spacing grid (F211 speed): spots by 2.5 m box, so a new spot checks only its neighbours
	# One biome after the other, so adding a biome never moves the spots of the ones before it.
	for biome in ["mossy", "fungal"]:
		for room in maker.rooms:
			if room.get("biome", "mossy") != biome:
				continue
			var count := 70 if room.big else 14
			for i in count:
				var dir := _random_dir(rng)
				if i % 3 == 0:
					dir.y = -absf(dir.y) - 0.6  # aim at the floor (mushrooms, fiber)
				elif i % 5 == 1:
					dir.y = absf(dir.y) + 0.8  # aim at the ceiling (crystals, drips)
				_try_add(maker, rng, spots, near, room.center, dir.normalized(), 70.0, biome)
		for i in range(0, maker.segments.size(), 2):
			var s: Dictionary = maker.segments[i]
			var mid: Vector3 = (s.a + s.b) * 0.5
			if CaveMaker.biome_at(mid) == biome:
				_try_add(maker, rng, spots, near, mid, _random_dir(rng), 12.0, biome)
	# Added after everything above (with their own dice), so older spots never move.
	_add_low_crystals(maker, spots)
	_add_start_spots(maker, spots)
	_add_first_drip(maker, spots)
	_add_more_roots(maker, spots)
	_add_twigs(maker, spots)
	_mix_crystal_colours(spots)
	_thin_crystals_under_stars(maker, spots)
	_add_wood_everywhere(maker, spots)
	_move_roots_to_tunnels(maker, spots)
	var trees: Array = RootPillars.plan(maker) if maker.made_layout >= 13 else []
	# No little root, twig or fiber growing over a crystal (owner, Nov 19): the later passes add them without looking
	# at the crystals, so one that lands right by a crystal is left out (kept in the list: ids stay the same).
	var crystals := {}
	for s in spots:
		if String(s.kind).begins_with("crystal"):
			var key := Vector3i((s.pos / 2.0).floor())
			if not crystals.has(key):
				crystals[key] = []
			crystals[key].append(s)
	for s in spots:
		if s.kind in [ROOT, ROOT_DANGLE, "twig", "fiber"] and maker.made_layout >= 13:
			var c0 := Vector3i(((s.pos as Vector3) / 2.0).floor())
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					for dz in range(-1, 2):
						for c in crystals.get(c0 + Vector3i(dx, dy, dz), []):
							if (c.pos as Vector3).distance_to(s.pos) < 0.6 + 0.6 * float(c.get("scale", 1.0)):
								s.hidden = true
	var taken := RuinTreasure.keep_clear(maker)  # old places' loot chests and treasure (owner, Nov 19: mushrooms in a chest)
	for s in spots:
		if maker.is_reserved(s.pos, 0.5) or maker.in_mineshaft(s.pos, 0.5) or maker.on_bridge(s.pos) or maker.on_trail(s.pos, 0.3):  # (built ground; bridge tops: owner Nov 18)
			s.hidden = true  # on a built thing's ground (the placement rule); kept in the list so ids stay the same
		for z in taken:
			if (s.pos as Vector3).distance_to(z.pos) < float(z.r) + 0.5:
				s.hidden = true
		for t in trees:  # nor inside a Root Tree (owner, Nov 18: water dripping inside a tree)
			var p: Vector3 = s.pos
			if p.y > (t.bottom as Vector3).y - 1.0 and p.y < (t.top as Vector3).y + 1.0 and Vector2(p.x - t.top.x, p.z - t.top.z).length() < float(t.width) * (0.75 if s.kind == DRIP else 0.5):
				s.hidden = true
	var first_extra_root := spots.size()
	_add_bridge_roots(maker, spots, taken)
	_add_tunnel_roots(maker, spots, taken, trees)  # F566 (last: older ids stay the same)
	for i in range(first_extra_root, spots.size()):  # Earlier spots already checked the trail.
		if maker.on_trail(spots[i].pos, 0.3):
			spots[i].hidden = true
	for s in spots:  # how far a drip's drops fall to the floor (owner F654: they vanished halfway down)
		if s.kind == DRIP:
			s.fall = drip_fall(maker, s.pos)
	_ensure_first_drip(maker, spots, taken, trees)
	_fill_low_crystal_gaps(maker, spots, taken, trees)  # Append without moving existing harvest IDs.
	for i in spots.size():
		spots[i].id = i
	return spots


## The first pass can lose all its low crystals to reserved areas and paths.
static func _fill_low_crystal_gaps(maker: CaveMaker, spots: Array[Dictionary], taken: Array, trees: Array) -> void:
	if maker.made_layout not in [CaveMaker.WALKABLE_LEDGES, CaveMaker.WALKABLE_SHRINES]:
		return
	var near := {}
	var crystals: Array[Dictionary] = []
	for spot in spots:
		if spot.get("hidden", false):
			continue
		_grid_put(near, spot.pos)
		if String(spot.kind).begins_with("crystal"):
			crystals.append(spot)
	for room in maker.rooms:
		if not room.big or room.get("sealed", false):
			continue
		var c: Vector3 = room.center
		var r: Vector3 = room.radii
		var needed := 3
		for spot in crystals:
			var pos: Vector3 = spot.pos
			if pos.distance_to(c) > maxf(r.x, r.z) + 4.0:
				continue
			var nearby: Vector3 = pos + Vector3(spot.normal) * 0.8
			var floor := maker.find_floor(nearby.x, nearby.z, pos.y + 0.5)
			if floor != Vector3.INF and pos.y - floor.y < 2.4:
				needed -= 1
				if needed <= 0:
					break
		for i in range(120):
			if needed <= 0:
				break
			var a := TAU * i / 24.0
			var offset := Vector3(cos(a) * r.x, 0, sin(a) * r.z) * (0.38 + 0.15 * floorf(i / 24.0))
			var top := c + offset
			if maker.sdf_at(top) <= 0.0:
				continue
			var floor := _march(maker, top, Vector3.DOWN, r.y + 4.0)
			if floor == Vector3.INF or not _spaced_grid(near, floor):
				continue
			if maker.is_reserved(floor, 0.8) or maker.in_mineshaft(floor, 0.8) or maker.on_bridge(floor, 0.5) or maker.on_trail(floor, 0.5):
				continue
			if taken.any(func(z): return floor.distance_to(z.pos) < float(z.r) + 0.5):
				continue
			if trees.any(func(t): return floor.y > t.bottom.y - 1.0 and floor.y < t.top.y + 1.0 and Vector2(floor.x - t.top.x, floor.z - t.top.z).length() < float(t.width)):
				continue
			var normal := normal_at(maker, floor)
			if normal.y < 0.65 or maker.sdf_at(floor + Vector3.UP * 1.5) < 0.5:
				continue
			_add_spot(spots, floor, normal, CRYSTAL, 1.0, a, 0.0)
			crystals.append(spots[-1])
			_grid_put(near, floor)
			needed -= 1


## F1174 (owner, Dec 6: "no dripstone in the first cave, I had to venture further"): _add_first_drip's drip could
## be hidden afterwards (on a path, a bridge, built ground, by a chest or in a Root Tree), or drip into a pit. If the
## first cavern has no drip left that you can see and stand a bucket under, hang one where nothing will hide it.
static func _ensure_first_drip(maker: CaveMaker, spots: Array[Dictionary], taken: Array, trees: Array) -> void:
	var first: Dictionary = {}
	for room in maker.rooms:
		if room.get("kind", "") == "spawn":
			first = room
	if first.is_empty():
		return
	var c: Vector3 = first.center
	var reach := maxf(first.radii.x, first.radii.z)
	for s in spots:
		if s.kind == DRIP and not s.get("hidden", false) and float(s.get("fall", NO_FLOOR)) < NO_FLOOR 				and (s.pos as Vector3).distance_to(c) < reach:
			return  # it has one
	for frac in [0.3, 0.45, 0.6, 0.75, 0.85]:
		for k in 12:
			var a := k * TAU / 12.0 + float(frac)
			var r := minf(first.radii.x, first.radii.z) * float(frac)
			var fl := maker.find_floor(c.x + cos(a) * r, c.z + sin(a) * r, c.y)
			if maker.sdf_at(fl + Vector3.UP * 1.0) <= 0.0:
				continue
			var top := _march(maker, fl + Vector3.UP * 1.0, Vector3.UP, 20.0)
			if top == Vector3.INF or top.y - fl.y > 14.0 or top.distance_to(c) >= reach:
				continue
			var ok := true
			for p: Vector3 in [top, fl]:
				if maker.is_reserved(p, 0.5) or maker.in_mineshaft(p, 0.5) or maker.on_bridge(p) or maker.on_trail(p, 0.3):
					ok = false
				for z in taken:
					if p.distance_to(z.pos) < float(z.r) + 0.5:
						ok = false
				for t in trees:
					if Vector2(p.x - t.top.x, p.z - t.top.z).length() < float(t.width) * 0.75 + 0.5:
						ok = false
			if not ok:
				continue
			_add_spot(spots, top, Vector3.DOWN, DRIP, 1.0, 0.0, 0.0)
			spots[-1].fall = drip_fall(maker, top)
			if float(spots[-1].fall) >= NO_FLOOR:
				spots.pop_back()
				continue
			return


## F413 (owner, Nov 19: "roots on the rock bridges for players to find"): a wood root on each bridge, two on a long
## one, near an end where the bridge is wider and off to one side, so there's room to walk past. Added last, with
## their own dice, so every older spot keeps its id. (Not in the Fungal Jungle: its wood is the giant mushrooms.)
static func _add_bridge_roots(maker: CaveMaker, spots: Array[Dictionary], taken: Array) -> void:
	if maker.made_layout < 13:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 913
	for br: Dictionary in maker._bridges:
		var a: Vector3 = br.a
		var b: Vector3 = br.b
		var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
		if flat.length() < 6.0:
			continue
		var across := flat.normalized().cross(Vector3.UP)
		var ends := [rng.randf_range(0.15, 0.25), rng.randf_range(0.75, 0.85)]
		var want := 2 if flat.length() > 22.0 else 1
		if want == 1:
			ends = [ends[rng.randi_range(0, 1)]]
		for t: float in ends:
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			var top := a.lerp(b, t) + across * side * 0.9
			if CaveMaker.biome_at(top) == "fungal":
				continue
			var hit := _march(maker, top + Vector3.UP * 2.0, Vector3.DOWN, 4.0)
			if hit == Vector3.INF or absf(hit.y - a.lerp(b, t).y) > 0.8 or normal_at(maker, hit).y < 0.8:
				continue
			if maker.sdf_at(hit + Vector3.UP * 1.0) <= 0.4 or not _solid_ground(maker, hit) or maker.is_reserved(hit, 2.0) or maker.in_mineshaft(hit, 1.0) or maker.on_trail(hit, 1.0):
				continue
			var blocked := false
			for z in taken:
				if hit.distance_to(z.pos) < float(z.r) + 1.0:
					blocked = true
			if blocked:
				continue
			var length := 1.2 + 0.7 * fposmod(hit.x * 7.3 + hit.z * 3.1, 1.0)
			spots.append({id = -1, pos = hit, normal = Vector3.UP, kind = ROOT, color = KINDS[ROOT].color, scale = 1.0,
				spin = rng.randf_range(0, TAU), length = length, chops = KINDS[ROOT].get("chops", 1), extra = true, bridge = true})


## Lantern fuel you can actually reach (feedback F12): most crystals grow high on walls and
## ceilings, so every room also gets a few at dwarf height, found by looking sideways from the floor.
static func _add_low_crystals(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 778
	var near := {}
	for s in spots:
		_grid_put(near, s.pos)
	for room in maker.rooms:
		if room.get("sealed", false):
			continue
		var c: Vector3 = room.center
		var fl := maker.find_floor(c.x, c.z, c.y)
		var eye := fl + Vector3.UP * 1.3
		if maker.sdf_at(eye) <= 0.0:
			continue
		var want := 8 if room.big else 3
		var first := rng.randf_range(0.0, TAU)
		for i in want * 2:
			if want <= 0:
				break
			var a := first + i * TAU / float(want * 2)
			var dir := Vector3(cos(a), rng.randf_range(-0.12, 0.05), sin(a)).normalized()
			var hit := _march(maker, eye, dir, 60.0)
			if hit == Vector3.INF:
				continue
			var below := _march(maker, hit + Vector3.UP * 0.3 + (eye - hit).normalized() * 0.6, Vector3.DOWN, 6.0)
			if below == Vector3.INF or hit.y - below.y > 2.2:
				continue  # too high to reach from the floor here
			if not _spaced_grid(near, hit):
				continue
			var kind := CRYSTAL
			if room.get("biome", "mossy") == "fungal":
				kind = "crystal_amber" if rng.randf() < 0.35 else CRYSTAL
			_add_spot(spots, hit, normal_at(maker, hit), kind, rng.randf_range(1.3, 2.0), rng.randf_range(0, TAU), 0.0)
			_grid_put(near, hit)
			want -= 1


## More roots for wood (owner, Nov 17: "I'm missing a ton of wood... make more of them"): a few extra roots on the
## floor of every room, more in big caverns. Added after everything else, with their own dice, so every older spot keeps
## its id; marked `extra` so the cave plants don't grow new patches round them (the plants keep their ids too).
const MORE_ROOTS_BIG := 6
const MORE_ROOTS_ROOM := 2

static func _add_more_roots(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 780
	var near := {}
	for s in spots:
		_grid_put(near, s.pos)
	for room in maker.rooms:
		if room.get("sealed", false) or room.get("biome", "mossy") == "fungal" or maker.sdf_at(room.center) <= 0.0:
			continue
		var want: int = MORE_ROOTS_BIG if room.big else MORE_ROOTS_ROOM
		for i in want * 4:
			if want <= 0:
				break
			var dir := Vector3(rng.randf_range(-1, 1), -rng.randf_range(0.5, 1.0), rng.randf_range(-1, 1)).normalized()
			var hit := _march(maker, room.center, dir, 60.0)
			if hit == Vector3.INF or normal_at(maker, hit).y < 0.8:
				continue  # floors only
			if maker.sdf_at(hit + Vector3.UP * 1.0) <= 0.4 or not _solid_ground(maker, hit) or not _spaced_grid(near, hit):
				continue
			if maker.sdf_at(hit - Vector3.UP * 0.8) >= 0.0:
				continue
			var length := 1.2 + 0.7 * fposmod(hit.x * 7.3 + hit.z * 3.1, 1.0)
			spots.append({id = -1, pos = hit, normal = Vector3.UP, kind = ROOT, color = KINDS[ROOT].color, scale = 1.0,
				spin = rng.randf_range(0, TAU), length = length, chops = KINDS[ROOT].get("chops", 1), extra = true})
			_grid_put(near, hit)
			want -= 1


## Every crystal gets its colour from its own spot (no dice, so nothing else moves; the same on every computer):
## blue 38%, green 24%, violet 18%, amber 14%, and the strong ones rare: white 3% (burns 10 min), red 3% (Ember Bolts).
const CRYSTAL_MIX := [["crystal", 0.38], ["crystal_green", 0.62], ["crystal_violet", 0.8], ["crystal_amber", 0.94], ["crystal_white", 0.97], ["crystal_red", 1.0]]

static func _mix_crystal_colours(spots: Array[Dictionary]) -> void:
	for s in spots:
		if not String(s.kind).begins_with("crystal"):
			continue
		var p: Vector3 = s.pos
		var h := float(posmod(hash(Vector3i((p * 10.0).round())), 10007)) / 10007.0
		for m in CRYSTAL_MIX:
			if h < m[1]:
				s.kind = m[0]
				s.color = KINDS[m[0]].color
				break


## Under the glow-worm stars (the ceiling patches the rock shader lights up), only about 1 crystal in 8 stays (owner,
## Nov 17: "less crystals around the dots, not none, very rare"). The others are only marked `hidden` (the game doesn't
## build them), so every spot keeps its id and saves still match.
static func _thin_crystals_under_stars(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	var first := maker.star_room()
	for s in spots:
		if not String(s.kind).begins_with("crystal") or (s.normal as Vector3).y > -0.3 or s.get("keep", false):
			continue  # only crystals on ceilings and the tops of walls (not the start tunnel's own, `keep`)
		var big := 0.0
		if not first.is_empty():  # the star room has more star patches (terrain.gdshader `inbig`)
			var rr: float = first.radius
			big = 1.0 - smoothstep(rr * 0.8, rr * 1.05, Vector2(s.pos.x - first.center.x, s.pos.z - first.center.z).length())
			big *= smoothstep(0.36, 0.56, _vnoise(s.pos * 0.05 + Vector3(7.0, 1.0, 3.0)))
		if maxf(star_patch(s.pos), big) < 0.15:
			continue
		var p: Vector3 = s.pos
		if float(posmod(hash(Vector3i((p * 7.0).round())), 1009)) / 1009.0 > 0.12:
			s.hidden = true


## How much the rock shader's glow-worm star patch covers p (0..1): the same sum as terrain.gdshader
## (patches = smoothstep(0.45, 0.68, vnoise(v_world * 0.05 + vec3(7, 1, 3))), its hash() and vnoise() copied).
static func star_patch(p: Vector3) -> float:
	return smoothstep(0.45, 0.68, _vnoise(p * 0.05 + Vector3(7.0, 1.0, 3.0)))


static func _shader_hash(p: Vector3) -> float:
	var q := Vector3(fposmod(p.x * 0.3183099 + 0.1, 1.0), fposmod(p.y * 0.3183099 + 0.1, 1.0), fposmod(p.z * 0.3183099 + 0.1, 1.0)) * 17.0
	return fposmod(q.x * q.y * q.z * (q.x + q.y + q.z), 1.0)


static func _vnoise(x: Vector3) -> float:
	var i := x.floor()
	var f := x - i
	f = f * f * (Vector3.ONE * 3.0 - 2.0 * f)
	var a := lerpf(lerpf(_shader_hash(i), _shader_hash(i + Vector3(1, 0, 0)), f.x), lerpf(_shader_hash(i + Vector3(0, 1, 0)), _shader_hash(i + Vector3(1, 1, 0)), f.x), f.y)
	var b := lerpf(lerpf(_shader_hash(i + Vector3(0, 0, 1)), _shader_hash(i + Vector3(1, 0, 1)), f.x), lerpf(_shader_hash(i + Vector3(0, 1, 1)), _shader_hash(i + Vector3(1, 1, 1)), f.x), f.y)
	return lerpf(a, b, f.z)


## Twigs on the floors of Mossy rooms and caverns (they replace the old look-only twigs).
const TWIGS_BIG := 10
const TWIGS_ROOM := 3

static func _add_twigs(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 781
	for room in maker.rooms:
		if room.get("sealed", false) or room.get("biome", "mossy") == "fungal" or maker.sdf_at(room.center) <= 0.0:
			continue
		var want: int = TWIGS_BIG if room.big else TWIGS_ROOM
		for i in want * 3:
			if want <= 0:
				break
			var dir := Vector3(rng.randf_range(-1, 1), -rng.randf_range(0.4, 1.0), rng.randf_range(-1, 1)).normalized()
			var spin := rng.randf_range(0, TAU)
			var hit := _march(maker, room.center, dir, 60.0)
			if hit == Vector3.INF:
				continue
			var n := normal_at(maker, hit)
			if n.y < 0.8:
				continue
			spots.append({id = -1, pos = hit, normal = n, kind = "twig", color = KINDS["twig"].color, scale = rng.randf_range(0.8, 1.3),
				spin = spin, length = 0.0, chops = 1, extra = true})
			want -= 1


## Wood in every cave (owner, Nov 18: "I want to build there [the Fallen Outpost's cave] but there's no wood at all...
## every cave should have roots, quite a bit of them"): 8 more roots in each big cave, 3 in each small one, all over
## Mossy Hollows, round the edges of ground kept clear for ruins too. Added last (ids of everything before stay the same).
const WOOD_BIG := 8
const WOOD_ROOM := 3


static func _add_wood_everywhere(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 782
	var near := {}
	for s in spots:
		_grid_put(near, s.pos)
	for room in maker.rooms:
		# (the Fungal Jungle has no roots by design: its wood is the giant mushrooms)
		if room.get("sealed", false) or room.get("biome", "mossy") == "fungal" or maker.sdf_at(room.center) <= 0.0:
			continue
		var want: int = WOOD_BIG if room.big else WOOD_ROOM
		for i in want * 14:
			if want <= 0:
				break
			# low, far-reaching lines: they reach the cave's edges too (round a ruin's kept-clear middle)
			var dir := Vector3(rng.randf_range(-1, 1), -rng.randf_range(0.12, 0.7), rng.randf_range(-1, 1)).normalized()
			var hit := _march(maker, room.center, dir, 60.0)
			if hit == Vector3.INF or normal_at(maker, hit).y < 0.8 or maker.is_reserved(hit, 2.0) or maker.in_mineshaft(hit, 1.0) or maker.on_trail(hit, 1.0):
				continue
			if maker.sdf_at(hit + Vector3.UP * 1.0) <= 0.4 or not _solid_ground(maker, hit) or not _spaced_grid(near, hit):
				continue
			if maker.sdf_at(hit - Vector3.UP * 0.8) >= 0.0:
				continue
			var length := 1.2 + 0.7 * fposmod(hit.x * 7.3 + hit.z * 3.1, 1.0)
			spots.append({id = -1, pos = hit, normal = Vector3.UP, kind = ROOT, color = KINDS[ROOT].color, scale = 1.0,
				spin = rng.randf_range(0, TAU), length = length, chops = KINDS[ROOT].get("chops", 1), extra = true})
			_grid_put(near, hit)
			want -= 1


## Roots that stick out of the ground only in the tunnels between caves, not inside the caves (owner F404, Nov 19).
## Every wood root inside a cave is hidden (kept in the list: ids stay the same) and the same number grow in the
## tunnels instead, so there is as much wood as before. (The starting room's little pull-roots stay: your first wood.)
## In a tunnel a root stands to one side, in tunnels wide enough to walk past it, never on ramps or ledge paths.
static func _move_roots_to_tunnels(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	if maker.made_layout < 13:
		return  # (older layouts stay as they were)
	var moved := 0
	for s in spots:
		if s.kind == ROOT and not s.get("hidden", false) and (CaveLife.in_cave(maker, s.pos) or (maker.made_layout >= 21 				and (maker.in_mineshaft(s.pos, 0.5) or maker.on_trail(s.pos, 0.3)))):
			s.hidden = true  # (layout 21: one in a mineshaft or on the white path moves to a tunnel too: same wood)
			moved += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 791
	var near := {}
	for s in spots:
		if not s.get("hidden", false):
			_grid_put(near, s.pos)
	var segs: Array = _root_tunnels(maker)
	var tries := 8
	if maker.made_layout >= 21:
		# (owner, Dec 1: "fix the wood moved into the tunnels": 4 in 5 tries picked a Fungal Jungle tunnel, which never
		# grows roots, so only 1 moved root in 10 found a new spot. Pick from the tunnels that can have one.)
		segs = segs.filter(func(sg: Dictionary) -> bool:
			return CaveMaker.biome_at(((sg.a as Vector3) + (sg.b as Vector3)) * 0.5) != "fungal")
		tries = 30
	if segs.is_empty():
		return
	for i in moved * tries:
		if moved <= 0:
			break
		var sg: Dictionary = segs[rng.randi_range(0, segs.size() - 1)]
		var r := _tunnel_root(maker, rng, sg, near)
		if r.is_empty():
			continue
		spots.append(r)
		_grid_put(near, r.pos)
		moved -= 1


## Tunnels a root can stand in: flat walking tunnels (no ramps or ledge paths), wide enough to walk past.
## (Layout 21: not the old mineshafts either, F991 made many more of them and a root may never stand in one.)
static func _root_tunnels(maker: CaveMaker) -> Array:
	var no_mines := maker.made_layout >= 21
	return maker.segments.filter(func(sg: Dictionary) -> bool:
		return not sg.get("ramp", false) and not sg.get("ledge", false) and float(sg.r) >= 2.0 			and not (no_mines and int(sg.get("k", -1)) in [CaveMaker.MINE, CaveMaker.SHAFT]))


## One wood root somewhere along tunnel `sg`, to one side with room to walk past, or {} if this try found no spot.
static func _tunnel_root(maker: CaveMaker, rng: RandomNumberGenerator, sg: Dictionary, near: Dictionary) -> Dictionary:
	var t := rng.randf_range(0.15, 0.85)
	var side_pick := rng.randf()
	var mid: Vector3 = (sg.a as Vector3).lerp(sg.b, t)
	var along := ((sg.b as Vector3) - (sg.a as Vector3))
	along.y = 0.0
	if along.length() < 1.0:
		return {}
	var side := along.normalized().cross(Vector3.UP) * (1.0 if side_pick < 0.5 else -1.0)
	# F415 (owner, Nov 19: in a wide tunnel the roots lay along one path): anywhere from near the middle to near the
	# wall, not always 55% of the way out (that made two neat lines in a wide one)
	var start := mid + side * float(sg.r) * lerpf(0.2, 0.8, fposmod(side_pick * 7.31, 1.0))
	if maker.sdf_at(start) <= 0.3 or CaveLife.in_cave(maker, start) or CaveMaker.biome_at(start) == "fungal":
		return {}  # (the Fungal Jungle has no roots by design: its wood is the giant mushrooms)
	# (layout 20: the caves sit closer, so a tunnel often runs over another opening: look further down for its floor,
	# but never down into a cave)
	var hit := _march(maker, start, Vector3.DOWN, float(sg.r) + (8.0 if maker.made_layout >= 20 else 3.0))
	if hit == Vector3.INF or normal_at(maker, hit).y < 0.8:
		return {}
	if maker.made_layout >= 20 and CaveLife.in_cave(maker, hit):
		return {}
	if maker.sdf_at(hit + Vector3.UP * 1.0) <= 0.4 or not _solid_ground(maker, hit) or not _spaced_grid(near, hit):
		return {}
	if maker.sdf_at(hit - Vector3.UP * 0.8) >= 0.0 or maker.is_reserved(hit, 2.0) or maker.in_mineshaft(hit, 1.0) or maker.on_bridge(hit, 2.0) or maker.on_trail(hit, 1.0):
		return {}
	# room to walk past: open air on the other side of the tunnel, 1.6 m over, at chest height
	if maker.sdf_at(hit - side * 1.6 + Vector3.UP * 1.0) <= 0.4:
		return {}
	var length := 1.2 + 0.7 * fposmod(hit.x * 7.3 + hit.z * 3.1, 1.0)
	return {id = -1, pos = hit, normal = Vector3.UP, kind = ROOT, color = KINDS[ROOT].color, scale = 1.0,
		spin = rng.randf_range(0, TAU), length = length, chops = KINDS[ROOT].get("chops", 1), extra = true}


## F566 (owner, Nov 21: "a lot more roots in the tunnels: I went through a tunnel and found none"): every walking
## tunnel gets its own roots, about one per TUNNEL_ROOT_EVERY metres walked, on top of the ones above (353 → 862
## in seed 42: about 2.5 times the wood roots).
## Added last, with their own dice, so every older spot keeps its id. Same keep-outs as everything else: never on
## built ground or paths, an old place's treasure, a bridge, or inside a Root Tree.
const TUNNEL_ROOT_EVERY := 14.0
const TUNNEL_ROOT_EVERY_V20 := 9.0  ## layout 20 (Nov 29): its short-step tunnels lose many tries, so it aims closer to keep the old feel


static func _add_tunnel_roots(maker: CaveMaker, spots: Array[Dictionary], taken: Array, trees: Array) -> void:
	if maker.made_layout < 13:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 5661
	var near := {}
	for s in spots:
		if not s.get("hidden", false):
			_grid_put(near, s.pos)
	var crystals := spots.filter(func(c: Dictionary) -> bool: return String(c.kind).begins_with("crystal") and not c.get("hidden", false))
	var every := TUNNEL_ROOT_EVERY if maker.made_layout < 20 else TUNNEL_ROOT_EVERY_V20
	var carry := every * 0.5  # (walked tunnel since the last root: the first comes half-way in)
	var owed := 0  # (layout 20: roots that found no spot yet, tried again on the next pieces: its tunnels come in many short steps)
	for sg in _root_tunnels(maker):
		carry += (sg.b as Vector3).distance_to(sg.a)
		while carry >= every:
			carry -= every
			if maker.made_layout < 20:
				_try_tunnel_root(maker, rng, sg, near, taken, trees, crystals, 6, spots)
			else:
				owed = mini(owed + 1, 3)
		while owed > 0 and _try_tunnel_root(maker, rng, sg, near, taken, trees, crystals, 10, spots):
			owed -= 1


## Up to `tries` tries for one more root along tunnel `sg`; true if one was added.
static func _try_tunnel_root(maker: CaveMaker, rng: RandomNumberGenerator, sg: Dictionary, near: Dictionary, taken: Array,
		trees: Array, crystals: Array, tries: int, spots: Array[Dictionary]) -> bool:
	for i in tries:
		var r := _tunnel_root(maker, rng, sg, near)
		if r.is_empty() or _in_kept_clear(r.pos, taken, trees) 				or crystals.any(func(c: Dictionary) -> bool: return (c.pos as Vector3).distance_to(r.pos) < 0.6 + 0.6 * float(c.get("scale", 1.0))):
			continue  # (and never growing over a crystal, owner Nov 19)
		spots.append(r)
		_grid_put(near, r.pos)
		return true
	return false


static func _in_kept_clear(p: Vector3, taken: Array, trees: Array) -> bool:
	for z in taken:
		if p.distance_to(z.pos) < float(z.r) + 0.5:
			return true
	for t in trees:
		if p.y > (t.bottom as Vector3).y - 1.0 and p.y < (t.top as Vector3).y + 1.0 and Vector2(p.x - t.top.x, p.z - t.top.z).length() < float(t.width) * 0.5 + 0.8:
			return true
	return false


## The first cavern always has a dripping stalactite, so you learn early how to get water (owner F140).
## Hung from the ceiling over open floor, a few metres from the middle.
static func _add_first_drip(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	var first: Dictionary = {}
	for room in maker.rooms:
		if room.get("kind", "") == "spawn":
			first = room
	if first.is_empty():
		return
	var c: Vector3 = first.center
	for s in spots:
		if s.kind == DRIP and s.pos.distance_to(c) < maxf(first.radii.x, first.radii.z):
			return  # it already has one
	# (layout 4's first cavern is huge with a high dome: try further out toward its walls too, where the ceiling is low
	# enough for a bucket under it to catch the drops: Drip Buckets fill from up to 15 m below)
	var rings := [0.35, 0.6, 0.75, 0.85, 0.92] if maker.huge_first() else [0.35]
	for frac in rings:
		for k in 8:
			var a := k * TAU / 8.0
			var r := minf(first.radii.x, first.radii.z) * float(frac)
			var fl := maker.find_floor(c.x + cos(a) * r, c.z + sin(a) * r, c.y)
			if maker.sdf_at(fl + Vector3.UP * 1.0) <= 0.0:
				continue
			var top := _march(maker, fl + Vector3.UP * 1.0, Vector3.UP, 20.0)
			if top == Vector3.INF or (maker.huge_first() and top.y - fl.y > 14.0):
				continue
			_add_spot(spots, top, Vector3.DOWN, DRIP, 1.0, 0.0, 0.0)
			return


## The starting room: roots to pull, glowing mushrooms, and the crystals you see through the peephole.
static func _add_start_spots(maker: CaveMaker, spots: Array[Dictionary]) -> void:
	var st := maker.start
	if st.is_empty():
		return
	for p in st.roots:  # small roots sticking out of the floor (owner, Nov 16: roots grow out of the ground)
		var fl := _march(maker, p, Vector3.DOWN, 8.0)
		if fl == Vector3.INF:
			continue
		_add_spot(spots, fl, Vector3.UP, ROOT_DANGLE, 1.0, fposmod(p.x * 3.7 + p.z * 1.3, TAU), 0.55)
	for p in st.caps:
		var fl := _march(maker, p + Vector3.UP * 1.0, Vector3.DOWN, 4.0)
		if fl != Vector3.INF:
			_add_spot(spots, fl, Vector3.UP, MUSHROOM, 1.1, 0.0, 0.0)
	var a0: Vector3 = st.tunnel[0].a
	var u: Vector3 = st.dir
	for gp in st.tunnel_glow:
		var p: Vector3 = gp
		var axis: Vector3 = a0 + u * (p - a0).dot(u)
		var out: Vector3 = p - axis
		var dir := out.normalized() if out.length() > 0.1 else Vector3.UP
		var hit := _march(maker, axis, dir, 6.0)
		if hit != Vector3.INF:
			_add_spot(spots, hit, normal_at(maker, hit), CRYSTAL, 1.8, 0.0, 0.0)
			spots[-1].keep = true  # (the glow you see through the peephole: never thinned under the stars, F1129)


static func _spaced(spots: Array[Dictionary], p: Vector3) -> bool:
	for s in spots:
		if s.pos.distance_to(p) < MIN_SPACING:
			return false
	return true


## The spacing grid: same answer as checking every spot (boxes as wide as the spacing, so the 27 boxes round a point
## hold every spot that could be too close), but only looks at a few spots instead of thousands.
static func _grid_put(near: Dictionary, p: Vector3) -> void:
	var c := Vector3i((p / MIN_SPACING).floor())
	if not near.has(c):
		near[c] = []  # a plain Array: a PackedVector3Array taken out of a Dictionary is a copy, so appending to it is lost
	(near[c] as Array).append(p)


static func _spaced_grid(near: Dictionary, p: Vector3) -> bool:
	var c := Vector3i((p / MIN_SPACING).floor())
	for x in range(-1, 2):
		for y in range(-1, 2):
			for z in range(-1, 2):
				var k := c + Vector3i(x, y, z)
				if near.has(k):
					for q: Vector3 in near[k]:
						if q.distance_to(p) < MIN_SPACING:
							return false
	return true


static func _add_spot(spots: Array[Dictionary], pos: Vector3, n: Vector3, kind: String, scale: float, spin: float, length: float) -> void:
	spots.append({id = -1, pos = pos, normal = n, kind = kind, color = KINDS[kind].color,
		scale = 1.0 if kind in TALL else scale, spin = spin, length = length, chops = KINDS[kind].get("chops", 1)})


static func _random_dir(rng: RandomNumberGenerator) -> Vector3:
	var v := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
	return v.normalized() if v.length() > 0.01 else Vector3.UP


static func _try_add(maker: CaveMaker, rng: RandomNumberGenerator, spots: Array[Dictionary], near: Dictionary, start: Vector3, dir: Vector3, max_dist: float, biome: String) -> void:
	if maker.sdf_at(start) <= 0.0:
		return
	var hit := _march(maker, start, dir, max_dist)
	if hit == Vector3.INF:
		return
	if not _spaced_grid(near, hit):
		return
	var n := normal_at(maker, hit)
	var kind := _pick_kind(n, rng) if biome == "mossy" else _pick_fungal(n, rng)
	if kind == ROOT and (maker.sdf_at(hit + Vector3.UP * 1.0) <= 0.4 or not _solid_ground(maker, hit)):
		kind = MUSHROOM  # no room above, or no solid ground for the root's ends to dive into
	var length := 0.0
	if kind == ROOT:
		# Roots break out of the floor (owner, Nov 16), standing straight up; `length` = how big (about its height).
		# Sized from the spot itself, not the dice, so the spots after it keep their places.
		n = Vector3.UP
		length = 1.2 + 0.7 * fposmod(hit.x * 7.3 + hit.z * 3.1, 1.0)
	elif kind == GIANT:
		# Giant mushrooms stand straight up, 3-6 m tall, never touching the ceiling.
		n = Vector3.UP
		var above := _march(maker, hit + Vector3.UP * 0.5, Vector3.UP, 12.0)
		var room := hit.distance_to(above) if above != Vector3.INF else 12.0
		length = minf(rng.randf_range(3.0, 6.0), room - 1.2)
		if length < 2.5:
			kind = "spore_truffle"
			length = 0.0
	var scale := rng.randf_range(0.7, 1.3) * (1.8 if kind.begins_with("crystal") else size_boost(hit))
	if kind in TALL:
		scale = 1.0  # stretched by `length` instead
	if maker.sdf_at(hit - n * 0.8) >= 0.0 or maker.sdf_at(hit + n * 0.8) <= 0.0:
		return  # on the edge of a rock slab or block: no solid rock behind it, or rock in front (F109)
	_grid_put(near, hit)
	spots.append({id = -1, pos = hit, normal = n, kind = kind, color = KINDS[kind].color, scale = scale,
		spin = rng.randf_range(0, TAU), length = length, chops = KINDS[kind].get("chops", 1)})


## Ground things are sometimes bigger, never smaller (owner F218: "sometimes bigger, sometimes a lot bigger"):
## about 2 in 3 stay as they are, 1 in 4 grow by 1.25-1.7x, 1 in 12 by 1.9-3.2x. Worked out from the spot's position,
## not from the dice, so every computer gets the same and nothing else in the cave moves. Used by the little
## mushrooms here, pebbles and rocks (Clutter), and ferns, grass, small roots, gravel, tiny mushrooms (CaveLife).
static func size_boost(p: Vector3) -> float:
	var h := hash(Vector3i((p * 20.0).round()))
	var r := float(posmod(h, 10007)) / 10007.0
	var t := float(posmod(h >> 14, 997)) / 997.0
	if r < 0.67:
		return 1.0
	if r < 0.92:
		return lerpf(1.25, 1.7, t)
	return lerpf(1.9, 3.2, t)


## Rock under the middle and all round (a root is ~1.6 m wide and turns any way): no ends hanging in the air.
static func _solid_ground(maker: CaveMaker, p: Vector3) -> bool:
	for o in [Vector3(0, -0.5, 0), Vector3(0.8, -0.3, 0), Vector3(-0.8, -0.3, 0), Vector3(0, -0.3, 0.8), Vector3(0, -0.3, -0.8)]:
		if maker.sdf_at(p + o) >= 0.0:
			return false
	return true


static func _pick_kind(n: Vector3, rng: RandomNumberGenerator) -> String:
	var r := rng.randf()
	if n.y > 0.65:  # floor
		# Lots more fiber on the floor (owner F175): 40% of floor plants, was 22%.
		if r < 0.18: return ROOT  # roots break out of the ground (owner, Nov 16; they used to hang from the ceiling)
		if r < 0.32: return "glowcap"
		if r < 0.43: return "hollowcap"
		if r < 0.52: return "bellcap"
		if r < 0.92: return "fiber"
		return "firecap"
	if n.y < -0.55 and r < 0.1:  # ceiling
		return DRIP
	return "crystal_green" if r > 0.88 else CRYSTAL


## Jungle choices. Wood comes from giant mushrooms on the floor instead of roots.
static func _pick_fungal(n: Vector3, rng: RandomNumberGenerator) -> String:
	var r := rng.randf()
	if n.y > 0.65:  # floor
		if r < 0.22: return GIANT
		if r < 0.45: return "spore_truffle"
		if r < 0.58: return "bellcap"
		if r < 0.78: return "fiber"
		if r < 0.88: return "ember_morel"
		return "hollowcap"
	if n.y < -0.55 and r < 0.15:
		return DRIP
	if r < 0.3:
		return "crystal_amber"
	return "crystal_green" if r > 0.9 else CRYSTAL


## Sphere tracing: jump forward by the distance to the nearest wall until we touch it.
static func _march(maker: CaveMaker, start: Vector3, dir: Vector3, max_dist: float) -> Vector3:
	var t := 0.0
	var p := start
	while t < max_dist:
		p = start + dir * t
		var d := maker.sdf_at(p)
		if d < 0.05:
			return p
		t += maxf((d - maker.march_slack()) * 0.8, 0.2)  # rock slab edges can be nearer than d (F109)
	return Vector3.INF


## Points away from the rock, into the air.
static func normal_at(maker: CaveMaker, p: Vector3) -> Vector3:
	const E := 0.4
	var g := Vector3(
		maker.sdf_at(p + Vector3(E, 0, 0)) - maker.sdf_at(p - Vector3(E, 0, 0)),
		maker.sdf_at(p + Vector3(0, E, 0)) - maker.sdf_at(p - Vector3(0, E, 0)),
		maker.sdf_at(p + Vector3(0, 0, E)) - maker.sdf_at(p - Vector3(0, 0, E)))
	return g.normalized() if g.length() > 0.0001 else Vector3.UP


const NO_FLOOR := 30.0  ## a drip over a bottomless pit: its drops fall this far, then are gone
const DRIP_TIP := 0.91  ## how far below the ceiling a drip's tip hangs (glow_field: (1.15-0.14)*0.9)


## Metres from a drip's tip down to the floor under it (where its drops land and a Drip Bucket goes).
static func drip_fall(maker: CaveMaker, ceiling: Vector3) -> float:
	var tip := ceiling + Vector3.DOWN * DRIP_TIP
	var fl := _march(maker, tip + Vector3.DOWN * 0.1, Vector3.DOWN, 80.0)
	return clampf(tip.y - fl.y, 0.3, 80.0) if fl != Vector3.INF else NO_FLOOR


## Is a drip dripping onto p (for Drip Buckets)? Close sideways, above p, and its drops fall down as far as p.
## F884 (owner, Nov 25: "right under the drips, it says no drips here"): it used to count only drips less than
## 15 m up, but in tall caves they hang higher (about 1 in 8). Now each drip's own fall to the floor counts.
static func drip_near(spots: Array, p: Vector3) -> bool:
	for s in spots:
		if s.kind != DRIP or s.get("hidden", false):
			continue
		if Vector2(s.pos.x - p.x, s.pos.z - p.z).length() > DRIP_REACH or s.pos.y <= p.y:
			continue
		if s.pos.y - DRIP_TIP - float(s.get("fall", NO_FLOOR)) - 2.0 < p.y:
			return true
	return false


## Drip spots that could drip onto p: a tall box straight above it (drips hang up to 80 m up).
static func drips_above(glow: GlowField, p: Vector3) -> Array:
	var out := []
	for k in 9:
		for s in glow.spots_near(p + Vector3.UP * (2.0 + k * 9.0), 6.0):
			if s.kind == DRIP and not out.has(s):
				out.append(s)
	return out


static func is_plant(kind: String) -> bool:
	return KINDS.get(kind, {}).get("tool", "") == "hand"
