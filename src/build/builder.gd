class_name Builder
extends Node
## Builder: everything that's been built, and every cave-in. A helper of the GameAuthority,
## using the same pattern: ask_* (your computer) → request_* (host approves) → _ev_* (everyone).
## Lives at Authority/Builder on every computer.

const PIECE_SCRIPT := preload("res://src/build/piece_node.gd")
const CHECK_DELAY := 0.05  ## cave-in checks run a moment after a dig
const WARN_TIME := 1.0  ## dust and rumble before rock falls
const BREAK_DELAY := 2.0  ## soft physics (spec §5): shaky pieces creak and shake for 2 s first

const RUBBLE_DAMAGE := 15.0

var auth: GameAuthority
var structure := Structure.new()
var nodes := {}  ## uid -> PieceNode
var ladders := {}  ## uid -> true for every built ladder (dwarves climb them)
var pieces_root: Node3D
var fall_log: Array[PackedVector3Array] = []  ## every cave-in, for friends who join later
var _next_uid := 1
var _clock := 0.0
var rubble := {}  ## rubble id -> Rubble (fallen pieces lying around, F90)
var _next_rubble := 1
signal message(text: String)  ## a short note for this player (shown at the top of the screen)
var _placed_at := {}  ## host: uid -> when it was placed (careful pick-up works for PICKUP_TIME seconds)
## Taking pieces down (owner, Nov 15, F100): a careful pick-up gives everything back, but only right
## after placing (a misclick); breaking a piece gives back BREAK_SHARE of what it cost.
const PICKUP_TIME := 10.0
const DOOR_SHUT_TIME := 30.0  ## F869 (owner, Nov 25): an open door swings shut by itself after this long
var _door_shut_at := {}  ## host: uid -> when that open door closes by itself
const BREAK_SHARE := 0.5  ## owner, Nov 20: taking a piece down gives half back
var _checks := []  ## host: [time, center, radius]
var _falls := []  ## host: [time, points]
var _breaks := []  ## host: [time, uid]
var _pending_falls: Array[PackedVector3Array] = []  ## falls waiting for that area to load here
var sites := {}  ## Builder's Chest box id -> build site (see _ev_site)
## Ruin test worlds only (dev, owner Nov 21; RuinTests): a ruin's build site goes up all at once, free, no hammer needed.
## Never set in a real game.
var instant_ruins := false
const RUSH_USEC := 60000  ## at most this long per frame (60 ms): the biggest ruin goes up in a few frames, no long freeze
var _site_timer := 0.0
var _site_ticks := 0
const MAX_SITES := 3
const SITE_TICK := 0.5  ## carve every 0.5 s, build every 1 s
## Dev robots (ruintest … slow, F1176): how long each part of a site step took. name -> [times, total µs, worst µs].
var prof := {}
var prof_on := false


func _prof(name: String, t0: int) -> void:
	if not prof_on:
		return
	var us := Time.get_ticks_usec() - t0
	var r: Array = prof.get(name, [0, 0, 0])
	prof[name] = [r[0] + 1, r[1] + us, maxi(r[2], us)]
const CHEST_RANGE := 16.0
const WORK_RANGE := 4.0  ## a blueprint only builds while someone with the Build Hammer stands this close to its chest
const CARVE_RADIUS := 0.8  ## gentle scoops, so the floor under the building stays
const CARVES_PER_TICK := 3
const SITE_DIP := 0.45  ## a blueprint fills dips deeper than this under it and its walkway (F159)


func _ready() -> void:
	auth = get_parent()
	pieces_root = Node3D.new()
	pieces_root.name = "Pieces"
	add_child(pieces_root)


# ================================================================== ask

func ask_place(piece: String, family: String, pos: Vector3, rot: int) -> void:
	if auth.is_host():
		request_place(auth.local_peer_id(), piece, family, pos, rot)
	else:
		_rpc_place.rpc_id(1, piece, family, pos, rot)


## smash = false: careful pick-up (all back, only right after placing); true: break it (half back).
func ask_remove(uid: int, smash: bool = false) -> void:
	if auth.is_host():
		var why := request_remove(auth.local_peer_id(), uid, smash)
		if why != "":
			message.emit(why)
	else:
		_rpc_remove.rpc_id(1, uid, smash)


## Open or close a built door (E while looking at it).
func ask_door(uid: int) -> void:
	if auth.is_host():
		request_door(auth.local_peer_id(), uid)
	else:
		_rpc_door.rpc_id(1, uid)


@rpc("any_peer", "reliable")
func _rpc_door(uid: int) -> void:
	if auth.is_host():
		request_door(multiplayer.get_remote_sender_id(), uid)


@rpc("any_peer", "reliable")
func _rpc_place(piece: String, family: String, pos: Vector3, rot: int) -> void:
	if auth.is_host() and pos.is_finite():
		request_place(multiplayer.get_remote_sender_id(), piece, family, pos, rot)


@rpc("any_peer", "reliable")
func _rpc_remove(uid: int, smash: bool = false) -> void:
	if auth.is_host():
		var why := request_remove(multiplayer.get_remote_sender_id(), uid, smash)
		if why != "":
			_ev_message.rpc_id(multiplayer.get_remote_sender_id(), why)


## A note for one player (why their take-down didn't work).
@rpc("authority", "reliable")
func _ev_message(text: String) -> void:
	message.emit(text)


# ================================================================== approve (host)

## Why this piece can't go here, or "" if it can. Used by the host to approve, and by
## the ghost to turn red (same rules on both sides).
func problem(ps: GameAuthority.PlayerState, piece: String, family: String, pos: Vector3, rot: int) -> String:
	if not Pieces.allowed(piece, family):
		return "Can't be made from %s" % Pieces.FAMILIES.get(family, {}).get("name", family)
	if ps.node.global_position.distance_to(pos) > Pieces.BUILD_REACH + 1.0:
		return "Too far away"
	var free := free_build(ps)
	var station_why := "" if free else station_problem(piece, family, pos)
	if station_why != "":
		return station_why
	# F159: floors and foundations level their ground; the rules below look at the rock as it will be.
	last_level = Pieces.level_plan(piece, family, pos, rot, auth.world.sdf_smooth)
	if last_level.steep:
		return "Too steep here: dig the high side down first (more than 1 m of rock)"
	var sdf := Pieces.levelled_sdf(auth.world.sdf_at, last_level, piece, pos, rot)
	var rock := Pieces.rock_problem(piece, pos, rot, sdf)
	if rock != "":
		return rock
	if structure.overlaps(piece, pos, rot):
		return "Something is already there"
	var b := Pieces.box(piece, pos, rot)
	for pid in auth.players:
		var body: Vector3 = auth.players[pid].node.global_position
		if b.grow(0.1).has_point(body + Vector3.UP * 0.3) or b.grow(0.1).has_point(body + Vector3.UP * 1.1):
			if piece == "stairs_spiral" and _clear_of_spiral(body, pos, rot):
				continue  # F780: standing under the new flight (on the landing below) is fine
			return "Someone is in the way"
	var anchored := Pieces.touches_rock(piece, pos, rot, sdf, family)
	last_steady = structure.preview_stability(piece, family, pos, rot, anchored)
	if last_steady < Pieces.MIN_STABILITY:
		return "Not steady enough here"
	if free:
		return ""
	var cost := Pieces.cost(piece, family)
	for item in cost:
		if ps.inventory.count_of(item) < cost[item]:
			return "Needs %d %s" % [cost[item], Items.display_name(item)]
	var fill_n: int = last_level.fill.size()
	if fill_n > ps.inventory.count_of("dirt") + ps.inventory.count_of("stone") - int(cost.get("dirt", 0)) - int(cost.get("stone", 0)):
		return "Needs %d dirt or stone to fill the dip under it" % fill_n
	return ""


## The level plan of the last piece checked (the ghost shows it; Pieces.level_plan).
var last_level := {cut = [], fill = [], fill_ground = [], steep = false}
var last_steady := 1.0  ## how steady the last checked piece would be (F768: the ghost turns yellow when shaky)


## Host: level the ground under a piece that was just approved (F159). Cut rock drops like digging (into your bag);
## each filled patch takes 1 dirt (or stone) from the bag. Every computer gets the same rock edits.
func _level_ground(ps: GameAuthority.PlayerState, peer_id: int, plan: Dictionary) -> void:
	var counts := {}
	var mid := Vector3.ZERO
	for c in plan.cut:
		var more: Dictionary = auth._host_dig(c + Vector3.UP * (Pieces.LEVEL_CUT_R + 0.02), Items.tier("pickaxe_stone"), Pieces.LEVEL_CUT_R)
		for m in more:
			counts[m] = counts.get(m, 0) + more[m]
		mid = c
	if not counts.is_empty():
		auth._give_dig_drops(ps, counts, mid + Vector3.UP * 0.8)
	for f in plan.fill:
		var item := "dirt" if ps.inventory.count_of("dirt") > 0 else "stone"
		if not free_build(ps) and not ps.inventory.remove(item, 1):  # (F9 free building fills dips for free)
			break
		auth.host_fill(f - Vector3.UP * (Pieces.LEVEL_FILL_R + 0.02), Pieces.LEVEL_FILL_R, Mat.DIRT if item == "dirt" else Mat.STONE)
	if not plan.fill.is_empty():
		auth._send_inventory(peer_id)


func request_place(peer_id: int, piece: String, family: String, pos: Vector3, rot: int) -> String:
	var ps := auth.get_player(peer_id)
	if ps == null or not Pieces.LIST.has(piece) or not pos.is_finite():
		return "?"
	if not Pieces.valid_rot(rot):
		rot = 0
	var why := problem(ps, piece, family, pos, rot)
	if why != "":
		return why
	var level := last_level.duplicate(true)
	if not free_build(ps):
		var cost := Pieces.cost(piece, family)
		for item in cost:
			ps.inventory.remove(item, cost[item])
	_level_ground(ps, peer_id, level)
	var uid := _next_uid
	_next_uid += 1
	_ev_add_piece.rpc(uid, piece, family, pos, rot, Pieces.touches_rock(piece, pos, rot, auth.world.sdf_at, family))
	_placed_at[uid] = _clock
	auth.give_xp(peer_id, 2, "crafting")
	match Pieces.LIST[piece].get("use", ""):  # furniture that does something (Furnish tab, owner Nov 19)
		"bed":
			auth.set_bed(peer_id, "p%d" % uid)  # you wake up in your newest bed; it's yours (F727)
		"store":
			auth.storage.create_box(piece, pos, Pieces.yaw_of(rot), peer_id)
	return ""


## Seconds left to pick piece `uid` up with everything back (0 = too late; -1 = we don't know: only the host times it).
func pickup_seconds_left(uid: int) -> float:
	if not auth.is_host():
		return -1.0
	return maxf(0.0, PICKUP_TIME - (_clock - float(_placed_at.get(uid, -INF))))


## Host: take piece `uid` down. Returns "" when done, or why not (shown to the player).
## Careful pick-up (smash = false) gives back everything, but only within PICKUP_TIME seconds of
## placing it; breaking it (smash = true) works any time and gives back half (rounded down, at least 1).
func request_remove(peer_id: int, uid: int, smash: bool = false) -> String:
	var ps := auth.get_player(peer_id)
	if ps == null or not structure.pieces.has(uid):
		return "?"
	var p: Dictionary = structure.pieces[uid]
	if ps.node.global_position.distance_to(p.pos) > Pieces.BUILD_REACH + 1.0:
		return "Too far away"
	var fresh: bool = _clock - float(_placed_at.get(uid, -INF)) <= PICKUP_TIME
	if not smash and not fresh:
		return "Too late to pick it up (only right after placing). Press X to break it for half back."
	var cost := Pieces.cost(p.piece, p.family)
	for item in cost:
		var n: int = cost[item] if not smash else maxi(1, floori(cost[item] * BREAK_SHARE))
		var left := ps.inventory.add(item, n)
		if left > 0:
			auth.spawn_drop(item, left, p.pos + Vector3.UP)
	_placed_at.erase(uid)
	_ev_remove_piece.rpc(uid)
	return ""


## Building polish spec §3: wood pieces need a Workbench, stone/brick a Mason's Table, copper an
## Anvil at the piece's level (more extras around the station = higher level). F837 (owner, Nov 24): anywhere in
## the world, not within 20 m any more (the best one of that kind counts).
const STATION_KIND := {"workbench": "workbench", "mason": "masonry_table", "anvil": "anvil"}


## Host: a player wants to open/close door `uid`. They must be close to it.
func request_door(peer_id: int, uid: int) -> bool:
	var ps := auth.get_player(peer_id)
	var p: Dictionary = structure.pieces.get(uid, {})
	if ps == null or p.is_empty() or not p.piece in Pieces.DOORS:
		return false
	if ps.node and ps.node.global_position.distance_to(p.pos) > Pieces.BUILD_REACH:
		return false
	var open_to := 0
	_door_shut_at.erase(uid)
	if int(p.get("open", 0)) != 0:
		_ev_door.rpc(uid, 0)
	else:
		# Open AWAY from the player: which side of the door are they on? (door front = its +z)
		var side := 1.0
		if ps.node:
			var to_player: Vector3 = Basis(Vector3.UP, Pieces.yaw_of(p.rot)).inverse() * (ps.node.global_position - p.pos)
			side = signf(to_player.z) if absf(to_player.z) > 0.01 else 1.0
		open_to = -1 if side > 0.0 else 1
		_ev_door.rpc(uid, open_to)
		_door_shut_at[uid] = _clock + DOOR_SHUT_TIME
	if p.piece == "gate_leaf":
		var partner := _find_gate_partner(uid, p)
		if partner != -1:
			_ev_door.rpc(partner, -open_to)
			_door_shut_at.erase(partner)
			if open_to != 0:
				_door_shut_at[partner] = _clock + DOOR_SHUT_TIME  # F810: it is turned round, so "its back" is the other way: both swing alike
	return true


## F810: every gate leaf near `at` turned round against the gateway it hangs in shows its look mirrored, so its
## ring faces the same way as the gateway's front (PieceNode.look_flipped). Runs on every screen.
func _flip_gate_leaves(at: Vector3) -> void:
	for uid in structure.near(AABB(at - Vector3(3, 2, 3), Vector3(6, 4, 6))):
		var p: Dictionary = structure.pieces[uid]
		if p.piece != "gate_leaf" or not nodes.has(uid):
			continue
		var flip := false
		for g in structure.near(AABB(p.pos - Vector3(2.2, 0.5, 2.2), Vector3(4.4, 1, 4.4))):
			var q: Dictionary = structure.pieces[g]
			if q.piece == "gateway" and absf(q.pos.y - p.pos.y) < 0.3 					and absf(absf(angle_difference(Pieces.yaw_of(p.rot), Pieces.yaw_of(q.rot))) - PI) < 0.1:
				flip = true
		(nodes[uid] as PieceNode).set_look_flipped(flip)


## Partner leaf of a double gate: same piece, complementary rotation (differ by 2), same height, ~1 leaf-width apart.
func _find_gate_partner(uid: int, p: Dictionary) -> int:
	var leaf_w: float = Pieces.LIST["gate_leaf"].size.x
	for other_uid in structure.pieces:
		if other_uid == uid:
			continue
		var q: Dictionary = structure.pieces[other_uid]
		if q.piece != "gate_leaf":
			continue
		if absi(p.rot - q.rot) != 2:
			continue
		if absf(p.pos.y - q.pos.y) > 0.1:
			continue
		if absf(p.pos.distance_to(q.pos) - leaf_w) > 0.25:
			continue
		return other_uid
	return -1


## Is there a built ladder at `pos` (a dwarf's feet)? Same reach as rope ladders.
func ladder_at(pos: Vector3) -> bool:
	for uid in ladders:
		var p: Dictionary = structure.pieces.get(uid, {})
		if p.is_empty():
			continue
		var d: Vector3 = pos - p.pos
		if Vector2(d.x, d.z).length() < 0.8 and d.y > -0.5 and d.y < Pieces.LIST.ladder.size.y + 0.3:
			return true
	return false


## Where a blueprint's Builder's Chest goes: just outside the building, on the side nearest
## `from` (the player), on open floor. Tries all four sides. Vector3.INF = nowhere fits.
static func chest_spot(size: Vector3, origin: Vector3, rot: int, from: Vector3, sdf: Callable) -> Vector3:
	var sides := []
	for k in 4:
		var dir := Basis(Vector3.UP, (rot + k) * PI / 2.0) * Vector3(0, 0, 1)
		var reach: float = (size.z if k % 2 == 0 else size.x) * 0.5 + 1.5
		sides.append(origin + dir * reach)
	sides.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(from) < b.distance_to(from))
	for c: Vector3 in sides:
		# Look for a floor from 2 m above the building's base down to 3 m below it.
		var y := origin.y + 2.0
		while y > origin.y - 3.0:
			var here := Vector3(c.x, y, c.z)
			if float(sdf.call(here)) <= 0.0:
				if float(sdf.call(here + Vector3.UP * 0.5)) > 0.0 and float(sdf.call(here + Vector3.UP * 1.2)) > 0.0:
					return here + Vector3.UP * 0.25
				break  # rock straight away: this side is inside the mountain
			y -= 0.25
	return Vector3.INF


## Dev god mode (F9, owner Nov 22): with the hammer you can build anything, free, with no station nearby.
static func free_build(ps: GameAuthority.PlayerState) -> bool:
	return ps != null and ps.vitals != null and ps.vitals.god


func station_problem(piece: String, family: String, pos: Vector3) -> String:
	var kind: String = STATION_KIND[Pieces.station_for(family)]
	var need := Pieces.needed_level(piece, family)
	var best := 0
	var nearest: Station = null
	for st in auth.stations.values():
		if st.kind == kind:
			var lvl: int = (st as Station).level()
			if lvl > best:
				best = lvl
				nearest = st
	var name := Items.display_name(kind)
	if nearest == null:
		return "Needs a %s (build one anywhere)" % name
	if best < need:
		var extra := nearest.next_extra()
		return "Needs %s level %d (build a %s next to it)" % [name, need, Items.display_name(extra)] if extra != "" \
			else "Needs %s level %d" % [name, need]
	return ""


# ================================================================== everyone updates

@rpc("authority", "call_local", "reliable")
func _ev_add_piece(uid: int, piece: String, family: String, pos: Vector3, rot: int, anchored: bool) -> void:
	if not batch:
		# each material its own sound (owner, Nov 24): wood, brick, everything else stone
		Sfx.play("build_wood" if family.begins_with("plank") else "build_brick" if family == "clay_brick" else "build_stone", pos, -2.0)
	structure.add(uid, piece, family, pos, rot, anchored)
	var n: PieceNode = PIECE_SCRIPT.new()
	n.uid = uid
	n.piece = piece
	n.family = family
	n.look = Pieces.look_at(piece, pos)  # F1229: broken walls differ along a wall (from the spot: same for everyone)
	pieces_root.add_child(n)
	n.global_position = pos
	n.rotation.y = Pieces.yaw_of(rot)
	if auth and auth.world and not Pieces.leg_spots(piece, family).is_empty():
		n.set_legs(Pieces.leg_drops(piece, family, pos, rot, auth.world.sdf_at))  # F162: legs down to the rock
	nodes[uid] = n
	if piece == "stairs_spiral":
		_recap_spirals(pos)
	if piece == "ladder":
		ladders[uid] = true
	if piece == "gate_leaf" or piece == "gateway":
		_flip_gate_leaves(pos)
	var later := batch or _loading  # F417: a ruin or a saved world: each neighbour is touched up once, at the end
	if piece in ["stairs", "stairs_corner"] or Pieces.LIST[piece].get("place", "") == "cell":
		if later:
			_later_lips.append(pos)
		else:
			_relip_stairs(pos)
	if _affects_gaps(piece):
		if later:
			_later_gaps.append(pos)
		else:
			_refill_gaps(pos)
	_next_uid = maxi(_next_uid, uid + 1)
	if auth.is_host() and not batch:
		var t0 := Time.get_ticks_usec()
		structure.settle_added(uid)
		_prof("    strength spread after adding", t0)  # (F565: a new piece only makes things steadier: no whole-world check)
	elif batch:
		_batch_added = true
		_batch_new.append(uid)
	if not batch and not _loading:  # F724: a puff of chips and dust as it goes up (everyone sees it: this runs on every screen)
		Fx.build_puff(get_parent(), Pieces.box(piece, pos, rot), family)


## Many pieces at once (the world placing a ruin): no sound per piece, and the strength check (it looks at every
## piece, so doing it per piece took minutes for the 700-piece outpost) runs once at the end.
var batch := false
var _loading := false  ## reading a saved world's pieces (load_snapshot)


## F565 🔁: something was taken down during this batch (only then is the whole strength check needed at its end).
var _batch_removed := false
## F819: pieces were added during this batch. Their strength is worked out once at its end; before, a placed ruin kept
## strength 0 everywhere, so a tower whose only missing piece was high up could never be rebuilt (nothing new below it
## spread strength up).
var _batch_added := false
var _batch_new: Array[int] = []  ## (the pieces added in this batch: their strength spreads out from them at its end)
## F417 (Nov 27): the 1046-piece Brickcrown froze the game for 8 s, 4.5 s of it the gap beams and stair lips of every
## neighbour being worked out again after each new piece. In a batch (and while a save loads) only the spots are noted
## here, and touch_up_later() does each piece near them once.
var _later_gaps: Array[Vector3] = []
var _later_lips: Array[Vector3] = []


## F417: ends the batch a little at a time (a ruin of 1000 pieces): the touch-ups, then the strength spreading out,
## each stopping after about `budget_ms`. False = call again next frame; true = the batch is over.
func finish_batch(budget_ms: float) -> bool:
	var t0 := Time.get_ticks_usec()
	if not touch_up_later(budget_ms):
		return false
	if auth.is_host() and _batch_added and not _batch_removed:
		if not _batch_new.is_empty():
			structure.settle_start(_batch_new)
			_batch_new.clear()
		if not structure.settle_step(maxf(budget_ms - (Time.get_ticks_usec() - t0) / 1000.0, 1.0)):
			return false
		_batch_added = false  # (done: end_batch has nothing left to settle)
	end_batch()
	return true


var _touch_lips: Array = []
var _touch_gaps: Array = []


## Does the noted touch-ups. `budget_ms` > 0: stops after about that long and returns false (call again next frame);
## true = all done.
func touch_up_later(budget_ms: float = -1.0) -> bool:
	var t0 := Time.get_ticks_usec()
	if not _later_lips.is_empty() or not _later_gaps.is_empty():
		var lips := {}
		for uid in _touch_lips:
			lips[uid] = true
		for at in _later_lips:
			for uid in structure.near(AABB(at - Vector3(3.5, 3.5, 3.5), Vector3(7, 7, 7))):
				lips[uid] = true
		var gaps := {}
		for uid in _touch_gaps:
			gaps[uid] = true
		for at in _later_gaps:
			for uid in structure.near(AABB(at - Vector3(4.5, 3.0, 4.5), Vector3(9, 6, 9))):
				gaps[uid] = true
		_later_lips.clear()
		_later_gaps.clear()
		_touch_lips = lips.keys()
		_touch_gaps = gaps.keys()
	while not _touch_lips.is_empty() or not _touch_gaps.is_empty():
		if budget_ms > 0.0 and Time.get_ticks_usec() - t0 > budget_ms * 1000.0:
			return false
		if not _touch_lips.is_empty():
			_relip_one(_touch_lips.pop_back())
		else:
			_refill_one(_touch_gaps.pop_back())
	return true


func end_batch() -> void:
	batch = false
	touch_up_later()
	if auth.is_host() and _batch_removed:
		_queue_shaky()
	elif auth.is_host() and _batch_added:
		structure.settle_many(_batch_new)  # (only adding: nothing falls, every piece just gets its real strength)
	_batch_removed = false
	_batch_added = false
	_batch_new.clear()


@rpc("authority", "call_local", "reliable")
func _ev_remove_piece(uid: int) -> void:
	var p: Dictionary = structure.pieces.get(uid, {})
	var shaky := []
	if auth and auth.is_host() and not batch:
		var t0 := Time.get_ticks_usec()
		shaky = structure.remove_settled(uid)  # (F1176: only what leaned on it is checked again, not the whole world)
		_prof("    strength check after taking one down", t0)
	else:
		structure.remove(uid)
	ladders.erase(uid)
	var n: Node = nodes.get(uid)
	nodes.erase(uid)
	if n:
		n.queue_free()
	if not p.is_empty() and p.piece == "stairs_spiral":
		_recap_spirals(p.pos)
	if not p.is_empty() and Pieces.LIST[p.piece].get("place", "") == "cell":
		_relip_stairs(p.pos)
	if not p.is_empty() and _affects_gaps(p.piece):
		_refill_gaps(p.pos)
	if auth.is_host() and not p.is_empty():
		if not batch:
			_queue_shaky(shaky)  # (in a batch: once, at end_batch)
		else:
			_batch_removed = true
		if Pieces.LIST[p.piece].get("use", "") == "store":
			_spill_furniture(p)
		if Pieces.LIST[p.piece].get("use", "") == "bed":
			auth.bed_gone("p%d" % uid)  # its owner wakes up at the world start again (F727)
		if Pieces.LIST[p.piece].get("supports_rock", false):
			queue_check(Pieces.box(p.piece, p.pos, p.rot).end, 1.5)  # was holding rock up!


@rpc("authority", "call_local", "reliable")
func _ev_door(uid: int, open: int) -> void:  ## 0 = closed, 1 = swung to the door's front (+z), -1 = to its back
	if not structure.pieces.has(uid):
		return
	structure.pieces[uid]["open"] = open
	Sfx.play("build", structure.pieces[uid].pos, -8.0, 1.6 if open != 0 else 1.3)
	if nodes.has(uid):
		(nodes[uid] as PieceNode).set_open(open)


@rpc("authority", "call_local", "reliable")
func _ev_warn(center: Vector3) -> void:
	Sfx.play("dig_break", center, 4.0, 0.55)  # deep rumble before a cave-in
	Fx.burst(get_parent(), center, Color(0.55, 0.5, 0.45), 30, 1.5)


@rpc("authority", "call_local", "reliable")
func _ev_cave_in(points: PackedVector3Array) -> void:
	fall_log.append(points)
	_pending_falls.append(points)
	_apply_pending_falls()


func _apply_pending_falls() -> void:
	var still: Array[PackedVector3Array] = []
	for pts in _pending_falls:
		var b := _bounds(pts)
		if not auth.world.is_ready_at(b.get_center(), b.size.length() * 0.5 + 1.0):
			still.append(pts)
			continue
		var counts := auth.world.remove_voxels(pts)
		_rubble(b, counts)
		if auth.is_host():
			_after_fall(b, counts)
	_pending_falls = still


# ================================================================== host: checks over time

## Called by the authority after every dig (and by us after a support is removed).
func queue_check(center: Vector3, radius: float) -> void:
	for c in _checks:
		if c[1].distance_to(center) < 2.0:
			return  # one check per area at a time
	_checks.append([_clock + CHECK_DELAY, center, radius])


## Rock was dug near some pieces: are they still touching rock?
func reanchor_near(center: Vector3, radius: float) -> void:
	var changed := false
	for uid in structure.pieces:
		var p: Dictionary = structure.pieces[uid]
		if not p.anchored or p.pos.distance_to(center) > radius + 4.0:
			continue
		if not Pieces.touches_rock(p.piece, p.pos, p.rot, auth.world.sdf_at, p.family):
			p.anchored = false
			changed = true
	if changed:
		_queue_shaky()


## F748 (Nov 29): reanchor_near for a whole patch of digs at once (a ruin clearing its room). One pass over the
## pieces instead of one per ball: with every ruin built behind the loading screen, 1000s of balls x 1000s of pieces
## made frames of 1-4 s. Same result: each piece within radius + 4 m of any ball is checked once, after the dig.
func reanchor_near_many(centers: PackedVector3Array, radius: float) -> void:
	if centers.is_empty():
		return
	var reach := radius + 4.0
	var box := AABB(centers[0], Vector3.ZERO)
	for c in centers:
		box = box.expand(c)
	box = box.grow(reach)
	var changed := false
	for uid in structure.pieces:
		var p: Dictionary = structure.pieces[uid]
		if not p.anchored or not box.has_point(p.pos):
			continue
		var near := false
		for c in centers:
			if p.pos.distance_to(c) <= reach:
				near = true
				break
		if near and not Pieces.touches_rock(p.piece, p.pos, p.rot, auth.world.sdf_at, p.family):
			p.anchored = false
			changed = true
	if changed:
		_queue_shaky()


func _process(delta: float) -> void:
	_clock += delta
	if not _pending_falls.is_empty():
		_apply_pending_falls()
	if not auth.is_host():
		return
	if instant_ruins:
		for box_id in sites.keys():  # (every frame, not every tick: as fast as it can)
			var chest: Dictionary = auth.storage.get_box(box_id)
			if sites[box_id].has("ruin") and not chest.is_empty():
				_rush(box_id, sites[box_id], chest)
	_site_timer -= delta
	if _site_timer <= 0.0:
		_site_timer = SITE_TICK
		_site_ticks += 1
		if not sites.is_empty():
			_tick_sites()
	if _check_task >= 0 and WorkerThreadPool.is_task_completed(_check_task):
		WorkerThreadPool.wait_for_task_completion(_check_task)
		_check_task = -1
		_warn_falls(_check_out)
	while _check_task < 0 and not _checks.is_empty() and _checks[0][0] <= _clock:
		var c: Array = _checks.pop_front()
		_start_check(c[1], c[2], c[3] if c.size() > 3 else 0)
	for uid in _door_shut_at.keys():  # F869: host shuts doors left open; _ev_door tells every screen
		if _door_shut_at[uid] <= _clock:
			_door_shut_at.erase(uid)
			if structure.pieces.has(uid) and int(structure.pieces[uid].get("open", 0)) != 0:
				_ev_door.rpc(uid, 0)
	while not _falls.is_empty() and _falls[0][0] <= _clock:
		_ev_cave_in.rpc(_falls.pop_front()[1])
	while not _breaks.is_empty() and _breaks[0][0] <= _clock:
		var uid: int = _breaks.pop_front()[1]
		if not structure.pieces.has(uid):
			continue
		if not structure.recompute().has(uid):
			_ev_shake.rpc(uid, false)  # someone propped it up in time: saved!
			continue
		# It falls and lands as rubble; its materials come back when you clear the rubble (F90).
		var rid := _next_rubble
		_next_rubble += 1
		_ev_collapse.rpc(uid, rid, _landing_for(uid))


## F337 (Nov 28): the search through the copied rock took 5-8 ms after every dig, right in the frame: now a helper
## thread does it (it only reads its own copy) and the warning comes a frame or two later.
var _check_task := -1
var _check_out := []  ## the helper's answer: groups of rock that will fall


func _exit_tree() -> void:
	if _check_task >= 0:  # (never leave the helper running when the game closes)
		WorkerThreadPool.wait_for_task_completion(_check_task)
		_check_task = -1


func _start_check(center: Vector3, radius: float, tries: int) -> void:
	var job := _check_job(center, radius, tries)
	if job.is_empty():
		return
	_check_out = []
	var out := _check_out
	_check_task = WorkerThreadPool.add_task(func(): out.append_array(CaveIns.find_falls(job[0], job[1], center, radius, job[2])),
		false, "cave-in check")


## Copy the rock around `center` (on the main thread): [buffer, origin, support points], or [] (not loaded: tried later).
func _check_job(center: Vector3, radius: float, tries: int) -> Array:
	var box := CaveIns.box_for(center)
	# Keep the box inside the world's limits (outside them nothing ever loads).
	var lim := auth.world.terrain.bounds
	var lo := Vector3i(Vector3(box[0]).max(lim.position))
	var hi := Vector3i((Vector3(box[0]) + Vector3(box[1])).min(lim.end))
	var buf := auth.world.copy_area(lo, hi - lo)
	if buf == null:
		if tries < 20:  # not loaded yet: try again soon
			_checks.append([_clock + 0.5, center, radius, tries + 1])
		return []
	return [buf, lo, support_points()]


## The same check all at once (tests use it): the groups of rock that will fall.
func _run_check(center: Vector3, radius: float, tries: int = 0) -> Array:
	var job := _check_job(center, radius, tries)
	if job.is_empty():
		return []
	var falls := CaveIns.find_falls(job[0], job[1], center, radius, job[2])
	_warn_falls(falls)
	return falls


func _warn_falls(falls: Array) -> void:
	for pts in falls:
		_ev_warn.rpc(_bounds(pts).get_center())
		_falls.append([_clock + WARN_TIME, pts])


## Tops of mine props and ceiling panels: rock touching these is held up.
func support_points() -> Array:
	var out := []
	for uid in structure.pieces:
		var p: Dictionary = structure.pieces[uid]
		if Pieces.LIST[p.piece].get("supports_rock", false):
			var b := Pieces.box(p.piece, p.pos, p.rot)
			var top := Vector3(b.get_center().x, b.end.y + 0.5, b.get_center().z)
			out.append(top)
			out.append(top + Vector3(b.size.x * 0.4, 0, b.size.z * 0.4))
			out.append(top - Vector3(b.size.x * 0.4, 0, b.size.z * 0.4))
	return out


func _after_fall(b: AABB, counts: Dictionary) -> void:
	# Rubble turns into items: 1 per 4 rock voxels.
	for mat in counts:
		var item: String = Mat.DROP_ITEM.get(mat, "")
		if item != "" and counts[mat] >= 4:
			auth.spawn_drop(item, counts[mat] / 4, b.get_center())
	# Anyone underneath gets bonked.
	for pid in auth.players:
		var body: Vector3 = auth.players[pid].node.global_position
		var under := AABB(b.position - Vector3(1, 6, 1), b.size + Vector3(2, 6, 2))
		if under.has_point(body + Vector3.UP):
			auth.hurt(pid, RUBBLE_DAMAGE)
	reanchor_near(b.get_center(), b.size.length() * 0.5)
	queue_check(b.get_center() + Vector3.UP * b.size.y * 0.5, 1.5)  # chain: did that loosen more?


func _queue_shaky(falling = null) -> void:
	for uid in (structure.recompute() if falling == null else falling):
		var already := false
		for br in _breaks:
			if br[1] == uid:
				already = true
		if not already:
			_breaks.append([_clock + BREAK_DELAY + 0.15 * _breaks.size(), uid])
			_ev_shake.rpc(uid, true)


## Everyone: a piece starts (or stops) creaking and shaking.
@rpc("authority", "call_local", "reliable")
func _ev_shake(uid: int, on: bool) -> void:
	var n: PieceNode = nodes.get(uid)
	if n:
		n.set_shaking(on)
		if on:
			Sfx.play("dig_soft", n.global_position, -4.0, 0.55)  # a low creak


## Everyone: a piece gives way. It tumbles to where the host says it lands and stays there as
## solid rubble (F90): you bump into it, stand on it, and clear it with a pickaxe for half its materials.
@rpc("authority", "call_local", "reliable")
func _ev_collapse(uid: int, rid: int, end: Transform3D) -> void:
	var p: Dictionary = structure.pieces.get(uid, {})
	var n: PieceNode = nodes.get(uid)
	if n and not p.is_empty():
		Sfx.play("dig_break", n.global_position, -4.0, 0.8)
		_add_rubble(rid, p.piece, p.family, n.global_transform, end, true)
	_ev_remove_piece(uid)


func _add_rubble(rid: int, piece: String, family: String, start: Transform3D, end: Transform3D, animate: bool) -> void:
	var rb := Rubble.new()
	add_child(rb)
	rb.setup(rid, piece, family, start, end, animate)
	rubble[rid] = rb
	_next_rubble = maxi(_next_rubble, rid + 1)


## Host: rubble that's simply there from the start (old ruins, F254): hit it to clear it, like fallen rubble.
@rpc("authority", "call_local", "reliable")
func _ev_add_rubble(rid: int, piece: String, family: String, t: Transform3D) -> void:
	_add_rubble(rid, piece, family, t, t, false)


## Host: where a falling piece lands (the first solid thing under it, not itself).
func _landing_for(uid: int) -> Transform3D:
	var n: PieceNode = nodes[uid]
	var from := n.global_position + Vector3.UP * 0.5
	var floor_y := n.global_position.y
	if n.is_inside_tree():
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 60.0)
		q.collision_mask = World.TERRAIN_LAYER
		q.exclude = [n.get_rid()]
		var hit := n.get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			floor_y = hit.position.y
	return Rubble.landing(structure.pieces[uid].piece, n.global_transform, floor_y, randf_range(-0.25, 0.25), randf_range(-0.4, 0.4))


func ask_hit_rubble(rid: int) -> void:
	if auth.is_host():
		request_hit_rubble(auth.local_peer_id(), rid)
	else:
		_rpc_hit_rubble.rpc_id(1, rid)


@rpc("any_peer", "reliable")
func _rpc_hit_rubble(rid: int) -> void:
	if auth.is_host():
		request_hit_rubble(multiplayer.get_remote_sender_id(), rid)


## Host: a pickaxe hit on rubble. After Rubble.HITS hits it's cleared and gives back half its materials.
func request_hit_rubble(peer_id: int, rid: int) -> String:
	var ps := auth.get_player(peer_id)
	var rb: Rubble = rubble.get(rid)
	if ps == null or rb == null:
		return "?"
	if ps.node.global_position.distance_to(rb.global_position) > Pieces.BUILD_REACH + 2.0:
		return "too_far"
	rb.hits += 1
	if rb.hits < Rubble.HITS:
		_ev_rubble_hit.rpc(rid)
		return "hit"
	var cost := Pieces.cost(rb.piece, rb.family)
	for item in cost:
		var half: int = cost[item] / 2
		if half > 0:
			auth.spawn_drop(item, half, rb.global_position + Vector3.UP * 0.6)
	_ev_remove_rubble.rpc(rid)
	return "cleared"


@rpc("authority", "call_local", "reliable")
func _ev_rubble_hit(rid: int) -> void:
	var rb: Rubble = rubble.get(rid)
	if rb:
		Sfx.play("dig_soft", rb.global_position, -4.0)


@rpc("authority", "call_local", "reliable")
func _ev_remove_rubble(rid: int) -> void:
	var rb: Rubble = rubble.get(rid)
	rubble.erase(rid)
	if rb:
		Sfx.play("dig_break", rb.global_position, -3.0)
		rb.queue_free()


# ================================================================== looks

func _rubble(b: AABB, counts: Dictionary) -> void:
	var total := 0
	for m in counts:
		total += counts[m]
	var n := clampi(ceili(total / 8.0), 1, 12)
	for i in n:
		var rb := RigidBody3D.new()
		rb.collision_layer = 0
		rb.collision_mask = World.TERRAIN_LAYER
		# A jagged lump of rock, every one a different shape and size (F113: they were perfect cubes).
		var sz := clampf(pow(total / float(n), 1.0 / 3.0), 0.4, 1.6) * randf_range(0.7, 1.2)
		var rock := rock_mesh(randi() % ROCK_SHAPES)
		var squash := Vector3(randf_range(0.75, 1.3), randf_range(0.6, 1.0), randf_range(0.75, 1.3)) * sz
		var cs := CollisionShape3D.new()
		var hull := ConvexPolygonShape3D.new()  # squashed points, not a squashed shape (physics dislikes that)
		var pts := PackedVector3Array()
		for v in rock.get_faces():
			pts.append(v * squash)
		hull.points = pts
		cs.shape = hull
		rb.add_child(cs)
		var mi := MeshInstance3D.new()
		mi.mesh = rock
		mi.scale = squash
		var shade := randf_range(-0.05, 0.05)
		mi.material_override = Look.mat(Color(0.42 + shade, 0.39 + shade, 0.36 + shade * 0.5), "stone")
		rb.add_child(mi)
		add_child(rb)
		rb.global_position = b.position + Vector3(randf() * b.size.x, randf() * b.size.y, randf() * b.size.z)
		rb.rotation = Vector3(randf(), randf(), randf()) * TAU
		get_tree().create_timer(4.0).timeout.connect(rb.queue_free)


const ROCK_SHAPES := 8
static var _rock_meshes := {}


## A rough rock about 1 m across: a ball with each corner pushed in or out at random, flat-shaded
## so it shows sharp facets. Variant `k` always gives the same shape (cached).
static func rock_mesh(k: int) -> ArrayMesh:
	if _rock_meshes.has(k):
		return _rock_meshes[k]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7000 + k
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 7 + k % 3
	sphere.rings = 4 + k % 2
	var arr := sphere.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var push := {}  # same corner, same push (no cracks)
	for i in verts.size():
		var key := Vector3i((verts[i] * 1000.0).round())
		if not push.has(key):
			push[key] = rng.randf_range(0.7, 1.25)
		verts[i] *= push[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in idx:
		st.add_vertex(verts[t])
	st.generate_normals()  # every triangle its own normal: sharp facets
	var mesh := st.commit()
	_rock_meshes[k] = mesh
	return mesh


static func _bounds(pts: PackedVector3Array) -> AABB:
	var b := AABB(pts[0], Vector3.ZERO)
	for p in pts:
		b = b.expand(p)
	return b.grow(0.5)


## Text for a Builder's Chest ("Building 3 of 12", "Paused: needs 6 Rootwood Plank"…).
func site_status(box_id: int) -> String:
	return sites.get(box_id, {}).get("status", "")


# ================================================================== blueprints & build sites

## Dev menu (P, dev builds only): fill a Builder's Chest with everything its building still needs.
func ask_dev_fill(box_id: int) -> void:
	if auth.is_host():
		auth.hud_message.emit(request_dev_fill(auth.local_peer_id(), box_id))
	else:
		_rpc_dev_fill.rpc_id(1, box_id)


@rpc("any_peer", "reliable")
func _rpc_dev_fill(box_id: int) -> void:
	if auth.is_host():
		request_dev_fill(multiplayer.get_remote_sender_id(), box_id)


## Host: puts what the site still needs (every piece not built yet, minus what's in the chest) into its chest.
## Anything that doesn't fit drops beside it. Returns what happened, for the message line.
func request_dev_fill(peer_id: int, box_id: int) -> String:
	var ps := auth.get_player(peer_id)
	if ps == null or not DevMenu.enabled():
		return ""
	var site: Dictionary = sites.get(box_id, {})
	var chest: Dictionary = auth.storage.get_box(box_id)
	if site.is_empty() or chest.is_empty():
		return "Dev: that's not a Builder's Chest of a blueprint being built."
	var todo := []
	for i in site.plan.size():
		if not site.plan[i].built:
			todo.append(i)
	var need := missing_for(site.plan, todo, chest.inv)
	if need.is_empty():
		return "Dev: the chest already has everything it needs."
	for item in need:
		var left: int = auth.storage.put(box_id, item, need[item])
		if left > 0:
			auth.spawn_drop(item, left, chest.node.global_position + Vector3.UP)
	return "Dev: filled the Builder's Chest with %s." % _list_text(need)


func ask_place_blueprint(json: String, origin: Vector3, rot: int, chest_pos: Vector3) -> void:
	if auth.is_host():
		request_place_blueprint(auth.local_peer_id(), json, origin, rot, chest_pos)
	else:
		_rpc_place_blueprint.rpc_id(1, json, origin, rot, chest_pos)


@rpc("any_peer", "reliable")
func _rpc_place_blueprint(json: String, origin: Vector3, rot: int, chest_pos: Vector3) -> void:
	if auth.is_host() and origin.is_finite() and chest_pos.is_finite():
		request_place_blueprint(multiplayer.get_remote_sender_id(), json, origin, rot, chest_pos)


## Host: checks the blueprint (it may come from anyone, so every rule is re-checked here)
## and starts a build site. Returns "" or why not.
func request_place_blueprint(peer_id: int, json: String, origin: Vector3, rot: int, chest_pos: Vector3) -> String:
	var ps := auth.get_player(peer_id)
	if ps == null or not origin.is_finite() or not chest_pos.is_finite():
		return "?"
	rot = posmod(rot, 4)
	var r := Blueprint.from_json(json)
	if not r.ok:
		return r.error
	if sites.size() >= MAX_SITES:
		return "Too many build sites (max %d)" % MAX_SITES
	if ps.node.global_position.distance_to(origin) > 24.0:
		return "Too far away"
	if chest_pos.distance_to(origin) > CHEST_RANGE:
		return "The chest must be within 16 m"
	if auth.world.sdf_at(chest_pos + Vector3.UP * 0.5) < 0.0:
		return "The chest can't go inside rock"
	var bp: Blueprint = r.blueprint
	for c in bp.carve_cells(origin, rot):
		if auth.world.sdf_at(c) < 0.0 and auth.world.material_at(c) in [Mat.BORDER, Mat.EDGE, Mat.DWARF]:
			return "It would carve border rock or old dwarf stone"
	var box_id: int = auth.storage.create_box("builder", chest_pos, rot * PI / 2.0, peer_id)
	_ev_site.rpc(box_id, json, origin, rot, [])
	return ""


## Everyone: a build site appeared. Shows its ghost (blue see-through pieces).
@rpc("authority", "call_local", "reliable")
func _ev_site(box_id: int, json: String, origin: Vector3, rot: int, built: Array) -> void:
	var r := Blueprint.from_json(json)
	if not r.ok:
		return
	var bp: Blueprint = r.blueprint
	var chest: Dictionary = auth.storage.get_box(box_id)
	var chest_pos: Vector3 = chest.node.global_position if not chest.is_empty() else origin
	var plan := bp.world_pieces(origin, rot)
	var is_ruin := String(chest.get("kind", "")) == "rebuild"
	if is_ruin:
		ruin_share_costs(plan)  # (before sorting: the same sums as the chest's menu, ruin_needs)
	plan.sort_custom(func(a, b):
		if absf(a.pos.y - b.pos.y) > 0.01:
			return a.pos.y < b.pos.y
		return a.pos.distance_to(chest_pos) < b.pos.distance_to(chest_pos))
	for p in plan:
		PieceNode.start_loading(p.piece, p.family)
	var ghost_root := Node3D.new()
	add_child(ghost_root)
	ghost_root.visible = false  # F567 (said 3×): no build site ever shows its blue plan, ruin or your own blueprint
	for i in plan.size():
		plan[i].built = built.has(i)
		var g: PieceNode = PIECE_SCRIPT.new()
		g.ghost = true
		g.plan = true
		g.piece = plan[i].piece
		g.family = plan[i].family
		ghost_root.add_child(g)
		g.global_position = plan[i].pos
		g.rotation.y = Pieces.yaw_of(plan[i].rot)
		g.set_ghost_plan.call_deferred()
		g.visible = false  # (the whole plan stays hidden anyway, F567)
		plan[i].ghost = g
	var carve := bp.carve_cells(origin, rot)
	var ground := bp.ground_cells(origin, rot, 1)  # F159: its footprint and a 1 m walkway round it
	for c in ground.ring:  # the walkway: cleared 2 m high (border rock stays)
		for h in [0.5, 1.5]:
			var w: Vector3 = c + Vector3.UP * h
			if not auth.world.material_at(w) in [Mat.BORDER, Mat.EDGE, Mat.DWARF]:
				carve.append(w)
	carve.sort_custom(func(a, b): return a.distance_to(chest_pos) < b.distance_to(chest_pos))
	var fill: Array = ground.foot + ground.ring
	fill.sort_custom(func(a, b): return a.distance_to(chest_pos) < b.distance_to(chest_pos))
	sites[box_id] = {json = json, origin = origin, rot = rot, plan = plan, carve = carve, fill = fill, ghosts = ghost_root,
		status = "Starting…", leftovers = {}, name = bp.name}
	_plan_step(sites[box_id])


@rpc("authority", "call_local", "reliable")
func _ev_site_piece(box_id: int, index: int) -> void:
	var site: Dictionary = sites.get(box_id, {})
	if site.is_empty():
		return
	site.plan[index].built = true
	site.plan[index].ghost.visible = false
	_plan_step(site)


## F567 (owner, Nov 21: "every piece turned blue; blue only while I hold the hammer") and F565 (10 FPS at the tower:
## hundreds of see-through pieces on top of each other cost the graphics card ~60 ms a frame): a build site's blue
## plan shows only while you hold the Build Hammer, and only the floor being built now.
func _plan_step(site: Dictionary) -> void:
	var steps := site_steps(site.plan)
	for i in site.plan.size():
		var p: Dictionary = site.plan[i]
		p.ghost.visible = not p.built and steps.band_of[i] == steps.current


@rpc("authority", "call_local", "reliable")
func _ev_site_status(box_id: int, text: String) -> void:
	if sites.has(box_id):
		sites[box_id].status = text


@rpc("authority", "call_local", "reliable")
func _ev_site_done(box_id: int) -> void:
	var site: Dictionary = sites.get(box_id, {})
	sites.erase(box_id)
	if not site.is_empty():
		site.ghosts.queue_free()


## Everyone: the build site whose Builder's Chest is within reach of `pos` (where you'd work on it), or -1.
func work_site_for(pos: Vector3) -> int:
	var best := -1
	var best_d := WORK_RANGE
	for box_id in sites:
		var chest: Dictionary = auth.storage.get_box(box_id)
		if chest.is_empty() or chest.node == null:
			continue
		var d: float = chest.node.global_position.distance_to(pos)
		if d <= best_d:
			best_d = d
			best = box_id
	return best


## Everyone: how much of a build site is built (0..1).
func site_progress(box_id: int) -> float:
	var site: Dictionary = sites.get(box_id, {})
	if site.is_empty() or site.plan.is_empty():
		return 0.0
	var built := 0
	for p in site.plan:
		if p.built:
			built += 1
	return float(built) / site.plan.size()


## Host: is anyone working on this site? (Standing by its chest with the Build Hammer in hand, owner Nov 16.)
func _someone_building(chest: Dictionary) -> bool:
	for pid in auth.players:
		var ps: GameAuthority.PlayerState = auth.players[pid]
		if ps.node and ps.selected_item() == "build_hammer" and ps.node.global_position.distance_to(chest.node.global_position) <= WORK_RANGE:
			return true
	return false


## Host: one step of every build site. Carving first (rock goes into the chest), then pieces.
func _tick_sites() -> void:
	for box_id in sites.keys():
		var site: Dictionary = sites[box_id]
		var chest: Dictionary = auth.storage.get_box(box_id)
		if chest.is_empty():
			_set_status(box_id, "Paused: the Builder's Chest is gone")
			continue
		if instant_ruins and site.has("ruin"):
			continue  # (rushed every frame instead: _process)
		if not site.has("ruin") and not _someone_building(chest):
			_set_status(box_id, "Paused: stand by the Builder's Chest with your Build Hammer to build")
			continue
		var t0 := Time.get_ticks_usec()
		if _carve_step(box_id, site, chest):
			_prof("carve", t0)
			continue
		if _fill_step(box_id, site, chest):
			_prof("fill", t0)
			continue
		if _site_ticks % 2 == 0:
			_build_step(box_id, site, chest)
			_prof("whole build step", t0)


## Ruin test worlds (instant_ruins): step the ruin's site again and again until it's done, the frame's time is up, or
## nothing moves (someone stands in the way: it goes on next frame).
## F565 🔁 (owner, Nov 22: the wooden Twin Gate stuck at 99% ran at 7 FPS): a site where a whole step changed nothing
## is stuck (something in the way); it tries again once a second, like a normal site, not every frame.
func _rush(box_id: int, site: Dictionary, chest: Dictionary) -> void:
	if _clock < float(site.get("rush_wait", 0.0)):
		return
	var t0 := Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < RUSH_USEC:
		if not sites.has(box_id):
			return  # done (the chest went away)
		var mark := _site_mark(site)
		if not _carve_step(box_id, site, chest) and not _fill_step(box_id, site, chest):
			_build_step(box_id, site, chest)
		if sites.has(box_id) and _site_mark(site) == mark:
			site.rush_wait = _clock + 1.0
			return


## How far a site has got, to see whether a step changed anything.
func _site_mark(site: Dictionary) -> Array:
	var built := 0
	for p in site.plan:
		if p.built:
			built += 1
	return [site.carve.size(), site.get("fill", []).size(), structure.pieces.size(), rubble.size(), built]


## Carves one cell of rock. Returns true if it did (or is waiting to).
func _carve_step(box_id: int, site: Dictionary, chest: Dictionary) -> bool:
	while not site.carve.is_empty():
		var c: Vector3 = site.carve[0]
		if auth.world.sdf_at(c) > 0.0:
			site.carve.pop_front()  # already open
			continue
		for pid in auth.players:
			if auth.players[pid].node.global_position.distance_to(c) < 1.6:
				_set_status(box_id, "Waiting: someone is in the way")
				return true
		var counts: Dictionary = auth._host_dig(c, 0, CARVE_RADIUS)
		site.carve.pop_front()
		for mat in counts:
			var item: String = Mat.DROP_ITEM.get(mat, "")
			if item == "":
				continue
			var v: int = counts[mat] + site.leftovers.get(mat, 0)
			var per: int = Mat.VOXELS_PER_ITEM.get(mat, 3)
			site.leftovers[mat] = v % per
			if v / per > 0:
				var left: int = auth.storage.put(box_id, item, v / per)
				if left > 0:
					auth.spawn_drop(item, left, chest.node.global_position + Vector3.UP)
		_set_status(box_id, "Clearing the way…" if site.has("ruin") else "Carving rock… %d cells left" % site.carve.size())  # (F559)
		site.carved_this_tick = site.get("carved_this_tick", 0) + 1
		if site.carved_this_tick < CARVES_PER_TICK:
			continue  # a few scoops per tick
		site.carved_this_tick = 0
		return true
	site.carved_this_tick = 0
	return false


## F159: after carving, the site fills the dips under its footprint and walkway with packed dirt or stone from its
## chest (carving puts the rock it cut in there), a few patches per tick. Small dips (under SITE_DIP) and drops deeper
## than LEVEL_FILL_MAX are left. With no dirt or stone in the chest it never holds the building up: it fills as soon as
## some is put in. Returns true while it filled something this tick.
func _fill_step(box_id: int, site: Dictionary, chest: Dictionary) -> bool:
	var inv: Inventory = chest.inv
	var done := 0
	while not site.get("fill", []).is_empty():
		var c: Vector3 = site.fill[0]
		var g := Pieces.ground_height(auth.world.sdf_smooth, c.x, c.z, c.y)
		if g >= c.y - SITE_DIP or g == -INF:
			site.fill.pop_front()  # already level (or a deep drop: left alone)
			continue
		var item := "dirt" if inv.count_of("dirt") > 0 else ("stone" if inv.count_of("stone") > 0 else "")
		if item == "":
			return done > 0  # (the building goes on; put dirt or stone in to level the rest)
		inv.remove(item, 1)
		auth.storage._changed(box_id)
		auth.host_fill(c - Vector3.UP * (Pieces.LEVEL_FILL_R + 0.02), Pieces.LEVEL_FILL_R, Mat.DIRT if item == "dirt" else Mat.STONE)
		site.fill.pop_front()
		_set_status(box_id, "Levelling the ground… %d patches left" % site.fill.size())
		done += 1
		if done >= CARVES_PER_TICK:
			return true
	return done > 0


## A blueprint is built in steps, one floor (2 m band) at a time, bottom first (F112).
const STEP_HEIGHT := 2.0


static func site_steps(plan: Array, blocked: Dictionary = {}) -> Dictionary:
	var base := INF
	for p in plan:
		base = minf(base, p.pos.y)
	var bands := {}
	var current := 1 << 30
	for i in plan.size():
		var band := floori((plan[i].pos.y - base + 0.25) / STEP_HEIGHT)
		bands[i] = band
		if not plan[i].built and not blocked.has(i):  # something in the way doesn't hold up the next step
			current = mini(current, band)
	var all_bands := {}
	for i in bands:
		all_bands[bands[i]] = true
	var order := all_bands.keys()
	order.sort()
	return {band_of = bands, current = current, count = order.size(), number = order.find(current) + 1}


## What a plan piece costs: its own price (a ruin's, see ruin_share_costs) or the normal one.
static func plan_cost(p: Dictionary) -> Dictionary:
	return p.get("cost", Pieces.cost(p.piece, p.family))


## F557 (owner, Nov 21, said 3×: "all the first cave's wood is about 100-120 planks, not enough"): rebuilding a ruin
## reuses most of its old stone and timber, so each piece costs only RUIN_SHARE of a new one. Shared out over the plan
## in order (so 0.3 of a 2-plank wall isn't rounded up to a whole plank on every piece): sets `cost` on every piece.
const RUIN_SHARE := 0.3
static func ruin_share_costs(plan: Array) -> void:
	var sum := {}
	for p in plan:
		var cost := Pieces.cost(p.piece, p.family)
		var mine := {}
		for item in cost:
			var before: float = sum.get(item, 0.0)
			sum[item] = before + cost[item] * RUIN_SHARE
			var n := floori(sum[item] + 0.0001) - floori(before + 0.0001)
			if n > 0:
				mine[item] = n
		p.cost = mine


## F578 (owner, Nov 21: "the chest doesn't show what still has to go in"): everything this build site still needs
## beyond what's in its chest (item -> count). {} if it isn't a build site.
func still_needed(box_id: int) -> Dictionary:
	var site: Dictionary = sites.get(box_id, {})
	var chest: Dictionary = auth.storage.get_box(box_id)
	if site.is_empty() or chest.is_empty():
		return {}
	var todo := []
	for i in site.plan.size():
		if not site.plan[i].built:
			todo.append(i)
	return missing_for(site.plan, todo, chest.inv)


## What's still missing (beyond what's in the chest) for these plan pieces: item -> count.
static func missing_for(plan: Array, which: Array, inv: Inventory) -> Dictionary:
	var need := {}
	for i in which:
		var p: Dictionary = plan[i]
		var cost := plan_cost(p)
		for item in cost:
			need[item] = need.get(item, 0) + cost[item]
	var out := {}
	for item in need:
		var short: int = need[item] - inv.count_of(item)
		if short > 0:
			out[item] = short
	return out


static func _list_text(items: Dictionary) -> String:
	var parts := []
	for item in items:
		parts.append("%d %s" % [items[item], Items.display_name(item)])
	return ", ".join(parts)


func _build_step(box_id: int, site: Dictionary, chest: Dictionary) -> void:
	if site.has("ruin"):
		batch = instant_ruins  # (rushing: one strength check for everything taken down, not one each)
		var tr := Time.get_ticks_usec()
		var cleared := _ruin_step(box_id, site)
		_prof("  ruin clearing", tr)
		if instant_ruins:
			end_batch()
		if cleared:
			return
	var inv: Inventory = chest.inv
	var first_missing := {}
	var done := 0
	var rush := instant_ruins and site.has("ruin")  # (a ruin test world: every piece that's ready in one go)
	var placed := 0
	var ts := Time.get_ticks_usec()
	var in_the_way := _in_the_way(site)
	var steps := site_steps(site.plan, in_the_way)
	_prof("  what's in the way (floor being built)", ts)
	ts = Time.get_ticks_usec()
	for i in site.plan.size():
		var p: Dictionary = site.plan[i]
		if p.built:
			done += 1
			continue
		if steps.band_of[i] != steps.current:
			continue  # finish this step (floor) before starting the next
		if in_the_way.has(i) and _identical_exists(p):  # (F1176: only where something stands)
			_ev_site_piece.rpc(box_id, i)
			return
		if in_the_way.has(i) or (placed > 0 and structure.overlaps(p.piece, p.pos, p.rot)):
			continue  # blocked: something else is there (rushing: maybe what went up just now)
		var cost := {} if rush else plan_cost(p)  # (a ruin test world: free)
		var missing := {}
		for item in cost:
			if inv.count_of(item) < cost[item]:
				missing[item] = cost[item] - inv.count_of(item)
		if not missing.is_empty():
			if first_missing.is_empty():
				first_missing = missing
			continue  # skip ahead to something we can afford
		var anchored := Pieces.touches_rock(p.piece, p.pos, p.rot, auth.world.sdf_at, p.family)
		if structure.preview_stability(p.piece, p.family, p.pos, p.rot, anchored) < Pieces.MIN_STABILITY:
			continue  # wait until what holds it up is built
		var blocked := false
		for pid in auth.players:
			if Pieces.box(p.piece, p.pos, p.rot).grow(0.1).has_point(auth.players[pid].node.global_position + Vector3.UP):
				blocked = true
		if blocked:
			_set_status(box_id, "Waiting: someone is in the way")
			return
		for item in cost:
			inv.remove(item, cost[item])
		auth.storage._changed(box_id)
		_prof("  picking the next piece", ts)
		var uid := _next_uid
		_next_uid += 1
		ts = Time.get_ticks_usec()
		_ev_add_piece.rpc(uid, p.piece, p.family, p.pos, p.rot, anchored)
		_prof("  adding the piece", ts)
		ts = Time.get_ticks_usec()
		_ev_site_piece.rpc(box_id, i)
		_set_status(box_id, "Building… %d of %d" % [done + 1, site.plan.size()])
		if not rush:
			return
		placed += 1
	if placed > 0:
		return  # (rushing: the next step finishes it, or builds the next floor)
	if done == site.plan.size():
		_set_status(box_id, "Done!")
		if site.has("ruin"):
			_finish_ruin(box_id, site, chest)
		_ev_site_done.rpc(box_id)
		# The Builder's Chest goes away once the building stands (owner, Nov 16); what's left in it drops beside it.
		for slot in inv.slots:
			if not slot.is_empty():
				auth.spawn_drop(slot.id, slot.count, chest.node.global_position + Vector3.UP * 0.6, slot)
		auth.storage._ev_remove_box.rpc(box_id)
	elif not first_missing.is_empty():
		# Everything this step still needs at once, and what the whole building needs (F112).
		var this_step := []
		var rest := []
		for i in site.plan.size():
			if not site.plan[i].built:
				rest.append(i)
				if steps.band_of[i] == steps.current:
					this_step.append(i)
		var step_text := _list_text(missing_for(site.plan, this_step, inv))
		var all_text := _list_text(missing_for(site.plan, rest, inv))
		_set_status(box_id, "Step %d of %d needs: %s" % [steps.number, steps.count, step_text if step_text != "" else "nothing more"] +
			("" if steps.count <= 1 else "
Whole building still needs: %s" % all_text))
	else:
		_set_status(box_id, "Waiting: something is in the way")


## The unbuilt plan pieces something else stands in (index -> true). A step that is all in the way doesn't hold up the
## next (site_steps), so the steps are looked at bottom first, and only until one has a piece that can go up: F1176,
## looking at the whole plan every step took 8 ms at the tower (and grows with the building).
func _in_the_way(site: Dictionary) -> Dictionary:
	var by_band := {}
	var steps := site_steps(site.plan)
	for i in site.plan.size():
		if not site.plan[i].built:
			var band: int = steps.band_of[i]
			if not by_band.has(band):
				by_band[band] = []
			by_band[band].append(i)
	var bands := by_band.keys()
	bands.sort()
	_refresh_site_cache(site)
	var out := {}
	for band in bands:
		var free := false
		for i in by_band[band]:
			if not site.over.has(i):
				var q: Dictionary = site.plan[i]
				site.over[i] = structure.overlaps(q.piece, q.pos, q.rot)
			if site.over[i] or _rock_in_the_way(site, i) != "":
				out[i] = true
			else:
				free = true
		if free:
			break
	return out


## F1176: what a build site found out about its plan pieces, kept from step to step (each step used to look at every
## piece of the floor being built again: 8 + 6 ms every second at the Twin Gate, even with nothing to do). Forgotten
## for the plan pieces near a piece added or taken away (calm, over) or near rock dug or filled (rock).
##  calm: nothing of the ruin to take down around it · over: something built stands in it · rock: Pieces.rock_problem.
func _refresh_site_cache(site: Dictionary) -> void:
	if not site.has("calm"):
		site.calm = {}
		site.over = {}
		site.rock = {}
		site.boxes = []
		for p in site.plan:
			site.boxes.append(Pieces.box(p.piece, p.pos, p.rot).grow(0.7))
	if auth.world and not auth.world.changed.is_connected(_rock_changed):
		auth.world.changed.connect(_rock_changed)
	if _clock > float(site.get("rock_until", 0.0)):  # (and every 10 s anyway: rock still loading in, say)
		site.rock = {}
		site.rock_until = _clock + 10.0
	var since: Variant = structure.changed_since(int(site.get("cache_v", -1)))
	if since == null:
		site.calm = {}
		site.over = {}
	else:
		for b: AABB in since:
			for d: Dictionary in [site.calm, site.over]:
				for i in d.keys():
					if site.boxes[i].intersects(b):
						d.erase(i)
	site.cache_v = structure.version


func _rock_in_the_way(site: Dictionary, i: int) -> String:
	if not site.has("rock"):
		_refresh_site_cache(site)
	if not site.rock.has(i):
		var p: Dictionary = site.plan[i]
		site.rock[i] = Pieces.rock_problem(p.piece, p.pos, p.rot, auth.world.sdf_at)
	return site.rock[i]


## Rock dug or filled (World.changed): build sites look at their pieces there again.
func _rock_changed(center: Vector3, radius: float) -> void:
	var b := AABB(center - Vector3.ONE * (radius + 1.0), Vector3.ONE * (radius + 1.0) * 2.0)
	for box_id in sites:
		var site: Dictionary = sites[box_id]
		if not site.has("rock"):
			continue
		for i in site.rock.keys():
			if site.boxes[i].intersects(b):
				site.rock.erase(i)


func _identical_exists(p: Dictionary) -> bool:
	for uid in structure.near(Pieces.box(p.piece, p.pos, p.rot)):
		var q: Dictionary = structure.pieces[uid]
		if q.piece == p.piece and q.family == p.family and q.rot == p.rot and q.pos.distance_to(p.pos) < 0.05:
			return true
	return false


# ================================================================== rebuilding ruins (owner, Nov 19)
## docs/design/ruin-rebuild-plan.md: the ruin's Rebuilding Chest; the first root planks or cut stone put in start a build
## site of the whole building in that material, right over the ruin. Pieces still standing whole count as built;
## worn and collapsed walls are taken away when their replacement's turn comes; rubble goes floor by floor.
## (Restored Nov 19: a big merge had put back an older builder.gd and the chest was gone, F350 🔁.)

const RUIN_EQUIVALENT := {"railing": ["battlement", "battlement_corner"]}  ## a wooden railing stands where a battlement did
const RUIN_XP := 300  ## experience for each dwarf near a rebuilt ruin (owner, Nov 19)
## Fixing in wood: worn walls (only a stone or two missing) stay as they are, not rebuilt, not paid for (owner, Nov 20).
## Fixing in stone: they get rebuilt too, so the gaps close (owner, Nov 20). Collapsed walls and missing pieces: always.
const RUIN_KEEP := ["ruin_wall_worn"]
const RUIN_KEEP_SLOTS := ["wall", "window_wall"]
const RUIN_KEEP_FAMILIES := ["plank_root"]
## F733 (owner, Nov 22: "those angular half walls should be rebuilt as well"): ruins whose worn walls are all rebuilt
## even in wood (the Twin Gate: its broken tops left triangle holes under every new wall and balcony; by ruin name).
const RUIN_REBUILD_WORN := ["twin_gate"]
const RUIN_DEBRIS := ["gate_broken", "chimney_fallen", "spire_top_fallen", "spire_wall_chunk", "beacon_bowl_fallen"]  ## broken
## pieces lying about (the outpost's torn-off gate, the Brewhall's fallen chimney, the Lantern Spire's fallen top, wall
## piece and fire bowl): cleared when it's rebuilt
## Whole pieces that make way when a new piece needs their spot (the outpost's battlements where its walkway now runs
## on over the forge, owner Nov 20: they stood a walkway's height lower), and the old spiral stairs in a Twin Gate
## built before Nov 22 (F713: they blocked its new straight stairs, so the rebuild stopped and left gaps). And the ruins'
## stairs still raised 25 cm on a slab (F565 🔁, Nov 22: blueprints put their stairs straight on the floor since F169;
## the old raised stone stairs blocked the new ones, so the Twin Gate's first floor never finished and stopped at 99%).
const RUIN_MAKE_WAY := ["battlement", "battlement_corner", "stairs_spiral", "stairs", "stairs_corner"]
const RUIN_STAIRS := ["stairs", "stairs_corner"]


## F838: `q` stands in the open space under the straight flight `p` (its cell, corners included, from 2.3 m below its
## foot up to its slope), where the blueprints used to put a landing and its pillars.
static func _under_flight(p: Dictionary, q: Dictionary) -> bool:
	var l := Basis(Vector3.UP, Pieces.yaw_of(p.rot)).inverse() * ((q.pos as Vector3) - (p.pos as Vector3))
	return absf(l.x) < 1.1 and absf(l.z) < 1.1 and l.y > -2.3 and l.y < 1.9


## A piece at exactly this spot is in the rebuild's plan (so it stays).
static func _in_plan(plan: Array, q: Dictionary) -> bool:
	for p: Dictionary in plan:
		if p.piece == q.piece and (p.pos as Vector3).distance_to(q.pos) < 0.05:
			return true
	return false


## How far from the ruin's middle its pieces and rubble reach (the tower 9 m, the outpost 26 m).
func _ruin_reach(box_id: int) -> float:
	return float(auth.world_state.get("ruins", {}).get(str(box_id), {}).get("reach", 9.0))


## Does fixing in this material leave the worn walls standing?
static func ruin_keeps_worn(family: String) -> bool:
	return family in RUIN_KEEP_FAMILIES


## Does this plan leave worn walls standing? By its walls' material, never by whichever piece sorts first (F733: that
## was a stone trim or a wooden floor depending on where the chest stood, so the worn walls stayed or went by luck).
static func _plan_keeps_worn(plan: Array) -> bool:
	for p in plan:
		if p.piece in RUIN_KEEP_SLOTS:
			return ruin_keeps_worn(String(p.family))
	return false


## What an untouched Rebuilding Chest says when you open it (owner, F350). Short (owner F411, Nov 19: "far too long"):
## the two pictures under it (BoxPanel, from ruin_choices) show what gets rebuilt.
func ruin_intro(box_id: int) -> String:
	var r: Dictionary = auth.world_state.get("ruins", {}).get(str(box_id), {})
	if r.is_empty():
		return ""
	return "Fix the old %s! Put in planks or %s:" % [String(r.get("name", "tower")),
		Items.display_name(ruin_hard(r)).to_lower()]  # (F560, said 3×: the pictures under it say the rest)


## The ruin's own hard material (the one its "stone" blueprint is built in): cut stone, or clay brick for the Brewhall
## (F479). Older records have no "mat": they are stone.
static func ruin_hard(r: Dictionary) -> String:
	return String(r.get("mat", BlueprintLibrary.STONE))


## The two ways to rebuild this ruin, for the chest's pictures: [{key, name, put, needs}] (wood first, then stone).
func ruin_choices(box_id: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var r: Dictionary = auth.world_state.get("ruins", {}).get(str(box_id), {})
	if r.is_empty():
		return out
	for pair in [[String(r.wood), Items.display_name("plank_root")], [String(r.stone), Items.display_name(ruin_hard(r))]]:
		var need := ruin_needs(pair[0], r)
		var mixed := String(r.wood) == String(r.stone)  # (the Mine-head Works, F899: one blueprint, stone below and wood above)
		out.append({key = pair[0], name = BlueprintLibrary.NAMES.get(pair[0], pair[0]), put = pair[1],
			needs = _list_text(need), need = need, wood = pair[0] == String(r.wood) and not mixed, mixed = mixed})
		if mixed:
			break  # (one way to rebuild it: one picture)
	return out


## What rebuilding that ruin in this blueprint still costs (item -> count): every piece of the blueprint, minus the
## ones that still stand whole in the ruin (they stay as they are). `r` = the ruin ({origin, turn}).
func ruin_needs(key: String, r: Dictionary) -> Dictionary:
	var bp := BlueprintLibrary.make(key)
	var need := {}
	if bp == null:
		return need
	var plan := bp.world_pieces(r.origin, int(r.turn))
	ruin_share_costs(plan)
	var go := _worn_to_go(plan, float(r.get("over", 2.1)), String(r.get("name", "")) in RUIN_REBUILD_WORN)
	for p in plan:
		if _ruin_slot_whole(p, go):
			continue
		var cost := plan_cost(p)
		for item in cost:
			need[item] = need.get(item, 0) + cost[item]
	return need


## The ruin as it stands now, for the chest's picture (owner F431, Nov 20: "it's not rebuilt from scratch: only what
## is broken"): [{piece, family, pos, rot, fix}], positions around the ruin's origin. fix = "" (a whole piece, stays),
## "broken" (a worn or collapsed piece: rebuilt) or "missing" (gone: built new). Only the stone plan's slots count.
func ruin_picture(box_id: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var r: Dictionary = auth.world_state.get("ruins", {}).get(str(box_id), {})
	var bp := BlueprintLibrary.make(String(r.get("stone", ""))) if not r.is_empty() else null
	if bp == null:
		return out
	var origin: Vector3 = r.origin
	var reach := float(r.get("reach", 9.0))
	for uid in structure.pieces:
		var q: Dictionary = structure.pieces[uid]
		if Vector2(q.pos.x - origin.x, q.pos.z - origin.z).length() < reach:
			out.append({piece = q.piece, family = q.family, pos = q.pos - origin, rot = q.rot,
				fix = "broken" if (String(q.piece).begins_with("ruin_") and not q.piece in RUIN_KEEP) or q.piece in RUIN_DEBRIS else ""})
	for p in bp.world_pieces(origin, int(r.turn)):
		if not _ruin_slot_whole(p) and not _ruin_broken_at(p):
			out.append({piece = p.piece, family = p.family, pos = p.pos - origin, rot = p.rot, fix = "missing"})
	return out


## A broken piece of the ruin lies where this plan piece goes (it gets swapped for a whole one).
func _ruin_broken_at(p: Dictionary) -> bool:
	for uid in structure.near(Pieces.box(p.piece, p.pos, p.rot).grow(0.6)):
		var q: Dictionary = structure.pieces[uid]
		if String(q.piece).begins_with("ruin_") and q.pos.distance_to(p.pos) < 0.6:
			return true
	return false


## Host: something went into a Rebuilding Chest.
func ruin_chest_changed(box_id: int) -> void:
	if not auth.is_host() or sites.has(box_id):
		return
	var ruins: Dictionary = auth.world_state.get("ruins", {})
	var r: Dictionary = ruins.get(str(box_id), {})
	if r.is_empty() or r.get("done", false):
		return
	var chest: Dictionary = auth.storage.get_box(box_id)
	if chest.is_empty():
		return
	var key := ""
	if chest.inv.count_of(BlueprintLibrary.WOOD) > 0:
		key = String(r.wood)
	elif chest.inv.count_of(ruin_hard(r)) > 0:
		key = String(r.stone)
	if key == "":
		return  # not a building material yet
	var bp := BlueprintLibrary.make(key)
	if bp == null:
		return
	_ev_site.rpc(box_id, bp.to_json(), r.origin, int(r.turn), [])
	var site: Dictionary = sites.get(box_id, {})
	if site.is_empty():
		return
	site.ruin = key
	_ruin_ground(site, bp)
	site.worn_go = _worn_to_go(site.plan, float(r.get("over", 2.1)), String(r.get("name", "")) in RUIN_REBUILD_WORN)
	for i in site.plan.size():  # what still stands whole is done already
		if _ruin_slot_whole(site.plan[i], site.worn_go):
			_ev_site_piece.rpc(box_id, i)
	_set_status(box_id, "Rebuilding" if String(r.wood) == String(r.stone) else "Rebuilding in %s" % ("wood" if key == String(r.wood) else ("brick" if ruin_hard(r) == BlueprintLibrary.BRICK else "stone")))


## F559 (owner, Nov 21: rebuilding the tower said "carving rock"): a ruin already stands on its ground. Rebuilding it
## only clears rock inside the building (rare), never a walkway into the cave round it, and levels nothing.
func _ruin_ground(site: Dictionary, bp: Blueprint) -> void:
	var inside := {}
	for c in bp.carve_cells(site.origin, site.rot):
		inside[c] = true
	site.carve = (site.carve as Array).filter(func(c): return inside.has(c))
	site.fill = []


## A whole piece of the ruin already stands where this plan piece goes (any material), or a worn wall that stays
## (not one in `go`: those carry something new and are rebuilt).
func _ruin_slot_whole(p: Dictionary, go := {}) -> bool:
	var wall_slot: bool = p.piece in RUIN_KEEP_SLOTS and ruin_keeps_worn(String(p.family))
	if _ruin_same_here(p):
		return true
	if wall_slot:
		for uid in structure.near(Pieces.box(p.piece, p.pos, p.rot).grow(0.6)):
			var q: Dictionary = structure.pieces[uid]
			if q.piece in RUIN_KEEP and not go.has(uid) and q.pos.distance_to(p.pos) < 0.6:
				return true
	return false


## The very piece (or what stands for it, a battlement for a railing) is already there.
func _ruin_same_here(p: Dictionary) -> bool:
	var same: Array = [p.piece] + RUIN_EQUIVALENT.get(p.piece, [])
	for uid in structure.near(Pieces.box(p.piece, p.pos, p.rot)):
		var q: Dictionary = structure.pieces[uid]
		if q.piece in same and q.rot == p.rot and q.pos.distance_to(p.pos) < 0.05:
			return true
	return false


## Fixing in wood leaves worn walls standing, but not one that something new will stand right on top of (owner,
## Nov 20: a new railing over a worn wall's missing top stones left a hole under it): those are rebuilt whole.
## Returns {uid: true} of those worn walls (none when fixing in stone: every worn wall is rebuilt then anyway).
## `over`: how far above a worn wall a new piece counts as standing on it (2.1 m; the Lantern Spire 2.35 m, F479: its
## Stonehold floors are 2.25 m apart. Not for every ruin: it tore down the watchtower's worn walls in a wood rebuild).
## `all`: every worn wall goes (RUIN_REBUILD_WORN).
func _worn_to_go(plan: Array, over := 2.1, all := false) -> Dictionary:
	var go := {}
	if not _plan_keeps_worn(plan):
		return go
	if all:
		for uid in structure.pieces:
			if structure.pieces[uid].piece in RUIN_KEEP:
				go[uid] = true
		return go
	var news: Array = plan.filter(func(a): return not _ruin_same_here(a))
	for uid in structure.pieces:
		var q: Dictionary = structure.pieces[uid]
		if not q.piece in RUIN_KEEP:
			continue
		for a in news:
			var dy: float = a.pos.y - q.pos.y
			if dy > 1.9 and dy < over and Vector2(a.pos.x - q.pos.x, a.pos.z - q.pos.z).length() < 0.1:
				go[uid] = true
				break
	return go


## One clearing job per step: rubble on the floor being rebuilt, or a broken wall where the next piece goes.
func _ruin_step(box_id: int, site: Dictionary) -> bool:
	_refresh_site_cache(site)
	var steps := site_steps(site.plan)
	var base := INF
	for p in site.plan:
		base = minf(base, p.pos.y)
	var origin: Vector3 = site.origin
	var reach := _ruin_reach(box_id)
	var rush := instant_ruins  # (a ruin test world: everything this floor needs cleared in one go)
	var cleared := false
	for rid in rubble.keys():
		var rb: Rubble = rubble[rid]
		var at := rb.global_position
		if Vector2(at.x - origin.x, at.z - origin.z).length() > reach:
			continue
		if floori((at.y - base + 0.25) / STEP_HEIGHT) <= steps.current:
			_ev_remove_rubble.rpc(rid)
			_set_status(box_id, "Clearing the rubble…")
			if not rush:
				return true
			cleared = true
	for i in site.plan.size():
		var p: Dictionary = site.plan[i]
		if p.built or steps.band_of[i] != steps.current:
			continue
		if not site.has("worn_go"):
			var rr: Dictionary = auth.world_state.get("ruins", {}).get(str(box_id), {})
			site.worn_go = _worn_to_go(site.plan, float(rr.get("over", 2.1)), String(rr.get("name", "")) in RUIN_REBUILD_WORN)  # (a loaded save)
		if not rush and site.calm.has(i):
			continue  # (F1176: nothing to take down here last time, and nothing near it changed since)
		# (F565: only the pieces near it, and the overlap test once, not once per piece in the world)
		var ov := structure.overlapping(p.piece, p.pos, p.rot)
		for uid in structure.near(Pieces.box(p.piece, p.pos, p.rot).grow(0.6)):  # (a worn wall is lower than a whole one: look by place, not only by overlap)
			if not structure.pieces.has(uid):
				continue  # (rushing: already taken down for another piece)
			var q: Dictionary = structure.pieces[uid]
			var keep: bool = q.piece in RUIN_KEEP and ruin_keeps_worn(String(p.family)) and not site.worn_go.has(uid)
			if String(q.piece).begins_with("ruin_") and not keep and (q.pos.distance_to(p.pos) < 0.6 or uid in ov):
				_ev_remove_piece.rpc(uid)  # the broken wall comes down; the whole one goes up next
				_set_status(box_id, "Taking down a broken wall…")
				if not rush:
					return true
				cleared = true
				continue
			if q.piece in RUIN_DEBRIS and uid in ov:
				_ev_remove_piece.rpc(uid)  # the Brewhall's fallen chimney lies where the yard railing goes back up (F479)
				_set_status(box_id, "Clearing the wreckage…")
				if not rush:
					return true
				cleared = true
				continue
			if q.piece == "floor" and p.piece in RUIN_STAIRS and q.pos.distance_to(p.pos) < 0.05:
				_ev_remove_piece.rpc(uid)  # the slab that lifted the old stairs: the new ones stand on the floor (F169)
				_set_status(box_id, "Taking down the old stairs…")
				if not rush:
					return true
				cleared = true
				continue
			if p.piece == "stairs" and q.piece in ["floor", "pillar"] and _under_flight(p, q) and not _in_plan(site.plan, q):
				_ev_remove_piece.rpc(uid)  # F838: an old landing (or its pillars) under the new flights, from before (a save)
				_set_status(box_id, "Taking down the old landing…")
				if not rush:
					return true
				cleared = true
				continue
			if q.piece in RUIN_MAKE_WAY and uid in ov:
				_ev_remove_piece.rpc(uid)  # an old battlement where the new walkway goes (it goes back up higher)
				_set_status(box_id, "Taking down an old battlement…" if String(q.piece).begins_with("battlement") else "Taking down the old stairs…")
				if not rush:
					return true
				cleared = true
				continue
		if not rush:
			site.calm[i] = true
	if not cleared:
		for i in site.plan.size():
			var p: Dictionary = site.plan[i]
			if not p.built and steps.band_of[i] <= steps.current and _ruin_dig_rock(site, i):
				_set_status(box_id, "Clearing rock where the next piece goes…")
				if not rush:
					return true
				cleared = true
	return cleared


## F713 (owner, Nov 22: rebuilding the Twin Gate "didn't finish the job": gaps everywhere): rock where a rebuilt
## piece goes (its foot in a bump of the cave floor) is dug away, the world making room, instead of waiting forever.
## True when it dug.
func _ruin_dig_rock(site: Dictionary, i: int) -> bool:
	var p: Dictionary = site.plan[i]
	if auth.world == null or _rock_in_the_way(site, i) == "":
		return false
	var dug := false
	for cp in Pieces.check_points(p.piece, p.pos, p.rot):
		if auth.world.sdf_at(cp[0]) < -0.3:
			auth._host_dig(cp[0], 9, 0.9, true)  # tier 9: any rock gives way
			dug = true
	return dug


## The last piece is in: everyone learns the blueprint, everyone near gets crafting experience.
func _finish_ruin(box_id: int, site: Dictionary, chest: Dictionary) -> void:
	var key: String = site.ruin
	var origin: Vector3 = site.origin
	var rec_name := String(auth.world_state.get("ruins", {}).get(str(box_id), {}).get("name", ""))
	var keep_worn: bool = _plan_keeps_worn(site.plan) and not rec_name in RUIN_REBUILD_WORN
	var reach := _ruin_reach(box_id)
	for uid in structure.pieces.keys():  # anything broken still standing in the rebuilt ruin goes (and its torn-off gate)
		var q: Dictionary = structure.pieces[uid]
		var broken: bool = (String(q.piece).begins_with("ruin_") and not (keep_worn and q.piece in RUIN_KEEP)) or q.piece in RUIN_DEBRIS
		if broken and Vector2(q.pos.x - origin.x, q.pos.z - origin.z).length() < reach:
			_ev_remove_piece.rpc(uid)
	var ruins: Dictionary = auth.world_state.get("ruins", {}).duplicate()
	var learn: Array = [key]
	var ruin_name := "ruin"
	if ruins.has(str(box_id)):
		var r: Dictionary = (ruins[str(box_id)] as Dictionary).duplicate()
		r.done = true
		ruins[str(box_id)] = r
		auth.world_state["ruins"] = ruins
		ruin_name = String(r.get("name", "ruin"))
		learn = [String(r.wood), String(r.stone)]  # owner, Nov 20: whichever material you rebuild it with, you learn both
		if learn[0] == learn[1]:
			learn = [learn[0]]  # (the Mine-head Works, F899: one blueprint for both, so one card)
	auth._ev_ruin_rebuilt.rpc(ruin_name)  # F636: a clear "it's done" line before the blueprint cards
	var known: Array = auth.world_state.get("blueprints", []).duplicate()
	for k in learn:
		if not known.has(k):
			known.append(k)
		# F580 (owner, Nov 21: "I learned Forge Workshop from somewhere and don't know why"): the card says why.
		auth._ev_learned_blueprint.rpc(BlueprintLibrary.NAMES.get(k, k), "blueprint_page", "For rebuilding the old %s" % ruin_name)
	auth.world_state.blueprints = known
	for pid in auth.players:
		var ps: GameAuthority.PlayerState = auth.players[pid]
		if ps.node and ps.node.global_position.distance_to(chest.node.global_position) < 40.0:
			auth.give_xp(pid, RUIN_XP, "crafting")


func _set_status(box_id: int, text: String) -> void:
	if sites.has(box_id) and sites[box_id].status != text:
		_ev_site_status.rpc(box_id, text)


# ================================================================== late joiners

func snapshot() -> Dictionary:
	var site_list := []
	for box_id in sites:
		var st: Dictionary = sites[box_id]
		var built := []
		for i in st.plan.size():
			if st.plan[i].built:
				built.append(i)
		site_list.append([box_id, st.json, st.origin, st.rot, built, st.get("ruin", "")])
	var rubble_list := []
	for rid in rubble:
		var rb: Rubble = rubble[rid]
		rubble_list.append([rid, rb.piece, rb.family, rb.global_transform, rb.hits])
	return {pieces = structure.to_data(), falls = fall_log.duplicate(), next = _next_uid, sites = site_list, rubble = rubble_list}


func load_snapshot(s: Dictionary) -> void:
	for f in s.get("falls", []):
		fall_log.append(f)
		_pending_falls.append(f)
	_loading = true  # (no dust puff for every piece of a loaded world)
	for p in s.get("pieces", []):
		_ev_add_piece(p[0], p[1], p[2], p[3], p[4], p[5])
		if p.size() > 6 and p[6]:
			_ev_door(p[0], int(p[6]))  # old saves stored true (= 1)
			_door_shut_at[p[0]] = _clock + DOOR_SHUT_TIME  # F869: left open when saved, it still shuts by itself
	_loading = false
	if not batch:
		touch_up_later()
	_next_uid = s.get("next", _next_uid)
	for st in s.get("sites", []):
		_ev_site(st[0], st[1], st[2], st[3], st[4])
		if st.size() > 5 and String(st[5]) != "" and sites.has(st[0]):
			sites[st[0]].ruin = String(st[5])  # (a ruin being rebuilt)
			var r := Blueprint.from_json(st[1])
			if r.ok:
				_ruin_ground(sites[st[0]], r.blueprint)
	for r in s.get("rubble", []):
		_add_rubble(r[0], r[1], r[2], r[3], r[3], false)
		rubble[r[0]].hits = r[4]


## Host: storage furniture was taken down or broke: what was inside drops on the floor, the inside goes with it.
func _spill_furniture(p: Dictionary) -> void:
	for id in auth.storage.boxes.keys():
		var box: Dictionary = auth.storage.boxes[id]
		if box.kind == p.piece and is_instance_valid(box.node) and box.node.global_position.distance_to(p.pos) < 0.3:
			for s in box.inv.slots:
				if not s.is_empty():
					auth.spawn_drop(s.id, s.count, p.pos + Vector3.UP * 0.6, s)  # (a gemmed sword stays gemmed)
			auth.storage._ev_remove_box.rpc(id)
			return


## F780: a spiral stair is mostly open space (it winds up around its post), so a dwarf standing on the landing
## below, under where the new flight will be, is not in the way. In the way = the steps would go through him.
static func _clear_of_spiral(body: Vector3, pos: Vector3, rot: int) -> bool:
	var s: Vector3 = Pieces.LIST["stairs_spiral"].size
	var l := Basis(Vector3.UP, Pieces.yaw_of(rot)).inverse() * (body - pos)
	var feet := l.y
	for d in [Vector2.ZERO, Vector2(0.36, 0), Vector2(-0.36, 0), Vector2(0, 0.36), Vector2(0, -0.36)]:
		var under := PieceMesh.stair_underside("stairs_spiral", s, Vector2(l.x, l.z) + d)
		if under < feet + 1.45 and feet < under + 0.5:
			return false
	return true


## The spiral stair 2 m under `pos` and the one at `pos` (F780): a flight with another one on top drops its
## landing rail and its post top, so the way on up is open and the two posts don't overlap.
func _recap_spirals(pos: Vector3) -> void:
	for y in [pos.y - 2.0, pos.y]:
		var me := _spiral_at(Vector3(pos.x, y, pos.z))
		if me >= 0 and nodes.has(me):
			var p: Dictionary = structure.pieces[me]
			var up := _spiral_at(p.pos + Vector3(0, 2, 0))
			(nodes[me] as PieceNode).set_capped(up >= 0 and structure.pieces[up].rot == p.rot)


## F803: every straight or corner stairs near `at` whose top end meets a floor or foundation 25 cm above its top step gets
## a slope that climbs those 25 cm too (PieceNode.lip), so walking down doesn't roll off that edge.
func _relip_stairs(at: Vector3) -> void:
	for uid in structure.near(AABB(at - Vector3(3.5, 3.5, 3.5), Vector3(7, 7, 7))):
		_relip_one(uid)


func _relip_one(uid: int) -> void:
	if not structure.pieces.has(uid):
		return
	var p: Dictionary = structure.pieces[uid]
	if not p.piece in ["stairs", "stairs_corner"] or not nodes.has(uid):
		return
	var s: Vector3 = Pieces.LIST[p.piece].size
	var out := Vector3(-s.x * 0.5 - 0.15, 0, 0) if p.piece == "stairs_corner" else Vector3(0, 0, -s.z * 0.5 - 0.15)
	var past: Vector3 = p.pos + Basis(Vector3.UP, Pieces.yaw_of(p.rot)) * (out + Vector3(0, s.y + PieceNode.LIP * 0.5, 0))
	var on := false
	for q in structure.near(AABB(past - Vector3(0.05, 0.05, 0.05), Vector3(0.1, 0.1, 0.1))):
		var o: Dictionary = structure.pieces[q]
		var top: float = o.pos.y + Pieces.LIST[o.piece].size.y
		if o.piece in ["floor", "foundation", "floor_half", "floor_triangle", "floor_hatch"] \
				and absf(top - (p.pos.y + s.y + PieceNode.LIP)) < 0.03 and Pieces.box(o.piece, o.pos, o.rot).has_point(past):
			on = true
	(nodes[uid] as PieceNode).set_lip(on)


## F833 🔁 (F165): walls, windows and doorways (and the floors whose rim fills the slit) change the gap beams nearby.
static func _affects_gaps(piece: String) -> bool:
	var info: Dictionary = Pieces.LIST[piece]
	return _stacks(piece) or info.get("group", "") in ["floor", "foundation"] or info.get("place", "") == "ceiling"


## A wall-like piece that stands on an edge and can have another one stacked on it.
static func _stacks(piece: String) -> bool:
	var info: Dictionary = Pieces.LIST[piece]
	return info.get("group", "") == "wall" and info.get("place", "") == "edge" \
			and not info.get("shape", "") in ["door", "gable", "gable_down"]


func _refill_gaps(at: Vector3) -> void:
	for uid in structure.near(AABB(at - Vector3(4.5, 3.0, 4.5), Vector3(9, 6, 9))):
		_refill_one(uid)


func _refill_one(uid: int) -> void:
	if nodes.has(uid) and structure.pieces.has(uid) and _stacks(structure.pieces[uid].piece):
		(nodes[uid] as PieceNode).set_fills(gap_fill_for(structure, uid), seams_for(structure, uid))


const GAP_MAX := 0.3  ## a bigger gap between two stacked walls was left on purpose (or is something else)


## F833: the slit between this wall-like piece's top and the wall-like piece standing over it, when no floor fills
## it. Returns (from x, gap height, to x) in the lower piece's own space, or zero when there's nothing to fill.
static func gap_fill_for(st: Structure, uid: int) -> Vector3:
	var low: Dictionary = st.pieces[uid]
	var ls: Vector3 = Pieces.LIST[low.piece].size
	var top: float = (low.pos as Vector3).y + ls.y
	var back := Basis(Vector3.UP, -Pieces.yaw_of(low.rot))
	var best := Vector3.ZERO
	for q in st.near(AABB(Vector3(low.pos.x, top, low.pos.z) - Vector3(2.5, 0.0, 2.5), Vector3(5, GAP_MAX + 0.05, 5))):
		if q == uid or not _stacks(st.pieces[q].piece):
			continue
		var up: Dictionary = st.pieces[q]
		var gap: float = (up.pos as Vector3).y - top
		if gap < 0.02 or gap > GAP_MAX + 0.001:
			continue
		if absf(sin(Pieces.yaw_of(up.rot) - Pieces.yaw_of(low.rot))) > 0.05:
			continue  # not along the same line
		var d: Vector3 = back * ((up.pos as Vector3) - (low.pos as Vector3))
		if absf(d.z) > 0.05:
			continue
		var uw: float = Pieces.LIST[up.piece].size.x
		var a := maxf(-ls.x * 0.5, d.x - uw * 0.5) + 0.005
		var b := minf(ls.x * 0.5, d.x + uw * 0.5) - 0.005
		if b - a < 0.1:
			continue
		if _floor_fills(st, low, top, gap, (a + b) * 0.5):
			continue
		best = Vector3(a, gap, b) if best.y == 0.0 else Vector3(minf(a, best.x), maxf(gap, best.y), maxf(b, best.z))
	return best


## F833 (owner, Nov 24): wall-like pieces side by side on one line. Returns one (x of the seam, from y, to y) per
## neighbour, in this piece's own space; only the lower uid of each pair carries it (no two in the same place).
## Where both have a gap beam on top, the seam runs on up through it.
static func seams_for(st: Structure, uid: int) -> Array:
	var me: Dictionary = st.pieces[uid]
	var ms: Vector3 = Pieces.LIST[me.piece].size
	var back := Basis(Vector3.UP, -Pieces.yaw_of(me.rot))
	var my_gap := gap_fill_for(st, uid)
	var out := []
	for q in st.near(AABB((me.pos as Vector3) - Vector3(2.5, 0.1, 2.5), Vector3(5, ms.y + 0.2, 5))):
		if q <= uid or not _stacks(st.pieces[q].piece):
			continue
		var o: Dictionary = st.pieces[q]
		if absf(sin(Pieces.yaw_of(o.rot) - Pieces.yaw_of(me.rot))) > 0.05:
			continue
		var os: Vector3 = Pieces.LIST[o.piece].size
		var d: Vector3 = back * ((o.pos as Vector3) - (me.pos as Vector3))
		if absf(d.z) > 0.05 or absf(absf(d.x) - (ms.x + os.x) * 0.5) > 0.05:
			continue
		var y0 := maxf(0.0, d.y)
		var y1 := minf(ms.y, d.y + os.y)
		if y1 - y0 < 0.2:
			continue
		if my_gap.y > 0.0 and absf(d.y) < 0.01 and absf(os.y - ms.y) < 0.01 and gap_fill_for(st, q).y > 0.0:
			y1 += my_gap.y
		out.append(Vector3(signf(d.x) * ms.x * 0.5, y0, y1))
	return out


## Is a floor, foundation or ceiling panel at this spot of the wall's top (its rim beam fills the slit then)?
static func _floor_fills(st: Structure, low: Dictionary, top: float, gap: float, x: float) -> bool:
	var turn := Basis(Vector3.UP, Pieces.yaw_of(low.rot))
	for side in [-0.2, 0.2]:
		var spot: Vector3 = (low.pos as Vector3) + turn * Vector3(x, 0, side)
		spot.y = top + gap * 0.5
		for q in st.near(AABB(spot - Vector3(0.05, 0.05, 0.05), Vector3(0.1, 0.1, 0.1))):
			var o: Dictionary = st.pieces[q]
			var info: Dictionary = Pieces.LIST[o.piece]
			if (info.get("group", "") in ["floor", "foundation"] or info.get("place", "") == "ceiling") \
					and Pieces.box(o.piece, o.pos, o.rot).has_point(spot):
				return true
	return false


func _spiral_at(pos: Vector3) -> int:
	for uid in structure.near(AABB(pos + Vector3(-0.1, 0.1, -0.1), Vector3(0.2, 0.2, 0.2))):
		var p: Dictionary = structure.pieces[uid]
		if p.piece == "stairs_spiral" and (p.pos as Vector3).distance_to(pos) < 0.05:
			return uid
	return -1
