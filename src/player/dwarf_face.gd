class_name DwarfFace
## (F737, owner Nov 29: "remembered for me") which of the 4 dwarf faces you play. The menu's "Your Dwarf" picker sets it,
## this computer remembers it in user://settings.cfg (section "dwarf"), and in co-op your game tells the host, who
## checks it and tells everyone (main.gd _hello / _admit), so every player sees each dwarf's own face.

const NAMES := {"happy": "Ginger", "topknot": "Topknot", "oldsly": "Old Sly", "blond": "Blond"}
const PATH := "user://settings.cfg"
const TEST_PATH := "user://claude_test_settings_face.cfg"  ## Claude's test runs never change the owner's choice


## One of DwarfRig.FACES; anything else (an old or wrong value from a friend) becomes face 1.
static func valid(f: String) -> String:
	return f if f in DwarfRig.FACES else "happy"


static func _path() -> String:
	return TEST_PATH if ClaudeTest.active() or FirstCards._in_auto_checks() else PATH


## Your face: a test run's `face=<name>` first, then the one you picked last time, else face 1.
static func mine() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("face="):
			return valid(a.substr(5))
	var cfg := ConfigFile.new()
	cfg.load(_path())
	return valid(String(cfg.get_value("dwarf", "face", "happy")))


static func remember(f: String) -> Error:
	var cfg := ConfigFile.new()
	cfg.load(_path())  # keep the other settings in the same file
	cfg.set_value("dwarf", "face", valid(f))
	return cfg.save(_path())


## The little head picture on the picker (made by tools/make_face_portraits: a game run that photographs each head).
static func portrait(f: String) -> Texture2D:
	var p := "res://assets/ui/faces/%s.png" % valid(f)
	return load(p) as Texture2D if ResourceLoader.exists(p) else null
