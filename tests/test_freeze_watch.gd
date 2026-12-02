extends TestCase
## F417 (Dec 2): the play log's LOW FPS lines name the other programs sharing the graphics card (other Godots, Blender).


func test_counts_other_godots_and_blender() -> void:
	var c := {}
	FreezeWatch._tally(c, "godot_v4.7.2-stable_win64.exe")
	FreezeWatch._tally(c, "godot_v4.7.2-stable_win64_console.exe")  # (the tiny helper next to a console game)
	FreezeWatch._tally(c, "blender.exe")
	FreezeWatch._tally(c, "blender-launcher.exe")
	FreezeWatch._tally(c, "chrome.exe")
	check_eq(c, {"Godot": 1, "Blender": 1}, "one Godot game and one Blender, nothing else")
	# This test run is itself a Godot; it never counts itself, so the answer is text without crashing.
	var said := FreezeWatch._count_others()
	print("OTHER PROGRAMS NOW: ", said)
	check(said != "", "says something (\"none\" or a list)")


func test_names_the_other_graphics_card_users() -> void:
	var text := "28608 aomhost64 23\r\n420 Zoom 2\r\n2316 dwm 1\r\n999 Godot_v4.7.2-stable_win64 40\r\n"
	check_eq(FreezeWatch._gpu_users_from(text, 999), "aomhost64 23%, Zoom 2%", "names the others, not itself or the desktop")
	if OS.get_name() == "Windows":  # the real question to Windows answers without an error
		var t0 := Time.get_ticks_msec()
		print("GRAPHICS CARD USERS NOW: '%s' (%d ms)" % [FreezeWatch._gpu_users(), Time.get_ticks_msec() - t0])
