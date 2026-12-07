extends TestCase
## F1152 (owner, Dec 5: "zone 2 should not exist yet"; dying could wake you in it): from layout 27 a new world has
## only zone 1. No Fungal Jungle rooms, no gate tunnels, and the world ends just past the border-rock slab.


func test_new_worlds_have_no_jungle() -> void:
	var was := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.LAYOUT_DEFAULT)
	check(not CaveMaker.has_zone2(CaveMaker.LAYOUT_DEFAULT), "new worlds are zone 1 only")
	check(CaveMaker.X_MAX <= CaveMaker.SLAB_X + CaveMaker.SLAB_W + 0.1, "the world ends at the border-rock slab (%.0f)" % CaveMaker.X_MAX)
	var c := CaveMaker.new(42)
	var jungle := 0
	for r in c.rooms:
		if r.get("biome", "mossy") == "fungal":
			jungle += 1
	check(jungle == 0, "no jungle rooms (%d)" % jungle)
	check(c.gates.is_empty(), "no gate tunnels into the jungle")
	for p in [c.spawn_point, c.cavern_spawn]:
		check(CaveMaker.biome_at(p) == "mossy", "you wake up in zone 1 (%s)" % p)
	var past := Vector3(CaveMaker.SLAB_X + CaveMaker.SLAB_W + 40.0, -20.0, 0.0)
	check(c.sdf_at(past) < 0.0, "past the slab is solid rock, not caves")
	CaveMaker.use_layout(was)


func test_old_worlds_keep_their_jungle() -> void:
	var was := CaveMaker.layout
	CaveMaker.use_layout(26)
	check(CaveMaker.has_zone2(26), "a layout-26 save keeps its jungle")
	check(CaveMaker.X_MAX > CaveMaker.SLAB_X + CaveMaker.SLAB_W + 100.0, "and its world box reaches over it")
	CaveMaker.use_layout(was)
