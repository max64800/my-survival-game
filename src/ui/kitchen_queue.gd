extends PanelContainer
## Displays the cooking station's live jobs and food waiting above the fire.

var _active: Label
var _active_icon: TextureRect
var _waiting: ItemList
var _ready_food: Label
var _queued_labels := PackedStringArray()


func _ready() -> void:
	add_theme_stylebox_override("panel", UiKit.style("slot", 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	UiKit.label(box, "Cooking queue", 16, UiKit.AMBER)
	var now := HBoxContainer.new()
	box.add_child(now)
	_active_icon = TextureRect.new()
	_active_icon.custom_minimum_size = Vector2(24, 24)
	_active_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_active_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	now.add_child(_active_icon)
	_active = UiKit.label(now, "", 15, UiKit.TEXT)
	_active.name = "CookingNow"
	_active.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_active.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_waiting = ItemList.new()
	_waiting.name = "QueuedDishes"
	_waiting.custom_minimum_size.y = 58
	_waiting.fixed_icon_size = Vector2i(20, 20)
	_waiting.focus_mode = Control.FOCUS_NONE
	_waiting.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	box.add_child(_waiting)
	_ready_food = UiKit.label(box, "", 13, UiKit.DIM)
	_ready_food.name = "FinishedDishes"
	_ready_food.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_ready_food.mouse_filter = Control.MOUSE_FILTER_STOP


func show_status(jobs: Array[Dictionary], finished: Dictionary) -> void:
	var active := jobs[0] if not jobs.is_empty() else {}
	_active_icon.visible = not active.is_empty()
	_active_icon.texture = Items.icon(active.item) if not active.is_empty() else null
	if active.is_empty():
		_active.text = "Nothing cooking"
	else:
		_active.text = "Cooking %s  ·  %s left" % [_dish(active.item, active.count), PickupFeed.clock(ceilf(active.left))]
	var queued := PackedStringArray()
	for i in range(1, jobs.size()):
		var job := jobs[i]
		queued.append("Queued  ·  %s" % _dish(job.item, job.count))
	if queued != _queued_labels:
		_queued_labels = queued
		_waiting.clear()
		for i in queued.size():
			var at := _waiting.add_item(queued[i], Items.icon(jobs[i + 1].item), false)
			_waiting.set_item_tooltip(at, queued[i])
	_waiting.visible = not queued.is_empty()
	var names := PackedStringArray()
	for item: String in finished:
		names.append(_dish(item, finished[item]))
	_ready_food.text = "Finished food waits on the campfire." if names.is_empty() else "Ready to pick up  ·  %s" % ", ".join(names)
	_ready_food.add_theme_color_override("font_color", UiKit.DIM if names.is_empty() else UiKit.AMBER)
	_ready_food.tooltip_text = _ready_food.text if not names.is_empty() else ""


static func _dish(item: String, count: int) -> String:
	return Items.display_name(item) + (" ×%d" % count if count > 1 else "")
