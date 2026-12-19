class_name SettingsPanel
extends PanelContainer
## The Settings panel (owner F187 mock-up): sound volume, mute, mouse speed and graphics (owner, Nov 19), remembered on this
## computer (SoundSettings). Used by the start screen and the Escape menu. A Music slider sits under the main volume.
## F876 (owner, Nov 25: "like in normal games"): tabs along the top: Display, Audio, Controls, Gameplay.

signal dwarf_changed(face: String)
signal back_requested

const TABS := [["display", "Display"], ["audio", "Audio"], ["controls", "Controls"],
	["gameplay", "Gameplay"], ["dwarf", "Your Dwarf"]]
var tab := "display"
var in_world := false
var _pages := {}
var _tab_buttons := {}
var _scroll: ScrollContainer
var _page_title: Label


func _ready() -> void:
	add_theme_stylebox_override("panel", UiKit.menu_style("panel", 24))
	custom_minimum_size = Vector2(0, 535)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	var title := UiKit.label(header, "Settings", 32, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.heading_font())
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if in_world:
		var back := UiKit.menu_button(Button.new(), 16)
		back.text = "Back"
		back.pressed.connect(func(): back_requested.emit())
		header.add_child(back)
	var bar := HFlowContainer.new()
	bar.name = "Tabs"
	bar.add_theme_constant_override("h_separation", 6)
	bar.add_theme_constant_override("v_separation", 6)
	box.add_child(bar)
	var tabs := TABS.duplicate()
	if in_world:
		tabs.append(["world", "World"])
	for t in tabs:
		var key: String = t[0]
		var b := UiKit.menu_button(Button.new(), 16)
		b.name = "Tab_" + key
		b.text = t[1]
		b.custom_minimum_size.y = 40
		b.pressed.connect(show_tab.bind(key))
		bar.add_child(b)
		_tab_buttons[key] = b
	UiKit.divider(box)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(_scroll)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(body)
	_page_title = UiKit.label(body, "", 22, UiKit.AMBER)
	_page_title.add_theme_font_override("font", UiKit.heading_font())
	for t in tabs:
		var page := VBoxContainer.new()
		page.name = "Page_" + t[0]
		page.add_theme_constant_override("separation", 10)
		body.add_child(page)
		_pages[t[0]] = page
	var picker := DwarfPicker.new()
	picker.in_world = in_world
	_pages.dwarf.add_child(picker)
	picker.selected.connect(func(face: String): dwarf_changed.emit(face))
	var v: VBoxContainer = _pages.audio
	var sound := _row(v, "Sound")
	sound.name = "SoundBox"
	var vol := UiKit.slider(HSlider.new())
	vol.name = "Volume"
	vol.min_value = 0
	vol.max_value = 100
	vol.step = 5
	vol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vol.set_value_no_signal(SoundSettings.volume * 100.0)
	vol.value_changed.connect(func(x: float): SoundSettings.set_volume(x / 100.0))
	_meter(sound, vol, "%")
	var music := _row(v, "Music")
	var mus := UiKit.slider(HSlider.new())
	mus.name = "MusicVolume"
	mus.min_value = 0
	mus.max_value = 100
	mus.step = 5
	mus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mus.set_value_no_signal(SoundSettings.music_volume * 100.0)
	mus.value_changed.connect(func(x: float): SoundSettings.set_music_volume(x / 100.0))
	_meter(music, mus, "%")
	for e in [["Effects", "EffectsVolume", SoundSettings.effects_volume, SoundSettings.set_effects_volume],
			["Voice", "VoiceVolume", SoundSettings.voice_volume, SoundSettings.set_voice_volume]]:  # F761
		var sl := UiKit.slider(HSlider.new())
		sl.name = e[1]
		sl.min_value = 0
		sl.max_value = 100
		sl.step = 5
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.set_value_no_signal(e[2] * 100.0)
		var setter: Callable = e[3]
		sl.value_changed.connect(func(x: float): setter.call(x / 100.0))
		_meter(_row(v, e[0]), sl, "%")
	var mute := CheckButton.new()
	mute.name = "Mute"
	mute.text = "Mute"
	mute.focus_mode = Control.FOCUS_NONE
	mute.add_theme_color_override("font_color", UiKit.TEXT)
	mute.set_pressed_no_signal(SoundSettings.muted)
	mute.toggled.connect(func(m: bool): SoundSettings.set_muted(m))
	v.add_child(mute)
	UiKit.divider(v)  # F760: subtitles for voice lines, on by default
	var subs := CheckButton.new()
	subs.name = "Subtitles"
	subs.text = "Subtitles (words for voice lines)"
	subs.focus_mode = Control.FOCUS_NONE
	subs.add_theme_color_override("font_color", UiKit.TEXT)
	v.add_child(subs)
	var sub_size := OptionButton.new()
	sub_size.name = "SubtitleSize"
	sub_size.focus_mode = Control.FOCUS_NONE
	for n in Subtitles.NAMES:
		sub_size.add_item(n)
	_row(v, "Subtitle size").add_child(sub_size)
	var show_subs := func() -> void:
		subs.set_pressed_no_signal(SoundSettings.subtitles)
		sub_size.select(SoundSettings.subtitle_size)
	show_subs.call()
	subs.toggled.connect(func(on: bool): SoundSettings.set_subtitles(on, SoundSettings.subtitle_size))
	sub_size.item_selected.connect(func(i: int):
		SoundSettings.set_subtitles(SoundSettings.subtitles, i)
		Subtitles.say("", "This is how big the subtitles are.", 2.5))
	v = _pages.controls
	var mouse := _row(v, "Mouse speed")
	var ms := UiKit.slider(HSlider.new())
	ms.name = "MouseSpeed"
	ms.min_value = 25
	ms.max_value = 300
	ms.step = 5
	ms.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ms.set_value_no_signal(Controls.mouse_scale * 100.0)
	ms.value_changed.connect(func(x: float): SoundSettings.set_mouse_scale(x / 100.0))
	_meter(mouse, ms, "%")
	UiKit.divider(v)
	_build_controls(v)
	v = _pages.gameplay
	var parry := CheckButton.new()
	parry.text = "Parry timing cue"
	parry.set_pressed_no_signal(SoundSettings.parry_cue)
	parry.toggled.connect(func(on: bool):
		SoundSettings.parry_cue = on
		SoundSettings.save())
	v.add_child(parry)
	if in_world and GameAuthority.instance:
		var auth := GameAuthority.instance
		var panel := WorldRulesPanel.new()
		_pages.world.add_child(panel)
		panel.setup(auth.rules, false, auth.is_host())
		auth.rules_changed.connect(func(): panel.refresh(auth.rules))
		if auth.is_host():
			var apply := UiKit.menu_button(Button.new(), 16, true)
			apply.text = "Apply World Settings"
			apply.pressed.connect(func():
				if auth.set_world_rules(panel.values()):
					apply.text = "World Settings Applied")
			_pages.world.add_child(apply)
		else:
			UiKit.label(_pages.world, "The world host can change these rules.", 15, UiKit.DIM)
	# F762 Comfort (owner, Dec 2): for players who feel sick from moving cameras. Each player's own, on this computer.
	UiKit.label(v, "Camera comfort", 18, UiKit.AMBER)
	var sliders := {}  # name -> [slider, how to read its saved value]
	for e in [["View width", "Fov", 60, 100, 2, func(): return SoundSettings.fov, func(x: float): SoundSettings.set_fov(x)],
			["Camera shake", "CameraShake", 0, 100, 10, func(): return SoundSettings.camera_shake * 100.0,  # (F695)
				func(x: float): SoundSettings.set_camera_shake(x / 100.0)],
			["Brightness", "Brightness", 60, 160, 5, func(): return SoundSettings.brightness * 100.0,
				func(x: float): SoundSettings.set_brightness(x / 100.0)]]:
		var sl := UiKit.slider(HSlider.new())
		sl.name = e[1]
		sl.min_value = e[2]
		sl.max_value = e[3]
		sl.step = e[4]
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.set_value_no_signal(e[5].call())
		sl.value_changed.connect(e[6])
		var destination: VBoxContainer = _pages.display if e[1] == "Brightness" else v
		_meter(_row(destination, e[0]), sl, "°" if e[1] == "Fov" else "%")
		sliders[e[1]] = [sl, e[5]]
	var bob := CheckButton.new()
	bob.name = "HeadBob"
	bob.text = "Head bob"
	bob.focus_mode = Control.FOCUS_NONE
	bob.add_theme_color_override("font_color", UiKit.TEXT)
	bob.set_pressed_no_signal(SoundSettings.head_bob)
	bob.toggled.connect(func(on: bool): SoundSettings.set_head_bob(on))
	v.add_child(bob)
	UiKit.divider(v)
	var hints := CheckButton.new()  # F870: the first-time picture cards (the Notes in J fill up either way)
	hints.name = "Hints"
	hints.text = "Hints and cards"
	hints.focus_mode = Control.FOCUS_NONE
	hints.add_theme_color_override("font_color", UiKit.TEXT)
	hints.set_pressed_no_signal(FirstCards.hints_on)
	hints.toggled.connect(func(on: bool): FirstCards.set_hints(on))
	v.add_child(hints)
	hints.tooltip_text = "Show a card when you meet something new. You can find past cards in your journal."
	v = _pages.display
	# Graphics (owner, Nov 19: run well on weak computers too): a preset, and the few things people change most.
	var full := CheckButton.new()  # (owner, Dec 6: "only windowed")
	full.name = "Fullscreen"
	full.text = "Full screen"
	full.focus_mode = Control.FOCUS_NONE
	full.add_theme_color_override("font_color", UiKit.TEXT)
	full.set_pressed_no_signal(GraphicsSettings.fullscreen)
	full.toggled.connect(func(on: bool): GraphicsSettings.set_fullscreen(on))
	v.add_child(full)
	var gfx := _row(v, "Graphics preset")
	var pick := OptionButton.new()
	pick.name = "Preset"
	pick.focus_mode = Control.FOCUS_NONE
	for p in GraphicsSettings.PRESETS:
		pick.add_item(GraphicsSettings.NAMES[p])
	pick.add_item(GraphicsSettings.NAMES.custom)
	gfx.add_child(pick)
	var sharp_row := _row(v, "Picture sharpness")
	var sharp := UiKit.slider(HSlider.new())
	sharp.name = "RenderScale"
	sharp.min_value = 50
	sharp.max_value = 100
	sharp.step = 5
	sharp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_meter(sharp_row, sharp, "%")
	sharp.tooltip_text = "Lower this to improve performance."
	var fog := CheckButton.new()
	fog.name = "GlowingAir"
	fog.text = "Glowing air (light in the fog)"
	fog.focus_mode = Control.FOCUS_NONE
	fog.add_theme_color_override("font_color", UiKit.TEXT)
	v.add_child(fog)
	var fps_row := _row(v, "Frame rate limit")
	var fps := OptionButton.new()
	fps.name = "FpsCap"
	fps.focus_mode = Control.FOCUS_NONE
	for c in GraphicsSettings.FPS_CAPS:
		fps.add_item("No limit" if c == 0 else "%d FPS" % c)
	fps_row.add_child(fps)
	var ui_row := _row(v, "Interface size")  # F763: bigger menus and words (Steam Deck, TVs)
	var ui_size := UiKit.slider(HSlider.new())
	ui_size.name = "UiSize"
	ui_size.min_value = 100
	ui_size.max_value = SoundSettings.UI_MAX * 100.0
	ui_size.step = 10
	ui_size.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_size.set_value_no_signal(SoundSettings.ui_size * 100.0)
	ui_size.value_changed.connect(func(x: float): SoundSettings.set_ui_size(x / 100.0))  # (works with a gamepad too)
	_meter(ui_row, ui_size, "%")
	var show_gfx := func() -> void:
		var i := GraphicsSettings.PRESETS.find(GraphicsSettings.preset)
		pick.select(i if i >= 0 else GraphicsSettings.PRESETS.size())
		sharp.set_value_no_signal(roundf(float(GraphicsSettings.v.get("scale", 1.0)) * 100.0))
		fog.set_pressed_no_signal(bool(GraphicsSettings.v.get("fog", true)))
		fps.select(maxi(0, GraphicsSettings.FPS_CAPS.find(GraphicsSettings.fps_cap)))
		full.set_pressed_no_signal(GraphicsSettings.fullscreen)
	show_gfx.call()
	pick.item_selected.connect(func(i: int):
		if i < GraphicsSettings.PRESETS.size():
			GraphicsSettings.choose(GraphicsSettings.PRESETS[i])
		show_gfx.call())
	sharp.value_changed.connect(func(x: float):
		GraphicsSettings.set_value("scale", x / 100.0)
		show_gfx.call())
	fog.toggled.connect(func(on: bool):
		GraphicsSettings.set_value("fog", on)
		show_gfx.call())
	fps.item_selected.connect(func(i: int): GraphicsSettings.set_fps(GraphicsSettings.FPS_CAPS[i], GraphicsSettings.vsync))
	visibility_changed.connect(func():  # show the saved values each time it opens
		if visible:
			vol.set_value_no_signal(SoundSettings.volume * 100.0)
			mute.set_pressed_no_signal(SoundSettings.muted)
			ms.set_value_no_signal(Controls.mouse_scale * 100.0)
			for k in sliders:
				sliders[k][0].set_value_no_signal(sliders[k][1].call())
			bob.set_pressed_no_signal(SoundSettings.head_bob)
			_show_keys()
			hints.set_pressed_no_signal(FirstCards.hints_on)
			show_subs.call()
			ui_size.set_value_no_signal(SoundSettings.ui_size * 100.0)
			parry.set_pressed_no_signal(SoundSettings.parry_cue)
			show_gfx.call())
	show_tab(tab)


## Shows one tab's page (F876).
func show_tab(which: String) -> void:
	if not _pages.has(which):
		return
	tab = which
	_waiting = ""
	_show_keys()
	for k in _pages:
		_pages[k].visible = k == which
		var b: Button = _tab_buttons[k]
		b.add_theme_stylebox_override("normal", UiKit.menu_style("active" if k == which else "card"))
		b.add_theme_color_override("font_color", UiKit.AMBER if k == which else UiKit.DIM)
	_page_title.text = {"display": "Screen and graphics", "audio": "Sound and subtitles",
		"controls": "Mouse and key bindings", "gameplay": "Camera and assists",
		"dwarf": "Choose your dwarf", "world": "World rules"}[which]
	_scroll.scroll_vertical = 0


## F759: the key list. Click a key's button, then press the new key or mouse button (Esc = never mind).
var _key_buttons := {}  ## action -> its button
var _waiting := ""  ## the action waiting for a new key ("" = none)


func _build_controls(parent: Node) -> void:
	var top := HBoxContainer.new()
	parent.add_child(top)
	var tip := UiKit.label(top, "Click a key, then press the new one. Hotbar 1-9 and Esc stay as they are.", 14, UiKit.DIM)
	tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var reset := UiKit.menu_button(Button.new(), 16)
	reset.name = "ResetKeys"
	reset.text = "Reset to default"
	reset.pressed.connect(func():
		_waiting = ""
		Controls.reset_keys()
		_show_keys())
	top.add_child(reset)
	var list := VBoxContainer.new()
	list.name = "ControlsList"
	list.add_theme_constant_override("separation", 2)
	parent.add_child(list)
	for row in Controls.REMAP:
		var target := _row(list, row[1])
		var b := UiKit.menu_button(Button.new(), 16)
		b.name = "Key_" + row[0]
		b.custom_minimum_size = Vector2(110, 32)
		var action: String = row[0]
		b.pressed.connect(func():
			_waiting = action
			_show_keys())
		target.add_child(b)
		_key_buttons[action] = b
	_show_keys()


func _show_keys() -> void:
	for a in _key_buttons:
		_key_buttons[a].text = "press a key…" if a == _waiting else Controls.key_name(a)


## While a key button waits, the next key or mouse button press becomes its new key.
func _input(event: InputEvent) -> void:
	if _waiting == "" or tab != "controls" or not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var code := Controls.code_of(event)
	if code == 0:
		return
	get_viewport().set_input_as_handled()
	if code != KEY_ESCAPE:
		Controls.set_key(_waiting, code)
	_waiting = ""
	_show_keys()


## One readable row, with the label on the left and its control on the right.
func _row(parent: Node, text: String) -> VBoxContainer:
	var surface := PanelContainer.new()
	surface.add_theme_stylebox_override("panel", UiKit.menu_style("card", 8))
	parent.add_child(surface)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	surface.add_child(row)
	var label := UiKit.label(row, text, 16, UiKit.TEXT)
	label.custom_minimum_size.x = 135
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_stretch_ratio = 0.85
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var control := VBoxContainer.new()
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(control)
	return control


func _meter(parent: Node, slider: HSlider, suffix: String) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	parent.add_child(line)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.menu_focus(slider)
	line.add_child(slider)
	var value := UiKit.label(line, "", 16, UiKit.AMBER)
	value.custom_minimum_size.x = 46
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var update := func(): value.text = "%d%s" % [roundi(slider.value), suffix]
	slider.value_changed.connect(func(_v: float): update.call())
	visibility_changed.connect(update)
	update.call()
