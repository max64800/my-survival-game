extends Node3D

const Motion = preload("res://src/combat/bat_motion.gd")
const SKINS = ["mossy","ember","frost","spore"]
const CLIPS = ["Hover","Flight","Bank","Dive","Roost","Launch","Flinch","Dazed","Pass"]
const LENGTH = [TAU*7./9.,TAU*5./9.,TAU*6./9.,2.7,6.,3.4,1.8,3.2,3.5]
var mount:=Node3D.new()
var ceiling:=MeshInstance3D.new()
var motion:Motion
var cam:=Camera3D.new()
var key:=DirectionalLight3D.new()
var rim:=DirectionalLight3D.new()
var actor:Node3D
var eyes:Array=[]
var lamps:Array=[]
var original:=false
var yaw:=.24
var tilt:=.22
var radius:=2.47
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
var rig:Node3D


func _ready() -> void:
	Engine.max_fps=90
	get_window().min_size=Vector2i(900,570)
	stage()
	interface()
	buttons.Mossy.pressed.emit()
	buttons.Hover.pressed.emit()
	orbit()
	if "--test" in OS.get_cmdline_user_args():
		verify()

func stage() -> void:
	add_child(cam)
	add_child(mount)
	add_child(ceiling)
	var ledge:=CylinderMesh.new()
	ledge.height=.22
	ledge.top_radius=.47
	ledge.bottom_radius=.28
	ledge.radial_segments=9
	var surface:=StandardMaterial3D.new()
	surface.albedo_texture=preload("res://assets/textures/kit/greystone_b.png")
	surface.uv1_triplanar=true
	surface.albedo_color=Color("89858a")
	ledge.material=surface
	ceiling.mesh=ledge
	ceiling.position.y=1.31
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
	mount.add_child(actor)
	actor.scale=Vector3.ONE
	actor.set_meta("look",kind)
	if not scenes.has(kind):
		scenes[kind]=load("res://assets/models/creatures/cave_bat_"+kind+".glb")
	rig=scenes[kind].instantiate() as Node3D
	rig.rotation.y=PI
	actor.add_child(rig)
	lamps.clear()
	eyes.clear()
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
			if id.begins_with("eye"): eyes.append(own)
			else:
				own.emission=Color.WHITE if own.emission_texture else own.albedo_color
				lamps.append([own,maxf(.8,own.emission_energy_multiplier)])
	actor.set_meta("forged_root",rig)
	motion=Motion.new(actor)
	if not original: preload("res://src/art/bat.gd").apply_to(actor,rig)
	var detail=preload("res://src/art/ember_detail.gd")
	var swaps:=detail.fit(actor,"cave_bat")
	actor.set_meta("detail_paints",swaps)
	detail.dress(swaps,true)
	for s in SKINS: buttons[s.capitalize()].button_pressed=s==kind
	pose()

func pose() -> void:
	var t:=elapsed
	var roost:=clip==4 or (clip==5 and t<.55)
	var wake:=clampf((t-.55)/.72,0.,1.) if clip==5 else 1.
	var attack:=clip==3 or clip==8
	var wind:=clampf((t-.52)/.6,0.,1.) if attack and t<1.12 else 0.
	var bite:=maxf(0.,1.-(t-1.12)/.3) if attack and t>=1.12 else 0.
	var hurt:=1.-smoothstep(.04,.38,t) if clip==6 else 0.
	var pace:=0. if clip in [0,4,6,7] else 3.
	var bank:=sin(TAU*t/LENGTH[2]) if clip==2 else 0.
	mount.position=Vector3(0,.28,0)
	mount.rotation=Vector3.ZERO
	ceiling.visible=clip in [4,5]
	if clip==5: mount.position.y=lerpf(1.2,.28,smoothstep(.0,.65,wake))
	if roost: mount.position.y=1.2
	if clip==2: mount.rotation.y=.77*bank
	if attack:
		var plunge:=smoothstep(.86,1.26,t)
		var climb:=smoothstep(1.26,2.18,t)
		mount.position.y+=.13*smoothstep(.25,.86,t)-.31*plunge+.18*climb
		if clip==8:
			var loop:=smoothstep(1.76,3.5,t)
			mount.position.z=.98-1.96*smoothstep(.6,1.73,t)+1.96*loop
			mount.position.x=-.79*sin(PI*loop)
			mount.rotation.y=TAU*loop
			mount.rotation.x=-.28*sin(plunge*PI)+.29*sin(climb*PI)
	actor.set_meta("roosting",roost)
	motion.advance(t,pace,1.,roost,bank,wake,original)
	if original: motion.attack(wind,bite,hurt)
	else: motion.combat(wind,bite,hurt)
	if clip==7: actor.rotation.z+=.36*sin(t*6.)*sin(PI*t/LENGTH[7])
	for eye in eyes: eye.emission_energy_multiplier=.6+8.*wind
	for pair in lamps: pair[0].emission_energy_multiplier=pair[1]*(.7+.3*sin(t*1.8))
	for lid in motion.lids:
		var blink:=sin(minf(1.,fposmod(t,3.72)/.18)*PI)
		lid[0].basis=lid[1]*Basis(Vector3.RIGHT,2.6*(1. if roost else maxf(blink,hurt)))
	seek.set_value_no_signal(t)
	stamp.text="%04.2f  /  %04.2f s"%[t,LENGTH[clip]]

func orbit() -> void:
	var aim:=Vector3(0,.78,0)
	if clip in [3,5,8]:
		aim.y=.69+.65*(mount.position.y-.28) if clip!=5 else .71
		if clip==5: aim.y-=.14*sin(PI*clampf((elapsed-.55)/.72,0.,1.))
	var distance:=radius*(1.21 if clip in [3,5] else 1.)
	cam.position=aim+Vector3(sin(yaw)*cos(tilt),sin(tilt),-cos(yaw)*cos(tilt))*distance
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
		tilt=clampf(tilt+event.relative.y*.007,-.77,1.53)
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
	if index==8 or clip==8:
		yaw=1.23 if index==8 else .24
		radius=4.15 if index==8 else 2.47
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
	yaw=1.23 if clip==8 else .24
	tilt=.22
	radius=4.15 if clip==8 else 2.47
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
	label(heading,"D W A R V E S   N E V E R   F A L L     /     B E S T I A R Y    0 3",13,"edbd80")
	label(heading,"Cave Bat",35,"fff2dc")
	top.add_spacer(false)
	var skins:=row(39)
	skins.add_spacer(false)
	label(skins,"VARIANT   ",14,"b5bec9")
	for s in SKINS: button(skins,s.capitalize(),skin.bind(s),true)
	var nav:=row(-196)
	label(nav,"Drag to rotate     /     Scroll to zoom     /     Space to pause     /     1-9 to replay",16,"cfd7df")
	nav.add_spacer(false)
	button(nav,"Before",compare,true)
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

func compare() -> void:
	original=buttons.Before.button_pressed
	skin(actor.get_meta("look"))

func speed(n:float) -> void:
	rate=n
	for r:float in [.25,.5,1.]: buttons[str(r)+"x"].button_pressed=n==r

func scrub(v:float) -> void:
	if playing: pause()
	elapsed=v
	pose()

func verify() -> void:
	var folder:=OS.get_environment("BAT_TEST_DIR")
	for s in SKINS:
		buttons[s.capitalize()].pressed.emit()
		for c in CLIPS:
			buttons[c].pressed.emit()
			seek.value=.56
			await get_tree().process_frame
			if playing or eyes.is_empty() or motion.wings.size()!=2:
				get_tree().quit(1)
				return
		select(0)
		scrub(.979)
		tilt=.21
		yaw=.24
		await capture(folder,s)
		buttons.Before.button_pressed=true
		compare()
		await capture(folder,"before_"+s)
		buttons.Before.button_pressed=false
		compare()
	buttons.Mossy.pressed.emit()
	for i in [0,1,2,3,4,5,8]:
		select(i)
		scrub([.88,.53,.84,1.12,1.,.89,0.,0.,1.11][i])
		await capture(folder,CLIPS[i])
	select(0)
	scrub(.753)
	tilt=.13
	yaw=.22
	radius=1.36
	await capture(folder,"Face")
	buttons.Before.button_pressed=true
	compare()
	await capture(folder,"before_Face")
	buttons.Before.button_pressed=false
	compare()
	buttons["Cold light"].pressed.emit()
	radius=3.14
	tilt=.66
	yaw=-.51
	await capture(folder,"Cold")
	print("BAT_OK")
	get_tree().quit()

func capture(folder:String,file:String) -> void:
	for frame in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join(file+".png"))
