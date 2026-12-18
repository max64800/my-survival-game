extends Node3D
const Sculpt=preload("res://src/art/workshop_sculpt.gd")
var catalogue:Array=Sculpt.WORN
var make_sample:Callable
var comparison_folder:=""
var camera:=Camera3D.new()
var key:=DirectionalLight3D.new()
var edge:=DirectionalLight3D.new()
var turntable:=Node3D.new()
var menu:=OptionButton.new()
var title:=Label.new()
var counter:=Label.new()
var compare:Button
var orbit:Button
var cold:Button
var photos:=TextureRect.new()
var drag:=false
var yaw:=.54
var pitch:=.32
var distance:=1.
var idx:=0
var cache:Dictionary={}

func _ready() -> void:
	Engine.max_fps=60
	get_window().min_size=Vector2i(960,600)
	add_child(turntable)
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("151e29")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c6dcff")
	env.ambient_light_energy=.61
	env.ssao_enabled=true
	env.ssao_radius=.24
	camera.environment=env
	add_child(key)
	key.rotation_degrees=Vector3(-48,-38,0)
	key.light_energy=2.
	key.shadow_enabled=true
	key.directional_shadow_max_distance=18.
	add_child(edge)
	edge.rotation_degrees=Vector3(-23,148,0)
	edge.light_energy=2.3
	interface()
	lighting()
	select(0)
	if "--test" in OS.get_cmdline_user_args(): verify()

func button(box:Control,caption:String,fn:Callable,toggle:=false) -> Button:
	var b:=Button.new()
	b.focus_mode=Control.FOCUS_NONE
	b.text=caption
	b.custom_minimum_size=Vector2(64,49)
	b.toggle_mode=toggle
	b.pressed.connect(fn)
	b.add_theme_font_size_override("font_size",19)
	for state in ["normal","hover","pressed"]:
		var style:=StyleBoxFlat.new()
		style.bg_color=Color("253444" if state=="normal" else ("3a4c5e" if state=="hover" else "bc8549"))
		style.set_corner_radius_all(6)
		style.content_margin_left=19.
		style.content_margin_right=19.
		b.add_theme_stylebox_override(state,style)
	box.add_child(b)
	return b

func interface() -> void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	var root:=Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var topline:=Label.new()
	topline.text="D W A R V E S   N E V E R   F A L L      /      W O R K S H O P     III"
	if make_sample.is_valid(): topline.text="D W A R V E S   N E V E R   F A L L      /      M A T E R I A L S"
	topline.position=Vector2(40,30)
	topline.add_theme_color_override("font_color",Color("edb873"))
	topline.add_theme_font_size_override("font_size",14)
	root.add_child(topline)
	title.position=Vector2(38,54)
	title.add_theme_font_size_override("font_size",35)
	root.add_child(title)
	root.add_child(menu)
	menu.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu.position=Vector2(root.size.x-397,44)
	menu.size=Vector2(352,51)
	menu.focus_mode=Control.FOCUS_NONE
	menu.get_popup().max_size=Vector2i(550,510)
	for id:String in catalogue:
		menu.add_item(id.trim_prefix("piece_").capitalize())
	menu.item_selected.connect(select)
	root.add_child(photos)
	photos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	photos.offset_left=28
	photos.offset_right=-28
	photos.offset_top=115
	photos.offset_bottom=-131
	photos.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photos.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	photos.visible=false
	photos.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var row:=HBoxContainer.new()
	root.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	row.grow_horizontal=Control.GROW_DIRECTION_BOTH
	row.position.y-=85
	row.add_theme_constant_override("separation",12)
	button(row,"‹  Previous",func():select(idx-1))
	button(row,"Next  ›",func():select(idx+1))
	compare=button(row,"Compare",toggle)
	orbit=button(row,"Rotate",func():pass,true)
	cold=button(row,"Cold light",lighting,true)
	button(row,"Reset",reset)
	root.add_child(counter)
	counter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	counter.position.y-=127
	counter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	counter.add_theme_color_override("font_color",Color("acbdca"))
	counter.mouse_filter=Control.MOUSE_FILTER_IGNORE

func lighting() -> void:
	key.light_color=Color("90bff2" if cold.button_pressed else "ffdaad")
	edge.light_color=Color("ffc788" if cold.button_pressed else "88bcff")

func model(id:String) -> Node3D:
	if make_sample.is_valid(): return make_sample.call(id)
	var mesh:=MeshInstance3D.new()
	mesh.mesh=Sculpt.sculpt(id)
	Sculpt.mount_heat(mesh,id)
	return mesh

func select(i:int) -> void:
	idx=posmod(i,catalogue.size())
	menu.select(idx)
	title.text=menu.get_item_text(idx)
	var id:String=catalogue[idx]
	for child in turntable.get_children(): child.visible=false
	if not cache.has(id):
		var holder:=Node3D.new()
		turntable.add_child(holder)
		var obj:=model(id)
		holder.add_child(obj)
		var first:=true
		var box:=AABB()
		for mi:MeshInstance3D in holder.find_children("*","MeshInstance3D",true,false):
			var bounds:=holder.global_transform.affine_inverse()*mi.global_transform*mi.get_aabb()
			box=bounds if first else box.merge(bounds)
			first=false
		var factor:=2.35/box.size.length()
		holder.scale=Vector3.ONE*factor
		holder.position=-box.get_center()*factor
		cache[id]=holder
	cache[id].visible=true
	reset()
	refresh()

func toggle() -> void:
	photos.visible=not photos.visible
	refresh()

func refresh() -> void:
	turntable.visible=not photos.visible
	compare.text="Live 3D" if photos.visible else "Compare"
	if photos.visible:
		var file:String=catalogue[idx]+".jpg"
		if comparison_folder.is_empty(): photos.texture=load("res://"+file)
		else:
			var plate:=Image.load_from_file(comparison_folder.path_join(file))
			if plate: photos.texture=ImageTexture.create_from_image(plate)
	counter.text="%02d   /   %02d          •          Drag to rotate         Scroll to zoom         Space to compare         ←  → to browse"%[idx+1,catalogue.size()]

func reset() -> void:
	distance=1.
	yaw=.54
	pitch=.32
	if catalogue[idx] in ["copper_drip_basin","chopping_block"]: pitch=.62

func _process(dt:float) -> void:
	if orbit.button_pressed and not photos.visible: yaw+=dt*.44
	turntable.rotation.y=-yaw
	camera.size=3.16*distance
	turntable.position.y=.086
	camera.position=Vector3(0,sin(pitch),cos(pitch))*6.
	camera.look_at(Vector3.ZERO)

func _input(e:InputEvent) -> void:
	if e is InputEventMouseButton and not e.pressed: drag=false

func _unhandled_input(e:InputEvent) -> void:
	if e is InputEventMouseMotion and drag:
		orbit.button_pressed=false
		yaw-=e.relative.x*.008
		pitch=clampf(pitch+e.relative.y*.006,-1.46,1.46)
	if e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_LEFT: drag=true
			MOUSE_BUTTON_WHEEL_UP: distance=maxf(.32,distance*.9)
			MOUSE_BUTTON_WHEEL_DOWN: distance=minf(2.3,distance/.9)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE: toggle()
			KEY_LEFT: select(idx-1)
			KEY_RIGHT: select(idx+1)
			KEY_ESCAPE:
				if photos.visible: toggle()
				else: reset()

func verify() -> void:
	for i in catalogue.size():
		select(i)
		await get_tree().process_frame
		toggle()
		assert(photos.texture!=null)
		await get_tree().process_frame
		toggle()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("FORGE_DIR")+"/"+catalogue[i]+".png")
	cache.clear()
	for child in get_children(): child.queue_free()
	set_process(false)
	await get_tree().process_frame
	await get_tree().process_frame
	print("SHOWROOM_OK ",catalogue.size())
	get_tree().quit()
