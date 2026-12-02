extends TestCase
## F1128 (owner, Dec 2): zone 1's quest. One per world (saved in world_state), moves forward only, shows the big
## title card; the journal (J) has Quest and Creatures pages; creatures you meet are remembered in your save.

var auth: GameAuthority
var cards: Array = []


func _setup() -> void:
	auth = GameAuthority.new()
	tree.root.add_child(auth)
	cards.clear()
	auth.quest_changed.connect(func(t, l): cards.append([t, l]))


func _teardown() -> void:
	auth.queue_free()


func test_starts_once_and_only_moves_forward() -> void:
	_setup()
	check(not Quest.started(auth.world_state), "no quest before it starts")
	auth.quest_start()
	check_eq(Quest.step_id(auth.world_state), "find_king", "first step: find the lost king")
	check_eq(cards.size(), 1, "the title card shows")
	check_eq(cards[0][0], "Find the lost king", "the card is the step's title")
	auth.quest_start()
	check_eq(cards.size(), 1, "starting twice does nothing")
	auth.quest_reach("free_king")
	check_eq(Quest.step_id(auth.world_state), "free_king", "jumped to freeing the king")
	check(auth.world_state.quest.done.has("find_king") and auth.world_state.quest.done.has("open_foundry"), "earlier steps ticked")
	auth.quest_reach("open_foundry")
	check_eq(Quest.step_id(auth.world_state), "free_king", "never goes backwards")
	check(auth.quest_add_page("page_1"), "a new page")
	check(not auth.quest_add_page("page_1"), "the same page twice is not new")
	check_eq(cards.back()[0], "", "a page doesn't pop the big card")
	_teardown()


func test_auto_start_in_a_real_game() -> void:
	_setup()
	auth.quest_auto = true
	auth.world_state.played = 0.0
	auth._process(0.5)
	check(not Quest.started(auth.world_state), "not right away")
	auth._process(GameAuthority.QUEST_AUTO_AFTER + 1.0)
	auth._process(1.1)
	check(Quest.started(auth.world_state), "starts a few seconds in")
	_teardown()


func test_creatures_met_are_saved() -> void:
	var p := Progression.new()
	check(p.meet("cave_bat"), "a new creature")
	check(not p.meet("cave_bat"), "met already")
	p.kills["rock_snail"] = 2
	var q := Progression.new()
	q.load_data(p.to_data())
	check_eq(q.creatures_met(), ["cave_bat", "rock_snail"], "met + beaten creatures, kept in the save")


func test_every_creature_has_tips() -> void:
	for kind in Monsters.LIST:
		check(Quest.creature_lines(kind).size() >= 1, "%s has a line on the Creatures page" % kind)


func test_journal_pages() -> void:
	_setup()
	var panel := SkillsPanel.new()
	tree.root.add_child(panel)
	panel.show_tab("quest")
	check(panel.find_child("QuestPage", true, false).visible, "the Quest tab opens")
	auth.quest_start()
	panel.show_quest()
	check(panel.find_child("Step_find_king", true, false) != null, "the step shows")
	panel.show_tab("creatures")
	check(panel.find_child("CreaturesPage", true, false).visible, "the Creatures tab opens")
	panel.queue_free()
	_teardown()
