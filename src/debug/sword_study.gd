extends Node3D
const Motion=preload("res://src/player/sword_study_motion.gd")
var actor:=preload("res://src/player/sword_study_rig.gd").new()
const Wardrobe=preload("res://src/player/sword_study_outfit.gd")
var outfit:Wardrobe
var outfits:HBoxContainer
var tour:Button
var attack_buttons:Array[Button]=[]
var manual_bow:=false
var loaded:=true
var reloading:=false
var kit:=preload("res://src/player/weapon_study.gd").new()
var implements:=HBoxContainer.new()
var sword_only:Array[Button]=[]
var cam:=Camera3D.new()
var timeline:=HSlider.new()
var play:Button
var moves:HBoxContainer
var status:=Label.new()
var index:=0
var phase:=0.
var speed:=1.
var playing:=true
var loop_all:=true
var idle:=false
var yaw:=.73
var pitch:=.17
var height:=1.04
var distance:=5.55
var pose:=PackedFloat64Array()
var connector:=0.
var target:=MeshInstance3D.new()
var path_preview:=MeshInstance3D.new()
var edge_marker:=MeshInstance3D.new()
var tip_paths:Dictionary={}
var target_mat:=StandardMaterial3D.new()
const RADIUS:=.135
const RESET_TIME:=.85
func _ready() -> void:
	get_window().title="Dwarves Never Fall   /   Combat and tools   /   Motion study"
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("18232e")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dae5fa")
	env.ambient_light_energy=.66
	cam.environment=env
	cam.fov=35.
	cam.near=.03
	add_child(cam)
	cam.make_current()
	for i in 3:
		var lamp:=DirectionalLight3D.new()
		lamp.rotation_degrees=[Vector3(-42,34,0),Vector3(-22,-145,0),Vector3(-32,-45,0)][i]
		lamp.light_color=[Color("ffdaaf"),Color("bddfff"),Color("fff2da")][i]
		lamp.light_energy=[1.38,1.08,.52][i]
		lamp.shadow_enabled=i==0
		lamp.directional_shadow_max_distance=12.
		lamp.shadow_normal_bias=.24
		lamp.shadow_bias=.035
		add_child(lamp)
	for i in 3:
		var floor_piece:=MeshInstance3D.new()
		var disc:=CylinderMesh.new()
		disc.top_radius=2.35-.04*i
		disc.bottom_radius=disc.top_radius
		disc.height=.055
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=[Color("292f35"),Color("966943"),Color("424a51")][i]
		mat.roughness=.87
		disc.material=mat
		floor_piece.mesh=disc
		floor_piece.position.y=-.0275-.05*(2-i)
		add_child(floor_piece)
	add_child(actor)
	actor.build()
	outfit=Wardrobe.new(actor)
	_build_edge_marker()
	pose=Motion.sample(0,0.)
	actor.apply(pose)
	var ring:=TorusMesh.new()
	ring.inner_radius=RADIUS-.012
	ring.outer_radius=RADIUS
	target.mesh=ring
	target.rotation.x=PI*.5
	target_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	target.material_override=target_mat
	target.visible=false
	add_child(target)
	path_preview.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	target.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	path_preview.visible=false
	add_child(path_preview)
	_ui()
	if "claude=sword-shield-polish" in OS.get_cmdline_user_args():
		_dress(3)
		actor.shield.visible=true
		_choose(0)
	else:
		_choose(-1)
	_camera()
	print("SWORD_STUDY_READY")


func _row(parent:Node) -> HBoxContainer:
	var row:=HBoxContainer.new()
	parent.add_child(row)
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",7)
	return row

# Follow the bronze mesh's negative-X bevel. A bright stripe on one
# side only makes a half-turn legible even with a symmetric blade.
func _build_edge_marker() -> void:
	var profile:=[Vector2(.29,.045),Vector2(.615,.0437),Vector2(.973,.036),
		Vector2(1.147,.0096),Vector2(1.176,0.)]
	var stripe:=ImmediateMesh.new()
	var gold:=StandardMaterial3D.new()
	gold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color=Color("ffb524")
	gold.cull_mode=BaseMaterial3D.CULL_DISABLED
	for side in [-1.,1.]:
		stripe.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,gold)
		for p:Vector2 in profile:
			stripe.surface_add_vertex(Vector3(-p.y-.006,p.x,0.))
			stripe.surface_add_vertex(Vector3(-p.y+.004,p.x,.008*side))
		stripe.surface_end()
	edge_marker.mesh=stripe
	edge_marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	edge_marker.visible=false
	actor.sword.add_child(edge_marker)

func _toggle_edge() -> void:
	edge_marker.visible=not edge_marker.visible

func _button(row:Container,title:String,action:Callable) -> Button:
	var b:=Button.new()
	b.text=title
	b.focus_mode=Control.FOCUS_NONE
	b.custom_minimum_size=Vector2(72,32)
	b.pressed.connect(action)
	row.add_child(b)
	return b

func _ui() -> void:
	var layer:=CanvasLayer.new()
	layer.layer=120
	add_child(layer)
	var bottom:=VBoxContainer.new()
	layer.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top=-184.
	bottom.offset_bottom=-12.
	bottom.offset_left=24.
	bottom.offset_right=-24.
	moves=_row(bottom)
	_button(moves,"Full sequence",_choose.bind(-1))
	for i in 4:_button(moves,Motion.NAMES[i],_choose.bind(i))
	_button(moves,"Rest",_rest)
	_button(moves,"Shield",_shield)
	for label in ["Combo","Hit 1","Hit 2","Hit 3","Heavy","Auto cycle","Fire (F)","Reload (R)"]:
		var b:=_button(moves,label,_action.bind(attack_buttons.size()))
		b.visible=false
		attack_buttons.append(b)
	var tools:=_row(bottom)
	play=_button(tools,"Pause",_pause)
	_button(tools,"- frame",_step.bind(-1))
	_button(tools,"+ frame",_step.bind(1))
	_button(tools,"Contact",_contact)
	for rate in [.15,.35,.65,1.]:_button(tools,str(rate)+"x",_rate.bind(rate))
	var views:=_row(bottom)
	_button(views,"Front",_angle.bind(0.,.14))
	_button(views,"Right side",_angle.bind(PI*.5,.14))
	_button(views,"Shield side",_angle.bind(-PI*.5,.14))
	_button(views,"Back",_angle.bind(PI,.14))
	_button(views,"Top",_angle.bind(.0,1.53))
	_button(views,"Reset",_reset)
	_button(views,"Target",_toggle_target)
	_button(views,"Blade path",_toggle_path)
	_button(views,"Edge",_toggle_edge)
	bottom.add_child(timeline)
	timeline.min_value=0.
	timeline.max_value=1.
	timeline.step=.0001
	timeline.focus_mode=Control.FOCUS_NONE
	timeline.value_changed.connect(_seek)
	bottom.add_child(status)
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_color_override("font_color",Color("ffce83"))
	status.add_theme_constant_override("outline_size",5)
	outfits=HBoxContainer.new()
	layer.add_child(outfits)
	outfits.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	outfits.grow_horizontal=Control.GROW_DIRECTION_BOTH
	outfits.position.y=16
	var names:=["No armor","Leather","Copper","Bronze","Rig"]
	for i in names.size():
		var button:=_button(outfits,"%d   %s"%[i+1,names[i]],_dress.bind(i))
		button.custom_minimum_size=Vector2(118,36)
		button.toggle_mode=true
	_dress(0)
	layer.add_child(implements)
	implements.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	implements.grow_horizontal=Control.GROW_DIRECTION_BOTH
	implements.position.y=56
	for j in kit.LABELS.size():
		var item:=_button(implements,kit.LABELS[j],_equip.bind(j))
		item.custom_minimum_size.x=99
		item.toggle_mode=true
		item.set_pressed_no_signal(j==0)
	for j in range(6,9):sword_only.append(views.get_child(j))
	tour=_button(implements,"Play all",_tour)
	tour.toggle_mode=true
	tour.custom_minimum_size.x=94
	var info:=Label.new()
	layer.add_child(info)
	info.position=Vector2(24,96)
	info.text="Drag to orbit   ·   Wheel to zoom   ·   Right drag to lift   ·   Space to pause"
	info.add_theme_constant_override("outline_size",5)

func _tour() -> void:
	if tour.button_pressed:
		_equip(0)
		tour.set_pressed_no_signal(true)

func _next_preview() -> void:
	if kit.kind in [3,4] and not kit.heavy:
		kit.heavy=true
		phase=0.
		return
	var next: int=(kit.kind+1)%kit.LABELS.size()
	_equip(next)
	if next==5:_action(5)
	tour.set_pressed_no_signal(true)

func _equip(id:int) -> void:
	tour.set_pressed_no_signal(false)
	kit.equip(actor,id)
	manual_bow=false
	loaded=true
	reloading=false
	for j in attack_buttons.size():
		attack_buttons[j].visible=(id in [1,2,3,4] and j<4) or (id in [3,4] and j==4) or (id==5 and j>=5)
	for j in kit.LABELS.size():
		implements.get_child(j).set_pressed_no_signal(id==j)
	for b in sword_only:b.visible=id==0
	for j in 5:moves.get_child(j).visible=id==0
	moves.get_child(6).visible=id<=2
	target.visible=false
	path_preview.visible=false
	edge_marker.visible=false
	_choose(-1)
	if id==5:
		manual_bow=true
		playing=false
	if id!=0:
		distance=6.05 if id in [3,4] else 5.05
		height=1.25 if id in [3,4] else 1.02
	else:_reset()

# Manual shots stop with an empty rail. Reload must reach the latch and
# seat the bolt before Fire becomes available again. Scrubbing is inspection.
func _action(which:int) -> void:
	if which==6 and (not loaded or reloading or (.37<=phase and phase<.92)):return
	if which==7 and (loaded or reloading or phase<.51):return
	tour.set_pressed_no_signal(false)
	kit.heavy=which==4
	manual_bow=which>=6
	idle=false
	playing=true
	if which==6:
		loaded=false
		phase=0.
	elif which==7:
		reloading=true
		phase=.51
	else:
		loaded=true
		reloading=false
		phase=0.
		if which in [1,2,3]:_seek(kit.contacts()[which-1])

func _tool_frame(dt:float) -> void:
	var length:float=kit.duration()
	if playing:
		phase+=minf(dt,.06)*speed/length
		if manual_bow and not reloading and phase>=.51:
			phase=.51
			playing=false
		elif manual_bow and reloading and phase>=1.:
			reloading=false
			loaded=true
			playing=false
			phase=0.
		elif phase>=1.:
			phase-=1.
			if tour.button_pressed:
				_next_preview()
				if not kit.kind:
					_process(0.)
					return
				length=kit.duration()
	pose=kit.sample(phase)
	var a:=kit.body_pose(kit.key(fposmod(phase-.085/length,1.)))
	var b:=kit.body_pose(kit.key(fposmod(phase-.17/length,1.)))
	outfit.follow(pose,a,b,kit.kind in [3,4,8])
	_camera()
	timeline.set_value_no_signal(phase)
	play.text="Pause" if playing else "Play"
	if manual_bow and not reloading and not playing:
		if loaded:play.text="Fire"
		elif phase>=.51:play.text="Reload"
	var action:="Work stroke"
	if kit.kind in [1,2,3,4]:
		action="Heavy" if kit.heavy else "Combo"
		for j in 5:attack_buttons[j].modulate=Color("ffd185") if j==(4 if kit.heavy else 0) else Color.WHITE
	elif kit.kind==5:
		action="Loaded" if phase<.37 else "Release" if phase<.51 else "Draw string" if phase<.696 else "Fetch bolt" if phase<.783 else "Seat bolt" if phase<.92 else "Ready"
		if manual_bow and not loaded and not reloading and phase>=.51:action="Empty — Reload"
		attack_buttons[6].disabled=not loaded or reloading or (.37<=phase and phase<.92)
		attack_buttons[7].disabled=loaded or reloading or phase<.51
	status.text="%s   /   %s    /    %.2fx    /    %d%%"%[kit.LABELS[kit.kind],action,speed,phase*100.]

func _toggle_path() -> void:
	path_preview.visible=not path_preview.visible

# Sample the actual sword in the same world coordinates as the viewer.
# Cache on demand. Restore the paused pose before the next draw.
func _blade_path() -> ImmediateMesh:
	if tip_paths.has(index):return tip_paths[index]
	var path:=ImmediateMesh.new()
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	path.surface_begin(Mesh.PRIMITIVE_LINE_STRIP,mat)
	for j in 121:
		var t:=j/120.
		actor.apply(Motion.sample(index,t,actor.shield.visible))
		var dt:float=t-Motion.BEAT[index]
		path.surface_set_color(Color("ffcc6c") if absf(dt)<.155 else Color("6995b2"))
		path.surface_add_vertex(actor.sword.transform*(Vector3.UP*1.176))
	path.surface_end()
	actor.apply(pose)
	tip_paths[index]=path
	return path

func _contact() -> void:
	if kit.kind:
		_seek(kit.contacts()[0])
		return
	target.visible=true
	idle=false
	playing=false
	connector=0.
	phase=Motion.BEAT[index]

func _toggle_target() -> void:
	target.visible=not target.visible

# Review aid only. Test the blade segment, independent of game hit windows.
func _update_target() -> void:
	target.position=Vector3(0,.95,-1.5)
	if not idle:
		target.position=Vector3(0,1.065 if index<2 else .80,-1.94 if index==3 else -1.51)
	var blade:Transform3D=actor.sword.transform
	var nearest:=Geometry3D.get_closest_point_to_segment(target.position,
		blade*(Vector3.UP*.235),blade*(Vector3.UP*1.176))
	var touched:=nearest.distance_to(target.position)<=RADIUS
	target_mat.albedo_color=Color("6ef5ab") if touched else Color("ecaa54")

func _shield() -> void:
	actor.shield.visible=not actor.shield.visible
	tip_paths.clear()

func _choose(i:int) -> void:
	if tour:tour.set_pressed_no_signal(false)
	loop_all=i==-1
	index=maxi(0,i)
	phase=0.
	playing=true
	idle=false
	connector=0.

func _rest() -> void:
	if kit.kind:
		tour.set_pressed_no_signal(false)
		_seek(0.)
		return
	idle=true
	playing=false
	connector=0.
	phase=0.

func _pause() -> void:
	if manual_bow and not reloading and (loaded or phase>=.51):
		_action(6 if loaded else 7)
		return
	if idle and connector<=0.:_choose(-1)
	else:playing=not playing

func _step(direction:int) -> void:
	if kit.kind:
		_seek(fposmod(phase+direction/(60.*kit.duration()),1.))
		return
	var length:float=Motion.LENGTH[index]
	var clock:float=length+RESET_TIME-connector if connector>0. else phase*length
	clock+=float(direction)/60.
	if loop_all and clock<0.:
		index=posmod(index-1,Motion.LENGTH.size())
		length=Motion.LENGTH[index]
		clock+=length
	elif loop_all and clock>=length:
		clock-=length
		index=(index+1)%Motion.LENGTH.size()
		length=Motion.LENGTH[index]
	_seek(clock/(length if loop_all else length+RESET_TIME))

func _seek(value:float) -> void:
	if kit.kind:
		if kit.kind==5:
			manual_bow=false
			reloading=false
			loaded=value<.37 or value>=.92
		idle=false
		playing=false
		phase=value
		return
	idle=false
	playing=false
	var length:float=Motion.LENGTH[index]
	var elapsed:float=clampf(value,0.,1.)*(length if loop_all else length+RESET_TIME)
	connector=length+RESET_TIME-elapsed if elapsed>length else 0.
	phase=minf(1.,elapsed/length)

func _rate(v:float) -> void:
	speed=v
	if manual_bow and not reloading and (loaded or phase>=.51):return
	if idle:_choose(-1)
	playing=true

func _dress(i:int) -> void:
	outfit.select(i)
	for j in outfits.get_child_count():
		var button:=outfits.get_child(j) as Button
		button.set_pressed_no_signal(j==i)
		button.modulate=Color("ffcd82") if j==i else Color.WHITE

func _angle(a:float,b:float) -> void:
	yaw=a
	pitch=b

func _reset() -> void:
	yaw=.73
	pitch=.17
	height=1.04
	distance=5.55

func _unhandled_input(e:InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:distance=maxf(.65,distance*.9)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=minf(7.,distance*1.11)
	if e is InputEventMouseMotion:
		if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
			yaw-=e.relative.x*.009
			pitch=clampf(pitch+e.relative.y*.008,-.15,1.54)
		if e.button_mask&MOUSE_BUTTON_MASK_RIGHT:height=clampf(height+e.relative.y*.003,.05,1.8)
	if e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5:_dress(e.keycode-KEY_1)
			KEY_SPACE:if not e.echo:_pause()
			KEY_R:if kit.kind==5 and not e.echo:_action(7)
			KEY_F:if kit.kind==5 and not e.echo:_action(6)
			KEY_LEFT:_step(-1)
			KEY_RIGHT:_step(1)


func _camera() -> void:
	# Leave room for both the badge and controls, including long
	# foreshortened strokes towards the camera and the top view.
	var center:=Vector3(0,height,-.42)
	var radius:=distance*(1.+.18*smoothstep(.17,1.2,pitch))
	cam.position=center+Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))*radius
	cam.look_at(center)
	cam.v_offset=-radius*.041

func _history(seconds:float) -> PackedFloat64Array:
	if idle:return pose
	var move:=index
	var time:float=phase*Motion.LENGTH[move]-seconds
	if connector>0.:
		var elapsed:=RESET_TIME-connector-seconds
		if elapsed>=0.:return Motion.recover(move,elapsed/RESET_TIME)
		time=Motion.LENGTH[move]+elapsed
	elif time<0.:
		if not loop_all:return Motion.recover(move,1.+time/RESET_TIME)
		move=posmod(move-1,4)
		time+=Motion.LENGTH[move]
	return Motion.sample(move,time/Motion.LENGTH[move],actor.shield.visible)

func _process(dt:float) -> void:
	if kit.kind:
		if outfit.cape:outfit.cape.visible=false
		_tool_frame(dt)
		return
	if playing:
		if connector>0.:
			connector=maxf(0.,connector-dt*speed)
			if connector==0.:phase=0.
		elif not idle:
			var elapsed:float=phase*Motion.LENGTH[index]+minf(.06,dt)*speed
			if elapsed>=Motion.LENGTH[index]:
				elapsed-=Motion.LENGTH[index]
				if loop_all:
					if index==3 and tour.button_pressed:
						_next_preview()
						_tool_frame(0.)
						return
					index=(index+1)%4
				else:
					connector=RESET_TIME
					elapsed=0.
			phase=elapsed/Motion.LENGTH[index]
	pose=Motion.sample(0,0.) if idle else Motion.sample(index,phase,actor.shield.visible)
	if connector>0.:
		pose=Motion.recover(index,1.-connector/RESET_TIME)
	actor.apply(pose)
	var prior:=_history(.085)
	outfit.follow(pose,prior,_history(.17))
	outfit.sword_cape(index==0 and actor.shield.visible,prior)
	if target.visible:_update_target()
	if path_preview.visible:
		path_preview.mesh=null if idle or connector>0. else _blade_path()
	_camera()
	var length:float=Motion.LENGTH[index]
	var cursor:float=length+RESET_TIME-connector if connector>0. else phase*length
	timeline.set_value_no_signal(cursor/(length if loop_all else length+RESET_TIME))
	play.text="Pause" if playing else "Play"
	for j in moves.get_child_count():
		var active:bool=(j==5 if idle else j==index+1 or (j==0 and loop_all))
		moves.get_child(j).modulate=Color("ffd185") if active else Color.WHITE
	var stage:="Recovery" if connector>0. else "Ready" if idle else "Contact" if absf(phase-Motion.BEAT[index])<.04 else "Load" if phase<Motion.BEAT[index] else "Follow-through"
	status.text="%s    /    %s     ·     %.2fx     ·     %d%%"%["Idle" if idle else Motion.NAMES[index],stage,speed,timeline.value*100.]
