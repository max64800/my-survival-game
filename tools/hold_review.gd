extends "res://tools/hold_gallery.gd"
var menu:=OptionButton.new()
var list:Array[String]=[]
var models:Array[Node3D]=[]
var pivots:Array[Node3D]=[]
var angle:=.43
var tilt:=.29
var zoom:=1.
var moving:=false
var elapsed:=0.
var layer:=CanvasLayer.new()
class GalleryControls extends Control:
	var route:Callable
	func _input(e:InputEvent) -> void:
		route.call(e)

var ui:=GalleryControls.new()
var images:=TextureRect.new()
var compare:Button
var tabs:=HBoxContainer.new()
var shots:=""
var label:=Label.new()

func capture_all() -> void:
	Engine.max_fps=60
	root.title="Dwarves Never Fall   |   Workshop and bestiary"
	root.add_child(layer)
	ui.route=_input_event
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	images.visible=false
	ui.add_child(images)
	images.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	images.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	images.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	images.offset_top=106
	images.offset_bottom=-83
	images.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(tabs)
	tabs.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	tabs.grow_horizontal=Control.GROW_DIRECTION_BOTH
	tabs.position.y=55
	tabs.add_theme_constant_override("separation",9)
	for i in 3:
		var n:=i
		add_option(KINDS[n])
		button(KINDS[n].capitalize(),func():choose(n))
	var first:=list.size()
	for id:String in ["gem_bench", "anvil", "smelter", "twin_smelter", "kiln", "stone_oven", "bed", "bellows", "campfire", "carpenters_vise", "chopping_block", "cooking_pot", "copper_drip_basin", "crate_ore_fill", "crystal_sconce", "drip_bucket", "farm_plot", "glow_lamp", "glow_marker", "grindstone", "tanning_rack", "training_dummy", "piece_ladder"]:
		add_option(id)
	for f in ResourceLoader.list_directory("res://assets/models/stations"):
		if f.ends_with(".glb") and not f.get_basename() in list: add_option(f.get_basename())
	var home:=list.size()
	add_option("piece_table")
	for id:String in Pieces.LIST:
		if id!="table" and not ("piece_"+id) in list and Pieces.LIST[id].group in GROUPS: add_option("piece_"+id)
	button("Workshop",func():choose(first))
	button("Furniture",func():choose(home))
	menu.focus_mode=Control.FOCUS_NONE
	tabs.add_child(menu)
	menu.custom_minimum_size.x=254
	menu.fit_to_longest_item=false
	menu.item_selected.connect(choose)
	menu.get_popup().max_size=Vector2i(540,560)
	button("‹",func():choose(menu.selected-1))
	button("›",func():choose(menu.selected+1))
	compare=button("Compare",toggle)
	ui.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	label.position.y-=75
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color",Color("edc78f"))
	label.add_theme_font_size_override("font_size",21)
	choose(first)
	process_frame.connect(update)
	if "--verify" in OS.get_cmdline_user_args():
		for i in [0,1,2,3,home,list.size()-1]:
			choose(i)
			for frame in 5: await process_frame
			if i in [0,1,2,3,home]:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(out.get_base_dir()+"/Preview"+str(i)+".png")
			toggle()
			await process_frame
			assert(images.visible)
			toggle()
		for i in list.size():
			choose(i)
			assert(pivots[0].transform.is_finite() and pivots[0].scale.x<100.)
			assert(FileAccess.file_exists(shots))
			await process_frame
		images.texture=null
		layer.queue_free()
		stage.queue_free()
		process_frame.disconnect(update)
		await process_frame
		await process_frame
		print("REVIEW_OK ",list.size())
		quit()

func add_option(id:String) -> void:
	list.append(id)
	menu.add_item(id.trim_prefix("piece_").capitalize())

func button(title:String,fn:Callable) -> Button:
	var b:=Button.new()
	b.focus_mode=Control.FOCUS_NONE
	b.text=title
	b.custom_minimum_size=Vector2(47,45)
	b.pressed.connect(fn)
	tabs.add_child(b)
	return b

func choose(index:int) -> void:
	index=posmod(index,list.size())
	menu.select(index)
	for pivot in pivots: pivot.queue_free()
	pivots.clear()
	models.clear()
	zoom=1.
	var id:=list[index]
	var group:=index<3
	angle=.21 if index==0 else .59
	tilt=.18 if group else .40
	shots=out.path_join(id+".jpg")
	stage.visible=true
	var viewing:=images.visible
	images.visible=false
	for i in (4 if group else 1):
		var pivot:=Node3D.new()
		stage.add_child(pivot)
		var item:=enemy(id,i) if group else (furnishing(id.trim_prefix("piece_")) if id.begins_with("piece_") else Look.forged("stations",id))
		if id=="crate_ore_fill": item.add_child(Look.forged("stations","crate_ore"))
		pivot.add_child(item)
		models.append(item)
		pivots.append(pivot)
		var box:=AABB()
		var first:=true
		for part:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):
			if not part.visible: continue
			var bounds:=part.global_transform*part.get_aabb()
			box=bounds if first else box.merge(bounds)
			first=false
		if group:
			pivot.position=Vector3((i-1.5)*1.84,-.56,0)
		else:
			item.position-=box.get_center()
			pivot.scale=Vector3.ONE*(1.97/maxf(.01,box.size.length()))
	if viewing: toggle()
	else: caption()
	update()

func toggle() -> void:
	if images.visible:
		images.visible=false
	elif FileAccess.file_exists(shots):
		images.texture=ImageTexture.create_from_image(Image.load_from_file(shots))
		images.visible=true
	caption()

func caption() -> void:
	compare.text="Back to 3D" if images.visible else "Compare"
	if images.visible:
		label.text="←   Previous      /      Next   →                 Space   ·   Live 3D"
	else:
		var hint:="Mossy     /     Ember     /     Frost     /     Spore" if models.size()==4 else menu.get_item_text(menu.selected)
		label.text=hint+"           •           Drag to rotate      /      Scroll to zoom      /      Space to compare"

func update() -> void:
	stage.visible=not images.visible
	if images.visible: return
	elapsed+=minf(root.get_process_delta_time(),.05)
	for i in models.size():
		pivots[i].rotation.y=-angle
		if models.size()==4: MonsterModel.animate(models[i],0.,1.,elapsed)
	camera.size=(7.55*root.size.y/float(root.size.x) if models.size()==4 else 2.65)*zoom
	camera.position=Vector3(0,sin(tilt),cos(tilt))*8.
	camera.look_at(Vector3.ZERO)

func _input_event(e:InputEvent) -> void:
	if e is InputEventMouseMotion and moving:
		angle+=e.relative.x*.008
		tilt=clampf(tilt+e.relative.y*.006,-1.21,1.35)
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT: moving=e.pressed
		if e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom=maxf(.38,zoom*.89)
		if e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom=minf(2.5,zoom*1.12)
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_LEFT: choose(menu.selected-1)
			KEY_RIGHT: choose(menu.selected+1)
			KEY_SPACE: toggle()
			KEY_R: choose(menu.selected)
			KEY_ESCAPE:
				if images.visible: toggle()
				else: choose(menu.selected)
