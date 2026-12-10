extends TestCase
## The "dwarf workshop" menus (owner F187): the kit pieces, and the fewer-clicks bag actions.


func test_every_piece_has_a_style() -> void:
	for piece in UiKit.MARGINS:
		check(UiKit.style(piece) != null, "%s has a style" % piece)
	check(UiKit.style("panel", 22) == UiKit.style("panel", 22), "styles are shared, not remade")
	var picked := UiKit.style("slot_selected") as StyleBoxFlat
	check(picked != null and picked.border_color == UiKit.EMBER, "only the picked slot is ember (Dec 10, clean and dark)")
	var panel := UiKit.style("panel") as StyleBoxTexture
	check(panel != null and panel.texture == (UiKit.style("panel", 16) as StyleBoxTexture).texture,
		"panels share one forged picture (drawn once, Dec 10 handmade touches)")
	var img := panel.texture.get_image()
	check(img.get_pixel(0, 0).a == 0.0 and img.get_pixel(14, 14).v > img.get_pixel(30, 30).v,
		"cut-off corner and a rivet brighter than the slate")


func test_right_click_splits_a_stack_in_half() -> void:
	var inv := Inventory.new(Inventory.PLAYER_SIZE)
	inv.slots[Inventory.HOTBAR_SIZE] = {id = "stone", count = 9}
	check(inv.split(Inventory.HOTBAR_SIZE), "9 stone split")
	check_eq(int(inv.get_slot(Inventory.HOTBAR_SIZE).count), 5, "5 stay")
	check_eq(inv.count_of("stone"), 9, "nothing lost or made")
	inv.slots[2] = {id = "rope", count = 1}
	check(not inv.split(2), "a single item can't be split")


func test_shift_click_moves_between_hotbar_and_bag() -> void:
	var inv := Inventory.new(Inventory.PLAYER_SIZE)
	inv.slots[0] = {id = "stone", count = 7}
	inv.slots[Inventory.HOTBAR_SIZE + 3] = {id = "stone", count = 5}
	check(inv.quick_move(0), "hotbar stone moves to the bag")
	check(inv.get_slot(0).is_empty(), "the hotbar slot is empty now")
	check_eq(int(inv.get_slot(Inventory.HOTBAR_SIZE + 3).count), 12, "it topped up the stone already in the bag")
	check(inv.quick_move(Inventory.HOTBAR_SIZE + 3), "and back to the hotbar")
	check_eq(int(inv.get_slot(0).count), 12, "into the first hotbar slot")
	check_eq(inv.count_of("stone"), 12, "nothing lost or made")
	for i in Inventory.HOTBAR_SIZE:
		inv.slots[i] = {id = "rope", count = 1}
	inv.slots[Inventory.HOTBAR_SIZE] = {id = "stone", count = 3}
	check(not inv.quick_move(Inventory.HOTBAR_SIZE), "a full hotbar: nothing moves")
	check_eq(int(inv.get_slot(Inventory.HOTBAR_SIZE).count), 3, "the stone stays put")


## F99: the blueprint book shows the picked building in 3D, in its own little world.
func test_blueprint_preview_builds_the_pieces() -> void:
	var r := Blueprint.from_json(BlueprintLibrary.make(BlueprintLibrary.IDS[0]).to_json())
	check(r.ok, "a ready-made blueprint loads")
	if not r.ok:
		return
	var bp: Blueprint = r.blueprint
	var pv := BlueprintPreview.new()
	tree.root.add_child(pv)
	pv.show_blueprint(bp)
	var turn: Node3D = pv.get_child(0).get_child(2)
	check_eq(turn.get_child_count(), bp.pieces.size(), "every piece is in the preview")
	check(pv.get_child(0).own_world_3d, "in its own world, not the game's")
	pv.show_blueprint(null)
	await tree.process_frame
	check_eq(turn.get_child_count(), 0, "cleared when nothing is picked")
	pv.queue_free()


## Dec 10: titles use the plain Alegreya Sans Bold (not the fancy Cinzel), drawn sharp (MSDF).
func test_heading_font_is_the_clean_bold_file() -> void:
	var f := UiKit.heading_font()
	check(f is FontFile, "a plain font file")
	if f is FontFile:
		check_eq(f.resource_path, UiKit.HEADING_FONT, "the Bold file")
		check((f as FontFile).multichannel_signed_distance_field, "drawn sharp at any size (F832)")
