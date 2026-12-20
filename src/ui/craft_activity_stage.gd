extends Node3D
## Overhead close-up of the workpiece and the surface immediately under it.

const Wardrobe := preload("res://src/ui/craft_wardrobe_preview.gd")
const BRASS := Color("#e9b156")
const TARGET := Color("#82deda")
static var _mounts := {}
const POT := Vector3(-0.16, 0.07, -0.10)
const CUP := Vector3(0.42, 0.07, 0.12)
const CROP := Vector3(0, 0.157, 0.07)
const GEM_HOME := Vector3(-1.14, 0.103, -0.38)
const GEMS_AT := [Vector3(-1.04, 0.24, 0.0), Vector3(1.04, 0.24, 0.0)]
const OVEN_HOME := Vector3(0, 0.31, -0.20)

var kind: String
var camera: Camera3D
var home: Vector3
var view_height := 2.40
var view_width := 3.45
var subject: Node3D
var tool: Node3D
var left_gem: Node3D
var right_gem: Node3D
var finished_gem: Node3D
var socket_mark: Node3D
var socket_at := Vector3(0.28, 0.60, 0.12)
var _gem_size := 0.122
var rivets: Array[MeshInstance3D] = []
var pieces: Array[Node3D] = []
var particles: Array[Node3D] = []
var simmer: Array[MeshInstance3D] = []
var surface: MeshInstance3D
var liquid: ShaderMaterial
var cue: OmniLight3D
var pour: MeshInstance3D
var kettle: Node3D
var rack: Node3D
var hand_tool: Node3D
var furrow: MeshInstance3D
var pour_spout := Vector3(0.72, 0.68, 0.0)
var marks: Array[Node3D] = []
var _slide_from := GEM_HOME
var toast: ShaderMaterial
var illustration: ShaderMaterial
var _slide_time := 0.0


func build(mode: String, item: String, gem: String) -> void:
	kind = mode
	camera = Camera3D.new()
	var focus := Vector3(0, 0.32, 0)
	var angle := Vector3(0, 4.70, 3.65)
	view_height = 1.95
	view_width = 3.28
	match kind:
		"stew": focus = Vector3(-.05,.39,-.07)
		"brew":
			focus = Vector3(-0.07, 0.53, -0.12)
			angle.z = 4.0
			view_height = 2.08
		"oven":
			view_height = 1.98
			focus = Vector3(0, 0.35, -0.13)
		"harvest":
			angle.z = 3.25
			view_height = 2.68
			focus = Vector3(0, 0.18, 0.0)
		"roast":
			view_height = 1.99
			view_width = 3.9
		"socket", "remove", "armor":
			focus = Vector3(0, 0.84, 0)
			angle.z = 2.5
			view_height = 2.58 if Inventory.equip_slot_for(item) == "head" else 2.21
			if Inventory.equip_slot_for(item) == "chest":
				view_height = 1.93
				angle.z = 1.26
				focus = Vector3(.0,.68,.0)
			if Items.kind(item) == "weapon":
				view_height = 1.79
				focus = Vector3(0, 0.17, 0)
		"combine":
			view_height = 1.81
			focus.y = 0.22
	camera.position = focus + angle
	home = camera.position
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = view_height
	add_child(camera)
	camera.look_at(focus)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#171411")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("#b3a28a")
	world.environment.ambient_light_energy = 0.29
	world.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(world)
	_light(Vector3(-1.88, 3.26, -1.55), Color("#ffe1b9"), 2.26, 8.1).shadow_enabled = true
	_light(Vector3(1.8, 2.7, 0.67), Color("#c2d4e1"), 0.89, 5.7)
	cue = _light(Vector3(0, 0.81, 0), Color("#ffac58"), 0.0, 2.25)
	_workspace()
	match mode:
		"roast":
			_closeup("craft_charcoal_grill", Vector3(0, 0.045, 0.0), 1.05)
			var fungi := "cap" in item or "mushroom" in item or "fung" in item
			var skewer := "craft_skewer_fungal" if fungi else "craft_skewer_roast"
			if "snail" in item:
				skewer = "craft_skewer_snail"
			subject = _closeup(skewer, Vector3(0, 0.52, 0), 1.04)
			marks.append(_ring(Vector3(1.29, 0.53, 0), 0.122, BRASS))
			_make_particles(Color("#e29a54"), 15)
			cue.position = Vector3(0,.32,0)
			for i in 4:
				_light(Vector3(-.96 + i*.64,.26,.04),Color("#ff5018"),.89,.54)
		"stew":
			_closeup("craft_stew_pot", POT, 1.0)
			var broth := Color("#784627") if not "mash" in item else Color("#8f753f")
			_make_liquid(POT + Vector3.UP * 0.44, 0.922, broth, Color("#cd9b63"))
			_make_stock(item)
			var bead := SphereMesh.new()
			bead.radius = 0.046
			bead.height = 0.058
			bead.radial_segments = 10
			bead.rings = 4
			for i in range(11):
				var bubble := _mesh(bead, POT, Color("#a16c42"))
				var glaze := bubble.material_override as StandardMaterial3D
				glaze.roughness = 0.15
				glaze.metallic = 0.11
				bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				simmer.append(bubble)
			for i in range(3):
				marks.append(_ring(POT + Vector3.UP * 0.475, 0.067, BRASS))
			tool = _closeup("craft_ladle", POT + Vector3(0, 0.47, 0.51), 1.25)
		"oven":
			_light(Vector3(0,.41,-.94), Color("#ff5716"),1.36,1.48)
			_closeup("craft_oven_mouth", Vector3(0, 0.014, -0.18), 1.04)
			rack = _closeup("craft_oven_rack", Vector3(0, 0.05, -0.26), 0.78)
			var lattice := item == "dish_jungle_pie"
			subject = _closeup("craft_pie_lattice" if lattice else "craft_pie_herb", OVEN_HOME, 0.83)
			_make_particles(Color("#f4bd77"), 12)
		"brew":
			_closeup("craft_ale_tankard", CUP, 1.4)
			var dark := "stout" in item or "ale" in item
			_make_liquid(CUP + Vector3.UP * 0.31, 0.615, Color("#653c25") if dark else Color("#ad692d"), Color("#e6c28c"))
			liquid.set_shader_parameter("brew", true)
			kettle = _closeup("craft_brew_kettle", Vector3(-0.73, 0.14, -0.42), 1.36)
			kettle.rotation.y = -0.42
			pour = _cylinder(0.024, 1.0, Vector3.ZERO, Color("#aa6229"), 0.06, 12)
			var fill_mark := _ring(CUP + Vector3.UP * 0.790, 0.643, BRASS)
			marks.append(fill_mark)
			for i in range(24):
				var bead := SphereMesh.new()
				bead.radius = 0.036
				bead.height = 0.039
				bead.radial_segments = 8
				bead.rings = 4
				var cluster := _mesh(bead, CUP, Color("#f0cc91"))
				cluster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				(cluster.material_override as StandardMaterial3D).roughness = 0.19
				simmer.append(cluster)
		"socket", "remove", "armor":
			_armor(item, gem)
		"combine":
			_jeweler(gem)
		"harvest":
			_closeup("craft_soil_bed", Vector3.ZERO, 0.95)
			for i in range(4):
				var spot := [Vector3(-0.74, 0.157, -0.75), Vector3(0.76, 0.157, -0.72), Vector3(-0.74, 0.157, 0.65), Vector3(0.76, 0.157, 0.67)][i] as Vector3
				_crop(item, spot, 1.30 + i * 0.067).rotation.y = i * 2.4
			subject = _crop(item, CROP, 1.81)
			marks.append(_ring(Vector3(0, 0.18, 0.07), 0.37, TARGET))
			furrow = _cylinder(0.094, 0.008, CROP - Vector3.UP * 0.018, Color("#24150e"), 0.0, 11)
			furrow.scale.z = 0.76
			furrow.hide()
			_make_particles(Color("#8c6241"), 20)

	if kind in ["oven", "roast", "stew"]:
		_vapour()
	if kind in ["oven", "roast"]:
		toast = ShaderMaterial.new()
		toast.shader = preload("res://src/art/craft_toast.gdshader")
		toast.set_shader_parameter("spit", kind == "roast")
		for part in subject.find_children("*", "MeshInstance3D", true, false):
			part.material_overlay = toast


func _vapour() -> void:
	for i in 4:
		var quad := QuadMesh.new()
		quad.size = Vector2(.38 + i*.041, .52 + .17*sin(float(i)*3.8))
		var wisp := MeshInstance3D.new()
		wisp.mesh = quad
		var mist := ShaderMaterial.new()
		mist.shader = preload("res://src/art/craft_vapour.gdshader")
		mist.set_shader_parameter("offset", 2.371 * i)
		wisp.material_override = mist
		wisp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wisp)
		wisp.basis = camera.basis
		var step := .51 if kind == "roast" else .29
		wisp.position = Vector3((i-1.5)*step, .79 + .061*cos(i*1.23), .09*sin(i*4.1))


func _workspace() -> void:
	var scene := "hearth"
	if kind == "harvest":
		scene = "grotto"
		_light(Vector3(-1.96,.66,-.53), Color("#ffaf55"), .77, 2.24)
	elif kind in ["socket", "remove", "combine", "armor"]:
		scene = "anvil"
		_light(Vector3(-1.51,.52,-.61), Color("#ffb35c"), .38, 1.5)
	# A single matte receiver lets the moving objects cast shadows on the illustration.
	var plane := PlaneMesh.new()
	plane.size = Vector2(18., 12.)
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	illustration = ShaderMaterial.new()
	illustration.shader = preload("res://src/art/craft_illustration.gdshader")
	illustration.set_shader_parameter("artwork", load("res://assets/ui/craft/%s.png" % scene))
	ground.material_override = illustration
	add_child(ground)


func _make_stock(item: String) -> void:
	var pale := Color("#c28e68") if "bug" in item or "snail" in item else Color("#dcb079")
	var leaf := Color("#74743a")
	for i in range(43):
		var piece: Node3D
		match i % 5:
			0: piece = _closeup("craft_mushroom_slice", Vector3.ZERO, .79 + .081 * (i % 4))
			1: piece = _stock_cut(i, Color("#b66a35"), Vector3(0.093, 0.051, 0.076), 9)
			2: piece = _stock_cut(i, pale, Vector3(0.088, 0.069, 0.087), 5)
			3: piece = _stock_cut(i, leaf.lightened((i%4) * 0.063), Vector3(0.042, 0.024, 0.098), 6)
			4: piece = _stock_cut(i, Color("#775136"), Vector3(0.098, 0.054, 0.061), 6)
		pieces.append(piece)
		_place_stock_piece(i, 0, 0)


func _stock_cut(seed: int, color: Color, size: Vector3, sides: int) -> MeshInstance3D:
	var cut := SurfaceTool.new()
	cut.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in sides:
		var a := float(i) * TAU / sides
		var b := float(i + 1) * TAU / sides
		var outer_a := Vector3(cos(a), -0.27, sin(a)) * size * (0.85 + 0.19 * sin(i * 4.1 + seed))
		var outer_b := Vector3(cos(b), -0.27, sin(b)) * size * (0.85 + 0.19 * sin(float((i + 1) % sides) * 4.1 + seed))
		var top_a := outer_a * Vector3(0.76, -0.78, 0.78)
		var top_b := outer_b * Vector3(0.76, -0.78, 0.78)
		_triangle(cut, outer_a, outer_b, top_a, color.darkened(0.18 + (i % 3) * 0.06))
		_triangle(cut, top_a, outer_b, top_b, color.darkened(0.18))
		_triangle(cut, top_a, top_b, Vector3(0, size.y * 0.31, 0), color.lightened((i % 4) * 0.064))
	cut.generate_normals()
	var piece := _mesh(cut.commit(), Vector3.ZERO, color.lightened(0.43))
	(piece.material_override as StandardMaterial3D).vertex_color_use_as_albedo = true
	return piece


func _place_stock_piece(i: int, time: float, stir: float) -> void:
	var angle := i * 2.39996 + time * 0.25 + stir * (1.47 - float(i % 5) * 0.12)
	var radius := 0.17 + sqrt(float(i) / pieces.size()) * 0.69
	radius += sin(time * 1.3 + i) * 0.024
	pieces[i].position = POT + Vector3(cos(angle) * radius, 0.453 + sin(i + time * 2.1) * 0.009, sin(angle) * radius)
	pieces[i].rotation = Vector3(0.17 * sin(time + i), angle + i, 0.15 * cos(time + i))


func _armor(item: String, gem: String) -> void:
	var on_back := kind != "armor"
	var preview := Wardrobe.build(item, on_back)
	if preview == null:
		var gear := Look.forged("items", item)
		if gear:
			preview = Node3D.new()
			preview.add_child(gear)
			var kind_of_item := Items.kind(item)
			gear.rotation.x = PI / 2.0
			gear.rotation.y = 0.0 if kind_of_item in ["wear", "shield"] else -1.26
	subject = _fit(preview, Vector3(0.0, 0.0, 0.02), 3.06 if Items.kind(item) == "weapon" else 2.14, true)
	subject.position.y = 0.036
	subject.rotation.y = -0.08
	if Items.kind(item) == "wear":
		subject.rotation.y = 1.19 if Inventory.equip_slot_for(item) == "head" else -0.48
	if Inventory.equip_slot_for(item) == "chest":
		subject.rotation.y = .14 if on_back else -.14
	var bounds := Station._local_box(subject, Transform3D.IDENTITY)
	var center := bounds.get_center()
	if kind == "armor":
		for pos in [Vector2(-0.22,-0.19), Vector2(-0.14,0.10), Vector2(0,0.21), Vector2(0.14,0.10), Vector2(0.22,-0.19)]:
			var point := center + Vector3(pos.x * bounds.size.x, 0, pos.y * bounds.size.z)
			point = _mount(item + ":rivet:" + str(rivets.size()), point)
			rivets.append(_cylinder(0.047, 0.038, point, BRASS, 0.13, 12))
		marks.append(_ring(rivets[0].position + Vector3.UP * 0.031, 0.11, TARGET))
		tool = _closeup("craft_rivet_hammer", Vector3(1.10, 0.57, 0.49), 1.04)
		_make_particles(Color("#ffc384"), 13)
	else:
		var prefer := Vector2(0.13, 0.08)
		if Items.kind(item) == "weapon":
			prefer = Vector2(0.24, -0.24)
		var guess := center + Vector3(prefer.x * bounds.size.x, 0, prefer.y * bounds.size.z)
		socket_at = _mount(item + ":back", guess)
		_gem_size = 0.128 if Items.kind(item) == "wear" else 0.090
		var setting := _gem_size * 0.52
		_cylinder(setting, 0.019, socket_at, Color("#241b13"), 0.0, 16)
		_ring(socket_at + Vector3.UP * 0.015, setting, BRASS)
		socket_mark = _ring(socket_at + Vector3.UP * 0.027, setting + 0.052, TARGET)
		tool = _gem(gem, socket_at + Vector3.UP * 0.043 if kind == "remove" else GEM_HOME, _gem_size)
		if kind == "socket":
			_cylinder(.112,.05,GEM_HOME - Vector3.UP*.052,Color("#30271e"),.0,10)
			_ring(GEM_HOME - Vector3.UP * 0.024, 0.096, BRASS)
			hand_tool = _closeup("craft_setting_punch", socket_at, 1.0)
			hand_tool.hide()
		if kind == "remove":
			hand_tool = _closeup("craft_pry_tool", socket_at, 1.04)
			var left_at := socket_at + Vector3(-0.23, 0.045, 0.068)
			var right_at := socket_at + Vector3(0.23, 0.045, 0.068)
			marks = [_ring(left_at, 0.097, TARGET), _ring(right_at, 0.097, TARGET)]


func _mount(key: String, at: Vector3) -> Vector3:
	if not _mounts.has(key):
		var offsets: Array[Vector2] = [Vector2.ZERO, Vector2(-0.10,0), Vector2(0.10,0),
			Vector2(0,0.12), Vector2(0,-0.12), Vector2(-0.23,0), Vector2(0.23,0),
			Vector2(-0.21,0.19), Vector2(0.19,-0.21), Vector2(0,0.25)]
		var contact := Wardrobe.contact(subject, at, offsets)
		if contact.is_equal_approx(at):
			offsets.clear()
			for x in range(-7, 8):
				for z in range(-7, 8):
					offsets.append(Vector2(x, z) * 0.047)
			offsets.sort_custom(func(a: Vector2, b: Vector2): return a.length_squared() < b.length_squared())
			contact = Wardrobe.contact(subject, at, offsets)
		_mounts[key] = contact
	return _mounts[key]


func _crop(id: String, at: Vector3, size: float) -> Node3D:
	if id == "root_tuber":
		return _closeup("craft_tuber", at, size)
	return _model(id, at + Vector3.UP * 0.14, size * 0.62)


func _jeweler(gem: String) -> void:
	for x in [-1.04, 0, 1.04]:
		var die := _closeup("craft_facet_die", Vector3(x,0,0), 1.)
		die.name = "FacetDie%d" % int(roundf(x + 1.0))
	subject = _gem(gem, Vector3(0, 0.22, 0), 0.55)
	left_gem = _gem(gem, GEMS_AT[0], 0.50)
	right_gem = _gem(gem, GEMS_AT[1], 0.50)
	for stone: Node3D in [left_gem, right_gem]:
		var tip := _ring(Vector3(0, 0.205, -0.175), 0.049, BRASS)
		tip.reparent(stone, false)
	marks = [_ring(Vector3(-1.04, 0.15, -0.39), 0.065, BRASS),
			_ring(Vector3(1.04, 0.15, -0.39), 0.065, BRASS)]
	finished_gem = _gem(Gems.with_level(Gems.base_of(gem), mini(Gems.level_of(gem) + 1, Gems.MAX_LEVEL)),
		Vector3(0, 0.31, 0), 0.72)
	finished_gem.hide()
	_make_particles(Color("#fecc7a"), 18)


func animate(time: float, phase: float, hit: float, done: int, arranged: bool, facets: Vector2, stir: float, fill: float, held: bool, gesture: float, desired: int) -> void:
	cue.light_energy = 0.0
	if toast:
		toast.set_shader_parameter("heat", clampf(phase + done * .34, 0., 1.))
	match kind:
		"roast":
			subject.rotation.x = float(done) * PI - hit * PI + 0.11 * sin(phase * TAU)
			cue.light_energy = 0.38 + smoothstep(0.25, 0.69, phase) * (1.18 + .17 * sin(time * 17.))
			_scatter(Vector3(0, 0.31, 0), 0.45 + hit * 0.54, time, true)
			marks[0].visible = phase >= 0.62 and phase < 0.96 and done < 2
			marks[0].scale = Vector3.ONE * (1.0 + 0.16 * sin(time * 12.0))
		"stew":
			liquid.set_shader_parameter("agitation", clampf(0.25 + hit + (0.55 if held else 0.0), 0.0, 1.0))
			liquid.set_shader_parameter("foam", 0.27)
			var ladle := Vector2(sin(stir), cos(stir))
			liquid.set_shader_parameter("driver", ladle * 0.59)
			liquid.set_shader_parameter("wake", 0.91 if held else 0.22)
			for i in pieces.size():
				_place_stock_piece(i, time, stir)
			for i in simmer.size():
				var bubble := simmer[i]
				var beat := fposmod(time * (0.46 + i * 0.035) + i * 0.377, 1.0)
				var angle := i * 2.39996 + time * 0.11
				var reach := 0.29 + (i % 4) * 0.17
				bubble.position = POT + Vector3(cos(angle) * reach, 0.437 + beat * 0.028, sin(angle) * reach)
				bubble.scale = Vector3.ONE * sin(beat * PI) * 0.81
				bubble.visible = beat > 0.12 and beat < 0.83
			tool.position = POT + Vector3(sin(stir) * 0.55, 0.48 + hit * 0.19, cos(stir) * 0.55)
			tool.rotation.y = .54 + sin(stir)*.24
			tool.rotation.x = -.26
			for i in marks.size():
				var a := stir + 0.52 + i * 0.37
				marks[i].position = POT + Vector3(sin(a) * 0.68, 0.469, cos(a) * 0.68)
				marks[i].visible = done == 0 and (i == 0 or held)
		"oven":
			var pull := Vector3(0, 0, 0.49) if done > 0 else Vector3.ZERO
			var ease := smoothstep(0.0, 0.80, 1.0 - hit)
			camera.position = home + pull * ease * .64
			subject.position = OVEN_HOME + pull * ease
			rack.position = Vector3(0, 0.05, -0.26) + pull * ease
			cue.position = Vector3(0, 1.19, -0.13)
			cue.light_energy = 0.12 + clampf(phase, 0.0, 1.0) * .49
			_scatter(OVEN_HOME + Vector3.UP * 0.28, minf(0.45, phase * 0.64), time, true)
		"brew":
			surface.position.y = CUP.y + lerpf(0.30, 0.846, fill)
			surface.scale = Vector3(lerpf(0.86, 1.0, fill), 1, lerpf(0.86, 1.0, fill))
			liquid.set_shader_parameter("foam", 0.1 + fill * 0.79)
			liquid.set_shader_parameter("agitation", 0.67 if held else 0.14)
			liquid.set_shader_parameter("driver", Vector2(-0.26, -0.18))
			liquid.set_shader_parameter("wake", 0.67 if held else 0.16)
			kettle.rotation.z = lerp_angle(kettle.rotation.z, -0.15 if held else 0.0, 0.17)
			var stream_from := kettle.to_global(pour_spout)
			var stream_to := Vector3(CUP.x - 0.16, surface.position.y, CUP.z - 0.042)
			var stream := stream_from - stream_to
			pour.position = (stream_from + stream_to) * 0.5
			pour.basis = Basis(Quaternion(Vector3.UP, stream.normalized())).scaled_local(Vector3(1, stream.length(), 1))
			pour.visible = held
			marks[0].visible = done == 0
			marks[0].scale = Vector3.ONE * (1.0 + 0.03 * sin(time * 9.0) if fill > 0.77 else 1.0)
			for i in simmer.size():
				var bubble := simmer[i]
				var beat := fposmod(time * (0.42 + i * 0.031) + i * 0.133, 1.0)
				var angle := i * 2.39996
				var distance := 0.06 + i % 5 * 0.062 + beat * 0.11
				bubble.position = stream_to + Vector3(cos(angle) * distance, sin(beat * PI) * 0.029, sin(angle) * distance)
				bubble.scale = Vector3.ONE * sin(beat * PI) * (0.58 + float(i % 6) * 0.20)
				bubble.visible = fill > 0.31 and beat < 0.88
		"socket":
			if arranged:
				var slide := smoothstep(0.0, 0.20, time - _slide_time)
				tool.position = _slide_from.lerp(socket_at + Vector3.UP * (0.023 + _gem_size * (0.46 - done * 0.125 - hit * 0.05)), slide)
				tool.rotation.y = 0.0
			elif not held:
				tool.position = GEM_HOME
				tool.rotation.y = time * 1.3
			if arranged and camera.is_inside_tree():
				var zoom := smoothstep(.04, .29, time - _slide_time)
				var aspect := camera.get_viewport().get_visible_rect().size.aspect()
				var original := maxf(view_height, view_width / aspect)
				camera.size = lerpf(original, 1.06, zoom)
				camera.position = home.lerp(socket_at + camera.basis.z * 5., zoom)
				var shift := camera.basis.inverse() * (camera.position - home)
				illustration.set_shader_parameter("span", camera.size / original)
				illustration.set_shader_parameter("pan", Vector2(shift.x / aspect, -shift.y) / original)
			socket_mark.visible = done < 3
			socket_mark.scale = Vector3.ONE * (1.0 + 0.085 * sin(time * 4.4))
			hand_tool.visible = arranged and time - _slide_time > 0.20
			hand_tool.position = tool.position + Vector3.UP * (_gem_size * 0.34 + (1.0 - hit) * 0.16)
			hand_tool.rotation.z = -0.21 * (1.0 - hit)
		"remove":
			var side := -1.0 if done % 2 == 0 else 1.0
			tool.rotation.z = side * (hit * 0.28 + done * 0.04)
			tool.position = socket_at + Vector3(0, 0.043 + done * 0.042 + hit * 0.069, hit * 0.072)
			socket_mark.visible = done < 3
			var pry_side := side * (1. - 2. * smoothstep(.05,.41,hit))
			hand_tool.position = socket_at + Vector3(pry_side * (0.12 - hit * 0.058), 0.055 + hit * 0.041, 0.034)
			hand_tool.rotation.y = .79 + pry_side * .28
			hand_tool.rotation.x = -hit * 0.21
			for i in marks.size():
				marks[i].visible = done < 3 and i == desired
		"armor":
			var target := rivets[mini(done, rivets.size() - 1)].position
			var contact := rivets[maxi(0, done - 1)].position
			tool.position = target.lerp(contact, hit) + Vector3.UP * (0.038 + (1.0 - hit) * (0.44 - 0.22 * phase))
			tool.rotation.x = -0.30 * (1.0 - hit)
			tool.rotation.y = 0.91
			marks[0].position = target + Vector3.UP * 0.038
			marks[0].scale = Vector3.ONE * (1.77 - 0.87 * minf(1.0, phase))
			marks[0].visible = done < rivets.size()
			for i in rivets.size():
				rivets[i].scale.y = 0.44 if i < done else 1.0
			_scatter(contact, hit, time)
		"combine":
			left_gem.rotation.y = lerp_angle(left_gem.rotation.y, facets.x, 0.29)
			right_gem.rotation.y = lerp_angle(right_gem.rotation.y, facets.y, 0.29)
			var join := smoothstep(0.0, 0.66, 1.0 - hit) if done > 0 else 0.0
			left_gem.position = GEMS_AT[0].lerp(subject.position, join)
			right_gem.position = GEMS_AT[1].lerp(subject.position, join)
			for i in marks.size():
				marks[i].visible = done == 0
			if done > 0 and join > 0.93:
				left_gem.hide()
				right_gem.hide()
				subject.hide()
				finished_gem.show()
				finished_gem.rotation.y = time * 1.5
				_scatter(finished_gem.position, hit, time)
		"harvest":
			subject.rotation.y = gesture
			subject.position = CROP + Vector3(0, 0.79, 0.08) * maxf(fill, hit)
			marks[0].visible = done == 0
			marks[0].scale = Vector3.ONE * (1.0 + sin(time * 2.8) * 0.055)
			furrow.visible = maxf(fill, hit) > 0.16
			furrow.scale.x = 0.68 + 0.32 * maxf(fill, hit)
			_scatter(CROP - Vector3.UP * 0.07, maxf(hit, fill * 0.54), time)


func point(at: Vector3) -> Vector2:
	return camera.unproject_position(at)


func socket_point() -> Vector2:
	return point(socket_at)


func drag_gem(screen_at: Vector2) -> void:
	var where: Variant = Plane(Vector3.UP, socket_at.y + 0.12).intersects_ray(camera.project_ray_origin(screen_at), camera.project_ray_normal(screen_at))
	if where is Vector3:
		tool.position = where


func start_socket_slide(time: float) -> void:
	_slide_from = tool.position
	_slide_time = time


func _make_liquid(at: Vector3, radius: float, broth: Color, cream: Color) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	surface = _mesh(plane, at, broth)
	liquid = ShaderMaterial.new()
	liquid.shader = preload("res://src/art/craft_liquid.gdshader")
	liquid.set_shader_parameter("broth", broth)
	liquid.set_shader_parameter("cream", cream)
	surface.material_override = liquid


func _gem(gem: String, at: Vector3, size: float) -> Node3D:
	var id := Gems.item_id(gem)
	var base := Items.color(id)
	if base.v < 0.27:
		base = base.lightened(0.17)
	var carrier := Node3D.new()
	add_child(carrier)
	carrier.position = at
	var stone := SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [Vector2(0.0,-0.52), Vector2(0.94,-0.10), Vector2(1.0,0.06),
		Vector2(0.69,0.43), Vector2(0.46,0.48), Vector2(0,0.48)]
	# Keep the working axis fixed even when the stone has a chipped shoulder.
	var sides := 11
	var seed_angle := at.x * 7.3 + float(Gems.level_of(gem)) * .58
	for j in range(rings.size() - 1):
		for i in sides:
			var a := _facet_point(rings[j], i, sides, seed_angle)
			var b := _facet_point(rings[j], i+1, sides, seed_angle)
			var c := _facet_point(rings[j+1], i, sides, seed_angle)
			var d := _facet_point(rings[j+1], i+1, sides, seed_angle)
			_triangle(stone, a, b, c, base)
			_triangle(stone, b, d, c, base)
	stone.generate_normals()
	var prism := _mesh(stone.commit(), at, base)
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://src/art/craft_jewel.gdshader")
	finish.set_shader_parameter("seed_angle", seed_angle)
	finish.set_shader_parameter("tint", Color("#91c4e4") if Gems.base_of(gem) == "keen" else base)
	prism.material_override = finish
	prism.reparent(carrier, false)
	prism.position = Vector3.ZERO
	prism.scale = Vector3(size * 0.64, size * 0.71, size * 0.51)
	return carrier


func _facet_point(ring: Vector2, index: int, sides: int, seed_angle: float) -> Vector3:
	if ring.x == 0.0:
		return Vector3(0, ring.y, 0)
	var i := float(index % sides)
	var angle := i * TAU / sides + .13 * sin(i * 4.1 + seed_angle)
	var rough := sin(i * 8.7 + ring.y * 3. + seed_angle)
	var chip := .24 if int(i) == int(absf(seed_angle) * 6.) % sides else .0
	var radius := ring.x * (.95 + rough * .113 - chip)
	return Vector3(cos(angle) * radius, ring.y + rough * .078, sin(angle) * radius)


func _triangle(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	if a.is_equal_approx(b) or b.is_equal_approx(c) or c.is_equal_approx(a):
		return
	s.set_smooth_group(-1)
	for v in [a, b, c]:
		s.set_color(color)
		s.add_vertex(v)


func _closeup(id: String, at: Vector3, scale_to: float) -> Node3D:
	var model := Look.forged("workshop", id)
	if model == null:
		model = Node3D.new()
	add_child(model)
	model.position = at
	model.scale = Vector3.ONE * scale_to
	return model


func _model(id: String, at: Vector3, extent: float) -> Node3D:
	var model := Look.forged("items", id)
	if model == null:
		return _chunk(Items.color(id), Vector3.ONE * (extent * 0.60), at)
	return _fit(model, at, extent)


func _fit(model: Node3D, at: Vector3, extent: float, ground := false, top := false) -> Node3D:
	var carrier := Node3D.new()
	add_child(carrier)
	carrier.position = at
	if model:
		var bounds := Station._local_box(model, Transform3D.IDENTITY)
		var ratio := extent / maxf(0.05, maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z)))
		var origin := bounds.get_center()
		if ground:
			origin.y = bounds.end.y if top else bounds.position.y
		model.scale *= ratio
		model.position -= origin * ratio
		carrier.add_child(model)
	return carrier


func _chunk(color: Color, size: Vector3, at := Vector3.ZERO) -> MeshInstance3D:
	var base := BoxMesh.new()
	base.size = size
	return _mesh(base, at, color)


func _ring(at: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.rings = 24
	torus.ring_segments = 8
	torus.inner_radius = radius - 0.009
	torus.outer_radius = radius + 0.009
	return _mesh(torus, at, color, 0.16)


func _cylinder(radius: float, height: float, at: Vector3, color: Color, glow := 0.0, sides := 20) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius * 0.88
	shape.height = height
	shape.radial_segments = sides
	return _mesh(shape, at, color, glow)


func _mesh(shape: Mesh, at: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	model.mesh = shape
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.56
	mat.emission_enabled = glow > 0.0
	mat.emission = color
	mat.emission_energy_multiplier = glow
	model.material_override = mat
	add_child(model)
	model.position = at
	return model


func _make_particles(color: Color, count: int) -> void:
	for i in count:
		var particle := _cylinder(0.013 + i%4 * 0.004, 0.016, Vector3.ZERO, color, 0.36 if kind != "harvest" else 0.0, 5)
		particle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		particles.append(particle)


func _scatter(at: Vector3, amount: float, time: float, ambient := false) -> void:
	for i in particles.size():
		var p := particles[i]
		var step := fposmod(time * (0.41 + 0.012 * i) + i * 0.274, 1.0) if ambient else (1.0 - amount)
		var a := float(i) * 2.39996
		var spread := (0.16 + step * 0.62) * (1.45 if ambient else 1.0)
		p.position = at + Vector3(cos(a) * spread, 0.63 * sin(step * PI), sin(a) * spread * 0.64)
		p.scale = Vector3.ONE * (1.0 - step * 0.88)
		p.visible = amount > 0.05 and (not ambient or i < int(amount * 19.0))


func _light(at: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	add_child(light)
	light.position = at
	return light
