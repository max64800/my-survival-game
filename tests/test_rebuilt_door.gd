extends TestCase
## F1171 (owner, Dec 6 let's play): in a rebuilt tower, the doorway was deleted by accident and putting it back only
## fitted a bit left or right of its old spot. A rebuilt ruin stands where the ruin was found (not on whole metres),
## so snapping must follow the piece you aim at, not the world's 1 m grid.


## Builds the Stone Watchtower at an untidy spot (like a ruin's), removes its doorway, then aims the hammer at the
## foundation under the gap, a little left and right of the middle: the doorway must land back where it was.
func _put_back(origin: Vector3, turn: int) -> void:
	var bp := BlueprintLibrary.make("stone_watchtower")
	var st := Structure.new()
	var uid := 0
	var door := {}
	var door_uid := -1
	for p in bp.world_pieces(origin, turn):
		uid += 1
		st.add(uid, p.piece, p.family, p.pos, p.rot, false)
		if p.piece == "doorway":
			door = p
			door_uid = uid
	check(door_uid > 0, "the tower has a doorway")
	st.remove(door_uid)
	# The doorway's door hangs in it: it goes when its doorway goes (it's no wall of its own).
	for k in st.pieces.keys():
		if st.pieces[k].piece == "door" and (st.pieces[k].pos as Vector3).distance_to(door.pos) < 0.1:
			st.remove(k)
	var base_uid := -1
	for k in st.pieces.keys():
		var b := st.box_of(k)
		if st.pieces[k].piece == "foundation" and absf(b.end.y - (door.pos as Vector3).y) < 0.01 \
				and b.grow(0.05).has_point(Vector3(door.pos.x, b.get_center().y, door.pos.z)):
			base_uid = k
	check(base_uid > 0, "a foundation lies under the doorway")
	var along := Vector3.RIGHT if Pieces.steps_of(door.rot) % 6 == 0 else Vector3.BACK
	for nudge in [-0.4, 0.0, 0.4]:
		var aim: Vector3 = door.pos + along * nudge - (Vector3.BACK if along == Vector3.RIGHT else Vector3.RIGHT) * 0.3
		var s := Pieces.snap("doorway", aim, Vector3.UP, 0.0, door.rot, 0.0, st.box_of(base_uid), st.pieces[base_uid])
		check((s.pos as Vector3).distance_to(door.pos) < 0.02,
			"turn %d, aim %+.1f m: doorway back in the middle (%s, was %s)" % [turn, nudge, s.pos, door.pos])
		check(not st.overlaps("doorway", s.pos, s.rot), "turn %d, aim %+.1f m: it fits between the walls" % [turn, nudge])


func test_doorway_goes_back_in_the_middle() -> void:
	_put_back(Vector3(12.37, 3.21, -7.64), 0)
	_put_back(Vector3(-5.81, 1.95, 20.43), 1)


func test_hand_built_still_on_the_world_grid() -> void:
	var st := Structure.new()
	st.add(1, "foundation", "cut_stone", Vector3(3, 0, 1), 0, true)
	var s := Pieces.snap("wall", Vector3(3.3, 1.0, 1.8), Vector3.UP, 0.0, 0, 0.0, st.box_of(1), st.pieces[1])
	check_eq(s.pos, Vector3(3, 1, 2), "a wall on a hand-built foundation: same spot as before")
