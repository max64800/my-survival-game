class_name Storage
extends Node
## Storage: chests, graves and Builder's Chests. A helper of the GameAuthority (Authority/Storage),
## same pattern: ask_* (your computer) → request_* (host approves) → _ev_* (everyone).
## Chests are shared in co-op: first come, first served.

const BOX_LAYER := 16  ## same layer as stations, so you can aim at them and press E
const REACH := 4.5
## Rows of 8 (owner, Nov 17): a barrel one row, a chest two, a stone chest three.
const SIZES := {"barrel": 8, "chest_small": 16, "chest_stone": 24, "chest_copper": 36, "crate_ore": 60, "grave": Inventory.EQUIP_START, "builder": 24,
	"rebuild": 24, "chest_loot": 16, "recipe_stand": 2, "recipe_stand_stone": 2}  ## (rebuild: the Rebuilding Chest at a ruin, owner Nov 19; docs/design/ruin-rebuild-plan.md)
## A dungeon's recipe stand (owner, Dec 8, F1196): 2 places, its recipe and the king's page its boss left (put there by
## GameAuthority.quest_boss_beaten). Nothing goes in; a king's page taken out goes to the journal, never the bag.
## The Ore Crate only takes ores, stone types, clay and crystals (doc 8 storage table).
const ORE_CRATE := ["stone", "dirt", "moss", "clay", "copper_ore", "tin_ore", "silver_ore", "sporestone", "amberrock", "marble", "basalt", "brown_rock"]

var auth: GameAuthority
var boxes := {}  ## id -> {kind, inv: Inventory, node: Node3D, owner: int}
var _next_id := 1
var _root: Node3D


func _ready() -> void:
	auth = get_parent()
	_root = Node3D.new()
	_root.name = "Boxes"
	add_child(_root)


func get_box(id: int) -> Dictionary:
	return boxes.get(id, {})


static func box_id_of(collider: Object) -> int:
	if collider is Node and collider.has_meta("box_id"):
		return collider.get_meta("box_id")
	return -1


# ================================================================== ask

## Moves one whole stack: from the box to your bag (`from_box` true) or the other way.
func ask_transfer(box_id: int, from_box: bool, slot: int) -> void:
	if auth.is_host():
		request_transfer(auth.local_peer_id(), box_id, from_box, slot)
	else:
		_rpc_transfer.rpc_id(1, box_id, from_box, slot)


## F886 (owner, Nov 25: "with a chest open, I can't left-click and drag to another slot"): drag a stack onto a
## chosen slot, in the chest or in your bag (bag -> chest, chest -> bag, chest -> chest). An empty slot takes it,
## the same kind tops up, anything else swaps places.
func ask_place(box_id: int, from_box: bool, from_i: int, to_box: bool, to_i: int) -> void:
	if auth.is_host():
		request_place(auth.local_peer_id(), box_id, from_box, from_i, to_box, to_i)
	else:
		_rpc_place.rpc_id(1, box_id, from_box, from_i, to_box, to_i)


@rpc("any_peer", "reliable")
func _rpc_place(box_id: int, from_box: bool, from_i: int, to_box: bool, to_i: int) -> void:
	if auth.is_host():
		request_place(multiplayer.get_remote_sender_id(), box_id, from_box, from_i, to_box, to_i)


## The build hammer's E on a chest or barrel: pick it up to put it somewhere else (owner, Nov 17). Only when it's
## empty (its things would have nowhere to go), never a Builder's Chest or a grave.
func ask_pick_up(box_id: int) -> void:
	if auth.is_host():
		var why := request_pick_up(auth.local_peer_id(), box_id)
		if why != "":
			auth.hud_message.emit(why)
	else:
		_rpc_pick_up.rpc_id(1, box_id)


@rpc("any_peer", "reliable")
func _rpc_pick_up(box_id: int) -> void:
	if auth.is_host():
		request_pick_up(multiplayer.get_remote_sender_id(), box_id)


## "" = picked up, otherwise why not.
func request_pick_up(peer_id: int, box_id: int) -> String:
	var ps := auth.get_player(peer_id)
	var box := get_box(box_id)
	if ps == null or box.is_empty() or not Items.exists(box.kind):
		return "That can't be moved."
	if _far(ps, box):
		return "Too far away."
	for sl in box.inv.slots:
		if not sl.is_empty():
			return "Empty it first, then pick it up."
	var left: int = ps.inventory.add(box.kind, 1)
	if left > 0:
		auth.spawn_drop(box.kind, left, box.node.global_position + Vector3.UP)
	_ev_remove_box.rpc(box_id)
	return ""


## F889 (owner, Nov 25): "Store same": from your bag (and backpack) only the kinds that are already in this box go
## in, e.g. all your mushrooms into the mushroom barrel. The hotbar and what you wear stay put.
func ask_store_same(box_id: int) -> void:
	if auth.is_host():
		request_store_same(auth.local_peer_id(), box_id)
	else:
		_rpc_store_same.rpc_id(1, box_id)


@rpc("any_peer", "reliable")
func _rpc_store_same(box_id: int) -> void:
	if auth.is_host():
		request_store_same(multiplayer.get_remote_sender_id(), box_id)


func request_store_same(peer_id: int, box_id: int) -> int:
	var ps := auth.get_player(peer_id)
	var box := get_box(box_id)
	if ps == null or box.is_empty() or _far(ps, box):
		return 0
	var kinds := {}
	for s: Dictionary in box.inv.slots:
		if not s.is_empty():
			kinds[s.id] = true
	var moved := 0
	for i in range(Inventory.HOTBAR_SIZE, Inventory.EQUIP_START):
		var s := ps.inventory.get_slot(i)
		if not s.is_empty() and kinds.has(s.id) and not s.get("worn", false) and accepts(box.kind, s.id):
			moved += _move_slot(ps.inventory, i, box.inv)
	if moved > 0:
		ps.inventory.changed.emit()
		_changed(box_id)
	return moved


func ask_take_all(box_id: int) -> void:
	if auth.is_host():
		request_take_all(auth.local_peer_id(), box_id)
	else:
		_rpc_take_all.rpc_id(1, box_id)


@rpc("any_peer", "reliable")
func _rpc_transfer(box_id: int, from_box: bool, slot: int) -> void:
	if auth.is_host():
		request_transfer(multiplayer.get_remote_sender_id(), box_id, from_box, slot)


## F928 (owner, Nov 27): read a page (blueprint, recipe page, plans) straight from an open chest (right-click it),
## without taking it out first. Request -> host decides (GameAuthority._read_page) -> everyone learns.
func ask_read(box_id: int, slot: int) -> void:
	if auth.is_host():
		request_read(auth.local_peer_id(), box_id, slot)
	else:
		_rpc_read.rpc_id(1, box_id, slot)


@rpc("any_peer", "reliable")
func _rpc_read(box_id: int, slot: int) -> void:
	if auth.is_host():
		request_read(multiplayer.get_remote_sender_id(), box_id, slot)


func request_read(peer_id: int, box_id: int, slot: int) -> String:
	var ps := auth.get_player(peer_id)
	var box := get_box(box_id)
	if ps == null or box.is_empty() or _far(ps, box):
		return ""
	var s: Dictionary = box.inv.get_slot(slot)
	if not s.is_empty() and Quest.page_of_item(String(s.id)) != "":
		return "learned" if _take_page(peer_id, box_id, slot) else ""  # (F1196: reading the king's page = it's yours)
	if s.is_empty() or Items.kind(s.id) != "page":
		return ""
	var r := auth._read_page(ps, peer_id, s.id, box.inv)
	if r == "learned":
		_changed(box_id)
	return r


@rpc("any_peer", "reliable")
func _rpc_take_all(box_id: int) -> void:
	if auth.is_host():
		request_take_all(multiplayer.get_remote_sender_id(), box_id)


# ================================================================== approve (host)

func request_transfer(peer_id: int, box_id: int, from_box: bool, slot: int) -> bool:
	var ps := auth.get_player(peer_id)
	var box := get_box(box_id)
	if ps == null or box.is_empty() or _far(ps, box):
		return false
	var src: Inventory = box.inv if from_box else ps.inventory
	var dst: Inventory = ps.inventory if from_box else box.inv
	var s := src.get_slot(slot)
	if s.is_empty():
		return false
	if from_box and Quest.page_of_item(String(s.id)) != "":
		return _take_page(peer_id, box_id, slot)
	if not from_box and not accepts(box.kind, s.id):
		return false
	if _move_slot(src, slot, dst) == 0:
		return false
	_changed(box_id)
	return true


func request_place(peer_id: int, box_id: int, from_box: bool, from_i: int, to_box: bool, to_i: int) -> bool:
	var ps := auth.get_player(peer_id)
	var box := get_box(box_id)
	if ps == null or box.is_empty() or _far(ps, box):
		return false
	var src: Inventory = box.inv if from_box else ps.inventory
	var dst: Inventory = box.inv if to_box else ps.inventory
	if from_i < 0 or from_i >= src.slots.size() or to_i < 0 or to_i >= dst.slots.size() or (src == dst and from_i == to_i):
		return false
	var a: Dictionary = src.slots[from_i]
	var b: Dictionary = dst.slots[to_i]
	if a.is_empty():
		return false
	if from_box and not to_box and Quest.page_of_item(String(a.id)) != "":
		return _take_page(peer_id, box_id, from_i)  # (dragged out: into the journal, not that bag slot)
	if not _fits(box.kind, dst, to_box, to_i, a) or not _fits(box.kind, src, from_box, from_i, b):
		return false
	if src == ps.inventory and Inventory.is_equip_index(from_i) or dst == ps.inventory and Inventory.is_equip_index(to_i):
		return false  # (gear slots: dress from the bag, not straight from a chest)
	var worn_a: Variant = a.get("worn")
	var worn_b: Variant = b.get("worn")
	if to_box:
		a.erase("worn")  # put in a box = taken off (F825)
	if from_box:
		b.erase("worn")
	if not b.is_empty() and b.id == a.id and a.size() <= 2 and b.size() <= 2:
		var room := Items.stack_size(a.id) - int(b.count)
		var n := mini(room, int(a.count))
		if n <= 0:
			if worn_a != null: a.worn = worn_a  # F1148: nothing moved, so it stays worn
			if worn_b != null: b.worn = worn_b
			return false
		b.count = int(b.count) + n
		a.count = int(a.count) - n
		if a.count <= 0:
			src.slots[from_i] = {}
	else:
		src.slots[from_i] = b
		dst.slots[to_i] = a
	src.changed.emit()
	if dst != src:
		dst.changed.emit()
	_changed(box_id)
	return true


## Can this slot take the item? (A box only what it accepts; your bag's own rules for its slots.)
static func _fits(kind: String, inv: Inventory, is_box: bool, i: int, item: Dictionary) -> bool:
	if item.is_empty():
		return true
	return accepts(kind, item.id) if is_box else inv.fits(i, item)


## Moves one slot into another bag. Slots with their own data (a half-empty waterskin's sips)
## move whole, so that data isn't lost. Returns how many items moved.
static func _move_slot(src: Inventory, i: int, dst: Inventory) -> int:
	var s := src.get_slot(i)
	if s.is_empty():
		return 0
	var worn: Variant = s.get("worn")
	s.erase("worn")  # put in a box = taken off (F825)
	if s.size() > 2:
		for j in dst.slots.size():
			if dst.slots[j].is_empty() and dst._carry(j):  # never a gear slot or a closed backpack's (hidden) slot
				dst.slots[j] = s
				src.slots[i] = {}
				src.changed.emit()
				dst.changed.emit()
				return s.count
		if worn != null: s.worn = worn  # F1148: no room, so it stays worn
		return 0
	var moved: int = s.count - dst.add(s.id, s.count)
	if moved <= 0 and worn != null:
		s.worn = worn  # F1148
	if moved > 0:
		s.count -= moved
		if s.count <= 0:
			src.slots[i] = {}
		src.changed.emit()
	return moved


func request_take_all(peer_id: int, box_id: int) -> int:
	var ps := auth.get_player(peer_id)
	var box := get_box(box_id)
	if ps == null or box.is_empty() or _far(ps, box):
		return 0
	var moved := 0
	for i in box.inv.slots.size():
		if Quest.page_of_item(String(box.inv.get_slot(i).get("id", ""))) != "":
			moved += 1 if _take_page(peer_id, box_id, i) else 0
		else:
			moved += _move_slot(box.inv, i, ps.inventory)
	_changed(box_id)
	return moved


## Host (F1196): a king's page out of a box (the recipe stand): into the journal, and it opens on the taker's screen.
func _take_page(peer_id: int, box_id: int, slot: int) -> bool:
	var box := get_box(box_id)
	var page := Quest.page_of_item(String(box.inv.get_slot(slot).get("id", "")))
	if page == "":
		return false
	box.inv.slots[slot] = {}
	box.inv.changed.emit()
	_changed(box_id)
	auth.quest_read_page(peer_id, page, box.node.global_position if is_instance_valid(box.node) else Vector3.ZERO)
	return true


## F888 (owner, Nov 25: "crafting should take from nearby chests and barrels, a big thing in crafting games"):
## the chests and barrels within CRAFT_REACH of `at` that crafting may take from (not graves, Builder's or
## Rebuilding Chests, old loot chests or recipe stands). Nearest first.
const CRAFT_REACH := 8.0
const CRAFT_FROM := ["barrel", "chest_small", "chest_stone", "chest_copper", "crate_ore"]


func craft_boxes(at: Vector3) -> Array[int]:
	var out: Array[int] = []
	var ids := boxes.keys()
	ids.sort()
	for id in ids:
		var b: Dictionary = boxes[id]
		if b.kind in CRAFT_FROM and is_instance_valid(b.node) and b.node.global_position.distance_to(at) <= CRAFT_REACH:
			out.append(id)
	out.sort_custom(func(x, y): return boxes[x].node.global_position.distance_to(at) < boxes[y].node.global_position.distance_to(at))
	return out


## Your bag and the nearby chests together (to count what you could craft; not a real bag).
func craft_stock(bag: Inventory, at: Vector3) -> Inventory:
	var ids := craft_boxes(at)
	if ids.is_empty():
		return bag
	var all := Inventory.new(bag.slots.size())
	all.load_data(bag.to_data())
	for id in ids:
		for s: Dictionary in boxes[id].inv.slots:
			if not s.is_empty():
				all.slots.append({id = s.id, count = int(s.count)})
	return all


## Moves `n` of an item from the nearby chests into the bag (host). Returns how many came.
func pull_for_craft(bag: Inventory, at: Vector3, item: String, n: int) -> int:
	var got := 0
	for id in craft_boxes(at):
		if got >= n:
			break
		var inv: Inventory = boxes[id].inv
		var take := mini(inv.count_of(item), n - got)
		if take <= 0:
			continue
		inv.remove(item, take)
		var left := bag.add(item, take)
		if left > 0:
			inv.add(item, left)  # (the bag is full: the rest stays in the chest)
		got += take - left
		_changed(id)
		if left > 0:
			break
	return got


## What a box will hold. Builder's Chests only take building materials (and the rock they carve).
static func accepts(kind: String, item: String) -> bool:
	if kind.begins_with("recipe_stand"):
		return false  # (F1196: only its recipe and the king's page, put there by the dungeon)
	if kind == "crate_ore":
		return item in ORE_CRATE or item.begins_with("crystal_")
	if kind != "builder" and kind != "rebuild":
		return true
	if _piece_extras().has(item):
		return true  # fiber for rugs and banners, crystals for sconces...
	return Pieces.FAMILIES.has(item) or item in ["stone", "dirt", "moss", "clay", "copper_ore", "tin_ore", "copper_ingot", "tin_ingot", "bronze_ingot",
		"sporestone", "amberrock", "silver_ore", "mushroom_flesh"]  # what a builder carves out of the Jungle


static var _extras_cache := {}


## Every extra item some building piece costs (besides its material).
static func _piece_extras() -> Dictionary:
	if _extras_cache.is_empty():
		for id in Pieces.LIST:
			for item in Pieces.LIST[id].get("extra", {}):
				_extras_cache[item] = true
	return _extras_cache


## Host: make a new box. Returns its id.
func create_box(kind: String, pos: Vector3, yaw: float, owner: int = 0) -> int:
	var id := _next_id
	_next_id += 1
	_ev_add_box.rpc(id, kind, pos, yaw, owner)
	return id


## Host: put items straight into a box (graves, carved rock).
func put(box_id: int, item: String, count: int) -> int:
	var box := get_box(box_id)
	if box.is_empty():
		return count
	var left: int = box.inv.add(item, count)
	_changed(box_id)
	return left


func _changed(box_id: int) -> void:
	var box := get_box(box_id)
	if box.is_empty():
		return
	var empty := true
	for s in box.inv.slots:
		if not s.is_empty():
			empty = false
	if empty and box.kind == "grave":
		_ev_remove_box.rpc(box_id)  # an emptied grave crumbles away
	else:
		_ev_box.rpc(box_id, box.inv.to_data())
	if box.kind == "rebuild" and auth and auth.builder:
		auth.builder.ruin_chest_changed(box_id)  # the first planks or cut stone start the rebuilding


func _far(ps: GameAuthority.PlayerState, box: Dictionary) -> bool:
	return ps.node.global_position.distance_to(box.node.global_position) > REACH + 1.5


# ================================================================== everyone updates

@rpc("authority", "call_local", "reliable")
func _ev_add_box(id: int, kind: String, pos: Vector3, yaw: float, owner: int) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = BOX_LAYER
	body.collision_mask = 0
	body.set_meta("box_id", id)
	_root.add_child(body)
	body.global_position = pos
	body.rotation.y = yaw
	_build_look(body, kind)
	boxes[id] = {kind = kind, inv = Inventory.new(SIZES.get(kind, 12)), node = body, owner = owner}
	# No pebbles, grass or mushrooms poking through a box (owner, Nov 19): they make room, on every computer.
	var room := 0.75
	if _is_furniture(kind):
		var fs: Vector3 = Pieces.LIST[kind].size
		room = maxf(fs.x, fs.z) * 0.5 + 0.1
	GroundSnap.take(pos, room)
	_next_id = maxi(_next_id, id + 1)


@rpc("authority", "call_local", "reliable")
func _ev_box(id: int, data: Array) -> void:
	var box := get_box(id)
	if not box.is_empty():
		box.inv.load_data(data)
		if box.kind == "crate_ore":
			show_fill(box.node, box.inv)
		elif String(box.kind).begins_with("recipe_stand"):
			DungeonBuild.show_scroll(box.node, box.inv)


const CRATE_FULL := 400  ## the ore pile looks heaped-up at this many items (feedback F33)


## How full the Ore Crate looks: 0 = empty, 1 = heaped up.
static func fill_level(inv: Inventory) -> float:
	var n := 0
	for sl in inv.slots:
		if not sl.is_empty():
			n += int(sl.count)
	return clampf(float(n) / CRATE_FULL, 0.0, 1.0)


## The Ore Crate's pile of ore rises as you fill it (Claude 2's crate_ore_fill model).
static func show_fill(body: Node3D, inv: Inventory) -> void:
	var pile := body.get_node_or_null("Fill") as Node3D
	if pile == null:
		return
	var f := fill_level(inv)
	pile.visible = f > 0.0
	pile.scale = Vector3(1.0, 0.3 + 0.75 * sqrt(f), 1.0)  # a few ores already show; it heaps up slowly


@rpc("authority", "call_local", "reliable")
func _ev_remove_box(id: int) -> void:
	var box := get_box(id)
	boxes.erase(id)
	if not box.is_empty():
		box.node.queue_free()


## A storing piece of furniture (Furnish tab, `use = "store"`). Not the loot barrel: "barrel" is also a building
## piece (a solid decor barrel), but the loot barrel has its own model with a lid (two sessions' work met here, Nov 19).
static func _is_furniture(kind: String) -> bool:
	return Pieces.LIST.has(kind) and String(Pieces.LIST[kind].get("use", "")) == "store"


## Which stations model a box uses (the placing ghost uses it too, F632). It is turned around (PI) when shown.
static func model_id(kind: String) -> String:
	return "barrel_box" if kind == "barrel" else ("builder" if kind == "rebuild" else kind)


func _build_look(body: StaticBody3D, kind: String) -> void:
	if _is_furniture(kind):
		# Furniture that stores things (Furnish tab: cabinet, bookcase...): the built piece shows itself; the box
		# is only its inside, a touchable shape just around the piece.
		var fs: Vector3 = Pieces.LIST[kind].size + Vector3(0.04, 0.04, 0.04)
		var fcs := CollisionShape3D.new()
		var fsh := BoxShape3D.new()
		fsh.size = fs
		fcs.shape = fsh
		fcs.position = Vector3.UP * fs.y * 0.5
		body.add_child(fcs)
		return
	var size := Vector3(1.0, 0.7, 0.7) if kind != "grave" else Vector3(0.9, 0.6, 0.9)
	if kind == "barrel":
		size = Vector3(0.7, 0.9, 0.7)
	if kind.begins_with("recipe_stand"):  # F875 (owner, Nov 25): the touch box was a chest's 0.7 m, under the book (at 0.9-1.1 m);
		size = Vector3(0.78, 1.25, 0.72)  # now it reaches over the book and scroll, a little bigger than the stand itself
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = Vector3.UP * size.y * 0.5
	body.add_child(cs)
	var color: Color = {"chest_small": Color(0.55, 0.38, 0.22), "chest_stone": Color(0.55, 0.55, 0.55),
		"builder": Color(0.3, 0.45, 0.7), "rebuild": Color(0.45, 0.35, 0.25), "grave": Color(0.45, 0.43, 0.4)}.get(kind, Color.GRAY)
	# A loot barrel: its own model with a lid that swings open (owner, Nov 19); the building kit's barrel is solid.
	# (the Rebuilding Chest looks like a Builder's Chest)
	var model := Look.forged("stations", model_id(kind))  # a real model, if made
	if kind.begins_with("recipe_stand"):  # a dungeon's recipe stand with its glowing scroll (owner, Nov 19)
		model = Look.forged("dungeon", kind)  # (recipe_stand_stone: the Tomb of Hald's stone one, F856)
		var scroll := Look.forged("dungeon", "recipe_scroll")
		if model and scroll:
			scroll.name = "Scroll"  # (it rolls up and vanishes when its page is taken: DungeonBuild.show_scroll)
			scroll.position = Vector3(0.0, 0.90, 0.007)
			scroll.rotation.x = deg_to_rad(20.0)
			model.add_child(scroll)
	if model == null and kind == "barrel":
		model = Look.forged("build", "barrel__plank_root")
	if kind == "barrel":
		body.set_meta("slide_lid", true)  # (its lid lifts and slides aside, it doesn't swing: ChestOpen)
	if model:
		model.rotation.y = PI  # forged models face +Z; boxes face -Z
		body.add_child(model)
		var pile := Look.forged("stations", "crate_ore_fill") if kind == "crate_ore" else null
		if pile:
			pile.name = "Fill"
			pile.rotation.y = PI
			pile.visible = false
			body.add_child(pile)
	elif kind == "grave":
		# A little cairn of stones with a soft beam of light so you can find it again.
		for i in 5:
			var mi := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.28 - i * 0.03
			sm.height = sm.radius * 1.6
			sm.radial_segments = 6
			sm.rings = 3
			mi.mesh = sm
			mi.position = Vector3(sin(i * 2.4) * 0.15, 0.15 + i * 0.16, cos(i * 2.4) * 0.15)
			mi.material_override = _mat(color)
			body.add_child(mi)
		var beam := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.05
		cm.bottom_radius = 0.2
		cm.height = 12.0
		beam.mesh = cm
		var bmat := StandardMaterial3D.new()
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.albedo_color = Color(1.0, 0.9, 0.6, 0.18)
		bmat.no_depth_test = true  # shows through rock, so you can find your way back
		beam.material_override = bmat
		beam.position = Vector3.UP * 6.5
		beam.visibility_range_begin = 6.0  # only from a distance (up close it would fill the screen)
		beam.visibility_range_end = 60.0
		body.add_child(beam)
	else:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.position = Vector3.UP * size.y * 0.5
		mi.material_override = _mat(color)
		body.add_child(mi)
		var lid := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(size.x + 0.05, 0.08, size.z + 0.05)
		lid.mesh = lm
		lid.position = Vector3.UP * (size.y + 0.02)
		lid.material_override = _mat(color.darkened(0.3))
		body.add_child(lid)
	var label := Label3D.new()
	label.text = {"builder": "Builder's Chest", "rebuild": "Rebuilding Chest", "grave": "Grave", "chest_loot": "Old Chest"}.get(kind, Items.display_name(kind))
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3.UP * 1.3
	label.pixel_size = 0.004
	label.font_size = 36
	label.outline_size = 10
	body.add_child(label)
	label.visible = kind in ["builder", "grave"]  # no names over ordinary chests (owner, Nov 17); the Builder's Chest and graves keep theirs
	label.visibility_range_begin = 2.0
	label.visibility_range_end = 30.0


static func _mat(c: Color) -> Material:
	return Look.mat(c)


# ================================================================== late joiners

func snapshot() -> Array:
	var out := []
	for id in boxes:
		var b: Dictionary = boxes[id]
		out.append([id, b.kind, b.node.global_position, b.node.rotation.y, b.owner, b.inv.to_data()])
	return out


func load_snapshot(list: Array) -> void:
	for b in list:
		_ev_add_box(b[0], b[1], b[2], b[3], b[4])
		_ev_box(b[0], b[5])
