class_name IronKingMarks
extends Node3D
## The Iron King's floor warnings (F981, owner Nov 29: telegraphed attacks). Each blow first draws its shape on the
## floor where it will land (pale ghost green, its edge bright), and the inside fills up from him outward during the
## wind-up: when it is full, the blow lands. Then a white-green flash and it fades. Phase 3 leaves rings of ghost fire.
## Decals, so they lie on any cave floor (bumps, slopes, steps), never on the King or the players (cull_mask).

const COL := Color(0.55, 1.0, 0.7)
const RED := Color(1.0, 0.25, 0.2)  ## a blow you can't block or parry: only rolling away saves you (owner Nov 29)
const FLASH := Color(0.95, 1.0, 0.9)
const DEPTH := 3.0  ## m up and down a marker reaches (it lies on slopes and steps)
const TEX := 128

static var _tex := {}  ## shape -> [edge, fill] ImageTexture


## Draw `mk` (IronKingBrain.marker) for `tell` seconds, then flash. `yaw` = his facing.
## mk: IronKingBrain.marker (its `yaw` points it where the blow really lands).
func show_marker(mk: Dictionary, tell: float) -> void:
	var holder := Node3D.new()
	add_child(holder)
	holder.global_position = mk.at
	holder.rotation.y = float(mk.yaw)
	var size: Vector2 = mk.size
	var shape := String(mk.shape)
	var edge := _decal(holder, _shape_tex(shape, mk.get("deg", 0.0))[0], size, 0.9, 1.4)
	var fill := _decal(holder, _shape_tex(shape, mk.get("deg", 0.0))[1], size, 0.35, 0.6)
	if mk.get("red", false):
		for d: Decal in [edge, fill]:
			d.modulate = Color(RED.r, RED.g, RED.b, d.modulate.a)
	var t := create_tween()
	# the fill grows from him outward (a lane from its near end, a round one from its middle)
	if shape == "lane":
		fill.size.z = 0.01
		fill.position.z = size.y * 0.5
		t.tween_method(func(k: float) -> void:
			fill.size.z = maxf(0.01, size.y * k)
			fill.position.z = size.y * 0.5 * (1.0 - k), 0.0, 1.0, tell).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	else:
		t.tween_method(func(k: float) -> void:
			fill.size = Vector3(maxf(0.01, size.x * k), DEPTH, maxf(0.01, size.y * k)), 0.0, 1.0, tell).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_method(func(k: float) -> void:  # (the edge pulses faster and faster as the blow comes)
		edge.emission_energy = 1.2 + 0.8 * sin(k * k * 30.0), 0.0, 1.0, tell)
	t.tween_callback(func() -> void:
		for d: Decal in [edge, fill]:
			if d:
				d.modulate = FLASH
				d.emission_energy = 4.0
				d.albedo_mix = 1.0)
	t.tween_interval(0.12)
	t.tween_method(func(k: float) -> void:
		for d: Decal in [edge, fill]:
			if d:
				d.modulate.a = 1.0 - k, 0.0, 1.0, 0.45)
	t.tween_callback(holder.queue_free)


## Phase 3: a ring of ghost fire on the floor for `seconds` (it hurts while you stand in it: IronKingBrain.RING_DPS).
func fire_ring(at: Vector3, radius: float, seconds: float) -> void:
	var holder := Node3D.new()
	add_child(holder)
	holder.global_position = at
	var d := _decal(holder, _ring_tex(0.62), Vector2.ONE * radius * 2.0, 0.95, 2.5)
	var light := OmniLight3D.new()
	light.light_color = COL
	light.omni_range = radius * 2.2
	light.light_energy = 1.6
	light.position.y = 0.5
	holder.add_child(light)
	var t := create_tween()
	t.tween_method(func(k: float) -> void:  # flickers like fire, then dies down
		var f := 0.75 + 0.25 * sin(k * seconds * 23.0) * sin(k * seconds * 7.0)
		var end := 1.0 - smoothstep(0.8, 1.0, k)
		d.emission_energy = 2.5 * f * end
		d.modulate.a = end
		light.light_energy = 1.6 * f * end, 0.0, 1.0, seconds)
	t.tween_callback(holder.queue_free)


func _decal(parent: Node3D, tex: Texture2D, size: Vector2, alpha: float, glow: float) -> Decal:
	var d := Decal.new()
	d.texture_albedo = tex
	d.texture_emission = tex
	d.emission_energy = glow
	d.modulate = Color(COL.r, COL.g, COL.b, alpha)
	d.albedo_mix = 0.6
	d.size = Vector3(size.x, DEPTH, size.y)
	d.upper_fade = 0.2
	d.lower_fade = 0.2
	d.cull_mask = 0xFFFFF & ~DwarfModel.VISUAL_LAYER  # (on the floor only: not on him, not on you)
	parent.add_child(d)
	return d


## [edge, fill] pictures of a shape, white on clear (the decal tints them). Made once, in code.
static func _shape_tex(shape: String, deg: float) -> Array:
	var key := "%s%d" % [shape, int(deg)]
	if _tex.has(key):
		return _tex[key]
	var edge := Image.create(TEX, TEX, false, Image.FORMAT_RGBA8)
	var fill := Image.create(TEX, TEX, false, Image.FORMAT_RGBA8)
	var half := TEX * 0.5
	for y in TEX:
		for x in TEX:
			var u := (x + 0.5 - half) / half  # -1..1 across
			var v := (y + 0.5 - half) / half  # -1..1 along (-1 = his far side, +1 = his side)
			var inside := 0.0  # distance inside the edge, 0..1-ish (<0 = outside)
			match shape:
				"lane":
					inside = minf(1.0 - absf(u), 1.0 - absf(v)) * 4.0
				"wedge":  # (from the middle, -v = ahead of him)
					var r := sqrt(u * u + v * v)
					var ang := rad_to_deg(absf(atan2(u, -v)))
					inside = minf(1.0 - r, (deg * 0.5 - ang) / 40.0) if r > 0.001 else 1.0
				_:
					inside = 1.0 - sqrt(u * u + v * v)
			if inside < 0.0:
				continue
			var rim := clampf(1.0 - inside / 0.07, 0.0, 1.0)
			edge.set_pixel(x, y, Color(1, 1, 1, clampf(rim * 1.4, 0.0, 1.0)))
			fill.set_pixel(x, y, Color(1, 1, 1, clampf(inside / 0.04, 0.0, 1.0) * 0.8))
	_tex[key] = [ImageTexture.create_from_image(edge), ImageTexture.create_from_image(fill)]
	return _tex[key]


## A thin round ring: `inner` = where the ring starts (0..1 of the radius).
static func _ring_tex(inner: float) -> Texture2D:
	var key := "ring%.2f" % inner
	if _tex.has(key):
		return _tex[key]
	var img := Image.create(TEX, TEX, false, Image.FORMAT_RGBA8)
	var half := TEX * 0.5
	for y in TEX:
		for x in TEX:
			var r := Vector2(x + 0.5 - half, y + 0.5 - half).length() / half
			if r > 1.0 or r < inner:
				continue
			var k := (r - inner) / maxf(1.0 - inner, 0.01)
			img.set_pixel(x, y, Color(1, 1, 1, clampf(0.25 + 0.75 * pow(k, 3.0) + (1.0 - k) * 0.4, 0.0, 1.0) * clampf((1.0 - r) / 0.03, 0.0, 1.0)))
	_tex[key] = ImageTexture.create_from_image(img)
	return _tex[key]
