class_name Subtitles
extends CanvasLayer
## F760 (research, owner asked Nov 22): the words of a voice line under the picture, in a dark box so they read on any
## background. On by default; the size and on/off live in Settings > Audio (SoundSettings.subtitles, subtitle_size).
## Ready for the voice lines (F739): they call Subtitles.say("Dwarf", "Mind the gap!"). Each computer shows its own.

const SIZES := [20, 26, 34]  ## small, medium, large (px; all well above the 12 px Steam Deck floor, F763)
const NAMES := ["Small", "Medium", "Large"]

static var _me: Subtitles
var _box: PanelContainer
var _text: Label
var _left := 0.0  ## s until the line hides


## Shows one line for `secs` (0 = long enough to read it). Does nothing when subtitles are off.
static func say(who: String, text: String, secs := 0.0) -> Subtitles:
	if not SoundSettings.subtitles:
		return null
	var tree := Engine.get_main_loop() as SceneTree
	if not is_instance_valid(_me):
		_me = Subtitles.new()
		tree.root.add_child(_me)
	_me.show_line(who, text, secs if secs > 0.0 else 1.5 + 0.06 * text.length())
	return _me


func _init() -> void:
	name = "Subtitles"
	layer = 60  # (above the HUD, under the menus' own popups)
	var holder := MarginContainer.new()
	holder.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	holder.add_theme_constant_override("margin_bottom", 150)  # (above the hotbar)
	holder.grow_vertical = Control.GROW_DIRECTION_BEGIN
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	_box = PanelContainer.new()
	_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.72)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(10)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	_box.add_theme_stylebox_override("panel", sb)
	holder.add_child(_box)
	_text = Label.new()
	_text.name = "Line"
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 0
	_text.add_theme_color_override("font_color", UiKit.TEXT)
	_box.add_child(_text)
	_box.visible = false


func show_line(who: String, text: String, secs: float) -> void:
	_text.text = "%s: %s" % [who, text] if who != "" else text
	_text.add_theme_font_size_override("font_size", SIZES[SoundSettings.subtitle_size])
	_text.custom_minimum_size.x = minf(_text.get_theme_font("font").get_string_size(_text.text, HORIZONTAL_ALIGNMENT_LEFT,
		-1, SIZES[SoundSettings.subtitle_size]).x + 4.0, 900.0)  # (one line when short, wraps at 900 px)
	_box.visible = true
	_left = secs


func showing() -> String:
	return _text.text if _box.visible else ""


func font_size() -> int:
	return _text.get_theme_font_size("font_size")


func _process(delta: float) -> void:
	if _box.visible:
		_left -= delta
		_box.visible = _left > 0.0 and SoundSettings.subtitles
