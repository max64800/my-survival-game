extends Node3D
## Starts a game: makes the cave, the glow, the referee, the dwarf(s) and the screen.
##
## With no extras it shows the start menu. Command-line extras (after "--"):
##   seed=1234          a specific cave
##   host               host a direct (IP) co-op game right away
##   join=127.0.0.1     join a direct co-op game right away
##   port=24570         network port for host/join
##   autopilot          scripted solo test run (see src/debug/autopilot.gd)
##   netcheck           scripted co-op test run (see src/debug/netcheck.gd)
##   shots=folder       where autopilot screenshots go

var seed := 0
var world: World
var glow: GlowField
var cave_life: CaveLife
var place_ghost: PlaceGhost
var _clutter: Clutter
var _curtains: RootCurtains
var _pillars: RootPillars
var _groves: GlowGroves
var _boulders: Boulders
var _solid_viewer: VoxelViewer  ## grown gradually after spawn, see World.collision_ramp
var _collision_ramp_t := 0.0
var authority: GameAuthority
## The dev "Test the dungeon" start (owner, Nov 19): only what the dungeon needs. No crystals, plants, pebbles, trees,
## ruins or cave creatures are planned (much faster), and you start (and wake after dying) at the dungeon's door.
var dungeon_test := false
var dungeon_test_layout := CaveMaker.DUNGEON_ONLY  ## which dungeon test world (DUNGEON_ONLY_2 = Lampwick Drift)
## The dev "Ruins" test worlds (owner, Nov 21; RuinTests): dungeon_test is on too (nothing else is planned), the cave
## holds only this ruin, and opening its Rebuilding Chest rebuilds it at once (in wood if ruin_test_wood).
var ruin_test := ""
var ruin_test_wood := false
var dwarf: Dwarf
var hud: Hud
var _dev_items: DevItems  ## F8 in dev builds: any item into your bag (owner, Nov 19)
var free_cam: FreeCam  ## F4 in dev builds: fly the camera alone for screenshots (F1137)
var session: Session
var players_root: Node3D
var _ready_to_play := false
var _load_started_ms := -1
var _look_warmup: LookWarmup  ## F748: the last loading step (draws every look once)
var _ruin_preload: RuinPreload  ## F748 part 2: builds a new world's ruins behind the loading screen
var _away := false  ## Alt+Tabbed out with the mouse in the game (F228)
var _menu: Node
var world_file := ""  ## the save file of the world being played (F87)
var world_name := ""
var player_slots := {1: 0}  ## peer id -> player number (0 = host, positive = friend)
var player_keys := {}  ## host: peer id -> saved Steam or direct-IP identity
var player_faces := {}  ## (F737) peer id -> the face that friend picked (DwarfFace), as the host approved it
var _monsters := true
var _saving := true  ## off for robot test runs
var _autosave := 300.0
var _jungle_kit := false  ## "-- jungle": start at the jungle gate with copper tools (for testing)
## Test robots and test kits start in the big cavern with tools, like before.
## Real games start in the small room with nothing (feedback F10/F11).
var _robot_run := false
## Cave layout for brand-new worlds (F211). Saves and friends' games use the layout they were made with.
var _new_layout := CaveMaker.LAYOUT_DEFAULT
var _loaded := {}  ## the save we started from (friends' dwarfs are restored from it when they rejoin)


func _ready() -> void:
	Controls.setup()
	SoundSettings.load_and_apply()
	FirstCards.load_setting()  # "Hints and cards" on / off (F870)
	GraphicsSettings.load_and_apply()  # Potato..Ultra, remembered on this computer (owner, Nov 19)
	seed = randi() % 1000000
	session = Session.new()
	session.name = "Session"
	add_child(session)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.connected_to_server.connect(_send_hello)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	session.connection_failed.connect(_on_connection_failed)

	var mode := "menu"
	var address := ""
	var port := Session.DEFAULT_PORT
	var debug_script := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed="):
			seed = arg.trim_prefix("seed=").to_int()
			if mode == "menu":
				mode = "solo"
		elif arg == "host":
			mode = "host"
		elif arg.begins_with("join="):
			mode = "join"
			address = arg.trim_prefix("join=")
		elif arg.begins_with("port="):
			port = arg.trim_prefix("port=").to_int()
		elif arg == "autopilot":
			debug_script = "res://src/debug/autopilot.gd"
			_saving = false
			_monsters = false  # random critters at the start would eat the robot's swings; it spawns its own
			if mode == "menu":
				mode = "solo"
		elif arg == "netcheck":
			debug_script = "res://src/debug/netcheck.gd"
			_monsters = false
			_saving = false
		elif arg == "nomonsters":
			_monsters = false
		elif arg == "jungle":
			_jungle_kit = true
			if mode == "menu":
				mode = "solo"
		elif arg == "continue":
			mode = "continue"
		elif arg.begins_with("art="):
			DwarfModel.art = arg.trim_prefix("art=")
		elif arg == "perfcheck":
			debug_script = "res://src/debug/perfcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "withmonsters":  # (F417, Dec 3: after a robot's flag, keep the creatures on, e.g. to time their thinking)
			_monsters = true
		elif arg.begins_with("rock="):
			CaveMaker.rock_style = arg.trim_prefix("rock=")  # compare rock styles (blocks, slabs, ledges, mixed)
		elif arg.begins_with("layout="):
			_new_layout = arg.trim_prefix("layout=").to_int()  # new worlds in an older cave layout (comparing)
		elif arg == "lookdev":
			debug_script = "res://src/debug/lookdev.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "artpreview":
			debug_script = "res://src/debug/artpreview.gd"
			_saving = false
		elif arg == "buildcheck":
			debug_script = "res://src/debug/buildcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "camcheck":  # photos of the see-through circle round the dwarf behind built walls (F807)
			debug_script = "res://src/debug/camcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "cindercheck":  # photos of Cinderhold's three star traps going off (F988); add dungeon12
			debug_script = "res://src/debug/cindercheck.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "glowcheck":  # photos of the dwarf from behind, the lantern's glow on him off and on (F1332)
			debug_script = "res://src/debug/glowcheck.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "dungeoncam":  # photos of the camera with his back to a dungeon wall and to rock (F766)
			debug_script = "res://src/debug/dungeoncam.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "democheck":  # F311: photos of a demo-sealed dungeon door and the demo's end screen (add demo=1 dungeon4)
			debug_script = "res://src/debug/democheck.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "menucheck" or arg == "guidecheck":  # photos of the bag, Workbench, chest and build menu (F187, F709)
			debug_script = "res://src/debug/%s.gd" % arg  # (guidecheck: F103's goal line + ingredient hover note)
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "kitcheck":
			debug_script = "res://src/debug/kitcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "dungeontest":  # the start menu's dev "Test the dungeon" button, without the menu (robots)
			debug_script = "res://src/debug/dungeon_test_start.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg.begins_with("ruintest="):  # the start menu's dev "Ruins" buttons, without the menu (robots): ruintest=tower
			_start_ruin_test(arg.trim_prefix("ruintest="))
			debug_script = "res://src/debug/ruin_test_start.gd"
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "ruinwood":  # with ruintest=: the menu's "Wood" button
			ruin_test_wood = true
		elif arg == "arenatest":  # the start menu's dev "Monster Arena" button, without the menu (robots)
			debug_script = "res://src/debug/monster_arena.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "ironking":  # the Iron King's moves test (F981): src/debug/iron_king_show.gd
			debug_script = "res://src/debug/iron_king_show.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "kingsguard":  # the King's Guard looks show (F985): src/debug/kings_guard_show.gd
			debug_script = "res://src/debug/kings_guard_show.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "dungeon2":  # with dungeontest: the menu's "Dungeon 2" (Lampwick Drift's test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_2
		elif arg == "dungeon3":  # with dungeontest: the menu's "Dungeon 3" (Old Pell's Diggings' test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_3
		elif arg == "dungeon4":  # with dungeontest: the menu's "Dungeon 4" (Mossprop Workings' test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_4
		elif arg == "dungeon5":  # with dungeontest: the menu's "Dungeon 5" (the Tomb of Hald Ironbrow's test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_5
		elif arg == "dungeon6":  # with dungeontest: the menu's "Dungeon 6" (the Quiet Barrows' test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_6
		elif arg == "dungeon7":  # with dungeontest: the menu's "Dungeon 7" (the Brassgate Vault's test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_7
		elif arg == "dungeon8":  # with dungeontest: the menu's "Dungeon 8" (the Hall of the Shieldbearers' test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_8
		elif arg == "dungeon9":  # with dungeontest: the menu's "Dungeon 9" (the Vigil of Orrin Stonejaw's test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_9
		elif arg == "dungeon10":  # with dungeontest: the menu's "Dungeon 10" (Emberdeep Forge's test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_10
		elif arg == "dungeon11":  # with dungeontest: the menu's "Dungeon 11" (the Hammerfall Works' test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_11
		elif arg == "dungeon12":  # with dungeontest: the menu's "Dungeon 12" (Cinderhold Foundry's test world)
			dungeon_test_layout = CaveMaker.DUNGEON_ONLY_12
		elif arg == "captaincheck":  # photos of the Vault Captain's shield in each move; checks "blocked" matches it (F1387)
			debug_script = "res://src/debug/captaincheck.gd"
		elif arg == "minercheck":  # photos of the skeleton miners lying, rising, running, swinging, turning to stone
			debug_script = "res://src/debug/minercheck.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "ghostcheck":  # photos of the dungeon ghosts floating, swinging their maces, fading away (Ghost)
			debug_script = "res://src/debug/ghostcheck.gd"
			dungeon_test = true
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "climbcheck":  # photos of creatures on a ceiling, and a snail knocked down (F474/F475)
			debug_script = "res://src/debug/climbcheck.gd"
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "shaftcheck":  # pictures inside a few old mineshafts, then climbs a ladder shaft (F983)
			debug_script = "res://src/debug/shaftcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "mapcheck":  # pictures of the map: markers, the name card, the compass, flying (F1167-F1170)
			debug_script = "res://src/debug/mapcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "beaconcheck":  # pictures of a few landmark beacons, then walks up to one (F970)
			debug_script = "res://src/debug/beaconcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "laddercheck":  # with ruintest=: climbs every ruin ladder and says if the dwarf gets off at the top (F845)
			debug_script = "res://src/debug/laddercheck.gd"
			_saving = false
			_monsters = false
		elif arg == "stuncheck":  # photos of your dwarf's stun: the warning, the fall, the get-up (F1133)
			debug_script = "res://src/debug/stuncheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "jumpcheck":  # photos of a sprinting long jump, shot by shot, to check the jump pose (F807)
			debug_script = "res://src/debug/jumpcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "dashcheck":  # a held dodge/dash roll, shot by shot, to check the roll animation matches the real distance (F798)
			debug_script = "res://src/debug/dashcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "dungeoncheck":  # photos of the first dungeon (Mossgate Hold)
			debug_script = "res://src/debug/dungeoncheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "spirecheck":  # photos of the Lantern Spire (F479; moves the dwarf there so it gets built)
			debug_script = "res://src/debug/spirecheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "outpostcheck":  # photos of the Fallen Outpost (moves the dwarf there so it gets built)
			debug_script = "res://src/debug/outpostcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "towercheck":  # F254: photos of the ruined watchtower in the first cave
			debug_script = "res://src/debug/towercheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "steamshots":  # Steam store pictures (Nov 18): dwarf + tower + stars, beetle, snail
			debug_script = "res://src/debug/steamshots.gd"
			_saving = false
			if mode == "menu":
				mode = "solo"
		elif arg == "ruincheck":
			debug_script = "res://src/debug/ruincheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "startcheck":
			debug_script = "res://src/debug/startcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "skillscheck":  # photos of the K window (perk tree, owner's mock-up Nov 19)
			debug_script = "res://src/debug/skillscheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "turncheck":  # F397: Q / E turn stations 5° a tap, smoothly while held
			debug_script = "res://src/debug/turncheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "aimcheck":  # F452: photos of the over-the-shoulder aim camera
			debug_script = "res://src/debug/aimcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "gemcheck":  # Gem Bench combining, gem tooltips, poison/fire badges, fire through a block (Nov 20)
			debug_script = "res://src/debug/gemcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "trailcheck":  # F870 step 5: photos of the old dirt path, its stones, track and a fallen torch
			debug_script = "res://src/debug/trailcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "embercheck" and ClaudeTest.active():
			debug_script = "res://src/debug/ember_check.gd"
			_saving = false
			_monsters = false
			mode = "solo"
		elif arg == "cavecheck":  # F404-F407 + F350: photos of the cave floor, Root Trees, Rebuilding Chest, swarm
			debug_script = "res://src/debug/cavecheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "bagcheck":  # F825/F826: photos of the bag window, the worn E, the putting-on ring, Q-throw
			debug_script = "res://src/debug/bagcheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg == "carrycheck":  # F793: photos of the weight dial light / heavy / overloaded
			debug_script = "res://src/debug/carrycheck.gd"
			_saving = false
			_monsters = false
			if mode == "menu":
				mode = "solo"
		elif arg.begins_with("savecheck"):
			debug_script = "res://src/debug/savecheck.gd"
	# (startcheck is a robot too, but it plays the real new-game start on purpose.)
	_robot_run = (debug_script != "" and not debug_script.ends_with("startcheck.gd")) or _jungle_kit
	if debug_script.ends_with("perfcheck.gd") and OS.get_cmdline_user_args().has("menubench") and ClaudeTest.active():
		# Exercise the normal spawn, quests and ruins. Keep robot input and isolated saves.
		mode = "menu"
		_robot_run = false
	# Every test robot (startcheck too) leaves the real mouse alone (F27), and its window
	# never takes the keyboard/mouse focus from whatever the owner is doing.
	Controls.robot = debug_script != ""
	# Slowdowns and freezes go into the log (owner, Nov 17). A person's game says so on its first line, so the
	# recorder copies this log and not a test robot's (they all write to the same log folder).
	add_child(FreezeWatch.new())
	add_child(NanWatch.new())  # writes the first "broken number" things to the log (Claude, Nov 19)
	# A game Claude starts to test something (claude=... / muted) is never the owner's play log (owner, Nov 21),
	# or the recorder could copy a Claude test instead of the owner's real session.
	if not Controls.robot and not ClaudeTest.active():
		print("PLAYER GAME (not a robot) started ", Time.get_datetime_string_from_system())
		FreezeWatch.open_player_file()
	elif ClaudeTest.active():
		print("CLAUDE TEST GAME (not the owner's) started ", Time.get_datetime_string_from_system())
	if Controls.robot:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	if debug_script != "":
		var dbg: Node = load(debug_script).new()
		dbg.name = "Debug"
		add_child(dbg)

	match mode:
		"menu":
			_show_menu()
		# F1145: also these starts work out the cave, crystals and roots on a helper thread first (the screen kept
		# drawing; before, the robot's start froze for 207 s in one frame on a busy PC).
		"solo":
			_with_loading(func(): start_game(seed), _plan_ahead_seed(seed), _new_layout)
		"continue":
			var data := SaveGame.newest()
			if data.is_empty():
				_with_loading(func(): start_game(seed), _plan_ahead_seed(seed), _new_layout)
			else:
				_with_loading(func(): start_game(data.seed, {}, data), int(data.seed), int(data.get("layout", 1)), WorldRules.from_snapshot(data.snap))
		"host":
			_with_loading(func():
				start_game(seed)
				session.host_direct(port), _plan_ahead_seed(seed), _new_layout)
		"join":
			_show_menu()
			_menu.call("set_status", "Connecting to %s…" % address)
			session.join_direct(address, port)


## What happened when a monster's attack reached us (only an ailment gets words now, F870).
func _on_defended(r: Dictionary) -> void:
	if dwarf and r.result == "hit":
		dwarf.model.react("hit")
	# (F870, owner Nov 25: no "Blocked / Dodged / Hit by" words: the thud, the ring and the red flash show it)
	if r.has("ailment"):
		var what: String = {"poison": "You are poisoned!", "burn": "You are burning!", "chill": "You are chilled!", "frozen": "You are frozen!"}.get(r.ailment, "")
		hud.show_toast(what + "  (" + r.name + ")", 2.0)


## A ruin test world (RuinTests): like the dungeon test (nothing else planned), its own layout with only that ruin.
func _start_ruin_test(key: String) -> void:
	var e := RuinTests.of_key(key)
	if e.is_empty():
		push_warning("No ruin test called %s (see RuinTests.LIST)" % key)
		e = RuinTests.LIST[0]
	ruin_test = String(e.key)
	dungeon_test = true
	dungeon_test_layout = int(e.layout)


func _show_menu() -> void:
	_menu = load("res://src/ui/start_menu.gd").new()
	add_child(_menu)
	# Making a world takes a few seconds: a loading screen with a bar shows first (owner, Nov 16).
	_menu.connect("play_alone", func(s: int, wname: String):
		var rules: Dictionary = _menu.world_rules()
		_close_menu()
		_with_loading(func(): _new_world(s, wname, rules), s if s > 0 else seed, _new_layout, rules))
	_menu.connect("test_dungeon", func():
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY))  # (no caves: owner, Nov 20)
	_menu.connect("test_arena", func():  # (owner, Nov 23: a flat floor with every creature standing still)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Arena Test")
			add_child(load("res://src/debug/monster_arena.gd").new()), seed, CaveMaker.DUNGEON_ONLY))
	_menu.connect("test_dungeon2", func():  # (owner, Nov 20, F477: Dungeon 2 = Lampwick Drift, the real second dungeon)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_2
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 2 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_2))
	_menu.connect("test_dungeon3", func():  # (owner, Nov 20: Dungeon 3 = Old Pell's Diggings)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_3
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 3 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_3))
	_menu.connect("test_dungeon4", func():  # (owner, Nov 21: Dungeon 4 = Mossprop Workings)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_4
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 4 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_4))
	_menu.connect("test_dungeon5", func():  # (owner, Nov 24: Dungeon 5 = the Tomb of Hald Ironbrow, F843)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_5
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 5 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_5))
	_menu.connect("test_dungeon6", func():  # (owner, Nov 25: Dungeon 6 = the Quiet Barrows, F906)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_6
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 6 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_6))
	_menu.connect("test_dungeon7", func():  # (owner, Nov 28: Dungeon 7 = the Brassgate Vault, F975)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_7
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 7 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_7))
	_menu.connect("test_dungeon8", func():  # (owner, Nov 28: Dungeon 8 = the Hall of the Shieldbearers, F977)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_8
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 8 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_8))
	_menu.connect("test_dungeon9", func():  # (owner, Nov 28: Dungeon 9 = the Vigil of Orrin Stonejaw, F980)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_9
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 9 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_9))
	_menu.connect("test_dungeon10", func():  # (owner, Nov 28: Dungeon 10 = Emberdeep Forge, F982)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_10
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 10 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_10))
	_menu.connect("test_dungeon11", func():  # (owner, Nov 28: Dungeon 11 = the Hammerfall Works, F984)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_11
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 11 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_11))
	_menu.connect("test_dungeon12", func():  # (owner, Nov 30: Dungeon 12 = Cinderhold Foundry, F988)
		_close_menu()
		dungeon_test_layout = CaveMaker.DUNGEON_ONLY_12
		_with_loading(func():
			dungeon_test = true
			_new_world(seed, "Dungeon 12 Test")
			add_child(load("res://src/debug/dungeon_test_start.gd").new()), seed, CaveMaker.DUNGEON_ONLY_12))
	_menu.connect("test_ruin", func(key: String, wood: bool):  # (owner, Nov 21: a column of ruins beside the dungeons)
		_close_menu()
		_start_ruin_test(key)
		ruin_test_wood = wood
		_with_loading(func():
			_new_world(seed, "Ruin Test: %s" % RuinTests.of_key(key).get("name", key))
			add_child(load("res://src/debug/ruin_test_start.gd").new()), seed, dungeon_test_layout))
	_menu.connect("continue_game", func(data: Dictionary): _close_menu(); _with_loading(func(): start_game(data.seed, {}, data), int(data.seed), int(data.get("layout", 1)), WorldRules.from_snapshot(data.snap)))
	_menu.connect("host_world", func(data: Dictionary):
		_close_menu()
		_with_loading(func():
			start_game(data.seed, {}, data)
			session.host_direct(), int(data.seed), int(data.get("layout", 1)), WorldRules.from_snapshot(data.snap)))  # (F1145: planned on a helper thread too)
	_menu.connect("host_direct", func(s: int, wname: String):
		var rules: Dictionary = _menu.world_rules()
		_close_menu()
		_with_loading(func():
			_new_world(s, wname, rules)
			session.host_direct(), s if s > 0 else seed, _new_layout, rules))  # (F1145: planned on a helper thread too)
	_menu.connect("quit_game", func(): get_tree().quit())
	_menu.connect("join_direct", func(addr: String):
		_menu.call("set_status", "Connecting to %s…" % addr)
		session.join_direct(addr))
	_menu.connect("host_steam", func(s: int, wname: String):
		if session.host_steam():
			var rules: Dictionary = _menu.world_rules()
			_close_menu()
			_new_world(s, wname, rules))
	session.status_changed.connect(func(t: String): if _menu: _menu.call("set_status", t))


## Shows a loading screen first, waits two frames so it's really on screen, then does `job` (which
## freezes the game for a moment while the cave is made). The in-game bar takes over after that.
## `seed_hint`/`layout_hint`: the world about to be made. Its cave, crystals and plants are then worked out by a helper
## while this screen shows and its bar moves (owner, Nov 18: the game froze for ~30 s at "making the cave").
func _with_loading(job: Callable, seed_hint := 0, layout_hint := 0, rules := {}) -> void:
	_load_started_ms = Time.get_ticks_msec()
	var layer := CanvasLayer.new()
	layer.layer = 100
	var screen := LoadingScreen.new("Making your world…")  # (the same pictures and tips as the cave cover, F1097)
	layer.add_child(screen)
	add_child(layer)
	await get_tree().process_frame
	await get_tree().process_frame
	if seed_hint != 0:
		CaveMaker.use_layout(layout_hint)
		FreezeWatch.doing = "planning the cave (helper, screen moves)"
		var th := Thread.new()
		var models_ready := Semaphore.new()
		if th.start(_prefetch.bind(seed_hint, layout_hint, models_ready, rules)) == OK:
			# Publish both arrays once. Only the main thread touches the renderer.
			while th.is_alive() and not models_ready.try_wait():
				await get_tree().process_frame
			FreezeWatch.doing = "readying dungeon looks alongside cave decorations"
			await _warm_held_models()
			FreezeWatch.doing = "finishing cave decorations"
			while th.is_alive():
				await get_tree().process_frame
			th.wait_to_finish()
		else:
			_prefetch(seed_hint, layout_hint, null, rules)
			await _warm_held_models()
	job.call()
	held_models.clear()
	held_names.clear()
	layer.queue_free()


## F1145: the seed to plan ahead on the helper thread for a start without a save, or 0 = nothing to plan
## (the dungeon and ruin test worlds place no crystals or plants).
func _plan_ahead_seed(sd: int) -> int:
	return 0 if dungeon_test or ruin_test != "" else sd


## (helper thread) The slow planning for world `sd`, saved where start_game looks for it. (Static: a test times it.)
static func _prefetch(sd: int, layout: int, models_ready: Semaphore = null, rules := {}) -> void:
	var key := WorldRules.plan_key(sd, layout, rules)
	var t := [Time.get_ticks_msec()]  # (an array: a lambda can't change a plain number it captured)
	var took := func(what: String) -> void:  # F1146: the log says which plan is slow ("PLAN cave: 12.3 s")
		print("PLAN %s: %.1f s" % [what, (Time.get_ticks_msec() - t[0]) / 1000.0])
		t[0] = Time.get_ticks_msec()
	if not World._planned.has(key):
		World._planned[key] = CaveMaker.new(sd, 3, 12, 0, rules)
	var maker: CaveMaker = World._planned[key]
	took.call("cave")
	var mineshafts := MineshaftField.plan(maker)  # F1146: keep the plan for the model warm-up below.
	took.call("mineshafts")
	# F1146: the dungeons' and mineshafts' models read from the drive here, with their see-through copies; building
	# them did both while the loading screen was stuck (the ~28 s "making the cave" freeze on the Mac). Held until
	# start_game is done.
	var models := {MineshaftField.COLLAR: true, MineshaftField.RING: true, MineshaftField.LADDER: true}
	for d in maker.dungeons:
		models.merge(DungeonBuild.placements(d, DungeonBuild.load_plan(String(d.id))))
	for run: Dictionary in mineshafts.get("runs", []):
		models.merge(run)
	# F1320: request files in parallel when the renderer supports it reliably.
	# Concurrent imports can deadlock the macOS release renderer and initialize
	# the same RID twice on the dummy renderer. Keep those reads on this helper.
	var serial_loads := OS.get_name() == "macOS" or DisplayServer.get_name() == "headless"
	var asked: Array[String] = []
	for m in models:
		var path := "res://assets/models/" + String(m)
		if ResourceLoader.exists(path) and (serial_loads or ResourceLoader.load_threaded_request(path, "", true) == OK):
			asked.append(String(m))
	for m in asked:
		var path := "res://assets/models/" + m
		var res := ResourceLoader.load(path) if serial_loads else ResourceLoader.load_threaded_get(path)
		if res:
			held_models.append(res)
			held_names.append(m)  # (their see-through copies are made by the main thread: _warm_held_models)
	print("PLAN %d models" % asked.size())
	took.call("dungeon and mineshaft models")
	if models_ready:
		models_ready.post()
	# Both decorators use these same trees. Finish their shared input first.
	RootPillars.plan(maker)
	took.call("root pillars")
	var clutter_job := Thread.new()
	if models_ready and PlanCache.enabled and CaveMaker._style != CaveMaker.BLOCKS and OS.get_processor_count() >= 4:
		clutter_job.start(_plan_clutter.bind(maker))
	var spots := GlowPlacer.place(maker)
	took.call("crystals")
	CaveLife.prefetched[key] = CaveLife.cached_plan(maker, spots)
	took.call("plants")
	CaveWater.plan(maker, spots)  # F1146: puddles and mist too (~7 s on the Mac)
	took.call("puddles and mist")
	if clutter_job.is_started():
		clutter_job.wait_to_finish()
		took.call("remaining clutter wait")


# No scene tree or rendering calls. The normal builder reads this same plan,
# including the random state for hanging roots. A cache miss still builds normally.
static func _plan_clutter(maker: CaveMaker) -> void:
	var t := Time.get_ticks_msec()
	var planner := Clutter.new()
	planner._cached_plan(maker)
	planner.free()
	print("PLAN clutter (parallel): %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))


## F1146: models _prefetch read ahead, kept loaded until the game is built (then the built nodes hold what they use).
static var held_models: Array[Resource] = []
static var held_names: Array[String] = []


## F1146 (owner, Dec 5: "the longest loading ever, more than 5 min"): the held models' see-through copies, made here on
## the main thread a few at a time, so the loading screen keeps moving. On the helper each copy waited for the next
## frame to ask the graphics card (hundreds of them: 345 s at 60 fps); here it doesn't wait.
func _warm_held_models() -> void:
	var start := Time.get_ticks_msec()
	var t0 := start
	for i in held_models.size():
		DungeonBuild.warm_look(held_names[i], held_models[i] as PackedScene)
		if Time.get_ticks_msec() - t0 > 30:
			await get_tree().process_frame
			t0 = Time.get_ticks_msec()
	print("PLAN dungeon and mineshaft model looks (main thread, a few a frame): %.1f s" % ((Time.get_ticks_msec() - start) / 1000.0))


## A brand-new world: its own save file and name (F87).
func _new_world(s: int, wname: String, rules := {}) -> void:
	var sd := s if s > 0 else seed
	world_file = SaveGame.new_path(sd)
	world_name = wname if wname != "" else "Cave %d" % sd
	start_game(sd, {}, {}, rules)


## The Escape menu's buttons (F87).
func pause_action(what: String) -> void:
	match what:
		"resume":
			Controls.set_captured(true)
			hud.set_paused(false)
		"save":
			save_now()
		"menu":
			get_tree().paused = false
			save_now("Saved")
			_ready_to_play = false
			session.leave()
			get_tree().reload_current_scene()
		"quit":
			get_tree().paused = false
			save_now("Saved")
			get_tree().quit()
		"invite":  # Steam's own invite window, when you're hosting on Steam (F187)
			if session.lobby_id != 0 and session.steam_available():
				session.steam.activateGameOverlayInviteDialog(session.lobby_id)
			else:
				hud.show_toast("Host on Steam to invite friends from here. (Or friends join with your IP address.)", 4.0)


func _close_menu() -> void:
	if _menu:
		_menu.queue_free()
		_menu = null


## Builds the whole game. `snap` is the host's catch-up data when joining a friend;
## `save` is a save file's data when continuing.
func start_game(p_seed: int, snap: Dictionary = {}, save: Dictionary = {}, new_rules := {}) -> void:
	seed = p_seed
	# Which cave layout (F211): a save keeps its own (saves from before layouts existed = 1, the old
	# caves); a friend joining gets the host's; a new world gets CaveMaker.LAYOUT_DEFAULT.
	if not save.is_empty():
		CaveMaker.use_layout(int(save.get("layout", 1)))
	elif snap.has("layout"):
		CaveMaker.use_layout(int(snap.layout))
	else:
		CaveMaker.use_layout(dungeon_test_layout if dungeon_test else _new_layout)  # (the dungeon test: no caves, owner Nov 20)
	print("Cave seed: ", seed, " (cave layout ", CaveMaker.layout, ")")
	FreezeWatch.doing = "making the cave"
	# Bulk requests can block synchronous scene loads on macOS, even after
	# the cave helper has finished. The renderer warmup still runs before play.
	if OS.get_name() != "macOS":
		Look.start_preloading(["creatures"])  # F266/F417: creature looks read on helper threads, no freeze when one appears
		# F337: the things digging drops too (your first swing froze 10-25 ms reading the stone's model from the drive)
		for id in Mat.DROP_ITEM.values() + GlowPlacer.KINDS.values().map(func(k): return k.item) + ["rootwood", CaveLife.FIBER_DROP]:
			Look.start_loading("items", id)
	_make_environment()
	FreezeWatch.doing = "making the cave: rock"
	world = World.new()
	world.name = "World"
	add_child(world)
	var rules := WorldRules.read(new_rules) if snap.is_empty() and save.is_empty() else WorldRules.from_snapshot(save.snap if not save.is_empty() else snap)
	world.setup(seed, rules)
	FreezeWatch.doing = "making the cave: occluders"
	var occluders := RockOccluders.new()  # F795: invisible boxes deep in thick rock, so hidden caves aren't drawn
	occluders.name = "RockOccluders"
	world.add_child(occluders)
	occluders.build(world.maker, world)  # worked out on a helper thread; digs shrink them
	if not world.maker.dungeons.is_empty() and not (dungeon_test and "irontrial" in OS.get_cmdline_user_args()):
		FreezeWatch.doing = "making the cave: dungeons"
		var dbuild := DungeonBuild.new()  # the dungeons' root wood rooms, traps and furniture (owner, Nov 19)
		dbuild.maker = world.maker
		add_child(dbuild)
		if dungeon_test:
			var d0: Dictionary = world.maker.dungeons[0]
			var stand := DungeonMap.to_world(d0, Vector3(d0.map.mouth.x, 0.0, d0.map.mouth.y + float(d0.entry_out) + 5.0))
			var fl := world.maker.find_floor(stand.x, stand.z, stand.y + 3.0)
			world.maker.spawn_point = (fl if fl != Vector3.INF else stand) + Vector3.UP * 0.3
			world.maker.cavern_spawn = world.maker.spawn_point

	FreezeWatch.doing = "making the cave: glow field"
	glow = GlowField.new()
	glow.name = "Glow"
	add_child(glow)
	glow.rock = CaveLife.Rock.new(world.maker)  # crystals sit on the rock as it's drawn (F195)
	FreezeWatch.doing = "placing crystals and roots"
	var spots: Array[Dictionary] = []
	if not dungeon_test:
		spots = GlowPlacer.place(world.maker)  # (~6 s: worked out once, the plants below get a copy)
	glow.build(spots)

	FreezeWatch.doing = "placing pebbles and dripstone"
	var ground_snap := GroundSnap.new()  # puts floor things onto the real rock once it's built (owner, Nov 18: things floating)
	ground_snap.name = "GroundSnap"
	ground_snap.world = world
	add_child(ground_snap)
	_clutter = Clutter.new()  # pebbles, rocks, bones, twigs on the floors (only looks)
	_clutter.name = "Clutter"
	add_child(_clutter)
	if not dungeon_test: _clutter.build(world.maker, world)  # worked out on a helper thread while the rock loads
	var trail_decor := TrailDecor.new()  # old stones, broken track and fallen torches along the old dirt path (F870)
	trail_decor.name = "TrailDecor"
	add_child(trail_decor)
	if not dungeon_test: trail_decor.build(world.maker, world)

	FreezeWatch.doing = "hanging root curtains"
	_curtains = RootCurtains.new()  # thin roots hanging across some tunnel mouths, parting as you walk through (F189)
	_curtains.name = "RootCurtains"
	add_child(_curtains)
	if not dungeon_test: _curtains.build(world.maker, world)
	FreezeWatch.doing = "growing root pillars"
	_pillars = RootPillars.new()  # giant root pillars in some big caverns, chop them for wood (F189)
	_pillars.name = "RootPillars"
	add_child(_pillars)
	if not dungeon_test: _pillars.build(world.maker)
	const Ember = preload("res://src/art/ember42.gd")
	if "claude=ember42" in OS.get_cmdline_user_args() and not world.maker.rooms.is_empty() and Ember.accepts(seed, world.maker.made_layout, dungeon_test, world.maker.rooms[0].center):
		Ember.new().setup(world, _pillars)
	FreezeWatch.doing = "growing glow groves"
	var groves := GlowGroves.new()
	_groves = groves  # glowing forests in 1-2 big caverns per biome, their main light (owner, Nov 19)
	groves.name = "GlowGroves"
	add_child(groves)
	if not dungeon_test: groves.build(world.maker, _pillars.near)
	FreezeWatch.doing = "placing boulders"
	_boulders = Boulders.new()  # breakable boulders for stone (owner, Nov 18)
	_boulders.name = "Boulders"
	add_child(_boulders)
	if not dungeon_test: _boulders.build(world.maker, func(p: Vector3, r: float) -> bool: return _pillars.near(p, r) or groves.near(p, r))
	FreezeWatch.doing = "growing mushroom grass"
	var mush := MushroomGrass.new()  # tiny mushroom grass over most of the first cave's floor (owner, Nov 18)
	mush.name = "MushroomGrass"
	add_child(mush)
	if not dungeon_test: mush.build(world.maker, world, _pillars.trunks)
	FreezeWatch.doing = "puddles and mist"
	var water := CaveWater.new()  # puddles (rings under the drips) and low mist (F190)
	water.name = "CaveWater"
	add_child(water)
	if not dungeon_test: water.build(world.maker, spots)
	FreezeWatch.doing = "cave critters"
	var critters := CaveCritters.new()  # glowing beetles, moths, crickets near you (only looks, F190)
	critters.name = "CaveCritters"
	add_child(critters)
	critters.setup(world, glow)
	FreezeWatch.doing = "glow swarms"
	var swarms := GlowSwarms.new()  # packs of glowing motes drifting through the caves (owner, Nov 18)
	swarms.name = "GlowSwarms"
	add_child(swarms)
	if not dungeon_test: swarms.build(world.maker, _pillars.trunks())

	FreezeWatch.doing = "planting moss and ferns"
	cave_life = CaveLife.new()  # moss, grass, small roots, lichen, ferns in patches (only looks; F188)
	cave_life.name = "CaveLife"
	add_child(cave_life)
	if not dungeon_test: cave_life.build(world.maker, spots.duplicate(true), world, true)  # placed in the background while the cave loads

	FreezeWatch.doing = "placing the cave's places"
	var pf := PoiField.new()
	pf.name = "Pois"
	add_child(pf)
	if not dungeon_test: pf.build(world.maker)
	FreezeWatch.doing = "setting up the game"
	var peephole := Peephole.make(world)
	if peephole:
		peephole.name = "Peephole"
		add_child(peephole)
	var kdoor := KingdomDoor.make(world.maker)  # F1129: the Kingdom Door in the start hall (layout 23)
	if kdoor:
		add_child(kdoor)

	var drops := Node3D.new()
	drops.name = "Drops"
	add_child(drops)

	authority = GameAuthority.new()
	authority.name = "Authority"
	authority.admitted_party_size = player_slots.size()
	authority.world = world
	authority.rules = rules
	authority.glow = glow
	authority.cave_life = cave_life
	authority.curtains = _curtains
	authority.pillars = _pillars
	authority.groves = _groves
	authority.boulders = _boulders
	authority.clutter = _clutter
	authority.drops_root = drops
	authority.poi_field = pf
	add_child(authority)
	var music := Music.new()  # the quiet solo music and the jingles (owner, Nov 25)
	music.auth = authority
	music.name = "Music"
	music.waiting = true  # F877: no music until you are in the world
	add_child(music)
	authority.add_child(RuinJunk.new(authority))  # the ruins' junk, on every computer (owner, Nov 20)
	FreezeWatch.doing = "setting up: mineshafts"
	var mines := MineshaftField.new()  # the old mineshafts' timber, junk and ladder shafts (F983)
	mines.name = "Mineshafts"
	add_child(mines)
	if not dungeon_test: mines.build(world.maker, authority)
	FreezeWatch.doing = "setting up: landmarks and wayposts"
	var beacons := Landmarks.new()  # the landmark beacons beside the old path (F970)
	beacons.name = "Landmarks"
	add_child(beacons)
	beacons.build(world.maker)
	var secret_walls := SecretCaves.new()  # F108: the cracked walls' glowing cracks and moss (layout 25)
	secret_walls.name = "SecretCaves"
	add_child(secret_walls)
	secret_walls.build(authority)
	var wayposts := Signposts.new()  # the old wayposts at the path's forks (F970 part 2)
	wayposts.name = "Signposts"
	add_child(wayposts)
	wayposts.build(world.maker)
	# (F1117, owner Dec 2: no breadcrumbs any more, neither the floor crystal rings nor the wall runes. The cave still
	# plans their spots so nothing else in a world moves; they're just never built.)
	beacons.set_found(authority.world_state.get("found", []))

	FreezeWatch.doing = "setting up: your dwarf"
	players_root = Node3D.new()
	players_root.name = "Players"
	cave_life.walkers = players_root  # grass and ferns lean away from every dwarf
	glow.walkers = players_root  # and so do the little mushrooms (F219)
	_curtains.walkers = players_root  # and the root curtains swing aside
	add_child(players_root)
	var ping := NetPing.new()  # F758: the connection bars over friends' names
	ping.name = "NetPing"
	ping.players = players_root
	add_child(ping)
	var stations_root := Node3D.new()
	stations_root.name = "Stations"
	add_child(stations_root)
	authority.stations_root = stations_root

	var me := multiplayer.get_unique_id()
	var you: Dictionary = snap.get("you", {})  # F1147: a friend rejoining: where they stood
	var you_pos: Vector3 = you.get("pos", Vector3.INF)
	dwarf = _spawn_dwarf(me, you_pos if you_pos != Vector3.INF else _spawn_spot(me), true)
	dwarf.set_physics_process(false)  # wait until the floor exists
	if KingdomDoor.instance and not _robot_run and not _jungle_kit:  # F1129: you wake looking at the Kingdom Door
		var u: Vector3 = world.maker.start.dir
		dwarf._yaw = atan2(u.x, u.z)
		dwarf.model.rotation.y = dwarf._yaw
	var fresh := snap.is_empty() and save.is_empty() and authority.is_host()
	authority.start_with_nothing = fresh and not _robot_run and not dungeon_test and not world.maker.start.is_empty()
	authority.add_player(me, dwarf, authority.is_host())
	# F1128: the quest starts by itself only where there's no Kingdom Door to touch (F1129: older worlds)
	authority.quest_auto = authority.is_host() and not _robot_run and not dungeon_test and ruin_test == "" and KingdomDoor.instance == null
	authority.monsters.enabled = (_monsters or dungeon_test) and ruin_test == ""  # (a ruin test world: no beetles)
	authority.builder.instant_ruins = not RuinTests.of_layout(world.maker.made_layout).is_empty()  # (never a real world)
	authority.monsters.dungeon_only = dungeon_test  # (the dungeon test: only the dungeon's own creatures)
	FreezeWatch.doing = "setting up: the save and chests"
	if not snap.is_empty():
		authority.load_snapshot(snap)
		if you.has("progress"):
			SaveGame.apply_player(authority.get_player(me), you)
		elif you.has("vitals"):
			authority.get_player(me).vitals.load_data(you.vitals)  # F1147: no free heal by rejoining
	elif not save.is_empty():
		_loaded = save
		world_file = str(save.get("path", world_file))
		world_name = SaveGame.world_name(save)
		authority.load_snapshot(save.snap)
		if save.players.has(0):
			SaveGame.apply_player(authority.get_player(me), save.players[0])
		if authority.is_host() and not dungeon_test:
			RuinTower.add_missing_chest(authority)  # older worlds: their tower gets its Rebuilding Chest (F350)
	elif authority.is_host():
		authority.seed_poi_loot()
		DungeonBuild.add_chests(authority, world.maker)  # the dungeons' chests with their loot and recipe stands
		# F748: `allruins` gives a robot run (like perfcheck) every ruin, to time building them during loading.
		var all_ruins := not _robot_run or OS.get_cmdline_user_args().has("allruins")
		# The ruined Stone Watchtower in the first cave (owner F254). Robot runs only with "ruin" (keeps their tests steady).
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("ruin=1") or OS.get_cmdline_user_args().has("towercheck")):
			authority.add_child(RuinTower.new(authority))
		# The Fallen Outpost, built when someone first comes near (owner, Nov 17). Robots: only with outpostcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("outpostcheck")):
			authority.world_state["outpost"] = "pending"
		# The Brewhall (owner, Nov 20, F479), the same way. Robots: only with brewhallcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("brewhallcheck")):
			authority.world_state["brewhall"] = "pending"
		# The Lantern Spire (owner, Nov 20, F479), the same way. Robots: only with spirecheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("spirecheck")):
			authority.world_state["spire"] = "pending"
		# The Hearth Manor (owner, Nov 22, F479), the same way. Robots: only with manorcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("manorcheck")):
			authority.world_state["manor"] = "pending"
		# The Prow Hall (owner, Nov 22, F656 + F657), the same way. Robots: only with prowcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("prowcheck")):
			authority.world_state["prow_hall"] = "pending"
		# The Twin Gate (owner, Nov 22, F479 + F656 + F657), the same way. Robots: only with twincheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("twincheck")):
			authority.world_state["twin_gate"] = "pending"
		# The Smeltery Terraces (owner, Nov 25, F845), the same way. Robots: only with smeltcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("smeltcheck")):
			authority.world_state["smeltery"] = "pending"
		# Brickcrown Keep (owner, Nov 25, F895), the same way. Robots: only with brickcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("brickcheck")):
			authority.world_state["brickcrown"] = "pending"
		# The Mine-head Works (owner, Nov 25, F899), the same way. Robots: only with minecheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("minecheck")):
			authority.world_state["minehead"] = "pending"
		# The Cliff Galleries (owner, Nov 26, F913), the same way. Robots: only with cliffcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("cliffcheck")):
			authority.world_state["cliff_galleries"] = "pending"
		# The Pillar Spiral (owner, Nov 28, F942), the same way. Robots: only with pillarcheck.
		if not dungeon_test and (all_ruins or OS.get_cmdline_user_args().has("pillarcheck")):
			authority.world_state["pillar_spiral"] = "pending"
		if ruin_test == "tower":  # a ruin test world: only its ruin (RuinTests)
			authority.add_child(RuinTower.new(authority))
		elif ruin_test != "":
			authority.world_state[ruin_test] = "pending"
		if authority.start_with_nothing:
			authority.spawn_start_items()
	if authority.is_host() and authority.world_state.has("outpost"):
		authority.add_child(RuinOutpost.new(authority))  # builds it when someone comes near (or marks its cavern)
	if authority.is_host() and authority.world_state.has("brewhall"):
		authority.add_child(RuinBrewhall.new(authority))
	if authority.is_host() and authority.world_state.has("spire"):
		authority.add_child(RuinSpire.new(authority))
	if authority.is_host() and authority.world_state.has("manor"):
		authority.add_child(RuinManor.new(authority))
	if authority.is_host() and authority.world_state.has("prow_hall"):
		authority.add_child(RuinProwHall.new(authority))
	if authority.is_host() and authority.world_state.has("twin_gate"):
		authority.add_child(RuinTwinGate.new(authority))
	if authority.is_host() and authority.world_state.has("smeltery"):
		authority.add_child(RuinSmeltery.new(authority))
	if authority.is_host() and authority.world_state.has("brickcrown"):
		authority.add_child(RuinBrickcrown.new(authority))
	if authority.is_host() and authority.world_state.has("minehead"):
		authority.add_child(RuinMinehead.new(authority))
	if authority.is_host() and authority.world_state.has("cliff_galleries"):
		authority.add_child(RuinCliffGalleries.new(authority))
	if authority.is_host() and authority.world_state.has("pillar_spiral"):
		authority.add_child(RuinPillarSpiral.new(authority))
	# F748 part 2 + F309 (owner, Nov 29 / Dec 5): the ruins near you are built behind the loading screen, the rest while
	# you play (nearest first, faster when someone heads for one), so you never see one appear. Any world with unbuilt
	# ruins (older saves too, owner Dec 5).
	if authority.is_host() and not dungeon_test and not OS.get_cmdline_user_args().has("noruinload"):
		_ruin_preload = RuinPreload.new(authority)
		_ruin_preload.players = players_root
		authority.add_child(_ruin_preload)
	if _jungle_kit:
		# Test kit: what you'd have after beating Orrumhal and Brask.
		var kit := authority.get_player(me).inventory
		for item in [["pickaxe_copper", 1], ["axe_copper", 1], ["sword_copper", 1], ["shield_copper", 1], ["crystal_blue", 20],
				["dish_hollowcap_stew", 3], ["waterskin_clean", 1]]:
			kit.add(item[0], item[1])

	var bm := BuildMode.new()
	bm.name = "BuildMode"
	bm.dwarf = dwarf
	dwarf.build_mode = bm
	place_ghost = PlaceGhost.new()  # see where a workbench/chest will go before placing it (F96)
	place_ghost.dwarf = dwarf
	add_child(place_ghost)
	var links := StationLinks.new()  # lines from station helpers to their station (owner, Nov 20)
	links.dwarf = dwarf
	links.ghost = place_ghost
	add_child(links)
	add_child(bm)

	hud = Hud.new()
	if not save.is_empty() and save.get("map", {}).size() > 0:
		hud.map_data.load_data(save.map)
	hud.build_mode = bm
	hud.pause_pressed.connect(pause_action)
	bm.message.connect(func(t: String): hud.show_toast(t, 5.0))
	authority.builder.message.connect(func(t: String): hud.show_toast(t, 4.0))
	dwarf.fight.message.connect(func(t: String, _c: Color): hud.show_toast(t, 1.5))
	authority.monsters.defended.connect(_on_defended)
	authority.hud_message.connect(func(t: String): hud.show_toast(t, 3.0))
	authority.lantern_refilled.connect(func(id: String, added: float, fuel: float) -> void:  # F953/F954: on the left
		if hud.pickup_feed:
			hud.pickup_feed.lantern_refilled(id, added, fuel))
	authority.learned_recipe.connect(func(r: String): hud.learned_cards.show_recipe(r))
	authority.quest_changed.connect(func(title: String, line: String): hud.show_quest(title, line))  # F1128
	authority.page_found.connect(func(page: String): ScrollReveal.open(hud, page))  # F1130: the king's page opens as a scroll
	authority.learned_blueprint.connect(func(w: String, page: String, why: String): hud.learned_cards.show_blueprint(w, page, why))
	hud.peer_id = me
	hud.seed_text = str(seed)
	add_child(hud)
	var hitbox_debug := HitboxDebug.new()
	hitbox_debug.set_dwarf(dwarf)
	add_child(hitbox_debug)
	FreezeWatch.doing = "loading the rock around you"


func _spawn_dwarf(peer_id: int, pos: Vector3, local: bool) -> Dwarf:
	var d := Dwarf.new()
	d.name = "Dwarf_%d" % peer_id
	d.peer_id = peer_id
	d.is_local = local
	d.color_index = player_slots.get(peer_id, 0)
	d.face = DwarfFace.mine() if local else player_faces.get(peer_id, "happy")
	d.set_multiplayer_authority(peer_id)
	players_root.add_child(d)
	d.global_position = pos
	d.set_respawn(pos)
	if local or authority.is_host():
		# The host loads the cave around every player, so it can judge their digging.
		var viewer := VoxelViewer.new()
		viewer.view_distance = World.VIEW_DISTANCE if local else 48
		viewer.requires_visuals = local
		if local:
			# Solid rock only as far as it's needed (owner, Nov 19, speed): building it costs 3-5x drawing it and runs
			# on the main thread. This viewer only draws; a second one makes solid rock out to where creatures roam.
			viewer.requires_collisions = false
			var solid := VoxelViewer.new()
			solid.view_distance = World.collision_ramp(0.0)  # grown in _process, see World.collision_ramp
			solid.requires_visuals = false
			solid.requires_collisions = true
			d.add_child(solid)
			_solid_viewer = solid
			_collision_ramp_t = 0.0
		d.add_child(viewer)
	if not local:
		var tag := Label3D.new()
		tag.text = player_name(peer_id)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.position = Vector3.UP * 1.75
		tag.font_size = 48
		tag.pixel_size = 0.005
		tag.outline_size = 12
		d.add_child(tag)
		var sig := Label3D.new()  # F758: their connection bars (NetPing)
		sig.name = "Signal"
		sig.text = NetPing.look(3)[0]
		sig.modulate = NetPing.look(3)[1]
		sig.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sig.position = Vector3.UP * 2.0
		sig.font_size = 36
		sig.pixel_size = 0.005
		sig.outline_size = 10
		d.add_child(sig)
	return d


## Friends appear in a little circle around the start point.
func _spawn_spot(peer_id: int) -> Vector3:
	var base := world.maker.cavern_spawn if _robot_run else world.maker.spawn_point
	if _jungle_kit:
		var gate: Dictionary = world.maker.pois_of("gate", "mossy")[0]
		base = world.maker.find_floor(gate.pos.x - 5.0, gate.pos.z, gate.pos.y + 1.5) + Vector3.UP
	if peer_id == 1:
		return base
	var a := float(peer_id % 7) * 0.9
	var p := base + Vector3(cos(a), 0, sin(a)) * 2.0
	return world.maker.find_floor(p.x, p.z, base.y + 2.0) + Vector3.UP


# ---------------------------------------------------------------- co-op

func player_name(peer_id: int) -> String:
	var n: int = player_slots.get(peer_id, -1)
	return "Host" if n == 0 else ("Friend %d" % n if n > 0 else "Friend")


## Steam identity always comes from the host transport.
func _peer_key(id: int) -> String:
	var peer := multiplayer.multiplayer_peer
	if peer and peer.has_method("get_steam64_from_peer_id"):  # (GodotSteam's peer; not yet tried with real accounts)
		var sid: int = peer.get_steam64_from_peer_id(id)
		if sid > 0:
			return "steam:%d" % sid
	return ""


## F772: a stable direct-IP profile, independent of the order friends connect.
## The host never accepts a Steam ID or a slot number from the client.
static func _direct_profile() -> String:
	const PATH := "user://direct_profile"
	if FileAccess.file_exists(PATH):
		var saved := FileAccess.get_file_as_string(PATH).strip_edges()
		if saved.length() == 64 and saved.is_valid_hex_number(false):
			return saved
	var token := Crypto.new().generate_random_bytes(32).hex_encode()
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(token)
		file.close()
	return token


## Slots are permanent save IDs, also used for bed ownership. The session
## limits simultaneous players, not the number of friends a world remembers.
func _slot_for(key: String) -> int:
	var saved: Dictionary = _loaded.get("players", {})
	var used := player_slots.values()
	if key != "":
		for slot in saved:
			if int(slot) > 0 and str(saved[slot].get("key", "")) == key:
				return -1 if used.has(slot) else int(slot)
	var n := 1
	while used.has(n) or (saved.has(n) and not saved[n].is_empty() and
			(not key.begins_with("direct:") or str(saved[n].get("key", "")) != "")):
		n += 1
	return n


func _on_peer_connected(id: int) -> void:
	get_tree().paused = false  # a friend came in: a paused world starts again (F239)
	if not multiplayer.is_server() or world == null:
		return
	# (F737) wait for the friend's hello with the face they picked before making their dwarf (the body is built once,
	# when he appears). A game that never says hello still gets in after a moment, as face 1.
	get_tree().create_timer(5.0).timeout.connect(func(): _admit(id, "happy"))


## Friend → host, as soon as they are connected: "this is the face I picked" (request; the host approves in _admit).
func _send_hello() -> void:
	_hello.rpc_id(1, DwarfFace.mine(), _direct_profile() if not multiplayer.multiplayer_peer.has_method("get_steam64_from_peer_id") else "")


@rpc("any_peer", "reliable")
func _hello(face: String, profile := "") -> void:
	if multiplayer.is_server():
		_admit(multiplayer.get_remote_sender_id(), face, profile)


## Host: let a friend in with their face (checked: only one of the 4 faces), and tell everyone.
func _admit(id: int, face: String, profile: String = "") -> void:
	if player_slots.has(id) or world == null or not id in multiplayer.get_peers():
		return  # already in (the hello came before the timer), or gone again
	var key := _peer_key(id)
	if key == "" and profile.length() == 64 and profile.is_valid_hex_number(false):
		key = "direct:" + profile.sha256_text()
	var slot := _slot_for(key)
	if slot < 1 or (key != "" and player_keys.values().has(key)):
		multiplayer.multiplayer_peer.disconnect_peer(id)
		return
	player_faces[id] = DwarfFace.valid(face)
	player_keys[id] = key
	player_slots[id] = slot
	var others := []
	for d in players_root.get_children():
		if d is Dwarf:  # dig sparkles live here too for a moment
			others.append([d.peer_id, d.global_position, d.face])
	var back: Dictionary = _loaded.get("players", {}).get(int(player_slots[id]), {})
	var snap := authority.snapshot()
	snap.layout = CaveMaker.layout  # the friend must make the same caves (F211)
	if back.has("vitals"):  # F1147: welcome back with the health, food and spot you left with (not a free heal)
		snap.you = back.duplicate(true)
		snap.you.erase("key")
	var pieces := pack_welcome([seed, snap, others, player_slots])
	for i in pieces.size():  # all sent now, reliable + in order: later messages (digs, _player_joined) land after the last piece
		_welcome_piece.rpc_id(id, i, pieces.size(), pieces[i])
	var pos: Vector3 = back.get("pos", Vector3.INF)
	if pos == Vector3.INF:
		pos = _spawn_spot(id)
	var puppet := _spawn_dwarf(id, pos, false)
	_player_joined.rpc(id, pos, player_slots, player_faces[id])
	var friend := authority.add_player(id, puppet, back.is_empty())
	if not back.is_empty():
		# Welcome back: the bag, skills, lantern, bed (F727), health and food (F1147) you had last time.
		SaveGame.apply_player(friend, back)
		authority._send_inventory(id)
		authority._progress_dirty[id] = true
	if hud:
		hud.show_toast("%s joined!" % player_name(id))


func _on_peer_disconnected(id: int) -> void:
	var d := players_root.get_node_or_null("Dwarf_%d" % id) if players_root else null
	if d:
		d.queue_free()
	if authority:
		var ps := authority.get_player(id)
		if ps and multiplayer.is_server() and player_slots.has(id):
			# Keep their dwarf for when they come back (and for the next save).
			if not _loaded.has("players"):
				_loaded.players = {}
			_loaded.players[player_slots[id]] = SaveGame.player_data(ps)
			_loaded.players[player_slots[id]].key = player_keys.get(id, "")
		authority.remove_player(id)
	if hud:
		hud.show_toast("%s left." % player_name(id))
	player_slots.erase(id)
	player_keys.erase(id)
	if authority:
		authority.admitted_party_size = player_slots.size()


func _on_server_disconnected() -> void:
	if hud:
		hud.show_toast("The host left the game.", 6.0)
	session.leave()
	await get_tree().create_timer(4.0).timeout
	get_tree().reload_current_scene()


func _on_connection_failed(reason: String) -> void:
	if _menu:
		_menu.call("set_status", reason)
	elif hud:
		hud.show_toast(reason, 6.0)


## F347: Steam drops one message over 512 KB, and a well-dug world is bigger, so the welcome goes in pieces.
const WELCOME_PIECE := 400_000


## The welcome as packed pieces. Piece 0 starts with the unpacked size (8 bytes) so the friend can unzip it.
static func pack_welcome(args: Array) -> Array[PackedByteArray]:
	var raw := var_to_bytes(args)
	var head := PackedByteArray()
	head.resize(8)
	head.encode_s64(0, raw.size())
	var data := head + raw.compress(FileAccess.COMPRESSION_ZSTD)
	var pieces: Array[PackedByteArray] = []
	for at in range(0, data.size(), WELCOME_PIECE):
		pieces.append(data.slice(at, at + WELCOME_PIECE))
	return pieces


## Friend: all pieces joined → the welcome's [seed, snap, others, slots], or [] if they don't add up.
static func unpack_welcome(data: PackedByteArray) -> Array:
	if data.size() < 8:
		return []
	var raw := data.slice(8).decompress(data.decode_s64(0), FileAccess.COMPRESSION_ZSTD)
	if raw.size() != data.decode_s64(0):
		return []  # cut short or broken
	var got = bytes_to_var(raw)
	return got if got is Array and got.size() == 4 else []


var _welcome_buf := PackedByteArray()
var _welcome_next := 0  ## the piece we wait for


@rpc("authority", "reliable")
func _welcome_piece(i: int, n: int, part: PackedByteArray) -> void:
	if i == 0:
		_welcome_buf = PackedByteArray()
	elif i != _welcome_next:
		return  # a piece out of step (can't happen on a reliable channel): wait for the next piece 0
	_welcome_buf.append_array(part)
	_welcome_next = i + 1
	if _menu:
		_menu.call("set_status", "Loading the world %d/%d…" % [i + 1, n])
	if i < n - 1:
		return
	var w := unpack_welcome(_welcome_buf)
	_welcome_buf = PackedByteArray()
	_welcome_next = 0
	if w.is_empty():
		_on_connection_failed("The world didn't load. Try joining again.")
		return
	_welcome(w[0], w[1], w[2], w[3])


## Host → a new friend (in pieces, above): here's the cave and everything that changed so far.
func _welcome(p_seed: int, snap: Dictionary, others: Array, slots: Dictionary) -> void:
	player_slots = slots
	_close_menu()
	start_game(p_seed, snap)
	for o in others:
		player_faces[o[0]] = DwarfFace.valid(String(o[2]) if o.size() > 2 else "happy")
		_spawn_dwarf(o[0], o[1], false)
	authority.scene_ready.rpc_id(1)


## Host → everyone: a friend arrived.
@rpc("authority", "reliable")
func _player_joined(id: int, pos: Vector3, slots: Dictionary, face: String) -> void:
	player_slots = slots
	if authority:
		authority.admitted_party_size = slots.size()
	player_faces[id] = DwarfFace.valid(face)
	if id == multiplayer.get_unique_id() or players_root == null or players_root.has_node("Dwarf_%d" % id):
		return
	_spawn_dwarf(id, pos, false)


# ---------------------------------------------------------------- look & feel

## Light, fog, colour and floating dust: all in src/art/ambience.gd.
func _make_environment() -> void:
	var amb := Ambience.new()
	amb.name = "Ambience"
	add_child(amb)


func _process(delta: float) -> void:
	if _solid_viewer != null:
		if is_instance_valid(_solid_viewer):
			_collision_ramp_t += delta
			_solid_viewer.view_distance = World.collision_ramp(_collision_ramp_t)
			if _collision_ramp_t >= World.COLLISION_RAMP_SECONDS:
				_solid_viewer = null  # full distance reached: stop touching it every frame
		else:
			_solid_viewer = null
	if world and _ready_to_play and saves_world() and authority.is_host():
		_autosave -= delta
		# F417: a big ruin builds a little each frame (~2 s). Saving halfway would store half a ruin, so wait for it.
		if _autosave <= 0.0 and not get_tree().has_group(RuinTower.BUILDING_GROUP):
			_autosave = 300.0  # every 5 minutes (spec 5.11)
			save_now("Autosaved")
	if _ready_to_play and _ruin_preload and _ruin_preload.done and OS.get_cmdline_user_args().has("ruinstime"):
		print("RUINSTIME %.1f s" % (Time.get_ticks_msec() / 1000.0))  # F309: every ruin stands (dev runs only)
		get_tree().quit()
		return
	if world == null or _ready_to_play:
		return
	if not is_instance_valid(dwarf):
		return  # F417: no dwarf yet (or it is gone): this line once failed 2219 times in a row
	var p := dwarf.global_position
	var area := AABB(p - Vector3(6, 6, 6), Vector3(12, 12, 12))
	# Loading bar: how much of the ground around you is ready (rings from 2 m out to 6 m).
	var rings_ready := 0
	for r in [2.0, 3.0, 4.0, 5.0, 6.0]:
		if world.terrain.is_area_meshed(AABB(p - Vector3.ONE * r, Vector3.ONE * r * 2.0)):
			rings_ready += 1
	var ready_part := rings_ready / 5.0
	if _ruin_preload:
		ready_part = (ready_part + _ruin_preload.progress()) * 0.5  # (F748: and how many of the near ruins stand)
	hud.set_loading_progress(0.15 + 0.85 * ready_part)
	if _ruin_preload and not _ruin_preload.nearby_done():
		FreezeWatch.doing = "building the ruins"
		return  # (F309: only the ones near you; the rest are built while you play)
	if world.terrain.is_area_meshed(area) and (dungeon_test or ((cave_life == null or cave_life.is_built()) and (_clutter == null or _clutter.is_built()))):
		# F748: still behind the loading screen, every different look is drawn once in each kind of light, so the
		# graphics card never stops to make one during play (`nowarm`: skip it, to compare).
		if _look_warmup == null and not OS.get_cmdline_user_args().has("nowarm"):
			FreezeWatch.doing = "warming up the looks"
			Look.finish_preloading()  # (the creature models: so they are warmed too)
			_look_warmup = LookWarmup.new()
			add_child(_look_warmup)
			_look_warmup.start(get_viewport().get_camera_3d(), get_node_or_null("Ambience") as Ambience)
		if _look_warmup and not _look_warmup.done:
			return
		if _look_warmup:
			_look_warmup.queue_free()
			_look_warmup = null
		_ready_to_play = true
		print("[%s] ready to play" % Time.get_time_string_from_system())
		if _ruin_preload:
			_ruin_preload.playing = true  # (F309: the rest of the ruins now build gently while you play)
			print("RUIN_PRELOAD %d ruins left to build while you play" % _ruin_preload.left())
		if OS.get_cmdline_user_args().has("loadtime"):  # F309: time a load, then close (dev runs only)
			print("LOADTIME %.1f s" % (Time.get_ticks_msec() / 1000.0))
			if not OS.get_cmdline_user_args().has("ruinstime"):  # (ruinstime: stay until every ruin stands)
				get_tree().quit()
				return
		# F417: a 1.4 s hitch lands right here in many sessions. Each piece is timed, and the first 3 s of play get
		# their own name in the watch log, so the next session says which part is slow.
		var t := Time.get_ticks_usec()
		Look.finish_preloading()
		FreezeWatch.time_part("creature looks", t)
		t = Time.get_ticks_usec()
		FreezeWatch.doing = "warming up rock chunks"
		RockShatter.warm_up(self)  # the first dig no longer hitches (owner, Nov 18)
		FreezeWatch.time_part("rock chunk warm-up", t)
		t = Time.get_ticks_usec()
		Fx.burst(self, Vector3(0, -5000, 0), Color.GRAY, 16, 4.0)
		FreezeWatch.time_part("dust warm-up", t)
		t = Time.get_ticks_usec()
		DigCracks.warm_up()  # F337: the crack pictures took ~40 ms on your first rock hit
		Sfx.warm_up(["dig_rock", "dig_soft", "dig_break", "swing", "pickup"])  # F337
		FreezeWatch.time_part("crack pictures", t)
		t = Time.get_ticks_usec()
		Sfx.warm_up(Sfx.COMBAT)
		FreezeWatch.time_part("combat sounds", t)
		t = Time.get_ticks_usec()
		dwarf.set_physics_process(true)
		hud.set_loading(false)
		if authority.demo_end:
			authority.demo_end.start_play()
		if _load_started_ms >= 0:
			print("LOAD request to controls: %d ms" % (Time.get_ticks_msec() - _load_started_ms))
			_load_started_ms = -1
		($Music as Music).waiting = false
		FreezeWatch.time_part("hiding the loading screen", t)
		FreezeWatch.doing = "first 3 seconds of play"
		get_tree().create_timer(3.0).timeout.connect(func(): FreezeWatch.doing = "playing")


## Dev test worlds (the menu's Dungeon and Ruin tests) are never saved, so no test saves pile up (owner, Nov 21).
func saves_world() -> bool:
	return _saving and not dungeon_test


## Saves now (host only). Shows a small note.
func save_now(note: String = "Saved") -> void:
	if not saves_world() or world == null or not authority.is_host():
		if dungeon_test and hud and note == "Saved":
			hud.show_toast("Test world: never saved", 2.0)
		return
	# F417: a big ruin builds a little each frame. A save (F5, quitting) first finishes it, so no save holds half a
	# ruin that would be built again on top when the world loads.
	for ruin in get_tree().get_nodes_in_group(RuinTower.BUILDING_GROUP):
		while is_instance_valid(ruin) and ruin.is_in_group(RuinTower.BUILDING_GROUP):
			ruin._process(0.0)
	var err := SaveGame.save(self)
	if hud:
		hud.show_toast(note if err == "" else "Save failed: " + err, 2.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _ready_to_play:
		save_now()  # saving when you quit (spec 5.11)
	# You switched to another program (Alt+Tab, clicked another window): let go of the mouse (F27),
	# but no pause menu, so screenshots of the game stay clean (F228). Coming back takes the mouse again.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not Controls.robot:
		if Controls.captured():
			Controls.set_captured(false)
			_away = true
		# The window can lose focus before controls are installed on startup.
		for action in ["run", "dodge"]:
			if InputMap.has_action(action):
				Input.action_release(action)
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and _away:
		_away = false
		if _ready_to_play and hud and not hud.is_paused() and not menu_wants_cursor():
			Controls.set_captured(true)


func _demo_end_visible() -> bool:
	return authority != null and authority.demo_end != null and authority.demo_end.screen != null


## A menu is open that you use with the mouse (bag, station, chest, build menu B, blueprint book, map, skills, dev).
## While one is, a click that misses its buttons or coming back from Alt+Tab never hides the cursor (F708, F633).
func menu_wants_cursor() -> bool:
	if _demo_end_visible():
		return true
	return hud.is_bag_open() or hud.is_build_menu_open() or hud.is_blueprints_open() or hud.is_map_open() 		or hud.is_skills_open() or hud.is_dev_menu_open() or (hud.box_panel != null and hud.box_panel.visible) 		or get_tree().get_nodes_in_group("cursor_menu").any(func(n): return n is CanvasItem and n.is_visible_in_tree())  # (F1313: the Monster Arena's F10 menu)


## E turns what you're placing to the right (Q to the left), but only when you aren't aiming at something to open,
## sit on or pick up: then E still does that (owner, Nov 19).
func _turn_with_e(info: Dictionary) -> bool:
	for k in ["seat", "pick_glow", "pick_strand", "box_id", "poi_id", "station", "door_uid", "bed_key"]:
		if info.has(k):
			return false
	var aimed := dwarf.aim()
	if not aimed.is_empty() and cave_life and cave_life.breakable_at(aimed.position) >= 0:
		return false
	if dwarf.build_mode and dwarf.build_mode.active():
		dwarf.build_mode.turn(-1)
		return true
	if place_ghost and place_ghost.visible:
		place_ghost.turn(-1)
		return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("screenshot"):
		take_screenshot()
	if event.is_action_pressed("quicksave") and _ready_to_play:
		save_now("Saved (F5)")
	if not _ready_to_play or _demo_end_visible():
		return
	if DevMenu.enabled() and event.is_action_pressed("dev_free_cam") and dwarf:
		toggle_free_cam()
		return
	if DevMenu.enabled() and event.is_action_pressed("dev_fly") and dwarf:
		dwarf.set_dev_fly(not dwarf.dev_fly)  # owner, Nov 17: fly around to see the whole cave
		hud.show_toast("Dev: flying (Space up, Ctrl down, Shift fast) · F6 to land" if dwarf.dev_fly else "Dev: walking again", 3.0)
		return
	if DevMenu.enabled() and (event.is_action_pressed("dev_items") or (event.is_action_pressed("pause") and _dev_items and _dev_items.visible)):
		# Item menu (owner, Nov 19): any item straight into your bag, no crafting needed.
		if _dev_items == null:
			_dev_items = DevItems.new()
			_dev_items.visible = false
			hud.add_child(_dev_items)
			_dev_items.resized.connect(func() -> void: _dev_items.position = (get_viewport().get_visible_rect().size - _dev_items.size) * 0.5)
		_dev_items.visible = not _dev_items.visible
		if _dev_items.visible:
			_dev_items.position = (get_viewport().get_visible_rect().size - _dev_items.size) * 0.5
		Controls.set_captured(not _dev_items.visible)
		get_viewport().set_input_as_handled()
		return
	if DevMenu.enabled() and event.is_action_pressed("dev_god") and dwarf:
		# God mode (owner, Nov 20: "not killable and not agro mobs"): no damage, full health, monsters ignore you.
		dwarf.dev_god = not dwarf.dev_god
		var me := authority.get_player(authority.local_peer_id()) if authority else null
		if me:
			me.vitals.god = dwarf.dev_god
		hud.show_toast("Dev: god mode (nothing hurts you, monsters ignore you, build anything free) · F9 to turn off" if dwarf.dev_god else "Dev: god mode off", 3.0)
		if hud.build_menu and hud.build_menu.visible:
			hud.build_menu.refresh()
		return
	if DevMenu.enabled() and event.is_action_pressed("dev_bright"):
		var amb: Ambience = get_node_or_null("Ambience")
		if amb:
			amb.set_dev_bright(not amb.dev_bright)
			hud.show_toast("Dev: all lights on · F7 to turn off" if amb.dev_bright else "Dev: normal light", 3.0)
		return
	if DevMenu.enabled() and (event.is_action_pressed("dev_menu") or (event.is_action_pressed("pause") and hud.is_dev_menu_open())):
		# Dev menu (owner, Nov 16): P with a Builder's Chest open fills it; otherwise P opens/closes the menu.
		var chest := hud.open_builder_chest()
		if chest >= 0 and event.is_action_pressed("dev_menu"):
			authority.builder.ask_dev_fill(chest)
			return
		var open_d := not hud.is_dev_menu_open()
		if open_d and hud.is_bag_open():
			_set_bag(false)
		hud.set_dev_menu_open(open_d)
		Controls.set_captured(not open_d)  # (F1166: closing it takes the mouse back)
		return
	if event.is_action_pressed("blueprints") or (event.is_action_pressed("pause") and hud.is_blueprints_open()):
		var open_v := not hud.is_blueprints_open() and hud.build_mode.active()
		hud.set_blueprints_open(open_v)
		Controls.set_captured(not open_v)  # (F1166: closing it takes the mouse back)
		return
	if event.is_action_pressed("build_menu") or (event.is_action_pressed("pause") and hud.is_build_menu_open()):
		var open_b := not hud.is_build_menu_open() and hud.build_mode.active()
		hud.set_build_menu_open(open_b)
		Controls.set_captured(not open_b)  # (F1166: closing it takes the mouse back)
		return
	if event.is_action_pressed("toggle_map") or (event.is_action_pressed("pause") and hud.is_map_open()):
		var open_map := not hud.is_map_open()
		hud.set_map_open(open_map)
		Controls.set_captured(not open_map)  # (F1166: closing it takes the mouse back)
		return
	var building := (dwarf.build_mode and dwarf.build_mode.active()) or (place_ghost and place_ghost.visible)
	for i in Progression.ABILITY_KEYS:  # active perks on Q / T / G (owner, Nov 27; F938)
		if event.is_action_pressed("ability_%d" % (i + 1)) and not (i == 0 and building):  # Q turns the piece instead
			var me := authority.get_player(authority.local_peer_id())
			var slots: Array = me.progress.ability_slots() if me else []
			if i < slots.size() and slots[i] != "":
				var cam := get_viewport().get_camera_3d()  # where you look: the brew flies there, the banner goes that way
				var look: Vector3 = dwarf.aim_far(GameAuthority.BREW_THROW).get("position", cam.global_position - cam.global_basis.z * 30.0)
				authority.ask_ability(slots[i], look)
			else:
				hud.show_toast("No ability on this key yet. Drag an active perk (diamond) onto it in the skills window (K).", 3.0)
			return
	if event.is_action_pressed("toggle_notes"):  # J: the same window, on the Notes tab (F870)
		if hud.is_skills_open() and hud.skills.tab != "notes":
			hud.skills.show_tab("notes")
		else:
			var open_notes := not hud.is_skills_open()
			hud.set_skills_open(open_notes, "notes")
			Controls.set_captured(not open_notes)
		return
	if event.is_action_pressed("toggle_skills") or (event.is_action_pressed("pause") and hud.is_skills_open()):
		var open := not hud.is_skills_open()
		hud.set_skills_open(open)
		Controls.set_captured(not open)
		return
	if event.is_action_pressed("pause"):
		if hud.is_bag_open():
			_set_bag(false)
		elif hud.is_paused():
			pause_action("resume")
		else:
			Controls.set_captured(false)
			hud.set_paused(true)
	elif event.is_action_pressed("toggle_bag"):
		_set_bag(not hud.is_bag_open())
	elif event.is_action_pressed("interact") and not hud.is_bag_open():
		var info := dwarf._aim_info()
		if _turn_with_e(info):
			return
		if info.has("seat"):  # a chair, stool or bench: sit down (move or jump to stand up)
			dwarf.sit_on(info.seat)
			return
		if info.has("bed_key"):  # F727: a free bed becomes yours (your wake-up spot); the host says yes or why not
			dwarf.model.react("use")
			authority.ask_claim_bed(info.bed_key)
			return
		if info.has("pick_strand"):  # a glowing vine (F569): E picks it, no swing needed
			dwarf.model.react("use")
			authority.ask_break_hanging("strand", str(info.pick_strand))
			return
		if info.has("pick_glow"):  # mushrooms, fiber, twigs, thin roots (owner, Nov 17: "picked up with E")
			dwarf.model.react("use")
			authority.ask_harvest(info.pick_glow)
			return
		var aimed := dwarf.aim()
		if not aimed.is_empty() and cave_life and cave_life.breakable_at(aimed.position) >= 0:
			dwarf.model.react("use")
			authority.ask_pick_plant(aimed.position)  # grass, ferns (fiber), small roots (wood)
			return
		if info.has("box_id") or info.has("poi_id") or info.has("station") or info.has("door_uid"):
			dwarf.model.react("use")  # reach out to open / touch it
		if info.has("door_uid"):
			authority.builder.ask_door(info.door_uid)
			return
		if info.has("kingdom_door"):  # F1129: touch the Kingdom Door (the host starts the quest)
			dwarf.model.react("use")
			authority.ask_touch_kingdom_door()
			return
		if info.has("dungeon_use") and DungeonBuild.instance:  # a dungeon's round door or the way out's lever
			dwarf.model.react("use")
			DungeonBuild.instance.ask_use(info.dungeon_use)
			return
		if info.has("loot_key") and authority.loot_props:  # lootable decor: take its items, it shows empty (LootProps)
			dwarf.model.react("use")
			authority.loot_props.ask_loot(info.loot_key)
			return
		if info.has("box_id"):
			# The lid swings open on its hinge and the menu opens with it (ChestOpen; owner F345). It shuts again when
			# the menu closes (BoxPanel).
			var bid: int = info.box_id
			var box: Dictionary = authority.storage.get_box(bid)
			if not box.is_empty() and is_instance_valid(box.node):
				ChestOpen.open(box.node)
				var dbi := DungeonBuild.instance  # (F975: Brassgate's treasury chests stab whoever opens them unshot)
				if dbi and is_instance_valid(dbi) and dbi.mine:
					var sp := dbi.mine.open_spikes_near((box.node as Node3D).global_position)
					if sp >= 0:
						dbi.ask_use(sp)
			hud.open_box(bid)
			Controls.set_captured(false)
			return
		if info.has("poi_id"):
			authority.ask_poi(info.poi_id)
			hud.show_toast("You take the rune. Carve it at a Rune Slab.", 4.0)
			return
		var st: Station = info.get("station")
		if st == null:
			st = authority.station_near(dwarf.global_position, 2.5)
		if st and st.kind == "farm_plot":
			# Ready: E picks it. Otherwise its menu opens: pick what to plant (F892, was: planted what you held).
			if st.crop_ripe():
				const CraftActivity := preload("res://src/ui/craft_activity.gd")
				var plot := st
				var crop := plot.crop
				CraftActivity.begin(hud, "harvest", crop, "", func():
					if is_instance_valid(plot) and plot.crop == crop and plot.crop_ripe():
						authority.ask_harvest_plot(plot.station_id, crop))
			else:
				hud.open_farm(st)
				Controls.set_captured(false)
			return
		if st and Station.WATER.has(st.kind):
			if st.water > 0:
				authority.ask_collect_water(st.station_id)
				hud.show_toast("You fill up with clean water.", 2.0)
			else:
				hud.show_toast("Still empty. It fills one bucket every few minutes." if st.under_drip else "No drips here! Place it under a dripping stalactite (look for falling drops).", 4.0)
			return
		if st and st.kind == "cooking_pot":  # the pot is part of the kitchen: cook at the fire under it
			var fire := Station.fire_under(st, authority.stations.values())
			if fire == null:
				hud.show_toast("Put the Cooking Pot on a campfire to cook stews.", 3.0)
				return
			st = fire
		elif st and st.kind == "stone_oven":
			var fire := Station.fire_near_oven(st, authority.stations.values())
			if fire == null:
				hud.show_toast("Place the Stone Oven near a campfire to unlock oven recipes.", 3.0)
				return
			if dwarf.global_position.distance_to(fire.global_position) > GameAuthority.STATION_REACH:
				hud.show_toast("Open the campfire near this oven to cook.", 3.0)
				return
			st = fire
		if st:
			hud.open_station(st)
			Controls.set_captured(false)
	elif event is InputEventMouseButton and event.pressed and not Controls.captured() and not menu_wants_cursor():
		Controls.set_captured(true)
		hud.set_paused(false)


func _set_bag(open: bool) -> void:
	hud.set_bag_open(open)
	Controls.set_captured(not open)


## F1137 (dev builds, F4): leave the dwarf and fly only the camera (HUD hidden), or snap back to him.
func toggle_free_cam() -> void:
	if is_instance_valid(free_cam) and not free_cam.is_queued_for_deletion():
		free_cam.leave()
		free_cam = null
		return
	free_cam = FreeCam.new(dwarf, hud)
	add_child(free_cam)


func take_screenshot(path: String = "") -> String:
	if path == "":
		DirAccess.make_dir_recursive_absolute("user://screenshots")
		path = "user://screenshots/shot_%s.png" % Time.get_datetime_string_from_system().replace(":", "-")
	get_viewport().get_texture().get_image().save_png(path)
	return ProjectSettings.globalize_path(path)


func is_ready_to_play() -> bool:
	return _ready_to_play
