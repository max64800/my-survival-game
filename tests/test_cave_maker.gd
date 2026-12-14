extends TestCase


func test_same_seed_same_cave() -> void:
	var a := CaveMaker.new(1234)
	var b := CaveMaker.new(1234)
	check_eq(a.rooms.size(), b.rooms.size(), "room count")
	check_eq(a.segments.size(), b.segments.size(), "tunnel count")
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 200:
		var p := Vector3(rng.randf_range(-200, 200), rng.randf_range(-64, 16), rng.randf_range(-200, 200))
		if a.sdf_at(p) != b.sdf_at(p):
			check(false, "sdf differs at %s" % p)
			return


func test_different_seed_different_cave() -> void:
	var a := CaveMaker.new(1)
	var b := CaveMaker.new(2)
	check(a.rooms[0].center != b.rooms[0].center, "seeds 1 and 2 should differ")


func test_three_big_caverns_far_apart() -> void:
	if CaveMaker.layout >= 2:
		return  # layout 1's own numbers (layout 2: tests/test_cave_layout2.gd)
	for s in [1, 2, 3, 77, 4242]:
		var c := CaveMaker.new(s)
		var big := c.rooms.filter(func(r): return r.big and r.biome == "mossy")
		big = big.filter(func(r): return not r.sealed)
		check_eq(big.size(), 3, "seed %d big cavern count" % s)
		if big.size() >= 2:
			check(big[0].center.distance_to(big[1].center) > 60.0, "seed %d caverns too close" % s)


func test_spawn_is_standing_on_rock() -> void:
	for s in [1, 2, 3, 77, 4242]:
		var c := CaveMaker.new(s)
		check(c.sdf_at(c.spawn_point) > 0.0, "seed %d: spawn should be in air" % s)
		check(c.sdf_at(c.spawn_point + Vector3.UP * 1.5) > 0.0, "seed %d: head room at spawn" % s)
		check(c.sdf_at(c.spawn_point + Vector3.DOWN * 2.0) < 0.0, "seed %d: rock under spawn" % s)


func test_room_centers_are_open_air() -> void:
	var c := CaveMaker.new(55)
	for room in c.rooms:
		# (layout 10+: a rock bridge may cross right through a cave's middle; that's planned, not a filled room)
		check(c.sdf_at(room.center) > 0.0 or c.on_bridge(room.center, 1.0), "room at %s should be air" % room.center)


func test_tunnels_join_every_room() -> void:
	# Walk the tunnel tubes as a graph: every room must touch the network.
	var c := CaveMaker.new(31)
	for room in c.rooms:
		if room.sealed or room.kind == "shrine":
			continue  # sealed places are reached by digging; shrines are alcoves on a tunnel
		var touched := false
		for s in c.segments:
			var m := CaveMaker.mouth(room)  # tunnels leave at floor height (F141)
			var cl: Vector3 = room.get("cliff", Vector3.INF)  # (layout 3: a tall cavern's tunnel can come in high, F231)
			if s.a.distance_to(m) < 1.0 or s.b.distance_to(m) < 1.0 or s.a.distance_to(cl) < 1.0 or s.b.distance_to(cl) < 1.0:
				touched = true
				break
		check(touched, "room at %s has no tunnel" % room.center)


func test_outside_box_is_border_rock() -> void:
	var c := CaveMaker.new(7)
	var h := int(CaveMaker.HALF_SIZE)  # (the biggest biome's: 200 m in layout 1, 400 m from layout 2)
	var hm := int(CaveMaker.BIOMES[0].half)  # (Mossy's own: 250 m from layout 20, F972)
	for p in [Vector3i(0, -70, 0), Vector3i(0, 20, 0), Vector3i(-h - 10, 0, -h - 10), Vector3i(int(CaveMaker.X_MAX) + 10, -20, 0),
			Vector3i(int(CaveMaker.BIOMES[1].cx), -20, h + 5), Vector3i(0, -20, hm + 5), Vector3i(-hm - 5, -20, 0)]:
		check(c.sdf_at(Vector3(p)) < 0.0, "%s should be solid" % p)
		check_eq(c.material_at(p), Mat.EDGE, "%s is the world's edge" % p)
	if not CaveMaker.has_zone2(CaveMaker.layout):
		return  # (F1152: zone 1 only from layout 27, so no slab or gates)
	# The slab between Mossy and Fungal is border rock, except the gate stubs.
	var gz: float = c.gates[0].pos.z
	var z := gz + 60.0 if absf(c.gates[1].pos.z - (gz + 60.0)) > 20.0 else gz - 60.0
	var sx := int(CaveMaker.SLAB_X)
	for x in [sx + 1, sx + 10, sx + 19]:
		var p := Vector3i(x, -20, int(z))
		check(c.sdf_at(Vector3(p)) < 0.0, "%s should be solid" % p)
		check_eq(c.material_at(p), Mat.BORDER, "%s is border rock" % p)


func test_two_biomes_joined_by_gates() -> void:
	if not CaveMaker.has_zone2(CaveMaker.layout):
		return  # (F1152: zone 1 only from layout 27: no Jungle, no gates)
	var c := CaveMaker.new(7)
	check_eq(c.gates.size(), 2, "two gates")
	var fungal := c.rooms.filter(func(r): return r.biome == "fungal")
	check(fungal.size() >= 12, "the Jungle has rooms")
	for r in fungal:
		check(r.center.x > CaveMaker.SLAB_X + CaveMaker.SLAB_W and r.center.x < CaveMaker.X_MAX, "jungle room inside its box")
	for g in c.gates:
		var p: Vector3 = g.pos
		check(c.sdf_at(p) < 0.0, "the plug is rock")
		check_eq(c.material_at(Vector3i(p.round())), Mat.BORDER, "the plug is border rock (copper pickaxe)")
		var floor_y: float = p.y - 1.0
		check(c.sdf_at(Vector3(p.x - 4.0, floor_y + 0.5, p.z)) > 0.0, "open tunnel on the Mossy side of the plug")
		check(c.sdf_at(Vector3(p.x + 4.0, floor_y + 0.5, p.z)) > 0.0, "open tunnel on the Jungle side of the plug")
	check_eq(c.material_at(Vector3i(c.rooms[0].center.round()) + Vector3i(0, -40, 0)) in [Mat.STONE, Mat.COPPER, Mat.TIN, Mat.DIRT, Mat.CLAY, Mat.MOSS], true, "Mossy rock under the start")


## F115: the Copper Deeps (far from the start, low down) are rich in copper. F1141 (owner, Dec 4: copper never
## seen, lots of tin): the rest of Mossy Hollows has small copper patches too, more than tin, kept out of built places.
func test_copper_in_the_deeps_and_in_ordinary_walls() -> void:
	for sd in [8, 42, 1234]:
		var c := CaveMaker.new(sd)
		check_eq(c.deeps.size(), CaveMaker.DEEPS_COUNT, "seed %d: two Copper Deeps" % sd)
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var outside := 0
		var tin := 0
		var near_built := 0
		for i in 6000:
			var p := Vector3i(rng.randi_range(-190, -10), rng.randi_range(-60, 10), rng.randi_range(-190, 190))
			if not c.in_deeps(Vector3(p)) and c._is_ore(p):
				outside += 1
				if c.is_reserved(Vector3(p), 0.0):
					near_built += 1
			elif c._is_tin(p):
				tin += 1
		var cu_frac := outside / 6000.0
		check(cu_frac > 0.004 and cu_frac < 0.03, "seed %d: a little copper outside the Deeps too (%.4f)" % [sd, cu_frac])
		check(outside > tin, "seed %d: more copper than tin (%d vs %d)" % [sd, outside, tin])
		check_eq(near_built, 0, "seed %d: no copper inside built places" % sd)
		var inside := 0
		var tries := 0
		for d in c.deeps:
			for i in 1500:
				var p := Vector3i((d.center + Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * d.reach).round())
				if c.in_deeps(Vector3(p)):
					tries += 1
					if c._is_ore(p):
						inside += 1
		var frac := float(inside) / maxf(tries, 1)
		check(frac > 0.02, "seed %d: the Deeps are rich in copper (%.3f)" % [sd, frac])
		var far := 0.0
		for d in c.deeps:
			far = maxf(far, Vector2(d.center.x - c.spawn_point.x, d.center.z - c.spawn_point.z).length())
		check(far > 40.0, "seed %d: the Deeps are far from the start (%.0f m)" % [sd, far])


func test_ruin_floors_reuse_only_identical_probes() -> void:
	var previous := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY)
	var c := CaveMaker.new(42)
	var floors := CaveMaker.RuinFloors.new(c)
	var origin: Vector3 = c.rooms[0].center
	for offset: float in [0.0, 0.25, -8.0, 0.0]:
		var p := origin + Vector3.UP * offset
		var mid := c.find_floor(p.x, p.z, p.y)
		check_eq(floors.center(p), mid, "same starting height for the center")
		for x: float in [-12.0, -2.0, 0.0, 2.0, 12.0, -2.0]:
			var w := origin + Vector3.RIGHT * x
			var q := Vector3(w.x, mid.y + 4.0, w.z)
			while q.y > mid.y - 3.25 and c.sdf_at(q) > 0.0:
				q.y -= 0.75
			if q.y > mid.y - 3.25:
				while c.sdf_at(q + Vector3.UP * 0.25) <= 0.0 and q.y < mid.y + 4.0:
					q.y += 0.25
			check_eq(floors.edge(w, mid.y), q, "match the original floor search at %s" % w)
	check_eq(floors._centers.size(), 3, "reuse one repeated center")
	check_eq(CaveMaker.RuinFloors.new(c)._edges.size(), 0, "another room starts fresh")
	CaveMaker.use_layout(previous)


func test_zone1_border_and_hidden_caves_match_full_search() -> void:
	var previous := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.LAYOUT_LATEST)
	var c := CaveMaker.new(7)
	var half := CaveMaker.half_of("mossy")
	CaveMaker.use_layout(previous)
	check(not c.secrets.is_empty(), "sample actual hidden caves")
	for x in [-half - 1, -half, 0.0, half, half + 1]:
		for y in [-65, -64, -32, 16, 17]:
			for z in [-half, 0.5, half + 3]:
				var p := Vector3(x, y, z)
				var expected := minf(minf(half - absf(p.x), half - absf(p.z)), minf(p.y - CaveMaker.Y_MIN, CaveMaker.Y_MAX - p.y))
				check_eq(c._region_dist(p), expected, "world limit at %s" % p)
	for sc in c.secrets:
		var lo: Vector3 = sc.lo
		var hi: Vector3 = sc.hi
		for p: Vector3 in [lo, hi, sc.ta, sc.tb, sc.room_a, sc.room_b, sc.plug_c, lo - Vector3.ONE, hi + Vector3.ONE]:
			var key := Vector3i((p / CaveMaker.GRID).floor())
			for base in [-4.0, 3.0]:
				var value: float = base
				for other in c.secrets:
					var a: Vector3 = other.lo
					var b: Vector3 = other.hi
					if p.x >= a.x and p.y >= a.y and p.z >= a.z and p.x <= b.x and p.y <= b.y and p.z <= b.z:
						value = SecretCaves.shape(other, p, value)
				check_eq(c._with_secrets(p, base, key), value, "hidden cave at %s" % p)


func test_dungeon_grid_matches_the_full_dungeon_search() -> void:
	var previous_layout := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY)
	var c := CaveMaker.new(42)
	CaveMaker.use_layout(previous_layout)
	var map: Dictionary = DungeonMap.MAPS[0]
	# Include rotated bounds, negative coordinates and cells shared with the original dungeon.
	c._add_dungeon(DungeonMap.place(map, Vector3(-16, -16, -16), 1, 4.0))
	var checked_inside := 0
	for d: Dictionary in c.dungeons:
		var lo: Vector3 = d.wlo
		var hi: Vector3 = d.whi
		for x in range(floori(lo.x) - 1, ceili(hi.x) + 2, 3):
			for y in range(floori(lo.y) - 1, ceili(hi.y) + 2, 3):
				for z in range(floori(lo.z) - 1, ceili(hi.z) + 2, 3):
					var p := Vector3(x, y, z)
					var expected := -1e9
					for other: Dictionary in c.dungeons:
						expected = maxf(expected, DungeonMap.sdf(other, p))
					if expected > 0.0:
						checked_inside += 1
					check_eq(c._dungeon_sdf(p, Vector3i((p / CaveMaker.GRID).floor())), expected, "dungeon field at %s" % p)
	check(checked_inside > 0, "sampled dungeon air")


func test_generated_block_matches_queries() -> void:
	var c := CaveMaker.new(99)
	var room: Dictionary = c.rooms[0]
	# Pick a block that contains the cavern floor.
	var origin := Vector3i(floori(room.center.x / 16) * 16, floori((room.center.y - room.radii.y * 0.55) / 16) * 16, floori(room.center.z / 16) * 16)
	var buf := VoxelBuffer.new()
	buf.create(16, 16, 16)
	buf.set_channel_depth(VoxelBuffer.CHANNEL_INDICES, VoxelBuffer.DEPTH_8_BIT)
	c.generate_block(buf, origin)
	var air := 0
	var solid := 0
	for z in range(0, 16, 3):
		for x in range(0, 16, 3):
			for y in range(0, 16, 3):
				var p := origin + Vector3i(x, y, z)
				var want := c.sdf_at(Vector3(p))
				var got := buf.get_voxel_f(x, y, z, VoxelBuffer.CHANNEL_SDF)
				# Chunky rock (F109): the terrain stores "rock or air" with a fixed random strength.
				if CaveMaker.rock_style == "blocks":
					check_near(got, c.block_value(c._smooth_at(Vector3(p)), p, c._smooth_at(Vector3(p + Vector3i.UP))), 0.03, "block value at %s (the terrain stores it a little rounded)" % p)
				elif c.made_layout < 2 or (want > -3.0 and want <= 0.0):
					# (layout 2 blends the depth deep in rock and out in the air: only rock near a wall needs it exact)
					check_near(got, clampf(want, -500, 500), 0.05, "sdf at %s" % p)
				check(signf(got) == signf(want) or absf(want) < 0.02, "rock/air at %s agrees with the query" % p)  # (right at the surface the stored value is rounded)
				if want > 0:
					air += 1
				else:
					solid += 1
					check_eq(buf.get_voxel(x, y, z, VoxelBuffer.CHANNEL_INDICES), c.material_at(p), "material at %s" % p)
	check(air > 0 and solid > 0, "test block should contain both air and rock (air %d, rock %d)" % [air, solid])


func test_solid_block_fast_path() -> void:
	var c := CaveMaker.new(5)
	# Deep corner, far from caves but inside the box.
	var origin := Vector3i(176, -64, 176)
	var buf := VoxelBuffer.new()
	buf.create(16, 16, 16)
	buf.set_channel_depth(VoxelBuffer.CHANNEL_INDICES, VoxelBuffer.DEPTH_8_BIT)
	c.generate_block(buf, origin)
	check(buf.get_voxel_f(8, 8, 8, VoxelBuffer.CHANNEL_SDF) < 0.0, "deep block should be rock")


func test_generation_speed() -> void:
	if CaveMaker.layout >= 2:
		return  # layout 1's own numbers (layout 2: tests/test_cave_layout2.gd)
	var c := CaveMaker.new(99)
	var room: Dictionary = c.rooms[0]
	var origin := Vector3i(floori(room.center.x / 16) * 16, floori(room.center.y / 16) * 16, floori(room.center.z / 16) * 16)
	var buf := VoxelBuffer.new()
	buf.create(16, 16, 16)
	buf.set_channel_depth(VoxelBuffer.CHANNEL_INDICES, VoxelBuffer.DEPTH_8_BIT)
	var t := Time.get_ticks_usec()
	for i in 5:
		c.generate_block(buf, origin + Vector3i(16 * i, 0, 0))
	var ms := (Time.get_ticks_usec() - t) / 5000.0
	print("        (cave block takes %.1f ms)" % ms)
	check(ms < 150.0, "a cave block should generate in under 150 ms (took %.1f)" % ms)


func test_there_is_clay_for_a_smelter() -> void:
	# The smelter needs 15 clay, so every cave must have clay near its open spaces.
	for s in [1, 42, 99]:
		var c := CaveMaker.new(s)
		var clay := 0
		for room in c.rooms:
			for i in 400:
				var a := float(i) * 0.37
				var p := Vector3i((room.center + Vector3(cos(a) * room.radii.x, -room.radii.y * 0.6 - (i % 4), sin(a) * room.radii.z) * (0.3 + 0.7 * fmod(i * 0.618, 1.0))).round())
				if c.sdf_at(Vector3(p)) < 0.0 and c.material_at(p) == Mat.CLAY:
					clay += 1
		check(clay >= 15, "seed %d: clay voxels near rooms (found %d)" % [s, clay])



func test_special_places_are_planned() -> void:
	for s in [1, 42, 99]:
		var c := CaveMaker.new(s)
		check(c.pois_of("ruin").size() >= 2, "seed %d: ruins" % s)
		check(c.pois_of("shrine").size() >= 3, "seed %d: rune shrines (%d)" % [s, c.pois_of("shrine").size()])
		check(c.pois_of("geode").size() >= 2, "seed %d: crystal geodes (%d)" % [s, c.pois_of("geode").size()])
		check_eq(c.pois_of("great_hall").size(), 1, "seed %d: the Great Hall" % s)
		# The bosses were taken out (owner, Nov 19): no lair, no boss caverns, no wall markings.
		for t in ["lair", "marking", "nest_cavern", "silver_vault", "brood_hollow", "lantern_grove"]:
			check(c.pois_of(t).is_empty(), "seed %d: no %s any more" % [s, t])
		for room in c.rooms:
			if room.kind == "hollow":  # where the lair was: sealed and empty (old saves' caves stay the same)
				check(room.sealed, "seed %d: the old lair hollow is sealed" % s)


## F141: tunnels leave a room at floor height, not high up in its walls.
func test_tunnel_mouths_are_at_floor_height() -> void:
	var c := CaveMaker.new(31)
	for room in c.rooms:
		if room.sealed:
			continue
		var floor_y: float = room.center.y - room.radii.y * 0.55
		check(CaveMaker.mouth(room).y - floor_y <= 2.0, "a tunnel mouth at most 2 m above the floor (room at %s)" % room.center)


## F109: chunky rock. The terrain stores only "rock" or "air" at each 1 m point, with a random strength
## between BLOCK_MIN and 1 that never changes; sdf_at follows the same blocks near walls.
func test_rock_is_chunky_blocks() -> void:
	var style := CaveMaker.rock_style
	CaveMaker.rock_style = "blocks"
	var c := CaveMaker.new(42)
	var room: Dictionary = c.rooms[0]
	var strengths := {}
	for i in 200:
		var g := Vector3i((room.center + Vector3(randf_range(-8, 8), randf_range(-6, 6), randf_range(-8, 8))).round())
		var up := c._smooth_at(Vector3(g + Vector3i.UP))
		var v := c.block_value(c._smooth_at(Vector3(g)), g, up)
		check(absf(v) >= CaveMaker.BLOCK_MIN - 0.001 and absf(v) <= 1.001, "a block point is plain rock or air (%.2f)" % v)
		check_near(c.block_value(c._smooth_at(Vector3(g)), g, up), v, 0.0001, "the same point always gets the same strength")
		strengths[snappedf(absf(v), 0.05)] = true
	check(strengths.size() > 4, "blocks are lopsided: different strengths (%d kinds)" % strengths.size())
	# Exactly at a grid point, sdf_at gives the stored block value (so things sit on the real surface).
	var g0 := Vector3i(room.center.round())
	while absf(c._smooth_at(Vector3(g0))) > CaveMaker.NEAR_BLOCKS and g0.y > room.center.y - 30:
		g0.y -= 1  # walk down to the floor: near a wall
	CaveMaker.rock_style = style  # (checked below with blocks on; put the style back after)
	CaveMaker.rock_style = "blocks"
	check_near(c.sdf_at(Vector3(g0)), CaveMaker.BLEND_SAFE * c.block_value(c._smooth_at(Vector3(g0)), g0, c._smooth_at(Vector3(g0 + Vector3i.UP))), 0.0001, "near a wall, sdf_at matches the blocks at grid points")
	CaveMaker.rock_style = style


## F1141: walk out from the middle of the caves nearest the start to their walls, and count what you'd see there:
## most of them show copper, and in all of them together there's more copper than tin.
func test_copper_on_the_walls_near_the_start() -> void:
	for sd in [42, 8]:
		var c := CaveMaker.new(sd)
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var near := []
		for i in c.rooms.size():
			var rm: Dictionary = c.rooms[i]
			if rm.get("biome", "mossy") != "mossy" or rm.get("place", "") == "start" or c.sdf_at(rm.center) <= 0.0:
				continue
			near.append([Vector2(rm.center.x - c.spawn_point.x, rm.center.z - c.spawn_point.z).length(), i])
		near.sort_custom(func(a, b): return a[0] < b[0])
		var with_cu := 0
		var cu := 0
		var tin := 0
		for k in mini(6, near.size()):
			var rm: Dictionary = c.rooms[near[k][1]]
			var here := 0
			for j in 400:
				var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), rng.randf_range(-1, 1)).normalized()
				var p: Vector3 = rm.center
				for s in 120:
					p += dir * 0.5
					if c.sdf_at(p) < 0.0:
						var m := c.material_at(Vector3i((p + dir * 0.4).floor()))
						if m == Mat.COPPER:
							here += 1
						elif m == Mat.TIN:
							tin += 1
						break
			cu += here
			if here > 0:
				with_cu += 1
		check(with_cu >= 4, "seed %d: copper on the walls of %d of the 6 caves nearest the start" % [sd, with_cu])
		check(cu > tin, "seed %d: more copper than tin there (%d vs %d)" % [sd, cu, tin])


## F697: tin ore = grey-silver specks in ordinary Mossy walls all over Zone 1 (not one special area), a little rare;
## none in the Jungle; never where copper is.
func test_tin_in_mossy_walls() -> void:
	for sd in [8, 42]:
		var c := CaveMaker.new(sd)
		var rng := RandomNumberGenerator.new()
		rng.seed = sd
		var tin := 0
		var regions := {}
		for i in 6000:
			var p := Vector3i(rng.randi_range(-190, -10), rng.randi_range(-60, 10), rng.randi_range(-190, 190))
			if c._is_tin(p):
				tin += 1
				regions[Vector2i(p.x / 60, p.z / 60)] = true
				check(not c._is_ore(p) or c.material_at(p) != Mat.TIN, "seed %d: copper wins where both are" % sd)
		var frac := tin / 6000.0
		check(frac > 0.002 and frac < 0.03, "seed %d: tin is a little rare (%.4f)" % [sd, frac])
		check(regions.size() >= 4, "seed %d: tin all around, not in one spot (%d areas)" % [sd, regions.size()])
		var jungle := 0
		for i in 2000:
			var p := Vector3i(int(CaveMaker.SLAB_X + CaveMaker.SLAB_W) + rng.randi_range(1, 180), rng.randi_range(-60, 10), rng.randi_range(-190, 190))
			if c._is_tin(p):
				jungle += 1
		check_eq(jungle, 0, "seed %d: no tin in the Fungal Jungle" % sd)


## F697: tin drops Tin Ore and needs a Copper Pickaxe (the Fang Pickaxe isn't enough).
func test_tin_needs_the_copper_pickaxe() -> void:
	check_eq(Mat.DROP_ITEM[Mat.TIN], "tin_ore", "tin drops Tin Ore")
	check(Mat.is_ore(Mat.TIN), "tin counts as ore (always gives one, Ore Smasher)")
	check_eq(GameAuthority.ore_needs(Mat.TIN, "pickaxe_stone"), "pickaxe_copper", "stone bounces off and shows what you need")
	check(GameAuthority.ore_too_hard(Mat.TIN, "pickaxe_fang") != "", "so does the Fang Pickaxe")
	check(GameAuthority.ore_too_hard(Mat.TIN, "") != "", "and bare hands")
	check_eq(GameAuthority.ore_too_hard(Mat.TIN, "pickaxe_copper"), "", "the Copper Pickaxe mines it")
	check(Mat.hits_needed(Mat.TIN, 13, 1) > 0, "and it takes a few swings")
	check(Items.icon("tin_ore") != null, "Tin Ore has its picture")
