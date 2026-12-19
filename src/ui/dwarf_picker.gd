class_name DwarfPicker
extends VBoxContainer
## Shared portrait picker for the main menu and Settings.
signal selected(face: String)

var in_world := false
var _cards := {}
var _portraits := GridContainer.new()
var _status: Label


func _ready() -> void:
	add_theme_constant_override("separation", 18)
	_portraits.add_theme_constant_override("h_separation", 10)
	_portraits.add_theme_constant_override("v_separation", 10)
	_portraits.columns = 4
	add_child(_portraits)
	var group := ButtonGroup.new()
	for face: String in DwarfRig.FACES:
		var button := Button.new()
		button.name = "Face_" + face
		button.tooltip_text = DwarfFace.NAMES[face]
		button.toggle_mode = true
		button.button_group = group
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(98, 174)
		button.add_theme_stylebox_override("normal", UiKit.menu_style("card", 0))
		button.add_theme_stylebox_override("hover", UiKit.menu_style("hover", 0))
		button.add_theme_stylebox_override("pressed", UiKit.menu_style("active", 0))
		button.add_theme_stylebox_override("hover_pressed", UiKit.menu_style("active", 0))
		UiKit.menu_focus(button)
		_portraits.add_child(button)
		var picture := TextureRect.new()
		picture.texture = DwarfFace.portrait(face)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(picture)
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		picture.offset_left = 7
		picture.offset_top = 7
		picture.offset_right = -7
		picture.offset_bottom = -35
		var label := UiKit.label(button, DwarfFace.NAMES[face], 17, UiKit.TEXT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		label.offset_top = -34
		label.offset_bottom = -5
		button.pressed.connect(_choose.bind(face))
		_cards[face] = button
	_status = UiKit.label(self, "", 16, UiKit.DIM)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resized.connect(_fit)
	visibility_changed.connect(refresh)
	refresh()


func _fit() -> void:
	_portraits.columns = 2 if size.x < 450 else 4


func _choose(face: String) -> void:
	if DwarfFace.remember(face) != OK:
		refresh()
		_status.text = "Couldn't save your dwarf. Try again."
		return
	refresh()
	selected.emit(face)


func refresh() -> void:
	if _status == null:
		return
	var face := DwarfFace.mine()
	for id in _cards:
		_cards[id].set_pressed_no_signal(id == face)
	_status.text = "Selected  ·  %s" % DwarfFace.NAMES[face]
	if in_world:
		_status.text += "  ·  Applies when you next enter a world"
