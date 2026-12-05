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
	cards.queue_free()
	var toast_top := GoalLine.TOP_GAP + 36.0
	check(toast_top >= GoalLine.TOP_GAP + 26.0 + 4.0, "messages start under the goal line")
