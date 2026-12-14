extends TestCase


func test_background_floor_matches_cold_pose() -> void:
	var model := DwarfModel.new()
	tree.root.add_child(model)
	var rig := model.dwarf_rig
	var saved := BodyFloor._memo
	BodyFloor._memo = {}
	var contacts := BodyFloor.new()
	contacts.prepare(rig)
	contacts.finish(true)
	var prepared := BodyFloor._memo.size()
	var low := BodyFloor.lowest(rig)
	check(prepared > 0 and BodyFloor._memo.size() == prepared, "no first-fall skin scan")
	BodyFloor._memo = {}
	check(is_equal_approx(low, BodyFloor.lowest(rig)), "same height as the synchronous calculation")
	BodyFloor._memo = saved
	model.free()


func test_leaving_during_floor_preparation() -> void:
	var dwarf := Dwarf.new()
	dwarf.is_local = false
	tree.root.add_child(dwarf)
	tree.root.remove_child(dwarf)
	check(dwarf._floor_contacts == null, "worker completed before the dwarf was released")
	dwarf.free()
