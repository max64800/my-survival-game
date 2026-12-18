extends Node3D

const Motion=preload("res://src/player/delver_motion.gd")
const ARMS=["sword","mace","spear","axe_2h","mace_2h"]
const ITEMS=["sword_bronze","mace_bronze","spear_bronze","axe_2h_silver","mace_2h_silver"]
const NAMES=["Sword","Mace","Spear","Great axe","Great maul"]
const MOVES=[["Right cut","Backhand","Overhead","Roll thrust"],["Downstroke","Rising return","Sweep","Overhead"],["Low sweep","High return","Thrust"],["Fell","Return","Cleave","Heavy"],["Lift","Crusher","Heavy"]]
var dwarf:=DwarfModel.new()
var cam:=Camera3D.new()
var rig:DwarfRig
var slot:=0
var index:=0
var loop_all:=true
var playing:=true
var speed:=1.
var phase:=0.
var yaw:=.68
var pitch:=.20
var distance:=3.85
var height:=.65
var shield:=true
var timeline:=HSlider.new()
var status:=Label.new()
var moves:HBoxContainer
var play:Button
var gear:HBoxContainer
var info:=Label.new()
var idle:=false
var auditing:=false
var freeze_after:=0

func _ready() -> void:
	get_window().title="Dwarves Never Fall  /  Combat studio"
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
		lamp.light_energy=[1.7,1.35,.61][i]
		lamp.shadow_enabled=i==0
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
	add_child(dwarf)
	rig=dwarf.dwarf_rig
	dwarf.set_wear(["armor_head_copper","armor_chest_copper","armor_legs_copper","armor_feet_copper"])
	dwarf.set_motion(0.,true,false)
	_ui()
	_equip(0)
	_camera()
	print("COMBAT_STUDIO_READY")
	if "audit" in OS.get_cmdline_user_args():
		auditing=true
		_audit.call_deferred()

func _row(parent:Node) -> HBoxContainer:
	var row:=HBoxContainer.new()
	parent.add_child(row)
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",7)
	return row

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
	gear=_row(bottom)
	for i in ARMS.size():_button(gear,NAMES[i],_equip.bind(i))
	_button(gear,"Shield",_shield)
	_button(gear,"Cape",_cape)
	_button(gear,"Idle",_rest)
	moves=_row(bottom)
	var controls:=_row(bottom)
	play=_button(controls,"Pause",_pause)
	_button(controls,"− frame",_step.bind(-1))
	_button(controls,"+ frame",_step.bind(1))
	for rate in [.15,.35,.65,1.]:_button(controls,str(rate)+"×",_rate.bind(rate))
	_button(controls,"Front",_angle.bind(0.))
	_button(controls,"Side",_angle.bind(PI*.5))
	_button(controls,"Back",_angle.bind(PI))
	_button(controls,"Reset",_reset)
	bottom.add_child(timeline)
	timeline.min_value=0.
	timeline.max_value=.9999
	timeline.step=.0001
	timeline.focus_mode=Control.FOCUS_NONE
	timeline.value_changed.connect(_seek)
	bottom.add_child(status)
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_color_override("font_color",Color("ffcf8a"))
	status.add_theme_constant_override("outline_size",5)
	layer.add_child(info)
	info.position=Vector2(24,64)
	info.text="COMBAT   /   MOTION STUDY\nDrag to orbit    ·    Wheel to zoom    ·    Right drag to lift    ·    Space to pause"
	info.add_theme_constant_override("outline_size",5)

func _shield() -> void:
	shield=not shield
	dwarf.set_shield("shield_bronze" if shield and slot<3 else "")

func _cape() -> void:
	if rig.outfit:rig.outfit.cape.visible=not rig.outfit.cape.visible

func _equip(i:int) -> void:
	slot=i
	dwarf.set_held(ITEMS[i])
	dwarf.set_shield("shield_bronze" if shield and slot<3 else "")
	for child in moves.get_children():
		moves.remove_child(child)
		child.queue_free()
	_button(moves,"Loop combo",_choose.bind(-1))
	for j in MOVES[i].size():_button(moves,MOVES[i][j],_choose.bind(j))
	for j in ARMS.size():gear.get_child(j).modulate=Color("ffc57d") if j==slot else Color.WHITE
	gear.get_child(5).disabled=slot>=3
	_choose(-1)

func _choose(i:int) -> void:
	dwarf.process_mode=Node.PROCESS_MODE_INHERIT
	loop_all=i<0
	playing=true
	idle=false
	_begin(maxi(0,i),false)

func _begin(i:int,chain:bool) -> void:
	index=i
	phase=0.
	var w:String=ARMS[slot]
	var power:bool=slot>=3 and i==MOVES[slot].size()-1
	var k:=0 if power or (slot==0 and i==3) else i
	var style:=rig.style
	style.mirror_cut=false
	style.select_entry(w,k,false,slot==0 and i==3)
	style.begin(w,power,k,Motion.duration(w,power,k,1.))
	style.review_phase=0.
	style.review_start=rig.fist._cut if chain else (Vector4(22.,-18.,-7.,0.) if slot==0 else Vector4(12.,13.,-6.,0.) if slot==2 else Vector4(23.,53.,-4.,0.))
	if slot>=3:rig.fist._from_cut=rig.fist._cut if chain else Vector4(155.,-16.,-7.,0.)
	for j in moves.get_child_count():moves.get_child(j).modulate=Color("ffcb86") if j==i+1 or (j==0 and loop_all) else Color.WHITE

func _rest() -> void:
	dwarf.process_mode=Node.PROCESS_MODE_INHERIT
	idle=true
	playing=false
	rig.style.review_phase=-1.
	rig.style.stop()
	dwarf.position=Vector3.ZERO
	phase=0.

func _pause() -> void:
	if idle:_choose(-1)
	else:playing=not playing

func _step(direction:int) -> void:
	_seek(phase+float(direction)/(60.*rig.style.duration_sec))

func _seek(value:float) -> void:
	if idle:_choose(index)
	playing=false
	freeze_after=2
	phase=clampf(value,0.,.9999)

func _rate(v:float) -> void:
	speed=v
	if idle:_choose(-1)
	playing=true

func _angle(v:float) -> void:
	yaw=v
	pitch=.12

func _reset() -> void:
	yaw=.68
	pitch=.20
	height=.65
	distance=3.85

func _unhandled_input(e:InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:distance=maxf(.65,distance*.9)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=minf(7.,distance*1.11)
	if e is InputEventMouseMotion:
		if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
			yaw-=e.relative.x*.009
			pitch=clampf(pitch+e.relative.y*.008,-.15,1.48)
		if e.button_mask&MOUSE_BUTTON_MASK_RIGHT:height=clampf(height+e.relative.y*.003,.05,1.8)
	if e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_SPACE:if not e.echo:_pause()
			KEY_LEFT:_step(-1)
			KEY_RIGHT:_step(1)

func _camera() -> void:
	var center:=dwarf.position+Vector3.UP*height+Vector3.FORWARD*.16
	cam.position=center+Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))*distance
	cam.look_at(center)
	cam.v_offset=-distance*.048

func _process(dt:float) -> void:
	if not rig:return
	var s:=rig.style
	if not auditing:
		var frozen:=not playing and not idle and freeze_after==0
		dwarf.process_mode=Node.PROCESS_MODE_DISABLED if frozen else Node.PROCESS_MODE_INHERIT
		if freeze_after>0:freeze_after-=1
	if playing and not auditing:
		phase+=dt*speed/s.duration_sec
		if phase>=1.:
			var count:int=MOVES[slot].size()-(1 if slot in [0,3,4] else 0)
			_begin((index+1)%count if loop_all else index,true)
	if not idle:
		s.review_phase=phase
		var offset:=Motion.footwork(s.weapon,s.heavy,s.step,phase)
		dwarf.position=Vector3(offset.x,0.,-offset.y)
	_camera()
	play.text="Pause" if playing else "Play"
	timeline.set_value_no_signal(phase)
	status.text="%s   /   %s     ·     %.2f×     ·     %d%%     ·     %s"%[NAMES[slot],"Idle" if idle else MOVES[slot][index],speed,phase*100., "At rest" if idle else ("Wind-up" if phase<s.contact-.04 else "Contact" if phase<s.contact+.04 else "Follow-through")]

func _audit() -> void:
	var failures:=0
	for i in ARMS.size():
		_equip(i)
		for frame in 6:await get_tree().process_frame
		for j in MOVES[i].size():
			_choose(j)
			var samples:=[]
			for v in [.22,rig.style.contact,.68]:
				_seek(v)
				for frame in 4:await get_tree().process_frame
				if i<3:
					var board:=rig.shield_grip.get_child(0).get_child(0) as Node3D
					var elbow:=rig.fist.shield_elbow
					var grip:=board.to_global(Vector3(-.126,.272,-.097))
					var cuff:=board.to_global(Vector3(.008,.272,-.097))
					var error:=cuff.distance_to(Geometry3D.get_closest_point_to_segment(cuff,grip,elbow))
					if error>.005 or grip.distance_to(rig.fist.left_center)>.005 or board.global_basis.z.normalized().z>.08:
						print("BAD FIT ",i," ",j," ",v," ",board.global_basis.z.normalized()," ",error)
						failures+=1
				samples.append(rig.to_local(rig.fist.fist_center).snapped(Vector3.ONE*.01))
			if j<2 and absf(samples[0].x-samples[2].x)<.48:
				failures+=1
			print("ARC ",ARMS[i]," ",j," ",samples)
	_equip(0)
	_shield()
	_cape()
	_rest()
	for frame in 5:await get_tree().process_frame
	_shield()
	_cape()
	_choose(-1)
	_rate(.35)
	_step(1)
	_angle(PI)
	for frame in 5:await get_tree().process_frame
	if not is_equal_approx(rig.style.phase,phase) or playing:failures+=1
	print("STUDIO_AUDIT_DONE failures=",failures)
	get_tree().quit(int(failures>0))
