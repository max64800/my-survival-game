extends TestCase
## F307 (owner, Nov 18): the game is called "Dwarves Never Fall" and uses its own Steam App ID. Renaming must not
## move the save folder: every old world and setting lives in %APPDATA%/Godot/app_userdata/Dwarf Game.


func test_the_game_has_its_steam_name() -> void:
	check(ProjectSettings.get_setting("application/config/name") == "Dwarves Never Fall", "the game's name is Dwarves Never Fall")
	check(Session.STEAM_APP_ID == 5649350, "Steam uses the game's own App ID, not the 480 test app")


func test_saves_stay_in_the_old_folder() -> void:
	var dir := OS.get_user_data_dir().replace("\\", "/")
	check(dir.ends_with("Godot/app_userdata/Dwarf Game"), "user:// is still the old Dwarf Game folder (%s)" % dir)
