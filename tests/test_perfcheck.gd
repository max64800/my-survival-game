extends TestCase
## F337 (Nov 26): the speed check reports more than the average: the median frame, the 1% low and the worst frame,
## and it can stand in a dungeon room.

const PerfCheck := preload("res://src/debug/perfcheck.gd")


func test_frame_stats_find_the_stutter() -> void:
	var t := PackedFloat32Array()
	for i in 99:
		t.append(10.0)  # 99 smooth frames (100 fps)...
	t.append(50.0)  # ...and one hitch
	var s: Dictionary = PerfCheck.frame_stats(t)
	check(is_equal_approx(s.median, 10.0), "median frame is the usual one (%s)" % s.median)
	check(is_equal_approx(s.worst, 50.0), "worst frame is the hitch (%s)" % s.worst)
	check(is_equal_approx(s.low1, 20.0), "1%% low = the slowest 1 in 100 frames as fps (%s)" % s.low1)
	check_eq(PerfCheck.frame_stats(PackedFloat32Array()).worst, 0.0, "no frames: no crash")


func test_dungeon_spot_is_inside_its_first_room() -> void:
	var map: Dictionary = DungeonMap.MAPS[0]
	var d := DungeonMap.place(map, Vector3(40, -30, 12), 1, 4.0)
	var spot := PerfCheck.dungeon_room_spot(d)
	var first := ""
	for s in map.spaces:
		if String(s[0]) != "entry":
			first = String(s[0])
			break
	check_eq(DungeonMap.space_at(d, spot), first, "the robot stands in the first room past the way in")
	check(DungeonMap.sdf(d, spot) > 0.0, "in the room's air, not in rock")


func test_lantern_shadow_is_two_sided_except_on_ultra() -> void:
	var was := GraphicsSettings.preset
	for p in ["potato", "low", "medium", "high"]:
		GraphicsSettings.preset = p
		check_eq(GraphicsSettings.lantern_shadow_mode(), OmniLight3D.SHADOW_DUAL_PARABOLOID, "%s: the cheap 2-sided shadow" % p)
	GraphicsSettings.preset = "ultra"
	check_eq(GraphicsSettings.lantern_shadow_mode(), OmniLight3D.SHADOW_CUBE, "ultra keeps the 6-sided cube")
	GraphicsSettings.preset = was


## F777 (Nov 29): every building piece is its own solid body, and so is every glowing crystal. A 4,904-piece base in
## the seed-42 world made 10,991 solid things, but Jolt allowed only 10,240: ~750 pieces or crystals got no body
## (fall through a floor, walk through a wall). The limit must hold the world's own (~6,000, mostly crystals) plus
## five such big bases.
const WORLD_OWN_BODIES := 6100  ## measured Nov 29 (seed 42, layout 20): crystals 5,274, dungeons 304, places 240, ...


func test_physics_has_room_for_big_bases() -> void:
	var pieces := 0
	for e in PerfCheck.BIG_BASE:
		pieces += BlueprintLibrary.make(e[0]).world_pieces(Vector3.ZERO, 0).size()
	check(pieces > 3000, "the big test base is big (%d pieces)" % pieces)
	var limit: int = ProjectSettings.get_setting("physics/jolt_physics_3d/limits/max_bodies", 10240)
	check(limit >= WORLD_OWN_BODIES + 5 * pieces, "the physics limit (%d) holds the world's own solid things and five big bases (%d)" % [limit, WORLD_OWN_BODIES + 5 * pieces])
