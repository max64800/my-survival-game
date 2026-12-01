class_name FoodSlots
extends VBoxContainer
## The foods and drink you have eaten, as picture slots next to the health bar (owner, Nov 23, F426):
## 2 food slots (3 with Cooking ★75) + 1 drink slot. A gold ring round each picture empties as the meal wears off,
## no minutes on it (owner, Nov 24: hover shows the time), and empty slots stay faded so you see you can still eat. Hover = what it does.
## F835 (owner, Nov 24): the same size and look as the hunger / thirst / weight dials, and placed like them, mirrored
## on the hotbar's right: the drink on top (where the weight dial is), the foods in a row under it, level with the hotbar.

const SIZE := 72.0  ## = Hud.DIAL_SIZE
const ROW_GAP := 10.0  ## between slots in a row (= the dials' gap)
const STACK_GAP := 8.0  ## between the drink and the foods (= the weight dial over hunger + thirst)
const FOOD_RING := Color(1.0, 0.78, 0.3)
const DRINK_RING := Color(0.45, 0.8, 1.0)
const RING := Color(0.62, 0.45, 0.24)  ## the dials' bronze ring (vital_dial.gd)
const RING_DARK := Color(0.25, 0.15, 0.08)
const BACK := Color(0.09, 0.06, 0.05, 0.92)

var _food: Array[Slot] = []
var _drink: Array[Slot] = []
var _food_row: HBoxContainer
var _drink_row: HBoxContainer


func _init() -> void:
	add_theme_constant_override("separation", int(STACK_GAP))
	alignment = BoxContainer.ALIGNMENT_END
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drink_row = HBoxContainer.new()
	_food_row = HBoxContainer.new()
	for row in [_drink_row, _food_row]:
		row.add_theme_constant_override("separation", int(ROW_GAP))
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(row)


## Call every frame with the dwarf's body.
func show_buffs(v: Vitals) -> void:
	_fit(_food, v.food_slots(), false)
	_fit(_drink, Vitals.DRINK_SLOTS, true)
	var foods := []
	var drinks := []
	for b in v.buffs:
		(drinks if Foods.is_drink(b.id) else foods).append(b)
	for i in _food.size():
		_food[i].show_buff(foods[i] if i < foods.size() else {})
	for i in _drink.size():
		_drink[i].show_buff(drinks[i] if i < drinks.size() else {})


## How many slots of one sort there are right now (the 3rd food slot comes with Cooking ★75).
func slot_count(drink: bool) -> int:
	return (_drink if drink else _food).size()


## The slots, for tests: [{id, left}] in order, foods first ({} = empty).
func shown() -> Array:
	var out := []
	for s in _food + _drink:
		out.append({} if s.id == "" else {id = s.id, left = s.left})
	return out


func _fit(list: Array[Slot], n: int, drink: bool) -> void:
	var row := _drink_row if drink else _food_row
	while list.size() < n:
		var s := Slot.new()
		s.drink = drink
		s.ring = DRINK_RING if drink else FOOD_RING
		s.custom_minimum_size = Vector2(SIZE, SIZE)
		list.append(s)
		row.add_child(s)
	while list.size() > n:
		list.pop_back().queue_free()


class Slot:
	extends Control
	var drink := false
	var ring := Color.WHITE
	var id := ""
	var left := 0.0  ## 0..1 of its time
	var _seconds := 0
	var _icon: Texture2D

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS  # hover shows the tooltip while the bag is open

	func show_buff(b: Dictionary) -> void:
		var new_id: String = b.get("id", "")
		var secs: int = ceili(b.get("time_left", 0.0))
		var full := Foods.minutes_of(new_id) * 60.0
		var new_left := clampf(secs / full, 0.0, 1.0) if full > 0.0 else 0.0
		if new_id != id:
			id = new_id
			_icon = Items.icon(id) if id != "" else null
			tooltip_text = _tip()
		if secs != _seconds or not is_equal_approx(new_left, left):
			_seconds = secs
			left = new_left
			if id != "":
				tooltip_text = _tip()
			queue_redraw()

	func _tip() -> String:
		if id == "":
			return "Empty drink slot: drink something brewed to fill it." if drink else "Empty food slot: eat a cooked meal to fill it."
		var t := Items.display_name(id)
		var halves := Foods.heart_halves(Foods.buff_of(id).get("regen", 0.0))
		if halves > 0:
			t += "\n• Healing " + ("½♥" if halves == 1 else "♥".repeat(halves / 2) + ("½" if halves % 2 else ""))
		for line in Foods.effect_lines(id):
			if not line.begins_with("lasts"):
				t += "\n• " + line
		t += "\n%d:%02d left" % [_seconds / 60, _seconds % 60]
		return t

	func _draw() -> void:
		# Drawn like the hunger / thirst dials (F835): dark rim, bronze ring, dark inside, the picture in the middle.
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5
		var k := r / 23.0  # rings grow with the slot, as on the dials
		var a := 1.0 if id != "" else 0.45  # empty slots stay faded: you can still eat
		draw_circle(c, r, Color(RING_DARK, a))
		draw_circle(c, r - 2.0 * k, Color(RING, a))
		draw_circle(c, r - 4.5 * k, Color(BACK, 0.92 * a))
		var font := get_theme_default_font()
		if id == "":
			var mark := "drink" if drink else "food"  # (plain words: the game font has no emoji)
			var fs := 15
			var w := font.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(font, c + Vector2(-w * 0.5, fs * 0.35), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.35))
			return
		if _icon:
			var side := r * 1.3  # the same share of the slot as the dials' pictures
			draw_texture_rect(_icon, Rect2(c - Vector2.ONE * side * 0.5, Vector2.ONE * side), false)
		# Time left: a bright ring over the bronze one, emptying clockwise from the top.
		var rr := r - 3.25 * k
		draw_arc(c, rr, -PI * 0.5, -PI * 0.5 + TAU * left, 64, ring, 3.0 * k, true)
		# (no minutes under it, owner Nov 24: the ring shows it, hover shows the exact time)
