extends TestCase
## F347: a big, well-dug world reaches a joining friend in pieces Steam accepts (each under 512 KB), whole and unchanged.


func test_big_world_arrives_whole() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var edits: Array[Vector4] = []
	for i in 50000:  # a very well-dug world (random spots pack worse than real digging)
		edits.append(Vector4(rng.randf_range(-500, 500), rng.randf_range(-200, 0), rng.randf_range(-500, 500), rng.randi() % 64))
	var snap := {edits = edits, layout = {a = 1}, state = {day = 9}}
	var args := [42, snap, [[5, Vector3(1, 2, 3), "happy"]], {1: 0, 5: 1}]
	var raw := var_to_bytes(args).size()
	var pieces: Array[PackedByteArray] = load("res://src/main.gd").pack_welcome(args)
	var sent := 0
	for p in pieces:
		check(p.size() <= 400000, "every piece is under Steam's 512 KB limit (got %d)" % p.size())
		sent += p.size()
	print("50k digs: welcome %d KB unpacked, %d KB sent in %d piece(s)" % [raw / 1024, sent / 1024, pieces.size()])
	check(raw > 512 * 1024, "the old single message would have been too big for Steam (%d KB)" % (raw / 1024))
	check(pieces.size() > 1, "it really goes in several pieces")
	var m = load("res://src/main.gd").new()
	var joined := PackedByteArray()
	for p in pieces:
		joined.append_array(p)
	var back: Array = m.unpack_welcome(joined)
	check_eq(back.size(), 4, "the friend gets the whole welcome")
	if back.size() == 4:
		check_eq(back[0], 42, "same seed")
		check_eq(back[1].edits.size(), 50000, "every dig arrives")
		check(back[1].edits == edits, "same digs, in the same order (so the same chunks are carved)")
		check_eq(back[3], {1: 0, 5: 1}, "same dwarf slots (F348)")
	check(m.unpack_welcome(joined.slice(0, joined.size() / 2)).is_empty(), "half a welcome is refused, not loaded broken")
	m.free()
