class_name MonsterManager
extends Node
## All monsters (Authority/Monsters on every computer).
##  - The HOST runs every monster's brain, spawns packs near players, and decides damage
##    that players deal (request_attack).
##  - Each PLAYER'S OWN computer judges incoming hits on its own dwarf (parry timing is
##    about your own reflexes, so it must be judged where your hands are), then tells the
##    host what happened (parry → the monster gets stunned).

const MONSTER_SCRIPT := preload("res://src/combat/monster.gd")
const SPAWN_NEAR := 60.0  ## spawn a room's pack when a player comes this close
const DESPAWN_FAR := 100.0
const RESPAWN := 600.0  ## a cleared room fills up again after 10 minutes
const POSE_SEND := 0.1
const SPAWN_CHECK := 2.0
const BAT_KEY := 200000  ## each cave's sleeping bat roost (room index + this)
const DUNGEON_KEY := 300000  ## a dungeon room's creatures (DUNGEON_KEY + dungeon index * 100 + room group)
const RUIN_KEY := 400000  ## a stone ruin's guards (RUIN_KEY + its room index; F1125)
const START_SPIDER_KEY := 500000  ## the first fight: one small spider at the start tunnel's way out (F1142/F1156)
## F1142/F1156 (owner, Dec 4 + Dec 5): "when you break out of the starting cave and reach the first hole, a small spider
## attacks right away... it has half health, so it's easy to beat."
const START_SPIDER_TOUGH := {hp = 0.5}
const START_CALM := 60.0  ## F1157: no leaders or elites (the big beetles) in a cave this close to the start tunnel (m)
## F1125 (owner, Dec 2): the stone and brick ruins (Stonehold, Hearthbrick; not the wood shacks or camps) each get a
## few easy guards: skeletons (Bone Rot) and 1-2 shades, spread out over the ruin, never together. The Fallen Outpost
## keeps its beetles (owner, Nov 17) and the first cave's watchtower stays empty (owner).
const RUIN_GUARD_SPOTS := ["brewhall_spot", "spire_spot", "manor_spot", "prow_hall_spot", "twin_gate_spot", "smeltery_spot",
	"brickcrown_spot", "minehead_spot", "cliff_galleries_spot", "pillar_spiral_spot"]
const RUIN_GUARD_APART := 7.0  ## no two guards closer than this (m)
const RUIN_GUARD_TOUGH := {hp = 0.6}  ## easy: less health than the dungeons' (the shade: 90 instead of 150)
const DUNGEON_FIRE_ICE := 0.125  ## 1 in 8 dungeon creatures is a fiery red or icy blue one (owner, Nov 20: gems.md)
const DUNGEON_NEAR := 30.0  ## a dungeon room's creatures come when a player is this close (its rooms are close together)
const DUNGEON_RESPAWN := 3600.0  ## creatures move back into a cleared dungeon room after an hour (decisions: "3 in-game
                                 ## days", assumed; there is no day clock yet)
const BATS := [4, 6]  ## bats per roost (owner, Nov 19: "5 frost ones, or 5 ember ones")
const BATS_NEAR_START := [2, 3]  ## F1173 (owner, Dec 6: "attacked constantly"): smaller roosts in the first caves
const NEAR_START := 120.0  ## metres from where you wake up that count as "the first caves"
const ROOST_CLEAR := 30.0  ## metres: no bat roosts this close to where you wake up (F428, owner Nov 20)

signal defended(result: Dictionary)  ## our own dwarf parried/blocked/took a hit (for the HUD)
## Host: a dungeon room's creatures came (cleared = false) or were all killed (true) (Mossgate's loot door, owner Nov 20).
signal dungeon_room(dungeon_id: String, room: String, cleared: bool)

var auth: GameAuthority
var monsters := {}  ## uid -> Monster
var dungeon_only := false  ## the dungeon test: only the dungeon's own creatures (no cave packs or roosts)
var _dgroups = null  ## the dungeons' creatures by room: [{key, center, list: [[kind, local pos, leader]], d}] (made once)
var enabled := false  ## the game turns spawning on (tests leave it off unless they want monsters)
var _root: Node3D
var _next_uid := 1
var _rooms := {}  ## room index -> {alive: [uids], cleared_at: seconds}
var _clock := 0.0
var _pose_timer := 0.0
var _spawn_timer := 0.0
var _incoming: Array[Dictionary] = []  ## hits on OUR dwarf waiting to land: {uid, at, ...}
var _block_ok := {}  ## host: like _parry_ok, for Blight-gem blocks
var _ff_ready := {}  ## host: peer -> seconds (clock) when their next friendly-fire hit may count
var _parry_ok := {}  ## host: monster uid -> the player its last swing was aimed at


func _ready() -> void:
	auth = get_parent()
	_root = Node3D.new()
	_root.name = "MonsterBodies"
	add_child(_root)


func _exit_tree() -> void:
	# Unclaimed boss bodies are detached nodes. Release them with the active
	# world, while their rendering materials still exist.
	if auth != null and auth == GameAuthority.instance and auth.monsters == self:
		for body in LookWarmup.ready_bodies.values():
			if is_instance_valid(body):
				_release_overrides(body)
		if is_instance_valid(_root):
			_release_overrides(_root)
		LookWarmup._forget_bodies()
		LookWarmup.held.clear()


static func _release_overrides(body: Node) -> void:
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = null
		mesh.material_override = null


func player_node(peer: int) -> Node3D:
	var ps := auth.get_player(peer)
	return ps.node if ps else null


func get_monster(uid: int) -> Monster:
	return monsters.get(uid)


static func uid_of(collider: Object) -> int:
	if collider is Node and collider.has_meta("monster_uid"):
		return collider.get_meta("monster_uid")
	return -1


# ================================================================== host loop

func _physics_process(delta: float) -> void:
	_clock += delta
	if auth.is_host():
		_host_step(delta)
	else:
		for m in monsters.values():
			m.puppet_step(delta)
	_judge_incoming()
	_drag_step()
	_clouds_step(delta)


const FAR_AWAY := 50.0  ## metres: further than this from every dwarf, a calm creature thinks less often
const FAR_EVERY := 4    ## ...every 4th physics step
var _far_turn := 0


func _host_step(delta: float) -> void:
	# (a room's creatures come one per step: F1102; and one per drawn frame, F1320: after a slow frame the game runs
	# several steps at once to catch up, and the Iron King's hall made 2-3 Chain Wardens in one frame)
	if not _pending.is_empty() and Engine.get_process_frames() != _pending_frame:
		_pending_frame = Engine.get_process_frames()
		var u: int = _pending.keys()[0]
		var job: Callable = _pending[u]
		_pending.erase(u)
		job.call()
	_update_boosts()
	_statues_step(delta)
	_far_turn = (_far_turn + 1) % FAR_EVERY
	for m: Monster in monsters.values():
		if m.is_alive():
			# Far from every dwarf and not fighting: it thinks every 4th step with the time saved up (owner, Nov 19:
			# 5 FPS, the creatures' step was too slow). Nobody sees it that far away in the caves.
			if m.state in [Monster.State.IDLE, Monster.State.WANDER, Monster.State.SLEEP, Monster.State.RETURN] 					and (m.uid + _far_turn) % FAR_EVERY != 0 and _nearest_player_dist(m.global_position) > FAR_AWAY:
				m.far_dt += delta
				continue
			m.think(delta + m.far_dt, self)
			m.far_dt = 0.0
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = SPAWN_CHECK
		if enabled:
			_spawn_and_despawn()
	_pose_timer -= delta
	if _pose_timer <= 0.0 and not multiplayer.get_peers().is_empty() and not monsters.is_empty():
		_pose_timer = POSE_SEND
		var ids := PackedInt32Array()
		var pos := PackedVector3Array()
		var yaw := PackedFloat32Array()
		for m: Monster in monsters.values():
			ids.append(m.uid)
			pos.append(m.global_position)
			yaw.append(m.model.rotation.y)
		_ev_poses.rpc(ids, pos, yaw)


## Pack leaders boost pack-mates within 15 m (doc 6.3). The boost ends the moment the leader dies.
func _update_boosts() -> void:
	var leaders := {}
	for m: Monster in monsters.values():
		if m.leader and m.is_alive():
			leaders[m.pack_id] = m
	for m: Monster in monsters.values():
		var l: Monster = leaders.get(m.pack_id)
		m.boosted = l != null and l != m and l.global_position.distance_to(m.global_position) <= Monsters.PACK_BOOST.radius


func _spawn_and_despawn() -> void:
	var maker: CaveMaker = auth.world.maker
	var dev := _dev_dungeon_world()
	for g in _dungeon_groups():
		var near := _nearest_player_dist(g.center)
		if dev and _rooms.has(g.key) and near > DESPAWN_FAR:
			# F1110 (owner, Dec 2: "the enemies should not respawn" in the dev dungeons): before a room's group leaves
			# (nobody near: you died and woke far off), note who still lives; only they come back.
			var alive: Array = (_rooms[g.key] as Dictionary).alive.filter(func(u): return monsters.has(u) and (monsters[u] as Monster).is_alive())
			if not alive.is_empty():
				g.keep = alive.map(func(u): return int(g.get("uid_at", {}).get(u, -1)))
		_group_step(g.key, g, near, INF if dev else DUNGEON_RESPAWN, _spawn_dungeon_group.bind(g, true), DUNGEON_NEAR)
		# Tell the dungeon when a room's creatures came, or were all killed (not when they just left: nobody near).
		var st: Dictionary = _rooms[g.key]
		var now: int = st.alive.size()
		var was: int = g.get("was", 0)
		g.was = now
		if was == 0 and now > 0:
			dungeon_room.emit(String(g.d.id), String(g.room), false)
		elif was > 0 and now == 0 and float(st.cleared_at) > -DUNGEON_RESPAWN:
			dungeon_room.emit(String(g.d.id), String(g.room), true)
	if not dungeon_only:
		for r in ruin_guard_spots(maker):
			_group_step(RUIN_KEY + int(r.room), r, _nearest_player_dist(r.center), RESPAWN, _spawn_ruin_guards.bind(true))
		var sp := start_spider_spot(maker)
		if sp != Vector3.INF:
			_group_step(START_SPIDER_KEY, {center = sp}, _nearest_player_dist(sp), RESPAWN, _spawn_start_spider.bind(sp))
	for i in maker.rooms.size():
		if dungeon_only:
			break
		var room: Dictionary = maker.rooms[i]
		if room.get("sealed", false) or room.get("kind", "") in ["shrine", "hollow"]:
			continue
		var near := _nearest_player_dist(room.center)
		# Every cave has a roost of sleeping bats, the first one too: they only wake if you come close or shoot them.
		_group_step(BAT_KEY + i, room, near, RESPAWN, _spawn_roost.bind(i, true))
		if ruin_guard_rooms(maker).has(i):
			continue  # (F1125: a stone ruin's cave has its skeletons and ghosts instead of beetles or snails)
		var st: Dictionary = _rooms.get(i, {alive = [], cleared_at = -RESPAWN})
		_rooms[i] = st
		var had: bool = not st.alive.is_empty()
		st.alive = st.alive.filter(func(u): return monsters.has(u) or _pending.has(u))  # (still on their way: F417)
		if had and st.alive.is_empty():
			st.cleared_at = _clock  # (F957: the wait starts when the last one dies, not when they came)
		if st.alive.is_empty() and near < SPAWN_NEAR and _clock - st.cleared_at >= _room_respawn(room):
			if not auth.world.is_ready_at(room.center, 4.0):
				continue
			st.alive = _spawn_pack(i, room, true)
			st.cleared_at = _clock  # (also used as "last spawned")
		elif not st.alive.is_empty() and near > DESPAWN_FAR:
			for u in st.alive:
				if _pending.has(u):
					_pending.erase(u)  # (never came)
				else:
					_ev_remove.rpc(u)
			st.alive = []
			st.cleared_at = -RESPAWN  # nobody fought them: free to come back


## A group that lives in a room apart from its monster pack (the bat roost): spawns when a player comes
## near, leaves when everyone is far away, and comes back `respawn` seconds after it was wiped out.
## `spawn` gets the room and returns the new uids.
func _group_step(key: int, room: Dictionary, near: float, respawn: float, spawn: Callable, reach := SPAWN_NEAR) -> void:
	var st: Dictionary = _rooms.get(key, {alive = [], cleared_at = -respawn})
	_rooms[key] = st
	var had: bool = not st.alive.is_empty()
	st.alive = st.alive.filter(func(u): return _pending.has(u) or (monsters.has(u) and (monsters[u] as Monster).is_alive()))  # (only the living count: Mossgate's loot door, Nov 20; still on their way count too: F1102)
	if had and st.alive.is_empty():
		st.cleared_at = _clock
	if st.alive.is_empty() and near < reach and (st.cleared_at == -INF or _clock - st.cleared_at >= respawn):
		if auth.world.is_ready_at(room.center, 4.0):
			st.alive = spawn.call(room)
			st.cleared_at = _clock
	elif not st.alive.is_empty() and near > DESPAWN_FAR:
		for u in st.alive:
			if _pending.has(u):
				_pending.erase(u)  # (never came: F1102)
			else:
				_ev_remove.rpc(u)
		st.alive = []
		st.cleared_at = -respawn


## The dungeons' creatures (owner's first play, Nov 19: "no monsters"): the plan's creatures, grouped by the room they
## stand in. Each room's group comes like a cave pack (when someone is near, host-made, sent to everyone) and moves
## back in DUNGEON_RESPAWN after it was wiped out. The plan's big beetle is the Pack Hall's leader (a rock beetle
## leader: bigger and tougher, and it makes its pack hit harder while it lives).
func _dungeon_groups() -> Array:
	if _dgroups != null:
		return _dgroups
	_dgroups = []
	var maker: CaveMaker = auth.world.maker
	for di in maker.dungeons.size():
		var d: Dictionary = maker.dungeons[di]
		var by := {}
		for c in DungeonBuild.load_plan(String(d.id)).get("creatures", []):
			var local := Vector3(c.pos[0], c.pos[1], c.pos[2])
			var fl := float(c.get("floor", 0.0))  # (Lampwick's upper level is 3 m up: its creatures say so)
			var room := DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(local.x, fl + 1.0, local.z)))
			if not by.has(room):
				by[room] = []
			by[room].append([String(c.kind), local, fl, c.get("wake", []), float(c.get("yaw", 0.0)), c.get("tough", {})])
		var gi := 0
		for room in by:
			var mid := Vector3.ZERO
			for c in by[room]:
				mid += c[1]
			mid /= float(by[room].size())
			var fl := float(by[room][0][2])
			_dgroups.append({key = DUNGEON_KEY + di * 100 + gi, center = DungeonMap.to_world(d, Vector3(mid.x, fl + 1.0, mid.z)),
				list = by[room], d = d, room = room})
			gi += 1
	return _dgroups


## A dungeon test world (the dev menu's "Dungeon N"): killed creatures stay dead (F1110).
func _dev_dungeon_world() -> bool:
	return auth.world != null and auth.world.maker != null and CaveMaker.DUNGEON_TESTS.has(auth.world.maker.made_layout)


## F1102 (owner, Dec 2: "the game freezes for a couple of seconds every time you go into another room"): every
## creature of a room was made in the same frame, and a King's Guard or a shade builds a whole dwarf body. With
## `spread` (the game's own rooms) they come one per physics step instead (a room of 8 in ~0.13 s); their uids are
## handed out at once and wait in _pending, so the room counts them as there.
var _pending := {}  ## uid -> the call that makes it (in order)
var _pending_frame := -1  ## the drawn frame the last waiting creature was made in


## F417 (Dec 2: 0.5-1 s pauses flying around the world): a cave's pack, a bat roost or a ruin's skeletons and shades
## (each a whole dwarf body) all came in one frame (200-500 new nodes). With `spread` they wait in _pending too.
## Make every waiting creature now (tests, and anything that needs them all at once).
func spawn_pending_now() -> void:
	while not _pending.is_empty():
		var u: int = _pending.keys()[0]
		var job: Callable = _pending[u]
		_pending.erase(u)
		job.call()


func _now_or_later(uid: int, job: Callable, spread: bool) -> void:
	if spread:
		_pending[uid] = job
	else:
		job.call()
func _spawn_dungeon_group(_room: Dictionary, g: Dictionary, spread := false) -> Array:
	var uids := []
	g.uid_at = {}
	for i in g.list.size():
		var c: Array = g.list[i]
		if g.has("keep") and not (g.keep as Array).has(i):
			continue  # (a dev dungeon: killed before, stays dead: F1110)
		var kind := String(c[0])
		var leader := kind == "great_rock_beetle"
		if leader:
			kind = "rock_beetle"
		if not Monsters.LIST.has(kind):
			continue
		var local: Vector3 = c[1]
		var at := DungeonMap.to_world(g.d, Vector3(local.x, (float(c[2]) if c.size() > 2 else 0.0) + 0.55, local.z))  # on the floor boards
		if Monsters.LIST[kind].get("roosts", false):
			# Bats hang asleep from the ceiling right above their spot (root wood or the natural rock).
			var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP, at + Vector3.UP * 12.0, World.TERRAIN_LAYER)
			var hit := _root.get_world_3d().direct_space_state.intersect_ray(q)
			at = (hit.position as Vector3) + Vector3.DOWN * 0.3 if not hit.is_empty() else DungeonMap.to_world(g.d, local)
		var uid := _next_uid
		_next_uid += 1
		var variant: String = ["red", "blue"].pick_random() if randf() < DUNGEON_FIRE_ICE else ""
		g.uid_at[uid] = i
		var job := _spawn_one.bind(g, c, uid, kind, at, leader, variant)
		if spread:
			_pending[uid] = job
		else:
			job.call()
		uids.append(uid)
	print("DUNGEON_MONSTERS %s: %d in the %s" % [g.d.id, uids.size(), g.room])
	return uids


func _spawn_one(g: Dictionary, c: Array, uid: int, kind: String, at: Vector3, leader: bool, variant: String) -> void:
	_ev_spawn.rpc(uid, kind, at, leader, g.key, variant, Vector3.ZERO, c[5] if c.size() > 5 else {})
	var mon: Monster = monsters.get(uid)
	if mon:  # (it stays in its room and only notices you there: Monster.may_step, nearest_noticer)
		mon.dungeon = g.d
		mon.dungeon_room = String(g.room)
		mon.dungeon_wake = c[3] if c.size() > 3 else []
		if mon.data.get("statue", false) and c.size() > 4:
			# a King's Guard statue faces the way the plan stands him (a prop's turn; a monster's model faces -Z:
			# + PI). The host's model yaw reaches everyone in _ev_poses.
			mon.model.rotation.y = float(g.d.turn) * PI / 2.0 + deg_to_rad(float(c[4])) + PI


## Which bats roost in room `i` (owner, Nov 19): one kind per cave, the same every visit and on every computer.
## The first cave has plain bats; the others pick plain or one of the biome's crystal kinds (Ember, Rime, ...).
static func roost_variant(maker_seed: int, i: int, room: Dictionary) -> String:
	if room.get("kind", "") == "spawn":
		return ""
	var kinds: Array = [""] + Monsters.VARIANT_CHANCE.get(room.get("biome", "mossy"), [0.0, {}])[1].keys()
	return kinds[posmod(hash([maker_seed, i]), kinds.size())]


## A roost of 4-6 sleeping bats hanging from the ceiling of room `i`, all the same kind.
func _spawn_roost(room: Dictionary, i: int, spread := false) -> Array:
	var maker: CaveMaker = auth.world.maker
	var variant := roost_variant(maker.seed, i, room)
	var uids := []
	# F428 (owner, Nov 20: "I spawn and get the bats right away"): in the starting cave the roost hangs on the far side
	# of the cave from where you come in (the wake-up room), and never within ROOST_CLEAR m of where you wake up.
	var base: Vector3 = room.center
	var home: Vector3 = maker.spawn_point
	var flat := Vector2(room.center.x - home.x, room.center.z - home.z)
	if room.get("kind", "") == "spawn" or flat.length() < maxf(room.radii.x, room.radii.z) + 10.0:
		var away := Vector3(flat.x, 0.0, flat.y).normalized() if flat.length() > 0.5 else Vector3.FORWARD
		base = room.center + away * minf(room.radii.x, room.radii.z) * 0.55
	var count: Array = BATS_NEAR_START if flat.length() < NEAR_START else BATS
	var want := randi_range(count[0], count[1])
	for k in want * 4:  # (F1360: a spot in the rock or by the start is skipped; with one try per bat, the first cave
		if uids.size() >= want:  # sometimes had no bats at all. It tries other spots until the roost is full.)
			break
		var a := randf() * TAU
		var r := randf_range(1.0, minf(room.radii.x, room.radii.z) * 0.35)  # close together, like a real roost
		var spot := maker.find_floor(base.x + cos(a) * r, base.z + sin(a) * r, base.y)
		if maker.sdf_at(spot + Vector3.UP) <= 0.0 or Vector2(spot.x - home.x, spot.z - home.z).length() < ROOST_CLEAR 				or maker.in_start_safe(spot):
			continue
		var ceiling := GlowPlacer._march(maker, spot + Vector3.UP * 1.0, Vector3.UP, 30.0)
		if ceiling == Vector3.INF:
			continue
		var uid := _next_uid
		_next_uid += 1
		var at := ceiling + Vector3.DOWN * 0.3
		_now_or_later(uid, func() -> void: _ev_spawn.rpc(uid, "cave_bat", at, false, BAT_KEY + i, variant), spread)
		uids.append(uid)
	return uids


## F1125: the stone and brick ruins this world has: [{room, center, pos, r}] (r = how far its ground reaches).
static func ruin_guard_spots(maker: CaveMaker) -> Array:
	var out := []
	for name in RUIN_GUARD_SPOTS:
		var sp: Dictionary = maker.get(name)
		if sp.is_empty() or int(sp.get("room", -1)) < 0:
			continue
		var pos: Vector3 = sp.pos
		var r := 8.0
		for z in maker.reserved:  # (its kept ground, made when the world was planned)
			if Vector2(z.pos.x - pos.x, z.pos.z - pos.z).length() < 0.5:
				r = maxf(float(z.r) - 3.0, 5.0)
		out.append({room = int(sp.room), center = pos + Vector3.UP, pos = pos, r = r})
	return out


## The rooms whose cave pack is replaced by a ruin's guards (no beetles or snails there: F1125).
var _rguard_rooms = null
func ruin_guard_rooms(maker: CaveMaker) -> Array:
	if _rguard_rooms == null:
		_rguard_rooms = ruin_guard_spots(maker).map(func(r): return int(r.room))
	return _rguard_rooms


## Which guards a stone ruin gets: 2 skeletons and 1 or 2 shades (F1125: "a couple of skeletons and 1-2 ghosts").
static func ruin_guard_kinds(roll: float) -> Array:
	return ["tunnel_rat", "tunnel_rat", "ghost_a"] + (["ghost_a"] if roll < 0.5 else [])


## A stone ruin's easy guards, spread over its ground (never together: RUIN_GUARD_APART), each on the ruin's floor.
func _spawn_ruin_guards(r: Dictionary, spread := false) -> Array:
	var maker: CaveMaker = auth.world.maker
	var space := _root.get_world_3d().direct_space_state
	var uids := []
	var taken: Array[Vector3] = []
	for kind in ruin_guard_kinds(randf()):
		var at := Vector3.INF
		for attempt in 30:
			var a := randf() * TAU
			var d := randf_range(0.3, 0.9) * float(r.r)
			var x: float = r.pos.x + cos(a) * d
			var z: float = r.pos.z + sin(a) * d
			if taken.any(func(t: Vector3): return Vector2(t.x - x, t.z - z).length() < RUIN_GUARD_APART):
				continue
			# down onto the ruin's floor (its stone pieces or the rock)
			var q := PhysicsRayQueryParameters3D.create(Vector3(x, r.pos.y + 3.0, z), Vector3(x, r.pos.y - 6.0, z))
			var hit := space.intersect_ray(q)
			var fl: Vector3 = hit.position if not hit.is_empty() else maker.find_floor(x, z, r.pos.y + 3.0)
			if maker.sdf_at(fl + Vector3.UP) <= 0.0 or absf(fl.y - r.pos.y) > 5.0:
				continue  # (inside the rock, or far down a shaft or crack)
			var room_q := PhysicsShapeQueryParameters3D.new()  # room to stand: no wall or column here
			var ball := SphereShape3D.new()
			ball.radius = 0.4
			room_q.shape = ball
			room_q.transform = Transform3D(Basis(), fl + Vector3.UP * 1.0)
			if not space.intersect_shape(room_q, 1).is_empty():
				continue
			at = fl + Vector3.UP * 0.3
			break
		if at == Vector3.INF:
			continue
		taken.append(at)
		var uid := _next_uid
		_next_uid += 1
		var room_key := RUIN_KEY + int(r.room)
		_now_or_later(uid, func() -> void: _ev_spawn.rpc(uid, kind, at, false, room_key, "", Vector3.ZERO, RUIN_GUARD_TOUGH), spread)
		uids.append(uid)
	print("RUIN_GUARDS room %d: %d" % [r.room, uids.size()])
	return uids


## F1157 (owner, Dec 5: "a very big mini-boss beetle spawned right next to the start"): is this cave close to the start
## tunnel's way out? Its pack then has no leader (they're 1.8x as big) and no elite.
static func near_start(maker: CaveMaker, room: Dictionary) -> bool:
	if not maker.start.has("tunnel"):
		return false
	var out: Vector3 = maker.start.tunnel[-1].b
	var reach: float = maxf(room.radii.x, room.radii.z)
	return Vector2(room.center.x - out.x, room.center.z - out.z).length() - reach < START_CALM


## F1156: where the first-fight spider waits: on the floor just inside the start tunnel's way out. INF: no start tunnel.
static func start_spider_spot(maker: CaveMaker) -> Vector3:
	if not maker.start.has("tunnel"):
		return Vector3.INF
	var s: Dictionary = maker.start.tunnel[-1]
	var p: Vector3 = s.b - (s.b - s.a).normalized() * 2.5
	return maker.find_floor(p.x, p.z, p.y + 1.0)


func _spawn_start_spider(_room: Dictionary, at: Vector3) -> Array:
	var uid := _next_uid
	_next_uid += 1
	_now_or_later(uid, func() -> void: _ev_spawn.rpc(uid, "cave_spider", at + Vector3.UP * 0.3, false, -1, "", Vector3.ZERO, START_SPIDER_TOUGH), true)
	return [uid]


func _spawn_pack(room_i: int, room: Dictionary, spread := false) -> Array:
	var maker: CaveMaker = auth.world.maker
	var biome: String = room.get("biome", "mossy")
	var lists: Dictionary = Monsters.SPAWNS[biome]
	var choices: Array = lists.big if room.big else lists.small
	var kind: String = choices.pick_random()
	# Special rooms (owner's first three, docs/design/monsters-first-three.md).
	if biome == "fungal":
		match room.get("kind", ""):
			"nest", "brood_hollow", "ruin", "silver_vault":
				kind = "great_rock_beetle"
			"lantern_grove":
				kind = "cave_bat"
	else:
		match room.get("kind", ""):
			"spawn":
				kind = "rock_snail"  # slow: near the start you can always walk away
			"ruin", "great_hall", "nest", "nest_cavern", "outpost":   # (the Fallen Outpost's cavern: beetles guard it)
				kind = "rock_beetle"
	# The Copper Deeps are guarded (F115): always rock beetles, a bigger pack, always with a leader.
	var deeps := false
	for d in maker.deeps:
		if d.room == room_i:
			deeps = true
	if deeps:
		kind = "rock_beetle"
	var calm := near_start(maker, room)
	if calm and Monsters.LIST[kind].get("elite", false):
		kind = "rock_beetle"  # (F1157: no Great Rock Beetle by the start)
	var info: Dictionary = Monsters.LIST[kind]
	var has_leader: bool = (randf() < info.get("leader_chance", 0.0) or room.get("kind", "") == "nest" or deeps) and not calm  # nests always have a leader
	var count := randi_range(info.pack[0], info.pack[1]) + (1 if has_leader else 0) + (1 if deeps else 0)
	if room.get("kind", "") == "spawn":
		count = randi_range(3, 4)  # a few gentle snails in the first cave (owner, Nov 19); no leader
		has_leader = false
	var uids := []
	for k in count:
		var a := randf() * TAU
		var r := randf_range(2.0, minf(room.radii.x, room.radii.z) * 0.5)
		var spot := maker.find_floor(room.center.x + cos(a) * r, room.center.z + sin(a) * r, room.center.y)
		if maker.sdf_at(spot + Vector3.UP) <= 0.0 or maker.in_start_safe(spot):
			continue  # (F1142: nothing waits by the start tunnel's way out)
		var at := spot + Vector3.UP * 0.3
		var high := {}
		if String(info.get("climbs", "")) == "all" and randf() < Monster.UP_HIGH:
			# About 1 in 4 snails and spiders are up on a wall or ceiling when you find them (owner F475, F474).
			var rng := RandomNumberGenerator.new()
			rng.randomize()
			high = Monster.high_spot(maker, spot, "all", rng)
			if not high.is_empty() and (_built_near(high.pos) or maker.in_start_safe(high.pos)):
				high = {}  # (nor over something a player built: the placement rule)
		if not high.is_empty():
			at = high.pos
		elif info.get("roosts", false):
			# Bats start asleep, hanging from the ceiling right above this spot.
			var ceiling := GlowPlacer._march(maker, spot + Vector3.UP * 1.0, Vector3.UP, 30.0)
			if ceiling == Vector3.INF:
				continue
			at = ceiling + Vector3.DOWN * 0.3
		var uid := _next_uid
		_next_uid += 1
		var lead := has_leader and k == 0
		var variant := Monsters.roll_variant(biome, randf(), randf())
		var normal: Vector3 = high.get("normal", Vector3.ZERO)
		_now_or_later(uid, func() -> void: _ev_spawn.rpc(uid, kind, at, lead, room_i, variant, normal), spread)
		uids.append(uid)
	return uids


## Host: something thrown landed at `p`: creatures up on the rock right there are knocked down (owner F475).
func knock_off_near(p: Vector3, r: float, peer: int) -> void:
	for m: Monster in monsters.values():
		if m.is_alive() and m.clinging() and m.global_position.distance_to(p) < r:
			m.alert(peer)
			m.knocked_off()


## Is a player-built piece within a few metres of `p`, or of the floor under it? (Creatures up high keep off them.)
func _built_near(p: Vector3) -> bool:
	if _root == null or not _root.is_inside_tree():
		return false
	var q := PhysicsShapeQueryParameters3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 2.5
	s.height = 12.0
	q.shape = s
	q.transform = Transform3D(Basis.IDENTITY, p + Vector3.DOWN * 3.0)
	q.collision_mask = PieceNode.PIECE_LAYER
	return not _root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Host: tell everyone which surface this creature is on now (climbing, F236/F474/F475), and any cue with it.
func monster_cling(m: Monster, cue := "") -> void:
	_ev_cling.rpc(m.uid, m.global_position, m.surface, cue)


@rpc("authority", "call_local", "reliable")
func _ev_cling(uid: int, pos: Vector3, n: Vector3, cue: String) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		m.show_cling(pos, n, cue)


## F957 (owner, Nov 28: "snails come back too fast near the base"): a cave with a station of yours in it (your base)
## waits NEAR_BASE_RESPAWN_MULT times as long before its creatures move back in.
const NEAR_BASE := 45.0
const NEAR_BASE_RESPAWN_MULT := 3.0


func _room_respawn(room: Dictionary) -> float:
	if auth and auth.stations:
		var c: Vector3 = room.center
		for st in auth.stations.values():
			if is_instance_valid(st) and (st as Node3D).global_position.distance_to(c) < NEAR_BASE:
				return RESPAWN * NEAR_BASE_RESPAWN_MULT
	return RESPAWN


func _nearest_player_dist(p: Vector3) -> float:
	var best := INF
	for pid in auth.players:
		best = minf(best, auth.players[pid].node.global_position.distance_to(p))
	return best


## A dwarf flying with the dev fly key (owner, Nov 17) or in god mode (F9, owner Nov 20) is left alone by every monster.
static func ignores(node: Node) -> bool:
	return node is Dwarf and ((node as Dwarf).dev_fly or (node as Dwarf).dev_god)


const NEXT_ROOM_SEE := 6.0  ## m: an awake dungeon creature sees you this close in the next room (F1027)
const SLEEP_FLOOR_GAP := 2.5  ## m: a sleeper in another room ignores you this far above or below it (F1206)


## Who does this monster notice? (sight inside your lantern light, hearing) — doc 5.1.
func nearest_noticer(m: Monster) -> int:
	var best := 0
	var best_d := INF
	for pid in auth.players:
		var ps: GameAuthority.PlayerState = auth.players[pid]
		if ignores(ps.node):
			continue
		var p: Vector3 = ps.node.global_position
		var d := p.distance_to(m.global_position)
		if not m.dungeon.is_empty():
			var room := DungeonMap.space_at(m.dungeon, p + Vector3.UP)
			if room != m.dungeon_room and room != "" and room in m.dungeon_wake and m.state == Monster.State.SLEEP and d < best_d:
				best = pid  # (Lampwick: the rats above the carts wake as you come into the junction, owner Nov 20)
				best_d = d
				continue
			# A dungeon creature only notices you in its own room (owner, Nov 20, the bats woke early). In Lampwick a
			# pile of bones also sees you from the next room, close by (owner, Nov 20: they lay there while shot at).
			# F1027 (owner, Dec 1: "the spiders left and right of the boulder don't come out"): an awake one in a side
			# alcove (a room of its own) sees you walk by in the next room, close by and in plain sight.
			var near := m.rise_near() if m.state == Monster.State.SLEEP else NEXT_ROOM_SEE
			# F1206 (owner, Dec 8, Root Mine 🔁 F668: "they shouldn't wake until I get to the second floor"): a sleeper
			# in another room only wakes for you on its own floor, not seen through a deck from the cave below.
			if room != m.dungeon_room and m.state == Monster.State.SLEEP and absf(p.y - m.global_position.y) > SLEEP_FLOOR_GAP:
				continue
			# F1356 (owner, Dec 11, Root Mine: "I went near the last boss's cave and he already spawned, with his big
			# health bar, before I entered the room"): a sleeping boss wakes only once you're through the door, in its room.
			if room != m.dungeon_room and m.state == Monster.State.SLEEP and m.data.get("boss", false):
				continue
			if room != m.dungeon_room and not (m.chases_out() and (room != "" or m.state == Monster.State.SLEEP)
					and d <= near and _can_see(m.global_position + Vector3.UP * 0.5, p + Vector3.UP)):
				continue
		var lit := ps.fuel > 0.0
		var sight := Monsters.SIGHT if lit else Monsters.SIGHT_DARK
		if m.data.get("likes_light", false):
			sight = 25.0 if lit else 0.0
		var running: bool = ps.node is CharacterBody3D and Vector2(ps.node.velocity.x, ps.node.velocity.z).length() > 5.0
		var hear := Monsters.HEAR_RUN if running else Monsters.HEAR_WALK
		if ps.node is Dwarf and (ps.node as Dwarf).crouched():  # F735: a crouched dwarf sneaks (seen and heard closer)
			sight *= Monsters.SNEAK_SIGHT
			hear *= Monsters.SNEAK_HEAR
		if m.state == Monster.State.SLEEP:
			sight = m.rise_near()  # (a pile of bones gets up when you come this close, F462)
			hear = sight
		if lit and d <= m.data.get("wake_light", 0.0) and d < best_d and in_cave(m, p):
			best = pid  # (F419: a light wakes bats anywhere in their cave, seen or not)
			best_d = d
			continue
		if d > maxf(sight, hear) or d >= best_d:
			continue
		if d > hear and not _can_see(m.global_position + m.global_transform.basis.y * 0.6, p + Vector3.UP):  # (its eyes: off the rock it clings to)
			continue
		best = pid
		best_d = d
	return best


## Is `p` still inside the cave monster `m` lives in (a roost's room, a little roomier than its shape for the tunnel
## mouths)? Monsters without a cave of their own: always true.
const CAVE_MARGIN := 1.3
func in_cave(m: Monster, p: Vector3) -> bool:
	if m.pack_id < BAT_KEY or auth.world == null or auth.world.maker == null:
		return true
	var rooms: Array = auth.world.maker.rooms
	var i := m.pack_id - BAT_KEY
	if i >= rooms.size():
		return true
	return inside_room(rooms[i], p, CAVE_MARGIN)


static func inside_room(room: Dictionary, p: Vector3, scale := 1.0) -> bool:
	var r: Vector3 = room.radii * scale
	var d: Vector3 = p - room.center
	return Vector3(d.x / r.x, d.y / r.y, d.z / r.z).length() <= 1.0


## Could a player see any of these spots (close enough, no rock or built wall in between)? A stuck monster only jumps
## home when nobody would see it vanish or appear (owner F731, Nov 22: "if I run into the mine and back they will just
## teleport").
const SEEN_FAR := 40.0
func seen_by_a_player(spots: Array) -> bool:
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node == null:
			continue
		var eye := node.global_position + Vector3.UP * 1.5
		for s: Vector3 in spots:
			if eye.distance_to(s) > SEEN_FAR:
				continue
			var q := PhysicsRayQueryParameters3D.create(eye, s + Vector3.UP, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
			if _root.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
				return true
	return false


func _can_see(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, World.TERRAIN_LAYER)
	return _root.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## `hurt`: woken by a hit. F1372 (owner, Dec 13, Quiet Graves: "shot one ghost from far, it came, the other two stayed"):
## the hurt one may leave its room to follow you (its grudge), its pack-mates could not. Ghost friends now share the grudge.
func alert_pack(m: Monster, peer: int, hurt := false) -> void:
	for o: Monster in monsters.values():
		if o != m and o.pack_id == m.pack_id and o.global_position.distance_to(m.global_position) < 20.0:
			if hurt and m.data.get("ghost", false) and o.data.get("ghost", false):
				o.hurt_by_someone()
			o.alert(peer)


## The host starts an attack: everyone sees the tell, the target's computer judges the hit.
func send_tell(m: Monster, atk: Dictionary) -> void:
	var dmg: float = atk.damage * m.damage_mult()
	var buildup: Dictionary = atk.get("buildup", {}).duplicate()
	var v: Dictionary = Monsters.VARIANTS.get(m.variant, {})
	if dmg > 0.0 and not v.is_empty():
		dmg += v.get("extra_damage", 0)
		for k in v.get("buildup", {}):
			buildup[k] = buildup.get(k, 0.0) + v.buildup[k]
	# Amber skin: its heaviest attack can only be parried with a shield (doc 7.1).
	var crushing: bool = atk.parry in ["shield", "none"] or (m.variant == "amber" and atk.damage >= _heaviest(m))
	var reach := hit_reach(m, atk)
	if atk.has("leap"):  # the Master of the Works' Hammerfall (F984): the host picks the landing spot and the stones
		_ev_hammerfall.rpc(m.uid, m.target_peer, atk.name, m._leap_to, stone_spots(m._leap_to, int(atk.get("stones", 0))), dmg)
		return
	_ev_tell.rpc(m.uid, m.target_peer, atk.tell, dmg, reach, crushing, atk.get("knockdown", false), atk.name, buildup,
		is_charge(atk), atk.get("shield_stops", false), atk.get("knock", 1.5), float(atk.get("bolt", 0.0)), float(atk.get("ring", 0.0)),
		float(atk.get("daze_after", 0.0)), float(atk.get("pour", 0.0)), float(atk.get("slam", 0.0)), atk.has("whirl_speed"))


## Distance sent with a tell, before _in_reach adds the standard contact allowance.
static func hit_reach(m: Monster, atk: Dictionary) -> float:
	# A charge reaches far while it winds up, but it only hits if the monster really gets to you
	# (F111: it was hitting from 9 m away): at the end it counts as touching range.
	var reach: float = atk.reach if not atk.get("lunge", false) else float(atk.get("lunge_reach", m.data.get("size", 1.0) * 0.6 + 0.8))
	var fair := FairReach.enemy_reach(m.kind, atk.name, m.leader)  # F789: a swing lands 15 cm short of its weapon's look
	if fair > 0.0 and not atk.get("lunge", false):
		reach = fair - 0.8  # (_in_reach adds its 0.8 back)
	elif m.data.get("ghost", false) and atk.get("lunge", false):
		# F1349: ghosts stop moving at 1.2 m. Leave a little room for contact
		# there, without giving their mace the full charge allowance.
		reach = maxf(1.3, reach + 0.36) - 0.8
	return reach


## A charge (a beetle running into you) knocks you down and shoves you (F234). A spider's pounce is a lunge too, but
## a small one: it only bites (owner, Nov 19, F416: "spiders shouldn't knock you down").
static func is_charge(atk: Dictionary) -> bool:
	return atk.get("lunge", false) and not atk.get("pounce", false) and not atk.get("small_lunge", false)  # (a Lost Miner's leap-chop only hits, owner Nov 21)


func _heaviest(m: Monster) -> float:
	var best := 0.0
	for a in m.attack_options():
		best = maxf(best, a.damage)
	return best


func monster_changed(m: Monster) -> void:
	_ev_hp.rpc(m.uid, m.hp, m.stun.fraction(), m.stun.is_stunned())


# ================================================================== ailments everyone can see (F461)

## Host, every step of a creature's think: if what its ailments look like changed (it caught fire, froze, a poison
## stack wore off), tell everyone, so every computer shows the flames / ice / bubbles on it.
func monster_ailments(m: Monster) -> void:
	var l := AilmentLooks.looks_of(m.ailments)
	if l == m.get_meta("ail_looks", {}):
		return
	m.set_meta("ail_looks", l)
	_ev_ailments.rpc(m.uid, l)


@rpc("authority", "call_local", "reliable")
func _ev_ailments(uid: int, l: Dictionary) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		AilmentLooks.apply(m, l)


var _my_ail_looks := {}  ## what our own dwarf's ailments looked like when we last told the host

## Our dwarf's computer, every frame (its ailments live there): when they look different, ask the host to tell everyone.
func dwarf_ailments(a: Ailments) -> void:
	var l := AilmentLooks.looks_of(a)
	if l == _my_ail_looks:
		return
	_my_ail_looks = l
	if auth.is_host():
		_ev_dwarf_ailments.rpc(auth.local_peer_id(), l)
	else:
		_rpc_dwarf_ailments.rpc_id(1, l)


@rpc("any_peer", "reliable")
func _rpc_dwarf_ailments(l: Dictionary) -> void:
	if auth.is_host():
		_ev_dwarf_ailments.rpc(multiplayer.get_remote_sender_id(), AilmentLooks.clean(l))


@rpc("authority", "call_local", "reliable")
func _ev_dwarf_ailments(peer: int, l: Dictionary) -> void:
	AilmentLooks.apply(player_node(peer), dwarf_looks(l))  # (our own dwarf too: the camera is behind him)


## F1208 (owner, Dec 8: "if you're poisoned we added bubbles to your character, remove them, they're not needed"):
## a dwarf shows no poison look (the green screen edges already tell you); creatures keep theirs.
static func dwarf_looks(l: Dictionary) -> Dictionary:
	var out := l.duplicate()
	out.erase("poison")
	return out


# ================================================================== players attacking

## Our dwarf's swing landed: ask the host to hurt these monsters.
## airborne = our dwarf was in the air (Jumping ★75: jump attacks).
func ask_attack(uids: PackedInt32Array, heavy: bool, combo_step: int, riposte: bool, airborne: bool = false, bash: bool = false) -> void:
	if auth.is_host():
		request_attack(auth.local_peer_id(), uids, heavy, combo_step, riposte, false, airborne, bash)
	else:
		_rpc_attack.rpc_id(1, uids, heavy, combo_step, riposte, airborne, bash)


@rpc("any_peer", "reliable")
func _rpc_attack(uids: PackedInt32Array, heavy: bool, combo_step: int, riposte: bool, airborne: bool = false, bash: bool = false) -> void:
	if auth.is_host():
		var unique := PackedInt32Array()
		for u in uids:
			if not unique.has(u) and unique.size() < 8:
				unique.append(u)
		request_attack(multiplayer.get_remote_sender_id(), unique, heavy, clampi(combo_step, 0, 9), riposte, false, airborne, bash)


enum CutCue { DEFAULT, HIT, BLOCK }

## Host: works out the damage (doc 2.2) for each monster hit. Returns total damage dealt.
## spin = the Whirlwind perk: a heavy hit on everything around you, no target limit.
## bash = a shield bash while blocking (owner, chat 16): hits with the best shield carried, not the weapon in hand.
func request_attack(peer: int, uids: PackedInt32Array, heavy: bool, combo_step: int, riposte: bool, spin: bool = false, airborne: bool = false, bash: bool = false) -> int:
	var ps := auth.get_player(peer)
	if ps == null:
		return 0
	var item := ps.selected_item()
	var hand := ps.hand_slot()
	if bash:
		heavy = false
		combo_step = 0
		hand = _shield_slot(ps)
		if hand < 0:
			return 0  # no shield: no bash (stops cheating)
		item = ps.inventory.get_slot(hand).get("id", "")
	var w := Combat.weapon_of(item)
	var tier := maxi(Items.tier(item), 0)
	var wd: Dictionary = Combat.WEAPONS[w]
	if heavy and not spin and not Combat.has_heavy(w, tier):
		heavy = false  # (one-handed and stone great weapons have none: owner, chat 16)
	if not heavy and combo_step >= Combat.combo_hits(w, tier):
		combo_step = 0  # (a stone sword, mace or spear has no finisher: owner, chat 16)
	var opening := not DwarfRig.iron_trial and not heavy and not spin and not bash and combo_step == 0 and auth.sword_and_shield(ps)
	var finisher := not heavy and not bash and Combat.is_finisher(w, tier, combo_step)
	var gb := Gems.bonus(ps.inventory.get_slot(hand))
	var elem := {}
	for e in ["fire", "frost", "poison"]:
		if gb.has(e):
			elem[e] = gb[e]
	var buff: float = gb.get("keen", 0.0) + (gb.get("bash", 0.0) if w == "shield" else 0.0)
	var armor_weapon_mult := ps.armor_weapon_multiplier(item)
	var total := 0
	var n := 0
	var max_targets := 99 if spin else max_targets_for(w) + ps.progress.extra_targets(w)  # Axe ★50, Spear ★50
	var sweep := DwarfRig.iron_trial and w in ["axe_2h","mace_2h"]
	if sweep:
		max_targets = maxi(5,max_targets)
	for uid in uids:
		var m: Monster = monsters.get(uid)
		if m == null or not m.is_alive():
			continue
		if ps.node.global_position.distance_to(m.global_position) > wd.reach + 2.0:
			continue  # too far: ignore (stops cheating and lag weirdness)
		n += 1
		if n > max_targets:
			break
		var blocked := _shield_blocks(m, ps.node.global_position, heavy)
		if m.data.get("shield_front", false) and blocked:
			if opening:
				_ev_shield_block.rpc(0, m.global_position, ps.node.global_position)
			_ev_note.rpc(m.uid, "Blocked!")
			continue
		var sneak: bool = m.state in [Monster.State.IDLE, Monster.State.WANDER, Monster.State.SLEEP]
		var was_stunned := m.stun.is_stunned()  # (F594 step 3: a heavy hit or finisher on a stunned one knocks it down)
		var crush := (heavy or finisher) and m.stun.take_crush()  # (the combo finisher Crushes too: owner, chat 16)
		var exposed := m.is_down() or m.is_behind(ps.node.global_position)  # (F594 step 4: an earned crit)
		var earned := exposed or m.stun.is_stunned()
		var sit := Combat.situation(sneak, m.stun.is_stunned(), crush, riposte, exposed)
		var mult := 0.6 if (w == "axe" and n >= 2) else 1.0 * (Vitals.EXHAUST_WEAK if ps.node and ps.node.has_method("is_exhausted") and ps.node.is_exhausted() else 1.0)  # F1300: worn out hits weaker (his game tells the host)
		var dist: float = ps.node.global_position.distance_to(m.global_position)
		var star: float = ps.progress.star_damage_bonus(w, {combo_step = combo_step, riposte = riposte, stunned = m.stun.is_stunned(),
			shelled = float(m.stats().get("armor", 0.0)) >= 20.0, airborne = airborne,
			tip = dist >= wd.reach * ps.progress.reach_mult(w) * 0.8})  # skills.md ★ perks
		var dmg := roundi(Combat.damage(w, heavy, tier, _pierced(ps, m, w), combo_step, sit, Items.boost(item), Upgrades.bonus(ps.inventory.get_slot(hand)), buff + auth.damage_boost(ps, m.kind) + ps.progress.weapon_damage_bonus(w) + _perk_buff(ps, peer, m, w) + star, elem, armor_weapon_mult) * mult)
		# Crits are earned, never luck (F594 step 4, owner): from behind, stunned or knocked down (the ×1.75 is in `sit`).
		# The number itself shows it: bigger, red, with a "!" (F788).
		var crit := earned
		if riposte and ps.progress.riposte_crits(w) and not earned:  # Sword ★100: a perfect parry's counter is a critical
			dmg = roundi(dmg * Combat.CRIT_MULT)
			crit = true
		if bash:  # F841 (owner, Nov 24): a bash barely hurts; it shoves them away, harder the lower your health
			dmg = maxi(1, roundi(dmg * BASH_DAMAGE))
			crit = false
		if blocked:
			dmg = roundi(dmg * SHIELD_BLOCK)
			_ev_note.rpc(m.uid, "Blocked!")
		total += dmg
		_gem_buildup(m, gb)
		var stun: float = Combat.stun_value(w, heavy, tier, combo_step) * (1.0 + gb.get("stun", 0.0) + (gb.get("bash_stun", 0.0) if bash else 0.0)) * (ps.progress.heavy_stun_mult() if heavy else 1.0) * ps.progress.skill_stun_mult(w)
		if Progression.weapon_skill(w) == "mace" and ps.progress.has_star("mace", 75) and float(m.stats().get("armor", 0.0)) >= 20.0:
			stun *= 1.25  # Mace ★75: armored enemies stagger
		if m.data.get("boss", false) and not (heavy or finisher or riposte):
			stun = 0.0  # F594 step 5: a boss's meter fills only from heavy hits, finishers and parries (no light-hit stun lock)
		if heavy and Progression.weapon_skill(w) == "warhammer" and ps.progress.has_star("warhammer", 100):
			stun += 999.0  # Warhammer ★100: the slam knocks them down
		if not heavy and Progression.weapon_skill(w) == "spear" and ps.progress.has_star("spear", 25):
			var away := (m.global_position - ps.node.global_position) * Vector3(1, 0, 1)
			if away.length() > 0.01:
				m.knock(away.normalized() * 3.0)  # Spear ★25: a poke pushes them back
		var cue := CutCue.DEFAULT
		if opening:
			cue = CutCue.BLOCK if blocked else CutCue.HIT
		_hurt_monster(m, peer, dmg, stun, Combat.effect(wd.type, m.stats()), crit, finisher, cue)
		var shove := (m.global_position - ps.node.global_position) * Vector3(1, 0, 1)
		if sweep and m.can_knock_down() and not m.is_down() and not m.data.get("boss",false):
			var impulse := (9.0 if heavy else 6.5) / maxf(1.,float(m.data.size))
			if impulse > m._knock.length():
				m.knock(shove.normalized()*impulse)
		if bash and m.is_alive() and shove.length() > 0.01 and not m.data.get("boss", false):  # (after the hurt: its small push would replace this)
			var low := 1.0 - clampf(ps.vitals.health / maxf(1.0, ps.vitals.max_health()), 0.0, 1.0)
			m.knock(shove.normalized() * lerpf(BASH_PUSH, BASH_PUSH_LOW, low) / maxf(1.0, float(m.data.get("size", 1.0))))
		# F594 step 3: a heavy hit or the finisher on an already stunned normal creature knocks it down; so does a finisher
		# once it is badly hurt (F607/F617: below 50% HP; at full health they fight back). Elites and bosses only stun.
		if not bash and m.can_knock_down() and ((heavy or finisher) and was_stunned or finisher and m.hp <= m.max_hp() * 0.5):
			var away_fin := (m.global_position - ps.node.global_position) * Vector3(1, 0, 1)
			if away_fin.length() > 0.01:
				m.knock(away_fin.normalized() * 14.0 / maxf(1.0, float(m.data.get("size", 1.0))))
			knock_down_monster(m, KNOCKDOWN_TIME)
	auth.heal(peer, total * gb.get("leech", 0.0))
	if heavy and Progression.weapon_skill(w) == "axe" and ps.progress.has_star("axe", 100) and n > 0:
		auth.give_stamina(peer, 6.0 * mini(n, max_targets))  # Axe ★100: a heavy sweep gives stamina back per enemy
	if total > 0:
		auth.wear_slot(ps, hand)  # a swing that hit something wears the weapon once (a bash: the shield)
	return total


## The Prop Warden's plank shield (owner, Nov 21): a hit from the front does only this much, unless it is a heavy
## swing or he is stunned. Get round him (or stun him) to hurt him properly.
const SHIELD_BLOCK := 0.2
const BASH_DAMAGE := 0.2  ## a shield bash does a fifth of the shield's damage (F841: it was 20+ on beetles)
const FLINCH_PUSH := 2.9  ## F594 step 2: the smallest hit's push (m/s): it slides back ~0.3 m (v² / 2×14 slow-down)
const FINISHER_PUSH := 6.5  ## ... the combo finisher's shove: ~1.5 m back
const KNOCKDOWN_TIME := 2.5  ## F594 step 3: seconds a knocked-down creature lies there (free hits), then gets up
const FINISHER_STOP := 0.15  ## ... and both fighters freeze this long on it (a normal hit: HIT_STOP)
const BASH_PUSH := 7.0  ## the bash's shove (m/s) at full health ...
const BASH_PUSH_LOW := 16.0  ## ... and when nearly dead: shove them further away (owner F841)


func _shield_blocks(m: Monster, from: Vector3, heavy: bool) -> bool:
	if (heavy or m.stun.is_stunned()) and not m.data.get("shield_front", false):
		return false
	if not m.data.get("front_shield", false) or m.model == null or not m.raising.is_empty():
		return false  # (during his Rally Slam the plank is up over his head: hit him now)
	if m.data.get("ghost", false) and (m.state == Monster.State.RECOVER or (m.rig is GhostRig and m.rig.shield_open())):
		return false  # F850: the Shield-Brother's shield drops after each swing and after his charge: hit him then
	if m.data.get("shield_drops", false) and (m.state == Monster.State.RECOVER or (m.rig and m.rig.shield_lowered())):
		return false
	var to_me := (from - m.global_position) * Vector3(1, 0, 1)
	var ahead := -m.model.global_transform.basis.z * Vector3(1, 0, 1)
	if m.data.get("shield_front", false):
		if not (m.rig is CreatureRig) or m.rig.shield == null or m.rig.shield.influence < 0.5:
			return false
		# Match the rear opening to the backstab angle, following the shield through the spin.
		ahead = m.rig.shield.facing()
		return to_me.normalized().dot(ahead.normalized()) >= -0.25
	if to_me.length() < 0.01 or ahead.length() < 0.01:
		return false
	return to_me.normalized().dot(ahead.normalized()) > 0.3


## Host: the slot of the shield a bash hits with: the equipped one, else the best on the hotbar (-1 = none).
func _shield_slot(ps: GameAuthority.PlayerState) -> int:
	var eq := ps.inventory.worn_slot("shield")  # (-1 = none worn, F825)
	if Items.kind(ps.inventory.get_slot(eq).get("id", "")) == "shield":
		return eq
	var best := -1
	for i in Inventory.HOTBAR_SIZE:
		var id: String = ps.inventory.get_slot(i).get("id", "")
		if Items.kind(id) == "shield" and (best < 0 or Items.rank(id) > Items.rank(ps.inventory.get_slot(best).get("id", ""))):
			best = i
	return best


## Perk damage on top (owner's tree, Nov 19): Warrior's Grip, Steady Aim, Berserker, Pack Hunters.
func _perk_buff(ps: GameAuthority.PlayerState, peer: int, m: Monster, w: String) -> float:
	var b := ps.progress.perk_damage_bonus(w)
	if ps.low_health and ps.progress.perk_rank("berserker") > 0:
		b += 0.20
	var r := ps.progress.perk_rank("pack_hunters")
	if r > 0:
		for other in m.hit_by:
			if other != peer and _clock - m.hit_by[other] <= 5.0:
				b += 0.05 * r
				break
	return b


## The monster's stats with part of its armor ignored (Armor Breaker perk, Mace skill, Crossbow ★100).
func _pierced(ps: GameAuthority.PlayerState, m: Monster, w: String = "") -> Dictionary:
	var st := m.stats()
	var pierce := minf(0.9, ps.progress.armor_pierce() + ps.progress.skill_armor_pierce(w))
	if pierce > 0.0:
		st = st.duplicate()
		st.armor = st.get("armor", 0.0) * (1.0 - pierce)
	return st


## Whirlwind perk: spin and hit every living monster within 3.5 m.
func whirlwind(peer: int) -> int:
	var ps := auth.get_player(peer)
	if ps == null:
		return 0
	var uids := PackedInt32Array()
	for m: Monster in monsters.values():
		if m.is_alive() and m.global_position.distance_to(ps.node.global_position) <= 3.5:
			uids.append(m.uid)
	return request_attack(peer, uids, true, 0, false, true)


## Ember/Rime/Blight gems in a weapon add buildup on every hit.
## Bog Jade / Forge Garnet / Frost Sapphire in a weapon: a chance on every hit to add a whole stack.
func _gem_buildup(m: Monster, gb: Dictionary) -> void:
	for k in ["poison", "burn", "chill"]:
		if randf() < gb.get(k + "_chance", 0.0):
			m.add_buildup(k, Ailments.FULL)


## Host: one hit lands on a monster (sword, bolt...).
## eff: how it takes this damage type (Combat.effect): the colour of the hit's number.
func _hurt_monster(m: Monster, peer: int, dmg: int, stun_amount: float, eff := 0, crit := false, finisher := false, cue := CutCue.DEFAULT) -> void:
	# Rock Beetle: its back is soft (owner: charge, sidestep, hit it from behind).
	var back: float = m.data.get("soft_back", 0.0)
	var hitter: Node3D = player_node(peer)
	if back > 0.0 and hitter:
		if m.is_behind(hitter.global_position):
			dmg = roundi(dmg * back)
			_ev_note.rpc(m.uid, "Weak spot!")
	# Rock Snail: hiding in its shell = 90% less damage; it hides when its health drops to half, and again at 10%.
	var shell: Dictionary = m.data.get("shell_hide", {})
	if not shell.is_empty() and m.shell_left > 0.0:
		dmg = maxi(1, roundi(dmg * (1.0 - shell.cut)))
	# F1268 (owner, Dec 8: "he takes a lot of damage while he's stunned and lying down"): a boss with down_cut takes
	# less while he lies stunned (the Master of the Works: half).
	var down_cut: float = m.data.get("down_cut", 0.0)
	if down_cut > 0.0 and m.stun.is_stunned():
		dmg = maxi(1, roundi(dmg * (1.0 - down_cut)))
	# F1305: the Chain Warden off balance after a missed Hook Throw: the punish window (more damage and stun, and
	# every hit there knocks him back with the finisher's push and freeze)
	if float(m.get_meta("off_balance_until", -1.0)) > _clock:
		dmg = roundi(dmg * OFF_BALANCE_DAMAGE)
		stun_amount *= OFF_BALANCE_STUN
		finisher = true
	var hp_before := m.hp
	m.hp -= dmg
	if not m.raising.is_empty() and m.hp > 0.0:
		cancel_raise(m)  # a hit during the Rally Slam calls it off (owner, Nov 21)
	if not shell.is_empty() and m.shell_left <= 0.0 and m.hp > 0.0 and m.shell_hits < shell.at.size() 			and m.hp <= m.max_hp() * float(shell.at[m.shell_hits]):
		while m.shell_hits < shell.at.size() and m.hp <= m.max_hp() * float(shell.at[m.shell_hits]):
			m.shell_hits += 1  # (a big hit past both marks uses both: it hides once)
		m.shell_left = shell.seconds
		monster_shell(m, true)
	m.last_hitter = peer
	m.hit_by[peer] = _clock
	m.stun.add(stun_amount)
	m.hurt_by_someone()  # (it follows you out of its room for a while: F572)
	m.alert(peer)
	alert_pack(m, peer, true)
	var hitter_ps := auth.get_player(peer)
	if hitter_ps:
		auth.give_xp(peer, 1, Progression.weapon_skill(Combat.weapon_of(hitter_ps.selected_item())))
	# A push away from the hitter (owner, Nov 18, "juicy hits"): stronger for big hits, weaker for big creatures.
	var from := hitter.global_position if hitter else m.global_position
	if hitter and not m.shell_shut and m.shell_left <= 0.0 and not (m.rig != null and m.rig.knocked_down) and not m.is_down():  # (a snail in his shell is a heavy stone; don't slide knocked-down skeletons: they can't be hit while moving, and teleport when collision is restored)
		var away := (m.global_position - from) * Vector3(1, 0, 1)
		if away.length() > 0.01:
			# F594 step 2: every hit rocks it back a small step (~0.3 m); the combo's last blow shoves it hard (~1.5 m).
			var push := FINISHER_PUSH if finisher and not m.data.get("boss", false) else clampf(FLINCH_PUSH + dmg * 0.05, FLINCH_PUSH, 5.0)
			m.knock(away.normalized() * push / maxf(1.0, float(m.data.get("size", 1.0))))
	_ev_hit.rpc(m.uid, dmg, from, peer, eff, crit, m.hp <= 0.0, finisher, cue)  # (the host decides the kill: F800)
	if m.hp <= 0.0:
		_kill(m, peer)
	else:
		m.knocked_off()  # up on a wall or ceiling: any hit knocks it down (a snail lands dazed on its shell, F475)
		monster_changed(m)
		if m.data.get("ghost", false):
			var spot := Ghost.jump_after_hit(m, hp_before, auth.world.maker if auth and auth.world else null, hitter)
			if spot != Vector3.INF:
				ghost_fade(m, spot)
			elif Ghost.jump_owed(m, hp_before):
				m.set_meta("ghost_jump_owed", 0.0)  # no room behind you right now: it tries again as it chases you


# ================================================================== friendly fire (doc 2.7)

## Our swing (or bolt) hit a friend. Half damage as if they had no armor, half elemental buildup,
## never stun or knockdown.
func ask_hit_friend(target: int, heavy: bool, bolt: String = "", dist: float = 0.0) -> void:
	if auth.is_host():
		request_hit_friend(auth.local_peer_id(), target, heavy, bolt, dist)
	else:
		_rpc_hit_friend.rpc_id(1, target, heavy, bolt, dist)


@rpc("any_peer", "reliable")
func _rpc_hit_friend(target: int, heavy: bool, bolt: String, dist: float) -> void:
	if auth.is_host() and is_finite(dist):
		request_hit_friend(multiplayer.get_remote_sender_id(), target, heavy, bolt, dist)


func request_hit_friend(peer: int, target: int, heavy: bool, bolt: String = "", dist: float = 0.0) -> int:
	var ps := auth.get_player(peer)
	var tp := auth.get_player(target)
	if not auth.friendly_fire() or ps == null or tp == null or peer == target or tp.dying:
		return 0
	var item := ps.selected_item()
	var w := Combat.weapon_of(item)
	var tier := maxi(Items.tier(item), 0)
	if _clock < _ff_ready.get(peer, 0.0):
		return 0  # faster than the weapon can swing: not a real hit
	var gap := ps.node.global_position.distance_to(tp.node.global_position)
	var armor_weapon_mult := ps.armor_weapon_multiplier(item)
	var dmg := 0.0
	var buildup := {}
	if bolt != "":
		if w != "crossbow" or not Combat.BOLTS.has(bolt) or gap > Combat.BOLT_MAX + 2.0:
			return 0
		_ff_ready[peer] = _clock + Combat.RELOAD[clampi(tier, 0, 4)] * 0.8  # one bolt per reload
		dmg = Combat.shot_damage(heavy, tier, bolt, {armor = 0}, gap, 1.0, Items.boost(item), {}, armor_weapon_mult)
		for k in BOLT_BUILDUP.get(bolt, {}):
			buildup[k] = BOLT_BUILDUP[bolt][k] * Combat.FRIENDLY_FIRE
	else:
		if w == "crossbow" or gap > Combat.WEAPONS[w].reach + 1.5:
			return 0
		dmg = Combat.damage(w, heavy, tier, {armor = 0}, 0, 1.0, Items.boost(item), 0.0, 0.0, {}, armor_weapon_mult)
		_ff_ready[peer] = _clock + Combat.WEAPONS[w].light_speed * 0.8
	var dealt := roundi(dmg * Combat.FRIENDLY_FIRE)
	auth.hurt(target, dealt, buildup)
	return dealt


# ================================================================== crossbow (doc 3.6)

## Our bolt flew from `from` to `point` (and hit monster `uid`, or -1). The host judges it.
func ask_shoot(bolt: String, aimed: bool, uid: int, from: Vector3, point: Vector3) -> void:
	if auth.is_host():
		request_shoot(auth.local_peer_id(), bolt, aimed, uid, from, point)
	else:
		_rpc_shoot.rpc_id(1, bolt, aimed, uid, from, point)


@rpc("any_peer", "reliable")
func _rpc_shoot(bolt: String, aimed: bool, uid: int, from: Vector3, point: Vector3) -> void:
	if auth.is_host() and from.is_finite() and point.is_finite():
		request_shoot(multiplayer.get_remote_sender_id(), bolt, aimed, uid, from, point)


## Host: takes the bolt, shows its flight to everyone, and hurts the monster it hit.
## shortcut: the bolt hits instantly (no flight time or drop); upgrade if long shots feel too easy.
func request_shoot(peer: int, bolt: String, aimed: bool, uid: int, from: Vector3, point: Vector3) -> int:
	var ps := auth.get_player(peer)
	if ps == null or Combat.weapon_of(ps.selected_item()) != "crossbow" or not Combat.BOLTS.has(bolt):
		return 0
	if from.distance_to(ps.node.global_position) > 6.0 or not ps.inventory.remove(bolt, 1):
		return 0
	var dist := from.distance_to(point)
	if dist > Combat.BOLT_MAX:
		point = from + (point - from).normalized() * Combat.BOLT_MAX
		dist = Combat.BOLT_MAX
	_ev_shot.rpc(from, point, bolt)
	var b: Dictionary = Combat.BOLTS[bolt]
	var dealt := 0
	var m: Monster = monsters.get(uid)
	if aimed and dodges_aim(m) and (blinked_away(m) or request_ghost_dodge(peer, uid)):
		m = null  # F1369: an aimed bolt at a ghost: it is already behind you, the bolt flies through the empty air
	var near_line := false
	if m:
		var seg := point - from
		var t := clampf((m.global_position - from).dot(seg) / maxf(seg.length_squared(), 0.001), 0.0, 1.0)
		near_line = (from + seg * t).distance_to(m.global_position + Vector3.UP * 0.5 * m.data.size) < 1.5 + m.data.size
		# shortcut: no host-side rock check (the host may not have that rock loaded); add one if cheating shows up.
	if m and m.is_alive() and near_line and m.global_position.distance_to(point) < 2.0 + m.data.size * 1.5:
		if m.data.get("shield_front", false) and _shield_blocks(m, from, aimed):
			_ev_note.rpc(m.uid, "Blocked!")
			return 0
		var tier := maxi(Items.tier(ps.selected_item()), 0)
		var gb := Gems.bonus(ps.inventory.get_slot(ps.hand_slot()))  # crossbow gems ride on every bolt
		var elem := {}
		for e in ["fire", "frost", "poison"]:
			if gb.has(e):
				elem[e] = gb[e]
		var sneak: bool = m.state in [Monster.State.IDLE, Monster.State.WANDER, Monster.State.SLEEP]
		var exposed := m.is_down() or m.is_behind(ps.node.global_position)  # (F594 step 4: an earned crit)
		var crit := exposed or m.stun.is_stunned()
		var sit := Combat.situation(sneak, m.stun.is_stunned(), false, false, exposed)
		var item := ps.selected_item()
		var shot_bonus: float = gb.get("keen", 0.0) + Items.boost(item) + auth.damage_boost(ps, m.kind) + ps.progress.weapon_damage_bonus("crossbow") + _perk_buff(ps, peer, m, "crossbow")
		dealt = Combat.shot_damage(aimed, tier, bolt, _pierced(ps, m, "crossbow"), dist, sit, shot_bonus, elem, ps.armor_weapon_multiplier(item))
		var stun_amount: float = (Combat.stun_value("crossbow", aimed, tier) + b.get("stun", 0.0)) * (1.0 + gb.get("stun", 0.0))
		if m.data.get("boss", false) and not aimed:
			stun_amount = 0.0  # F594 step 5: only an aimed (heavy) shot stuns a boss
		for k in BOLT_BUILDUP.get(bolt, {}):
			m.add_buildup(k, BOLT_BUILDUP[bolt][k])
		_gem_buildup(m, gb)
		_hurt_monster(m, peer, dealt, stun_amount, Combat.effect(String(Combat.BOLTS.get(bolt, Combat.BOLTS.bolt_stone).get("type", "pierce")), m.stats()), crit)
		auth.heal(peer, dealt * gb.get("leech", 0.0))
	if b.has("glow"):
		_ev_glow_bolt.rpc(point, b.glow)
	elif dealt > 0 and ps.progress.has_star("crossbow", 75) and randf() < 0.3:
		var back := ps.inventory.add(bolt, 1)  # Crossbow ★75: the bolt comes back to you
		if back > 0:
			auth.spawn_drop(bolt, back, ps.node.global_position + Vector3.UP)
	elif randf() < 0.5:
		auth.spawn_drop(bolt, 1, point + (from - point).normalized() * 0.4)  # half the bolts can be picked up again
	return dealt


const BOLT_BUILDUP := {"bolt_ember": {burn = 40.0}, "bolt_rime": {chill = 40.0}, "bolt_blight": {poison = 50.0}}


## Everyone: a bolt flies (a thin dart that zips along the line).
@rpc("authority", "call_local", "reliable")
func _ev_shot(from: Vector3, to: Vector3, bolt: String) -> void:
	var dart := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.022, 0.022, 0.32)  # F926 (owner, Nov 27): bolts were way too big (was 4 x 4 x 50 cm)
	dart.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Items.color(bolt)
	mat.emission_enabled = true
	mat.emission = Items.color(bolt)
	mat.emission_energy_multiplier = 0.8
	dart.material_override = mat
	_root.add_child(dart)
	dart.global_position = from
	if from.distance_to(to) > 0.1:
		dart.look_at_from_position(from, to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	var tw := dart.create_tween()
	tw.tween_property(dart, "global_position", to, from.distance_to(to) / Combat.BOLT_SPEED)
	tw.tween_callback(dart.queue_free)
	Sfx.play("clink", to, -10.0, 1.4)


## Everyone: a glow bolt stuck here and lights a 6 m circle for a minute.
@rpc("authority", "call_local", "reliable")
func _ev_glow_bolt(at: Vector3, seconds: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(0.6, 0.9, 1.0)
	l.omni_range = 6.0
	l.light_energy = 1.6
	GraphicsSettings.cheap_light(l, 40.0)  # (F417, Dec 3: off smoothly when far away)
	_root.add_child(l)
	l.global_position = at
	get_tree().create_timer(seconds).timeout.connect(l.queue_free)


## F604: every weapon can hit up to 3 targets per swing; sweeps hit everything in arc.
static func max_targets_for(w: String) -> int:
	if Combat.WEAPONS[w].get("sweep", false) or w == "mace_2h":
		return 99
	return 3


func _kill(m: Monster, peer: int) -> void:
	var dc: Dictionary = m.data.get("death_cloud", {})
	if not dc.is_empty() and not m.ailments.has("burn"):  # a fire kill burns the spores away
		spawn_cloud(m.global_position + Vector3.UP * 0.5, dc.radius, dc.time, dc.rate, 0.0)
	var xp: int = m.data.xp * (Monsters.LEADER.xp if m.leader else 1) * (Monsters.VARIANT_STATS.xp if m.variant != "" else 1)
	# Everything that dies turns to stone (owner, Nov 18): nothing drops now; its loot is locked inside the statue and
	# comes out when you mine it (with its stone, and 1 in 50 a gem).
	var loot := []
	if m.variant != "":
		var v: Dictionary = Monsters.VARIANTS[m.variant]
		loot.append([v.crystal, v.count])
		if randf() < 0.15 * (1.0 + (auth.get_player(peer).progress.perk_rank("monster_scavenger") * 0.25 if auth.get_player(peer) else 0.0)):
			loot.append([Gems.item_id(Gems.VARIANT_GEM[m.variant]), 1])
		if m.variant == "violet" and CaveMaker.biome_at(m.global_position) == "fungal" and randf() < 0.005:
			loot.append([Gems.item_id("shiftstep"), 1])
	for pid in auth.players:  # kills give XP to everyone nearby (progression doc 7.2)
		if auth.players[pid].node.global_position.distance_to(m.global_position) < 30.0 or pid == peer:
			var pr: Progression = auth.players[pid].progress
			var was := pr.hunter_rank(m.kind)
			pr.add_kill(m.kind)  # kill counts: everyone who shares the XP shares the kill
			if pr.hunter_rank(m.kind) > was:
				auth.tell(pid, "%s! +%d%% damage against %s." % [Progression.hunter_title(m.kind, was + 1),
					roundi(Progression.HUNTER_BONUS[was + 1] * 100), Monsters.LIST[m.kind].name])
			auth.give_xp(pid, xp, Progression.weapon_skill(Combat.weapon_of(auth.players[pid].selected_item())))
	var killer := auth.get_player(peer)
	if killer:
		auth.heal(peer, killer.progress.perk_rank("last_swing") * 3.0)  # Last Swing
	var more := (killer.progress.extra_drop_chance() + auth.boost_total(killer, "extra_drops")) if killer else 0.0  # Monster Scavenger, food
	for d in m.data.drops:
		var times := (2 if m.leader else 1) + (1 if randf() < more else 0)
		for t in times:
			if randf() < d[2]:
				loot.append([d[0], d[1]])
	if m.data.get("boss", false) and randf() < Gems.BOSS_CHANCE:
		loot.append([Gems.item_id(Gems.roll()), 1])  # a boss: 50% a Rough gem in its statue (gems.md)
	if m.leader and randf() < 0.1:
		var rune := auth.rune_slab.pick_drop(GameAuthority.rune_biome_at(m.global_position), [randf(), randf(), randf(), randf()])
		if rune != "":
			loot.append(["rune_" + rune, 1])
	if m.data.get("boss", false):
		auth._ev_stinger.rpc("boss_defeated")  # everyone hears the short boss-down sound (owner, Nov 25)
		if not m.data.get("mini_boss", false):  # F1130: a dungeon's own boss gives the king's page (+ a seal piece)
			loot.append_array(auth.quest_boss_beaten(auth.dungeon_at(m.global_position)))
		if m.kind == "iron_king":
			auth.king_freed(m.global_position + Vector3.UP * 0.5)  # F1131/F1319: he drops the King's Key (for the whole group)
	if m.data.has("key") and auth.keys != null:  # a key-keeper (the Shield-Brother): its dungeon key falls where it died
		auth.keys.drop_key(String(m.data.key), m.global_position + Vector3.UP * 0.5)
	var room: Dictionary = _rooms.get(m.pack_id, {})
	if not room.is_empty():
		room.alive.erase(m.uid)
		if room.alive.is_empty():
			room.cleared_at = _clock
	if m.data.get("ghost", false) or m.data.get("loose_loot", false):  # a ghost fades into mist / a King's Guard sinks away (F985): no stone body, its loot falls where it was
		for d in loot:
			auth.spawn_drop(d[0], d[1], m.global_position + Vector3.UP * 0.5)
		_ev_remove.rpc(m.uid, -1)
		return
	_ev_remove.rpc(m.uid, add_statue(m, loot))


# ================================================================== monsters attacking us

## Everyone: a monster starts an attack. Only the target's own computer judges it.
@rpc("authority", "call_local", "reliable")
func _ev_tell(uid: int, target: int, tell: float, dmg: float, reach: float, crushing: bool, kd: bool, attack_name: String, buildup: Dictionary = {}, charge: bool = false, shield_stops: bool = false, knock: float = 1.5, bolt: float = 0.0, ring: float = 0.0, daze_after: float = 0.0, pour: float = 0.0, slam: float = 0.0, again: bool = false) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		m.show_tell(tell, attack_name, player_node(target), again)
	if auth.is_host():
		_parry_ok[uid] = target  # only this player may parry this swing, once
		_block_ok[uid] = target
	if pour > 0.0:
		if m:  # (F1252: the spike blocks sink from the wind-up until the metal has cooled and sunk away)
			var held_room := String(pour_info(m).get("room", ""))
			if held_room != "":
				_pour_hold[held_room] = Time.get_ticks_msec() / 1000.0 + maxf(0.0, tell) + pour + POUR_COOL + 1.0
		# The Forge Foreman's Molten Pour (F982): no hit now. When the wind-up ends the Heart's floor floods on every
		# computer; the host burns whoever stands on that floor while it glows (the raised blocks are safe).
		if tell <= 0.0:
			molten_pour(uid, pour, dmg, buildup, daze_after)
		else:
			get_tree().create_timer(tell, false, true).timeout.connect(molten_pour.bind(uid, pour, dmg, buildup, daze_after))
		return
	if slam > 0.0:
		# The Master of the Works' Rage Slams (F1094): no hit now. When each wind-up ends his hammer hits the floor and a
		# shock ring rolls out from him (the Hammerfall ring: jump it); every computer checks only its own dwarf.
		var sh := {uid = uid, damage = dmg, reach = 0.0, crushing = false, kd = true, name = attack_name, buildup = buildup,
			charge = false, shield_stops = false, knock = knock, ranged = true, wave = true}
		get_tree().create_timer(maxf(0.01, tell), false, true).timeout.connect(rage_slam.bind(uid, slam, sh))
		if m and m.has_method("_leap_look"):  # (F1275, owner Dec 8: rings only come from a jump, so every slam is a hop)
			m._leap_look(maxf(0.01, tell), minf(RAGE_HOP, maxf(0.01, tell) * 0.6), RAGE_HOP_HIGH)
		return
	if ring > 0.0:
		# The Bell-Ringer's bell strike (F980): no hit now. When the wind-up ends the bell rings on every computer; a
		# wave goes out all round, and each computer checks only its own dwarf (anyone near, not only the target).
		var wave := {uid = uid, damage = dmg, reach = 0.0, crushing = true, kd = true, name = attack_name, buildup = buildup,
			charge = false, shield_stops = false, knock = knock, ranged = true, wave = true}
		if tell <= 0.0:
			ring_wave(uid, ring, wave, daze_after)
		else:
			get_tree().create_timer(tell, false, true).timeout.connect(ring_wave.bind(uid, ring, wave, daze_after))
		return
	if bolt > 0.0 and dmg > 0.0:
		# A thrown bolt (the Barrow Keeper's rune bolt, F906): no hit now. When the wind-up ends every computer throws
		# its own copy at the target; each computer judges only its own dwarf, when the bolt really reaches him.
		var hit := {uid = uid, damage = dmg, reach = 0.0, crushing = crushing, kd = kd, name = attack_name, buildup = buildup,
			charge = false, shield_stops = shield_stops, knock = knock, ranged = true}
		if tell <= 0.0:
			throw_bolt(uid, target, bolt, hit)
		else:
			get_tree().create_timer(tell, false, true).timeout.connect(throw_bolt.bind(uid, target, bolt, hit))
		return
	if m and dmg > 0.0 and attack_named(m, attack_name).get("chain_combo", false):
		# The Chain Warden's 1-2 (F1315): no hit at the wind-up's end. His chain sweeps low round him; it hits our
		# dwarf (anyone near, not only his target) when it really passes him with his feet low (_chain_check).
		_incoming.append({uid = uid, at = _clock + tell, chain_from = _clock, damage = dmg, reach = 0.0, crushing = crushing,
			kd = kd, name = attack_name, buildup = buildup, charge = false, shield_stops = shield_stops, knock = knock})
		return
	var splash := float(attack_named(m, attack_name).get("splash", 0.0)) if m else 0.0
	if splash > 0.0:  # the Smeltwarden's Ladle Splash (F984): the blow below, then burning puddles where it lands
		get_tree().create_timer(maxf(0.01, tell), false, true).timeout.connect(ladle_splash.bind(uid, attack_name, target))
	var golem := golem_attack(m, attack_name)  # (the Forge Golem, F1305: front-only blows, a fling, the slam's rings)
	if golem.has("quake"):
		get_tree().create_timer(maxf(0.01, tell), false, true).timeout.connect(golem_quake.bind(uid, golem, dmg))
	if target == auth.local_peer_id() and dmg > 0.0:
		var h := {uid = uid, at = _clock + tell, damage = dmg, reach = reach, crushing = crushing, kd = kd, name = attack_name, buildup = buildup, charge = charge,
			shield_stops = shield_stops, knock = knock, run_from = _clock + tell * (1.0 - Monster.CHARGE_RUN_PART)}
		if m and golem.is_empty():
			h.arc = float(attack_named(m, attack_name).get("arc", 0.0))  # (Halfhelm's Shield Bash: only in front of him, F977)
		else:
			h.arc = float(golem.get("arc", 0.0))
			h.fling = bool(golem.get("fling", false))
			if golem.has("blow_reach"):
				h.reach = float(golem.blow_reach)
		var from := sweep_start(m, attack_name, tell, again)
		if from >= 0.0:
			h.sweep_from = _clock + from
			h.at = _clock + tell + SWEEP_PAST
		_incoming.append(h)


## F683/F685 (owner, Nov 22: "the Foreman's spin hits me when the pickaxe isn't touching me"): a spin (the Pick Whirl
## and every other 2H_Melee_Attack_Spin) is judged by its real weapon. Each turn's blow lands on the first frame the
## weapon's hit box touches our dwarf's hurt bubbles while it sweeps round; a turn it never touches misses. One spot
## for all computers: each judges its own dwarf against its own copy of the swing (like the Iron King's blows).
const SWEEP_PAST := 0.08  ## s after a turn's end its weapon still counts (the next turn takes over then)
const SWEEP_GAP := 0.4  ## s: a spin can't hit the same dwarf twice this close together (two turns overlapping)
const SWEEP_PARTS := ["weapon", "charge"]  ## the pick, axe or hammer head; a sweeping shield
var _swept_at := {}  ## uid -> our clock when its spin last hit our dwarf


## Seconds from now the weapon starts sweeping round for this blow, or -1 when it isn't judged by its weapon (not a
## spin, or no hit box on the weapon: the old reach check then). The first turn sweeps only the last part of its
## wind-up (from CreatureRig.WHIRL.x to the impact); a follow turn sweeps the whole time.
static func sweep_start(m: Monster, attack_name: String, tell: float, again: bool) -> float:
	if m == null or m.hit_shapes == null or not String(attack_named(m, attack_name).get("anim", "")).contains("Spin"):
		return -1.0
	var has_weapon := false
	for part: String in SWEEP_PARTS:
		has_weapon = has_weapon or m.hit_shapes.get_part(part) != null
	if not has_weapon:
		return -1.0
	if again:
		return 0.0
	var impact := float(CreatureRig.IMPACT.get("2H_Melee_Attack_Spin", 0.8))
	return maxf(0.0, tell * CreatureRig.WHIRL.x / impact)


## Does monster `m`'s weapon touch our dwarf's hurt bubbles right now?
func weapon_touches(m: Monster, dwarf: Node3D) -> bool:
	var model = dwarf.get("model") if dwarf else null
	var mine: HitShapes = model.get("hit_shapes") if model != null else null
	if m == null or m.hit_shapes == null or mine == null:
		return false
	m.hit_shapes.sync()
	mine.sync()
	return m.hit_shapes.touches(SWEEP_PARTS, mine, spin_reach_down(m))


## F1227 (owner, Dec 8, Sergeant Halfhelm: "his spin doesn't hurt me, I think I'm too short"): a tall creature's spin
## swings at its own chest height, over a dwarf's head. It reaches down by how much taller than 1.4 m it is (at most
## 1.4 m; F1274: was 1 m, which cut the 2.6 m Master of the Works short, so his spin still missed).
static func spin_reach_down(m: Monster) -> float:
	return clampf(float(m.data.get("height", 1.45)) - 1.4, 0.0, 1.4) if m else 0.0


# ================================================================== spore clouds

const CLOUD_COLOR := Color(0.62, 0.72, 0.4, 0.16)
var clouds: Array[Dictionary] = []  ## {pos, radius, left, rate, dps, node}


## Host: a spore cloud appears (everyone sees it; each player's own computer feels it).
## by_player: a Spore Bomb. It poisons monsters, and friends only at half (friendly fire).
func spawn_cloud(pos: Vector3, radius: float, seconds: float, rate: float, dps: float, by_player: bool = false) -> void:
	_ev_cloud.rpc(pos, radius, seconds, rate, dps, by_player)


@rpc("authority", "call_local", "reliable")
func _ev_cloud(pos: Vector3, radius: float, seconds: float, rate: float, dps: float, by_player: bool = false) -> void:
	# A drifting cloud of soft see-through puffs (particles). One shared material, so fading
	# the whole cloud is one change (see _clouds_step).
	var mi := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_texture = Fire._soft_tex()
	mat.proximity_fade_enabled = true  # soft where it meets the ground
	mat.proximity_fade_distance = 0.8
	mat.albedo_color = CLOUD_COLOR if rate > 0.0 else Color(0.85, 0.75, 0.95, CLOUD_COLOR.a)
	var p := GPUParticles3D.new()
	p.amount = 26
	p.lifetime = 3.0
	p.preprocess = 3.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(-Vector3.ONE * radius * 2.0, Vector3.ONE * radius * 4.0)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = radius * 0.55
	pm.gravity = Vector3(0, 0.05, 0)
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.25
	pm.spread = 180.0
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.5
	pm.angle_min = 0.0
	pm.angle_max = 360.0
	pm.scale_min = 0.8
	pm.scale_max = 1.3
	var swell := Curve.new()
	swell.add_point(Vector2(0.0, 0.3))
	swell.add_point(Vector2(0.3, 1.0))
	swell.add_point(Vector2(1.0, 0.7))
	var st := CurveTexture.new()
	st.curve = swell
	pm.scale_curve = st
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2.ONE * radius * 1.1
	q.material = mat
	p.draw_pass_1 = q
	mi.add_child(p)
	mi.set_meta("mat", mat)
	_root.add_child(mi)
	mi.global_position = pos
	clouds.append({pos = pos, radius = radius, left = seconds, total = seconds, rate = rate, dps = dps, node = mi, by_player = by_player})
	Sfx.play("dig_soft", pos, -6.0, 0.6)


func _clouds_step(delta: float) -> void:
	if clouds.is_empty():
		return
	var me := auth.get_player(auth.local_peer_id())
	var still: Array[Dictionary] = []
	for c in clouds:
		c.left -= delta
		if c.left <= 0.0:
			c.node.queue_free()
			continue
		var mat: StandardMaterial3D = c.node.get_meta("mat")
		mat.albedo_color.a = CLOUD_COLOR.a * clampf(c.left / 1.0, 0.0, 1.0)  # fades out in its last second
		c.node.scale = Vector3.ONE * (0.6 + 0.4 * minf(1.0, (c.total - c.left) / 0.5))  # puffs up
		if c.by_player and auth.is_host():
			for m: Monster in monsters.values():
				if m.is_alive() and m.global_position.distance_to(c.pos) < c.radius + 0.5:
					m.add_buildup("poison", c.rate * delta)
					m.hp -= c.dps * delta
					if m.hp <= 0.0:
						_kill(m, 0)
		var friendly: float = (Combat.FRIENDLY_FIRE if auth.friendly_fire() else 0.0) if c.by_player else 1.0
		if friendly > 0.0 and me and me.node and not me.dying and me.node.global_position.distance_to(c.pos) < c.radius + 0.3:
			var ward := (1.0 - me.vitals.buff_total("spore_resist")) * friendly  # Spore Ward Stew halves it
			if _has_mask(me):
				ward *= 0.5  # Spore Mask
			me.vitals.add_ailment("poison", c.rate * delta * ward)
			if c.dps > 0.0:
				me.vitals.take_damage(c.dps * delta * ward)
		still.append(c)
	clouds = still


func _has_mask(ps: GameAuthority.PlayerState) -> bool:
	if ps.inventory.equipped("head") == "spore_mask":
		return true
	for i in Inventory.HOTBAR_SIZE:
		if ps.inventory.get_slot(i).get("id", "") == "spore_mask":
			return true
	return false


func parry_cue_ready(me: GameAuthority.PlayerState) -> bool:
	if _incoming.is_empty() or not (me.node is Dwarf) or me.vitals.is_dead():
		return false
	var dwarf := me.node as Dwarf
	if dwarf.fight == null or not dwarf.fight.can_guard() or dwarf.fight.is_stunned():
		return false
	var defense := dwarf.defense_state()
	if defense.holding or dwarf.is_invulnerable():
		return false
	var shield: bool = defense.shield
	var window := Combat.parry_window(defense.weapon, shield) * me.progress.parry_mult(defense.weapon, shield)
	if shield:
		window *= 1.0 + float(Gems.bonus(Gems.shield_slot(me.inventory)).get("parry_window", 0.0))
	for hit in _incoming:
		var until := float(hit.at) - _clock
		if until <= 0.0 or until > window or hit.get("wave", false) or hit.get("charge", false) or hit.get("ranged", false):
			continue
		var m: Monster = monsters.get(hit.uid)
		if m == null or not m.is_alive() or m.stun.is_stunned():
			continue
		if hit.has("sweep_from") or hit.has("chain_from") or not _in_reach(m, dwarf, float(hit.reach)):
			continue
		var arc := float(hit.get("arc", 0.0))
		if arc > 0.0 and not in_front(m, dwarf.global_position, arc):
			continue
		if (shield or not hit.crushing) and attack_named(m, String(hit.name)).get("parry", "") != "none":
			return true
	return false


func _judge_incoming() -> void:
	if _incoming.is_empty():
		return
	var me := auth.get_player(auth.local_peer_id())
	if me == null:
		_incoming.clear()
		return
	var still: Array[Dictionary] = []
	for hit in _incoming:
		var touched := false
		if hit.has("chain_from"):  # the Chain Warden's 1-2 (F1315): it lands when his chain passes your feet
			var c := _chain_check(hit, me.node)
			if c == "gone":
				continue
			if _clock < float(hit.at):
				still.append(hit)  # (the other swing may still come round)
			if c == "wait":
				continue
			if c == "jumped":
				Sfx.play("swing_light", me.node.global_position + Vector3.UP * 0.3, -2.0, 0.6)
				defended.emit({result = "dodge", damage = 0.0, stun = 0.0, name = hit.name})
				continue
			touched = true
		elif hit.has("sweep_from"):  # a spin: it lands when the weapon really passes through you (F683/F685)
			if _clock < float(hit.sweep_from):
				still.append(hit)
				continue
			touched = _clock - float(_swept_at.get(hit.uid, -INF)) > SWEEP_GAP and weapon_touches(monsters.get(hit.uid), me.node)
			if not touched and hit.at > _clock:
				still.append(hit)
				continue
			if touched:
				_swept_at[hit.uid] = _clock
		elif hit.at > _clock and not _charge_ran_into(hit, me.node):
			still.append(hit)
			continue
		var m: Monster = monsters.get(hit.uid)
		var dwarf := me.node
		var attack_damage := float(hit.damage) * auth.enemy_scale()
		var result := {result = "miss", damage = 0.0, stun = 0.0}
		var near := touched if (hit.has("sweep_from") or hit.has("chain_from")) else (m != null and _in_reach(m, dwarf, hit.reach))
		if near and m and attack_named(m, String(hit.name)).get("duck", false) and dwarf.has_method("crouched") and dwarf.crouched():
			near = false  # F1305: ducked under the Chain Warden's sweep
			Sfx.play("swing_light", dwarf.global_position + Vector3.UP * 1.2, -2.0, 0.7)
		if near and m and float(hit.get("arc", 0.0)) > 0.0 and not in_front(m, dwarf.global_position, float(hit.arc)):
			near = false  # F1305: the Forge Golem's fists only hit in front of him (run round him)
		if near and m and m.rig is GolemRig and String(hit.name).ends_with("Haymaker") and not (m.rig as GolemRig).fist_passed(dwarf.global_position):
			near = false  # F1310: his fist must really pass through you (stepped aside: a miss, no rag doll)
		if m and (hit.get("ranged", false) or (m.is_alive() and not m.stun.is_stunned() and near)):  # (a bolt already reached you)
			if dwarf.has_method("is_invulnerable") and dwarf.is_invulnerable():
				result = {result = "dodge", damage = 0.0, stun = 0.0}
			else:
				var def: Dictionary = dwarf.call("defense_state") if dwarf.has_method("defense_state") else {holding = false, pressed_ago = -1.0, weapon = "fists", shield = false, tier = 0}
				var sb := Gems.bonus(Gems.shield_slot(me.inventory)) if def.shield else {}
				if def.shield:  # Shield skill: stronger, cheaper blocks
					sb = sb.duplicate()
					var shield_id: String = def.get("shield_id", "")
					sb["shield_id"] = shield_id
					sb["shield_projectile"] = hit.get("ranged", false) and not hit.get("wave", false) and not hit.get("king", false)
					if not Combat.SHIELD_PROTECTION.has(shield_id):
						sb["block"] = sb.get("block", 0.0) + Combat.boost_block(Items.boost(shield_id))
					for k in me.progress.block_bonus():
						sb[k] = sb.get(k, 0.0) + me.progress.block_bonus()[k]
				else:
					sb = sb.duplicate()
				sb["parry_mult"] = me.progress.parry_mult(def.weapon, def.shield) * (1.0 + sb.get("parry_window", 0.0))  # Sword ★50, Shield ★100, Edge Quartz
				result = Combat.defend(attack_damage, def.pressed_ago, def.holding, def.weapon, def.shield, def.tier, hit.crushing, sb)
				if result.result == "parry" and m and String(attack_named(m, String(hit.name)).get("parry", "")) == "none":
					# F1190 (owner, Dec 8: "I can still parry the beetle's red charge"): nothing parries it, not even a
					# shield; holding guard only blocks it (roll out of the way instead).
					result = Combat.defend(attack_damage, -1.0, true, def.weapon, def.shield, def.tier, hit.crushing, sb)
				if hit.get("wave", false):
					result = {result = "hit", damage = attack_damage, stun = 0.0, stamina = 0.0}  # a bell's ring goes through any shield (F980)
				if result.result == "hit" and dwarf.get("running") and me.progress.has_star("running", 75) and randf() < 0.2:
					result = {result = "dodge", damage = 0.0, stun = 0.0, stamina = 0.0}  # Running ★75: they miss you on the run
				var swinging: bool = dwarf.get("fight") != null and dwarf.fight._busy > 0.0
				if result.result == "hit" and swinging:
					result.damage *= 1.0 - Gems.bonus(me.inventory.get_slot(me.selected_slot)).get("guard", 0.0)  # Bulwark gem
				if result.result == "block" and def.shield and hit.get("shield_stops", false):
					result.damage = 0.0  # spit: a shield stops it completely (owner, Nov 17)
				if result.result == "block":
					result.sword_block = def.shield and def.weapon == "sword"
					ask_blocked(hit.uid)  # the host wears the shield (and a Blight gem poisons the attacker)
				result.damage *= 1.0 - me.vitals.buff_total("guard_" + Monsters.food_guard(m.kind))  # meat of its kind (food plan)
				result.damage *= 1.0 - me.vitals.gear.get("guard_all", 0.0)  # Stone Amber armor
				me.vitals.take_damage(result.damage)
				if result.result == "hit" and not hit.get("charge", false) and m and result.damage > 0.0 and dwarf.has_method("shove"):
					var away := (dwarf.global_position - m.global_position) * Vector3(1, 0, 1)
					if away.length() > 0.01:
						var hop := float(attack_named(m, String(hit.name)).get("hop", 0.0))  # (F1315: the Warden's punch lifts you a little)
						if hop > 0.0:
							dwarf.shove(away.normalized() * hit.get("knock", 1.5), hop)
						else:
							dwarf.shove(away.normalized() * hit.get("knock", 1.5))  # push away from attacker; charges use charge_shove below
				if dwarf.get("fight") != null and result.result in ["hit", "block"]:  # your stun meter (owner, chat 15)
					dwarf.fight.take_stun(result.damage * DwarfFight.STUN_PER_HIT if result.result == "hit" else attack_damage * DwarfFight.STUN_PER_BLOCK)
				if result.result == "hit" and result.damage > 0.0:
					ask_hit_back(hit.uid, result.damage)  # Edge Quartz / Storm Topaz armor (the host checks)
				# Poison/fire/frost buildup: all of it on a hit, none on a parry. Through a block: fire all of it,
				# frost half, poison none (owner, Nov 20). F1175 (owner, Dec 6): a parried SPIT (the only attack a shield
				# stops) does no damage but still poisons you: you knocked the glob away, some of it still splashed you.
				for kind in hit.get("buildup", {}):
					var share: float = {"hit": 1.0, "block": BLOCK_SHARE.get(kind, 0.5),
						"parry": 1.0 if hit.get("shield_stops", false) else 0.0}.get(result.result, 0.0)
					var started := me.vitals.add_ailment(kind, hit.buildup[kind] * share)
					if started != "":
						result.ailment = started
				if result.stamina > 0.0:
					me.vitals.spend_stamina(result.stamina * me.vitals.action_stamina_scale)  # (F1103: running dry leaves you Exhausted)
					if me.vitals.stamina <= 0.0 and result.result != "parry" and dwarf.has_method("guard_break"):
						dwarf.guard_break()
				if result.result == "hit" and hit.get("fling", false) and result.damage > 0.0:
					ask_fling(hit.uid)  # F1305: the Forge Golem's fist throws you like a rag doll (the host does it)
				elif result.result == "hit" and (hit.kd or hit.get("charge", false)) and dwarf.has_method("knock_down"):  # a charge knocks you down (F234)
					dwarf.knock_down()
				if result.result in ["hit", "block"] and hit.get("charge", false) and dwarf.has_method("shove"):
					dwarf.shove(charge_shove(m, dwarf.global_position))
				if result.result in ["block", "parry"] and def.shield and "shield_blocks" in dwarf:
					dwarf.shield_blocks += 1  # Shield practice (sent to the host with running and jumping)
				if result.result == "parry" and dwarf.has_method("got_parry"):
					dwarf.got_parry()
		result.name = hit.name
		if result.result == "hit" and m and String(attack_named(m, String(hit.name)).get("bolt_look", "")) == "hook":
			ask_hook(hit.uid)  # F1305: the Chain Warden's hook caught us: the host lets him drag us in
		match result.result:
			"parry": _parry_feel(m, dwarf)
			"block":
				if result.get("sword_block", false):
					_shield_clang(dwarf.global_position, m.global_position)
				else:
					Sfx.ui("block_thud", -4.0)
			"hit":
				var charged: bool = hit.get("charge", false)
				var snd := you_hit_sound(m.kind if m else "", result.damage, String(hit.name), charged)
				if snd == "shell_clank":  # a beast's charge rams you: its shell knocks into you, low and heavy (F1335)
					Sfx.ui(snd, 0.0, 0.75)
				elif snd != "":
					Sfx.ui(snd, -2.0)  # a beast's bite: only the dwarf's "oof" (F925)
		defended.emit(result)
		if result.result == "parry" and not hit.get("ranged", false):  # (batting a bolt away doesn't stagger the thrower far off)
			ask_parried(hit.uid, result.stun)
	_incoming = still


# ================================================================== thrown bolts

## Everyone: the monster's wind-up is over, it throws (RuneBolt flies on its own and calls bolt_hit when it reaches
## this computer's dwarf). Nothing if it was stunned, knocked down or killed during the wind-up.
func throw_bolt(uid: int, target: int, speed: float, hit: Dictionary) -> RuneBolt:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or not m.is_inside_tree() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down):
		return null
	var size := float(m.data.get("size", 1.0))
	var fwd := -m.model.global_transform.basis.z * Vector3(1, 0, 1)
	var tgt := player_node(target)
	if tgt != null:
		var to := (tgt.global_position - m.global_position) * Vector3(1, 0, 1)
		if to.length() > 0.1:
			fwd = to
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var from := m.global_position + fwd * 0.55 * size + Vector3.UP * float(m.data.get("height", 1.6)) * 0.72
	var at := tgt.global_position + Vector3.UP * 1.0 if tgt != null else from + fwd * 10.0
	# The attack's own bolt (F984 step 4): the Gearmaster's Gear Fan throws `fan` flat gears spread FAN_SPREAD° apart;
	# his Rolling Gear starts on the floor in front of him and rolls straight along it (jump it).
	var atk := attack_named(m, String(hit.get("name", "")))
	var look := String(atk.get("bolt_look", m.bolt_look()))
	if look == "roller":
		from = m.global_position + fwd * (0.9 * size) + Vector3.UP * RuneBolt.ROLL_HIGH
	var fan := fan_count(m, atk)
	var first: RuneBolt = null
	for i in fan:
		var b := RuneBolt.new()
		b.look = look
		var dir := fwd if look == "roller" else (at - from).normalized()
		if fan > 1:
			dir = dir.rotated(Vector3.UP, deg_to_rad(FAN_SPREAD) * (i - fan / 2))  # (one gear always flies straight at you)
		var v := dir * speed
		if look == "slag":
			v = lob(from, at, speed)
			b.gravity = RuneBolt.SLAG_GRAVITY
		b.homing = float(atk.get("homing", 0.0))
		b.chase = tgt
		b.setup(self, hit, from, v, m.bolt_color())
		if look == "hook":
			b._left = float(atk.get("hook_reach", HOOK_REACH)) / maxf(0.1, speed)  # (only as far as his chain goes)
		m.get_parent().add_child(b)
		b.global_position = from
		if first == null:
			first = b
	if look == "slag":
		m.tong_lump(false)  # (F1250: the lump left his tongs; it grows back at his next wind-up)
	if look == "hook" and first != null:
		var ch := warden_chain(m)
		if ch:
			ch.fly(first)  # (his chain pays out after it)
		if auth.is_host():  # (no dwarf asks to be dragged in time: it missed, and he stumbles)
			var n := int(m.get_meta("hook_throws", 0)) + 1
			m.set_meta("hook_throws", n)
			get_tree().create_timer(first._left + HOOK_GRACE, false, true).timeout.connect(_hook_missed.bind(uid, n))
	return first


const FAN_SPREAD := 15.0  ## degrees between the Gear Fan's gears


# ================================================================== the Chain Warden's hook (F1305)
# His Hook Throw (owner, Dec 8): a hook that catches you drags you to him for a moment; one that misses pulls him
# off balance. Co-op: the hooked dwarf's own computer asks the host (ask_hook); the host says yes once per throw and
# tells everyone (_ev_hook_drag: every computer shows the chain in your chest, yours pulls you in). No ask in time =
# a miss: the host makes him stumble (_ev_stumble) and opens the punish window (_hurt_monster: off_balance_until).

const HOOK_REACH := 9.0  ## m his chain reaches (a throw's hook_reach)
const HOOK_GRACE := 0.5  ## s after the hook's flight the host still waits for a dwarf's "it hooked me"
const HOOK_DRAG := 1.6  ## s at most you are dragged (owner: "about 2 s"; a roll breaks free sooner)
const HOOK_PULL := 5.5  ## m/s it pulls you (a little faster than you walk: you can lean against it, not beat it)
const HOOK_STOP := 1.1  ## m from him the pull stops: right up to his fist (F1315; was 1.7)
const DRAG_PUNCH := "Shove Punch"  ## F1315: what he does as the drag ends (he lets go and punches you away)
const DRAG_PUNCH_NEAR := 3.0  ## m: the punch only if you are still this close (a roll that broke free gets away)
const HOOK_REST := 1.0  ## s he still waits after the drag before he may attack (no sure hit after a drag)
const STUMBLE_TIME := 1.8  ## s he stumbles after a miss: the punish window
const OFF_BALANCE_DAMAGE := 1.4  ## your hits on him while he stumbles
const OFF_BALANCE_STUN := 2.0
var _drag := {}  ## our own dwarf being dragged: {uid, until}


## The Chain Warden's chain (his WardenChain), or null for any other creature.
static func warden_chain(m: Monster) -> WardenChain:
	if m == null or not is_instance_valid(m.model):
		return null
	for w in m.model.get_children():
		if w is ChainWarden:
			return (w as ChainWarden).chain
	return null


# ================================================================== the Forge Golem (F1305, owner Dec 9)

const GOLEM_FIST_AHEAD := 1.7  ## m in front of his middle where both fists hit the floor in the Two-Fist Slam
const GOLEM_FLING := Vector3(7.0, 4.0, 0.0)  ## a haymaker or slam that hits throws you this hard: away, up


## Is `pos` in front of monster m, inside a cone `arc` degrees wide (its facing: model.rotation.y, forward = -Z)?
static func in_front(m: Node3D, pos: Vector3, arc: float) -> bool:
	var model: Node3D = m.get("model") if m != null else null
	if model == null:
		return true
	var to := (pos - m.global_position) * Vector3(1, 0, 1)
	if to.length() < 0.3:
		return true  # (right against him: his fists still find you)
	var fwd := -Basis(Vector3.UP, model.rotation.y).z
	return rad_to_deg(fwd.angle_to(to.normalized())) <= arc * 0.5


## The Forge Golem's attack called `attack_name`, with its combo's follow blows filled in as Monster plays them
## ({} if m is no golem or has no such attack).
static func golem_attack(m: Monster, attack_name: String) -> Dictionary:
	if m == null or not m.data.get("golem", false):
		return {}
	for a: Dictionary in m.data.get("attacks", []):
		var cur := a
		while true:
			if String(cur.get("name", "")) == attack_name:
				return cur
			if not cur.has("follow"):
				break
			var next := cur.duplicate()
			next.erase("follow")
			for k in cur.follow:
				if cur.follow[k] == null:
					next.erase(k)
				else:
					next[k] = cur.follow[k]
			cur = next
	return {}


## Everyone: the Two-Fist Slam lands (unless he was stunned, knocked down or killed in the wind-up): a boom and dust
## where his fists hit the floor, a shake, and `quake_rings` shock rings rolling out from there, `quake_gap` s apart.
## Owner: "the way to avoid it, either run away or you jump and then you do a long roll" (jump the first ring, roll
## through the next: a roll's dodge counts). Each computer checks only its own dwarf (_shock_ring).
func golem_quake(uid: int, atk: Dictionary, dmg: float) -> void:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or not m.is_inside_tree() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down):
		return
	var fwd := -Basis(Vector3.UP, m.model.rotation.y).z
	var at := m.global_position + fwd * GOLEM_FIST_AHEAD * m._size
	_land_fx(m, at)
	Sfx.play("dig_break", at, 4.0, 0.6, 40.0)
	Fx.burst(m.get_parent(), at + Vector3.UP * 0.3, Color(0.45, 0.4, 0.36), 24, 6.0, Vector3.UP, 50.0, true, 1.4)
	var me := player_node(auth.local_peer_id())
	if me != null and me.has_method("add_shake") and me.global_position.distance_to(at) < 22.0:
		me.add_shake(0.45)
	var ring := {uid = uid, damage = float(atk.get("quake_damage", dmg * 0.5)), reach = 0.0, crushing = false, kd = false,
		name = String(atk.name), buildup = {}, charge = false, shield_stops = false, knock = 2.0, ranged = true, wave = true}
	for i in int(atk.get("quake_rings", 1)):
		_shock_ring_later(m.get_parent(), at, float(atk.quake), ring, false, float(atk.get("quake_gap", 0.5)) * i)
	# F1311 (owner Dec 9): the 3D page's floor effects (cracks, heaved slabs, hot rocks, sparks, a flash), then quake
	# zones round him that glow as a warning and burst; a burst hurts only this computer's own dwarf, standing in it.
	GolemSlamFx.impact(m.get_parent(), at, m.model)
	for z: Array in GolemSlamFx.zone_spots(at, m.model.rotation.y, uid):  # (a burst from the floor: no shield helps)
		GolemSlamFx.quake_zone(m.get_parent(), z[0], z[1], _zone_burst.bind(z[0], ring))


## A quake zone at `spot` bursts (F1311): a small shake if you are near, and a hit if your dwarf stands in it.
func _zone_burst(spot: Vector3, hit: Dictionary) -> void:
	var me := player_node(auth.local_peer_id())
	if me == null or not me.is_inside_tree():
		return
	if me.has_method("add_shake") and me.global_position.distance_to(spot) < 12.0:
		me.add_shake(0.15)
	if zone_catches(spot, me.global_position):
		bolt_hit(hit)


## Is a dwarf at `pos` caught by a quake zone bursting at `spot`? Inside its crack, on the same floor.
static func zone_catches(spot: Vector3, pos: Vector3) -> bool:
	return Vector2(pos.x - spot.x, pos.z - spot.z).length() <= GolemSlamFx.ZONE_R and absf(pos.y - spot.y) < 1.2


func ask_fling(uid: int) -> void:
	if auth.is_host():
		request_fling(uid, auth.local_peer_id())
	else:
		_rpc_fling.rpc_id(1, uid)


@rpc("any_peer", "reliable")
func _rpc_fling(uid: int) -> void:
	if auth.is_host():
		request_fling(uid, multiplayer.get_remote_sender_id())


## Host: a dwarf says a Forge Golem's blow hit him: throw him away from the golem (Dwarf.big_hit: the rag doll).
func request_fling(uid: int, peer: int) -> void:
	var m: Monster = monsters.get(uid)
	var node := player_node(peer)
	if m == null or not m.data.get("golem", false) or node == null or not node.has_method("big_hit"):
		return
	var away := (node.global_position - m.global_position) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.1 else -m.global_basis.z
	node.big_hit(away * GOLEM_FLING.x + Vector3.UP * GOLEM_FLING.y)


func ask_hook(uid: int) -> void:
	if auth.is_host():
		request_hook(uid, auth.local_peer_id())
	else:
		_rpc_hook.rpc_id(1, uid)


@rpc("any_peer", "reliable")
func _rpc_hook(uid: int) -> void:
	if auth.is_host():
		request_hook(uid, multiplayer.get_remote_sender_id())


## Host: a dwarf says the hook caught him. Once per throw, only from a live Warden that is still standing.
func request_hook(uid: int, peer: int) -> void:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or m.stun.is_stunned() or player_node(peer) == null:
		return
	var n := int(m.get_meta("hook_throws", 0))
	if n <= int(m.get_meta("hook_caught", 0)):
		return
	m.set_meta("hook_caught", n)
	m.state = Monster.State.RECOVER  # (he reels you in; no new attack until a moment after)
	m._attack = {}
	m._timer = HOOK_DRAG + HOOK_REST
	_ev_hook_drag.rpc(uid, peer, HOOK_DRAG)
	# F1315: as you reach his fist he lets go and punches you away (the host's guess of when you get there).
	var who := player_node(peer)
	var far := ((who.global_position - m.global_position) * Vector3(1, 0, 1)).length()
	var arrive := clampf((far - HOOK_STOP) / HOOK_PULL, 0.2, HOOK_DRAG)
	get_tree().create_timer(arrive + 0.1, false, true).timeout.connect(after_drag.bind(uid, peer, n))


## Host, as a hooked dwarf reaches the Warden (F1315): he lets go and punches him straight back out (the Shove Punch,
## on its own: no 1-2 after it). Not if he fell or was stunned meanwhile, or the dwarf rolled free and got away.
func after_drag(uid: int, peer: int, n: int) -> void:
	var m: Monster = monsters.get(uid)
	var who := player_node(peer)
	if m == null or who == null or not m.is_alive() or m.stun.is_stunned() or int(m.get_meta("hook_caught", 0)) != n:
		return
	if m.state != Monster.State.RECOVER or (m.rig != null and m.rig.knocked_down):
		return
	if ((who.global_position - m.global_position) * Vector3(1, 0, 1)).length() > DRAG_PUNCH_NEAR:
		return
	m.target_peer = peer
	m._then = []
	m.start_named(DRAG_PUNCH, self, true)


@rpc("authority", "call_local", "reliable")
func _ev_hook_drag(uid: int, peer: int, seconds: float) -> void:
	var m: Monster = monsters.get(uid)
	var who := player_node(peer)
	if m == null or who == null:
		return
	var ch := warden_chain(m)
	if ch:
		ch.hooked(who, seconds)
	Sfx.play("shell_clank", who.global_position + Vector3.UP, -2.0, 1.3)
	if peer == auth.local_peer_id():
		_drag = {uid = uid, until = _clock + seconds}


## Our own dwarf, hooked: pulled toward the Warden until close, the time is up, or he rolls free.
func _drag_step() -> void:
	if _drag.is_empty():
		return
	var m: Monster = monsters.get(int(_drag.uid))
	var me := auth.get_player(auth.local_peer_id())
	var dwarf: Node3D = me.node if me != null and is_instance_valid(me.node) else null
	var done := m == null or not m.is_alive() or dwarf == null or _clock > float(_drag.until)
	if not done and dwarf.has_method("is_invulnerable") and dwarf.is_invulnerable():
		done = true  # (a dodge roll tears the hook out)
	var to := Vector3.ZERO
	if not done:
		to = (m.global_position - dwarf.global_position) * Vector3(1, 0, 1)
		done = to.length() <= HOOK_STOP
	if done:
		_drag = {}
		var ch := warden_chain(m)
		if ch and ch.state == WardenChain.State.HOOKED:
			ch.hang()
		return
	if dwarf.has_method("drag"):
		dwarf.drag(to.normalized() * HOOK_PULL)


## The Chain Warden's 1-2 (F1315, owner Dec 10: "dodgeable by jumping"): his chain sweeps low (knee height at its
## end), so a dwarf in the air when it passes takes no hit. Each computer checks its own dwarf against the chain's own
## path (WardenChain.combo_angle, the same path its copy of the chain is drawn along), once per swing:
## "wait" (not yet), "hit", "jumped" (it passed under his feet) or "gone" (over, or he was stopped).
const CHAIN_JUMP := 0.5  ## m: feet higher than this over the floor when the chain passes = jumped it
const CHAIN_PAD := 0.5  ## m past the chain's end that still counts (the hook and the dwarf's own width)
const CHAIN_NEAR := 0.3  ## m: closer than this to his middle, the chain passes round you


func _chain_check(hit: Dictionary, dwarf: Node3D) -> String:
	var m: Monster = monsters.get(hit.uid)
	var t := _clock - float(hit.chain_from)
	if m == null or not m.is_alive() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down) or t > WardenChain.COMBO_END + 0.05:
		return "gone"
	var a := WardenChain.combo_angle(t)
	var before := float(hit.get("chain_ang", a))
	hit.chain_ang = a
	var flat := (dwarf.global_position - m.global_position) * Vector3(1, 0, 1)
	if is_equal_approx(a, before) or flat.length() < CHAIN_NEAR or flat.length() > WardenChain.combo_reach(t) + CHAIN_PAD:
		return "wait"
	var fwd := -m.model.global_basis.z * Vector3(1, 0, 1) if m.model else Vector3.FORWARD
	var b := fwd.normalized().signed_angle_to(flat, Vector3.UP)  # (+ = his left, like the chain's angle)
	var passed := false
	for k: float in [b, b + TAU, b - TAU]:
		passed = passed or (k - before) * (k - a) <= 0.0
	var swing := "swung_1" if t < WardenChain.COMBO_TURN else "swung_2"
	if not passed or hit.has(swing):
		return "wait"
	hit[swing] = true
	return "jumped" if feet_up(dwarf) > CHAIN_JUMP else "hit"


## How high our dwarf's feet are over the floor under him (m; 0 standing).
func feet_up(dwarf: Node3D) -> float:
	if not dwarf.is_inside_tree():
		return 0.0
	var from := dwarf.global_position + Vector3.UP * 0.6  # (from his knees: a ray starting inside the floor finds nothing)
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 3.6, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	var got := dwarf.get_world_3d().direct_space_state.intersect_ray(q)
	if got.is_empty():  # (no floor in reach: over a drop, or the floor isn't built here yet)
		return 0.0 if not (dwarf is CharacterBody3D) or (dwarf as CharacterBody3D).is_on_floor() else 3.0
	return maxf(0.0, dwarf.global_position.y - (got.position as Vector3).y)


## Host: a throw's time is up. Nobody was hooked: he stumbles forward off balance (everyone sees it).
func _hook_missed(uid: int, n: int) -> void:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or m.stun.is_stunned() or int(m.get_meta("hook_caught", 0)) >= n:
		return
	if m.rig != null and m.rig.knocked_down:
		return
	m.state = Monster.State.RECOVER
	m._attack = {}
	m._timer = STUMBLE_TIME
	m.set_meta("off_balance_until", _clock + STUMBLE_TIME)
	_ev_stumble.rpc(uid, STUMBLE_TIME)


@rpc("authority", "call_local", "reliable")
func _ev_stumble(uid: int, seconds: float) -> void:
	var m: Monster = monsters.get(uid)
	if m and m.rig is ChainWardenRig:
		(m.rig as ChainWardenRig).stumble(seconds)


## How many bolts this throw sends. `fan` is a number, or a list taken in turn (F1083: the Gearmaster throws 3, then 5,
## then 4 gears). Every computer counts the throws itself, so all of them pick the same number without a message.
static func fan_count(m: Monster, atk: Dictionary) -> int:
	var f: Variant = atk.get("fan", 1)
	if f is Array and not f.is_empty():
		var n := int(m.get_meta("fan_throws", 0)) if m else 0
		if m:
			m.set_meta("fan_throws", n + 1)
		return maxi(1, int(f[n % f.size()]))
	return maxi(1, int(f))


## The attack called `attack_name` in monster m's data ({} if none).
static func attack_named(m: Monster, attack_name: String) -> Dictionary:
	if m == null:
		return {}
	for a: Dictionary in m.data.get("attacks", []):
		if String(a.get("name", "")) == attack_name:
			return a
	return {}


# ================================================================== Hammerfall (the Master of the Works, F984 step 5)

const LAND_R := 2.2  ## m: his landing hits a dwarf this close to where he comes down (the shadow's size)
const SHOCK_SPEED := 8.0  ## m/s the shock ring rolls out
const SHOCK_W := 0.5  ## m: the ring catches feet this close to its edge (half its width)
const STONE_R := 1.1  ## m: a falling stone hits a dwarf this close to its shadow's middle
const STONE_WARN := 1.0  ## s each stone's shadow shows before it lands
const STONE_GAP := 0.4  ## s between one stone and the next
const STONE_LOOK := "res://assets/models/build/ruin_rubble__clay_brick.glb"
const SHADOW_COLOR := Color(0.02, 0.01, 0.0, 0.6)
var _stone_scene: PackedScene = null

## Host: where the stones fall: `n` spots 2.5-7 m round the landing spot, spread out round it.
func stone_spots(center: Vector3, n: int) -> Array:
	var out := []
	var a0 := randf() * TAU
	for i in n:
		var a := a0 + TAU * float(i) / maxf(1.0, float(n)) + randf_range(-0.35, 0.35)
		out.append(center + Vector3(cos(a), 0.0, sin(a)) * randf_range(2.5, 7.0))
	return out


## Everyone: the Master of the Works begins Hammerfall. He crouches (his hammer glows) and a dark shadow grows where he
## will land; when the wind-up ends he comes down there (hammer_land).
@rpc("authority", "call_local", "reliable")
func _ev_hammerfall(uid: int, target: int, attack_name: String, spot: Vector3, stones: Array, dmg: float) -> void:
	var m: Monster = monsters.get(uid)
	if m == null:
		return
	var tell := float(attack_named(m, attack_name).get("tell", 2.0))
	m.show_tell(tell, attack_name, player_node(target))
	if auth.is_host():
		_parry_ok[uid] = target
		_block_ok[uid] = target
	if m.is_inside_tree():
		_shadow(m.get_parent(), spot, LAND_R, tell)
	get_tree().create_timer(maxf(0.01, tell), false, true).timeout.connect(hammer_land.bind(uid, attack_name, stones, dmg))


## Everyone: he lands (F984, owner Dec 1). A boom and a burst of dust; this computer's dwarf, if under him, is knocked
## flat. A shock ring of dust rolls out across the floor (jump it: shock_catches), the stones come down one by one, and
## the host leaves him stuck for the attack's `daze_after` s: your chance to hit him. Nothing if he was stunned, knocked
## down or killed in the wind-up. Returns {landed, hit} (tests).
func hammer_land(uid: int, attack_name: String, stones: Array, dmg: float) -> Dictionary:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or not m.is_inside_tree() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down):
		return {}
	var atk := attack_named(m, attack_name)
	var at := m.global_position
	var res := {landed = true, hit = false}
	var base := {uid = uid, crushing = false, name = attack_name, buildup = {}, charge = false, shield_stops = false, ranged = true, reach = 0.0}
	var me := player_node(auth.local_peer_id())
	if me != null and me.is_inside_tree():
		var to := me.global_position - at
		if Vector2(to.x, to.z).length() <= LAND_R and absf(to.y) < 2.0:
			var h := base.duplicate()
			h.merge({damage = dmg, kd = true, knock = float(atk.get("knock", 3.0))})
			bolt_hit(h)
			res.hit = true
		if me.has_method("add_shake") and to.length() < 20.0:
			me.add_shake(0.6)
	_land_fx(m, at)
	var shock := float(atk.get("shock", 0.0))
	if shock > 0.0:
		# F1094 (owner, Dec 2): each landing sends `shocks` rings, `shock_gap` s apart (jump each one), and a ring that
		# catches you also burns (shock_buildup).
		var sh := base.duplicate()
		# F1112 (owner, Dec 2 2nd round): the rings never knock you down (no stun); two of them set you burning.
		sh.merge({name = "Shock Ring", damage = float(atk.get("shock_damage", 10)) * m.damage_mult(), kd = false, knock = 1.0, wave = true,
			buildup = atk.get("shock_buildup", {}).duplicate()}, true)  # (overwrite: base already has a name and an empty buildup)
		for k in maxi(1, int(atk.get("shocks", 1))):
			_shock_ring_later(m.get_parent(), at, shock, sh, res.hit and k == 0, float(atk.get("shock_gap", 0.7)) * k)  # (already flattened by the landing: the first ring passes over him)
	var st := base.duplicate()
	st.merge({name = "Falling Stone", damage = float(atk.get("stone_damage", 12)) * m.damage_mult(), kd = false, knock = 1.5})
	for i in stones.size():
		_one_stone(m.get_parent(), stones[i], 0.25 + STONE_GAP * i, st)
	var daze := float(atk.get("daze_after", 0.0))
	if auth.is_host() and daze > 0.0:
		m.stun.value = 0.0
		m.stun.stunned_left = daze
		m.state = Monster.State.STUNNED
		monster_changed(m)
	return res


func _shock_ring_later(parent: Node, at: Vector3, radius: float, hit: Dictionary, skip_me: bool, delay: float) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay, false, true).timeout
		if not is_instance_valid(parent) or not parent.is_inside_tree():
			return
		Sfx.play("thud", at, 2.0, 0.7, 40.0)
	_shock_ring(parent, at, radius, hit, skip_me)


## Everyone: one of the Master's Rage Slams lands (F1094): a boom, dust, and a burning shock ring rolls out from him to
## `radius` m (jump it). Nothing if he was stunned, knocked down or killed in the wind-up. Returns whether it slammed.
func rage_slam(uid: int, radius: float, hit: Dictionary) -> bool:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or not m.is_inside_tree() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down):
		return false
	var at := m.global_position
	_land_fx(m, at)
	var me := player_node(auth.local_peer_id())
	if me != null and me.has_method("add_shake") and me.global_position.distance_to(at) < 20.0:
		me.add_shake(0.35)
	var ring := hit.duplicate()
	ring.kd = false   # (F1112: a ring never knocks you down; its burn does the work)
	_shock_ring(m.get_parent(), at, radius, ring)
	return true


## Is a dwarf at `pos` caught by a shock ring from `at` that is now `r` m wide? Only feet on the floor near its edge;
## a dwarf in the air (jumping) lets it pass under him, and a floor above or below is safe.
static func shock_catches(at: Vector3, pos: Vector3, grounded: bool, r: float) -> bool:
	var d := Vector2(pos.x - at.x, pos.z - at.z).length()
	return grounded and absf(d - r) <= SHOCK_W and absf(pos.y - at.y) < 1.2


## Does a stone landing at `spot` hit a dwarf at `pos`?
static func stone_catches(spot: Vector3, pos: Vector3) -> bool:
	return Vector2(pos.x - spot.x, pos.z - spot.z).length() <= STONE_R and absf(pos.y - spot.y) < 2.0


static func _grounded(n: Node3D) -> bool:
	return (n as CharacterBody3D).is_on_floor() if n is CharacterBody3D else true


## Everyone: a charging captain ran into a wall (Monster._crash_into_wall, owner Dec 4): a boom, a clang of iron, a
## burst of grit off the rock and a shake if you are near. (His daze arrives with monster_changed.)
@rpc("authority", "call_local", "reliable")
func wall_crash(uid: int, at: Vector3) -> void:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_inside_tree():
		return
	Sfx.play("thud", at, 5.0, 0.6, 40.0)
	Sfx.play("shell_clank", at, 0.0, 0.6, 40.0)
	Fx.burst(m.get_parent(), at + Vector3.UP * 1.0, Color(0.62, 0.52, 0.4), 18, 3.5, Vector3.UP, 70.0)
	Fx.dust(m.get_parent(), at + Vector3.UP * 0.8, Color(0.55, 0.47, 0.38), 6, 0.6, Vector3(0.6, 0.6, 0.6))
	var me := player_node(auth.local_peer_id())
	if me != null and me.has_method("add_shake") and me.global_position.distance_to(at) < 12.0:
		me.add_shake(0.3)


## Only looks: the boom of the hammer hitting the floor, a cloud of dust and grit, and cracks of light round him.
func _land_fx(m: Monster, at: Vector3) -> void:
	Sfx.play("thud", at, 6.0, 0.55, 50.0)
	Sfx.play("beetle_rumble", at, 3.0, 0.6, 50.0)
	var parent := m.get_parent()
	Fx.burst(parent, at + Vector3.UP * 0.2, Color(0.62, 0.52, 0.4), 30, 5.0, Vector3.UP, 85.0)
	Fx.burst(parent, at + Vector3.UP * 0.1, Color(1.0, 0.55, 0.15), 12, 3.0, Vector3.UP, 60.0, false, 0.5)
	Fx.dust(parent, at, Color(0.55, 0.47, 0.38), 10, 0.8, Vector3(1.6, 0.2, 1.6))


## A dark round shadow on the floor at `spot` that darkens and grows for `seconds`, then goes (where something lands).
func _shadow(parent: Node, spot: Vector3, radius: float, seconds: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = 0.02
	cm.radial_segments = 32
	cm.rings = 1
	mi.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(SHADOW_COLOR, 0.0)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = spot + Vector3.UP * 0.06
	mi.scale = Vector3(0.35, 1.0, 0.35)
	var t := mi.create_tween().set_parallel()
	t.tween_property(mi, "scale", Vector3.ONE, seconds).set_ease(Tween.EASE_OUT)
	t.tween_property(mat, "albedo_color:a", SHADOW_COLOR.a, seconds)
	t.chain().tween_callback(mi.queue_free)
	return mi


## The shock ring: a low ring of dust and orange cracks rolling out to `radius` m. Each step this computer checks its
## own dwarf once (shock_catches): on the floor at the ring's edge = knocked flat (shields don't help, a jump does).
func _shock_ring(parent: Node, at: Vector3, radius: float, hit: Dictionary, skip_me: bool = false) -> void:
	# F1273 (owner Dec 8: "just plain orange lines"): a jagged crack of fire (white-hot middle, red edges) over a wide
	# dark scorch band, instead of a smooth orange torus.
	if _crack_mesh == null:
		_crack_mesh = _make_crack(1.0, 0.05)
		_scorch_mesh = _make_crack(3.5, 0.0)
	var ring := MeshInstance3D.new()
	ring.mesh = _crack_mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ring)
	ring.global_position = at + Vector3.UP * 0.1
	ring.rotation.y = randf() * TAU  # (a different crack every time)
	var scorch := MeshInstance3D.new()
	scorch.mesh = _scorch_mesh
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.vertex_color_use_as_albedo = true
	smat.albedo_color = Color(1.0, 1.0, 1.0, 0.85)
	smat.cull_mode = BaseMaterial3D.CULL_DISABLED
	scorch.material_override = smat
	scorch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.add_child(scorch)
	scorch.position = Vector3.DOWN * 0.03
	var state := [skip_me, 0.0, 0.0]  # [this dwarf already checked off, radius of the last dust puffs, of the last shards]
	var step := func(r: float) -> void:
		if not is_instance_valid(ring):
			return
		ring.scale = Vector3(r, 1.0, r)
		if r - float(state[2]) >= SHARD_EVERY:  # F1112: the floor heaves up along the ring as it rolls
			state[2] = r
			_shards(parent, at, r)
		if r - float(state[1]) >= 1.2:  # dust kicked up along the ring as it rolls
			state[1] = r
			for k in 5:
				var a := randf() * TAU
				Fx.dust(parent, at + Vector3(cos(a) * r, 0.1, sin(a) * r), Color(0.6, 0.5, 0.4), 2, 0.5)
			Fx.burst(parent, at + Vector3(cos(randf() * TAU) * r, 0.15, sin(randf() * TAU) * r), Color(1.0, 0.55, 0.15), 6, 2.5, Vector3.UP, 40.0, false, 0.4)
		if not state[0]:
			var me := player_node(auth.local_peer_id())
			if me != null and me.is_inside_tree() and shock_catches(at, me.global_position, _grounded(me), r):
				state[0] = true
				bolt_hit(hit)
	var t := ring.create_tween()
	t.tween_method(step, 0.3, radius, radius / SHOCK_SPEED)
	t.parallel().tween_property(mat, "albedo_color:a", 0.35, radius / SHOCK_SPEED).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(smat, "albedo_color:a", 0.3, radius / SHOCK_SPEED).set_ease(Tween.EASE_IN)
	t.tween_property(mat, "albedo_color:a", 0.0, 0.25)
	t.parallel().tween_property(smat, "albedo_color:a", 0.0, 0.25)
	t.tween_callback(ring.queue_free)


## F1273: the shock ring's look, a flat ring of radius 1 (scaled to the ring's size) with a jagged, wobbling line like
## a crack. `wide` 1 = the fire crack (white-hot middle, deep red edges, glowing), more = the soot band under it (dark
## middle fading out). `jag` = how much the line zigzags.
const RAGE_HOP := 0.45       ## s each Rage Slam hop is in the air (F1275: only looks, he lands where he took off)
const RAGE_HOP_HIGH := 1.1   ## m high
static var _crack_mesh: ArrayMesh
static var _scorch_mesh: ArrayMesh


static func _make_crack(wide: float, jag: float) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1273
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 120
	var rows: Array = []  # per step: [inner, middle, outer]
	for k in n + 1:
		var a := TAU * (k % n) / n
		var wob := 1.0 + jag * (0.6 * sin(a * 7.0) + 0.4 * sin(a * 19.0 + 1.3)) + (rng.randf_range(-jag, jag) * 0.5 if k % n != 0 else 0.0)
		var w := (0.035 + 0.025 * absf(sin(a * 11.0 + 0.7))) * wide
		var d := Vector3(cos(a), 0.0, sin(a))
		rows.append([d * (wob - w), d * wob, d * (wob + w)])
	var hot := Color(1.0, 0.9, 0.55, 1.0) if wide <= 1.0 else Color(0.03, 0.02, 0.02, 1.0)
	var rim := Color(0.85, 0.15, 0.02, 0.0) if wide <= 1.0 else Color(0.05, 0.03, 0.02, 0.0)
	for k in n:
		var r0: Array = rows[k]
		var r1: Array = rows[k + 1]
		for side in [[0, 1], [1, 2]]:
			var c0 := rim if side[0] == 0 else hot
			var c1 := hot if side[0] == 0 else rim
			for v in [[r0[side[0]], c0], [r1[side[0]], c0], [r1[side[1]], c1], [r0[side[0]], c0], [r1[side[1]], c1], [r0[side[1]], c1]]:
				st.set_color(v[1])
				st.add_vertex(v[0])
	return st.commit()


## F1112 (owner, Dec 2: how the rings come up out of the ground was "too simple"): a ring of jagged floor slabs
## bursts up along the shock ring's edge (tilted outward, glowing underneath), hangs a moment, then sinks back,
## so the ring is a wave of breaking floor rolling out. Only looks.
const SHARD_EVERY := 0.8   ## m the ring rolls between two bursts of slabs
const SHARD_GAP := 0.75    ## m between slabs round the ring
const SHARD_UP := 0.12     ## s a slab takes to burst up
const SHARD_HOLD := 0.18
const SHARD_DOWN := 0.45
static var _shard_mesh: ArrayMesh
static var _shard_mats: Array[StandardMaterial3D] = []


func _shards(parent: Node, at: Vector3, r: float) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	if _shard_mesh == null:
		_shard_mesh = _make_shard()
		for c in [Color(0.06, 0.055, 0.05), Color(0.035, 0.03, 0.03)]:  # F1273 (owner Dec 8): the spikes are black
			var m := StandardMaterial3D.new()
			m.albedo_color = c
			m.roughness = 0.55
			m.emission_enabled = true   # (only a faint red from the fire in the crack, so they still read in the dark)
			m.emission = Color(0.6, 0.12, 0.02)
			m.emission_energy_multiplier = 0.12
			_shard_mats.append(m)
	var n := clampi(int(TAU * r / SHARD_GAP), 6, 56)
	var a0 := randf() * TAU
	for k in n:
		var a := a0 + TAU * k / n + randf_range(-0.2, 0.2) / maxf(r, 1.0)
		var out := Vector3(cos(a), 0.0, sin(a))
		var mi := MeshInstance3D.new()
		mi.mesh = _shard_mesh
		mi.material_override = _shard_mats[k % 2]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		var size := randf_range(0.7, 1.15)
		var base := at + out * (r + randf_range(-0.15, 0.15))
		# tipped outward (the wave pushes it), turned a little at random
		var b := Basis(out.cross(Vector3.UP).normalized(), -deg_to_rad(randf_range(15.0, 35.0))) * Basis(Vector3.UP, randf() * TAU)
		mi.global_transform = Transform3D(b.scaled(Vector3.ONE * size), base + Vector3.DOWN * 0.55 * size)
		var t := mi.create_tween()
		t.tween_property(mi, "global_position", base + Vector3.DOWN * 0.08 * size, SHARD_UP).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		t.tween_interval(SHARD_HOLD + randf() * 0.1)
		t.tween_property(mi, "global_position", base + Vector3.DOWN * 0.6 * size, SHARD_DOWN).set_ease(Tween.EASE_IN)
		t.tween_callback(mi.queue_free)


## A jagged slab of broken floor: a lumpy five-sided point, ~0.5 m tall, flat shaded.
static func _make_shard() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var low: Array[Vector3] = []
	var mid: Array[Vector3] = []
	for k in 5:
		var a := TAU * k / 5 + 0.3
		low.append(Vector3(cos(a) * 0.22, 0.0, sin(a) * 0.16))
		mid.append(Vector3(cos(a + 0.4) * 0.15, 0.3, sin(a + 0.4) * 0.11))
	var tip := Vector3(0.03, 0.55, 0.02)
	for k in 5:
		var k2 := (k + 1) % 5
		for tri in [[low[k2], mid[k], low[k]], [mid[k2], mid[k], low[k2]], [mid[k2], tip, mid[k]]]:  # (clockwise from outside: Godot's front)
			for v in tri:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## One stone shaken loose from the ceiling: after `delay` s its shadow shows at `spot`, STONE_WARN s later the stone
## crashes down there. This computer's dwarf, if in the shadow then, is hit. The stone lies a moment and sinks away.
func _one_stone(parent: Node, spot: Vector3, delay: float, hit: Dictionary) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay, false, true).timeout
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	_shadow(parent, spot, STONE_R, STONE_WARN)
	var top := spot + Vector3.UP * 8.0
	var q := PhysicsRayQueryParameters3D.create(spot + Vector3.UP * 1.0, spot + Vector3.UP * 12.0, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	var ceil_hit := (parent as Node3D).get_world_3d().direct_space_state.intersect_ray(q) if parent is Node3D else {}
	if not ceil_hit.is_empty():
		top = (ceil_hit.position as Vector3) - Vector3.UP * 0.5
	var rock := _stone_node()
	parent.add_child(rock)
	rock.global_position = top
	rock.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
	rock.visible = false
	var fall := minf(0.45, STONE_WARN)
	var t := rock.create_tween()
	t.tween_interval(STONE_WARN - fall)
	t.tween_callback(func() -> void: rock.visible = true)
	t.tween_property(rock, "global_position", spot + Vector3.UP * 0.25, fall).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await get_tree().create_timer(STONE_WARN, false, true).timeout
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	Sfx.play("thud", spot, 2.0, randf_range(0.7, 0.9), 40.0)
	Fx.burst(parent, spot + Vector3.UP * 0.2, Color(0.6, 0.5, 0.4), 14, 3.0)
	var me := player_node(auth.local_peer_id())
	if me != null and me.is_inside_tree() and stone_catches(spot, me.global_position):
		bolt_hit(hit)
	if is_instance_valid(rock):
		var t2 := rock.create_tween()
		t2.tween_interval(2.5)
		t2.tween_property(rock, "global_position", spot - Vector3.UP * 0.6, 1.2)
		t2.tween_callback(rock.queue_free)


func _stone_node() -> Node3D:
	if _stone_scene == null and ResourceLoader.exists(STONE_LOOK):
		_stone_scene = load(STONE_LOOK)
	if _stone_scene != null:
		var n: Node3D = _stone_scene.instantiate()
		n.scale = Vector3.ONE * 0.45
		return n
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.7, 0.5, 0.6)
	mi.mesh = bm
	return mi


# ================================================================== the Ladle Splash (the Hammerfall Works' Smeltwarden, F984)

const SPLASH_EVERY := 0.5  ## seconds between burns while the puddles glow
const SPLASH_R := 0.9  ## a puddle burns feet this close to its middle
## [m ahead, degrees] of each puddle. F1090 (owner, Dec 2: "a lot more, spread much further"): 19 puddles out to 8 m in
## rows, with gaps to step through (was 7 out to 4 m).
const SPLASH_SPOTS := [[1.6, 0.0], [2.6, -32.0], [2.6, 30.0], [3.6, -10.0], [3.6, 14.0], [3.6, -50.0], [3.6, 52.0],
	[4.8, -28.0], [4.8, 4.0], [4.8, 34.0], [6.0, -46.0], [6.0, -14.0], [6.0, 18.0], [6.0, 48.0],
	[7.2, -30.0], [7.2, 0.0], [7.2, 28.0], [8.4, -12.0], [8.4, 16.0]]

## Where the puddles land: a fan in front of monster `m`, turned toward `target` (if known), on his floor.
func splash_spots(m: Monster, target: int = 0) -> Array:
	var fwd := -m.model.global_transform.basis.z * Vector3(1, 0, 1) if m.model != null else Vector3.FORWARD
	var tgt := player_node(target) if target != 0 else null
	if tgt != null:
		var to := (tgt.global_position - m.global_position) * Vector3(1, 0, 1)
		if to.length() > 0.1:
			fwd = to
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var out := []
	for s: Array in SPLASH_SPOTS:
		out.append(m.global_position + fwd.rotated(Vector3.UP, deg_to_rad(float(s[1]))) * float(s[0]))
	return out


## Everyone: the wind-up is over, the Smeltwarden sweeps his ladle: hot metal splashes out in front of him and lies
## in burning puddles for the attack's `splash` seconds (looks on every computer). The host burns whoever stands in a
## puddle every SPLASH_EVERY s. Nothing if he was stunned, knocked down or killed during the wind-up. Returns the spots.
func ladle_splash(uid: int, attack_name: String, target: int = 0) -> Array:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or not m.is_inside_tree() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down):
		return []
	var atk := attack_named(m, attack_name)
	var seconds := float(atk.get("splash", 5.0))
	var spots := splash_spots(m, target)
	_splash_fx(m, spots, seconds)
	if auth.is_host():
		_splash_burns(spots, seconds, float(atk.get("puddle_damage", 4.0)), atk.get("puddle_buildup", {}))
	return spots


func _splash_burns(spots: Array, seconds: float, dmg: float, buildup: Dictionary) -> void:
	var left := seconds
	while left > 0.0 and is_inside_tree():
		await get_tree().create_timer(SPLASH_EVERY, false, true).timeout
		splash_burn_once(spots, dmg, buildup)
		left -= SPLASH_EVERY


## Host: one burn of the puddles (tests call it straight). A dwarf burns once even standing in two. Returns the peers.
func splash_burn_once(spots: Array, dmg: float, buildup: Dictionary) -> Array:
	var burnt := []
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node == null or not is_instance_valid(node) or not node.is_inside_tree():
			continue
		var p := node.global_position
		for s: Vector3 in spots:
			if Vector2(p.x - s.x, p.z - s.z).length() <= SPLASH_R and absf(p.y - s.y) < 0.7:  # (a jump over one is safe)
				auth.hurt(pid, dmg * auth.enemy_scale(), buildup)
				burnt.append(pid)
				break
	if not burnt.is_empty():
		print("MONSTERS: the ladle's puddles burn %s" % [burnt])
	return burnt


## Only looks: a hiss and a splash of glowing drops, then lumpy puddles of molten metal (F1090: a dark crust round a
## bright flickering middle, a few drops round it, sparks spitting up, a glow on the floor) that cool dark and go.
func _splash_fx(m: Monster, spots: Array, seconds: float) -> void:
	Sfx.play("beetle_hiss", m.global_position, 2.0, 0.8)
	Sfx.play("thud", m.global_position, 0.0, 0.7)
	var parent := m.get_parent()
	var mid := Vector3.ZERO
	for i in spots.size():
		var s: Vector3 = spots[i]
		var floor_y := s.y
		if m.is_inside_tree():
			var q := PhysicsRayQueryParameters3D.create(s + Vector3.UP * 0.8, s + Vector3.DOWN * 1.2, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
			var hit := m.get_world_3d().direct_space_state.intersect_ray(q)
			if not hit.is_empty():
				floor_y = hit.position.y
		# F1109 (owner, Dec 2 2nd round: "when he does his thing, it is under the floor"): the brick floor's top sits a
		# little over its collision, so the puddle goes 8 cm up (it was 2 cm: hidden in the bricks).
		var at := Vector3(s.x, floor_y + 0.12, s.z)  # (F1265: 12 cm, the bricks' lumps hid more of it)
		mid += at / spots.size()
		Fx.burst(parent, at + Vector3.UP * 0.5, POUR_COLOR, 8, 3.0)
		var pud := Node3D.new()
		parent.add_child(pud)
		pud.global_position = at
		pud.rotation.y = i * 1.7
		var crust := _blob_mat(Color(0.16, 0.07, 0.04), Color(0.9, 0.25, 0.05), 0.6)
		var hot := _blob_mat(Color(0.9, 0.5, 0.15), Color(1.0, 0.62, 0.18), 4.0)
		_add_blob(pud, SPLASH_R * 1.05, 0.02, i * 7 + 1, crust, Vector2.ZERO)
		_add_blob(pud, SPLASH_R * 0.62, 0.035, i * 7 + 2, hot, Vector2(0.08, -0.05))
		for k in 2:  # a couple of drops beside it (1 cm apart from the floor, never inside the puddle)
			var ang := float(i * 2.3 + k * 2.9)
			_add_blob(pud, 0.16 + 0.06 * k, 0.025, i * 7 + 3 + k, hot, Vector2(cos(ang), sin(ang)) * SPLASH_R * (1.35 + 0.2 * k))
		pud.scale = Vector3(0.2, 1.0, 0.2)
		var t := pud.create_tween()
		t.tween_property(pud, "scale", Vector3.ONE, 0.15)
		t.tween_interval(maxf(0.1, seconds - 0.8))
		t.tween_property(hot, "emission_energy_multiplier", 0.0, 0.8)
		t.parallel().tween_property(crust, "emission_energy_multiplier", 0.0, 0.8)
		t.parallel().tween_property(hot, "albedo_color", Color(0.12, 0.08, 0.06), 0.8)
		t.tween_callback(pud.queue_free)
		var flick := pud.create_tween().set_loops(int(seconds / 0.5) + 1)  # the middle flickers like a forge
		flick.tween_property(hot, "emission_energy_multiplier", 2.6, 0.22 + 0.05 * (i % 3))
		flick.tween_property(hot, "emission_energy_multiplier", 4.0, 0.25)
		_puddle_sparks(pud, seconds, i)
		_puddle_flames(pud, seconds, i)
	if spots.is_empty():
		return
	var light := OmniLight3D.new()  # one warm glow over the whole splash
	light.light_color = POUR_COLOR
	light.light_energy = 2.0
	light.omni_range = 7.0
	light.shadow_enabled = false
	parent.add_child(light)
	light.global_position = mid + Vector3.UP * 0.8
	var lt := light.create_tween()
	lt.tween_interval(maxf(0.1, seconds - 0.8))
	lt.tween_property(light, "light_energy", 0.0, 0.8)
	lt.tween_callback(light.queue_free)


func _blob_mat(albedo: Color, glow: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.emission_enabled = true
	mat.emission = glow
	mat.emission_energy_multiplier = energy
	mat.roughness = 0.45
	return mat


## One lumpy flat blob (no perfect circle): 11 corners at uneven distances, `lift` m over the floor, `off` m aside.
func _add_blob(pud: Node3D, r: float, lift: float, seed_n: int, mat: Material, off: Vector2) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 11
	var ring := []
	for k in n:
		var a := TAU * k / n
		var lump := 0.75 + 0.35 * fmod(absf(sin(seed_n * 12.9898 + k * 78.233)) * 43758.5453, 1.0)
		ring.append(Vector3(off.x + cos(a) * r * lump, lift, off.y + sin(a) * r * lump))
	var c := Vector3(off.x, lift + 0.01, off.y)  # (the middle bulges a little)
	for k in n:
		st.set_normal(Vector3.UP)
		st.add_vertex(c)
		st.add_vertex(ring[(k + 1) % n])
		st.add_vertex(ring[k])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pud.add_child(mi)


## A few sparks spit up from a puddle now and then while it glows.
## F1265 (🔁 F1090/F1109, owner Dec 8: "you still can't see the puddles"): flat glowing blobs were lost in the bricks,
## so every puddle also burns: a ring of flickering flame tongues stands up out of it (seen from anywhere in the room),
## dying down as it cools. Only looks.
const PUDDLE_FLAMES := 6
const PUDDLE_FLAME_HIGH := 0.75  ## m
static var _flame_mesh: CylinderMesh
static var _flame_mat: StandardMaterial3D


func _puddle_flames(pud: Node3D, seconds: float, i: int) -> void:
	if _flame_mesh == null:
		_flame_mesh = CylinderMesh.new()
		_flame_mesh.top_radius = 0.0
		_flame_mesh.bottom_radius = 0.16
		_flame_mesh.height = 1.0
		_flame_mesh.radial_segments = 6
		_flame_mesh.rings = 1
		_flame_mat = StandardMaterial3D.new()
		_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_flame_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_flame_mat.albedo_color = Color(1.0, 0.5, 0.12, 0.85)
		_flame_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in PUDDLE_FLAMES:
		var a := TAU * k / PUDDLE_FLAMES + i * 0.9
		var d := SPLASH_R * (0.25 if k == 0 else 0.6)
		var f := MeshInstance3D.new()
		f.mesh = _flame_mesh
		f.material_override = _flame_mat
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pud.add_child(f)
		var high := PUDDLE_FLAME_HIGH * (1.3 if k == 0 else randf_range(0.6, 1.0))
		f.position = Vector3(cos(a) * d, high * 0.5, sin(a) * d)
		f.scale = Vector3(1.0, high, 1.0)
		var flick := f.create_tween().set_loops(int(seconds / 0.4) + 1)  # each tongue licks up and down on its own beat
		var beat := 0.16 + 0.03 * ((i + k) % 4)
		flick.tween_property(f, "scale:y", high * 0.6, beat)
		flick.tween_property(f, "scale:y", high, beat)
	var die := pud.create_tween()  # the flames sink into the puddle as it cools
	die.tween_interval(maxf(0.1, seconds - 0.8))
	die.tween_callback(func() -> void:
		for f in pud.get_children():
			if f is MeshInstance3D and f.mesh == _flame_mesh:
				f.create_tween().tween_property(f, "position:y", -0.45, 0.8))


func _puddle_sparks(pud: Node3D, seconds: float, i: int) -> void:
	var left := seconds - 0.8
	await get_tree().create_timer(0.3 + 0.15 * (i % 4), false).timeout
	while left > 0.0 and is_instance_valid(pud) and pud.is_inside_tree():
		Fx.burst(pud.get_parent(), pud.global_position + Vector3.UP * 0.1, Color(1.0, 0.75, 0.3), 3, 2.2, Vector3.UP, 25.0, false, 0.6)
		await get_tree().create_timer(0.9, false).timeout
		left -= 0.9


# ================================================================== the Molten Pour (Emberdeep's Forge Foreman, F982)

const POUR_EVERY := 1.0  ## seconds between burns while the metal glows
const POUR_HIGH := 0.8  ## feet this far over the room's floor level (the floor top is +0.25) = on the floor; a raised block's top is +1.25
const POUR_COOL := 1.6  ## seconds it takes to cool dark after the glow
const POUR_COLOR := Color(1.0, 0.45, 0.1)

## Where monster `m` pours from: {spot (where he stands), chain (the great furnace's chain), room (its space)} or {}.
## The chain is a plan prop with `pour_chain` in his dungeon (DungeonBuild); he stands 1.2 m in front of it.
func pour_info(m: Monster) -> Dictionary:
	if m.has_meta("pour_info"):
		return m.get_meta("pour_info")
	var out := {}
	if DungeonBuild.instance != null and not m.dungeon.is_empty():
		for id: int in DungeonBuild.instance.things.keys():
			var th: Dictionary = DungeonBuild.instance.things[id]
			if bool(th.prop.get("pour_chain", false)) and String(th.d.id) == String(m.dungeon.id):
				var t: Transform3D = th.xform
				var fwd := t.basis.z * Vector3(1, 0, 1)
				out = {chain = t.origin, spot = t.origin + fwd.normalized() * 1.2, room = DungeonMap.space_at(m.dungeon, t.origin + Vector3.UP + fwd.normalized() * 1.2)}
				for k in ["spout", "pot"]:  # (F1253: where the metal spills out and wells up, in the plan's numbers)
					var v: Variant = th.prop.get(k)
					if v is Array and (v as Array).size() == 3:
						out[k] = DungeonMap.to_world(m.dungeon, Vector3(float(v[0]), float(v[1]), float(v[2])))
				break
	m.set_meta("pour_info", out)
	return out


## F1252: room -> the time (s, this computer's clock) until which its spike blocks stay down (a pour on its way or flowing).
var _pour_hold := {}


## F1252: does a pour (its wind-up, the flood, the cooling) keep `room`'s spike blocks down right now?
func pour_holds_spikes(room: String) -> bool:
	return Time.get_ticks_msec() / 1000.0 < float(_pour_hold.get(room, 0.0))


## Is a dwarf at `p` on the flooded floor of `room` (inside it, feet on its floor, not up on a raised block)?
static func pour_catches(d: Dictionary, room: String, p: Vector3) -> bool:
	if d.is_empty() or room == "" or not DungeonMap.near_box(d, p, 1.0):
		return false
	var q := DungeonMap.to_local(d, p)
	for s in d.map.spaces:
		if String(s[0]) == room:
			return q.x > float(s[1]) and q.x < float(s[3]) and q.z > float(s[2]) and q.z < float(s[4]) \
				and q.y < float(s[5]) + POUR_HIGH and q.y > float(s[5]) - 0.5
	return false


## Everyone: the Foreman hauls the chain and the Heart floods (looks on every computer). The host burns whoever stands
## on the floor every POUR_EVERY s while it glows, then dazes him `daze` s. Nothing if he was stunned, knocked down
## or killed during the wind-up. Returns whether it poured.
func molten_pour(uid: int, seconds: float, dmg: float, buildup: Dictionary, daze: float = 0.0) -> bool:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or not m.is_inside_tree() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down):
		return false
	var at := pour_info(m)
	var d: Dictionary = m.dungeon
	var room := String(at.get("room", ""))
	if room == "":
		room = DungeonMap.space_at(d, m.global_position + Vector3.UP) if not d.is_empty() else ""
	_pour_fx(m, d, room, seconds, at.get("chain", m.global_position), at.get("spout", Vector3.ZERO), at.get("pot", Vector3.ZERO))
	if auth.is_host():
		if daze > 0.0:
			m.stun.value = 0.0
			m.stun.stunned_left = seconds + daze  # (he stands spent while it glows, and `daze` s after it cools: hit him then)
			m.state = Monster.State.STUNNED
			monster_changed(m)
		_pour_burns(d, room, seconds, dmg, buildup)
	return true


## Host: while the metal glows, every POUR_EVERY s each dwarf on the flooded floor burns.
func _pour_burns(d: Dictionary, room: String, seconds: float, dmg: float, buildup: Dictionary) -> void:
	var left := seconds
	while left > 0.0 and is_inside_tree():
		pour_burn_once(d, room, dmg, buildup)
		await get_tree().create_timer(POUR_EVERY, false, true).timeout
		left -= POUR_EVERY


## Host: one burn of the molten floor (tests call it straight). Returns the peers it burnt.
func pour_burn_once(d: Dictionary, room: String, dmg: float, buildup: Dictionary) -> Array:
	var burnt := []
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node != null and is_instance_valid(node) and node.is_inside_tree() and pour_catches(d, room, node.global_position):
			auth.hurt(pid, dmg * auth.enemy_scale(), buildup)
			burnt.append(pid)
	if not burnt.is_empty():
		print("MONSTERS: the molten pour burns %s" % [burnt])
	return burnt


## Only looks: clanks and a hiss at the chain, then glowing metal spreads over the room's floor from the furnace,
## glows, and cools dark.
func _pour_fx(m: Monster, d: Dictionary, room: String, seconds: float, chain: Vector3, spout := Vector3.ZERO, pot := Vector3.ZERO) -> void:
	Sfx.play("shell_clank", chain, 4.0, 0.6)
	Sfx.play("beetle_hiss", chain, 4.0, 0.7)
	Sfx.play("beetle_rumble", chain, 0.0, 0.8)
	var s: Array = []
	for sp in (d.map.spaces if not d.is_empty() else []):
		if String(sp[0]) == room:
			s = sp
	if s.is_empty():
		return
	var lo := Vector3(float(s[1]), float(s[5]) + 0.3, float(s[2]))
	var hi := Vector3(float(s[3]), float(s[5]) + 0.3, float(s[4]))
	var mid := (lo + hi) * 0.5
	var size := hi - lo
	var node := Node3D.new()
	m.get_parent().add_child(node)
	var o := DungeonMap.to_world(d, mid)
	node.global_transform = Transform3D(d.basis as Basis, o)
	# F1065 (owner, Dec 2: "it looks like a carpet rolling out"): a thick stream of molten metal pours down from the
	# furnace's chain, splashes, and a lumpy glowing front rolls out over the floor (Lava: the moving lava look, crust
	# plates drifting on it, sparks rising). It runs out from the furnace's side of the room (the chain's side).
	var local_chain := (d.inv as Basis) * (chain - o) if not d.is_empty() else Vector3.ZERO
	var from_back := 1.0 if local_chain.z > 0.0 else -1.0
	var sheet := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(size.x - 0.2, size.z - 0.2)
	pm.subdivide_width = 24
	pm.subdivide_depth = 24
	sheet.mesh = pm
	var mat := Lava.fresh()
	mat.set_shader_parameter("reach", 0.0)
	mat.set_shader_parameter("heat", 1.0)  # (set, so the tween can find it)
	mat.set_shader_parameter("bubble", 0.06)
	mat.set_shader_parameter("crust_cover", 0.66)  # (F1251: "dark blobs": fresh metal, only a few small crust islands)
	mat.set_shader_parameter("glow_gain", 1.25)
	mat.set_shader_parameter("flow", Vector2(0.0, -from_back * 0.25))
	sheet.material_override = mat
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if from_back > 0.0:  # (the sheet's front starts at its UV top edge, -z: turn it so that is the chain's side)
		sheet.rotation.y = PI
	node.add_child(sheet)
	var light := OmniLight3D.new()
	light.light_color = POUR_COLOR
	light.light_energy = 0.0
	light.omni_range = maxf(size.x, size.z) * 0.8
	light.position = Vector3.UP * 1.5
	node.add_child(light)
	# the stream: from the chain's height down to the floor, at the chain
	var foot := Vector3(local_chain.x + 1.3, 0.0, local_chain.z - from_back * 0.4)  # (beside the chain, off the boss)
	var top_y := maxf(1.5, local_chain.y + 0.6)
	var thin := 1.0
	if spout != Vector3.ZERO and not d.is_empty():
		# F1253 (owner, Dec 8: "it pours from nowhere"): the metal spills over the furnace's front rim, a short wide
		# tongue down to the floor, while the fire pot behind it brims with glowing metal.
		var ls := (d.inv as Basis) * (spout - o)
		foot = Vector3(ls.x, 0.0, ls.z)
		top_y = maxf(0.3, ls.y)
		thin = 0.5
	if pot != Vector3.ZERO and not d.is_empty():
		var pool := MeshInstance3D.new()
		var pp := PlaneMesh.new()
		pp.size = Vector2(0.56, 0.52)
		pool.mesh = pp
		var pmat := Lava.fresh()
		pmat.set_shader_parameter("heat", 1.0)
		pmat.set_shader_parameter("bubble", 0.08)
		pmat.set_shader_parameter("crust_size", 3.0)
		pool.material_override = pmat
		pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pool.position = (d.inv as Basis) * (pot - o)
		pool.scale = Vector3(0.01, 1.0, 0.01)
		node.add_child(pool)
		var pt := pool.create_tween()
		pt.tween_property(pool, "scale", Vector3.ONE, 0.2)  # (it wells up as the chain is hauled)
		pt.tween_interval(maxf(0.1, seconds - 0.2))
		pt.tween_property(pmat, "shader_parameter/heat", 0.0, POUR_COOL)
		var pl := OmniLight3D.new()  # (the furnace's mouth glows)
		pl.light_color = POUR_COLOR
		pl.light_energy = 2.0
		pl.omni_range = 3.0
		pl.position = pool.position + Vector3.UP * 0.5
		node.add_child(pl)
		pt.parallel().tween_property(pl, "light_energy", 0.0, POUR_COOL)
	var stream := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.32 * thin
	cm.bottom_radius = 0.5 * thin
	cm.height = top_y
	cm.radial_segments = 14
	cm.rings = 10
	stream.mesh = cm
	var smat := Lava.fresh()
	smat.set_shader_parameter("vertical", true)
	smat.set_shader_parameter("flow", Vector2(0.0, -3.5))
	smat.set_shader_parameter("bubble", 0.0)
	smat.set_shader_parameter("crust_size", 6.0)  # (hardly any crust: it is fresh from the furnace)
	stream.material_override = smat
	stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stream.position = foot + Vector3.UP * top_y  # (it grows down from the top as it falls)
	stream.scale = Vector3(1.0, 0.01, 1.0)
	node.add_child(stream)
	var sparks := Lava.sparks(node, Vector3.ZERO, Vector2(size.x - 1.0, size.z - 1.0), 40, 3.0)
	sparks.emitting = false
	var splash := Lava.sparks(node, foot, Vector2(1.2, 1.2), 24, 5.0)
	var spread := 1.3
	var t := node.create_tween()
	t.set_parallel()
	# 1) the stream falls (0.25 s), then the floor floods out from under it
	t.tween_property(stream, "scale", Vector3.ONE, 0.25).set_ease(Tween.EASE_IN)
	t.tween_property(stream, "position:y", top_y * 0.5, 0.25)
	t.tween_property(light, "light_energy", 3.0, 0.4)
	t.tween_property(mat, "shader_parameter/reach", 1.0, spread).set_delay(0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func(): Fx.burst(node, o + (d.basis as Basis) * foot, POUR_COLOR, 14, 4.0)).set_delay(0.25)
	t.tween_callback(func(): sparks.emitting = true).set_delay(0.5)
	# 2) the stream thins and stops before the end
	var stop := maxf(spread + 0.3, seconds - 1.0)
	t.tween_property(stream, "scale", Vector3(0.05, 1.0, 0.05), 0.6).set_delay(stop)
	t.tween_callback(func():
		splash.emitting = false
		stream.visible = false).set_delay(stop + 0.6)
	# 3) it cools dark
	t.chain().tween_interval(maxf(0.1, seconds - stop - 0.6))
	t.chain().tween_property(mat, "shader_parameter/heat", 0.0, POUR_COOL)
	t.parallel().tween_property(mat, "shader_parameter/crust_cover", 0.3, POUR_COOL)  # (F1251: it crusts over as it cools)
	t.parallel().tween_property(light, "light_energy", 0.0, POUR_COOL)
	t.parallel().tween_callback(func(): sparks.emitting = false)
	t.chain().tween_property(sheet, "position:y", -0.4, 0.8)  # (F1251: then sinks into the floor, no pop)
	t.chain().tween_callback(node.queue_free)


## A slag lump's start speed: `speed` m/s along the ground toward `at`, and enough up to fall onto `at` (gravity
## RuneBolt.SLAG_GRAVITY), so it flies in a low arc and lands where the dwarf stood.
static func lob(from: Vector3, at: Vector3, speed: float) -> Vector3:
	var flat := (at - from) * Vector3(1, 0, 1)
	var t := maxf(0.15, flat.length() / maxf(0.1, speed))
	var up := ((at.y - from.y) + 0.5 * RuneBolt.SLAG_GRAVITY * t * t) / t
	return flat.normalized() * speed + Vector3.UP * up


const RING_UP := 1.0  ## m above the floor the ring's "is a pillar in the way?" line runs (a dwarf's chest)

## Everyone: the Bell-Ringer strikes the great bell (F980, owner Nov 28: "a ring wave knocks you flat unless you are
## behind a pillar. Hit him while the bell still hums"). A deep bell note and a bronze ring of light rolls out to
## `radius` m. This computer's own dwarf, if he is within it, on about the same floor and no rock or built piece (a
## pillar) stands between him and the Bell-Ringer, is knocked flat (MonsterManager.bolt_hit; shields don't help, a
## dodge roll does). The host then dazes the Bell-Ringer for `daze` s (stars): your chance to hit him.
## Returns true if this computer's dwarf was caught (tests).
func ring_wave(uid: int, radius: float, hit: Dictionary, daze: float = 0.0) -> bool:
	var m: Monster = monsters.get(uid)
	if m == null or not m.is_alive() or not m.is_inside_tree() or m.stun.is_stunned() or (m.rig != null and m.rig.knocked_down):
		return false
	_ring_fx(m, radius)
	var caught := false
	var tgt := player_node(auth.local_peer_id())
	if tgt != null and tgt.is_inside_tree() and ring_catches(m, tgt, radius):
		# F1050 (owner, Dec 2: "I want to be able to jump over the shockwave"): the wave rolls out along the floor at
		# RING_SPEED; it knocks you flat only if your feet are on the floor when it reaches you (jump it!).
		caught = true
		_ring_track(tgt, m.global_position, radius, hit)
	if auth.is_host() and daze > 0.0:
		m.stun.value = 0.0
		m.stun.stunned_left = daze
		m.state = Monster.State.STUNNED
		monster_changed(m)
	return caught


## Is `dwarf` caught by a ring from `m`: within `radius`, on about the same floor (a floor above or below is safe), and
## nothing solid (rock, a pillar, a wall) on the line between them.
func ring_catches(m: Node3D, dwarf: Node3D, radius: float) -> bool:
	var to := dwarf.global_position - m.global_position
	if absf(to.y) > 3.0 or (to * Vector3(1, 0, 1)).length() > radius:
		return false
	var up := Vector3.UP * RING_UP
	var q := PhysicsRayQueryParameters3D.create(m.global_position + up, dwarf.global_position + up,
		World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return m.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## F1234 (owner, Dec 8: "sometimes it's gonna hit me while I'm in the air"): the ring used to be judged once, at the
## moment it would reach where you stood when the bell rang. Step back or forward and that moment was wrong: it could
## hit you mid-jump, or before it got to you. Now it is followed every physics frame: it knocks this computer's dwarf
## flat on the frame its edge passes his feet where he is now, unless he is in the air right then (a jump). Out of its
## reach when it stops: safe.
func _ring_track(dwarf: Node3D, center: Vector3, radius: float, hit: Dictionary) -> void:
	var t := 0.0
	var start_y := dwarf.global_position.y
	while true:
		await get_tree().physics_frame
		if not is_instance_valid(dwarf) or not dwarf.is_inside_tree():
			return
		t += get_physics_process_delta_time()
		var edge := minf(t * RING_SPEED, radius)
		if ((dwarf.global_position - center) * Vector3(1, 0, 1)).length() <= edge:
			break
		if edge >= radius:
			return  # (ran out of its reach)
	if ring_jumped(dwarf, _floor_under(dwarf, minf(start_y, dwarf.global_position.y))):
		print("BOSS: the ring rolls under a jumping dwarf")
		return
	bolt_hit(hit)


## The height of the floor right under `dwarf` (rock or a built piece, up to 3 m down), or `fallback` if none (his
## height when the bell rang, or now if lower: no floor shape loaded there yet): the ring
## rolls over every bump, so "in the air" is measured from his own floor, not the Bell-Ringer's.
func _floor_under(dwarf: Node3D, fallback: float) -> float:
	var p := dwarf.global_position
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.2, p + Vector3.DOWN * 3.0,
		World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	var hit := dwarf.get_world_3d().direct_space_state.intersect_ray(q)
	return float(hit.position.y) if not hit.is_empty() else fallback


## Is `dwarf` in the air over the ring (feet more than RING_JUMP above the floor the ring rolls on, or off the floor
## at all: F1234, a jump that is just leaving or just landing counts)?
static func ring_jumped(dwarf: Node3D, base_y: float) -> bool:
	var up := dwarf.global_position.y - base_y
	if up > RING_JUMP:
		return true
	return dwarf is CharacterBody3D and not (dwarf as CharacterBody3D).is_on_floor() and up > RING_AIR


## Only looks: the bell's boom, a bronze ring of light rolling out along the floor, and dust.
func _ring_fx(m: Monster, radius: float) -> void:
	var at := m.global_position + Vector3.UP * 0.15
	Sfx.play(Sfx.pick("bell_toll", "parry_ring"), at, 6.0, 0.42 if not Sfx.has("bell_toll") else 1.0, 60.0)
	Sfx.play("beetle_rumble", at, 0.0, 0.7)
	# F1234 (owner, Dec 8: "make the ring that goes up, like around him, a little bit more beautiful"): one thin ring
	# was too plain. Now: a bright leading edge, a soft echo just behind it, a wall of light rising off it that fades
	# upward, a bronze flash at the bell and dust thrown up all round.
	var parent := m.get_parent()
	var secs := radius / RING_SPEED
	var edge := _ring_piece(parent, at, 0.94, Color(1.0, 0.86, 0.55, 1.0))
	var echo := _ring_piece(parent, at, 0.8, Color(1.0, 0.62, 0.25, 0.55))
	var wall := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 1.0
	cm.cap_top = false
	cm.cap_bottom = false
	cm.radial_segments = 48
	cm.rings = 1
	wall.mesh = cm
	var wm := _ring_mat(Color(1.0, 0.74, 0.38, 0.5))
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 1))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 4
	gt.height = 64
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)  # (clear at the top, bright at the floor)
	wm.albedo_texture = gt
	wall.material_override = wm
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(wall)
	wall.global_position = at + Vector3.UP * 0.1
	wall.scale = Vector3(0.3, 0.2, 0.3)
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.75, 0.4)
	flash.light_energy = 5.0
	flash.omni_range = 7.0
	parent.add_child(flash)
	flash.global_position = at + Vector3.UP * 1.2
	var t := edge.create_tween().set_parallel()
	t.tween_property(edge, "scale", Vector3(radius, 1.6, radius), secs)  # (steady: it reaches you when it hits)
	t.tween_property(edge.material_override, "albedo_color:a", 0.0, secs).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	t.tween_property(echo, "scale", Vector3(radius * 0.88, 3.0, radius * 0.88), secs * 1.1)
	t.tween_property(echo.material_override, "albedo_color:a", 0.0, secs * 1.1).set_ease(Tween.EASE_IN)
	t.tween_property(wall, "scale", Vector3(radius * 0.97, 1.8, radius * 0.97), secs)
	t.tween_property(wall, "global_position", at + Vector3.UP * 0.85, secs)  # (its foot stays on the floor as it rises)
	t.tween_property(wm, "albedo_color:a", 0.0, secs).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(flash, "light_energy", 0.0, 0.5).set_ease(Tween.EASE_OUT)
	t.chain().tween_callback(func() -> void:
		for n: Node in [edge, echo, wall, flash]:
			if is_instance_valid(n):
				n.queue_free())
	Fx.burst(parent, at, Color(0.75, 0.62, 0.42), 18, 3.5)
	Fx.burst(parent, at + Vector3.UP * 0.8, Color(1.0, 0.8, 0.45), 10, 2.5, Vector3.UP, 40.0, false, 0.6)  # (bronze sparks off the bell)
	for i in 8:  # dust thrown up as the ring passes
		var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 0.5) / 8.0)
		var d := 0.55 * radius
		var dust_at := at + dir * d
		get_tree().create_timer(d / RING_SPEED, false).timeout.connect(func() -> void:
			if is_instance_valid(parent):
				Fx.dust(parent, dust_at, Color(0.62, 0.55, 0.45), 2, 0.5))


## One glowing floor ring for _ring_fx (a flat torus, `inner` of its outer size).
func _ring_piece(parent: Node, at: Vector3, inner: float, color: Color) -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = inner
	tm.outer_radius = 1.0
	tm.rings = 48
	tm.ring_segments = 6
	ring.mesh = tm
	ring.material_override = _ring_mat(color)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ring)
	ring.global_position = at
	ring.scale = Vector3(0.3, 1.6, 0.3)
	return ring


static func _ring_mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = color
	return mat

const RING_COLOR := Color(1.0, 0.78, 0.4, 0.85)
const RING_TIME := 0.6
const RING_SPEED := 13.0  ## m/s the ring rolls out (F1050: you can see it come and jump it; F1234: was 9, "should be faster")
const RING_JUMP := 0.3   ## m: feet higher than this over its floor and it rolls under you
const RING_AIR := 0.08   ## m: off the floor (jumping) and this high: it rolls under you too (F1234)


## This computer's dwarf was hit by a bolt: judged at once like any blow (block, parry, dodge roll, armour).
func bolt_hit(hit: Dictionary) -> void:
	var h := hit.duplicate()
	h.at = _clock
	_incoming.append(h)


const BLOCK_SHARE := {"burn": 1.0, "chill": 0.5, "poison": 0.0}  ## how much of each effect gets through a block
const PARRY_STOP := 0.14  ## a perfect parry: both fighters freeze a moment (the "tiny slow-down", F870)


## A perfect parry, with no words (F870, owner Nov 25): the blade rings, a spark star flies where the weapons meet,
## and both fighters freeze a moment. Only the parrying player's game shows it (like the hit freeze).
func _parry_feel(m: Monster, dwarf: Node3D) -> void:
	# (F1328, owner Dec 11: "parry, just normal, not a ring": the long ring was cut, then F1371, Dec 13: "it sounds like wood,
	# bring back the metal one". parry_clash = the knock + the clash of two real swords, with the ring dying fast.)
	Sfx.ui(Sfx.pick("parry_clash", "parry"), -2.0)
	if m == null or dwarf == null:
		return
	var at := dwarf.global_position.lerp(m.global_position, 0.4) + Vector3.UP * 1.1  # (a bit nearer the dwarf: the weapon)
	Fx.parry_star(_root, at, m.global_position - dwarf.global_position)
	m.hit_stop(PARRY_STOP)
	if dwarf.has_method("hit_stop"):
		dwarf.hit_stop(PARRY_STOP)
	if dwarf.has_method("add_shake"):
		dwarf.add_shake(0.2)


## A creature hit us: Edge Quartz armor hurts it back, Storm Topaz armor may stun it (host).
func ask_hit_back(uid: int, damage: float) -> void:
	if auth.is_host():
		request_hit_back(uid, damage, auth.local_peer_id())
	else:
		_rpc_hit_back.rpc_id(1, uid, damage)


@rpc("any_peer", "reliable")
func _rpc_hit_back(uid: int, damage: float) -> void:
	if auth.is_host():
		request_hit_back(uid, damage, multiplayer.get_remote_sender_id())


func request_hit_back(uid: int, damage: float, peer: int) -> void:
	if _block_ok.get(uid, -1) != peer or not is_finite(damage):
		return  # only a swing that was aimed at you, once
	_block_ok.erase(uid)
	var m: Monster = monsters.get(uid)
	var ps := auth.get_player(peer)
	if m == null or not m.is_alive() or ps == null:
		return
	var ab := Gems.armor_bonus(ps.inventory)
	if damage > 0.0:
		auth.wear_armor(ps)
	var back := roundi(clampf(damage, 0.0, 100.0) * ab.get("thorns", 0.0))
	var stun := float(m.data.get("stun", 50)) if randf() < ab.get("stun_back", 0.0) else 0.0  # a full stun meter
	if back > 0 or stun > 0.0:
		_hurt_monster(m, peer, back, stun)


@rpc("authority", "call_local", "reliable")
func _ev_shield_block(peer: int, defender: Vector3, attacker: Vector3) -> void:
	if peer != auth.local_peer_id():
		_shield_clang(defender, attacker)


func _shield_clang(defender: Vector3, attacker: Vector3) -> void:
	var outward := ((attacker - defender) * Vector3(1, 0, 1)).normalized()
	var at := defender + Vector3.UP * .85 + outward * .48
	Fx.burst(_root, at, Color("ffcf75"), 7, 3.2, outward + Vector3.UP * .4, 38.)
	Sfx.play("shell_clank", at, -4., 1.18)


## We blocked a hit with a Bog Jade shield: maybe poison the attacker (host).
func ask_blocked(uid: int) -> void:
	if auth.is_host():
		request_blocked(uid, auth.local_peer_id())
	else:
		_rpc_blocked.rpc_id(1, uid)


@rpc("any_peer", "reliable")
func _rpc_blocked(uid: int) -> void:
	if auth.is_host():
		request_blocked(uid, multiplayer.get_remote_sender_id())


func request_blocked(uid: int, peer: int) -> void:
	if _block_ok.get(uid, -1) != peer:
		return  # only a swing that was aimed at you, once
	_block_ok.erase(uid)
	var m: Monster = monsters.get(uid)
	var ps := auth.get_player(peer)
	if m == null or ps == null or ps.node.global_position.distance_to(m.global_position) > 8.0:
		return
	# The defender already played this once, including for ranged blocks.
	if auth.sword_and_shield(ps):
		_ev_shield_block.rpc(peer, ps.node.global_position, m.global_position)
	# A blocked hit wears what blocked it once: the shield if one is equipped, else the weapon in hand.
	var shield_at := ps.inventory.worn_slot("shield")  # (-1 = none worn, F825)
	auth.wear_slot(ps, shield_at if not ps.inventory.get_slot(shield_at).is_empty() else ps.hand_slot())
	var sb := Gems.bonus(Gems.shield_slot(ps.inventory))
	if randf() < sb.get("block_poison", 0.0):  # Bog Jade shield
		m.add_buildup("poison", Ailments.FULL)


## True if a live monster stands on (or just above) the rock at `p`: you can't dig the ground out from
## under it so it falls into a pit (owner, Nov 15, F125).
func standing_over(p: Vector3) -> bool:
	for m: Monster in monsters.values():
		if not m.is_alive() or m.data.get("flies", false):
			continue
		var feet := m.global_position
		var flat := Vector2(p.x - feet.x, p.z - feet.z).length()
		if flat < float(m.data.get("size", 1.0)) * 0.6 + 1.0 and p.y < feet.y + 0.3 and p.y > feet.y - 3.0:
			return true
	return false


const DIVE_GAP := 0.7  ## s between two bats of a pack starting a dive at the same dwarf (they take turns, F460)
var _dives := {}  ## (host) target peer -> when a bat last started a dive at them


## Host: may this bat start a dive at its target now? (Only one every DIVE_GAP seconds per dwarf.)
func may_dive(m: Monster) -> bool:
	if _clock - float(_dives.get(m.target_peer, -INF)) < DIVE_GAP:
		return false
	_dives[m.target_peer] = _clock
	return true


## Host: a short word over a monster's head for everyone ("Dazed!").
func note(m: Monster, text: String) -> void:
	_ev_note.rpc(m.uid, text)


## Host: a charging beetle smashes what it runs into (owner F447): boulders, ruin columns and stone bodies of dead
## creatures burst (their stone and loot drop, like mining them to the end). It thunders on through them.
## Returns how many things it broke this step.
func charge_smash(m: Monster, dir: Vector3) -> int:
	if _root == null or not _root.is_inside_tree() or dir.length() < 0.1:
		return 0
	var size := float(m.data.get("size", 1.0))
	var ball := SphereShape3D.new()
	ball.radius = 0.45 * size + 0.2
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = ball
	q.transform = Transform3D(Basis.IDENTITY, m.global_position + Vector3.UP * (0.5 * size) + dir.normalized() * (0.5 * size + 0.35))
	q.collision_mask = World.TERRAIN_LAYER | Ragdoll.LAYER
	var broke := 0
	var done := {}
	for hit in _root.get_world_3d().direct_space_state.intersect_shape(q, 16):
		var c: Object = hit.collider
		var key := ""
		var ok := false
		var b := Boulders.id_of(c)
		var col := PoiField.column_id_of(c)
		var st := Statue.id_of(c)
		if b >= 0:
			key = "b%d" % b
			ok = not done.has(key) and auth.smash_boulder(b, m.global_position)
		elif col >= 0:
			key = "c%d" % col
			ok = not done.has(key) and auth.smash_column(col, m.global_position)
		elif st >= 0:
			key = "s%d" % st
			ok = not done.has(key) and smash_statue(st, m.global_position)
		if ok:
			done[key] = true
			broke += 1
	return broke


## Host: a swing of a creature that smashes stone (the Foreman) lands: every fallen miner's stone in its reach breaks
## (in front of it; all round for a spin).
func smash_statues_in_reach(m: Monster, atk: Dictionary) -> int:
	var fwd := -Basis(Vector3.UP, m.model.rotation.y).z
	var all_round := String(atk.get("anim", "")).contains("Spin")
	var broke := 0
	for id in statues.keys():
		var at: Vector3 = Statue.where(id, statues[id].pos)
		var to := (at - m.global_position) * Vector3(1, 0, 1)
		if to.length() > float(atk.get("reach", 2.0)) + 0.8 or absf(at.y - m.global_position.y) > 2.0:
			continue
		if not all_round and to.length() > 0.3 and to.normalized().dot(fwd) < 0.2:
			continue
		if smash_statue(id, m.global_position):
			broke += 1
	return broke


## F603: host — a monster's attack lands: break any smash/rubble furniture within its reach.
## F1193 (owner, Dec 8: "the beetles can destroy in the boss room the box, the chair, the table"): a charge's reach is
## its whole run (9-12 m), so every crate, stool and table up to 12 m ahead broke as it ended. A charge breaks no
## furniture now (boulders, columns and stone bodies still burst on its way: charge_smash); a pounce or leap only
## breaks what is right in front of it.
const LUNGE_SMASH_REACH := 1.8


func attack_smash_things(m: Monster, atk: Dictionary) -> void:
	if DungeonBuild.instance == null or m.dungeon.is_empty() or is_charge(atk):
		return
	var fwd := -Basis(Vector3.UP, m.model.rotation.y).z if m.model else Vector3.FORWARD
	var all_round := String(atk.get("anim", "")).contains("Spin")
	var reach := float(atk.get("reach", 2.0)) + 0.3
	if atk.get("lunge", false):
		reach = minf(reach, LUNGE_SMASH_REACH)
	for id: int in DungeonBuild.instance.things.keys():
		var th: Dictionary = DungeonBuild.instance.things[id]
		if th.kind not in ["smash", "rubble"]:
			continue
		if DungeonBuild.instance.is_broken(id):
			continue
		var centre: Vector3 = th.centre
		var to: Vector3 = (centre - m.global_position) * Vector3(1, 0, 1)
		if to.length() > reach + float(th.radius):
			continue
		if absf(centre.y - m.global_position.y) > 2.0:
			continue
		if not all_round and to.length() > 0.3 and to.normalized().dot(fwd) < 0.0:
			continue
		DungeonBuild.instance.request_monster_hit(id)


## Host: a stone body breaks in one go (a beetle charged through it): its loot drops, as if mined.
func smash_statue(id: int, from: Vector3) -> bool:
	var st: Dictionary = statues.get(id, {})
	if st.is_empty():
		return false
	var at: Vector3 = Statue.where(id, st.pos + Vector3.UP * 0.4)
	var out := (from - at) * Vector3(1, 0, 1)
	out = out.normalized() if out.length() > 0.01 else Vector3.FORWARD
	statues.erase(id)
	for d in st.loot:
		auth.spawn_drop(d[0], d[1], at + out * 0.4 + Vector3.UP * 0.3)
	_ev_statue_gone.rpc(id, true)
	return true


## Which way a charge knocks you (F111): off to the side it hit you on, plus a little forward.
static func charge_shove(m: Monster, dwarf_pos: Vector3) -> Vector3:
	var fwd := -m.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var to := dwarf_pos - m.global_position
	to.y = 0.0
	var side := fwd.cross(Vector3.UP).normalized()  # the monster's right
	var which := 1.0 if to.dot(side) >= 0.0 else -1.0
	return (side * which * 7.0 + fwd * 3.0)


## A charge hits the moment it runs into you, not at the end of its run (owner, Nov 22 night: "beetles no longer
## ragdoll u, and don't dmg u"): a straight charge thunders on past you, so by the end of its wind-up it was already
## 2-5 m beyond and every charge counted as a miss.
func _charge_ran_into(hit: Dictionary, dwarf: Node3D) -> bool:
	if not hit.get("charge", false) or _clock < float(hit.get("run_from", INF)):
		return false
	var m: Monster = monsters.get(hit.uid)
	return m != null and is_instance_valid(m) and m.is_alive() and not m.stun.is_stunned() and _in_reach(m, dwarf, hit.reach)


func _in_reach(m: Monster, dwarf: Node3D, reach: float) -> bool:
	var d := m.global_position - dwarf.global_position
	# A ghost on the next stair must also cover the height difference.
	var distance := d.length() if m.data.get("ghost", false) else Vector2(d.x, d.z).length()
	if distance > reach + 0.8 or absf(d.y) >= 2.5:
		return false
	# Not through a wall (owner, Nov 19: a snail hit him through the tower's wall): rock or a built piece in between
	# stops the hit.
	var q := PhysicsRayQueryParameters3D.create(m.global_position + Vector3.UP * 0.6, dwarf.global_position + Vector3.UP * 0.9,
		World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return _root.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## We parried: the host fills the monster's stun meter and staggers it.
func ask_parried(uid: int, stun_amount: float) -> void:
	if auth.is_host():
		request_parried(uid, stun_amount, auth.local_peer_id())
	else:
		_rpc_parried.rpc_id(1, uid, stun_amount)


@rpc("any_peer", "reliable")
func _rpc_parried(uid: int, stun_amount: float) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if auth.is_host() and is_finite(stun_amount) and _parry_ok.get(uid, -1) == sender:
		_parry_ok.erase(uid)
		request_parried(uid, stun_amount, sender)


## A perfect parry: stun the monster. Shield gems of the parrying player add their extras (doc 4.2).
func request_parried(uid: int, stun_amount: float, peer: int = 0) -> void:
	var m: Monster = monsters.get(uid)
	if m == null:
		return
	var ps := auth.get_player(peer)
	if ps:
		var sb := Gems.bonus(Gems.shield_slot(ps.inventory))
		stun_amount = clampf(stun_amount, 0.0, Combat.STUN_SHIELD_PARRY) * (1.0 + sb.get("parry_stun", 0.0))
		for k in ["burn", "chill"]:  # Forge Garnet / Frost Sapphire shield: a chance to give the attacker a stack
			if randf() < sb.get("parry_" + k, 0.0):
				m.add_buildup(k, Ailments.FULL)
		auth.heal(peer, sb.get("parry_heal", 0.0))
	m.stun.add(stun_amount)
	if not m.stun.is_stunned() and combo_goes_on(m):
		pass  # F849 🔁 (owner, Nov 25: "he does two attacks and then just stands there"): a boss swings his whole combo
	elif not m.stun.is_stunned():
		m.state = Monster.State.RECOVER  # staggered for a moment
		m._timer = 0.6
	monster_changed(m)


# ================================================================== everyone updates

@rpc("authority", "call_local", "reliable")
func _ev_spawn(uid: int, kind: String, pos: Vector3, leader: bool, pack: int, variant: String = "", surface := Vector3.ZERO, tough := {}) -> void:
	if not Monsters.LIST.has(kind):
		return  # a creature the game no longer has (an old save's boss or early creature, Nov 19)
	var m: Monster = MONSTER_SCRIPT.new()
	m.setup(uid, kind, leader, pos, variant, tough)
	m.pack_id = pack
	m._mgr = self
	_root.add_child(m)
	m.global_position = pos
	if surface != Vector3.ZERO:
		m.apply_surface(surface)  # (up on a wall or ceiling: climbing, F474/F475)
		m._sent_surface = surface
	monsters[uid] = m
	_next_uid = maxi(_next_uid, uid + 1)


## F881 (owner, Nov 25: bats and Rock Snails died with a dwarf's death cry): their own last sounds.
## Owner, Nov 25: "fix the enemy dying, it doesn't match anyone": every other creature too (tools/art/make_death_sounds.py).
const DEATH_SOUNDS := {"cave_bat": "bat_death", "rock_snail": "snail_death", "rock_beetle": "beetle_death",
	"great_rock_beetle": "beetle_death", "cave_spider": "spider_death", "soot_moth": "moth_death"}


## The ghosts blow apart into mist; the skeleton miners (they rise from the floor) fall into a heap of bones.
static func death_sound(kind: String) -> String:
	if DEATH_SOUNDS.has(kind):
		return DEATH_SOUNDS[kind]
	var data: Dictionary = Monsters.LIST.get(kind, {})
	if data.get("ghost", false):
		return "ghost_boss_death" if data.get("boss", false) else "ghost_death"
	if data.get("rises", false):
		return "boss_death" if data.get("boss", false) else "bones_death"
	if data.get("statue", false):
		return "shell_clank"  # F1321: the living statues (Chain Warden, Forge Golem) clank apart
	return "death"


## F707 (owner's picks, sound rounds 6+7, Nov 26): each creature's own cry when hit, on top of the weapon's hit sound.
const HURT_SOUNDS := {"cave_spider": "spider_hurt", "rock_snail": "snail_hurt", "rock_beetle": "beetle_hurt",
	"great_rock_beetle": "beetle_hurt", "cave_bat": "bat_hurt"}
static func hurt_sound(kind: String) -> String:
	if HURT_SOUNDS.has(kind):
		return HURT_SOUNDS[kind]
	return "bones_hurt" if Monsters.LIST.get(kind, {}).get("rises", false) else ""


## F854 (owner, Nov 25: "the mace makes a sword sound"): blunt weapons land with a dull knock and crunch.
## Creatures that bite, claw or ram you with their own body (no weapon in hand).
const BEASTS := ["cave_bat", "rock_beetle", "great_rock_beetle", "cave_spider", "rock_snail", "soot_moth"]


## The sound when a creature's blow lands on YOU. F925 (owner, Nov 27: "getting hit by a bat sounds like a 'ding'"):
## the old "hit" is a sword landing, so a bite rang like metal. Beasts now land with a soft body hit
## Rounds 12-14 found no bite the owner liked; Nov 28 the owner chose the dwarf's own "oof" (the `hurt` grunt that
## every hit already plays), so a beast's bite adds no sound on top. Armed creatures keep the weapon sounds.
## F1160 (owner, Dec 5: "getting hit by bats has no good hit sound"): the bat's dive lands with a wing slap, a soft body
## hit and a short squeak (tools/art/make_bat_hit.py), on top of the "oof".
## F1335 (owner, Dec 11: "no hit sound when a beetle's charge bumps into you"): a beast's charge (`charge`) lands
## with its shell knocking into you (shell_clank, low), on top of the "oof".
static func you_hit_sound(kind: String, damage: float, attack: String = "", charge := false) -> String:
	if charge and kind in BEASTS:
		return "shell_clank"
	if kind == "foreman" and attack == "Pick Whirl":  # F1341 (owner's pick, Dec 11): the Pit Boss's spin lands hard
		return "hit_warhammer"
	if kind == "cave_bat" or kind == "soot_moth":  # (the Soot Moth's dive lands the same way: a wing slap through you)
		return "bat_hit"
	if kind in BEASTS:
		return ""
	if Monsters.LIST.get(kind, {}).get("ghost", false):  # F1375 (owner, Dec 13): a ghost's blow had no sound at all
		return "ghost_strike"
	# F1198 (owner, Dec 8: "the zing sound is actually when enemies hit me, not me hitting the enemies"): "hit" is
	# made from sword recordings and rang like metal. F1328 (owner, Dec 11, sound page): the blunt knock that replaced it
	# was cut too; an armed creature's blow now plays only the dwarf's "oof", like a bite.
	return ""


func hit_sound(peer: int, heavy: bool) -> String:
	var ps: GameAuthority.PlayerState = auth.get_player(peer) if auth and peer != 0 else null
	var w := Combat.weapon_of(ps.selected_item()) if ps else ""
	# F707 (owner's picks, Nov 26): each weapon lands with its own sound.
	if WEAPON_HITS.has(w):
		return WEAPON_HITS[w]
	if Combat.WEAPONS.get(w, {}).get("type", "") == "blunt":
		return "hit_mace"  # (F1328: hit_blunt cut on the sound page)
	return "hit_heavy" if heavy else "hit"
const WEAPON_HITS := {"axe": "hit_axe", "axe_2h": "hit_axe_2h", "mace": "hit_mace", "mace_2h": "hit_warhammer",
	"spear": "hit_spear"}


@rpc("authority", "call_local", "reliable")
func _ev_remove(uid: int, statue := -1) -> void:
	var m: Monster = monsters.get(uid)
	monsters.erase(uid)
	if m:
		Fx.burst(_root, m.global_position + Vector3.UP * 0.4, m.data.color, 18, 3.0)
		Sfx.play(death_sound(m.kind), m.global_position)
		m.die_visual(statue)  # goes limp, then turns to stone (statue >= 0) or sinks away (only looks)


const HIT_STOP := 0.06        ## seconds both fighters freeze on a hit (owner, Nov 18: "juicy hits")
const HIT_STOP_HEAVY := 0.11  ## ... on a big hit


## What the hitter feels on their own screen (F800): {} on everyone else's screen; the hitter freezes `stop` seconds,
## longer for a killing blow, which also pushes their camera in (`push`). Nobody else's game slows (co-op).
static func hitter_feel(peer: int, local_peer: int, heavy: bool, killed: bool, finisher := false) -> Dictionary:
	if peer == 0 or peer != local_peer:
		return {}
	if killed:
		return {stop = DwarfFeel.KILL_STOP_HEAVY if heavy or finisher else DwarfFeel.KILL_STOP, push = true}
	return {stop = FINISHER_STOP if finisher else (HIT_STOP_HEAVY if heavy else HIT_STOP), push = false}


# ================================================================== stone statues (owner, Nov 18)
# Everything that dies turns to stone where it lies. Mine it with a pickaxe (hits by size: data.statue_hits) for its
# stone and its loot (1 in 50 also a gem). Left alone it crumbles to dust after STATUE_LIFE. The host keeps the list;
# every computer shows its own stone body (Statue).
const STATUE_LIFE := 300.0     ## seconds before an unmined statue crumbles away
const STATUE_REACH := 2.5      ## extra reach (m): the body may have rolled a little from where it died
var statues := {}  ## (host) statue id -> {pos, kind, loot, hits, needed, left}
var _next_statue := 1


## Host: a new statue where this monster died, holding `loot`. Returns its id.
func add_statue(m: Monster, loot: Array) -> int:
	var needed: int = m.data.get("statue_hits", 2)
	var items := loot.duplicate()
	items.append(["stone", needed])  # (one stone for each hit it takes)
	if randf() < Gems.STATUE_CHANCE:  # half the time the creature's own gem (spider: Bog Jade, red: Forge Garnet...)
		items.append([Gems.item_id(Gems.roll(Gems.VARIANT_GEM.get(m.variant, Gems.CREATURE_GEM.get(m.kind, "")))), 1])
	var id := _next_statue
	_next_statue += 1
	statues[id] = {pos = m.global_position, kind = m.kind, loot = items, hits = 0, needed = needed, left = STATUE_LIFE}
	return id


func ask_hit_statue(id: int) -> void:
	if auth.is_host():
		request_hit_statue(auth.local_peer_id(), id)
	else:
		_rpc_hit_statue.rpc_id(1, id)


@rpc("any_peer", "reliable")
func _rpc_hit_statue(id: int) -> void:
	if auth.is_host():
		request_hit_statue(multiplayer.get_remote_sender_id(), id)


## Host: a swing at a statue. Pickaxe only (owner); it breaks after its hits and drops its stone and loot.
func request_hit_statue(peer_id: int, id: int) -> String:
	var ps := auth.get_player(peer_id)
	var st: Dictionary = statues.get(id, {})
	if ps == null or st.is_empty():
		return "gone"
	var at: Vector3 = Statue.where(id, st.pos + Vector3.UP * 0.4)  # where the stone body lies now (it fell after dying)
	var chest: Vector3 = ps.node.global_position + Vector3.UP * 1.1
	if Statue.distance_to(id, chest, at) > GameAuthority.REACH + STATUE_REACH:  # (F952: to its nearest stone, not its middle)
		return "too_far"
	if Items.kind(ps.selected_item()) != "pickaxe":
		auth._tell_feedback(peer_id, {state = "no_tool", point = at, why = "Stone! Use a pickaxe."})
		return "no_tool"
	st.hits += 1
	auth.give_xp(peer_id, 1, "mining")
	var out := (chest - at).normalized()
	if st.hits < st.needed:
		_ev_statue_hit.rpc(id, st.hits, st.needed)
		auth._tell_feedback(peer_id, {state = "hit", hits = st.hits, needed = st.needed, material = Mat.STONE, point = at, normal = out, statue = true})
		return "hit"
	statues.erase(id)
	for d in st.loot:
		auth.spawn_drop(d[0], d[1], at + out * 0.4 + Vector3.UP * 0.3)
	_ev_statue_gone.rpc(id, true)
	auth._tell_feedback(peer_id, {state = "dug", hits = st.hits, needed = st.needed, material = Mat.STONE, point = at, normal = out, boulder = true, statue = true})
	return "dug"


# ================================================================== the Prop Warden's Rally Slam (owner, Nov 21)
# About every 25 s (its rest) he raises his plank and slams it down; the stone of his fallen Lost Miners in his room
# glows and shakes for the 2 s wind-up, then up to 2 of them get up again. Never more than RAISE_MAX_UP miners up at
# once. A hit on him during the slam calls it off; a statue mined away can't be raised. Host decides, everyone sees.
const RAISE_KIND := "lost_miner"
const RAISE_MAX_UP := 3       ## miners standing at once (with the raised ones)
const RAISE_MIN_AGE := 4.0    ## s a statue lies before he can raise it (time to start mining it)
const RAISE_REACH := 16.0     ## m: outside a dungeon (tests), how far he reaches; in one, his own room


## Host: the stone miners he could raise now, nearest first, as many as he may (empty = no Rally Slam).
func raisable_statues(m: Monster) -> Array:
	if not m.dungeon.is_empty() and m.dungeon.map.get("no_raising", false):
		return []  # (this dungeon's boss doesn't raise the fallen: Mossprop, F592)
	var up := 0
	for u in monsters:
		var o: Monster = monsters[u]
		if o.kind == RAISE_KIND and o.is_alive() and o.pack_id == m.pack_id and o.global_position.distance_to(m.global_position) < 30.0:
			up += 1
	var room_for := RAISE_MAX_UP - up
	if room_for <= 0:
		return []
	var found := []
	for id in statues:
		var st: Dictionary = statues[id]
		if st.kind != RAISE_KIND or STATUE_LIFE - float(st.left) < RAISE_MIN_AGE:
			continue
		var p: Vector3 = st.pos
		if m.dungeon.is_empty():
			if p.distance_to(m.global_position) > RAISE_REACH:
				continue
		elif DungeonMap.space_at(m.dungeon, p + Vector3.UP) != m.dungeon_room:
			continue
		found.append([p.distance_to(m.global_position), id])
	found.sort()
	var ids := []
	for f in found.slice(0, mini(room_for, 2)):
		ids.append(f[1])
	return ids


## Host: the slam starts: pick the statues, and everyone sees them glow and shake.
func start_raise(m: Monster, atk: Dictionary) -> void:
	m.raising = raisable_statues(m).slice(0, int(atk.get("raise_miners", 2)))
	if m.raising.is_empty():
		return
	_ev_note.rpc(m.uid, "Rise, my miners!")
	_ev_stir.rpc(PackedInt32Array(m.raising), float(atk.tell))


## A boss in the middle of a `chain` combo (Hald's four mace blows) isn't staggered by one parry (only a full daze bar stops him): each parry still
## dazes him a bit and sparks, but his last, hardest blows come too.
static func combo_goes_on(m: Monster) -> bool:
	return m.data.get("boss", false) and m.state == Monster.State.ATTACK and m._attack.get("chain", false)


## Host: a hit during the slam: called off (the glow stops; he needs a moment, and the move rests as usual).
func cancel_raise(m: Monster) -> void:
	var ids := PackedInt32Array(m.raising)
	m.raising = []
	m.state = Monster.State.RECOVER
	m._attack = {}
	m._timer = 1.2
	_ev_stir.rpc(ids, 0.0)
	_ev_note.rpc(m.uid, "Stopped!")


## Host: the slam lands: each chosen statue still there becomes a Lost Miner again, getting up and coming for you.
func finish_raise(m: Monster) -> Array:
	var uids := []
	for id in m.raising:
		var st: Dictionary = statues.get(id, {})
		if st.is_empty():
			continue  # mined away (or crumbled) during the slam
		statues.erase(id)
		_ev_statue_gone_raised.rpc(id)
		var uid := _next_uid
		_next_uid += 1
		_ev_spawn.rpc(uid, RAISE_KIND, (st.pos as Vector3) + Vector3.UP * 0.3, false, m.pack_id)
		var mon: Monster = monsters.get(uid)
		if mon == null:
			continue
		mon.dungeon = m.dungeon
		mon.dungeon_room = m.dungeon_room
		mon.alert(m.target_peer if m.target_peer != 0 else m.last_hitter)  # (it gets up from its bones, then runs at you)
		var room: Dictionary = _rooms.get(m.pack_id, {})
		if not room.is_empty():
			room.alive.append(uid)  # (the room isn't cleared while they stand)
		uids.append(uid)
	m.raising = []
	return uids


## Everyone: the chosen statues glow and shake for `seconds` (0 = stop).
@rpc("authority", "call_local", "reliable")
func _ev_stir(ids: PackedInt32Array, seconds: float) -> void:
	for id in ids:
		Statue.stir(id, seconds)


@rpc("authority", "call_local", "reliable")
func _ev_statue_gone_raised(id: int) -> void:
	Statue.raise_away(id)


## Host: unmined statues crumble away after a while.
func _statues_step(delta: float) -> void:
	for id in statues.keys():
		statues[id].left -= delta
		if statues[id].left <= 0.0:
			statues.erase(id)
			_ev_statue_gone.rpc(id, false)


@rpc("authority", "call_local", "reliable")
func _ev_statue_hit(id: int, hits: int, needed: int) -> void:
	Statue.hit(id, hits, needed)


@rpc("authority", "call_local", "reliable")
func _ev_statue_gone(id: int, mined: bool) -> void:
	Statue.remove(id, mined)


@rpc("authority", "call_local", "reliable")
func _ev_hp(uid: int, hp: float, stun_frac: float, stunned: bool) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		m.set_hp(hp, stun_frac, stunned)


## Host: the snail pulled into its shell (or came out). Everyone sees it.
func monster_shell(m: Monster, hidden: bool) -> void:
	# Inside its shell a snail can't bite (F105): a bite it was winding up is called off, and when it
	# comes back out it needs a moment before it can start a new one.
	m.state = Monster.State.RECOVER
	m._attack = {}
	m._timer = 1.0
	_ev_shell.rpc(m.uid, hidden)


@rpc("authority", "call_local", "reliable")
func _ev_shell(uid: int, hidden: bool) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		m.show_shell(hidden)
	if hidden:
		# A bite it was winding up was already sent to everyone's screen; it must not land now (F105/F138).
		_incoming = _incoming.filter(func(h): return h.uid != uid)
		if hidden:
			_float_number(m.global_position + Vector3.UP * 1.3, "Hides in its shell!")


## Host: a ghost owes a jump (owner, Nov 25: "if I shoot them from far away ... they stop teleporting": you stood in a
## narrow doorway or corridor, there was no room behind you, and that quarter's jump was lost). A few times a second
## it looks again for a spot behind you; true when it jumped now.
func ghost_owed_jump(m: Monster, target: Node3D) -> bool:
	if not m.has_meta("ghost_jump_owed") or Ghost.hidden(m) or target == null:
		return false
	if _clock < float(m.get_meta("ghost_jump_owed")):
		return false
	m.set_meta("ghost_jump_owed", _clock + 0.3)
	var spot := Ghost.spot_behind(m, target, auth.world.maker if auth and auth.world else null, m.dungeon)
	if spot == Vector3.INF:
		return false
	m.remove_meta("ghost_jump_owed")
	ghost_fade(m, spot)
	return true


## F1369 (owner's idea, Dec 13, Quiet Graves): aim the crossbow at a ghost (right click, crosshair on it) and it
## blinks right behind you at once: a little jump scare, so ghosts can't be shot from afar. Not bosses (their fights
## have their own jumps). The aiming player's game asks; the host checks and picks the spot; everyone sees the blink.
const AIM_JUMP_GAP := 1.2  ## s before the same ghost blinks again
func dodges_aim(m: Monster) -> bool:
	return m != null and m.is_alive() and bool(m.data.get("ghost", false)) and not m.big_bar()


func ask_ghost_dodge(uid: int) -> void:
	if auth.is_host():
		request_ghost_dodge(auth.local_peer_id(), uid)
	else:
		_rpc_ghost_dodge.rpc_id(1, uid)


@rpc("any_peer", "reliable")
func _rpc_ghost_dodge(uid: int) -> void:
	if auth.is_host():
		request_ghost_dodge(multiplayer.get_remote_sender_id(), uid)


## Host: true when the ghost blinked behind `peer` (it was aimed at). No open spot behind you: it stays (and can be hit).
func request_ghost_dodge(peer: int, uid: int) -> bool:
	var m: Monster = monsters.get(uid)
	var ps := auth.get_player(peer)
	if not dodges_aim(m) or ps == null or ps.node == null or Ghost.hidden(m) or m.has_meta("ghost_ambush"):
		return false
	if Combat.weapon_of(ps.selected_item()) != "crossbow" or m.global_position.distance_to(ps.node.global_position) > Combat.BOLT_MAX + 5.0:
		return false
	if _clock < float(m.get_meta("aim_jump_at", -INF)) + AIM_JUMP_GAP:
		return false
	var spot := Ghost.spot_behind(m, ps.node, auth.world.maker if auth.world else null, m.dungeon)
	if spot == Vector3.INF:
		return false
	m.set_meta("aim_jump_at", _clock)
	m.target_peer = peer
	m.hurt_by_someone()  # (it may leave its room: it is right behind you now)
	alert_pack(m, peer)
	ghost_fade(m, spot, true)
	return true


## Host: did this ghost just blink away from an aimed shot (or is it only dots)? Then the bolt misses it.
func blinked_away(m: Monster) -> bool:
	return m != null and (Ghost.hidden(m) or _clock < float(m.get_meta("aim_jump_at", -INF)) + 0.4)


## A ghost fades into mist and comes back at `to` (Ghost; the host picked the spot after a quarter of its health).
## Its swing is called off: the hits it was about to land are dropped everywhere. `quick`: the aim blink (F1369).
func ghost_fade(m: Monster, to: Vector3, quick := false) -> void:
	# Owner, Nov 25 (4th round): "anytime they teleport they should teleport behind me, facing me, and always attack":
	# no daze or push from your hit is carried along; it comes back chasing (CHASE swings the ambush at once).
	m.stun.stunned_left = 0.0
	m.stun.value = 0.0
	m._knock = Vector3.ZERO
	m.state = Monster.State.CHASE
	m._attack = {}
	m._best_dist = INF  # (F873: it came back further away: that isn't "can't get closer", so it doesn't give up)
	m._no_progress = 0.0
	_ev_ghost_fade.rpc(m.uid, to, quick)


@rpc("authority", "call_local", "reliable")
func _ev_ghost_fade(uid: int, to: Vector3, quick := false) -> void:
	_incoming = _incoming.filter(func(h: Dictionary) -> bool: return int(h.get("uid", -1)) != uid)
	var m: Monster = monsters.get(uid)
	if m:
		Ghost.show_fade(m, to, quick)


## F792 (owner's picks, Nov 26): a creature that spots you gives a warning cry (skeletons pitched by size).
static func notice_sound(kind: String) -> String:
	var data: Dictionary = Monsters.LIST.get(kind, {})
	if kind == "cave_spider":
		return "spider_notice"
	if kind in ["rock_beetle", "great_rock_beetle"]:
		return "beetle_notice"
	if data.get("ghost", false):
		return "ghost_notice"
	if data.get("rises", false):
		return "boss_notice" if data.get("boss", false) else "bones_notice"
	return ""  # (snail: owner said skip; bats have none)


func monster_notice(m: Monster) -> void:
	var ps: GameAuthority.PlayerState = auth.get_player(m.target_peer)
	if ps and ps.progress.meet(m.kind):  # F1128: the journal's Creatures page
		auth._progress_dirty[m.target_peer] = true
	if notice_sound(m.kind) != "":
		_ev_notice.rpc(m.uid)


@rpc("authority", "call_local", "reliable")
func _ev_notice(uid: int) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		Sfx.play(notice_sound(m.kind), m.global_position, 0.0, m._voice())


## Host: knocks it down for `seconds` if it can be (Monster.start_knockdown); everyone sees it fall (F594 step 3).
func knock_down_monster(m: Monster, seconds: float) -> bool:
	if not m.start_knockdown(seconds):
		return false
	_ev_knockdown.rpc(m.uid, seconds)
	return true


@rpc("authority", "call_local", "reliable")
func _ev_knockdown(uid: int, seconds: float) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		m.show_knockdown(seconds)


## Host: a pile of bones gets up (F462). Everyone sees it rise.
func monster_rise(m: Monster) -> void:
	_ev_rise.rpc(m.uid)


@rpc("authority", "call_local", "reliable")
func _ev_rise(uid: int) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		m.show_rise()


## A short word floating up over a monster ("Weak spot!").
@rpc("authority", "call_local", "reliable")
func _ev_note(uid: int, text: String) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		_float_number(m.global_position + Vector3.UP * 1.6, text)


@rpc("authority", "call_local", "reliable")
func _ev_hit(uid: int, dmg: int, from := Vector3.ZERO, peer := 0, eff := 0, crit := false, killed := false, finisher := false, cue := CutCue.DEFAULT) -> void:
	var m: Monster = monsters.get(uid)
	if m:
		# Juicy hits (owner, Nov 18): sparks spray AWAY from the hitter, both fighters freeze for a blink (a bigger hit, a
		# longer freeze), the hitter's screen shakes, and a heavy hit bounces the dwarf back a little.
		var heavy := dmg >= 20
		var away := (m.global_position - from) * Vector3(1, 0, 1)
		var dir := (away.normalized() + Vector3.UP * 0.35) if from != Vector3.ZERO and away.length() > 0.01 else Vector3.UP
		# F717: the bits fly from where the weapon touched: on the side facing the hitter, at the creature's chest height.
		var side := -away.normalized() if from != Vector3.ZERO and away.length() > 0.01 else Vector3.ZERO
		# (Owner, Nov 23: a skeleton lying on the floor still got sparks at standing chest height: a body that is knocked
		# down or dead lies low, so the bits come from just above the floor, further out toward the hitter.)
		var lying: bool = m.rig != null and (m.rig.knocked_down or m.rig.dead or m.rig.lying)
		var at := m.global_position + Vector3.UP * (float(m.data.get("height", 1.0)) * (0.12 if lying else 0.55)) 				+ side * float(m.data.get("size", 1.0)) * (0.6 if lying else 0.35)
		if cue == CutCue.BLOCK:
			_shield_clang(m.global_position, from)
		elif m.shell_shut:
			# Hitting a hidden snail: a hard stony clank and sparks (it's barely hurt).
			Fx.burst(_root, m.global_position + Vector3.UP * 0.6, Color(1.0, 0.75, 0.35), 12, 4.5, dir, 40.0)
			Sfx.play("shell_clank", m.global_position)
		else:
			Fx.hit(_root, at, Fx.hit_body(m.kind), dir, heavy, crit, m.data.get("color", Color(0.5, 0.45, 0.4)))
			if m.data.get("ghost", false):
				Sfx.play("ghost_hit", m.global_position, 0.0 if heavy else -3.0, 0.85 if heavy else 1.0)  # (F1373: the ghost cries out, its bones crack; 1 in 4 the old cloth take)
			else:
				if cue == CutCue.HIT:
					Sfx.play("sword_cut", at)
				elif finisher:  # F594 step 2: the combo's last blow lands deeper: its own sound lower, a body thud under it
					Sfx.play(hit_sound(peer, true), m.global_position, 1.5, 0.82)
					Sfx.play("thud", m.global_position, -2.0, 0.8)
				else:
					Sfx.play(hit_sound(peer, heavy), m.global_position)
				var cry := hurt_sound(m.kind)
				if cry != "" and not killed:  # (a killed creature gives its death cry instead)
					Sfx.play(cry, m.global_position, -2.0, m._voice())
		var feel := hitter_feel(peer, auth.local_peer_id(), heavy, killed, finisher)
		m.hit_flash()
		m.hit_stop(feel.get("stop", FINISHER_STOP if finisher else (HIT_STOP_HEAVY if heavy else HIT_STOP)))  # (the killer sees it freeze longer too)
		if not feel.is_empty():
			var me := player_node(peer)
			if me and me.has_method("hit_stop"):
				if DwarfRig.iron_trial and me is Dwarf and me.model.dwarf_rig and me.model.dwarf_rig.free_swing(me.model.dwarf_rig.style.weapon):
					var style=me.model.dwarf_rig.style
					style.impact_hold=.063 if finisher or style.heavy else (.045 if style.weapon in ["mace","mace_2h","axe_2h"] else .029)
				else:
					me.hit_stop(feel.stop)
				me.add_shake(0.55 if finisher else (0.45 if heavy else 0.25))
				if me.has_method("fov_kick") and (heavy or crit or finisher or killed):  # F785: only the big ones
					me.fov_kick(DwarfFeel.FOV_KICK_BIG if finisher or killed else DwarfFeel.FOV_KICK_HEAVY)
				if feel.push:
					me.kill_push()
				if heavy and away.length() > 0.01:
					me.shove(-away.normalized() * 2.2)  # (a heavy hit bounces you back off it)
		_float_number(m.global_position + Vector3.UP * 1.4, str(dmg) + ("!" if crit else ""), heavy, dir, CRIT_COLOR if crit else EFFECT_COLOR[eff + 1], crit, dmg)


@rpc("authority", "unreliable_ordered")
func _ev_poses(ids: PackedInt32Array, pos: PackedVector3Array, yaw: PackedFloat32Array) -> void:
	for i in ids.size():
		var m: Monster = monsters.get(ids[i])
		if m:
			m.set_net(pos[i], yaw[i])


## A number (or a word) that pops up over a creature. Round 2 (owner, Nov 18, the Disney rules: "nothing flies
## straight, not the damage numbers"): it pops in (small, too big, then its size) and flies in an arc, away from the
## hit, up and over; a big hit's number is bigger and warmer.
## The hit number's colour by how the creature takes the damage type (owner, chat 16): resists = grey, normal = white,
## weak to it = yellow. A big hit is still bigger.
const EFFECT_COLOR := [Color(0.6, 0.6, 0.6), Color(1.0, 1.0, 1.0), Color(1.0, 0.85, 0.15)]


## A crit's number: hot red (owner F788: "crits bigger and a different colour").
const CRIT_COLOR := Color(1.0, 0.22, 0.18)


## How big a hit's number is (F788): a bigger hit = a bigger number, a heavy one bigger still, a crit biggest.
static func number_scale(dmg: int, big: bool, crit: bool) -> float:
	var s := clampf(0.8 + float(dmg) / 70.0, 0.8, 1.3)
	return s * (1.25 if big else 1.0) * (1.55 if crit else 1.0)


func _float_number(at: Vector3, text: String, big := false, away := Vector3.ZERO, color := Color(-1, 0, 0), crit := false, dmg := 0) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 64 if (big or crit) else 48
	l.pixel_size = 0.005
	l.outline_size = 14 if crit else (12 if big else 10)
	l.outline_modulate = Color(0.12, 0.0, 0.0) if crit else Color(0.0, 0.0, 0.0)
	l.no_depth_test = true
	l.modulate = color if color.r >= 0.0 else (Color(1.0, 0.62, 0.25) if big else Color(1.0, 0.9, 0.5))
	_root.add_child(l)
	l.global_position = at
	var side := Vector3(away.x, 0.0, away.z)
	side = side.normalized() if side.length() > 0.01 else Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()
	side *= randf_range(0.35, 0.6)
	var rise := 1.0 if (big or crit) else 0.8
	# Grow fast to a big pop, settle to its size, then shrink away while it fades (owner F788).
	var size := number_scale(dmg, big, crit) if dmg > 0 else (1.2 if big else 1.0)
	l.scale = Vector3.ONE * 0.3
	var t := l.create_tween()
	t.tween_property(l, "scale", Vector3.ONE * size * 1.35, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "scale", Vector3.ONE * size, 0.1)
	t.tween_property(l, "scale", Vector3.ONE * size * 0.45, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_method(func(u: float) -> void:
		if is_instance_valid(l):
			l.global_position = at + side * u + Vector3.UP * (rise * 1.6 * u - rise * 0.75 * u * u), 0.0, 1.0, 0.7)  # (an arc: up, over, a little down)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.17)
	t.tween_callback(l.queue_free)


# ================================================================== late joiners

func snapshot() -> Array:
	var out := []
	for m: Monster in monsters.values():
		out.append([m.uid, m.kind, m.global_position, m.leader, m.pack_id, m.hp, m.variant, m.surface, m.tough])
	return out


func load_snapshot(list: Array) -> void:
	for e in list:
		_ev_spawn(e[0], e[1], e[2], e[3], e[4], e[6] if e.size() > 6 else "", e[7] if e.size() > 7 else Vector3.ZERO, e[8] if e.size() > 8 else {})
		if monsters.has(e[0]):  # (skipped if it's a creature the game no longer has)
			monsters[e[0]].hp = e[5]


# ================================================================== the Iron King (F988 step 3)

const KING_BURN_EVERY := 0.5  ## s between a fire ring's burns

## Host: the Iron King's brain gave a move order. Every computer plays the very same move (IronKing.play): his real
## weapon's hit box then decides, on each computer, whether it touched that computer's own dwarf (_king_hit).
func king_order(m: Monster, o: Dictionary) -> void:
	_ev_king.rpc(m.uid, o)


@rpc("authority", "call_local", "reliable")
func _ev_king(uid: int, o: Dictionary) -> void:
	var m: Monster = monsters.get(uid)
	if m == null or not (m.rig is IronKingRig):
		return
	var k := (m.rig as IronKingRig).king
	if k == null or not is_instance_valid(k):
		return
	if not k.has_meta("wired"):
		k.set_meta("wired", true)
		k.hit.connect(_king_hit.bind(uid))
		k.struck.connect(_king_struck.bind(uid))
	k.play(o)
	if m.relics and o.what in IronKingBrain.MOVES:
		m.relics.begin(o.what, "", IronKingBrain.hit_time(o))


## Everyone: his weapon (or shield, or body in the charge) touched someone's hurt bubbles. Only our own dwarf counts
## here: the blow is judged like any monster's (block, parry, dodge roll, armour). Moves marked "shield" (the Hammer
## Slam, the Greataxe Spin) only a shield's perfect parry turns; "roll" ones (the Shield Charge) go through any shield.
func _king_hit(o: Dictionary, who: HitShapes, uid: int) -> void:
	var me := auth.get_player(auth.local_peer_id())
	if me == null or me.node == null or not is_instance_valid(me.node):
		return
	var model = me.node.get("model")
	if model == null or who != model.get("hit_shapes"):
		return
	_incoming.append(king_blow(uid, o))


## The blow of move order `o` as one waiting hit (tests read it).
func king_blow(uid: int, o: Dictionary) -> Dictionary:
	var mv: Dictionary = IronKingBrain.MOVES.get(String(o.get("what", "")), {})
	var parry := String(mv.get("parry", "any"))
	return {uid = uid, at = _clock, damage = float(mv.get("damage", 20)), reach = 0.0, crushing = parry == "shield",
		kd = bool(mv.get("kd", false)), name = String(mv.get("name", "The Iron King")), buildup = {},
		charge = String(o.get("what", "")) == "charge", shield_stops = false, knock = float(mv.get("push", 2.0)),
		ranged = true, king = true, wave = parry == "roll"}


## Everyone: a blow landed. Phase 3's sword leaves a ring of ghost fire (IronKing draws it); the host burns whoever
## stands in it.
func _king_struck(o: Dictionary, _uid: int) -> void:
	if auth.is_host() and o.get("rings", false):
		_king_ring_burns(IronKingBrain.ring_spot(o))


func _king_ring_burns(at: Vector3) -> void:
	var left := IronKingBrain.RING_TIME
	while left > 0.0 and is_inside_tree():
		await get_tree().create_timer(KING_BURN_EVERY, false, true).timeout
		king_ring_burn_once(at)
		left -= KING_BURN_EVERY


## Host: one burn of a fire ring at `at` (tests call it straight). Returns the peers it burnt.
func king_ring_burn_once(at: Vector3) -> Array:
	var burnt := []
	for pid in auth.players:
		var node: Node3D = auth.players[pid].node
		if node == null or not is_instance_valid(node) or not node.is_inside_tree():
			continue
		var p := node.global_position
		if Vector2(p.x - at.x, p.z - at.z).length() <= IronKingBrain.RING_RADIUS and absf(p.y - at.y) < 1.0:
			auth.hurt(pid, IronKingBrain.RING_DPS * KING_BURN_EVERY * auth.enemy_scale(), {})
			burnt.append(pid)
	return burnt
