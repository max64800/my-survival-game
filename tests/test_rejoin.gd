extends TestCase
## F348: a friend who comes back gets the dwarf saved with their Steam ID, whatever order friends join in.


func test_friends_get_their_own_dwarf_back() -> void:
	var m = load("res://src/main.gd").new()
	m._loaded = {players = {1: {key = "steam:111"}, 2: {key = "steam:222"}, 3: {}}}
	m.player_slots = {1: 0}
	check_eq(m._slot_for("steam:222"), 2, "Bob joins first: he gets his own dwarf (slot 2), not slot 1")
	m.player_slots[50] = 2
	check_eq(m._slot_for("steam:999"), 3, "a new friend gets a slot no one else's dwarf waits in")
	m.player_slots[60] = 3
	check_eq(m._slot_for("steam:111"), 1, "Ann still gets hers")
	m.player_slots = {1: 0}
	check_eq(m._slot_for(""), 3, "no Steam ID (direct IP game): a slot without anyone's dwarf first")
	m.free()


func test_new_friend_never_inherits_an_offline_dwarf() -> void:
	var m = load("res://src/main.gd").new()
	m._loaded = {players = {0: {}, 1: {key = "steam:11"}, 2: {key = "steam:22"}, 3: {key = "direct:33"}}}
	m.player_slots = {1: 0}
	check_eq(m._slot_for("steam:44"), 4, "a fourth visitor gets new storage")
	check_eq(m._slot_for(""), 4, "a guest cannot take a named save")
	check_eq(m._slot_for("direct:33"), 3, "the direct-IP dwarf keeps its bed and bag slot")
	m.player_slots[101] = 3
	check_eq(m._slot_for("direct:33"), -1, "a duplicate session cannot fork an active save")
	m.free()
