extends TestCase
## F576 (owner, Nov 21): the K window opens on Perks; the Skills tab shows less. F1165: picture cards that open.


func test_perks_first_and_one_line_stars() -> void:
	var sp := SkillsPanel.new()
	check_eq(sp.tab, "perks", "the Perks tab opens first")
	var p := Progression.new()
	sp.ui = 1.0
	tree.root.add_child(sp)
	sp._tree.progress = p
	sp._show_skills(p)  # (refresh() needs a running game's player; the Skills tab only needs the progress)
	await tree.process_frame
	await tree.process_frame
	var tabs: Array = sp._tabs.keys()
	check_eq(tabs[0], "perks", "Perks is the first tab button")
	var card := sp.find_child("Skill_mining", true, false)
	check(card != null, "Mining has a card")
	if card == null:
		sp.queue_free()
		return
	check(not card.find_children("*", "RichTextLabel", true, false).size(), "no wrapping text blocks on a skill card")
	check((card as Control).tooltip_text.begins_with("Each level:"), "what each level gives is in the hover text")
	# F1165: every skill has a picture, the cards sit in 3 groups, and the closed cards fit with no scrolling.
	for s in Progression.SKILLS:
		check(SkillsPanel.skill_icon(s) != null, "%s has a picture" % s)
	check(sp.find_child("Group_Body", true, false) != null and sp.find_child("Group_Fighting", true, false) != null, "grouped")
	check_eq((card.find_child("Next", true, false) as Label).get_line_count(), 1, "the next ★ is one line")
	var list: VBoxContainer = sp._skills
	check(list.get_combined_minimum_size().x <= SkillsPanel.PAGE.x - 30, "all cards fit across (%d px)" % list.get_combined_minimum_size().x)
	check(list.get_combined_minimum_size().y <= SkillsPanel.PAGE.y - 30, "all 14 fit down with no scrolling (%d px)" % list.get_combined_minimum_size().y)
	# Clicking a card opens it across the row, with its 4 ★ boxes; clicking again closes it.
	sp._toggle_skill("mining")
	await tree.process_frame
	var big := sp.find_child("Skill_mining", true, false)
	check_eq(big.find_children("Star_*", "PanelContainer", true, false).size(), 4, "the open card shows 4 ★")
	check(big.get_parent() == list, "the open card takes the whole row")
	check(list.get_combined_minimum_size().x <= SkillsPanel.PAGE.x - 30, "the open card fits across (%d px)" % list.get_combined_minimum_size().x)
	sp._toggle_skill("mining")
	await tree.process_frame
	check(sp.find_child("Skill_mining", true, false).find_children("Star_*", "PanelContainer", true, false).is_empty(), "closes again")
	sp.queue_free()
