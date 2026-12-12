extends TestCase
## F1320 part 2 (Dec 12): the Iron King's hall paused ~0.45 s when you walked in, because the King's whole dwarf body
## (and his captains') was made right then. Now the loading screen makes each one-of-a-kind body once and keeps it
## ready (LookWarmup.ready_bodies); the creature wears it when it first appears.


## A kept body is handed out once, standing at the creature's own spot (not where it stood in the warm-up).
func test_a_ready_body_is_handed_out_once() -> void:
	var body := Node3D.new()
	body.scale = Vector3.ONE * 1.3
	body.position = Vector3(40, 2, -7)
	LookWarmup.ready_bodies["test_kind"] = body
	var got := LookWarmup.take_body("test_kind")
	check(got == body, "the warmed body is handed out")
	check(got.position == Vector3.ZERO, "it stands at the creature's spot, not the warm-up spot")
	check_near(got.scale.x, 1.3, 0.001, "it keeps its size")
	check(LookWarmup.take_body("test_kind") == null, "a second creature of that kind gets a fresh body")
	body.free()


## A body freed before it was used (a new world was loaded) is never handed out.
func test_a_freed_body_is_never_handed_out() -> void:
	var body := Node3D.new()
	LookWarmup.ready_bodies["test_kind"] = body
	body.free()
	check(LookWarmup.take_body("test_kind") == null, "a freed body is skipped")


## A leader, or a creature of a different size, never wears the kept body (it was made for the plain one).
func test_leaders_never_take_the_ready_body() -> void:
	var body := Node3D.new()
	LookWarmup.ready_bodies["iron_king"] = body
	var size := float(Monsters.LIST["iron_king"].get("size", 1.0))
	var shape := String(Monsters.LIST["iron_king"].get("shape", ""))
	var lead := MonsterModel.build(shape, Color.WHITE, size, true, "iron_king")
	check(lead != body, "a leader is made fresh")
	check(LookWarmup.ready_bodies.has("iron_king"), "the kept body is still waiting")
	var plain := MonsterModel.build(shape, Color.WHITE, size, false, "iron_king")
	check(plain == body, "the plain Iron King wears the kept body")
	if is_instance_valid(lead):
		lead.free()
	body.free()
	LookWarmup.ready_bodies.clear()
