class_name InkRevealFx
extends RichTextEffect
## F1130: the king's page's words appear one after another ([ink]...[/ink]). Letters before `front` show; the last
## `soft` letters fade in and rise a little. With `glow` (alpha > 0) fresh letters start in that colour (ghost green,
## ember orange) and cool down to ink over `cool` letters.

var bbcode := "ink"
var front := 0.0  ## how many letters are out (a float: the last one fades in)
var soft := 4.0
var glow := Color(0, 0, 0, 0)
var cool := 18.0


func _process_custom_fx(fx: CharFXTransform) -> bool:
	var d := front - float(fx.range.x)
	if d <= 0.0:
		fx.color.a = 0.0
		return true
	var t := clampf(d / soft, 0.0, 1.0)
	fx.offset.y += (1.0 - t) * 5.0
	if glow.a > 0.0:
		var c := clampf(d / cool, 0.0, 1.0)
		fx.color = Color(glow.lerp(fx.color, c), fx.color.a)
	fx.color.a *= t
	return true
