extends TestCase


func test_floors_cover_the_biome() -> void:
	check_eq(MapData.floor_count(), 4, "80 m tall biome = 4 floors of 20 m")
	check_eq(MapData.floor_of(CaveMaker.Y_MIN + 1), 0, "bottom floor")
	check_eq(MapData.floor_of(CaveMaker.Y_MAX - 1), 3, "top floor")


func test_reveal_draws_open_and_rock() -> void:
	var m := MapData.new()
	# Pretend world: open air where x < 0, rock where x >= 0.
	var sdf := func(p: Vector3) -> float: return 1.0 if p.x < 0.0 else -1.0
	var at := Vector3(0, -30, 0)
	m.reveal(at, sdf)
	var f := MapData.floor_of(at.y)
	var img: Image = m.floors_at(at)[f]
	var c := m.to_pixel(at)
	check(_same(img.get_pixel(c.x - 6, c.y), MapData.OPEN), "left side drawn as open")
	check(_same(img.get_pixel(c.x + 6, c.y), MapData.ROCK), "right side drawn as rock")
	check_eq(img.get_pixel(c.x + 40, c.y).a, 0.0, "far away still unseen")
	check(m.seen_fraction(f) > 0.0, "something seen on this floor")
	check_eq(m.seen_fraction((f + 1) % 4), 0.0, "other floors untouched")


func test_each_biome_has_its_own_pages() -> void:
	var m := MapData.new()
	var sdf := func(_p: Vector3) -> float: return 1.0
	var jungle := Vector3(CaveMaker.BIOMES[1].cx, -30, 0)  # (420 m in layout 1, 820 m in layout 2)
	m.reveal(jungle, sdf)
	var f := MapData.floor_of(jungle.y)
	check(m.seen_fraction(f, "fungal") > 0.0, "the Jungle page got drawn")
	check_eq(m.seen_fraction(f, "mossy"), 0.0, "the Mossy page didn't")
	var mid := int(CaveMaker.BIOMES[1].half)  # (the Jungle's own page: from layout 20 bigger than Mossy's)
	check_eq(m.to_pixel(jungle), Vector2i(mid, mid), "the Jungle's middle is the middle of its page")
	var back := MapData.new()
	back.load_data(m.to_data())
	check(back.seen_fraction(f, "fungal") > 0.0, "jungle pages are saved and loaded")


func test_climbing_leaves_markers() -> void:
	var m := MapData.new()
	var sdf := func(_p: Vector3) -> float: return 1.0
	m.reveal(Vector3(10, -50, 10), sdf)
	m.reveal(Vector3(12, -30, 10), sdf)
	check_eq(m.markers.size(), 2, "a ▲ on the floor you left and a ▼ on the new one")
	check(m.markers[0].up, "climbed up")


## Colors are stored with 8 bits, so compare with a little room.
func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.01 and absf(a.g - b.g) < 0.01 and absf(a.b - b.b) < 0.01 and absf(a.a - b.a) < 0.01


## F1127: an old save (only the Mossy "pages" list, no Jungle pages, old ▲/▼ marks) still loads into the new map.
func test_old_save_still_loads() -> void:
	var m := MapData.new()
	var sdf := func(_p: Vector3) -> float: return 1.0
	m.reveal(Vector3(10, -50, 10), sdf)
	m.reveal(Vector3(12, -30, 10), sdf)
	var old := m.to_data()
	for k in old.keys():
		if String(k).begins_with("pages_"):
			old.erase(k)  # (saves from before the Jungle had no Jungle pages)
	var back := MapData.new()
	back.load_data(old)
	check(back.seen_fraction(MapData.floor_of(-30.0)) > 0.0, "the Mossy page came back")
	check_eq(back.seen_fraction(MapData.floor_of(-30.0), "fungal"), 0.0, "the Jungle page starts empty")
	check_eq(back.markers.size(), 2, "the climb marks came back")
	var v := MapView.new()
	v.size = Vector2(640, 540)
	v.show_map(back, "mossy", Vector3(12, -30, 10), 0.0)
	check_eq(v.focus, MapData.floor_of(-30.0), "the map opens on the depth you stand on")
	v.free()


## F1127: scroll zoom stays between "whole page" and close-up; dragging never loses the page.
func test_zoom_and_drag_limits() -> void:
	var m := MapData.new()
	var v := MapView.new()
	v.size = Vector2(640, 540)
	v.show_map(m, "mossy", Vector3(0, -30, 0), 0.0)
	var page := v.page_m()
	check(absf(v.center.x - page * 0.5) < 1.5, "opens centred on you")
	for i in 60:
		v.zoom_at(MapView.ZOOM_STEP, Vector2(100, 100))
	check_eq(v.zoom, MapView.ZOOM_MAX, "can't zoom in past the close-up")
	for i in 60:
		v.zoom_at(1.0 / MapView.ZOOM_STEP, Vector2(320, 270))
	check(page * v.zoom <= 540.0 + 0.1, "zoomed all the way out, the whole page fits")
	check(page * v.zoom >= 540.0 * MapView.MIN_FILL - 0.1, "but it doesn't shrink to a dot")
	v.zoom = 4.0
	v.center = Vector2(page * 0.5, page * 0.5)
	var spot := v.to_page(Vector2(100, 400))
	v.zoom_at(MapView.ZOOM_STEP, Vector2(100, 400))
	check(v.to_page(Vector2(100, 400)).distance_to(spot) < 0.01, "zoom keeps the spot under the mouse still")
	v.pan_by(Vector2(100000, -100000))
	check_eq(v.center, Vector2(0, page), "dragging stops at the page's edge")
	check(v.to_view(v.to_page(Vector2(50, 60))).is_equal_approx(Vector2(50, 60)), "view <-> page round trip")
	v.free()


## F1127: the map knows what you have drawn in (F1167, Dec 5: the ladder arrows are gone, no automatic marks).
func test_ladders_show_once_seen() -> void:
	var m := MapData.new()
	var v := MapView.new()
	v.size = Vector2(640, 540)
	v.show_map(m, "mossy", Vector3(0, -30, 0), 0.0)
	check(not v.seen(Vector3(5, -30, 5), MapData.floor_of(-30.0)), "nothing seen yet")
	m.reveal(Vector3(5, -30, 5), func(_p: Vector3) -> float: return 1.0)
	check(v.seen(Vector3(5, -30, 5), MapData.floor_of(-30.0)), "seen after walking there")
	check(not v.seen(Vector3(5, -30, 5), MapData.floor_of(-30.0) + 1), "another depth's page is not")
	v.free()
