extends TestCase
## F1372 (owner, Dec 13, Quiet Graves): shoot one ghost from far away: it comes, and now its friends come too
## (they share its grudge, so they may leave their room). Other packs keep the old way (only woken).

var root: Node3D
var mgr: MonsterManager


func _setup() -> void:
	root = Node3D.new()
	tree.root.add_child(root)
	mgr = MonsterManager.new()  # (kept out of the tree: its _ready wants a whole game)


func _teardown() -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = null  # (as test_ghost does: freeing the ghost shader with its body upsets the dummy
		mi.material_overlay = null   #  renderer, and its error lands in the next test)
	root.queue_free()
	mgr.free()


func _make(uid: int, kind: String, pack: int, at: Vector3) -> Monster:
	var m: Monster = MonsterManager.MONSTER_SCRIPT.new()
	m.setup(uid, kind, false, at, "")
	m.pack_id = pack
	root.add_child(m)
	m.global_position = at
	mgr.monsters[uid] = m
	return m


func test_a_hurt_ghost_brings_its_friends() -> void:
	_setup()
	var shot := _make(1, "ghost_a", 7, Vector3.ZERO)
	var friend := _make(2, "ghost_b", 7, Vector3(4, 0, 0))
	var far := _make(3, "ghost_a", 7, Vector3(30, 0, 0))
	var stranger := _make(4, "ghost_a", 8, Vector3(3, 0, 0))
	shot.hurt_by_someone()
	mgr.alert_pack(shot, 1, true)
	check(friend.angry(), "its friend shares the grudge: it may follow you out of the room")
	check(not far.angry(), "a ghost 30 m away is not its friend")
	check(not stranger.angry(), "another room's ghost stays")
	_teardown()


func test_only_waking_gives_no_grudge() -> void:
	_setup()
	var a := _make(1, "ghost_a", 7, Vector3.ZERO)
	var b := _make(2, "ghost_a", 7, Vector3(4, 0, 0))
	mgr.alert_pack(a, 1)
	check(not b.angry(), "seeing you (no hit) only wakes the friends")
	var bone := _make(3, "lost_miner", 9, Vector3.ZERO)
	var mate := _make(4, "lost_miner", 9, Vector3(3, 0, 0))
	mgr.alert_pack(bone, 1, true)
	check(not mate.angry(), "skeleton packs keep the old way")
	_teardown()
