extends TestCase
## F796: the dev menu's teleport list holds the start, your bed and every place the world grew.


func test_teleport_list_has_every_place() -> void:
	var maker := CaveMaker.new()
	maker.spawn_point = Vector3(1, 2, 3)
	maker.manor_spot = {room = 0, pos = Vector3(40, 0, 5), turn = 0.0}
	var at := DevMenu.places(maker, Vector3(7, 0, 7))
	check_eq(at.get("Start"), Vector3(1, 2, 3), "the start")
	check_eq(at.get("Your bed"), Vector3(7, 0, 7), "your bed")
	check_eq(at.get("Manor"), Vector3(40, 0, 5), "a place the world grew")
	maker.outpost_spot = {}
	check(not DevMenu.places(maker).has("Outpost"), "a place this world didn't grow is left out")
	check(not DevMenu.places(maker).has("Your bed"), "no bed yet: no bed button")
