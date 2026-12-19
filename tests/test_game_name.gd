extends TestCase
## F307 (owner, Nov 18): the game is called "Dwarves Never Fall" and uses its own Steam App ID. Renaming must not
## move the save folder: every old world and setting lives in %APPDATA%/Godot/app_userdata/Dwarf Game.


func test_the_game_has_its_steam_name() -> void:
	check(ProjectSettings.get_setting("application/config/name") == "Dwarves Never Fall", "the game's name is Dwarves Never Fall")
	check(Session.STEAM_APP_ID == 5649350, "Steam uses the game's own App ID, not the 480 test app")


func test_saves_stay_in_the_old_folder() -> void:
	# The isolated runner overrides user://. Check the shipped settings directly.
	var project := ConfigFile.new()
	check_eq(project.load("res://project.godot"), OK, "read project defaults")
	check(project.get_value("application", "config/use_custom_user_dir", false), "use the original custom directory")
	var dir := str(project.get_value("application", "config/custom_user_dir_name", ""))
	check(dir == "Godot/app_userdata/Dwarf Game", "user:// is still the old Dwarf Game folder (%s)" % dir)
