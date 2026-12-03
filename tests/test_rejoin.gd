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
