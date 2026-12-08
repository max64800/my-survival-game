class_name ScrollReveal
extends Control
## F1130 (owner, Dec 3): a king's page you pick up opens on screen as a scroll, then goes into the journal (J).
## The game keeps running behind it (co-op can't pause). Owner, Dec 8 (F1197: "it appears like a teleprompter"): the
## page opens with all its words already on it, and one press of Esc (or E) sends it off to the journal. The owner picks one of 5 openings (STYLES; src/debug/scroll_show.gd shows them all).

const STYLES := ["unroll", "quill", "ghost", "slide", "ember"]
const STYLE_NAMES := {
	unroll = "A. Unrolling scroll: the wax seal cracks, the scroll unrolls, the words fade in",
	quill = "B. Ink writes itself: the page unfolds, the words appear letter by letter",
	ghost = "C. Ghost glow: the scroll unrolls, the king's green light runs along the words",
	slide = "D. Simple: the open page slides up from below",
	ember = "E. Ember: the page smoulders into view, the words glow like hot metal and cool to ink",
}
static var style := "ember"  ## the opening in use (owner picked Ember, Dec 3)

const W := 640.0
const H := 540.0
const INK := Color(0.2, 0.12, 0.05)
const ROD := Color(0.33, 0.2, 0.1)
const PAPER_SHADER := preload("res://src/ui/scroll_paper.gdshader")

var page := ""
var _style := ""
var _box: Control  ## the whole scroll (moves, scales)
var _clip: Control  ## the paper's window (grows as it unrolls)
var _paper: ColorRect
var _mat := ShaderMaterial.new()
var _rod_top: Panel
var _rod_bottom: Panel
var _seal: Panel
var _body: RichTextLabel
var _fx := InkRevealFx.new()
var _tween: Tween
var _text_len := 0
var _speed := 90.0  ## letters per second
var _writing := false
var _closing := false


## Opens `page_id` (a Quest.PAGES id) on top of `parent`. `with` = a style from STYLES ("" = the chosen one).
static func open(parent: Node, page_id: String, with := "") -> ScrollReveal:
	for old in parent.get_children():
		if old is ScrollReveal:
			old.queue_free()  # (one scroll at a time)
	var s := ScrollReveal.new()
	s.page = page_id
	s._style = with if with in STYLES else style
	parent.add_child(s)
	return s


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words: Array = Quest.PAGES.get(page, ["", ""])
	_build(words[0], words[1])
	Sfx.ui("open")
	_play()


func _build(title: String, text: String) -> void:
	_box = Control.new()
	_box.size = Vector2(W, H)
	_box.pivot_offset = Vector2(W, H) * 0.5
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	_clip = Control.new()
	_clip.clip_contents = true
	_clip.size = Vector2(W, H)
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_clip)
	_paper = ColorRect.new()
	_paper.size = Vector2(W, H)
	_mat.shader = PAPER_SHADER
	_mat.set_shader_parameter("size", Vector2(W, H))
	_paper.material = _mat
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.add_child(_paper)
	var col := VBoxContainer.new()
	col.position = Vector2(56, 44)
	col.size = Vector2(W - 112, H - 80)
	col.add_theme_constant_override("separation", 14)
	_paper.add_child(col)
	var head := Label.new()
	head.text = title
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_font_override("font", UiKit.heading_font())
	head.add_theme_font_size_override("font_size", 30)
	head.add_theme_color_override("font_color", INK)
	col.add_child(head)
	var line := ColorRect.new()  # (a drawn rule under the title)
	line.custom_minimum_size = Vector2(0, 2)
	line.color = Color(INK, 0.45)
	col.add_child(line)
	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = true
	_body.scroll_active = false
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_font_size_override("normal_font_size", 23)
	_body.add_theme_color_override("default_color", INK)
	_body.add_theme_constant_override("line_separation", 3)
	_body.install_effect(_fx)
	_body.text = "[ink]%s[/ink]" % text
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_body)
	_text_len = text.length()
	var foot := Label.new()
	foot.text = "From the lost king's journal  ·  kept in your journal (J)  ·  Esc: close"
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_size_override("font_size", 14)
	foot.add_theme_color_override("font_color", Color(INK, 0.6))
	col.add_child(foot)
	_rod_top = _rod()
	_rod_bottom = _rod()
	_seal = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.55, 0.08, 0.06)
	sb.set_corner_radius_all(22)
	sb.border_color = Color(0.35, 0.04, 0.03)
	sb.set_border_width_all(3)
	_seal.add_theme_stylebox_override("panel", sb)
	_seal.size = Vector2(44, 44)
	_seal.pivot_offset = Vector2(22, 22)
	_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seal.visible = false
	_box.add_child(_seal)
	_center()
	get_viewport().size_changed.connect(_center)


## A wooden roller, a bit wider than the paper, rounded ends.
func _rod() -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = ROD
	sb.set_corner_radius_all(11)
	sb.border_color = Color(0.18, 0.1, 0.04)
	sb.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", sb)
	p.size = Vector2(W + 44, 22)
	p.position.x = -22
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.visible = false
	_box.add_child(p)
	return p


func _center() -> void:
	var vs := get_viewport_rect().size
	var k := minf(1.0, minf(vs.y * 0.9 / H, vs.x * 0.9 / W))  # (small windows: shrink to fit)
	_box.scale = Vector2.ONE * k
	_box.position = (vs - Vector2(W, H)) * 0.5


# ---------------------------------------------------------------- the 5 openings

func _play() -> void:
	_tween = create_tween()
	match _style:
		"unroll", "ghost":
			_rolled(_style == "unroll")
			if _style == "ghost":
				_fx.glow = Color(0.55, 1.0, 0.6)
				_mat.set_shader_parameter("glow", Color(0.4, 1.0, 0.55, 0.8))
				_fade_glow(Color(0.4, 1.0, 0.55), 0.8, 3.5, 0.9)
			_write(70.0 if _style == "ghost" else 140.0, 3.0 if _style == "ghost" else 8.0)
		"quill":
			_box.scale.y = 0.02 * _box.scale.x
			_box.rotation = -0.04
			var k := _box.scale.x
			_tween.tween_property(_box, "scale:y", k, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_tween.parallel().tween_property(_box, "rotation", 0.0, 0.55)
			_fx.glow = Color(0.05, 0.03, 0.15)  # (wet ink: a little darker, blue-black, then dries)
			_fx.soft = 1.5
			_write(38.0, 1.5)
		"slide":
			var home := _box.position
			_box.position.y += get_viewport_rect().size.y
			_tween.tween_property(_box, "position", home, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_fx.front = _text_len + 10
		"ember":
			_mat.set_shader_parameter("burn", 0.0)
			_tween.tween_method(func(b: float): _mat.set_shader_parameter("burn", b), 0.0, 1.0, 0.35).set_ease(Tween.EASE_OUT)
			_mat.set_shader_parameter("glow", Color(1.0, 0.45, 0.1, 0.7))
			_fade_glow(Color(1.0, 0.45, 0.1), 0.7, 1.5, 0.2)
			_fx.front = _text_len + 100.0  # (F1197: the words are all there at once, no writing-in)


## The paper's rim glow fades on its own tween (so the words don't wait for it).
func _fade_glow(c: Color, from: float, secs: float, delay: float) -> void:
	_mat.set_shader_parameter("glow", Color(c, from))
	create_tween().tween_method(func(a: float): _mat.set_shader_parameter("glow", Color(c, a)), from, 0.0, secs).set_delay(delay)


## Starts rolled shut between its two rods (optionally with the wax seal), then unrolls downward.
func _rolled(with_seal: bool) -> void:
	_clip.size.y = 0.0
	_rod_top.visible = true
	_rod_bottom.visible = true
	_rod_top.position.y = -11
	_rod_bottom.position.y = -11
	_box.position.y += H * 0.5 - 11
	var home_y := _box.position.y - (H * 0.5 - 11)
	if with_seal:
		_seal.visible = true
		_seal.position = Vector2(W * 0.5 - 22, -22)
		_tween.tween_interval(0.45)
		_tween.tween_property(_seal, "scale", Vector2.ONE * 1.5, 0.2)
		_tween.parallel().tween_property(_seal, "modulate:a", 0.0, 0.2)
		_tween.tween_callback(func(): Sfx.ui("close"))
	_tween.tween_property(_box, "position:y", home_y, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_clip, "size:y", H, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_rod_bottom, "position:y", H - 11, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## After the opening, the words come out at `speed` letters a second.
func _write(speed: float, soft: float) -> void:
	_speed = speed
	_fx.soft = soft
	_tween.tween_callback(func(): _writing = true)


func _process(delta: float) -> void:
	if _writing:
		_fx.front += _speed * delta
		if _fx.front > _text_len + _fx.cool + _fx.soft:
			_writing = false


## Is it still opening or writing? (the first E then shows everything at once)
func busy() -> bool:
	return _writing or (_tween != null and _tween.is_running())


func show_all() -> void:
	if _tween:
		_tween.custom_step(100.0)
	_writing = false
	_fx.front = _text_len + 100.0


func close() -> void:
	if _closing:
		return
	_closing = true
	_writing = false
	Sfx.ui("close")
	if _tween:
		_tween.kill()
	var t := create_tween().set_parallel()
	var vs := get_viewport_rect().size
	t.tween_property(_box, "scale", _box.scale * 0.15, 0.35).set_ease(Tween.EASE_IN)
	t.tween_property(_box, "position", Vector2(vs.x - W * 0.5, -H * 0.4), 0.35).set_ease(Tween.EASE_IN)  # (off to the journal)
	t.tween_property(_box, "modulate:a", 0.0, 0.35)
	t.chain().tween_callback(queue_free)


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()  # (F1197: one press, even while it's still opening)
	elif event.is_action_pressed("toggle_notes"):  # J: the scroll flies off and the journal opens on the Quest tab
		get_viewport().set_input_as_handled()
		close()
		var hud := get_parent() as Hud
		if hud and not hud.is_skills_open():
			hud.set_skills_open(true, "quest")
			Controls.set_captured(false)
