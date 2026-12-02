extends SceneTree
## F1130: shows the 5 ways a king's page can open (ScrollReveal.STYLES), one after another, then quits. Dev only:
##   godot --audio-driver Dummy --path . -s src/debug/scroll_show.gd -- claude=scrolls [page=p3] [only=ember]
## With --write-movie the owner gets a clip of each to pick from. Each style: opens, waits, closes.

const SECS := 8.0

var _bg: ColorRect
var _name: Label
var _list: Array = ScrollReveal.STYLES
var _page := "p1"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("page="):
			_page = a.trim_prefix("page=")
		if a.begins_with("only="):
			_list = [a.trim_prefix("only=")]
	DisplayServer.window_set_title("CLAUDE TEST: scrolls")
	var ui := CanvasLayer.new()
	root.add_child(ui)
	_bg = ColorRect.new()  # (a dim cave-coloured backdrop instead of the game)
	_bg.color = Color(0.09, 0.08, 0.07)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(_bg)
	_name = Label.new()
	_name.position = Vector2(24, root.size.y - 48)  # (bottom: the CLAUDE TEST banner sits on top)
	_name.add_theme_font_size_override("font_size", 22)
	_name.add_theme_color_override("font_color", Color(1.0, 0.75, 0.35))
	ui.add_child(_name)
	_run.call_deferred(ui)


func _run(ui: CanvasLayer) -> void:
	for st in _list:
		_name.text = ScrollReveal.STYLE_NAMES.get(st, st)
		print("SCROLL_STYLE ", st, " ", Engine.get_frames_drawn())
		var s := ScrollReveal.open(_bg, _page, st)
		await create_timer(SECS - 1.0).timeout
		s.close()
		await create_timer(1.0).timeout
	quit()
