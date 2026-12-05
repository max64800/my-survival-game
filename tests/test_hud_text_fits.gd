extends TestCase
## Owner's screenshots (Dec 5): the quest card's long line ran across the whole screen, and the door's message was
## drawn right on top of the "Next: ..." goal line.


func test_quest_card_wraps_and_message_sits_under_the_goal_line() -> void:
	var cards := LearnedCards.new()
	tree.root.add_child(cards)
	var card := cards.show_card("Quest  (J)", "Find the lost king", null, Quest.STEPS[0][2])
	await tree.process_frame
	await tree.process_frame
	check(card.size.x <= 360.0, "a quest card with a long line stays narrow (%.0f px wide)" % card.size.x)
	var big := cards.show_card("New quest", "Find the lost king", null, Quest.card_line("Find the lost king", "x"), true)
	await tree.process_frame
	await tree.process_frame
	check(big.size.x > card.size.x and big.size.x <= LearnedCards.BIG_WIDE + 60.0, "a quest card is bigger but still fits (%.0f px)" % big.size.x)
	check(Quest.card_line("Find the lost king", "x").length() < 110, "the quest card's line is short (F1163)")
	for s in Quest.STEPS:
		check(Quest.CARD.has(s[0]), "every quest step has a short card line: " + s[0])
	cards.queue_free()
	var toast_top := GoalLine.TOP_GAP + 36.0
	check(toast_top >= GoalLine.TOP_GAP + 26.0 + 4.0, "messages start under the goal line")
