class_name SoundSettings
## Volume and mute (feedback F15) and mouse speed (F187), set on the Settings panel and remembered
## between games in user://settings.cfg on this computer.

const PATH := "user://settings.cfg"
const MUSIC_BUS := "Music"
const EFFECTS_BUS := "Effects"  ## F761: every Sfx sound and the cave water
const VOICE_BUS := "Voice"  ## F761: ready for the voice lines (F739); nothing plays on it yet

static var volume := 0.8  ## 0 = silent, 1 = full
static var music_volume := 0.6  ## the Music slider (owner, Nov 25): only the music, on top of the main volume
static var effects_volume := 1.0  ## F761 sliders, on top of the main volume like Music
static var voice_volume := 1.0
static var muted := false
static var camera_shake := 1.0  ## 0 = the camera never shakes, 1 = full (F695, owner Nov 22: a slider for it)
## F762 Comfort: each player's own (they live in this computer's file, so the host never changes them).
static var fov := 72.0  ## how wide the camera sees, in degrees (sprinting and the crossbow still change it from here)
static var head_bob := true  ## the gentle up-and-down of the camera while walking
static var brightness := 1.0  ## 0.6 = darker .. 1.6 = brighter (the whole picture)
static var parry_cue := true
static var subtitles := true  ## F760: words under the picture for voice lines, on by default
static var subtitle_size := 1  ## F760: 0 small, 1 medium, 2 large (Subtitles.SIZES)
static var ui_size := 1.0  ## F763: how big every menu, button and word is (1 .. UI_MAX); 1 keeps text at 12 px or more
const UI_MAX := 1.3  ## (130%: the 620x560 Settings box still fits a Steam Deck screen, 1280x800 / 1.3 = 985x615)


## Reads the saved settings (if any) and applies them. Call once when the game starts.
static func load_and_apply(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK:
		volume = clampf(float(cfg.get_value("sound", "volume", volume)), 0.0, 1.0)
		music_volume = clampf(float(cfg.get_value("sound", "music_volume", music_volume)), 0.0, 1.0)
		effects_volume = clampf(float(cfg.get_value("sound", "effects_volume", effects_volume)), 0.0, 1.0)
		voice_volume = clampf(float(cfg.get_value("sound", "voice_volume", voice_volume)), 0.0, 1.0)
		muted = bool(cfg.get_value("sound", "muted", muted))
		Controls.mouse_scale = clampf(float(cfg.get_value("controls", "mouse_scale", Controls.mouse_scale)), 0.25, 3.0)
		camera_shake = clampf(float(cfg.get_value("controls", "camera_shake", camera_shake)), 0.0, 1.0)
		fov = clampf(float(cfg.get_value("comfort", "fov", fov)), 60.0, 100.0)
		head_bob = bool(cfg.get_value("comfort", "head_bob", head_bob))
		brightness = clampf(float(cfg.get_value("comfort", "brightness", brightness)), 0.6, 1.6)
		parry_cue = bool(cfg.get_value("comfort", "parry_cue", true))
		subtitles = bool(cfg.get_value("comfort", "subtitles", subtitles))
		subtitle_size = clampi(int(cfg.get_value("comfort", "subtitle_size", subtitle_size)), 0, 2)
		ui_size = clampf(float(cfg.get_value("comfort", "ui_size", ui_size)), 1.0, UI_MAX)
	apply()
	apply_ui()


static func apply() -> void:
	for b in [[MUSIC_BUS, music_volume], [EFFECTS_BUS, effects_volume], [VOICE_BUS, voice_volume]]:
		var mb := AudioServer.get_bus_index(b[0])
		if mb < 0:  # first time: a bus of its own (it feeds Master), so its slider needs no other code
			AudioServer.add_bus()
			mb = AudioServer.bus_count - 1
			AudioServer.set_bus_name(mb, b[0])
		AudioServer.set_bus_volume_db(mb, linear_to_db(maxf(b[1], 0.0001)))
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus, muted)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))


static func set_volume(v: float, path: String = PATH) -> void:
	volume = clampf(v, 0.0, 1.0)
	apply()
	save(path)


static func set_music_volume(v: float, path: String = PATH) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	apply()
	save(path)


static func set_effects_volume(v: float, path: String = PATH) -> void:
	effects_volume = clampf(v, 0.0, 1.0)
	apply()
	save(path)


static func set_voice_volume(v: float, path: String = PATH) -> void:
	voice_volume = clampf(v, 0.0, 1.0)
	apply()
	save(path)


static func set_muted(m: bool, path: String = PATH) -> void:
	muted = m
	apply()
	save(path)


static func set_mouse_scale(m: float, path: String = PATH) -> void:
	Controls.mouse_scale = clampf(m, 0.25, 3.0)
	save(path)


static func set_camera_shake(k: float, path: String = PATH) -> void:
	camera_shake = clampf(k, 0.0, 1.0)
	save(path)


static func set_fov(d: float, path: String = PATH) -> void:
	fov = clampf(d, 60.0, 100.0)
	save(path)


static func set_head_bob(on: bool, path: String = PATH) -> void:
	head_bob = on
	save(path)


static func set_brightness(b: float, path: String = PATH) -> void:
	brightness = clampf(b, 0.6, 1.6)
	GraphicsSettings.apply_env()
	save(path)


static func set_subtitles(on: bool, size: int, path: String = PATH) -> void:
	subtitles = on
	subtitle_size = clampi(size, 0, 2)
	save(path)


static func set_ui_size(k: float, path: String = PATH) -> void:
	ui_size = clampf(k, 1.0, UI_MAX)
	apply_ui()
	save(path)


## F763: the interface size scales every 2D thing (menus, HUD, words); the 3D picture is untouched.
static func apply_ui() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree and tree.root:
		tree.root.content_scale_factor = ui_size


static func save(path: String = PATH) -> void:
	var cfg := ConfigFile.new()
	cfg.load(path)  # keep any other settings already in the file
	cfg.set_value("sound", "volume", volume)
	cfg.set_value("sound", "music_volume", music_volume)
	cfg.set_value("sound", "effects_volume", effects_volume)
	cfg.set_value("sound", "voice_volume", voice_volume)
	cfg.set_value("sound", "muted", muted)
	cfg.set_value("controls", "mouse_scale", Controls.mouse_scale)
	cfg.set_value("controls", "camera_shake", camera_shake)
	cfg.set_value("comfort", "fov", fov)
	cfg.set_value("comfort", "head_bob", head_bob)
	cfg.set_value("comfort", "brightness", brightness)
	cfg.set_value("comfort", "parry_cue", parry_cue)
	cfg.set_value("comfort", "subtitles", subtitles)
	cfg.set_value("comfort", "subtitle_size", subtitle_size)
	cfg.set_value("comfort", "ui_size", ui_size)
	cfg.save(path)
