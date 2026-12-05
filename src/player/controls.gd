class_name Controls
## The game's buttons. Kept in one place so the Settings panel can change them (F759).

const PATH := "user://settings.cfg"  ## the player's own keys live in its [keys] part (SoundSettings keeps the rest)

const KEYS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE],
	"run": [KEY_SHIFT],
	"refill_lantern": [KEY_L],  ## HOLD L ~0.5 s refills the lantern (tap L = stow_lantern; owner, Nov 27)
	"toggle_bag": [KEY_TAB, KEY_I],
	"pause": [KEY_ESCAPE],
	"toggle_fps": [KEY_F3],
	"screenshot": [KEY_F12],
	"interact": [KEY_E],
	"toggle_skills": [KEY_K],
	"toggle_notes": [KEY_J],  ## the skills window on its Notes tab (F870)
	"toggle_map": [KEY_M],
	"rotate_piece": [KEY_Q],
	"lift_up": [KEY_PAGEUP, KEY_EQUAL],
	"lift_down": [KEY_PAGEDOWN, KEY_MINUS],
	"build_menu": [KEY_B],
	"capture": [KEY_C],
	"blueprints": [KEY_V],
	"break_piece": [KEY_X],  ## build hammer: break the aimed piece for half its materials (F100)
	"dodge": [KEY_CTRL],
	"crouch": [KEY_Z],  ## F735: tap to crouch / stand (owner, Dec 5)
	"ability_1": [KEY_Q],  ## the 3 active perks you put on Q / T / G in the perk window (owner, Nov 27; F938 moved R to reload);
	"ability_2": [KEY_T],  ## Q still turns a piece while building (main.gd), Q over a bag slot still drops it (hud.gd)
	"ability_3": [KEY_G],
	"reload": [KEY_R],  ## crossbow reload (F938 🔁 F458/F459: owner wants R back); clicking an empty crossbow still reloads too
	"draw_weapon": [KEY_F],  ## draw / put away the equipped weapon (F23)
	"stow_lantern": [KEY_L],  ## put the lantern away / take it out (owner, Nov 17)
	"quicksave": [KEY_F5],
	"dev_menu": [KEY_P],  ## dev builds only: blueprint preview + fill a Builder's Chest (DevMenu)
	"dev_fly": [KEY_F6],  ## dev builds only: fly through rock (Space up, Ctrl down, Shift fast)
	"dev_bright": [KEY_F7],  ## dev builds only: light up the whole cave, no fog
	"dev_items": [KEY_F8],  ## dev builds only: get any item straight into your bag (DevItems)
	"dev_god": [KEY_F9],  ## dev builds only: god mode: nothing hurts you, monsters leave you alone
	"dev_free_cam": [KEY_F4],  ## dev builds only: free camera for screenshots, the dwarf stays put (FreeCam, F1137)
}
const MOUSE := {
	"dig": [MOUSE_BUTTON_LEFT],
	"use": [MOUSE_BUTTON_RIGHT],
	"heavy_attack": [MOUSE_BUTTON_MIDDLE],  ## great weapons' block (chat 16: their heavy moved to right click, "use")
	# The mouse wheel zooms the camera (feedback F18). Hotbar slots are keys 1-9.
	"zoom_in": [MOUSE_BUTTON_WHEEL_UP],
	"zoom_out": [MOUSE_BUTTON_WHEEL_DOWN],
}

## F759: the keys a player can change on the Controls tab, each with what it does. (Esc, the dev keys and the
## hotbar 1-9 stay fixed. refill_lantern follows stow_lantern: it's the same key, tapped or held.)
const REMAP := [
	["move_forward", "walk forward"], ["move_back", "walk back"], ["move_left", "walk left"], ["move_right", "walk right"],
	["run", "run"], ["jump", "jump"], ["dodge", "dodge roll"], ["crouch", "crouch (tap)"], ["dig", "dig, harvest, attack"],
	["use", "eat, place, block"], ["heavy_attack", "great weapon block"], ["interact", "use, open, pick up"],
	["draw_weapon", "draw / put away weapon"], ["reload", "reload crossbow"],
	["stow_lantern", "lantern (tap: away / out, hold: refill)"], ["toggle_bag", "bag + crafting"],
	["toggle_skills", "skills"], ["toggle_notes", "notes"], ["toggle_map", "map"],
	["ability_1", "ability 1"], ["ability_2", "ability 2"], ["ability_3", "ability 3"],
	["build_menu", "build menu (hammer)"], ["blueprints", "blueprints (hammer)"], ["capture", "copy a building (hammer)"],
	["rotate_piece", "turn piece (hammer)"], ["lift_up", "lift piece up"], ["lift_down", "lift piece down"],
	["break_piece", "break piece (hammer)"], ["zoom_in", "zoom in"], ["zoom_out", "zoom out"],
	["quicksave", "quick save"], ["screenshot", "screenshot"], ["toggle_fps", "show FPS"],
]
const MOUSE_NAMES := {MOUSE_BUTTON_LEFT: "Left click", MOUSE_BUTTON_RIGHT: "Right click", MOUSE_BUTTON_MIDDLE: "Middle click",
	MOUSE_BUTTON_WHEEL_UP: "Wheel up", MOUSE_BUTTON_WHEEL_DOWN: "Wheel down", MOUSE_BUTTON_XBUTTON1: "Mouse 4",
	MOUSE_BUTTON_XBUTTON2: "Mouse 5"}
## The player's changed keys: action -> one code (a key's physical code, or minus a mouse button). Empty = defaults.
static var custom := {}

const MOUSE_SENSITIVITY := 0.0025  ## the default
## Set on the Settings panel (F187), saved by SoundSettings in user://settings.cfg. 1.0 = the default speed.
static var mouse_scale := 1.0

## Test robots never grab the real mouse (feedback F27: it was stealing the owner's mouse while
## they used other programs). For robots, "captured" is only pretend.
static var robot := false
static var _fake_captured := false


## Is the mouse "in the game" (looking around, digging) right now?
static func captured() -> bool:
	return _fake_captured if robot else Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


## Grab or free the mouse. (Robots only pretend.)
static func set_captured(on: bool) -> void:
	if robot:
		_fake_captured = on
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE


## Puts every button into Godot's input list: the player's own keys (saved at `path`), else the defaults.
static func setup(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	custom = {}
	if cfg.load(path) == OK and cfg.has_section("keys"):
		for action in cfg.get_section_keys("keys"):
			if _remappable(action):
				custom[action] = int(cfg.get_value("keys", action))
	for action in KEYS.keys() + MOUSE.keys():
		_ensure(action)
		for code in codes(action):
			InputMap.action_add_event(action, event_for(code))
	for i in Inventory.HOTBAR_SIZE:
		var action := "hotbar_%d" % (i + 1)
		_ensure(action)
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_1 + i
		InputMap.action_add_event(action, ev)


## An action's codes right now: the player's one key if changed, else the defaults (mouse buttons as minus numbers).
static func codes(action: String) -> Array:
	var own = custom.get("stow_lantern" if action == "refill_lantern" else action)
	if own != null:
		return [own]
	return KEYS[action].duplicate() if KEYS.has(action) else MOUSE.get(action, []).map(func(b): return -b)


static func event_for(code: int) -> InputEvent:
	if code < 0:
		var m := InputEventMouseButton.new()
		m.button_index = -code
		return m
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	return ev


## The code for a pressed key or mouse button (0 = not something we can bind).
static func code_of(event: InputEvent) -> int:
	if event is InputEventKey:
		var k := event as InputEventKey
		return k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
	if event is InputEventMouseButton and MOUSE_NAMES.has((event as InputEventMouseButton).button_index):
		return -(event as InputEventMouseButton).button_index
	return 0


static func code_name(code: int) -> String:
	return MOUSE_NAMES.get(-code, "Mouse") if code < 0 else OS.get_keycode_string(code)


## The first key of an action as a word for on-screen hints ("R"), so a hint never names the wrong key (F870).
static func key_name(action: String) -> String:
	var c := codes(action)
	return code_name(c[0]) if not c.is_empty() else "?"


## F759: gives `action` the key `code` and saves it. Another changeable action already on that key swaps to this
## action's old key, so no two end up fighting over one key.
static func set_key(action: String, code: int, path: String = PATH) -> void:
	if not _remappable(action) or code == 0:
		return
	var old: int = codes(action)[0]
	for r in REMAP:
		var theirs := codes(r[0])
		if r[0] != action and theirs.has(code):
			var rest := theirs.filter(func(c): return c != code)  # (W + Up losing Up keeps W)
			custom[r[0]] = rest[0] if not rest.is_empty() else old
	custom[action] = code
	_save(path)
	setup(path)


## F759: every key back to the game's own.
static func reset_keys(path: String = PATH) -> void:
	custom = {}
	_save(path)
	setup(path)


static func _remappable(action: String) -> bool:
	return REMAP.any(func(r): return r[0] == action)


static func _save(path: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load(path)  # keep the sound, graphics and comfort settings already in the file
	if cfg.has_section("keys"):
		cfg.erase_section("keys")
	for action in custom:
		cfg.set_value("keys", action, custom[action])
	cfg.save(path)


static func _ensure(action: String) -> void:
	if InputMap.has_action(action):
		InputMap.action_erase_events(action)
	else:
		InputMap.add_action(action)
