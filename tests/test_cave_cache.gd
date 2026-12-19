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


## Everything a cave planned, as text (objects such as the noise are left out: they are remade the same way).
func _all(m: CaveMaker) -> Dictionary:
	var out := {}
	for pr in m.get_property_list():
		if pr.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and pr.type != TYPE_OBJECT and pr.name != "_tick_ms":
			out[pr.name] = var_to_str(m.get(pr.name)).md5_text()
	return out


## F1320: a world that remembers which variant (F1177) it ended up with lays out only that one, and comes out the same.
func test_a_remembered_variant_makes_the_same_world() -> void:
	var seed := 42  # (its own caves miss a dungeon, so it is laid out again)
	var mem := CaveMaker.new(seed)._variant_memory(3, 12)
	check(mem != "", "the code can be read here, so the variant is remembered")
	# Simulate an interrupted write. It must behave like a cache miss.
	var interrupted := FileAccess.open(mem, FileAccess.WRITE)
	interrupted.close()
	var t0 := Time.get_ticks_msec()
	var searched := CaveMaker.new(seed)
	var slow := Time.get_ticks_msec() - t0
	check_eq(searched.dungeons.size(), DungeonMap.MAPS.size(), "all dungeons after a partial cache write")
	check(searched.variant > 0, "seed 42 needs a variant (got %d)" % searched.variant)
	check(FileAccess.file_exists(mem), "the variant was written down")
	t0 = Time.get_ticks_msec()
	var remembered := CaveMaker.new(seed)
	print("variant %d: searched %d ms, remembered %d ms" % [remembered.variant, slow, Time.get_ticks_msec() - t0])
	var a := _all(searched)
	var b := _all(remembered)
	var differ := []
	for k in a:
		if a[k] != b.get(k):
			differ.append(k)
	check_eq(differ, [], "every planned thing is the same")


func test_partial_variant_file_cannot_skip_dungeon_search() -> void:
	var path := "user://variant_recovery_test.txt"
	for raw in ["", "?", "-1", "13", "1.5", "1x", "00"]:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(raw)
		file.close()
		check_eq(CaveMaker._read_variant(path), -1, "invalid cache must trigger a search: " + raw)
	for choice in [0, 1, CaveMaker.MAX_VARIANTS]:
		CaveMaker._store_variant(path, choice)
		check_eq(CaveMaker._read_variant(path), choice, "remember the selected layout, including zero")
	DirAccess.remove_absolute(path)
