class_name SecretCaves
extends Node3D
## Secret tunnels with loot (owner, Dec 4, F108: "Don't know where to go next"; every cave is joined by open tunnels now,
## so the owner chose: a reward for looking closely). Layout 25: about COUNT cracked walls per world, each on the side
## of an ordinary tunnel. Faint cyan light leaks through glowing cracks (the same light as the start hall's soft wall,
## so you already know it means "something is behind this"), with lichen and a moss drape on the face. The wall is a
## plug of plain stone (3 hits with a stone pickaxe); when it breaks, the whole plug crumbles at once. Behind it a short
## tunnel leads to a small hidden cave with an old chest (rare finds) or walls full of ore.
##
## The plan (plan(), run last by CaveMaker so it moves nothing else): CaveMaker.secrets. The shape: two extra tunnel
## pieces (CaveMaker.segments, `secret = true`) plus CaveMaker._with_secrets (the plug stays rock, the way stays open).
## This node only draws the cracks and moss, and takes them away once the plug has been dug.

const COUNT := 4  ## per world (owner's choice, Dec 4: "about 4")
const PLUG_T := 1.6  ## how thick the stone face is before the tunnel's round end starts (m)
const PLUG_RAD := 3.5  ## how far round the way the plug stays rock (wider than the tunnel: soft blends can't sneak past)
const PLUG_BACK := 0.3  ## the plug also reaches this far out of the wall (so the face is one flat-ish stone)
const TUN_R := 1.5  ## the secret tunnel's radius
const ROOM_R := 2.6  ## the hidden cave's radius
const ROOM_HALF := 1.0  ## and half its length (it's a short fat tube across the tunnel's end)
const CORE_R := 1.0  ## the way through always stays this open round its middle line (rock bumps can't close it)
const APART := 45.0  ## m between two cracked walls
const POI_CLEAR := 14.0  ## m from a ruin, camp, shrine or other place
const BUILT_CLEAR := 7.0  ## m from a beacon, waypost, fire bowl or ladder shaft
const DOOR_Y := 1.3  ## the plug's middle, above the tunnel floor
const OPEN_R := 1.45  ## the balls that dig the plug out when it breaks
const GLOW := Color(0.45, 0.85, 1.0)  ## (Peephole.GLOW: the start hall's crack)
const TRIES := 400
static var why := {}  ## (robots) why tries were turned down: reason -> count


static func _no(reason: String) -> bool:
	why[reason] = int(why.get(reason, 0)) + 1
	return false


## Every cracked wall in this world: {door, dir, floor_y, plug_c, ta, tb, room_c, room_a, room_b, room_floor, reward,
## biome, lo, hi}. door = the wall's face (DOOR_Y above floor_y), dir = flat, from the tunnel into the rock.
static func plan(m: CaveMaker) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = m.seed + 10801
	var cands: Array[int] = []
	for i in m.segments.size():
		var sg: Dictionary = m.segments[i]
		var kind := int(sg.get("k", CaveMaker.TUBE))
		if kind == CaveMaker.MINE or kind == CaveMaker.SHAFT or sg.get("walk", false) or sg.get("secret", false):
			continue
		var r := float(sg.r)
		if r < 1.2 or r > 4.5 or (sg.a as Vector3).distance_to(sg.b) < 5.0:
			continue
		for _k in 3:  # (three tries along each tunnel piece)
			cands.append(i)
	for n in range(cands.size() - 1, 0, -1):  # shuffle with our own dice
		var k := rng.randi_range(0, n)
		var t := cands[n]
		cands[n] = cands[k]
		cands[k] = t
	var per_biome := {}
	var rewards := ["chest", "ore", "chest", "ore"]  # owner: a mix (2 of each, in a shuffled order)
	if rng.randf() < 0.5:
		rewards = ["ore", "chest", "ore", "chest"]
	var tries := 0
	for i in cands:
		if out.size() >= COUNT or tries >= TRIES:
			break
		tries += 1
		var sc := _try(m, m.segments[i], rng)
		if sc.is_empty():
			continue
		var biome := CaveMaker.biome_at(sc.door)
		if int(per_biome.get(biome, 0)) >= COUNT / 2:
			_no("biome full")
			continue
		var near := false
		for o in out:
			near = near or (o.door as Vector3).distance_to(sc.door) < APART
		if near:
			_no("too close to another")
			continue
		sc.biome = biome
		sc.reward = rewards[out.size() % rewards.size()]
		sc.id = out.size()
		per_biome[biome] = int(per_biome.get(biome, 0)) + 1
		out.append(sc)
	return out


## One try on the tunnel piece sg: {} if no good wall there.
static func _try(m: CaveMaker, sg: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var a: Vector3 = sg.a
	var b: Vector3 = sg.b
	var c := a.lerp(b, rng.randf_range(0.3, 0.7))
	var along := Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
	if along == Vector3.ZERO:
		return {}
	var dir := Vector3(-along.z, 0.0, along.x)
	if rng.randf() < 0.5:
		dir = -dir
	var bend := rng.randf_range(-0.5, 0.5)
	var length := rng.randf_range(7.0, 10.0)
	var rise := rng.randf_range(-0.6, 0.8)
	if m.sdf_at(c) <= 0.0:
		return {} if _no("middle in rock") else {}
	var fl := m.find_floor(c.x, c.z, c.y)
	if fl.y < c.y - float(sg.r) - 2.0:
		return {} if _no("no floor") else {}
	var fy := fl.y
	# Walk out from the middle to the wall.
	var h := Vector3(c.x, fy + DOOR_Y, c.z)
	var door := Vector3.INF
	for k in 90:
		var q := h + dir * (k * 0.1)
		if m.sdf_at(q) < 0.0:
			door = q
			break
	if door == Vector3.INF:
		return {} if _no("no wall") else {}
	# A wall you can walk up to: room to stand in front (chest and head height), rock behind (the plug makes the
	# face itself flat), the floor in front at the same height.
	var mid := Vector3(door.x, fy + DOOR_Y, door.z)
	if m.sdf_at(mid - dir * 1.0) <= 0.0 or m.sdf_at(mid - dir * 1.0 + Vector3.UP * 0.8) <= 0.0 			or m.sdf_at(mid + dir * 0.6) >= 0.0:
		return {} if _no("wall not upright") else {}
	var front := door - dir * 1.4
	var ffl := m.find_floor(front.x, front.z, fy + 1.5)
	if absf(ffl.y - fy) > 0.7:
		return {} if _no("floor in front") else {}
	var plug_c := Vector3(door.x, fy + DOOR_Y, door.z) + dir * (PLUG_T * 0.5)
	var d2 := dir.rotated(Vector3.UP, bend)
	var ta := Vector3(door.x, fy + TUN_R * 0.6, door.z) + dir * (PLUG_T + TUN_R + 0.3)
	var room_floor := fy + rise
	var room_c := ta + d2 * length
	room_c.y = room_floor + ROOM_R * 0.6
	var tb := Vector3(room_c.x, room_floor + TUN_R * 0.6, room_c.z)
	var rs := Vector3(-d2.z, 0.0, d2.x)
	var sc := {door = door, dir = dir, floor_y = fy, plug_c = plug_c, ta = ta, tb = tb, room_c = room_c,
		room_a = room_c - rs * ROOM_HALF, room_b = room_c + rs * ROOM_HALF, room_floor = room_floor, d2 = d2}
	var lo := (door - dir * 3.0).min(room_c).min(ta) - Vector3.ONE * (ROOM_R + ROOM_HALF + 2.0)
	var hi := (door - dir * 3.0).max(room_c).max(ta) + Vector3.ONE * (ROOM_R + ROOM_HALF + 2.0)
	sc.lo = lo
	sc.hi = hi
	if not _clear(m, sc):
		return {}
	return sc


## Deep in solid rock (so it never breaks into another cave), inside the world, and clear of everything built.
static func _clear(m: CaveMaker, sc: Dictionary) -> bool:
	var door: Vector3 = sc.door
	var room_c: Vector3 = sc.room_c
	if m._region_dist(room_c) < ROOM_R + ROOM_HALF + 4.0 or m._region_dist(door) < 4.0:
		return _no("world edge")
	if m._start_overlaps(sc.lo, sc.hi) or m.in_start_safe(door):
		return _no("start")
	# The way and the cave: far from all air (the first bit of the way is next to the tunnel, on purpose).
	var ta: Vector3 = sc.ta
	var tb: Vector3 = sc.tb
	var n := int(ta.distance_to(tb))
	for k in n + 1:
		var q := ta.lerp(tb, float(k) / maxf(n, 1)) + Vector3.UP * 0.6
		if k * 1.0 >= 2.5 and m.sdf_at(q) > -(TUN_R + 2.6):
			return _no("way near air")
	if m.sdf_at(room_c) > -(ROOM_R + ROOM_HALF + 2.5):
		return _no("cave near air")
	var d2: Vector3 = sc.d2
	var rs := Vector3(-d2.z, 0.0, d2.x)
	for o in [d2 * ROOM_R, rs * (ROOM_R + ROOM_HALF), -rs * (ROOM_R + ROOM_HALF), Vector3.UP * ROOM_R]:
		if m.sdf_at(room_c + o) > -2.5:
			return _no("cave edge near air")
	# Nothing built or kept clear here: ruins, dungeons, the old road, mineshafts, bridges, stone columns.
	var spots: Array[Vector3] = [door - sc.dir * 2.0, door, sc.plug_c, ta, ta.lerp(tb, 0.5), tb, room_c]
	for q in spots:
		if m.is_reserved(q, 5.0) or m.on_trail(q, 2.5) or m.in_mineshaft(q, 4.0) or m.on_bridge(q, 4.0) \
				or m._in_column(q, 3.0) or m.in_dungeon_stone(q) or m.near_shaft(q, BUILT_CLEAR):
			return _no("built")
	for p in m.pois:
		if (p.pos as Vector3).distance_to(door) < POI_CLEAR or (p.pos as Vector3).distance_to(room_c) < POI_CLEAR:
			return _no("place")
	for list in [m.landmarks, m.signposts, m.mine_fires, m.breadcrumbs]:
		for d in list:
			if d.has("pos") and ((d.pos as Vector3).distance_to(door) < BUILT_CLEAR or (d.pos as Vector3).distance_to(room_c) < BUILT_CLEAR):
				return _no("beacon")
	for d in m.dungeons:
		if DungeonMap.covers(d, room_c, 8.0) or DungeonMap.covers(d, door, 8.0):
			return _no("dungeon")
	return true


## The extra shape at p (`s` = the cave's own, positive = air): the way and the hidden cave stay open round their
## middle, the plug stays rock.
static func shape(sc: Dictionary, p: Vector3, s: float) -> float:
	var ta: Vector3 = sc.ta
	var tb: Vector3 = sc.tb
	var up := Vector3.UP * (CORE_R + 0.1 - TUN_R * 0.6)
	s = maxf(s, CORE_R - _seg_dist(p, ta + up, tb + up))
	var rup := Vector3.UP * (1.7 - ROOM_R * 0.6)
	s = maxf(s, 1.6 - _seg_dist(p, sc.room_a + rup, sc.room_b + rup))
	return minf(s, plug_dist(sc, p))


## Distance outside the plug (negative inside it).
static func plug_dist(sc: Dictionary, p: Vector3) -> float:
	var dir: Vector3 = sc.dir
	var q: Vector3 = p - sc.plug_c
	var ax := q.dot(dir)
	var rad := (q - dir * ax).length()
	# (it runs from PLUG_BACK out of the wall to where the tunnel's round end starts)
	var back := PLUG_T * 0.5 + PLUG_BACK
	var deep := PLUG_T * 0.5 + 0.3
	return maxf(maxf(-back - ax, ax - deep), rad - PLUG_RAD)


static func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## Is p on the way (the face, the tunnel and the middle of the hidden cave) of this cracked wall, within `margin`?
## Things the world grows keep off it (CaveMaker.is_reserved), so nothing hides the face or blocks the way.
static func keeps(sc: Dictionary, p: Vector3, margin: float) -> bool:
	if p.x < sc.lo.x - margin or p.y < sc.lo.y - margin or p.z < sc.lo.z - margin \
			or p.x > sc.hi.x + margin or p.y > sc.hi.y + margin or p.z > sc.hi.z + margin:
		return false
	var door: Vector3 = sc.door
	var front := door - (sc.dir as Vector3) * 2.6
	var mid: Vector3 = sc.room_c
	if _seg_dist(p, front, sc.ta) < 2.2 + margin or _seg_dist(p, sc.ta, sc.tb) < 1.6 + margin:
		return true
	return p.distance_to(Vector3(mid.x, sc.room_floor + 0.5, mid.z)) < 1.6 + margin


## The dig balls that take the whole plug out (and a bit of the way behind it).
static func open_balls(sc: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	var dir: Vector3 = sc.dir
	var door: Vector3 = sc.door
	var base := Vector3(door.x, float(sc.floor_y) + OPEN_R - 0.1, door.z)
	for ax in [-0.2, 0.75, 1.7, 2.6]:
		out.append(base + dir * ax)
	return out


## Where the hidden cave's chest stands: on its floor at the far end, facing the way in.
static func chest_spot(sc: Dictionary) -> Vector3:
	var c: Vector3 = sc.room_c
	var p := c + (sc.d2 as Vector3) * (ROOM_R - 1.2)
	return Vector3(p.x, float(sc.room_floor), p.z)


static func chest_yaw(sc: Dictionary) -> float:
	var d: Vector3 = -(sc.d2 as Vector3)  # facing back toward the way in
	return atan2(d.x, d.z)


# ================================================================ the looks (cracks + moss on every closed face)

var _auth: GameAuthority
var _faces := {}  ## secret id -> Node3D (its cracks, light and moss)
var _check := 0.0


func build(auth: GameAuthority) -> void:
	_auth = auth
	var m := auth.world.maker
	for sc in m.secrets:
		var f := _make_face(sc)
		add_child(f)
		_faces[int(sc.id)] = f


func _process(delta: float) -> void:
	_check -= delta
	if _check > 0.0 or _faces.is_empty():
		return
	_check = 0.5
	var w := _auth.world
	for id in _faces.keys():
		var sc: Dictionary = w.maker.secrets[id]
		var at: Vector3 = sc.plug_c
		if w.is_ready_at(at, 1.0) and w.sdf_at(at) > 0.0:  # dug out: the face is gone
			(_faces[id] as Node3D).queue_free()
			_faces.erase(id)
	for f in _faces.values():
		var l := (f as Node3D).get_node_or_null("Glow") as OmniLight3D
		if l:
			l.light_energy = 0.9 + 0.25 * sin(Time.get_ticks_msec() * 0.0017 + f.get_index())


## The cracks: a few bright jagged lines branching across the face, as if light leaks through from the cave behind.
## Moss: the game's own lichen on the face and a moss drape hanging over its top (no new model: MODEL-RULES rule 1).
func _make_face(sc: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Secret%d" % int(sc.id)
	var dir: Vector3 = sc.dir
	var door: Vector3 = sc.door
	# Find the drawn face: from 1.5 m out, step in until the real (blocky) wall.
	var w := _auth.world.maker
	var face := Vector3(door.x, float(sc.floor_y) + DOOR_Y, door.z) - dir * 1.5
	for k in 40:
		if w.sdf_at(face) < 0.0:
			break
		face += dir * 0.1
	root.position = face - dir * 0.08  # 8 cm proud of the rock (rule 2: never two surfaces in one place)
	root.basis = Basis.looking_at(dir, Vector3.UP)  # -Z into the rock
	var rng := RandomNumberGenerator.new()
	rng.seed = w.seed + 777 * int(sc.id)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = GLOW
	mat.emission_enabled = true
	mat.emission = GLOW
	mat.emission_energy_multiplier = 2.2
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# A real crack spreads out from one spot: 4-5 arms from a shared heart, wide at the heart and thin at the tips,
	# bending in short steps, with little twigs off the side (every part touches, no straight sticks).
	var heart := Vector2(rng.randf_range(-0.15, 0.15), rng.randf_range(-0.2, 0.1))
	var arms := rng.randi_range(4, 5)
	for arm in arms:
		var ang := (arm + rng.randf_range(-0.3, 0.3)) * TAU / arms
		_crack_arm(root, mat, rng, heart, ang, rng.randi_range(7, 11), 0.05, true)
	var light := OmniLight3D.new()
	light.name = "Glow"
	light.light_color = GLOW
	light.light_energy = 1.3
	light.omni_range = 3.2
	light.position = Vector3(0, 0.0, 0.6)  # in front of the face (+Z = out into the tunnel)
	GraphicsSettings.cheap_light(light, 25.0)
	root.add_child(light)
	for k in 2:
		var lichen := _model("res://assets/models/cave/lichen.glb")
		if lichen:
			lichen.position = Vector3(-0.9 + k * 1.7 + rng.randf_range(-0.2, 0.2), rng.randf_range(-0.6, 0.4), 0.04)
			lichen.rotation = Vector3(PI * 0.5, 0.0, rng.randf_range(0.0, TAU))  # (lies flat on the wall)
			lichen.scale = Vector3.ONE * rng.randf_range(1.0, 1.4)
			root.add_child(lichen)
	var drape := _model("res://assets/models/cave/moss_drape.glb")
	if drape:
		drape.position = Vector3(rng.randf_range(-0.4, 0.4), 1.05, 0.05)
		drape.scale = Vector3.ONE * 1.1
		root.add_child(drape)
	return root


## One crack arm: short bent steps that get thinner; a main arm now and then sends off a small twig.
func _crack_arm(root: Node3D, mat: Material, rng: RandomNumberGenerator, p: Vector2, ang: float, steps: int, width: float, main: bool) -> void:
	for step in steps:
		var length := rng.randf_range(0.07, 0.15)
		ang += rng.randf_range(-0.55, 0.55)
		var d := Vector2(sin(ang), cos(ang)) * length
		var w := lerpf(width, 0.012, float(step) / float(steps))
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(w, length + w, 0.03)  # (+w: each step overlaps the next, no gaps at the bends)
		mi.mesh = box
		mi.material_override = mat
		mi.position = Vector3(p.x + d.x * 0.5, p.y + d.y * 0.5, 0.0)
		mi.rotation.z = -ang
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		p += d
		if main and step > 1 and step < steps - 2 and rng.randf() < 0.3:
			_crack_arm(root, mat, rng, p, ang + rng.randf_range(0.6, 1.1) * (1.0 if rng.randf() < 0.5 else -1.0), rng.randi_range(2, 4), w * 0.7, false)


static func _model(path: String) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var ps := load(path) as PackedScene
	return preload("res://src/art/hand_wear.gd").dress(ps.instantiate() as Node3D) if ps else null
