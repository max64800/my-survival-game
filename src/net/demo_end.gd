class_name DemoEnd
extends Node
## F311: the end of the Steam Next Fest demo (docs/design/DEMO-PLAN.md). A helper of the GameAuthority, only made in
## the demo (Demo.on()). Same co-op pattern as DungeonKeys: the host decides, then everyone hears it (_ev_end).
## The demo ends, whichever comes first, when:
##  - "beaten": the last open dungeon's boss (Pell's Dig) is beaten (GameAuthority.quest_boss_beaten). Then the
##    "Thanks for playing" screen shows and the group may keep exploring the demo area (the clock stops for good).
##  - "time": the world reaches Demo.MINUTES of play (world_state.played, the host's clock, saved with the world).
##    Then the screen shows and its button saves and goes back to the menu. Loading that world again ends it again.
## Saved in world_state.demo_end ("" while the demo is still going).

const CHECK_EVERY := 1.0
const WARN_AT := [10.0, 1.0]  ## minutes left when everyone gets a line on their screen

var auth: GameAuthority
var screen: CanvasLayer  ## the "Thanks for playing" screen, while it shows
var play_started := false
var _pending_reason := ""
var _timer := 0.0


func _ready() -> void:
	auth = get_parent()


func _process(delta: float) -> void:
	if not play_started or not auth.is_host() or ended():
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = CHECK_EVERY
		tick()


func ended() -> bool:
	return String(auth.world_state.get("demo_end", "")) != ""


## Host: has the demo ended yet? (also called once a second from _process)
func tick() -> void:
	if ended():
		return
	var beaten: Array = auth.world_state.get("quest", {}).get("beaten", [])
	if beaten.has(Demo.last_dungeon()):
		_ev_end.rpc("beaten")
		return
	var played := float(auth.world_state.get("played", 0.0))
	var left := Demo.time_left(played)
	if left <= 0.0:
		_ev_end.rpc("time")
		return
	for m in WARN_AT:  # (the line shows in the one second that crosses the mark)
		if left <= m * 60.0 and left > m * 60.0 - CHECK_EVERY:
			for pid in auth.players:
				auth.tell(pid, "The demo ends in %d minute%s." % [int(m), "" if m == 1.0 else "s"])


@rpc("authority", "call_local", "reliable")
func _ev_end(reason: String) -> void:
	auth.world_state.demo_end = reason
	if play_started:
		show_screen(reason)
	else:
		_pending_reason = reason


## Everyone: wait until the loading screen is gone before taking the cursor.
func start_play() -> void:
	play_started = true
	if _pending_reason != "":
		show_screen(_pending_reason)
		_pending_reason = ""
	else:
		check_on_join()
	if auth.is_host():
		tick()


## Everyone: a friend joining a world whose demo has run out sees the screen too (called after the world arrives).
func check_on_join() -> void:
	if play_started and String(auth.world_state.get("demo_end", "")) == "time":
		show_screen("time")


## The "Thanks for playing! Wishlist Dwarves Never Fall" screen.
func show_screen(reason: String) -> void:
	if screen != null or DisplayServer.get_name() == "headless":
		return
	Controls.set_captured(false)
	screen = CanvasLayer.new()
	screen.name = "DemoEndScreen"
	screen.layer = 80
	screen.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(screen)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(centre)
	var panel := PanelContainer.new()
	UiKit.panel(panel, 32.0)
	centre.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(box)
	UiKit.title(box, "Thanks for playing!").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var why := "You beat the third dungeon: that's the end of the demo." if reason == "beaten" \
		else "The demo's %d minutes are up." % int(Demo.MINUTES)
	for line in [why, "Twelve dungeons, the King's quest and much more wait in the full game.",
			"Wishlist Dwarves Never Fall on Steam to hear when it comes out."]:
		var l := UiKit.label(box, line, 17)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var wish := UiKit.gold_button(Button.new(), 18)
	wish.name = "Wishlist"
	wish.text = "Wishlist on Steam"
	wish.pressed.connect(open_store)
	row.add_child(wish)
	var go := UiKit.dark_button(Button.new(), 16)
	go.name = "Leave"
	go.text = "Keep exploring" if reason == "beaten" else "Back to the menu"
	go.pressed.connect(_on_leave.bind(reason))
	row.add_child(go)
	wish.grab_focus.call_deferred()


## The full game's store page: in the Steam overlay if it's there, else the web browser.
func open_store() -> void:
	var main := get_tree().current_scene
	var steam: Object = main.session.steam if main != null and "session" in main and main.session != null else null
	if steam != null and steam.isOverlayEnabled():
		steam.activateGameOverlayToStore(Demo.FULL_APP_ID, 0)
	else:
		OS.shell_open(Demo.STORE_URL)


func _on_leave(reason: String) -> void:
	if reason == "beaten":
		screen.queue_free()
		screen = null
		var game := get_tree().current_scene
		if game != null and game.has_method("menu_wants_cursor"):
			Controls.set_captured(not game.hud.is_paused() and not game.menu_wants_cursor())
		else:
			Controls.set_captured(true)
		return
	var main := get_tree().current_scene
	if main != null and main.has_method("pause_action"):
		main.pause_action("menu")  # (saves, leaves the group, back to the start menu)
