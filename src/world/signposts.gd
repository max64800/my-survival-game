class_name Signposts
extends Node3D
## Old dwarf wayposts at the forks of the old path (F970 part 2, owner Nov 29: "one arm per way"). A hewn post in a
## stone cairn with one arrow board for each way the path goes from the fork. Each board carries the burnt-in symbol
## of the nearest place you haven't found down that way, in its beacon colour (amber ruin, red dungeon, blue shrine,
## gold Great Hall). No words. Once everything down a way is found, its board goes blank.
## Model: tools/asset_forge/builds/waypost.py. Symbols: tools/art/make_place_icons.py.
##
## Co-op: the posts come from the cave plan (same world number = same posts everywhere). What a board shows follows
## the group's found places (world_state.found -> Landmarks.set_found -> refresh), so everyone sees the same boards.

const MODEL := "res://assets/models/decor/waypost.glb"
const ARM_Y := 1.8  ## the top board's middle (= waypost.ARM_Y)
const ARM_STEP := 0.22  ## each next board this much lower
const ARM_FACE := 0.025  ## the board's faces (= waypost.ARM_FACE)
const ICON_X := 0.36  ## the symbol's middle along the board (= waypost.ICON_X)
const ICON_SIZE := 0.15
const MAX_ARMS := 4
const KEEP_R := 0.9  ## nothing grows this close to a post (CaveMaker.reserve)
const APART := 14.0  ## two posts at least this far apart (a cave's middle is often several forks close together)
const NEAR_FORK := 7.0  ## path spots up to this far (flat) from the fork are tried

static var instance: Signposts

var posts: Array[Dictionary] = []  ## {id, pos, arms: [{dir, ids: landmark ids nearest first}]}
var _icons: Array = []  ## per post: per arm [front quad, back quad]


func _init() -> void:
	instance = self


func _exit_tree() -> void:
	if instance == self:
		instance = null


const LINK := 4.0  ## path spots this close (flat, with open air between) are joined (the path skips a spot now and then)
const RING_IN := 5.0  ## a fork's ways: the path spots between RING_IN and RING_OUT (flat) from it,
const RING_OUT := 9.0  ## reached along the path within RING_WALK
const RING_WALK := 11.0
const WAY_GAP := 0.7  ## two path spots on the ring more than this far apart (radians, about 40 degrees) = two ways


## Where the posts stand and what each arm points to. Layout 20 worlds only. Called by the Cave Maker after the beacons.
## The forks are found on the drawn path itself (the dirt you see), not on the tunnel map it was made from: the path is
## pulled tight like a string, so it doesn't always split where the tunnels do.
static func plan(maker: CaveMaker) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if maker.made_layout < 20 or maker.trail_roads.is_empty() or maker.landmarks.is_empty():
		return out
	var web := road_web(maker.trail_roads, func(a: Vector3, b: Vector3) -> bool: return maker.sdf_at((a + b) * 0.5) > 0.3)
	var pts: PackedVector3Array = web.pts
	var adj: Array = web.adj
	# each beacon's spot on the path
	var node_of := {}
	for s in maker.landmarks:
		node_of[int(s.id)] = _nearest(pts, s.pos)
	var taken: Array[Dictionary] = []
	for s in maker.landmarks:
		if not s.get("wall", false):
			taken.append(s)
	for f: Dictionary in forks(pts, adj):
		var fp: Vector3 = pts[f.at]
		var close := false
		for o in out:
			close = close or (o.fork as Vector3).distance_to(fp) < APART
		if close:
			continue
		var arms := arms_of(pts, adj, f, node_of)
		var seen := true  # (only where you can see every way go: dirt drawn on each, or a ruin's built floor)
		for a: Dictionary in arms:
			seen = seen and _drawn(maker, fp + (a.dir as Vector3) * 6.0)
		if not seen:
			continue
		var any := false
		for a: Dictionary in arms:
			any = any or not (a.ids as Array).is_empty()
		if not any:
			continue  # (nothing to point at: no post)
		# at most MAX_ARMS: drop the blank ones first, then the furthest
		arms.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.near) < float(b.near))
		arms.resize(mini(arms.size(), MAX_ARMS))
		var at := _spot(maker, fp, taken)
		if at == Vector3.INF:
			continue
		var s := {id = out.size(), pos = at, fork = fp, arms = arms}
		out.append(s)
		taken.append(s)
	return out


## The path as one joined web, from its straight stretches (OldTrail.plan's roads, end to end in pairs): a spot every
## STEP metres along each, the same end shared by the stretches that meet there. A stretch that starts from the middle
## of another (the path was pulled tight there, so they don't share an end) is joined to its nearest spot.
## {pts: PackedVector3Array (middle line, not the floor), adj: each spot's neighbours}
const STEP := 1.5
static func road_web(roads: PackedVector3Array, open: Callable) -> Dictionary:
	var pts := PackedVector3Array()
	var adj: Array = []
	var at := {}  # a stretch's end -> its spot
	var spot := func(p: Vector3, share: bool) -> int:
		var key := p.snappedf(0.01)
		if share and at.has(key):
			return at[key]
		pts.append(p)
		adj.append(PackedInt32Array())
		if share:
			at[key] = pts.size() - 1
		return pts.size() - 1
	for r in range(0, roads.size() - 1, 2):
		var a := roads[r]
		var b := roads[r + 1]
		var n := maxi(1, ceili(a.distance_to(b) / STEP))
		var last: int = spot.call(a, true)
		for k in range(1, n + 1):
			var cur: int = spot.call(a.lerp(b, float(k) / n), k == n)
			if cur != last and not (adj[last] as PackedInt32Array).has(cur):
				adj[last].append(cur)
				adj[cur].append(last)
			last = cur
	_bridge(pts, adj, open)
	return {pts = pts, adj = adj}


## The path as a web: each spot's neighbours (spots within LINK, flat, less than 2 m up or down, `open` between).
## `along` (maker.trail_along): the path is drawn in straight stretches, one direction each, and leaves spots out
## near built places and over drops; spots one after the other on the same stretch are always joined across such a gap.
static func graph(pts: PackedVector3Array, open: Callable, along := PackedVector3Array()) -> Array:
	var grid := {}
	for i in pts.size():
		var g := Vector2i(floori(pts[i].x / LINK), floori(pts[i].z / LINK))
		if not grid.has(g):
			grid[g] = PackedInt32Array()
		grid[g].append(i)
	var adj: Array = []
	adj.resize(pts.size())
	for i in pts.size():
		adj[i] = PackedInt32Array()
	for i in range(1, mini(pts.size(), along.size())):
		if along[i] == along[i - 1] and pts[i].distance_to(pts[i - 1]) < 40.0:
			adj[i].append(i - 1)
			adj[i - 1].append(i)
	for i in pts.size():
		var g := Vector2i(floori(pts[i].x / LINK), floori(pts[i].z / LINK))
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for j: int in grid.get(g + Vector2i(dx, dz), PackedInt32Array()):
					if j <= i or (adj[i] as PackedInt32Array).has(j):
						continue
					var d := pts[j] - pts[i]
					if Vector2(d.x, d.z).length() < LINK and absf(d.y) < 2.0 and open.call(pts[i], pts[j]):
						adj[i].append(j)
						adj[j].append(i)
	_bridge(pts, adj, open)
	return adj


const BRIDGE := 16.0  ## a loose end of the web is joined to another piece this close (flat), with open air between

## Joins the pieces of the web: the path leaves spots out where it crosses built ground, a column or a drop, so a
## stretch can end in mid air. Each loose end (a spot with one neighbour or none) is joined to the nearest spot of
## another piece, when the air between them is open all the way.
static func _bridge(pts: PackedVector3Array, adj: Array, open: Callable) -> void:
	var piece := _pieces(adj)
	var grid := {}
	var cell := BRIDGE
	for i in pts.size():
		var g := Vector2i(floori(pts[i].x / cell), floori(pts[i].z / cell))
		if not grid.has(g):
			grid[g] = PackedInt32Array()
		grid[g].append(i)
	for i in pts.size():
		if (adj[i] as PackedInt32Array).size() > 1:
			continue
		var g := Vector2i(floori(pts[i].x / cell), floori(pts[i].z / cell))
		var best := -1
		var bd := INF
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				for j: int in grid.get(g + Vector2i(dx, dz), PackedInt32Array()):
					if piece[j] == piece[i]:
						continue
					var d := pts[j] - pts[i]
					var flat := Vector2(d.x, d.z).length()
					if flat < BRIDGE and absf(d.y) < 4.0 and flat + absf(d.y) * 2.0 < bd:
						bd = flat + absf(d.y) * 2.0
						best = j
		if best < 0:
			continue
		var ok := true
		var n := ceili(pts[i].distance_to(pts[best]) / 2.0)
		for k in n:
			ok = ok and open.call(pts[i].lerp(pts[best], float(k) / n), pts[i].lerp(pts[best], float(k + 1) / n))
		if not ok:
			continue
		adj[i].append(best)
		adj[best].append(i)
		var old: int = piece[best]  # (the two pieces are one now)
		for k in piece.size():
			if piece[k] == old:
				piece[k] = piece[i]


## Which piece of the web each spot is in.
static func _pieces(adj: Array) -> PackedInt32Array:
	var piece := PackedInt32Array()
	piece.resize(adj.size())
	piece.fill(-1)
	var count := 0
	for i in adj.size():
		if piece[i] >= 0:
			continue
		piece[i] = count
		var todo: Array[int] = [i]
		while not todo.is_empty():
			var u: int = todo.pop_back()
			for v: int in adj[u]:
				if piece[v] < 0:
					piece[v] = count
					todo.append(v)
		count += 1
	return piece


## The path spots within `reach` metres along the path from spot a: {spot: how far}.
static func _walk(pts: PackedVector3Array, adj: Array, a: int, reach: float) -> Dictionary:
	var dist := {a: 0.0}
	var todo: Array = [[0.0, a]]
	while not todo.is_empty():
		var top: Array = OldTrail._pop(todo)
		var u: int = top[1]
		if float(top[0]) > float(dist[u]):
			continue
		for v: int in adj[u]:
			var c := float(dist[u]) + pts[u].distance_to(pts[v])
			if c <= reach and c < float(dist.get(v, INF)):
				dist[v] = c
				OldTrail._push(todo, [c, v])
	return dist


## The ways leaving spot a: the path spots on the ring round it, grouped by direction. [[dir, Array of spots], ...]
static func ways_at(pts: PackedVector3Array, adj: Array, a: int) -> Array:
	var near := _walk(pts, adj, a, RING_WALK)
	var ring: Array = []  # [angle, spot]
	for v: int in near:
		var d := pts[v] - pts[a]
		var flat := Vector2(d.x, d.z).length()
		if flat >= RING_IN and flat <= RING_OUT:
			ring.append([atan2(d.z, d.x), v])
	if ring.is_empty():
		return []
	ring.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	# start the grouping just after the widest gap, so a way isn't cut in two where the angle wraps round
	var start := 0
	var widest := -1.0
	for k in ring.size():
		var nxt: float = ring[(k + 1) % ring.size()][0] + (TAU if k == ring.size() - 1 else 0.0)
		if nxt - float(ring[k][0]) > widest:
			widest = nxt - float(ring[k][0])
			start = (k + 1) % ring.size()
	var groups: Array = []
	var cur: Array = []
	var last := 0.0
	for n in ring.size():
		var e: Array = ring[(start + n) % ring.size()]
		var ang: float = e[0] + (TAU if (start + n) >= ring.size() else 0.0)
		if not cur.is_empty() and ang - last > WAY_GAP:
			groups.append(cur)
			cur = []
		cur.append(e[1])
		last = ang
	groups.append(cur)
	var out: Array = []
	for g: Array in groups:
		var sum := Vector3.ZERO  # (aimed by the near part of the way, where you see it leave)
		for v: int in g:
			var d := pts[v] - pts[a]
			var flat := Vector3(d.x, 0.0, d.z)
			sum += flat.normalized() * (2.0 if flat.length() < RING_IN + 2.0 else 0.25)
		out.append([sum.normalized(), g])
	return out


## The forks of the path: spots with 3 or more ways leaving them, the clearest (most ways, widest apart) first.
## [{at: spot, ways: ways_at(...)}]
static func forks(pts: PackedVector3Array, adj: Array) -> Array:
	var found: Array = []
	for a in pts.size():
		if (adj[a] as PackedInt32Array).size() < 2:
			continue
		var w := ways_at(pts, adj, a)
		if w.size() < 3:
			continue
		# the real split is where every way leaves straight off: walking to the ring is no longer than the straight line
		# (a spot a little down one way has to walk back first to reach the others)
		var near := _walk(pts, adj, a, RING_WALK)
		var detour := 0.0
		var n := 0
		for g: Array in w:
			for v: int in g[1]:
				var d := pts[v] - pts[a]
				detour += float(near[v]) - Vector2(d.x, d.z).length()
				n += 1
		found.append({at = a, ways = w, score = w.size() * 10.0 - detour / maxi(n, 1)})
	found.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x.score) > float(y.score))
	return found


## What lies down each way of fork f: [{dir, ids: beacon ids nearest first, near: metres to the nearest}].
## Walks the path out from the fork (never back through its middle); each beacon goes with the way that reaches it first.
static func arms_of(pts: PackedVector3Array, adj: Array, f: Dictionary, node_of: Dictionary) -> Array:
	var a: int = f.at
	var inside := _walk(pts, adj, a, RING_WALK)
	var dist := PackedFloat64Array()
	dist.resize(pts.size())
	dist.fill(INF)
	var way := PackedInt32Array()
	way.resize(pts.size())
	way.fill(-1)
	var heap: Array = []
	for k in (f.ways as Array).size():
		for v: int in f.ways[k][1]:
			dist[v] = float(inside[v])
			way[v] = k
			OldTrail._push(heap, [dist[v], v])
	var core := {}  # the fork's middle: never walked back through
	for v: int in inside:
		var d := pts[v] - pts[a]
		if Vector2(d.x, d.z).length() < RING_IN:
			core[v] = true
	while not heap.is_empty():
		var top: Array = OldTrail._pop(heap)
		var u: int = top[1]
		if float(top[0]) > dist[u]:
			continue
		for v: int in adj[u]:
			if core.has(v):
				continue
			var c := dist[u] + pts[u].distance_to(pts[v])
			if c < dist[v]:
				dist[v] = c
				way[v] = way[u]
				OldTrail._push(heap, [c, v])
	var arms: Array = []
	for k in (f.ways as Array).size():
		arms.append({dir = f.ways[k][0], ids = [] as Array[int], near = INF, _d = []})
	for id: int in node_of:
		var n: int = node_of[id]
		if n < 0 or way[n] < 0:
			continue
		(arms[way[n]]._d as Array).append([dist[n], id])
	for arm: Dictionary in arms:
		var l: Array = arm._d
		l.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
		for e: Array in l:
			(arm.ids as Array[int]).append(int(e[1]))
		if not l.is_empty():
			arm.near = float(l[0][0])
		arm.erase("_d")
	return arms


## Dirt of the drawn path near p (4 m, flat; up or down a steep ramp counts), or a ruin's built floor.
static func _drawn(maker: CaveMaker, p: Vector3) -> bool:
	if maker.is_reserved(p, 3.0):
		return true
	for dy: float in [-1.5, -4.5, 1.5, -7.5, 4.5]:
		if maker._trail_dist2(p + Vector3.UP * dy, 4.0) < INF:
			return true
	return false


## The path spot nearest p (height counts triple: a path on the floor above doesn't count).
static func _nearest(pts: PackedVector3Array, p: Vector3) -> int:
	var best := -1
	var bd := INF
	for i in pts.size():
		var d := pts[i] - p
		var dd := d.x * d.x + d.z * d.z + 9.0 * d.y * d.y
		if dd < bd:
			bd = dd
			best = i
	return best


## A floor spot beside the path near the fork at fp (same checks as a beacon's), or INF.
static func _spot(maker: CaveMaker, fp: Vector3, taken: Array[Dictionary]) -> Vector3:
	var near: Array = []
	for i in maker.trail.size():
		var t: Vector3 = maker.trail[i]
		var flat := Vector2(t.x - fp.x, t.z - fp.z).length()
		if flat < NEAR_FORK and absf(t.y - fp.y) < 6.0:
			near.append([flat, i])
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for k in mini(near.size(), 16):
		var i: int = near[k][1]
		var t: Vector3 = maker.trail[i]
		var a: Vector3 = maker.trail_along[i] if i < maker.trail_along.size() else Vector3.FORWARD
		var side := Vector3(-a.z, 0.0, a.x).normalized()
		for off: float in [2.0, 2.6, 1.7]:
			for sg: float in [1.0, -1.0]:
				var q := t + side * off * sg
				if Vector2(q.x - fp.x, q.z - fp.z).length() > 7.5:
					continue  # (too far to read as the split's post; F1138 put dungeon fires near some splits)
				if Landmarks._fits(maker, q, t.y, taken):
					var fl := Landmarks._floor_at(maker, q, t.y)
					if fl.distance_to(fp) < 7.8:
						return fl
	return Vector3.INF


## Puts the posts in the world (every computer).
func build(maker: CaveMaker) -> void:
	posts = maker.signposts
	if posts.is_empty():
		return
	var scene: PackedScene = load(MODEL) if ResourceLoader.exists(MODEL) else null
	if scene == null:
		push_warning("Signposts: no model at " + MODEL)
		return
	var model := scene.instantiate() as Node3D
	preload("res://src/art/hand_wear.gd").dress(model)
	var post_mesh: MeshInstance3D = model.find_child("post", true, false) as MeshInstance3D
	var arm_mesh: MeshInstance3D = model.find_child("arm", true, false) as MeshInstance3D
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	body.add_to_group(RuinKit.GROUP)  # (the pickaxe doesn't dig through it)
	add_child(body)
	for s in posts:
		var holder := Node3D.new()
		holder.position = s.pos
		add_child(holder)
		if post_mesh:
			var p := post_mesh.duplicate() as MeshInstance3D
			p.transform = Transform3D(Basis(Vector3.UP, float(s.id) * 2.39996), Vector3.ZERO)
			holder.add_child(p)
		var quads: Array = []
		for k in (s.arms as Array).size():
			var dir: Vector3 = s.arms[k].dir
			var arm := Node3D.new()
			arm.rotation.y = atan2(-dir.z, dir.x)  # (the board points along +x)
			arm.position.y = -ARM_STEP * k
			holder.add_child(arm)
			if arm_mesh:
				var m := arm_mesh.duplicate() as MeshInstance3D
				m.transform = Transform3D.IDENTITY
				arm.add_child(m)
			var pair: Array = []
			for side: float in [1.0, -1.0]:
				var q := MeshInstance3D.new()
				var qm := QuadMesh.new()
				qm.size = Vector2(ICON_SIZE, ICON_SIZE)
				q.mesh = qm
				q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				q.position = Vector3(ICON_X, ARM_Y, side * (ARM_FACE + 0.004))
				if side < 0.0:
					q.rotation.y = PI
				arm.add_child(q)
				pair.append(q)
			quads.append(pair)
		_icons.append(quads)
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.3
		cyl.height = 2.1
		cs.shape = cyl
		cs.position = (s.pos as Vector3) + Vector3.UP * 1.05
		cs.set_meta("surface", "wood")
		body.add_child(cs)
	model.free()
	refresh()
	print("SIGNPOSTS: %d wayposts" % posts.size())


## What each board shows: the nearest place not found yet down its way (blank when all are found).
func refresh() -> void:
	var lm := Landmarks.instance
	for i in mini(posts.size(), _icons.size()):
		for k in (_icons[i] as Array).size():
			var id := showing(i, k)
			for q: MeshInstance3D in _icons[i][k]:
				q.visible = id >= 0
				if id >= 0 and lm:
					q.material_override = _burnt(String(lm.spots[id].kind))


## The landmark id post i's arm k points at now (-1 = blank).
func showing(i: int, k: int) -> int:
	var lm := Landmarks.instance
	for id: int in posts[i].arms[k].ids:
		if lm == null or not lm.is_found(id):
			return id
	return -1


static var _mats := {}


## A burnt-in symbol: the place's picture, tinted its beacon colour, glowing a little so it reads in the dark.
static func _burnt(kind: String) -> StandardMaterial3D:
	if _mats.has(kind):
		return _mats[kind]
	var col: Color = Landmarks.COLORS.get(kind, Landmarks.COLORS.ruin)
	var m := StandardMaterial3D.new()
	m.albedo_texture = Landmarks.icon(kind)
	m.albedo_color = col
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 0.7
	m.emission_texture = m.albedo_texture
	m.roughness = 0.9
	_mats[kind] = m
	return m
