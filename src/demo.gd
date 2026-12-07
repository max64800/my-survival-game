class_name Demo
## The Steam Next Fest demo (F311, docs/design/DEMO-PLAN.md). One game, two builds: the "Windows Demo" export preset
## adds the custom feature "demo", and everything demo-only asks Demo.on().
## In the demo: dungeons 1-3 are open, 4-12 are sealed ("In the full game"); the demo ends when the 3rd dungeon's boss
## is beaten or after 90 minutes of play in that world (the host's clock, saved with the world); demo worlds save in
## their own folder, so they never mix with the full game's.
## Test it without exporting: run the game with `-- demo=1`.

const FULL_APP_ID := 5649350  ## Steam: "Dwarves Never Fall"
const DEMO_APP_ID := 5830440  ## Steam: "Dwarves Never Fall Demo" (made in Steamworks on Dec 7, 2026)
const OPEN_DUNGEONS := 3  ## the first 3 of DungeonList.LIST (Moss Gate, Lamp Tunnel, Pell's Dig)
const MINUTES := 90.0  ## the demo's play time per world
const SAVE_FOLDER := "user://demo_saves"
const STORE_URL := "https://store.steampowered.com/app/5649350/"

static var _on := -1  # (-1: not checked yet)


## Is this the demo build (or a test run with `demo=1`)?
static func on() -> bool:
	if _on == -1:
		_on = 1 if OS.has_feature("demo") or "demo=1" in OS.get_cmdline_user_args() else 0
	return _on == 1


## The Steam App ID this build starts Steam with.
static func steam_app_id() -> int:
	return DEMO_APP_ID if on() else FULL_APP_ID


## The dungeon (DungeonList id) is sealed in the demo.
static func dungeon_sealed(list_id: String) -> bool:
	if not on():
		return false
	for i in DungeonList.LIST.size():
		if DungeonList.LIST[i].id == list_id:
			return i >= OPEN_DUNGEONS
	return false


## The dungeon whose boss ends the demo (the last open one: Pell's Dig).
static func last_dungeon() -> String:
	return String(DungeonList.LIST[OPEN_DUNGEONS - 1].id)


## Seconds of play the demo world has left (world_state.played is the host's clock, saved with the world).
static func time_left(played: float) -> float:
	return maxf(0.0, MINUTES * 60.0 - played)
