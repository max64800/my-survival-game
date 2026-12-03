extends TestCase
## F309: a world whose ruin spots were remembered (user://cave_cache) comes out exactly like one that searched for them.


func _state(m: CaveMaker) -> Dictionary:
	var spots := {}
	for pr in m.get_property_list():
		if String(pr.name).ends_with("_spot"):
			spots[pr.name] = m.get(pr.name)
	return {spots = spots, reserved = m.reserved, ruin_taken = m.ruin_taken, cols = m._cols, spawn = m.spawn_point,
		trail = m.trail.size(), dungeons = m.dungeons.size(), rooms = m.rooms.size()}


func test_remembered_ruin_spots_make_the_same_world() -> void:
	var seed := 4242
	var searched := CaveMaker.new(seed)
	var key := searched._spot_cache_key()
	check(key != "", "the code can be read here, so spots are remembered")
	if CaveMaker.spot_cache_used:  # (left over from an earlier run: search again)
		DirAccess.remove_absolute("%s/%s.bin" % [CaveMaker.SPOT_CACHE, key])
		searched = CaveMaker.new(seed)
	check(not CaveMaker.spot_cache_used, "first build: searched")
	var remembered := CaveMaker.new(seed)
	check(CaveMaker.spot_cache_used, "second build: read back")
	var a := _state(searched)
	var b := _state(remembered)
	for k in a:
		check_eq(var_to_str(b[k]), var_to_str(a[k]), "the same " + k)
	DirAccess.remove_absolute("%s/%s.bin" % [CaveMaker.SPOT_CACHE, key])
