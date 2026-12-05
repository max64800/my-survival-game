extends TestCase
## F309 (owner, Dec 5: "build the ruins slowly while the player plays; if he gets close, speed up"): the loading
## screen waits only for the ruins near a dwarf, and the ruin a dwarf is closest to goes first (a stuck one waits).


func _ruin_at(x: float) -> RuinTower:
	var r := RuinTower.new(null)
	r.origin = Vector3(x, 0, 0)
	return r


func test_loading_waits_only_for_near_ruins_and_nearest_goes_first() -> void:
	var players := Node3D.new()
	tree.root.add_child(players)
	var dwarf := Node3D.new()
	players.add_child(dwarf)
	var near := _ruin_at(50.0)
	var mid := _ruin_at(150.0)
	var far := _ruin_at(300.0)
	var pre := RuinPreload.new(null)
	pre.players = players
	pre._t0 = Time.get_ticks_msec()
	pre._ruins = [[far, null, 0], [mid, null, 0], [near, null, 0]]
	check(not pre.nearby_done(), "the loading screen waits while a ruin within %d m stands unbuilt" % int(RuinPreload.START_M))
	check(pre._most_urgent(pre._spots())[0] == near, "the nearest ruin is built first")
	pre._ruins[2][2] = Time.get_ticks_msec() + 60000  # (the near one got stuck: its rock didn't load)
	check(pre._most_urgent(pre._spots())[0] == mid, "a stuck ruin waits; the next nearest goes first")
	near._state = "done"
	mid._state = "done"
	check(pre.nearby_done(), "the loading screen goes once the near ruins stand (the far one builds while you play)")
	check(is_equal_approx(pre.progress(), 1.0), "the loading bar is full then")
	dwarf.position = Vector3(260, 0, 0)  # walking toward the far one
	pre._ruins = [[far, null, 0]]
	check(RuinPreload._near(far, pre._spots()) - RuinPreload.SEEN_M < RuinPreload.RUSH_M, "a dwarf heading for it makes it build at full speed")
	for r in [near, mid, far]:
		r.free()
	pre.free()
	players.queue_free()
