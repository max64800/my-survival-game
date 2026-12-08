extends TestCase
## F1130 (owner, Dec 3): every dungeon's boss gives the next page of the lost king's journal (once per dungeon).
## Stone and brick dungeons' bosses also give a piece of his seal; any 3 pieces make the King's Seal (the last page),
## which opens Cinderhold Foundry. A page you pick up opens as a scroll and goes into the journal; one that is lost
## (the stone body crumbled) goes into the journal by itself.

var auth: GameAuthority
var ps
var shown: Array = []


func _setup() -> void:
	auth = GameAuthority.new()
	tree.root.add_child(auth)
	var body := Node3D.new()
	auth.add_child(body)
	ps = auth.add_player(auth.local_peer_id(), body)
	shown.clear()
	auth.page_found.connect(func(p): shown.append(p))


func _teardown() -> void:
	auth.queue_free()


func test_wood_gives_a_page_stone_and_brick_also_a_piece() -> void:
	_setup()
	check(not Quest.gives_piece("mossgate_hold"), "wood dungeons give no seal piece")
	check(Quest.gives_piece("tomb_of_hald_ironbrow") and Quest.gives_piece("emberdeep_forge"), "stone and brick do")
	check(not Quest.gives_piece(Quest.KING_HOME), "the king's own home doesn't")
	check_eq(auth.quest_boss_beaten("mossgate_hold"), [[Quest.PAGE_ITEM + "p1", 1]], "first boss: page 1")
	check_eq(int(auth.world_state.quest.pieces), 0, "no piece from wood")
	check_eq(auth.quest_boss_beaten("mossgate_hold"), [], "the same dungeon only counts once")
	check_eq(auth.quest_boss_beaten(Quest.KING_HOME), [], "the Iron King gives no page")
	check_eq(auth.quest_boss_beaten("tomb_of_hald_ironbrow"), [[Quest.PAGE_ITEM + "p2", 1]], "next page, in story order")
	check_eq(int(auth.world_state.quest.pieces), 1, "a seal piece from stone")
	_teardown()


func test_three_pieces_give_the_last_page() -> void:
	_setup()
	auth.quest_boss_beaten("the_quiet_barrows")
	auth.quest_boss_beaten("brassgate_vault")
	check_eq(auth.quest_boss_beaten("emberdeep_forge"), [[Quest.PAGE_ITEM + Quest.LAST_PAGE, 1]], "the 3rd piece: the last page")
	check_eq(auth.quest_boss_beaten("hall_of_the_shieldbearers"), [[Quest.PAGE_ITEM + "p3", 1]], "after that: story pages again")
	check_eq(int(auth.world_state.quest.pieces), 3, "never more than 3 pieces")
	_teardown()


func test_reading_the_last_page_gives_the_seal() -> void:
	_setup()
	for d in ["the_quiet_barrows", "brassgate_vault", "emberdeep_forge"]:
		auth.quest_boss_beaten(d)
	auth.quest_read_page(auth.local_peer_id(), Quest.LAST_PAGE, Vector3.ZERO)
	check_eq(shown, [Quest.LAST_PAGE], "the scroll opens on the reader's screen")
	check(Quest.LAST_PAGE in Quest.pages(auth.world_state), "it's in the journal")
	check(not Quest.LAST_PAGE in Quest.owed(auth.world_state), "no longer owed")
	check_eq(ps.inventory.count_of(Quest.SEAL_ITEM), 1, "the King's Seal is in the bag")
	check_eq(Quest.step_id(auth.world_state), "open_foundry", "quest: open Cinderhold Foundry")
	check(Quest.KING_HOME in Quest.marks(auth.world_state), "Cinderhold is marked on the map")
	auth.quest_read_page(auth.local_peer_id(), Quest.LAST_PAGE, Vector3.ZERO)
	check_eq(ps.inventory.count_of(Quest.SEAL_ITEM), 1, "reading it twice gives no second seal")
	_teardown()


func test_a_lost_page_goes_into_the_journal_by_itself() -> void:
	_setup()
	auth.quest_boss_beaten("lampwick_drift")
	check_eq(Quest.owed(auth.world_state), ["p1"], "handed out, not read yet")
	check_eq(Quest.next_page(auth.world_state), "p2", "the next boss won't give the same page")
	auth._quest_settle_owed()  # (no drop and no stone body holds it)
	check(Quest.owed(auth.world_state).is_empty() and "p1" in Quest.pages(auth.world_state), "read into the journal")
	_teardown()


func test_every_page_is_two_short_paragraphs() -> void:
	for id in Quest.PAGE_ORDER + [Quest.LAST_PAGE]:
		var page: Array = Quest.PAGES[id]
		var paras: PackedStringArray = page[1].split("\n\n")
		check_eq(paras.size(), 2, "%s: two paragraphs" % id)
		check(Items.exists(Quest.PAGE_ITEM + id), "%s: an item" % id)
	check_eq(Quest.PAGE_ORDER.size(), 10, "10 story pages (more than there are dungeon bosses besides the king)")


## F1196 (owner, Dec 8): the page waits in the dungeon's recipe stand (2 slots: the recipe and the page). Taking it,
## or right-clicking it to read it, puts it in the journal, never in the bag. The stand takes nothing back.
func test_the_page_waits_in_the_recipe_stand() -> void:
	_setup()
	check_eq(int(Storage.SIZES.recipe_stand), 2, "the wooden stand has 2 slots")
	check_eq(int(Storage.SIZES.recipe_stand_stone), 2, "so has the stone one")
	check(not Storage.accepts("recipe_stand", "rootwood"), "it takes nothing from your bag")
	var st: Storage = auth.storage
	for how in ["take", "read"]:
		var page: String = "p1" if how == "take" else "p2"
		var box := st.create_box("recipe_stand", Vector3(1, 0, 0), 0.0)
		var inv: Inventory = st.get_box(box).inv
		check_eq(inv.slots.size(), 2, "2 slots in the game too")
		inv.slots[1] = {id = Quest.PAGE_ITEM + page, count = 1}
		if how == "take":
			check(st.request_transfer(auth.local_peer_id(), box, true, 1), "taking the page works")
		else:
			check_eq(st.request_read(auth.local_peer_id(), box, 1), "learned", "right-click reads it")
		check(inv.slots[1].is_empty(), "%s: the page left the stand" % how)
		check(page in Quest.pages(auth.world_state), "%s: it's in the journal" % how)
		check_eq(ps.inventory.count_of(Quest.PAGE_ITEM + page), 0, "%s: not in the bag" % how)
		check(page in shown, "%s: the scroll opens" % how)
	_teardown()
