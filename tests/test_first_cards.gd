extends TestCase
## F870 step 3 (owner, Nov 25: "teach with pictures, not words"): first-time picture cards, kept in the Notes tab (J),
## with a "Hints and cards" switch; no goal text, no first-steps line, no hammer lessons.

const PATH := "user://claude_test_first_cards_unit.cfg"
const SET := "user://claude_test_first_cards_settings.cfg"


func _fresh() -> FirstCards:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	return FirstCards.new(PATH)


## The first time something lands in your bag (or you get poisoned, or hungry) its card shows; never again.
func test_a_card_shows_once() -> void:
	var fc := _fresh()
	var ps := GameAuthority.PlayerState.new()
	check(fc.check(ps).is_empty(), "nothing new in an empty bag")
	ps.inventory.add("copper_ore", 2)
	check_eq(fc.check(ps), ["copper_ore"] as Array[String], "copper ore: its card")
	check(fc.check(ps).is_empty(), "only once")
	ps.inventory.add("crystal_amber", 1)
	ps.vitals.hunger = 10.0
	var got := fc.check(ps)
	check("crystal" in got and "hungry" in got, "any glow crystal = the crystal card, and hunger: %s" % [got])
	var again := FirstCards.new(PATH)
	check_eq(again.seen.size(), 3, "remembered on this computer (a new world doesn't show them again)")
	check(again.check(ps).is_empty(), "still only once after a restart")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## Every card has a name, one line and a real picture.
func test_every_card_has_a_picture() -> void:
	for id in FirstCards.CARDS:
		var c: Array = FirstCards.CARDS[id]
		check(c[0] != "" and c[1] != "" and not c[1].contains("\n"), "%s: a name and one line" % id)
		check(FirstCards.picture(id) != null, "%s: a picture" % id)
	for id in FirstCards.ITEMS:
		check(FirstCards.CARDS.has(id), "%s: an item card has its words" % id)


## The switch in Settings turns the pop-ups off (the Notes still fill up), and it is remembered.
func test_hints_switch() -> void:
	var was := FirstCards.hints_on
	FirstCards.set_hints(false, SET)
	FirstCards.hints_on = true
	FirstCards.load_setting(SET)
	check(not FirstCards.hints_on, "off is remembered")
	FirstCards.hints_on = was
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SET))
	var panel := SettingsPanel.new()
	tree.root.add_child(panel)
	await tree.process_frame
	check(panel.find_child("Hints", true, false) is CheckButton, "a Hints and cards switch in Settings")
	check(panel.find_child("Key_toggle_notes", true, false) is Button, "the notes key (J) is in the controls list")
	panel.free()


## J opens the skills window on the Notes tab: one card per thing you have met.
func test_notes_tab() -> void:
	var fc := _fresh()
	fc.meet("lantern")
	fc.meet("poison")
	var sp := SkillsPanel.new()
	sp.notes = fc
	tree.root.add_child(sp)
	await tree.process_frame
	sp.show_tab("notes")
	check(sp.find_child("NotesPage", true, false).visible, "the Notes page shows")
	check(sp.find_child("Note_lantern", true, false) != null and sp.find_child("Note_poison", true, false) != null, "a note per card seen")
	check(sp.find_child("Note_stone", true, false) == null, "nothing you haven't met")
	check_eq(Controls.key_name("toggle_notes"), "J", "J opens it")
	sp.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## The old teaching text is gone: no goal list, no first-steps line, no hammer lessons.
func test_no_old_teaching_text() -> void:
	var hud := FileAccess.get_file_as_string("res://src/ui/hud.gd")
	check(not hud.contains("_goals_label") and not hud.contains("Goals.next_steps"), "no Next steps goal text")
	check(not hud.contains("_update_first_steps"), "no first-steps line")
	check(not hud.contains("lessons.text()"), "no hammer lessons in the build panel")
	check(not ResourceLoader.exists("res://src/build/build_lessons.gd"), "the hammer lessons are gone")
	check(hud.contains("first_cards.check("), "the HUD looks for first times")


## F870 step 4: copper and tin twinkle in your own lantern's light (the rock paint knows where your lantern is).
func test_ore_glints_in_lantern_light() -> void:
	check(ProjectSettings.has_setting("shader_globals/lantern_at"), "a shared lantern_at setting for the rock paint")
	var sh := FileAccess.get_file_as_string("res://src/world/terrain.gdshader")
	check(sh.contains("global uniform vec4 lantern_at") and sh.contains("id == 3 || id == 6"), "the rock paint: glints on copper and tin")
	var ln := FileAccess.get_file_as_string("res://src/player/lantern.gd")
	check(ln.contains("global_shader_parameter_set(\"lantern_at\"") and ln.contains("peer_id == multiplayer.get_unique_id()"),
		"only your own lantern tells the rock where it is (co-op: everyone sees glints by their own light)")


## F876 (owner, Nov 25: "like in normal games"): Settings has tabs: Display, Audio, Controls, Gameplay; one page at a time.
func test_settings_tabs() -> void:
	var panel := SettingsPanel.new()
	tree.root.add_child(panel)
	await tree.process_frame
	for t in ["display", "audio", "controls", "gameplay"]:
		check(panel.find_child("Tab_" + t, true, false) is Button, "a %s tab" % t)
	panel.show_tab("controls")
	check(panel.find_child("Page_controls", true, false).visible and not panel.find_child("Page_audio", true, false).visible, "one page at a time")
	check(panel.find_child("Page_controls", true, false).is_ancestor_of(panel.find_child("ControlsList", true, false)), "the key list is on Controls")
	check(panel.find_child("Page_audio", true, false).is_ancestor_of(panel.find_child("Volume", true, false)), "the sound sliders are on Audio")
	check(panel.find_child("Page_display", true, false).is_ancestor_of(panel.find_child("Preset", true, false)), "graphics on Display")
	check(panel.find_child("Page_gameplay", true, false).is_ancestor_of(panel.find_child("Hints", true, false)), "hints on Gameplay")
	panel.free()
