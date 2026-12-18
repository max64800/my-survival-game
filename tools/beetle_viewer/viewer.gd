extends Node3D

const Motion = preload("res://src/combat/beetle_motion.gd")
const SKINS = ["mossy","ember","frost","spore"]
const CLIPS = ["Idle","Walk","Run","Bite","Charge","Flinch","Dazed","Collapse","Clack"]
const LENGTH = [7.,3.,2.,2.15,3.,1.5,3.5,3.8,1.58]
var cam:=Camera3D.new()
var key:=DirectionalLight3D.new()
var rim:=DirectionalLight3D.new()
var actor:Node3D
var eye:StandardMaterial3D
var lamps:Array=[]
var motion:Motion
var yaw:=.48
var tilt:=.26
var radius:=3.12
var dragging:=false
var playing:=true
var clip:=0
var elapsed:=0.
var rate:=1.
var seek:=HSlider.new()
var stamp:=Label.new()
var ui:=Control.new()
var buttons:Dictionary={}
var cool:=false
var scenes:Dictionary={}
var shell_profile:=PackedVector3Array()

func _ready() -> void:
	Engine.max_fps=90
	get_window().min_size=Vector2i(900,570)
	stage()
	interface()
	buttons.Mossy.pressed.emit()
	buttons.Idle.pressed.emit()
	orbit()
	if "--test" in OS.get_cmdline_user_args():
		verify()

func stage() -> void:
	add_child(cam)
	cam.fov=36
	cam.near=.025
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("111923")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("bbcdea")
	env.ambient_light_energy=.62
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled=true
	env.ssao_radius=.18
	env.ssao_intensity=2.4
	cam.environment=env
	add_child(key)
	add_child(rim)
	key.rotation_degrees=Vector3(-39,148,0)
	key.shadow_enabled=true
	key.directional_shadow_max_distance=8.
	rim.rotation_degrees=Vector3(-24,-37,0)
	light()
	var rock:=CylinderMesh.new()
	rock.top_radius=1.37
	rock.bottom_radius=1.43
	rock.height=.22
	rock.radial_segments=128
	var stone:=StandardMaterial3D.new()
	stone.albedo_texture=preload("res://assets/textures/kit/greystone_dark.png")
	stone.albedo_color=Color("454b54")
	stone.uv1_triplanar=true
	stone.uv1_scale=Vector3.ONE*.72
	stone.roughness=.95
	rock.material=stone
	var base:=MeshInstance3D.new()
	base.mesh=rock
	base.position.y=-.12
	add_child(base)
	var brass:=StandardMaterial3D.new()
	brass.albedo_color=Color("735538")
	brass.roughness=.48
	brass.metallic=.46
	for r:float in [1.18,1.20,1.36]:
		var ring:=TorusMesh.new()
		ring.inner_radius=r-.005
		ring.outer_radius=r+.005
		ring.rings=144
		ring.ring_segments=6
		ring.material=brass
		var band:=MeshInstance3D.new()
		band.mesh=ring
		band.position.y=-.01
		add_child(band)

func light() -> void:
	key.light_color=Color("91c9ff" if cool else "ffce98")
	rim.light_color=Color("ffc381" if cool else "91c9ff")
	key.light_energy=1.77
	rim.light_energy=2.65

func skin(kind:String) -> void:
	if actor: actor.queue_free()
	actor=Node3D.new()
	add_child(actor)
	actor.scale=Vector3.ONE*.9
	actor.set_meta("look",kind)
	if not scenes.has(kind):
		scenes[kind]=load("res://assets/models/creatures/rock_beetle_"+kind+".glb")
	var rig:=scenes[kind].instantiate() as Node3D
	shell_profile.clear()
	rig.rotation.y=PI
	actor.add_child(rig)
	lamps.clear()
	eye=null
	rig.set_meta("stone_mats",[])
	for mi:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		for i in mi.mesh.get_surface_count():
			var mat:=mi.get_active_material(i) as StandardMaterial3D
			if not mat: continue
			var id:=mat.resource_name
			if not id.begins_with("eye") and not id.begins_with("glow"): continue
			var own:=mat.duplicate() as StandardMaterial3D
			own.resource_name=id
			own.emission_enabled=true
			mi.set_surface_override_material(i,own)
			if id.begins_with("eye"): eye=own
			else:
				own.emission=Color.WHITE if own.emission_texture else own.albedo_color
				lamps.append([own,maxf(.8,own.emission_energy_multiplier)])
	preload("res://src/art/beetle_shell.gd").apply_to(actor,rig)
	var body:=rig.find_child("body",true,false) as MeshInstance3D
	var mats: Array=[]
	for i in body.mesh.get_surface_count(): mats.append(body.get_active_material(i))
	body.mesh=load("res://assets/models/ember/rock_beetle_"+kind+"_body.res")
	for i in mats.size(): body.set_surface_override_material(i,mats[i])
	motion=Motion.new(rig)
	for s in SKINS: buttons[s.capitalize()].button_pressed=s==kind
	pose()

func pose() -> void:
	var t:=elapsed
	var pace:=0.
	var tell:=0.
	var snap:=0.
	var hurt:=0.
	var charge:=false
	var stun:=0.
	var rear:=0.
	actor.rotation=Vector3.ZERO
	actor.position=Vector3.ZERO
	match clip:
		1: pace=1.8
		2: pace=4.5
		3:
			tell=t/.7 if t<.7 else 0.
			if t>=.7: snap=maxf(0.,1.-(t-.7)/.3)
		4:
			charge=t<1.64
			tell=minf(1.,t/1.1)
			rear=smoothstep(0.,.15,tell)*(1.-smoothstep(.44,.54,tell))
			pace=5.4*smoothstep(.48,.62,t)*(1.-smoothstep(1.46,1.8,t))
			if not charge: tell=0.
		5: hurt=1.-smoothstep(.03,.4,t)
		6: stun=1.-smoothstep(2.65,3.5,t)
		7: hurt=1.-smoothstep(0.,.25,t)
	actor.rotation.x=-.22*rear+.3*hurt
	actor.position.y=.045*rear+.054*hurt
	var clock:=minf(t,.82) if clip==7 else t
	motion.last=-1.
	motion.advance(clock,pace,.9)
	motion.phase=fposmod(clock*roundf(LENGTH[clip]*motion.cycle_rate)/LENGTH[clip],1.)
	if clip==4: motion.phase=fposmod(maxf(0.,t-.5)*6.85,1.)
	motion.pose(tell,snap,hurt,charge,stun)
	if clip==7:
		motion.collapse(t)
		var fall:=smoothstep(.06,.67,t)
		actor.rotation.z=fall*2.68+sin(t*20.)*exp(-t*3.)*.31
		# Roll on the contour of this skin's armour, then settle on the back.
		if shell_profile.is_empty():
			for part:MeshInstance3D in [motion.body,motion.body.get_node("Shale"),motion.body.get_node("Spines")]:
				for i in part.mesh.get_surface_count():
					var vertices:PackedVector3Array=part.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
					for j in range(0,vertices.size(),5):
						shell_profile.append(vertices[j])
		var relative:=motion.body.global_transform
		var low:=0.
		for point in shell_profile:
			low=minf(low,(relative*point).y)
		actor.position=Vector3(.32*sin(fall*PI),-low-.01+.12*sin(PI*fall),0.)
	eye.emission=Color(1.,.08,0.) if charge else Color(1.,.85,.4)
	eye.albedo_color=Color(.7,.05,0.) if charge else Color(1.,.9,.5)
	eye.emission_energy_multiplier=(1.5 if charge else .6)*(1.-smoothstep(.15,.68,t) if clip==7 else 1.)
	for pair in lamps:
		pair[0].emission_energy_multiplier=pair[1]*(.7+.3*sin(clock*1.8))*(2.6 if charge else 1.)
	seek.set_value_no_signal(t)
	stamp.text="%04.2f  /  %04.2f s"%[t,LENGTH[clip]]

func orbit() -> void:
	var aim:=Vector3(0,.29+(.14*smoothstep(.05,.63,elapsed) if clip==7 else 0.),0)
	cam.position=aim+Vector3(sin(yaw)*cos(tilt),sin(tilt),-cos(yaw)*cos(tilt))*radius
	cam.look_at(aim)

func _process(delta:float) -> void:
	var turn:=float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A))
	if buttons.Orbit.button_pressed: turn+=.37
	yaw+=turn*delta
	orbit()
	if playing:
		elapsed=fposmod(elapsed+delta*rate,LENGTH[clip])
		pose()

func _input(event:InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
		dragging=false
	if event is InputEventMouseMotion and dragging:
		yaw-=event.relative.x*.008
		tilt=clampf(tilt+event.relative.y*.007,.02,1.53)
		buttons.Orbit.button_pressed=false

func _unhandled_input(event:InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT: dragging=true
			MOUSE_BUTTON_WHEEL_UP: radius=maxf(.92,radius*.9)
			MOUSE_BUTTON_WHEEL_DOWN: radius=minf(5.,radius/.9)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: pause()
			KEY_R: reset()
			KEY_F11: get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			KEY_ESCAPE: get_window().mode=Window.MODE_WINDOWED
			_:
				if event.keycode>=KEY_1 and event.keycode<=KEY_9: select(event.keycode-KEY_1)

func select(index:int) -> void:
	clip=index
	elapsed=0.
	playing=true
	buttons.Pause.text="Pause"
	seek.max_value=LENGTH[index]
	for i in CLIPS.size(): buttons[CLIPS[i]].button_pressed=i==index
	pose()

func pause() -> void:
	playing=not playing
	buttons.Pause.text="Pause" if playing else "Play"

func reset() -> void:
	yaw=.48
	tilt=.26
	radius=3.12
	buttons.Orbit.button_pressed=false
	orbit()

func style(bg:String,edge:String) -> StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=Color(bg)
	box.border_color=Color(edge)
	box.set_border_width_all(1)
	box.set_corner_radius_all(5)
	box.content_margin_left=17
	box.content_margin_right=17
	box.content_margin_top=9
	box.content_margin_bottom=9
	return box

func row(y:float) -> HBoxContainer:
	var h:=HBoxContainer.new()
	ui.add_child(h)
	h.set_anchors_preset(Control.PRESET_TOP_WIDE if y>=0 else Control.PRESET_BOTTOM_WIDE)
	h.offset_left=42
	h.offset_right=-42
	h.offset_top=y
	h.offset_bottom=y+46
	h.add_theme_constant_override("separation",10)
	h.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return h

func label(parent:Control,s:String,sz:int,c:String) -> Label:
	var l:=Label.new()
	parent.add_child(l)
	l.text=s
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",Color(c))
	return l

func button(parent:Control,s:String,fn:Callable,toggle:=false) -> Button:
	var b:=Button.new()
	parent.add_child(b)
	buttons[s]=b
	b.text=s
	b.focus_mode=Control.FOCUS_NONE
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.toggle_mode=toggle
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_stylebox_override("normal",style("151e29","374454"))
	b.add_theme_stylebox_override("hover",style("253342","c29b65"))
	for state in ["pressed","hover_pressed"]:
		b.add_theme_stylebox_override(state,style("e2b579","ffd797"))
		b.add_theme_color_override("font_"+state+"_color",Color("171618"))
	if fn.is_valid(): b.pressed.connect(fn)
	return b

func interface() -> void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var fade:=TextureRect.new()
	ui.add_child(fade)
	fade.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	fade.offset_top=-270
	fade.offset_bottom=0
	fade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var tex:=GradientTexture2D.new()
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color("0a101900"),Color("0a1019fb")])
	tex.fill_to=Vector2(0,.57)
	fade.texture=tex
	fade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	fade.stretch_mode=TextureRect.STRETCH_SCALE
	var top:=row(29)
	var heading:=VBoxContainer.new()
	top.add_child(heading)
	label(heading,"D W A R V E S   N E V E R   F A L L     /     B E S T I A R Y    0 1",13,"edbd80")
	label(heading,"Rock Beetle",35,"fff2dc")
	top.add_spacer(false)
	var skins:=row(39)
	skins.add_spacer(false)
	label(skins,"VARIANT   ",14,"b5bec9")
	for s in SKINS: button(skins,s.capitalize(),skin.bind(s),true)
	var nav:=row(-196)
	label(nav,"Drag to rotate     /     Scroll to zoom     /     Space to pause     /     1-9 to replay",16,"cfd7df")
	nav.add_spacer(false)
	button(nav,"Orbit",Callable(),true)
	button(nav,"Cold light",func(): cool=not cool; light(),true)
	button(nav,"Reset view",reset)
	var actions:=row(-135)
	for i in CLIPS.size():
		var b:=button(actions,CLIPS[i],select.bind(i),true)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var bar:=row(-74)
	button(bar,"Pause",pause).custom_minimum_size.x=106
	bar.add_child(seek)
	seek.step=.001
	seek.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	seek.focus_mode=Control.FOCUS_NONE
	seek.scrollable=false
	seek.value_changed.connect(scrub)
	bar.add_child(stamp)
	stamp.custom_minimum_size.x=125
	stamp.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for n:float in [.25,.5,1.]:
		button(bar,str(n)+"x",speed.bind(n),true)
	speed(1.)

func speed(n:float) -> void:
	rate=n
	for r:float in [.25,.5,1.]: buttons[str(r)+"x"].button_pressed=n==r

func scrub(v:float) -> void:
	if playing: pause()
	elapsed=v
	pose()

func verify() -> void:
	for s in SKINS:
		buttons[s.capitalize()].pressed.emit()
		for c in CLIPS:
			buttons[c].pressed.emit()
			seek.value=.56
			await get_tree().process_frame
			if playing or not actor.find_child("Spines",true,false) or eye==null:
				push_error("Pose verification failed "+s+" "+c)
				get_tree().quit(1)
				return
			buttons.Pause.pressed.emit()
	buttons.Mossy.pressed.emit()
	buttons.Bite.pressed.emit()
	buttons["Cold light"].pressed.emit()
	buttons["Cold light"].pressed.emit()
	buttons.Orbit.button_pressed=true
	buttons["0.25x"].pressed.emit()
	await get_tree().create_timer(.35).timeout
	buttons["Reset view"].pressed.emit()
	seek.value=.62
	yaw=.22
	for i in 10: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var folder:=OS.get_environment("BEETLE_TEST_DIR")
	if not folder.is_empty():
		get_viewport().get_texture().get_image().save_png(folder.path_join("ViewerCheck.png"))
		select(8)
		for moment:float in [.42,.58,.79,.94]:
			scrub(moment)
			for frame in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(folder.path_join("Snap%d.png"%roundi(moment*100)))
		yaw=1.51
		for frame in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder.path_join("Profile.png"))
		yaw=.22
		for index in [2,4,7]:
			select(index)
			scrub(.87)
			for frame in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(folder.path_join(CLIPS[index]+".png"))
	print("VIEWER_OK")
	get_tree().quit()
