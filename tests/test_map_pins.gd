extends TestCase
## F1167-F1170 (owner, Dec 5): the group's own map markers, no automatic marks, the 12 + 12 header, the arrow's way,
## and flying drawing in the whole map.


func test_markers_add_rename_delete() -> void:
	var st := {}
	var a := MapPins.add(st, Vector3(1, -30, 2), "  Iron\nhere ")
	var b := MapPins.add(st, Vector3(5, -30, 5), "")
	check(a >= 0 and b > a, "two markers get their own ids")
	check_eq(String(MapPins.list(st)[0].name), "Iron here", "the name is tidied")
	check_eq(String(MapPins.list(st)[1].name), MapPins.DEFAULT_NAME, "an empty name becomes 'Marker'")
	check(MapPins.rename(st, b, "x".repeat(60)), "rename works")
	check_eq(String(MapPins.list(st)[1].name).length(), MapPins.MAX_NAME, "names are cut to the longest allowed")
	check(MapPins.remove(st, a), "delete works")
	check_eq(MapPins.list(st).size(), 1, "one marker left")
	check(not MapPins.remove(st, a), "deleting it twice does nothing")
	check(MapPins.add(st, Vector3(INF, 0, 0), "bad") < 0, "a broken spot is refused")
	for i in MapPins.MAX_PINS:
		MapPins.add(st, Vector3.ZERO, "m")
	check_eq(MapPins.list(st).size(), MapPins.MAX_PINS, "no more than the most markers")


func test_host_shares_markers_in_world_state() -> void:
	var auth := GameAuthority.instance
	if auth == null:
		return  # (only when the test run has a game)
	var before := MapPins.list(auth.world_state).size()
	check(auth.request_pin(-1, Vector3(3, -30, 3), "Camp", false), "the host places a marker")
	check_eq(MapPins.list(auth.world_state).size(), before + 1, "it is in the world state (shared and saved)")
	var id := int(MapPins.list(auth.world_state)[-1].id)
	check(auth.request_pin(id, Vector3.ZERO, "", true), "and deletes it")


func test_arrow_points_where_you_look() -> void:
	var c := Vector2(100, 100)
	var north := MapView.player_triangle(c, 0.0)
	check(north[0].y < c.y - 10.0 and absf(north[0].x - c.x) < 0.01, "looking north (-z): the tip points up the page")
	var west := MapView.player_triangle(c, PI * 0.5)
	check(west[0].x < c.x - 10.0, "turned left a quarter (west, -x): the tip points left")
	# the same way the compass counts: a spot straight ahead has bearing == yaw
	var yaw := 1.0
	var ahead := Vector3(-sin(yaw), 0.0, -cos(yaw)) * 10.0
	check(absf(Compass.bearing(Vector3.ZERO, ahead) - yaw) < 0.001, "map arrow and compass agree")


func test_no_automatic_places_unless_flying() -> void:
	var v := MapView.new()
	v.data = MapData.new()
	for f in MapData.floor_count():
		check_eq(v.places_seen(f).size(), 0, "no ruins/dungeons drawn on the map by themselves (depth %d)" % f)
	v.free()


func test_header_has_12_dungeons_and_12_ruins() -> void:
	var p := MapPanel.new()
	check(p.slots_of("dungeon").size() >= MapPanel.SLOTS, "at least 12 dungeon slots")
	check(p.slots_of("ruin").size() >= MapPanel.SLOTS, "at least 12 ruin slots")
	check_eq(DungeonList.LIST.size(), 12, "zone 1 has 12 dungeons")
	p.view.free()  # (not on screen yet, so not its child)
	p.free()


func test_flying_draws_the_whole_map() -> void:
	var m := MapData.new()
	var sdf := func(p: Vector3) -> float: return 1.0 if p.x < 0.0 else -1.0
	var at := Vector3(0, -30, 0)
	var safety := 0
	while m.fill_full(at, sdf, 50.0) and safety < 500:
		safety += 1
	check(m.full_done("mossy"), "the whole biome got drawn in")
	var size := MapData.page_size("mossy")
	for f in MapData.floor_count():
		var img: Image = m.full_pages["mossy"][f]
		check(img.get_pixel(4, size / 2).a > 0.0, "far corner drawn on depth %d" % f)
		var c: Color = img.get_pixel(size / 2 + 20, 10)
		check(absf(c.r - MapData.ROCK.r) + absf(c.g - MapData.ROCK.g) < 0.02, "rock where the plan says rock (depth %d)" % f)
	check_eq(m.seen_fraction(MapData.floor_of(at.y)), 0.0, "your own explored map is untouched (never saved)")
	check(not m.to_data().has("full_pages"), "flying's map isn't saved")
