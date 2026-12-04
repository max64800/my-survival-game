class_name RootPillars
extends Node3D
## Root Trees (owner, Nov 18: "this is a perfect way to get trees... enormous roots"; plan: docs/design/root-trees-plan.md).
## Ancient Trunks from floor to ceiling (tools/asset_forge/builds/cave_rootpillar.py: rtree_b1-b3): 3 in the first
## cave, 1-2 in every other big cave. Every hit gives wood (axe 2, pickaxe 1) until CHOPS are taken; chunks of wood
## burst off at 10 and 20; on the last chop it cracks: the top pulls back into the ceiling (the crown stays there), the
## bottom crumbles to a stump, and it drops 1-2 Root Seeds. A seed planted with the Mason's Shovel grows: a seedling,
## after 30 minutes a sprout, after 30 more a full Root Tree up to the ceiling, each step only while nobody looks at it.
## The host keeps the counts (GameAuthority.pillar_chops, .planted); this node shows them.

const MODELS := ["res://assets/models/cave/rtree_b1.glb", "res://assets/models/cave/rtree_b2.glb", "res://assets/models/cave/rtree_b3.glb"]
const STUMP := "res://assets/models/cave/rtree_stump.glb"
const CROWN := "res://assets/models/cave/rtree_crown.glb"
const SEED_MODEL := "res://assets/models/items/root_seed.glb"
const CHOPS := 30  ## wood a Root Tree gives before it cracks
const STAGE_CHOPS := [10, 20]  ## chunks of wood burst off here
const GROW_TIME := 3600.0  ## seconds from planting to a full tree (a sprout halfway)
const PLANTED_ID := 10000  ## planted trees' ids start here
## A broken tree grows back from both ends (owner, Nov 18): the stump grows up and the ceiling crown grows down, a step
## every 15 minutes, and after 45 they meet in the middle: a full tree again.
const REGROW_TIME := 2700.0
const REGROW_STRETCH := {"regrow1": 1.35, "regrow2": 1.75}  ## how far the stump and crown reach (x their broken size): the gap between them is 50% of the height broken, 33% at step 1, 13% at step 2
const WOOD := Color(0.42, 0.28, 0.17)

var _trees := {}  ## id -> {top, bottom, width, model, spin, body, used, stage, want_stage}
var _cam_check := 0.0


func build(maker: CaveMaker) -> void:
	var list := plan(maker)
	for i in list.size():
		_add_tree(i, list[i], "tree")


## [{top, bottom, width, model, spin}] for this cave: 3 in the first cave, 1-2 in every other big one, then the small
## ones (F1143: {small, dungeon}). Worked out once per cave (the water, clutter and crystals all ask for it).
static var _memo := {}
static var _memo_lock := Mutex.new()


static func plan(maker: CaveMaker) -> Array[Dictionary]:
	var key := "%d/%d/%d" % [maker.get_instance_id(), maker.seed, maker.made_layout]
	_memo_lock.lock()
	var had: Variant = _memo.get(key)
	_memo_lock.unlock()
	if had != null:
		return (had as Array[Dictionary]).duplicate(true)
	var made := _plan_fresh(maker)
	_memo_lock.lock()
	if _memo.size() > 4:
		_memo.clear()
	_memo[key] = made
	_memo_lock.unlock()
	return made.duplicate(true)


static func _plan_fresh(maker: CaveMaker) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 9401
	for ri in maker.rooms.size():
		var room: Dictionary = maker.rooms[ri]
		var want := 3 if ri == 0 else rng.randi_range(1, 2)
		if not room.big or room.get("sealed", false):
			continue
		var c: Vector3 = room.center
		var r: Vector3 = room.radii
		var placed := 0
		# The first cave tries much harder and further out (owner F405, Nov 19: "the starting cave has no big tree, it
		# needs at least 2"): 40 tries often found only 1 spot clear of the tower, the stone columns and the paths.
		for attempt in (800 if ri == 0 else 40):
			if placed >= want:
				break
			var a := rng.randf_range(0.0, TAU)
			var d := rng.randf_range(0.15, 0.95 if ri == 0 else 0.7)
			var at := Vector3(c.x + cos(a) * r.x * d, c.y, c.z + sin(a) * r.z * d)
			var width := rng.randf_range(4.5, 7.0)
			var spin := rng.randf_range(0.0, TAU)
			var model := rng.randi_range(0, MODELS.size() - 1)
			if maker.sdf_at(at) <= 0.5:
				continue
			var top := GlowPlacer._march(maker, at, Vector3.UP, 20.0)
			var bottom := GlowPlacer._march(maker, at, Vector3.DOWN, 20.0)
			if top == Vector3.INF or bottom == Vector3.INF:
				continue
			width = maxf(width, (top.y - bottom.y) * 0.9)  # tall ones stay massive, not stretched thin (in-game look: still thin at 0.6)
			for _i in 3:  # (F948; felt again from the new foot: a lower start can reach under an overhang)
				var low := _lowest_foot(maker, bottom, width)
				if low == Vector3.INF or low.y > bottom.y - 0.05:
					bottom = low if low == Vector3.INF else bottom
					break
				bottom = low
			if bottom == Vector3.INF:
				continue
			var h := top.y - bottom.y
			if h < 5.0 or h > 22.0:  # (up to 22 m: the first cave's ceiling is high; owner saw no trees there)
				continue
			if maker.on_bridge(top, 2.0) or maker.on_bridge(bottom, 2.0):
				continue  # up to a real ceiling, never into a bridge (and not standing on one)
			if not _clear(maker, at, width * 0.45, out):
				continue
			if maker.on_trail(bottom, width * 0.45 + 2.0):
				continue  # (its foot, not its middle: never on the old path)
			out.append({top = top + Vector3.UP * 0.3, bottom = bottom - Vector3.UP * 0.3, width = width, model = model, spin = spin})
			placed += 1
	# (after the big ones, with their own dice: the big trees' ids, and so every save's chop counts, stay the same)
	out.append_array(_plan_small(maker, out))
	out.append_array(_plan_dungeon_small(maker, out))
	return out


# ---------------------------------------------------------------- small Root Trees (F1143)

## F1143 (owner, Dec 4: "smaller versions of the big trees in other caves and dungeons"): about half-size Root Trees
## where the ceiling is low (3-5 m), so they keep the big ones' stocky shape. Rare: 1 (sometimes 2) in some caves, and in
## some dungeon halls. They chop like the big ones but give half the wood (SMALL_CHOPS), crack, drop seeds and regrow.
const SMALL_CHOPS := 15
const SMALL_H := Vector2(3.0, 5.2)  ## floor to ceiling
const SMALL_WIDTH := Vector2(3.0, 4.4)  ## (the big ones are 4.5-7 m)
const SMALL_SHAPE := 1.05  ## width = height x this: squatter than the big ones (0.9), at 0.72 they read as posts
const SMALL_CAVE_CHANCE := 0.35  ## of a cave getting any
const SMALL_DUNGEON_CHANCE := 0.6  ## of a dungeon getting any
const HALL_WIDTH := 3.6  ## the slimmest a hall's tree gets (at 3.1 it read as a wooden pillar, owner Dec 4)
## No trees in the forges (molten metal and fire everywhere).
const SMALL_DUNGEON_SKIP := ["emberdeep", "hammerfall", "cinderhold"]
## Plain floor tiles laid as props: walked on, not in the way.
const FLOOR_PROPS := ["dungeon/floor_old.glb", "dungeon/floor_grooved.glb"]


static func _small_width(h: float, rng: RandomNumberGenerator) -> float:
	return clampf(h * SMALL_SHAPE * rng.randf_range(0.92, 1.08), SMALL_WIDTH.x, SMALL_WIDTH.y)


## Not in a wall: the trunk's middle is open air all round (the roots may go into rock, the trunk may not).
static func _trunk_free(maker: CaveMaker, bottom: Vector3, top: Vector3, width: float) -> bool:
	for k in [0.3, 0.5, 0.7]:
		var c := bottom.lerp(top, k)
		for i in 8:
			var a := TAU * i / 8.0
			if maker.sdf_at(c + Vector3(cos(a), 0.0, sin(a)) * width * 0.28) <= 0.1:
				return false
	return true


## Small trees in the caves: never the first cave (it has its 3 big ones), only where the ceiling is low.
static func _plan_small(maker: CaveMaker, taken: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 9467
	for ri in range(1, maker.rooms.size()):
		var room: Dictionary = maker.rooms[ri]
		var roll := rng.randf()  # (always rolled, so one cave's change never moves the others' trees)
		var want := 2 if room.big and rng.randf() < 0.35 else 1
		if room.get("sealed", false) or roll > SMALL_CAVE_CHANCE:
			continue
		var c: Vector3 = room.center
		var r: Vector3 = room.radii
		var placed := 0
		for attempt in 60:
			if placed >= want:
				break
			var a := rng.randf_range(0.0, TAU)
			var d := rng.randf_range(0.2, 0.92)
			var spin := rng.randf_range(0.0, TAU)
			var model := rng.randi_range(0, MODELS.size() - 1)
			var at := Vector3(c.x + cos(a) * r.x * d, c.y, c.z + sin(a) * r.z * d)
			if maker.sdf_at(at) <= 0.5:
				continue
			var top := GlowPlacer._march(maker, at, Vector3.UP, 12.0)
			var bottom := GlowPlacer._march(maker, at, Vector3.DOWN, 12.0)
			if top == Vector3.INF or bottom == Vector3.INF or top.y - bottom.y > SMALL_H.y + 1.0:
				continue
			var width := _small_width(top.y - bottom.y, rng)
			for _i in 3:
				var low := _lowest_foot(maker, bottom, width)
				if low == Vector3.INF or low.y > bottom.y - 0.05:
					bottom = low if low == Vector3.INF else bottom
					break
				bottom = low
			if bottom == Vector3.INF:
				continue
			var h := top.y - bottom.y
			if h < SMALL_H.x or h > SMALL_H.y:
				continue
			if maker.on_bridge(top, 2.0) or maker.on_bridge(bottom, 2.0) or not _trunk_free(maker, bottom, top, width):
				continue
			var near: Array[Dictionary] = taken + out
			if not _clear(maker, at, width * 0.45, near) or maker.on_trail(bottom, width * 0.45 + 2.0):
				continue
			out.append({top = top + Vector3.UP * 0.3, bottom = bottom - Vector3.UP * 0.3, width = width, model = model, spin = spin, small = true})
			placed += 1
	return out


## Small trees in dungeon halls (roots broke through the old stone): a hall 4-5 m high, at least 8 m across, the tree
## clear of its walls, its doorways and the walk between them, and of every prop, chest, light and creature.
static func _plan_dungeon_small(maker: CaveMaker, taken: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 9473
	for d: Dictionary in maker.dungeons:
		var roll := rng.randf()
		if String(d.id) in SMALL_DUNGEON_SKIP or roll > SMALL_DUNGEON_CHANCE:
			continue
		var bp := DungeonBuild.load_plan(String(d.id))
		if bp.is_empty():
			continue
		var want := 2 if rng.randf() < 0.3 else 1
		var halls: Array = []
		for s in d.map.spaces:
			if float(s[6]) >= 4.0 and float(s[6]) <= SMALL_H.y and float(s[3]) - float(s[1]) >= 8.0 and float(s[4]) - float(s[2]) >= 8.0:
				halls.append(s)
		for i in range(halls.size() - 1, 0, -1):  # (shuffled with our own dice)
			var j := rng.randi_range(0, i)
			var tmp = halls[i]
			halls[i] = halls[j]
			halls[j] = tmp
		var placed := 0
		for s in halls:
			if placed >= want:
				break
			var spot := _dungeon_spot(maker, d, bp, s, rng, taken + out)
			if not spot.is_empty():
				out.append(spot)
				placed += 1
	return out


## Everything in a dungeon hall a tree must keep clear of, in the map's own metres: [Vector3 (x, z, extra room)].
## Only what is in the hall itself: its own floor and ceiling tiles don't count, nor rooms above or below it.
## Small junk (bones, candles, urns) may lie by the root tips; furniture, walls, chests and lights keep further away.
static func _dungeon_blocks(bp: Dictionary, s: Array) -> Array:
	var out := []
	var fy := float(s[5])
	var hi := fy + float(s[6])
	var inside := func(y: float, tile: bool) -> bool:
		if y < fy - 0.5 or y > hi - 0.3:
			return false  # (another level)
		return not tile or (y > fy + 0.5 and y < hi - 1.3)  # (its floor and ceiling tiles; a tile between: a ledge)
	for p in bp.get("pieces", []):
		if inside.call(float(p.pos[1]), String(p.id) == "floor"):
			out.append(Vector3(float(p.pos[0]), float(p.pos[2]), 0.9))
	for p in bp.get("props", []):
		var model := String(p.model)
		if inside.call(float(p.pos[1]), model in FLOOR_PROPS):
			var junk := model.begins_with("dungeon/junk_") or model.begins_with("treasure/tr_candle")
			out.append(Vector3(float(p.pos[0]), float(p.pos[2]), 0.2 if junk else 0.9))
	for p in bp.get("chests", []):
		if inside.call(float(p.pos[1]), false):
			out.append(Vector3(float(p.pos[0]), float(p.pos[2]), 1.2))
	for p in bp.get("creatures", []):
		if inside.call(float(p.pos[1]), false):
			out.append(Vector3(float(p.pos[0]), float(p.pos[2]), 0.5))  # (where one waits)
	for l in bp.get("lights", []):
		if inside.call(float(l[1]), false):
			out.append(Vector3(float(l[0]), float(l[2]), 0.9))
	return out


## The doorways of hall `s`: the middles of where the other spaces touch it, in the map's own metres.
static func _dungeon_doors(d: Dictionary, s: Array) -> Array:
	var out := []
	var mn := Vector2(float(s[1]), float(s[2]))
	var mx := Vector2(float(s[3]), float(s[4]))
	for o in d.map.spaces:
		if o == s:
			continue
		var lo := Vector2(maxf(mn.x, float(o[1])), maxf(mn.y, float(o[2])))
		var hi := Vector2(minf(mx.x, float(o[3])), minf(mx.y, float(o[4])))
		if lo.x <= hi.x + 0.01 and lo.y <= hi.y + 0.01:
			out.append((lo + hi) * 0.5)
	return out


static func _dungeon_spot(maker: CaveMaker, d: Dictionary, bp: Dictionary, s: Array, rng: RandomNumberGenerator, near: Array[Dictionary]) -> Dictionary:
	var box := Rect2(Vector2(float(s[1]), float(s[2])), Vector2(float(s[3]) - float(s[1]), float(s[4]) - float(s[2]))).grow(SMALL_WIDTH.y)
	var blocks := _dungeon_blocks(bp, s).filter(func(b: Vector3) -> bool: return box.has_point(Vector2(b.x, b.y)))  # (only this hall's)
	var doors := _dungeon_doors(d, s)
	var fy := float(s[5])
	for attempt in 40:
		# (indoors the big ones' shape; where that doesn't fit, a little slimmer each try, but never under HALL_WIDTH:
		# slimmer ones read as a wooden pillar, owner Dec 4)
		var width := lerpf(maxf(minf(_small_width(float(s[6]), rng), float(s[6]) * 0.9), HALL_WIDTH), HALL_WIDTH, attempt / 39.0)
		var feet := width * FOOT_RADIUS  # (the walk past it only has to miss its root feet, not its whole spread)
		var spin := rng.randf_range(0.0, TAU)
		var model := rng.randi_range(0, MODELS.size() - 1)
		var edge := width * 0.5 + 0.8
		if float(s[3]) - float(s[1]) < edge * 2.0 or float(s[4]) - float(s[2]) < edge * 2.0:
			return {}
		var q := Vector2(rng.randf_range(float(s[1]) + edge, float(s[3]) - edge), rng.randf_range(float(s[2]) + edge, float(s[4]) - edge))
		var ok := true
		for b: Vector3 in blocks:
			if Vector2(b.x, b.y).distance_to(q) < width * 0.5 + b.z:
				ok = false
				break
		for i in doors.size():
			if not ok:
				break
			if (doors[i] as Vector2).distance_to(q) < feet + 2.0:
				ok = false
			for j in range(i + 1, doors.size()):  # (the walk from door to door)
				var cp := Geometry2D.get_closest_point_to_segment(q, doors[i], doors[j])
				if cp.distance_to(q) < feet + 1.0:
					ok = false
					break
		if not ok:
			continue
		var at := DungeonMap.to_world(d, Vector3(q.x, fy + 1.5, q.y))
		if DungeonMap.space_at(d, at) != String(s[0]):
			continue  # (inside another space that overlaps this one)
		var top := GlowPlacer._march(maker, at, Vector3.UP, 8.0)
		var bottom := GlowPlacer._march(maker, at, Vector3.DOWN, 4.0)
		if top == Vector3.INF or bottom == Vector3.INF:
			continue
		var h := top.y - bottom.y
		if h < SMALL_H.x or h > SMALL_H.y + 0.3 or not _trunk_free(maker, bottom, top, width):
			continue
		var clash := false
		for p in near:
			if Vector2(p.top.x - at.x, p.top.z - at.z).length() < width + float(p.width) + 4.0:
				clash = true
		if clash:
			continue
		return {top = top + Vector3.UP * 0.3, bottom = bottom - Vector3.UP * 0.3, width = width, model = model, spin = spin, small = true, dungeon = String(d.id)}
	return {}


## How much wood tree `id` gives before it cracks (the small ones half).
func chops_of(id: int) -> int:
	return SMALL_CHOPS if bool(_trees.get(id, {}).get("small", false)) else CHOPS


## F948 (owner, Nov 28: "a floating tree", its roots ended well above the ground): the foot was the floor under the
## trunk's middle only, so on sloping floor the wide roots hung in the air on the low side. Now the floor is felt in two
## rings round the trunk too and the foot goes to the lowest of them (the roots sink into the high side, like real
## roots). Near the trunk a drop deeper than FOOT_MAX_DROP is a ledge edge: no tree there. Out at the root tips
## (the models' roots reach half the width out) a deeper drop is a cliff beside it: ignored.
const FOOT_RING := 12
const FOOT_RADIUS := 0.4   ## x the tree's width: the outer ring (the inner one is half as far out)
const FOOT_MAX_DROP := 4.0


## The foot: the lowest floor in the rings, or Vector3.INF on a ledge edge.
static func _lowest_foot(maker: CaveMaker, bottom: Vector3, width: float) -> Vector3:
	var low := bottom
	var misses := 0  # (one or two inner points over a gap is a crack, not a ledge)
	for r in [FOOT_RADIUS * 0.5, FOOT_RADIUS]:
		for i in FOOT_RING:
			var a := TAU * i / FOOT_RING
			var p := Vector3(bottom.x + cos(a) * width * r, bottom.y + 3.0, bottom.z + sin(a) * width * r)
			if maker.sdf_at(p) <= 0.05:
				continue  # rock there: the roots go into it
			var f := GlowPlacer._march(maker, p, Vector3.DOWN, 3.0 + FOOT_MAX_DROP)
			if f == Vector3.INF:
				if r < FOOT_RADIUS:
					misses += 1
					if misses > FOOT_RING / 6:
						return Vector3.INF  # a ledge edge right by the trunk: no tree here
				continue
			low.y = minf(low.y, f.y)
	return low


## The placement rule: not on kept-clear ground, a bridge, a stone column, a place, a path or another tree.
static func _clear(maker: CaveMaker, at: Vector3, foot: float, out: Array[Dictionary]) -> bool:
	if maker.is_reserved(at, foot + 2.0) or maker.in_mineshaft(at, foot + 1.0) or maker._in_column(at, foot + 2.0) or maker.on_trail(at, foot + 2.0):
		return false
	for q in maker.pois:
		if Vector2(q.pos.x - at.x, q.pos.z - at.z).length() < foot + 4.0:
			return false
	for p in out:
		if Vector2(p.top.x - at.x, p.top.z - at.z).length() < foot * 2.0 + 6.0:
			return false
	for sg: Dictionary in maker.segments:
		if sg.get("ramp", false) or sg.get("ledge", false):
			var cp := Geometry3D.get_closest_point_to_segment(at, sg.a, sg.b)
			if Vector2(cp.x - at.x, cp.z - at.z).length() < foot + float(sg.r) + 1.0:
				return false
	return true


func _add_tree(id: int, p: Dictionary, stage: String) -> void:
	var t := p.duplicate()
	t.used = 0
	t.stage = ""
	t.want_stage = stage
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER  # you bump into it and aim at it, like the rock
	body.collision_mask = 0
	body.set_meta("root_pillar", id)
	add_child(body)
	body.global_position = t.top
	t.body = body
	_trees[id] = t
	_show(id, stage)


## Swap what tree `id` looks like: "seed", "sprout", "tree", "broken".
func _show(id: int, stage: String) -> void:
	var t: Dictionary = _trees[id]
	if t.stage == stage:
		return
	t.stage = stage
	var body: StaticBody3D = t.body
	for c in body.get_children():
		c.queue_free()
	var top: Vector3 = t.top
	var h: float = top.y - (t.bottom as Vector3).y
	var flip := Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, t.spin)
	match stage:
		"tree", "broken", "regrow1", "regrow2":
			var paths: Array = [MODELS[t.model]] if stage == "tree" else [STUMP, CROWN]
			var k: float = REGROW_STRETCH.get(stage, 1.0)
			for path in paths:
				var scene := load(path) as PackedScene
				if scene:
					var m := scene.instantiate() as Node3D
					m.basis = flip * Basis.from_scale(Vector3(t.width, h * k, t.width))
					if path == STUMP:
						m.position = Vector3.UP * h * (k - 1.0)  # the stump grows up from the floor (the crown down from the ceiling)
					body.add_child(m)
					_add_skin(body, m)  # solid all the way round its bark (owner, Nov 18: "I can walk fully inside")
		"seed", "sprout":
			# planted: a seed in a little mound, then a waist-high young tree (the same tree, small, standing on the floor)
			var bottom: Vector3 = t.bottom
			if stage == "seed":
				var s := load(SEED_MODEL) as PackedScene
				if s:
					var m := s.instantiate() as Node3D
					m.scale = Vector3.ONE * 3.0
					body.add_child(m)
					m.global_position = bottom + Vector3.UP * 0.25
			else:
				var scene := load(MODELS[t.model]) as PackedScene
				if scene:
					var m := scene.instantiate() as Node3D
					var sh := 1.3
					m.basis = flip * Basis.from_scale(Vector3(1.1, sh, 1.1))
					body.add_child(m)
					m.global_position = bottom + Vector3.UP * (sh + 0.3)


## The tree's own shape as its collision: every bark face is solid, so you walk round the trunk and over its feet.
static func _add_skin(body: StaticBody3D, m: Node3D) -> void:
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var xf := m.transform * mi.transform
		var faces := mi.mesh.get_faces()
		for i in faces.size():
			faces[i] = xf * faces[i]
		var skin := ConcavePolygonShape3D.new()
		skin.set_faces(faces)
		skin.backface_collision = true  # (solid from inside too, if you ever end up in a hollow)
		var shape := CollisionShape3D.new()
		shape.shape = skin
		body.add_child(shape)


## Trunks to keep clear of (for flying things): [{p (on the trunk's axis), r (metres), top, bottom}].
func trunks() -> Array:
	var out := []
	for id in _trees:
		var t: Dictionary = _trees[id]
		if t.stage == "tree":
			out.append({p = (t.top as Vector3).lerp(t.bottom, 0.5), r = float(t.width) * 0.4, top = (t.top as Vector3).y, bottom = (t.bottom as Vector3).y})
	return out


## How much wood tree `id` has given (from the host): shows the chunks bursting off, and the crack at the end.
func set_used(id: int, used: int, burst := true) -> void:
	if not _trees.has(id):
		return
	var t: Dictionary = _trees[id]
	var before: int = t.used
	t.used = used
	var mid: Vector3 = (t.top as Vector3).lerp(t.bottom, 0.65)
	var most := chops_of(id)
	if burst:
		for s in STAGE_CHOPS:
			s = s * most / CHOPS  # (a small tree bursts at 5 and 10)
			if before < s and used >= s:
				_wood_burst(id, mid, Vector3(cos(t.spin), 0.3, sin(t.spin)))
	if used >= most and t.stage == "tree":
		_show(id, "broken")  # (first, so the chips start outside the stump and crown, not inside the old trunk)
		if burst:  # the crack: the bottom crumbles into wood chips
			for k in 3:
				_wood_burst(id, (t.top as Vector3).lerp(t.bottom, 0.55 + 0.15 * k), Vector3(cos(k * 2.1), 0.4, sin(k * 2.1)))
		t.want_stage = "broken"


## Wood chips fly off tree `id` at height `at`, thrown along `out`. Small chips (owner, Nov 22, F627: the 1 m
## "log" slabs of a rock burst were far too big), starting just outside the bark: thrown from the trunk's
## middle they got stuck on the tree's solid inside and hung in the air as dark flat shards (F628).
const CHIP_SCALE := 0.35  ## the biggest chip is about 35 cm, the rest 4-16 cm


func _wood_burst(id: int, at: Vector3, out: Vector3) -> void:
	RockShatter.burst(get_parent(), bark_spot(id, at, out), out, WOOD, -1, CHIP_SCALE)


## A spot just outside tree `id`'s bark at the height of `at`, on the `out` side (in open air, so chips fall free).
func bark_spot(id: int, at: Vector3, out: Vector3) -> Vector3:
	var t: Dictionary = _trees[id]
	var flat := Vector3(out.x, 0.0, out.z).normalized() if Vector2(out.x, out.z).length() > 0.01 else Vector3.RIGHT
	var far := at + flat * (float(t.width) + 1.0)
	if is_inside_tree():
		var q := PhysicsRayQueryParameters3D.create(far, at, World.TERRAIN_LAYER)
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty() and hit.collider == t.body:  # (the bark, not a rock wall in between)
			return (hit.position as Vector3) + flat * 0.5
	return at + flat * (float(t.width) * 0.5 + 0.5)


## A tree planted by a player (from the host): {id, pos (floor), top (ceiling), grow (seconds left), model, spin}.
func add_planted(e: Dictionary) -> void:
	if _trees.has(int(e.id)):
		return
	var h: float = (e.top as Vector3).y - (e.pos as Vector3).y
	var p := {top = (e.top as Vector3) + Vector3.UP * 0.3, bottom = (e.pos as Vector3) - Vector3.UP * 0.3,
		width = maxf(5.0, h * 0.6), model = int(e.model), spin = float(e.spin)}
	_add_tree(int(e.id), p, stage_of(float(e.grow)))


## Regrowing a broken tree: which step it's at with `left` seconds to go.
static func regrow_stage(left: float) -> String:
	if left > REGROW_TIME * 2.0 / 3.0:
		return "broken"
	if left > REGROW_TIME / 3.0:
		return "regrow1"
	if left > 0.0:
		return "regrow2"
	return "tree"


## From the host: broken tree `id` has `left` seconds until it's whole (0 = whole again, ready to chop).
func set_regrow(id: int, left: float) -> void:
	if not _trees.has(id):
		return
	_trees[id].want_stage = regrow_stage(left)
	if left <= 0.0:
		_trees[id].used = 0


static func stage_of(grow_left: float) -> String:
	if grow_left > GROW_TIME * 0.5:
		return "seed"
	if grow_left > 0.0:
		return "sprout"
	return "tree"


## The host says planted tree `id` has `grow_left` seconds to go: it changes when nobody is looking at it.
func set_growth(id: int, grow_left: float) -> void:
	if _trees.has(id):
		_trees[id].want_stage = stage_of(grow_left)


func _process(delta: float) -> void:
	_cam_check -= delta
	if _cam_check > 0.0:
		return
	_cam_check = 1.0
	var cam := get_viewport().get_camera_3d()
	for id in _trees:
		var t: Dictionary = _trees[id]
		if t.want_stage == t.stage:
			continue
		var mid: Vector3 = (t.top as Vector3).lerp(t.bottom, 0.5)
		var seen := cam != null and cam.global_position.distance_to(mid) < 60.0 and cam.is_position_in_frustum(mid)
		if not seen:  # (grows only while nobody is looking)
			_show(id, t.want_stage)


## Which tree a ray hit (its collider), or -1.
static func id_of(collider: Object) -> int:
	if collider is Node and (collider as Node).has_meta("root_pillar"):
		return int((collider as Node).get_meta("root_pillar"))
	return -1


func pillar(id: int) -> Dictionary:
	return _trees.get(id, {})


## Is there a tree (or planted seed) within `r` of p?
func near(p: Vector3, r: float) -> bool:
	for id in _trees:
		var t: Dictionary = _trees[id]
		if Vector2(t.top.x - p.x, t.top.z - p.z).length() < r:
			return true
	return false
