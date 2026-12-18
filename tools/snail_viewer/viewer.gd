extends Node3D

const Motion = preload("res://motion.gd")
const SKINS = ["mossy","ember","frost","spore"]
const CLIPS = ["Idle","Hop","Turn","Spit","Hide","Flinch","Dazed","Sleep","Bite"]
const LENGTH = [7.,3.3,4.4,2.6,4.,1.5,3.5,5.,2.55]
var spit:=preload("res://src/art/snail_spit.gd").new()
var target:=Node3D.new()
var previous_view:=Vector4.ZERO
var cam:=Camera3D.new()
var key:=DirectionalLight3D.new()
var rim:=DirectionalLight3D.new()
var actor:Node3D
var eyes:Array=[]
var lamps:Array=[]
var original:=false
var yaw:=.48
var tilt:=.26
var radius:=3.34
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
var rests:=[]

func _ready() -> void:
	Engine.max_fps=90
	get_window().min_size=Vector2i(900,570)
	stage()
	interface()
	buttons.Mossy.pressed.emit()
	buttons.Spit.pressed.emit()
	orbit()
	if "--test" in OS.get_cmdline_user_args():
		verify()

func stage() -> void:
	add_child(cam)
	add_child(spit)
	add_child(target)
	spit.position=Vector3(0,.405,-.54)
	spit.travel=Vector3(0,.495,-1.91)
	target.position=Vector3(-.034,0,-2.524)
	target.rotation.y=.46
	spit.surface_normal=target.basis.z
	target.visible=false
	for i in 3:
		var node:=MeshInstance3D.new()
		var disk:=CylinderMesh.new()
		disk.radial_segments=32
		disk.top_radius=[.065,.4,.287][i]
		disk.bottom_radius=disk.top_radius
		disk.height=[.89,.125,.024][i]
		var finish:=StandardMaterial3D.new()
		finish.albedo_texture=preload("res://assets/textures/kit/greystone_a.png")
		finish.uv1_triplanar=true
		finish.uv1_scale=Vector3.ONE*1.4
		finish.albedo_color=Color(["a67a53","daa262","8995a3"][i])
		finish.roughness=.74
		disk.material=finish
		node.mesh=disk
		target.add_child(node)
		node.position=Vector3(0,.445,-.09) if i==0 else Vector3(0,.9,.067 if i==2 else 0.)
		if i>0: node.rotation.x=PI/2.
	for r:float in [.107,.235,.355]:
		var ring_mesh:=TorusMesh.new()
		ring_mesh.inner_radius=r-.009
		ring_mesh.outer_radius=r+.009
		ring_mesh.rings=48
		ring_mesh.ring_segments=6
		var metal:=StandardMaterial3D.new()
		metal.albedo_color=Color("c59558")
		metal.roughness=.53
		ring_mesh.material=metal
		var hoop:=MeshInstance3D.new()
		hoop.mesh=ring_mesh
		hoop.position=Vector3(0,.9,.078 if r<.3 else .062)
		hoop.rotation.x=PI/2.
		target.add_child(hoop)
	var plinth:=MeshInstance3D.new()
	var slab:=CylinderMesh.new()
	slab.top_radius=.45
	slab.bottom_radius=.5
	slab.height=.22
	slab.material=StandardMaterial3D.new()
	slab.material.albedo_color=Color("343941")
	plinth.mesh=slab
	plinth.position.y=-.12
	target.add_child(plinth)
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
		scenes[kind]=load("res://assets/models/creatures/rock_snail_"+kind+".glb")
	rig=scenes[kind].instantiate() as Node3D
	rests.clear()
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
	var stalks: Array=[]
	var lids: Array=[]
	for mi:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		rests.append([mi,mi.transform])
		if mi.name=="peek": mi.visible=false
		if mi.name=="soft_foot": actor.set_meta("foot",mi)
		if mi.name.begins_with("soft_stalk"): stalks.append([mi,mi.rotation,0.])
		if mi.name.begins_with("blink"): lids.append([mi,mi.basis])
	actor.set_meta("blinks",lids)
	actor.set_meta("stalks",stalks)
	actor.set_meta("rest_y",0.)
	actor.set_meta("forged_root",rig)
	if not original: preload("res://src/art/snail.gd").apply_to(actor,rig)
	# Dress after paint so near meshes retain the same surface overrides.
	var detail=preload("res://src/art/ember_detail.gd")
	detail.dress(detail.fit(actor,"rock_snail"),true)
	for s in SKINS: buttons[s.capitalize()].button_pressed=s==kind
	pose()

func pose() -> void:
	var t:=elapsed
	var pace:=.6 if clip==1 or clip==2 else 0.
	var hurt:=1.-smoothstep(.04,.4,t) if clip==5 else 0.
	var stun:=sin(t*6.)*.22*(1.-smoothstep(2.6,3.5,t)) if clip==6 else 0.
	var tucked:=smoothstep(.4,.7,t)*(1.-smoothstep(2.6,2.9,t)) if clip==4 else 0.
	for row in rests:
		row[0].transform=row[1]
	actor.rotation.y=sin(t*TAU/4.4)*.91 if clip==2 else 0.
	actor.set_meta("turning",clip==2)
	actor.set_meta("hop_phase",pace*t/Motion.HOP_LEN)
	actor.set_meta("hop_clock",t)
	actor.set_meta("flinch",hurt)
	actor.set_meta("sway",stun)
	actor.set_meta("spit_t0",.32 if clip==3 else -100.)
	actor.set_meta("spit_len",.8)
	actor.set_meta("snail_bite",.32 if clip==8 else -100.)
	if original and clip==8:
		var wind:=smoothstep(.32,1.04,t)*(1.-smoothstep(1.04,1.12,t))
		var release:=smoothstep(1.04,1.12,t)*(1.-smoothstep(1.12,1.32,t))
		actor.scale=.9*Vector3(1.,1.-.15*wind+.1*release,1.+.15*wind-.1*release)
	else: actor.scale=.9*Vector3.ONE
	Motion._snail(actor,pace,t)
	if clip==7: Motion._blinks(actor,t,0.,true)
	for row in rests:
		var piece:MeshInstance3D=row[0]
		if piece.name=="peek": piece.visible=tucked>.7
		if tucked>0. and piece.get_parent().name=="art_scale":
			piece.position.y-=.11*tucked
			if piece.name.begins_with("soft"): piece.scale*=1.-.98*tucked
	for pair in lamps:
		pair[0].emission_energy_multiplier=pair[1]*(.7+.3*sin(t*1.8))
	var impact:=1.22 if clip==8 else 1.12
	var warning:=smoothstep(.32,impact,t) if clip in [3,8] and t<impact else 0.
	for eye in eyes: eye.emission_energy_multiplier=.6+8.*warning
	target.visible=clip==3
	spit.sample(t-1.12 if clip==3 else -1.)
	seek.set_value_no_signal(t)
	stamp.text="%04.2f  /  %04.2f s"%[t,LENGTH[clip]]

func orbit() -> void:
	var aim:=Vector3(0,.39,-1.16) if clip==3 else Vector3(0,.36,0)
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
	if index==3 and clip!=3:
		previous_view=Vector4(yaw,tilt,radius,rate)
		yaw=1.3
		tilt=.16
		radius=4.13
		speed(.5)
	elif clip==3 and index!=3:
		yaw=previous_view.x
		tilt=previous_view.y
		radius=previous_view.z
		speed(previous_view.w)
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
	yaw=1.3 if clip==3 else .48
	tilt=.16 if clip==3 else .26
	radius=4.13 if clip==3 else 3.34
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
	label(heading,"D W A R V E S   N E V E R   F A L L     /     B E S T I A R Y    0 2",13,"edbd80")
	label(heading,"Rock Snail",35,"fff2dc")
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
	var folder:=OS.get_environment("SNAIL_TEST_DIR")
	if clip!=3 or rate!=.5:
		get_tree().quit(1)
		return
	for s in SKINS:
		buttons[s.capitalize()].pressed.emit()
		for c in CLIPS:
			buttons[c].pressed.emit()
			seek.value=.56
			await get_tree().process_frame
			if playing or eyes.is_empty():
				get_tree().quit(1)
				return
		select(0)
		scrub(.92)
		yaw=.64
		await capture(folder,s)
		buttons.Before.button_pressed=true
		compare()
		await capture(folder,"before_"+s)
		buttons.Before.button_pressed=false
		compare()
	buttons.Mossy.pressed.emit()
	buttons["Cold light"].pressed.emit()
	select(0)
	scrub(.94)
	yaw=-.81
	await capture(folder,"Cold")
	buttons["Cold light"].pressed.emit()
	for i in [0,1,4,8]:
		select(i)
		scrub(1.06 if i!=1 else .51)
		yaw=1.52 if i==0 else .28
		await capture(folder,CLIPS[i])
	select(0)
	scrub(.9)
	yaw=0.
	tilt=.12
	radius=2.54
	await capture(folder,"Face")
	select(3)
	for time:float in [1.12,1.23,1.49]:
		scrub(time)
		await capture(folder,"Spit"+str(roundi(time*100)))
		var expected:=spit.arc(clampf((time-1.12)/spit.FLIGHT,0.,1.))
		if not spit.visible or spit.multimesh.get_instance_transform(0).origin.distance_to(expected)>.001:
			push_error("Spit pose at "+str(time))
			get_tree().quit(1)
			return
	print("SNAIL_OK")
	get_tree().quit()

func capture(folder:String,file:String) -> void:
	for frame in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join(file+".png"))
