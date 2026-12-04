extends TestCase
## F103 (owner, Dec 4): the small "Next:" goal under the compass.


func test_goals_go_in_order_and_end() -> void:
	check(GoalLine.next_step({}) == 0, "a new player starts at the pickaxe")
	check(GoalLine.STEPS[GoalLine.next_step({pickaxe_stone = true, workbench = true, rope = true})][0] == "sword_stone",
		"after rope comes the stone sword")
	var all := {}
	for s in GoalLine.STEPS:
		all[s[0]] = true
	check(GoalLine.next_step(all) == GoalLine.STEPS.size(), "all done: the line goes away")


func test_goal_says_what_is_missing() -> void:
	var inv := Inventory.new()
	inv.add("stone", 5)
	inv.add("rootwood", 2)
	var i := GoalLine.next_step({pickaxe_stone = true, workbench = true, rope = true})
	var t := GoalLine.goal_text(i, inv)
	check(t.contains("Stone Sword") and t.contains("Workbench"), t)
	check(t.contains("need 1 Rope") and not t.contains("Stone,"), "only the missing rope: " + t)


func test_every_goal_has_a_starter_recipe() -> void:
	for s in GoalLine.STEPS:
		check(Recipes.LIST.has(s[0]) and Recipes.LIST[s[0]].unlock is Array and Recipes.LIST[s[0]].unlock.is_empty(),
			"%s isn't known from the start" % s[0])
