class_name DungeonKeys
extends Node
## Keys and locked round doors of the medium and big Zone 1 dungeons (owner, Nov 20, F237; key names from
## docs/design/zone1-dungeons/05-*.md to 12-*.md). A helper of the GameAuthority, same pattern as Storage:
## ask_* (your computer) → request_* (host checks) → _ev_* (everyone). Saved in world_state.
## Each mini boss drops its key; whoever in the group holds it opens that dungeon's door. The Hammerfall Works' gate
## has two locks (Gear Key + Hammer Key), each opened by its own key, so two friends can open one each.
## An hour of play after a key dropped (DungeonLoot.REFILL), it goes back to its boss: it vanishes from every bag,
## chest and floor, and its lock closes again.
##
## Owner, Nov 20: the locked door is in the boss room and opens the treasure room. The way out ends at a one-way exit
## seen in the first room: in 7 dungeons a barred gate with no handle outside that a lever inside opens (it closes
## again when the dungeon refills: an hour after it was opened, while nobody is near). The other 5 end on a high ledge
## you jump down from onto a soft heap (no code needed).
##
## Hook-in (PC, not done yet): in GameAuthority._ready, like Storage: `keys = DungeonKeys.new(); keys.name = "DungeonKeys";
## add_child(keys)`. Door built → add_door(dungeon_id, pos). E on the door → ask_unlock(dungeon_id). Boss spawns
## holding its key only if boss_has_key(key). Boss dies → drop_key(key, pos). Door looks follow door_changed / is_open().
## Exit gate built → add_gate(dungeon_id, lever_pos). E on the lever → ask_pull_lever(dungeon_id). Looks: gate_changed / gate_open().

signal door_changed(dungeon_id: String, open: bool)
signal gate_changed(dungeon_id: String, open: bool)
signal seal_changed(dungeon_id: String, open: bool)

## Medium dungeons get the iron key picture, big ones the copper one (both our own models, recoloured later).
const KEYS := {
	key_bronze = {name = "Bronze Key", dungeon = "tomb_of_hald_ironbrow", boss = "The Shield-Brother"},
	key_barrow = {name = "Barrow Key", dungeon = "the_quiet_barrows", boss = "The Barrow Keeper"},
	key_vault = {name = "Vault Key", dungeon = "brassgate_vault", boss = "The Vault Captain"},
	key_armoury = {name = "Armoury Key", dungeon = "hall_of_the_shieldbearers", boss = "Sergeant Halfhelm"},
	key_rune = {name = "Rune Key", dungeon = "vigil_of_orrin_stonejaw", boss = "The Bell-Ringer"},
	key_forge = {name = "Forge Key", dungeon = "emberdeep_forge", boss = "The Forge Foreman"},
	key_gear = {name = "Gear Key", dungeon = "the_hammerfall_works", boss = "The Gearmaster"},
	key_hammer = {name = "Hammer Key", dungeon = "the_hammerfall_works", boss = "The Smeltwarden"},
	key_foundry = {name = "Foundry Key", dungeon = "cinderhold_foundry", boss = "The Crucible Captain"},
	key_crown = {name = "Crown Key", dungeon = "cinderhold_foundry", boss = "The Watch Captain"},
}
## Sealed front doors (owner, Nov 30, F988: Cinderhold Foundry, zone 1's last dungeon). No key opens them: an empty
## socket takes the King's Seal (F1130: reading the king's last page gives it, Quest.SEAL_ITEM). Once
## opened a seal stays open for good, for everyone (it never refills). In a dungeon test world E opens it (dev switch).
const SEALS := {cinderhold_foundry = "kings_seal"}
## Locks that no key opens: the host opens them when something happens in the dungeon (owner, Nov 20: Mossgate Hold's
## loot door opens when the Pack Hall's pack is dead: DungeonBuild calls set_lock).
const EVENT_LOCKS := {mossgate_hold = ["pack"]}
const REACH := 4.0
## shortcut: a lock only closes again while nobody is this close to its door (so nobody gets shut inside); a
## medium dungeon fits in 60 m. Upgrade to the dungeon's real bounds once the PC builds them.
const KEEP_AWAY := 60.0

var auth: GameAuthority
var doors := {}  ## dungeon id -> door position (registered each time a dungeon is built; not saved)
var gates := {}  ## dungeon id -> the exit gate's lever position (inside, behind the gate)
var seals := {}  ## dungeon id -> its sealed front door's position (SEALS)
var _timer := 0.0


func _ready() -> void:
	auth = get_parent()


func _process(delta: float) -> void:
	if not auth.is_host():
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = DungeonLoot.CHECK_EVERY
		tick()


static func keys_of(dungeon_id: String) -> Array:
	return KEYS.keys().filter(func(k): return KEYS[k].dungeon == dungeon_id)


## Item data for Items (one entry per key).
static func item_data() -> Dictionary:
	var out := {}
	for k in KEYS:
		var big: bool = DungeonList.get_dungeon(KEYS[k].dungeon).size == "big"
		out[k] = {name = KEYS[k].name, stack = 1, kind = "key", short = "Ky", icon_of = "key_copper" if big else "key_iron",
			color = Color(0.85, 0.5, 0.3) if big else Color(0.55, 0.55, 0.6)}
	for d in SEALS:  # the sealed front door's item (F1130: the King's Seal)
		out[SEALS[d]] = {name = "The King's Seal", stack = 1, kind = "key", short = "Sl",
			icon_of = "key_copper", color = Color(0.9, 0.42, 0.22)}
	out[Quest.KEY_ITEM] = {name = "The King's Key", stack = 1, kind = "key", short = "KK",  # F1319: the Iron King's drop
		icon_of = "key_copper", color = Color(1.0, 0.78, 0.3)}
	return out


func add_door(dungeon_id: String, pos: Vector3) -> void:
	doors[dungeon_id] = pos


## Every lock of the door: its keys' and its event locks.
static func locks_of(dungeon_id: String) -> Array:
	return keys_of(dungeon_id) + EVENT_LOCKS.get(dungeon_id, [])


## Every lock of the door is open.
func is_open(dungeon_id: String) -> bool:
	var opened: Array = auth.world_state.get("dungeon_doors", {}).get(dungeon_id, [])
	return locks_of(dungeon_id).all(func(k): return opened.has(k))


## Host: open (or shut) one of a door's event locks, for everyone (saved with the world).
func set_lock(dungeon_id: String, lock: String, open: bool) -> void:
	var opened: Array = auth.world_state.get("dungeon_doors", {}).get(dungeon_id, []).duplicate()
	if opened.has(lock) == open:
		return
	if open:
		opened.append(lock)
	else:
		opened.erase(lock)
	_ev_door.rpc(dungeon_id, opened)


## Host: the boss still carries its key (false while the key is out in the world).
func boss_has_key(key: String) -> bool:
	return not auth.world_state.get("dungeon_keys", {}).has(key)


## Host: the boss died. Its key drops (once; the hour starts now).
func drop_key(key: String, pos: Vector3) -> void:
	if not KEYS.has(key) or not boss_has_key(key):
		return
	var out: Dictionary = auth.world_state.get("dungeon_keys", {}).duplicate()
	out[key] = float(auth.world_state.get("played", 0.0))
	auth.world_state.dungeon_keys = out
	auth.spawn_drop(key, 1, pos)
	if randf() < Gems.BOSS_CHANCE:  # a boss drops one of its dungeon's gems half the time (gems.md)
		auth.spawn_drop(Gems.item_id(Gems.dungeon_gems(KEYS[key].dungeon).pick_random()), 1, pos + Vector3(0.4, 0, 0))


# ================================================================== ask → host → everyone

func ask_unlock(dungeon_id: String) -> void:
	if auth.is_host():
		auth.tell(auth.local_peer_id(), request_unlock(auth.local_peer_id(), dungeon_id))
	else:
		_rpc_unlock.rpc_id(1, dungeon_id)


@rpc("any_peer", "reliable")
func _rpc_unlock(dungeon_id: String) -> void:
	if auth.is_host():
		var peer := multiplayer.get_remote_sender_id()
		auth.tell(peer, request_unlock(peer, dungeon_id))


## Host: opens every lock of the door this player has the key for. Returns the line for their screen.
func request_unlock(peer_id: int, dungeon_id: String) -> String:
	var ps := auth.active_player(peer_id)
	if ps == null or not doors.has(dungeon_id) or keys_of(dungeon_id).is_empty():
		return ""
	if ps.node.global_position.distance_to(doors[dungeon_id]) > REACH + 1.0:
		return "Too far away."
	if is_open(dungeon_id):
		return "It's open."
	var opened: Array = auth.world_state.get("dungeon_doors", {}).get(dungeon_id, []).duplicate()
	var turned := false
	for k in keys_of(dungeon_id):
		if not opened.has(k) and ps.inventory.count_of(k) > 0:
			opened.append(k)
			turned = true
	var missing := keys_of(dungeon_id).filter(func(k): return not opened.has(k)).map(func(k): return KEYS[k].name)
	if not turned:
		return "Locked. It needs the %s." % " and the ".join(missing)
	_ev_door.rpc(dungeon_id, opened)
	return "The door swings open." if missing.is_empty() else "One lock clicks open. The other needs the %s." % missing[0]


@rpc("authority", "call_local", "reliable")
func _ev_door(dungeon_id: String, opened: Array) -> void:
	var all: Dictionary = auth.world_state.get("dungeon_doors", {}).duplicate()
	var grew := opened.size() > Array(all.get(dungeon_id, [])).size()  # (a key taken back re-locks: no unlock sound then)
	all[dungeon_id] = opened
	auth.world_state.dungeon_doors = all
	if grew and doors.has(dungeon_id):
		Sfx.play("key_unlock", doors[dungeon_id])  # (F707 round 11: an old iron bolt sliding open)
	door_changed.emit(dungeon_id, is_open(dungeon_id))


# ================================================================== the exit gate (lever only on the inside)

func add_gate(dungeon_id: String, lever_pos: Vector3) -> void:
	gates[dungeon_id] = lever_pos


func gate_open(dungeon_id: String) -> bool:
	return auth.world_state.get("dungeon_gates", {}).has(dungeon_id)


func ask_pull_lever(dungeon_id: String) -> void:
	if auth.is_host():
		auth.tell(auth.local_peer_id(), request_pull_lever(auth.local_peer_id(), dungeon_id))
	else:
		_rpc_pull_lever.rpc_id(1, dungeon_id)


@rpc("any_peer", "reliable")
func _rpc_pull_lever(dungeon_id: String) -> void:
	if auth.is_host():
		var peer := multiplayer.get_remote_sender_id()
		auth.tell(peer, request_pull_lever(peer, dungeon_id))


## Host: the lever opens the exit gate. Returns the line for their screen.
func request_pull_lever(peer_id: int, dungeon_id: String) -> String:
	var ps := auth.active_player(peer_id)
	if ps == null or not gates.has(dungeon_id):
		return ""
	if ps.node.global_position.distance_to(gates[dungeon_id]) > REACH + 1.0:
		return "Too far away."
	if gate_open(dungeon_id):
		return "The gate is already open."
	# F649: the exit lever is locked while the dungeon's boss is still alive.
	if auth.monsters != null:
		for m: Object in auth.monsters.monsters.values():
			if m.data.get("boss", false) and m.dungeon.get("id", "") == dungeon_id:
				return "The boss still lives."
	_ev_gate.rpc(dungeon_id, float(auth.world_state.get("played", 0.0)))
	return "The gate grinds open. The way out!"


## opened_at < 0: the gate closes.
@rpc("authority", "call_local", "reliable")
func _ev_gate(dungeon_id: String, opened_at: float) -> void:
	var all: Dictionary = auth.world_state.get("dungeon_gates", {}).duplicate()
	if opened_at < 0.0:
		all.erase(dungeon_id)
	else:
		all[dungeon_id] = opened_at
	auth.world_state.dungeon_gates = all
	gate_changed.emit(dungeon_id, opened_at >= 0.0)


# ================================================================== the sealed front door (SEALS)

func add_seal(dungeon_id: String, pos: Vector3) -> void:
	seals[dungeon_id] = pos


func seal_open(dungeon_id: String) -> bool:
	return auth.world_state.get("dungeon_seals", {}).has(dungeon_id)


## A dungeon test world (the dev menu's "Dungeon N"): there E opens a seal without its item.
func _test_world() -> bool:
	return auth.world != null and auth.world.maker != null and CaveMaker.DUNGEON_TESTS.has(auth.world.maker.made_layout)


func ask_unseal(dungeon_id: String) -> void:
	if auth.is_host():
		auth.tell(auth.local_peer_id(), request_unseal(auth.local_peer_id(), dungeon_id))
	else:
		_rpc_unseal.rpc_id(1, dungeon_id)


@rpc("any_peer", "reliable")
func _rpc_unseal(dungeon_id: String) -> void:
	if auth.is_host():
		var peer := multiplayer.get_remote_sender_id()
		auth.tell(peer, request_unseal(peer, dungeon_id))


## Host: the item in the socket opens the seal for good. Returns the line for their screen.
func request_unseal(peer_id: int, dungeon_id: String, test_switch := true) -> String:
	var ps := auth.active_player(peer_id)
	if ps != null and Demo.dungeon_sealed(dungeon_id):  # F311: no item opens it in the demo
		return "This dungeon waits in the full game of Dwarves Never Fall."
	if ps == null or not seals.has(dungeon_id) or not SEALS.has(dungeon_id):
		return ""
	if ps.node.global_position.distance_to(seals[dungeon_id]) > REACH + 1.0:
		return "Too far away."
	if seal_open(dungeon_id):
		return "It's open."
	var item: String = SEALS[dungeon_id]
	var has := ps.inventory.count_of(item) > 0
	if not has and not (test_switch and _test_world()):
		return "A great sealed door. Its empty socket waits for something you don't have yet."
	if has:
		ps.inventory.remove(item, 1)
	_ev_seal.rpc(dungeon_id)
	if has:
		auth.quest_reach("free_king")  # F1130: the king's door is open; next, free him
	return "The seal grinds open." if has else "The seal grinds open (test world switch)."


@rpc("authority", "call_local", "reliable")
func _ev_seal(dungeon_id: String) -> void:
	var all: Dictionary = auth.world_state.get("dungeon_seals", {}).duplicate()
	all[dungeon_id] = true
	auth.world_state.dungeon_seals = all
	if seals.has(dungeon_id):
		Sfx.play("key_unlock", seals[dungeon_id])
	seal_changed.emit(dungeon_id, true)


# ================================================================== the key goes back to its boss, the gate closes

## Host, every DungeonLoot.CHECK_EVERY seconds.
func tick() -> void:
	var played: float = auth.world_state.get("played", 0.0)
	var open_gates: Dictionary = auth.world_state.get("dungeon_gates", {})
	for d in open_gates.keys():
		if played - float(open_gates[d]) >= DungeonLoot.REFILL and not (gates.has(d) and _someone_near(gates[d])):
			_ev_gate.rpc(d, -1.0)
	var out: Dictionary = auth.world_state.get("dungeon_keys", {})
	for key in out.keys():
		if not KEYS.has(key):
			continue  # Preserve unfamiliar save entries without stopping other timers.
		var d: String = KEYS[key].dungeon
		if played - float(out[key]) < DungeonLoot.REFILL or (doors.has(d) and _someone_near(doors[d])):
			continue
		_take_back(key)
		out.erase(key)
		var opened: Array = auth.world_state.get("dungeon_doors", {}).get(d, [])
		if opened.has(key):
			_ev_door.rpc(d, opened.filter(func(k): return k != key))
	auth.world_state.dungeon_keys = out


func _take_back(key: String) -> void:
	for pid in auth.players:
		var inv: Inventory = auth.players[pid].inventory
		inv.remove(key, inv.count_of(key))  # (the bag sends itself to its player)
	for id in auth.storage.boxes:
		var inv: Inventory = auth.storage.boxes[id].inv
		if inv.count_of(key) > 0:
			inv.remove(key, inv.count_of(key))
			auth.storage._changed(id)
	for id in auth._drops.keys():
		if auth._drops[id].item_id == key:
			auth._ev_remove_drop.rpc(id)


func _someone_near(p: Vector3) -> bool:
	for pid in auth.players:
		var ps := auth.active_player(pid)
		if ps != null and ps.node.global_position.distance_to(p) < KEEP_AWAY:
			return true
	return false
