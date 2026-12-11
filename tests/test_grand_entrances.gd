extends TestCase
## F1314 (owner, Dec 10): every dungeon gets a grander front that grows with its size: a wooden mine frame (6 m) on the
## four small ones, a carved stone arch (9 m) on the five medium ones (brick 12 m: Cinderhold, Ember Deep, Hammer
## Works). The front and its twist props stand in the map's `porch` hole, and the cave floor round them stays clear of
## everything the world grows (placement rule: CaveMaker.door_clear grows with the porch).

const FRONTS := {"mossgate": "wood", "lampwick": "wood", "pell": "wood", "mossprop": "wood",
	"hald": "stone", "barrows": "stone", "brassgate": "stone", "shieldbearers": "stone", "orrin": "stone",
	"cinderhold": "brick", "emberdeep": "brick", "hammerfall": "brick"}
const PORCH := {"wood": Vector2(6, 4.6), "stone": Vector2(9, 6), "brick": Vector2(12, 8)}


func _map(id: String) -> Dictionary:
	for m in DungeonMap.MAPS:
		if m.id == id:
			return m
	return {}


func test_every_front_stands_in_its_porch_and_keeps_the_floor_clear() -> void:
	for id in FRONTS:
		var kind: String = FRONTS[id]
		var map := _map(id)
		check_eq(map.get("porch"), PORCH[kind], "%s has a %s-size porch" % [id, kind])
		var plan := DungeonBuild.load_plan(id)
		var door := Vector2(map.mouth.x, map.mouth.y + DungeonMap.FACE)
		var frame := "dungeon/entrance_%s_grand.glb" % kind
		var found := false
		# The shortest way in (FACE + 5 m) puts the kept-clear circle closest to the door: the worst case for the far props.
		var clear_mid := Vector2(map.mouth.x, map.mouth.y + DungeonMap.FACE + 5.0 + 1.0)
		var r := CaveMaker.door_clear(map)
		for p in plan.props:
			var at := Vector2(p.pos[0], p.pos[2])
			if p.model == frame:
				found = found or at.distance_to(door) < 0.05
			if at.y < door.y - 0.5:
				continue  # inside the dungeon
			check(absf(at.x - door.x) <= map.porch.x * 0.5, "%s: %s stands inside the porch (x %.1f)" % [id, p.model, at.x])
			if p.pos[1] < 0.3:  # (a hung lantern or sign is over your head, like decor.py's rule)
				check(at.distance_to(clear_mid) <= r, "%s: %s is on floor kept clear of grown things" % [id, p.model])
		if kind == "brick":  # (no frame model: a brick wall 5 m each side of the door, 8 m up; brick_variety may make it mossy or barred)
			for w in plan.pieces:
				found = found or (String(w.id).begins_with("wall") and absf(w.pos[2] - door.y) < 0.05 and absf(absf(w.pos[0] - door.x) - 5.0) < 0.05 and w.pos[1] > 5.9)
		check(found, "%s has its %s front at the door" % [id, kind])
