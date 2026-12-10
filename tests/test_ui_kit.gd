extends TestCase
## The "dwarf workshop" menus (owner F187): the kit pieces, and the fewer-clicks bag actions.


func test_every_piece_has_a_style() -> void:
	for piece in UiKit.MARGINS:
		check(UiKit.style(piece) != null, "%s has a style" % piece)
	check(UiKit.style("panel", 22) == UiKit.style("panel", 22), "styles are shared, not remade")
	var picked := UiKit.style("slot_selected") as IronStyle
	check(picked != null and picked.ember and not (UiKit.style("slot") as IronStyle).ember,
		"only the picked slot glows ember (Dec 10, clean and dark)")
	check(UiKit.style("bar") is IronStyle and UiKit.style("button_gold") is IronStyle, "bars and buttons sit in iron rims (Dec 10)")
	var panel := UiKit.style("panel") as IronStyle
	var grain := panel.fill as StyleBoxTexture
	check(grain != null and grain.texture == ((UiKit.style("panel", 16) as IronStyle).fill as StyleBoxTexture).texture,
		"panels share one slate picture (drawn once)")
	check(grain.texture.get_image().get_pixel(0, 0).a == 0.0, "the picture's corners are cut away under the iron corners")


func test_runes_burn_only_into_empty_space() -> void:
	var p := PanelContainer.new()
	p.size = Vector2(500, 400)
	tree.root.add_child(p)
	var box := Control.new()  # a plain holder: doesn't count, only what's in it
	p.add_child(box)
	var b := Button.new()
	b.position = Vector2(20, 20)
	b.size = Vector2(460, 150)
	box.add_child(b)
	box.position = Vector2.ZERO
	var burner := RuneBurner.new()
	p.add_child(burner, false, Node.INTERNAL_MODE_FRONT)
	check(p.get_child_count() == 1, "the burner hides from get_children(), so UiKit.clear() and child lookups don't see it")
	var taken := Rect2(20, 20, 460, 150).grow(RuneBurner.CLEAR)
	var found := 0
	for _i in 30:
		var r := burner.try_spawn(p)
		if r.is_empty():
			continue
		found += 1
		var bx: Rect2 = r.box
		check(not bx.intersects(taken) and Rect2(Vector2.ZERO, p.size).grow(-RuneBurner.EDGE).encloses(bx), "rune at %s keeps off the button and the frame" % bx)
		check((r.strokes as Array).size() > 3 and r.total > 0.0, "a rune has strokes to burn")
	check(found > 10, "the empty lower part fits runes (%d of 30)" % found)
	p.queue_free()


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
