extends TestCase
## The volume slider and Mute switch on the pause screen (feedback F15).

const TEST_PATH := "user://test_sound_settings.cfg"  ## never touches the real settings file


func test_mute_and_volume_change_the_sound_and_are_remembered() -> void:
	var bus := AudioServer.get_bus_index("Master")
	var old_v := SoundSettings.volume
	var old_m := SoundSettings.muted
	SoundSettings.set_muted(true, TEST_PATH)
	check(AudioServer.is_bus_mute(bus), "Mute really mutes")
	SoundSettings.set_muted(false, TEST_PATH)
	check(not AudioServer.is_bus_mute(bus), "and un-mutes")
	SoundSettings.set_volume(0.5, TEST_PATH)
	check_near(AudioServer.get_bus_volume_db(bus), linear_to_db(0.5), 0.01, "half volume")
	# Remembered: change it in memory, then load the saved file back.
	SoundSettings.volume = 1.0
	SoundSettings.load_and_apply(TEST_PATH)
	check_near(SoundSettings.volume, 0.5, 0.001, "volume came back from the saved file")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	SoundSettings.volume = old_v
	SoundSettings.muted = old_m
	SoundSettings.apply()


## The Settings panel's mouse speed (F187) is remembered too, and kept in a sane range.
func test_mouse_speed_is_remembered() -> void:
	var old := Controls.mouse_scale
	SoundSettings.set_mouse_scale(1.6, TEST_PATH)
	Controls.mouse_scale = 1.0
	SoundSettings.load_and_apply(TEST_PATH)
	check_near(Controls.mouse_scale, 1.6, 0.001, "mouse speed came back from the saved file")
	SoundSettings.set_mouse_scale(50.0, TEST_PATH)
	check(Controls.mouse_scale <= 3.0, "never absurdly fast")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	Controls.mouse_scale = old
	SoundSettings.load_and_apply()


## The Settings panel's camera shake slider (F695, owner Nov 22) is remembered and kept between 0 and 1.
func test_camera_shake_is_remembered() -> void:
	var old := SoundSettings.camera_shake
	SoundSettings.set_camera_shake(0.3, TEST_PATH)
	SoundSettings.camera_shake = 1.0
	SoundSettings.load_and_apply(TEST_PATH)
	check_near(SoundSettings.camera_shake, 0.3, 0.001, "camera shake came back from the saved file")
	SoundSettings.set_camera_shake(5.0, TEST_PATH)
	check_eq(SoundSettings.camera_shake, 1.0, "never more than full")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	SoundSettings.camera_shake = old
	SoundSettings.load_and_apply()


## F761: four sliders (main, music, effects, voice); effects and voice each get their own bus and are remembered.
func test_effects_and_voice_volume_are_remembered() -> void:
	var old_e := SoundSettings.effects_volume
	var old_v := SoundSettings.voice_volume
	SoundSettings.set_effects_volume(0.5, TEST_PATH)
	SoundSettings.set_voice_volume(0.25, TEST_PATH)
	var eb := AudioServer.get_bus_index(SoundSettings.EFFECTS_BUS)
	var vb := AudioServer.get_bus_index(SoundSettings.VOICE_BUS)
	check(eb >= 0 and vb >= 0, "there is an Effects bus and a Voice bus")
	check_near(AudioServer.get_bus_volume_db(eb), linear_to_db(0.5), 0.01, "half effects volume")
	check_near(AudioServer.get_bus_volume_db(vb), linear_to_db(0.25), 0.01, "quarter voice volume")
	SoundSettings.effects_volume = 1.0
	SoundSettings.voice_volume = 1.0
	SoundSettings.load_and_apply(TEST_PATH)
	check_near(SoundSettings.effects_volume, 0.5, 0.001, "effects volume came back from the saved file")
	check_near(SoundSettings.voice_volume, 0.25, 0.001, "voice volume came back from the saved file")
	var panel := SettingsPanel.new()
	tree.root.add_child(panel)
	await tree.process_frame
	check(panel.find_child("EffectsVolume", true, false) != null and panel.find_child("VoiceVolume", true, false) != null,
			"the Audio tab shows the Effects and Voice sliders")
	panel.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	SoundSettings.effects_volume = old_e
	SoundSettings.voice_volume = old_v
	SoundSettings.load_and_apply()


## F762 Comfort: view width, head bob and brightness are remembered and kept in range.
func test_comfort_settings_are_remembered() -> void:
	var old := [SoundSettings.fov, SoundSettings.head_bob, SoundSettings.brightness]
	SoundSettings.set_fov(90.0, TEST_PATH)
	SoundSettings.set_head_bob(false, TEST_PATH)
	SoundSettings.set_brightness(1.3, TEST_PATH)
	SoundSettings.fov = 72.0
	SoundSettings.head_bob = true
	SoundSettings.brightness = 1.0
	SoundSettings.load_and_apply(TEST_PATH)
	check_near(SoundSettings.fov, 90.0, 0.001, "view width came back from the saved file")
	check(not SoundSettings.head_bob, "head bob off came back")
	check_near(SoundSettings.brightness, 1.3, 0.001, "brightness came back")
	SoundSettings.set_fov(500.0, TEST_PATH)
	SoundSettings.set_brightness(0.0, TEST_PATH)
	check_eq(SoundSettings.fov, 100.0, "never a fish-eye view")
	check_eq(SoundSettings.brightness, 0.6, "never pitch black")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	SoundSettings.fov = old[0]
	SoundSettings.head_bob = old[1]
	SoundSettings.brightness = old[2]
	SoundSettings.load_and_apply()


## F759: a changed key works right away, is saved, comes back on the next start, swaps with a key it takes, and
## "Reset to default" brings the game's own keys back.
func test_changed_keys_are_saved_and_reset() -> void:
	Controls.set_key("jump", KEY_Z, TEST_PATH)
	check(InputMap.action_has_event("jump", Controls.event_for(KEY_Z)), "Z jumps now")
	check(not InputMap.action_has_event("jump", Controls.event_for(KEY_SPACE)), "Space no longer jumps")
	check_eq(Controls.key_name("jump"), "Z", "hints name the new key")
	Controls.set_key("dodge", KEY_Z, TEST_PATH)
	check_eq(Controls.codes("dodge"), [KEY_Z], "dodge took Z")
	check_eq(Controls.codes("jump"), [KEY_CTRL], "jump got dodge's old key, so nothing shares Z")
	Controls.set_key("dig", -MOUSE_BUTTON_XBUTTON1, TEST_PATH)
	check(InputMap.action_has_event("dig", Controls.event_for(-MOUSE_BUTTON_XBUTTON1)), "a mouse button works too")
	Controls.set_key("toggle_map", KEY_UP, TEST_PATH)
	check_eq(Controls.codes("move_forward"), [KEY_W], "walk forward lost only Up, W still walks")
	Controls.custom = {}
	Controls.setup(TEST_PATH)
	check_eq(Controls.codes("dodge"), [KEY_Z], "the changed keys came back from the saved file")
	Controls.set_key("pause", KEY_Z, TEST_PATH)
	check(InputMap.action_has_event("pause", Controls.event_for(KEY_ESCAPE)), "Esc can't be changed")
	Controls.reset_keys(TEST_PATH)
	check_eq(Controls.codes("jump"), [KEY_SPACE], "reset: Space jumps again")
	check(InputMap.action_has_event("move_forward", Controls.event_for(KEY_UP)), "reset: arrows walk again")
	var cfg := ConfigFile.new()
	cfg.load(TEST_PATH)
	check(not cfg.has_section("keys"), "reset leaves no changed keys in the file")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	Controls.setup()  # (back to this computer's own keys)


## F760 + F763: subtitles (on by default, a size, a dark box) and the interface size are remembered; the smallest
## interface size keeps text at the 12 px Steam Deck floor.
func test_subtitles_and_interface_size() -> void:
	var old := [SoundSettings.subtitles, SoundSettings.subtitle_size, SoundSettings.ui_size]
	check(SoundSettings.subtitles, "subtitles are on by default")
	SoundSettings.set_subtitles(false, 2, TEST_PATH)
	SoundSettings.set_ui_size(1.3, TEST_PATH)
	check_near(tree.root.content_scale_factor, 1.3, 0.001, "the interface grows right away")
	SoundSettings.subtitles = true
	SoundSettings.subtitle_size = 0
	SoundSettings.ui_size = 1.0
	SoundSettings.load_and_apply(TEST_PATH)
	check(not SoundSettings.subtitles, "subtitles off came back")
	check_eq(SoundSettings.subtitle_size, 2, "subtitle size came back")
	check_near(SoundSettings.ui_size, 1.3, 0.001, "interface size came back")
	check_near(tree.root.content_scale_factor, 1.3, 0.001, "and is used after loading")
	check(Subtitles.say("Dwarf", "Hello") == null, "no subtitles while they are off")
	SoundSettings.set_ui_size(0.5, TEST_PATH)
	check_eq(SoundSettings.ui_size, 1.0, "never smaller than the design size (text stays 12 px or more)")
	SoundSettings.set_ui_size(2.0, TEST_PATH)
	check_near(SoundSettings.ui_size, SoundSettings.UI_MAX, 0.001, "never so big the Settings box runs off a Steam Deck screen")
	SoundSettings.set_subtitles(true, 2, TEST_PATH)
	var s := Subtitles.say("Dwarf", "Mind the gap!")
	check(s != null and s.showing() == "Dwarf: Mind the gap!", "a voice line shows its words")
	check_eq(s.font_size(), Subtitles.SIZES[2], "in the chosen size")
	var box: StyleBoxFlat = s._box.get_theme_stylebox("panel")
	check(box.bg_color.a > 0.5 and box.bg_color.v < 0.1, "in a dark box")
	s.show_line("", "x", 0.05)
	await tree.create_timer(0.2).timeout
	check_eq(s.showing(), "", "the line goes away by itself")
	s.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	SoundSettings.subtitles = old[0]
	SoundSettings.subtitle_size = old[1]
	SoundSettings.ui_size = old[2]
	SoundSettings.load_and_apply()
