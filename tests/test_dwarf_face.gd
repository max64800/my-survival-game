extends TestCase
## F737 (owner, Nov 29): you pick one of the 4 dwarf faces on the menu; the game remembers it, and in co-op the host
## only lets in a real face (anything else becomes face 1).


func test_every_face_has_a_name_picture_and_body() -> void:
	for f in DwarfRig.FACES:
		check(DwarfFace.NAMES.has(f), "%s has a name on the picker" % f)
		check(DwarfFace.portrait(f) != null, "%s has a portrait (tools/shot_faces.gd)" % f)
		var p := "res://assets/characters/dwarf/dwarf_body_%s.glb" % f
		check(f == "happy" or ResourceLoader.exists(p), "%s has its own body file" % f)


func test_host_only_accepts_real_faces() -> void:
	check(DwarfFace.valid("blond") == "blond", "a real face stays")
	check(DwarfFace.valid("../../evil") == "happy", "a made-up face from a friend becomes face 1")
	check(DwarfFace.valid("") == "happy", "no face = face 1")


func test_choice_is_remembered() -> void:
	var before := DwarfFace.mine()
	DwarfFace.remember("topknot")
	check(DwarfFace.mine() == "topknot", "the picked face is remembered")
	DwarfFace.remember(before)
