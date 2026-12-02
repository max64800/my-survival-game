class_name LoadingScreen
extends ColorRect
## The loading screen (owner F1097, Dec 2): real game pictures fading one into the next every few seconds, the title,
## a bar that glides (never jumps, always creeps, full only when the world is really ready) and one short tip.
## Used by both "Making your world…" (main.gd) and "Digging out the cave…" (hud.gd); the second carries on from the first.

const PIC_DIR := "res://assets/ui/loading/"
const PICS := ["tower_stars", "dwarf_closeup", "tower_wide", "tower_low", "rock_beetle", "rock_snail", "beetle_snail"]
const PIC_SECONDS := 6.0
const TIP_SECONDS := 7.0
const CAP := 0.97  ## the bar's end until the world is ready
const TIPS := [
	"Hold left click on rock to dig.",
	"Hold L to fill your lantern. Tap L to put it away.",
	"Stone and rootwood make your first pickaxe. Open your bag with Tab.",
	"Press M to see your map.",
	"Press K to see your skills. You get better at what you do a lot.",
	"Roots and crystals you cut grow back after a while.",
	"Sleep in a bed, and you wake up there next time.",
	"Open a ruin's Rebuilding Chest to build it whole again.",
	"Cold slows you down. Too cold and you freeze.",
	"Hungry? Right click food in your hotbar to eat it.",
	"Press Ctrl to dodge out of the way.",
	"Press B to build. Q turns the piece.",
	"Melt ore in a smelter. 3 copper + 1 tin make bronze at the anvil.",
	"Press F to take out your weapon or put it away.",
	"Hold the hammer and press V to see your blueprints.",
	"Fire hurts until it goes out. Step away from it!",
]

static var _carry := 0.0  ## where the last screen's bar was, so the next one carries on
static var _pic := -1
static var _tip := -1

var target := 0.0  ## 0..1: the real progress
var done := false  ## the world is ready: only now may the bar reach the end
var shown := 0.0  ## what the bar shows
var sub: Label
var _bar: ProgressBar
var _tip_label: Label
var _back: TextureRect
var _front: TextureRect
var _pic_t := 0.0
var _tip_t := 0.0


## One frame of the bar: glide toward the real progress, creep a little when there's none, never go back,
## never more than ~2.5% in one frame (even after a freeze), and stop short of the end until `is_done`.
static func glide(at: float, goal: float, is_done: bool, delta: float) -> float:
	var dt := minf(delta, 0.05)
	var cap := 1.0 if is_done else CAP
	var to := clampf(maxf(goal, at), 0.0, cap)
	var step := (to - at) * minf(1.0, dt * 2.0) + (cap - at) * 0.03 * dt  # (the creep: slower as it nears the end)
	return clampf(at + minf(step, dt * 0.5), at, cap)


func _init(title_text: String, carry_on := false) -> void:
	color = Color(0.04, 0.035, 0.05)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	shown = _carry if carry_on else 0.0
	if _pic < 0:
		_pic = randi() % PICS.size()
		_tip = randi() % TIPS.size()
	for i in 2:
		var r := TextureRect.new()
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(r)
		if i == 0: _back = r
		else: _front = r
	_front.texture = _load_pic(_pic)
	var shade := ColorRect.new()  # (darker, so the words read on any picture)
	shade.color = Color(0, 0, 0, 0.2)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	box.custom_minimum_size = Vector2(560, 0)
	add_child(box)
	var t := _text(box, title_text, 38)
	t.add_theme_font_override("font", UiKit.heading_font())
	sub = _text(box, "", 18)
	sub.name = "Sub"
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(560, 18)
	_bar.show_percentage = false
	box.add_child(_bar)
	_tip_label = _text(box, TIPS[_tip], 18)
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.resized.connect(func(): box.position = Vector2((size.x - box.size.x) * 0.5, size.y - box.size.y - 70.0))
	resized.connect(func(): box.position = Vector2((size.x - box.size.x) * 0.5, size.y - box.size.y - 70.0))


func _text(box: Control, text: String, font_size: int) -> Label:
	var l := UiKit.label(box, text, font_size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	return l


static func _load_pic(i: int) -> Texture2D:
	var path: String = PIC_DIR + PICS[i] + ".jpg"
	return load(path) if ResourceLoader.exists(path) else null


func _process(delta: float) -> void:
	if done:
		_carry = 0.0  # (the next world starts its bar from zero)
	if not is_visible_in_tree():
		return
	shown = glide(shown, target, done, delta)
	if not done:
		_carry = shown
	_bar.value = shown * 100.0
	_front.modulate.a = move_toward(_front.modulate.a, 1.0, delta)  # (the soft fade: one second)
	_pic_t += delta
	if _pic_t >= PIC_SECONDS:
		_pic_t = 0.0
		_pic = (_pic + 1) % PICS.size()
		_back.texture = _front.texture
		_front.texture = _load_pic(_pic)
		_front.modulate.a = 0.0
	_tip_t += delta
	if _tip_t >= TIP_SECONDS:
		_tip_t = 0.0
		_tip = (_tip + 1) % TIPS.size()
		_tip_label.text = TIPS[_tip]
