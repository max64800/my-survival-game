class_name GoalLine
extends Label
## F103 (owner, Dec 4: "don't know how to progress", "a stone sword should come quickly"): one short goal under the
## compass for a new player, e.g. "Next: Make a Stone Sword at the Workbench · need 1 Rope". It ticks off ("✓ Stone
## Sword") and the next one shows; when the last is done it is gone for good (the steps are read from what you have
## ever held, `seen`, which is saved with the world). The "Hints and cards" switch in Settings hides it.
## Only reads the local player's state, so it is the same in co-op (each player sees their own).

## In order: [item id that ticks it off, what to do, where]
const STEPS := [
	["pickaxe_stone", "Make a Stone Pickaxe", "by hand (Tab)"],
	["workbench", "Make a Workbench", "by hand (Tab), then place it"],
	["rope", "Make Rope from fiber", "by hand (Tab)"],
	["sword_stone", "Make a Stone Sword", "at the Workbench"],
	["shield_stone", "Make a Shield", "at the Workbench"],
	["campfire", "Make a Campfire", "by hand (Tab)"],
]
const TOP_GAP := Compass.TOP + Compass.TALL + 32.0  ## from the top of the screen (under the compass strip and the name under it)
const TICK_TIME := 2.5  ## seconds the "✓ done" shows before the next goal
const DONE_COLOR := Color(0.6, 0.95, 0.55)

var hud: Node  ## the HUD (its peer_id)
var _step := -2  ## the step shown last (-2 = not looked yet)
var _tick_until := 0.0
var _wait := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 0.5
	anchor_right = 0.5
	offset_left = -400.0
	offset_right = 400.0
	var top := TOP_GAP + (34.0 if ClaudeTest.active() else 0.0)  # (under the orange test banner in Claude's test runs)
	offset_top = top
	offset_bottom = top + 26.0
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_theme_font_size_override("font_size", 17)
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	add_theme_constant_override("outline_size", 6)
	visible = false


## A window is open over the game (bag/station, J/K window, map, build menu, blueprint book, dev menu, pause).
func menu_open() -> bool:
	if hud == null or not hud.has_method("is_bag_open"):
		return false
	return hud.is_bag_open() or hud.is_skills_open() or hud.is_map_open() or hud.is_build_menu_open() 		or hud.is_blueprints_open() or hud.is_dev_menu_open() or hud.is_paused()


## The first step not done yet (STEPS.size() = all done).
static func next_step(seen: Dictionary) -> int:
	for i in STEPS.size():
		if not seen.has(STEPS[i][0]):
			return i
	return STEPS.size()


## The goal's words, with what is still missing from your bag for it ("need 1 Rope").
static func goal_text(i: int, inv: Inventory) -> String:
	var s: Array = STEPS[i]
	var out := "Next: %s %s" % [s[1], s[2]]
	var r: Dictionary = Recipes.LIST.get(s[0], {})
	var need: Array = []
	for item in r.get("inputs", {}):
		var short: int = int(r.inputs[item]) - (inv.count_of(item) if inv else 0)
		if short > 0:
			need.append("%d %s" % [short, Items.display_name(item)])
	if not need.is_empty():
		out += "  ·  need " + ", ".join(need)
	return out


func _process(delta: float) -> void:
	if menu_open():  # F1164 (owner, Dec 5): it sat on top of the J window's tabs
		visible = false
		_wait = 0.0
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.25
	var auth := GameAuthority.instance
	var ps: GameAuthority.PlayerState = auth.get_player(hud.peer_id) if auth and hud else null
	var boss: bool = hud != null and hud.boss_bar != null and hud.boss_bar.visible  # (the boss bar sits here)
	if ps == null or not FirstCards.hints_on or boss:
		visible = false
		return
	var now := Time.get_ticks_msec() / 1000.0
	var i := next_step(ps.seen)
	if _step >= 0 and i > _step and _step < STEPS.size():  # just ticked one off
		text = "✓  " + Items.display_name(STEPS[i - 1][0])  # (the last one done, if several went at once)
		add_theme_color_override("font_color", DONE_COLOR)
		_tick_until = now + TICK_TIME
		_step = i
		visible = true
		return
	_step = i
	if now < _tick_until:
		return
	if i >= STEPS.size():
		visible = false
		return
	text = goal_text(i, ps.inventory)
	add_theme_color_override("font_color", UiKit.TEXT)
	visible = true
