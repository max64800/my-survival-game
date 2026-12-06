class_name SettingsPanel
extends PanelContainer
## The Settings panel (owner F187 mock-up): sound volume, mute, mouse speed and graphics (owner, Nov 19), remembered on this
## computer (SoundSettings). Used by the start screen and the Escape menu. A Music slider sits under the main volume.
## F876 (owner, Nov 25: "like in normal games"): tabs along the top: Display, Audio, Controls, Gameplay.

const TABS := [["display", "Display"], ["audio", "Audio"], ["controls", "Controls"], ["gameplay", "Gameplay"]]
var tab := "display"
var _pages := {}  ## tab id -> its page
var _tab_buttons := {}


func _ready() -> void:
	UiKit.panel(self)
	custom_minimum_size = Vector2(620, 560)  # the same size on every tab (it doesn't jump when you switch)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	UiKit.title(box, "Settings")
	var bar := HBoxContainer.new()
	bar.name = "Tabs"
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 8)
	box.add_child(bar)
	for t in TABS:
		var b := UiKit.dark_button(Button.new(), 18)
		b.name = "Tab_" + t[0]
		b.text = t[1]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(140, 42)
		b.pressed.connect(func(): show_tab(t[0]))
		bar.add_child(b)
		_tab_buttons[t[0]] = b
	UiKit.divider(box)
	for t in TABS:
		var page := VBoxContainer.new()
		page.name = "Page_" + t[0]
		page.add_theme_constant_override("separation", 12)
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.add_child(page)
		_pages[t[0]] = page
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
	sound.add_child(vol)
	var music := _row(v, "Music")
	var mus := UiKit.slider(HSlider.new())
	mus.name = "MusicVolume"
	mus.min_value = 0
	mus.max_value = 100
	mus.step = 5
	mus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mus.set_value_no_signal(SoundSettings.music_volume * 100.0)
	mus.value_changed.connect(func(x: float): SoundSettings.set_music_volume(x / 100.0))
	music.add_child(mus)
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
		_row(v, e[0]).add_child(sl)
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
	mouse.add_child(ms)
	UiKit.divider(v)
	_build_controls(v)
	v = _pages.gameplay
	# F762 Comfort (owner, Dec 2): for players who feel sick from moving cameras. Each player's own, on this computer.
	UiKit.label(v, "Comfort", 20, UiKit.AMBER)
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
		_row(v, e[0]).add_child(sl)
		sliders[e[1]] = [sl, e[5]]
	var bob := CheckButton.new()
	bob.name = "HeadBob"
	bob.text = "Head bob (the camera dips a little with each step)"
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
	UiKit.label(v, "Hints and cards: a picture card the first time you meet something new (they are all kept in Notes, J)", 13, UiKit.DIM).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	var gfx := _row(v, "Graphics")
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
	sharp_row.add_child(sharp)
	UiKit.label(sharp_row, "Lower = faster on weak computers (drawn smaller, then sharpened back up)", 12, UiKit.TEXT)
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
	ui_row.add_child(ui_size)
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
			show_gfx.call())
	show_tab(tab)


## Shows one tab's page (F876).
func show_tab(which: String) -> void:
	tab = which
	for k in _pages:
		_pages[k].visible = k == which
		var b: Button = _tab_buttons[k]
		b.add_theme_color_override("font_color", UiKit.AMBER if k == which else UiKit.DIM)
		b.modulate = Color.WHITE if k == which else Color(0.78, 0.78, 0.78)


## F759: the key list. Click a key's button, then press the new key or mouse button (Esc = never mind).
var _key_buttons := {}  ## action -> its button
var _waiting := ""  ## the action waiting for a new key ("" = none)


func _build_controls(parent: Node) -> void:
	var top := HBoxContainer.new()
	parent.add_child(top)
	var tip := UiKit.label(top, "Click a key, then press the new one. Hotbar 1-9 and Esc stay as they are.", 14, UiKit.DIM)
	tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var reset := UiKit.dark_button(Button.new(), 16)
	reset.name = "ResetKeys"
	reset.text = "Reset to default"
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(func():
		_waiting = ""
		Controls.reset_keys()
		_show_keys())
	top.add_child(reset)
	var scroll := ScrollContainer.new()  # (F876: big and easy to read; scrolls if the screen is small)
	scroll.name = "ControlsList"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 4  # two columns of key + what it does
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(grid)
	var list: Array = Controls.REMAP
	var half := ceili(list.size() / 2.0)
	for i in half:
		for row in [list[i], list[i + half] if i + half < list.size() else []]:
			if row.is_empty():
				continue
			var b := UiKit.dark_button(Button.new(), 16)
			b.name = "Key_" + row[0]
			b.focus_mode = Control.FOCUS_NONE
			b.custom_minimum_size = Vector2(110, 30)
			var action: String = row[0]
			b.pressed.connect(func():
				_waiting = action
				_show_keys())
			grid.add_child(b)
			_key_buttons[action] = b
			UiKit.label(grid, row[1], 15, UiKit.TEXT).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_show_keys()


func _show_keys() -> void:
	for a in _key_buttons:
		_key_buttons[a].text = "press a key…" if a == _waiting else Controls.key_name(a)


## While a key button waits, the next key or mouse button press becomes its new key.
func _input(event: InputEvent) -> void:
	if _waiting == "" or not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	var code := Controls.code_of(event)
	if code == 0:
		return
	get_viewport().set_input_as_handled()
	if code != KEY_ESCAPE:
		Controls.set_key(_waiting, code)
	_waiting = ""
	_show_keys()


## A setting's name over its control.
func _row(parent: Node, text: String) -> VBoxContainer:
	var r := VBoxContainer.new()
	parent.add_child(r)
	UiKit.label(r, text, 16, UiKit.AMBER)
	return r
