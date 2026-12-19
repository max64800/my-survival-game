class_name WorldRulesPanel
extends VBoxContainer

var _controls := {}


func setup(rules: Dictionary, creating: bool, editable: bool) -> void:
	add_theme_constant_override("separation", 6)
	for setting in WorldRules.OPTIONS + WorldRules.GENERATION:
		var key: String = setting[0]
		var row := HBoxContainer.new()
		add_child(row)
		var label := UiKit.label(row, setting[1], 16, UiKit.TEXT)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var choice := OptionButton.new()
		choice.name = key
		choice.custom_minimum_size.x = 165
		for i in setting[2].size():
			choice.add_item(setting[2][i])
			choice.set_item_metadata(i, setting[3][i])
		choice.disabled = not editable or (not creating and setting in WorldRules.GENERATION)
		if key == "light_fuel":
			choice.tooltip_text = "Aim at a torch and hold %s to refill it." % Controls.key_name("refill_lantern")
		row.add_child(choice)
		_controls[key] = choice
	refresh(rules)


func refresh(rules: Dictionary) -> void:
	for key in _controls:
		var choice: OptionButton = _controls[key]
		for i in choice.item_count:
			if choice.get_item_metadata(i) == rules.get(key, WorldRules.DEFAULTS[key]):
				choice.select(i)
				break


func values() -> Dictionary:
	var rules := {}
	for key in _controls:
		var choice: OptionButton = _controls[key]
		rules[key] = choice.get_selected_metadata()
	return rules
