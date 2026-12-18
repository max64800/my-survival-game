extends Node3D
## Standalone preview. Same builders, sockets, shield settings and attack clips as Monster.
const Relics=preload("res://src/art/enemy_relics.gd")
const GROUPS=Relics.GROUPS
const TITLES={"iron_king":"Old King"}
const KING=["bash","slam","chop","spin","slash"]
var cam:=Camera3D.new()
var platform:=Node3D.new()
var focus:=Vector3.ZERO
var radius:=1.
var zoom:=1.
var yaw:=.48
var pitch:=.17
var actor:Node3D
var rig:CreatureRig
var dress:Relics
var kind:=""
var data:Dictionary
var group:=0
var index:=0
var seed_id:=0
var attacks:Array=[]
var clock:=0.
var elapsed:=0.
var tell:=1.
var period:=3.
var started:=false
var attack_index:=0
var mode:=2
var spin:=false
var freeze:=false
var slow:=false
var revised:=true
var family:=OptionButton.new()
var names:=OptionButton.new()
var moves:=OptionButton.new()
var status:=Label.new()
var number:=Label.new()
var pause_btn:Button
var spin_btn:Button
var speed_btn:Button
var swap_btn:Button
var variant_btn:Button
var modes:=[]
var bar:=ProgressBar.new()
var ui:=CanvasLayer.new()
var auto_check:=false
var roots:=[]
var count:=0
var previous:Node3D
var rates:=[]
var after_step:=false
var near_time:=.0
var target:=Node3D.new()
var show_target:=true
var target_button:Button
# Distances measured at the working end of each implement in the study.
const DEPTH={"Axe Chop":1.74,"Plank Sweep":1.28,"Hammer Whirl":1.72,"Rune Staff Jab":1.49,"Rune Bolt":1.49,"Staff Crack":2.03,"Elder's Bolt":2.04,"Hammerfall":2.7,"Rage Slams":2.7,"Shovel Chop":.99,"Pick Crack":2.1,"Pick Whirl":1.90,"Hammer Crack":1.94,"Leaping Chop":1.48,"Tongs Swipe":1.27,"Slag Lob":1.4,"Hammer Sweep":2.1,"Hammer Chop":2.32,"Gear Staff Crack":2.71,"Gear Fan":2.7,"Rolling Gear":2.8,"Ladle Crack":2.92,"Ladle Splash":2.95}
func _target() -> void:
	add_child(target)
	target.visible=false
	var gold:=StandardMaterial3D.new()
	gold.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color=Color("f5c16e")
	var lines:=ImmediateMesh.new()
	lines.surface_begin(Mesh.PRIMITIVE_LINES,gold)
	for i in 64:
		for j in [i,i+1]:
			var angle:float=TAU*j/64.
			lines.surface_add_vertex(Vector3(.16*cos(angle),.16*sin(angle),0))
	for d in [Vector3.UP,Vector3.DOWN,Vector3.RIGHT,Vector3.LEFT]:
		lines.surface_add_vertex(.025*d)
		lines.surface_add_vertex(.085*d)
	lines.surface_add_vertex(Vector3(0,-.16,0))
	lines.surface_add_vertex(Vector3(0,-.9,0))
	lines.surface_end()
	var marker:=MeshInstance3D.new()
	marker.mesh=lines
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	target.add_child(marker)

func _toggle_target() -> void:
	show_target=not show_target
	target_button.text="Hide target" if show_target else "Target [T]"


func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	for family_ids in GROUPS.values():roots.append_array(family_ids)
	assert(roots.size()==34)
	for k in roots:assert(Monsters.LIST.has(k),k)
	_stage()
	_target()
	_controls()
	auto_check="survey" in OS.get_cmdline_user_args() or "check_foes" in OS.get_cmdline_user_args()
	if "inspect_moves" in OS.get_cmdline_user_args():
		_inspect_moves.call_deferred()
		return
	if "film" in OS.get_cmdline_user_args():
		_film.call_deferred(OS.get_cmdline_user_args()[-1])
		return
	if auto_check:
		_check.call_deferred()
	else:
		if "close_check" in OS.get_cmdline_user_args():
			await _review_poses()
			ui.visible=true
		_group(1,1 if "shovel" in OS.get_cmdline_user_args() else 0)
		get_window().grab_focus()
		if "portrait" in OS.get_cmdline_user_args():
			for j in 26:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../MinerStudy.png"))
		print("BESTIARY READY ",kind)

func _stage() -> void:
	get_window().title="Dwarves Never Fall   /   Bestiary"
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("121c26")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c1cddd")
	env.ambient_light_energy=.56
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	env.tonemap_exposure=.93
	cam.environment=env
	cam.fov=34.
	cam.near=.025
	cam.far=85.
	add_child(cam)
	for a in [[-43.,35.,2.05,"ffe0bc"],[-22.,-115.,2.4,"a6d8ff"],[-18.,-32.,.65,"cbdeff"]]:
		var light:=DirectionalLight3D.new()
		light.light_color=Color(a[3])
		light.light_energy=a[2]
		light.rotation_degrees=Vector3(a[0],a[1],0)
		light.shadow_enabled=a[2]==2.05
		light.directional_shadow_max_distance=19.
		add_child(light)
	add_child(platform)
	for layer in [[1.37,-.058,.105,"39434b"],[1.375,-.119,.022,"93734c"],[1.39,-.17,.084,"222b34"]]:
		var mi:=MeshInstance3D.new()
		var cylinder:=CylinderMesh.new()
		cylinder.radial_segments=96
		cylinder.top_radius=layer[0]
		cylinder.bottom_radius=layer[0]+.009
		cylinder.height=layer[2]
		mi.mesh=cylinder
		mi.position.y=layer[1]
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(layer[3])
		m.roughness=.83
		mi.material_override=m
		platform.add_child(mi)
	for r in [1.12,1.15,1.31]:
		var ring:=MeshInstance3D.new()
		var tor:=TorusMesh.new()
		tor.inner_radius=r-.008
		tor.outer_radius=r+.008
		tor.rings=100
		tor.ring_segments=6
		ring.mesh=tor
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color("987146")
		ring.material_override=mat
		platform.add_child(ring)

func _row(base:Control,y:float) -> HBoxContainer:
	var box:=HBoxContainer.new()
	base.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	box.alignment=BoxContainer.ALIGNMENT_CENTER
	box.grow_horizontal=Control.GROW_DIRECTION_BOTH
	box.position.y=y
	box.add_theme_constant_override("separation",7)
	return box
func _btn(box:Control,title:String,cb:Callable) -> Button:
	var b:=Button.new()
	b.text=title
	b.pressed.connect(cb)
	_style(box,b,0)
	return b
func _style(box:Control,b:Button,w:int) -> void:
	b.focus_mode=Control.FOCUS_NONE
	b.custom_minimum_size=Vector2(w,34)
	b.add_theme_font_size_override("font_size",14)
	for which in ["normal","hover","pressed","disabled"]:
		var bg:=StyleBoxFlat.new()
		bg.bg_color=Color({"normal":"253542","hover":"425465","pressed":"85592c","disabled":"1c2630"}[which])
		bg.set_corner_radius_all(5)
		bg.content_margin_left=11
		bg.content_margin_right=11
		b.add_theme_stylebox_override(which,bg)
	box.add_child(b)
func _controls() -> void:
	add_child(ui)
	var base:=Control.new()
	ui.add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var top:=_row(base,56.)
	for k in GROUPS:family.add_item(k)
	family.item_selected.connect(_group)
	_style(top,family,156)
	_btn(top,"‹",_next.bind(-1))
	_style(top,names,240)
	names.item_selected.connect(_pick)
	_btn(top,"›",_next.bind(1))
	variant_btn=_btn(top,"Variant",_variant)
	swap_btn=_btn(top,"New look  [B]",_swap)
	top.add_child(number)
	target_button=_btn(top,"Hide target",_toggle_target)
	number.modulate=Color("e2bb7a")
	var bottom:=_row(base,0)
	bottom.anchor_top=1.
	bottom.anchor_bottom=1.
	bottom.offset_top=-87.
	bottom.offset_bottom=-53.
	for j in 4:modes.append(_btn(bottom,["Idle","Move","Attack","Hit"][j],_mode.bind(j)))
	_style(bottom,moves,230)
	moves.item_selected.connect(_attack)
	pause_btn=_btn(bottom,"Pause",_pause)
	_btn(bottom,"+1 frame",_frame)
	speed_btn=_btn(bottom,"1×",_slow)
	spin_btn=_btn(bottom,"Orbit",_spin)
	_btn(bottom,"Reset",_reset)
	base.add_child(bar)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left=-380
	bar.offset_right=380
	bar.offset_top=-45
	bar.offset_bottom=-41
	bar.show_percentage=false
	bar.max_value=1.
	var fill:=StyleBoxFlat.new()
	fill.bg_color=Color("dfb46e")
	bar.add_theme_stylebox_override("fill",fill)
	base.add_child(status)
	status.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	status.offset_left=-490
	status.offset_right=490
	status.offset_top=-35
	status.offset_bottom=-10
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size",14)
	status.modulate=Color("c7d5da")
	status.text="Drag to rotate    ·    Scroll to zoom    ·    Right drag to pan    ·    ← → enemy    ·    Space pause    ·    B compare    ·    R reset"

func _group(i:int,slot:=0) -> void:
	group=i
	family.select(i)
	names.clear()
	for id in GROUPS.values()[i]:names.add_item(TITLES.get(id,Monsters.LIST[id].name))
	_pick(slot)
func _next(dir:int) -> void:
	var at:=posmod(roots.find(kind)+dir,roots.size())
	_open(roots[at])
func _open(id:String) -> void:
	for i in GROUPS.size():
		var at:int=GROUPS.values()[i].find(id)
		if at>=0:
			_group(i,at)
			return
func _pick(i:int) -> void:
	index=i
	names.select(i)
	seed_id=0
	_load_actor()
func _variant() -> void:
	seed_id=posmod(seed_id+1,_variants())
	_load_actor()
func _variants() -> int:
	if kind in ["tunnel_rat","lost_miner"]:return 3
	if kind=="cave_spider":return 4
	return 1
func _load_actor() -> void:
	_unfreeze()
	if actor:
		actor.visible=false
		actor.queue_free()
		rig=null
		dress=null
	kind=GROUPS.values()[group][index]
	data=Monsters.info(kind)
	actor=MonsterModel.build(data.shape,data.color,data.size,false,kind,seed_id)
	actor.process_mode=Node.PROCESS_MODE_PAUSABLE;add_child(actor)
	rig=CreatureRig.find(actor)
	if rig and data.get("spin_flat",false) and not revised:rig.flat_spin()
	if rig and data.get("front_shield",false):
		rig.hold_shield()
		rig.shield_always=data.get("shield_always",false)
		if rig.shield and data.get("shield_front",false):rig.shield.front_guard()
		elif rig.shield and kind in ["prop_warden","halfhelm"]:rig.shield.front_guard(true)
	dress=Relics.new()
	dress.fit(actor,kind,data,rig)
	if not revised:dress.show_new(false)
	variant_btn.disabled=_variants()==1
	variant_btn.text="Look %d/%d"%[seed_id+1,_variants()]
	swap_btn.disabled=kind in Relics.REFS
	swap_btn.text="Reference" if swap_btn.disabled else ("New look  [B]" if revised else "Original  [B]")
	number.text="  %02d / %02d"%[roots.find(kind)+1,roots.size()]
	attacks=[]
	moves.clear()
	if kind=="iron_king":
		for key in KING:attacks.append(IronKingBrain.MOVES[key])
	else:
		for entry in data.attacks:
			attacks.append(entry)
			var child:Dictionary=entry.get("follow",{})
			while not child.is_empty():
				if child.has("anim") and child.has("name"):attacks.append(child)
				child=child.get("follow",{})
	if kind in ["foreman","forge_golem"]:
		attacks.push_front(attacks.pop_back())
	for a in attacks:moves.add_item("Shovel Sweep" if kind=="tunnel_rat" and revised else a.get("name",a.get("anim","Strike")).replace("_"," ").capitalize())
	attack_index=0
	clock=0.
	_mode(mode)
	_reset()

func _reset() -> void:
	yaw=.47
	pitch=.18
	zoom=1.
	radius=float(data.get("height",1.42))*float(data.size)
	if kind=="iron_king":radius=3.62
	if kind=="forge_golem":radius=5.48 if attacks[attack_index].anim=="fg_slam" else 4.08
	if kind in ["tunnel_rat","lost_miner"]:radius*=.98
	if data.shape=="foreman":radius=2.04*float(data.size)
	if data.shape=="ghost":radius=1.81*float(data.size)
	if kind=="cave_spider":radius=.76
	if kind=="soot_moth":radius=1.27
	if kind=="cave_bat":radius=1.43
	focus=Vector3(0,radius*.49,-.08*radius)
	if kind=="cave_spider":focus.y=.21;pitch=.39
	if kind=="soot_moth":focus.y=.74;pitch=.32
	if kind=="cave_bat":focus.y=1.03
	platform.scale=Vector3.ONE*radius*.68
	_camera()
func _camera() -> void:
	cam.position=focus+Vector3(0,0,-radius*2.32*zoom).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	cam.look_at(focus)
func _attack(i:int) -> void:
	attack_index=i
	moves.select(i)
	_mode(2)
	if kind=="forge_golem":_reset()
func _mode(i:int) -> void:
	_unfreeze()
	mode=i
	for n in 4:modes[n].modulate=Color("ffce82") if n==i else Color.WHITE
	elapsed=0.
	started=false
	tell=clampf(attacks[attack_index].get("tell",.85),.3,4.)
	period=tell+1.8 if i==2 else 2.4
	if kind=="forge_golem" and i==2:period=5.35 if attacks[attack_index].anim=="fg_slam" else 3.36
	if kind=="iron_king" and i==2:
		var o:=IronKingBrain.new().order(KING[attack_index],Vector3.ZERO,Vector3.FORWARD*2.)
		tell=IronKingBrain.hit_time(o)
		period=IronKingBrain.length(o)+.95
func _swap() -> void:
	if swap_btn.disabled:return
	revised=not revised
	if kind=="tunnel_rat":moves.set_item_text(0,"Shovel Sweep" if revised else "Shovel Chop")
	dress.show_new(revised)
	swap_btn.text="New look  [B]" if revised else "Original  [B]"
func _spin() -> void:
	spin=not spin
	spin_btn.text="Stop orbit" if spin else "Orbit"
func _slow() -> void:
	slow=not slow
	Engine.time_scale=.28 if slow else 1.
	speed_btn.text="0.28×" if slow else "1×"
func _unfreeze() -> void:
	freeze=false
	after_step=false
	get_tree().paused=false
	pause_btn.text="Pause"
func _pause() -> void:
	if freeze:_unfreeze()
	else:
		freeze=true
		get_tree().paused=true
		pause_btn.text="Play"
func _frame() -> void:
	_unfreeze()
	after_step=true
func _unhandled_input(e:InputEvent) -> void:
	if e is InputEventMouseMotion:
		if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
			yaw-=e.relative.x*.009
			pitch=clampf(pitch+e.relative.y*.008,-1.36,1.36)
		elif e.button_mask&MOUSE_BUTTON_MASK_RIGHT:
			focus+=(-cam.global_basis.x*e.relative.x+cam.global_basis.y*e.relative.y)*radius*zoom*.0019
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=maxf(.25,zoom*.89)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=minf(2.4,zoom/.89)
	elif e is InputEventMagnifyGesture:zoom=clampf(zoom/e.factor,.25,2.4)
	elif e is InputEventPanGesture:yaw-=e.delta.x*.055;pitch=clampf(pitch+e.delta.y*.042,-1.36,1.36)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_LEFT:_next(-1)
			KEY_RIGHT:_next(1)
			KEY_B:_swap()
			KEY_SPACE:_pause()
			KEY_R:_reset()
			KEY_T:_toggle_target()
			KEY_PERIOD:_frame()
			KEY_S:_slow()
			KEY_A:_attack((attack_index+1)%attacks.size());moves.select(attack_index)
func _process(dt:float) -> void:
	if not actor:return
	if spin:yaw+=dt*.46
	_camera()
	if freeze:return
	if after_step:dt=1./60.
	clock+=dt
	elapsed+=dt
	if elapsed>period:
		elapsed=fmod(elapsed,period)
		started=false
	var t:=elapsed-.4
	var a:Dictionary=attacks[attack_index]
	var title:String=a.get("name","")
	target.visible=show_target and mode==2 and revised and DEPTH.has(title) and kind!="vault_captain"
	if target.visible:
		var depth:float=DEPTH[title]
		if kind=="halfhelm":depth=1.97
		if kind in ["shield_guard","vault_guard"]:depth=2.316
		if kind=="master_of_works":depth=2.26 if title=="Hammer Sweep" else 2.72
		if kind=="bell_ringer":depth=1.91 if title=="Hammer Whirl" else 2.43
		target.position=Vector3(0,.813 if kind=="tunnel_rat" else .90,-depth)
	var charge:=mode==2 and title=="Shield Charge"
	var bash:=mode==2 and title=="Shield Bash"
	var custom:=revised and rig!=null and rig.skel!=null and rig.skel.find_bone("chest")>=0
	var clip:String=a.get("anim","1H_Melee_Attack_Chop")
	if custom:clip=dress.attack_clip(clip)
	if t>=0. and not started:
		started=true
		if mode==2 and rig:
			if kind=="iron_king":
				rig.king.play(IronKingBrain.new().order(KING[attack_index],Vector3.ZERO,Vector3.FORWARD*2.))
			elif custom and not charge:
				# Use the actual tool socket for effects. The pack's fixed +Y trail
				# has the wrong direction on tilted implements.
				var socket:=rig.hand
				rig.hand=null
				rig.attack(clip,dress.playback_tell(clip,tell))
				rig.hand=socket
			else:rig.attack(clip,tell)
		elif mode==3 and rig:rig.hit()
	var wind:=clampf(t/tell,0.,1.) if mode==2 else 0.
	var draw:=smoothstep(0.,.69,wind)*(1.-smoothstep(.71,1.,wind))
	var hit:=smoothstep(.79,1.,wind)*(1.-smoothstep(.035,.62,t-tell))
	var hurt:=smoothstep(0.,.092,t)*(1.-smoothstep(.1,.69,t)) if mode==3 else 0.
	var speed:float=data.run*.76 if mode==1 else 0.
	var surge:=smoothstep(.22,.92,wind)*(1.-smoothstep(.06,.56,t-tell))
	if charge:speed=data.run*surge
	actor.rotation=Vector3.ZERO
	if rig:
		rig.step(dt,speed,data.run,mode!=0 and not (custom and kind in ["tunnel_rat","lost_miner"] and mode==2 and rig._busy<=0.),false)
		if custom:
			dress.pose_attack(rig,dt,title if mode==2 else "",clip,t,tell,wind,hit,surge)
			if mode==2 and kind in ["rune_caller","rune_elder"] and rig.hand and not rig.tips.is_empty():
				if t>=tell-.135 and t< tell+.05 and not dress.motion.traced:
					dress.motion.traced=true
					var tip:=rig.lead_tip()
					PickGlint.on(rig.hand,tip)
			if t<0.:dress.motion.traced=false
	else:
		actor.set_meta("dive_fold",kind=="soot_moth" and draw>.38)
		MonsterModel.animate(actor,speed,data.size,clock)
		CritterMoves.pose(actor,draw,hit,hurt)
	var scale_factor:=1. if revised and kind not in Relics.REFS else 0.
	var fly:=kind in ["soot_moth","cave_bat"]
	var forward:=.15 if not fly else .43
	actor.position.z=radius*scale_factor*(.052*draw-forward*hit+.078*hurt)
	actor.position.y=0.
	if not fly and data.shape!="ghost":actor.position.z=0.
	if charge:
		actor.position.z=radius*(.42-.85*smoothstep(.18,1.,wind))*(1.-smoothstep(.22,1.18,t-tell))
	if bash:actor.position.z=radius*(.072*draw-.29*hit)
	if fly:
		var lift:=.27 if kind=="soot_moth" else .15
		actor.position.y=lift+.047*sin(clock*4.)+.15*draw-.145*hit
		actor.rotation=Vector3(actor.rotation.x+.07*draw-.08*hit,.12*sin(clock*2.5),.125*sin(clock*3.1)+hurt*.33)
	elif data.shape=="ghost":
		actor.position.x=scale_factor*.07*sin(clock*1.9)
		actor.position.y=scale_factor*(.095*draw-.05*hit)
		actor.rotation.z=scale_factor*(.061*cos(clock*1.8)+.08*draw)
	elif kind=="cave_spider" and revised:
		actor.position.y=.05*draw+.034*hit
		for fang in dress.extras:
			if fang.name.begins_with("Relic_fang"):
				fang.basis=Basis(Vector3.UP,signf(fang.position.x)*(.45*draw-.33*hit)).scaled(Vector3(signf(fang.position.x),1,1))
	if kind=="soot_moth" and revised:
		for web in actor.get_meta("webs",[]):
			var depth:float=web[3]
			web[0].rotation.y+=web[2]*(.035*sin(clock*9.-.49*depth)+.16*draw-.073*hit)
		actor.rotation.z+=.26*draw-.17*hit
	dress.step(dt,speed,draw,hit,hurt)
	bar.value=elapsed/period
	if after_step:
		after_step=false
		_pause.call_deferred()
func _check() -> void:
	if "ground_check" in OS.get_cmdline_user_args():
		_open("forge_golem")
		_attack(0)
		for frame in 155:
			await get_tree().process_frame
			if rig._mt>2.1 and rig._mt<3.5:
				print("GROUND ",rig._mt," ",rig._lowest([rig._fist_pts[0]])," ",rig._lowest([rig._fist_pts[1]])," ",rig._lowest(rig._feet_pts)," ",rig.p.head.global_position.y," ",dress._knuckle(1).z," ",dress._knuckle(1).x)
		get_tree().quit()
		return
	if "single_move" in OS.get_cmdline_user_args():
		var args:=OS.get_cmdline_user_args()
		_open(args[-2])
		_attack(int(args[-1]))
		for frame in 210:await get_tree().process_frame
		get_tree().quit()
		return
	if "pose_review" in OS.get_cmdline_user_args():
		await _review_poses()
		return
	var capture:="survey" in OS.get_cmdline_user_args()
	var roster:=["forge_golem","soot_moth","cave_spider","lost_miner","foreman","rune_elder","forge_guard","ghost_lord","iron_king","rock_snail","rock_beetle","cave_bat"] if capture else roots
	var sheet:=Image.create(1440,1440,false,Image.FORMAT_RGB8)
	var i:=0
	for id in roster:
		_open(id)
		if capture:
			ui.visible=false
			_mode(0)
			for j in 12:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img:=get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(600,360,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(img,Rect2i(60,0,480,360),Vector2i(i%3*480,floori(i/3.)*360))
		else:
			for j in 4:await get_tree().process_frame
			_swap()
			_swap()
			elapsed=.415
			for j in 5:await get_tree().process_frame
			elapsed=tell+.4
			await get_tree().process_frame
		print("VIEW ",id," ",dress.extras.size()," ",attacks.size())
		i+=1
	if capture:
		sheet.save_png(ProjectSettings.globalize_path("res://../Bestiary.png"))
		ui.visible=true
		_open("forge_golem")
		_mode(2)
		elapsed=.41
		for j in 42:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../BestiaryUI.png"))
		if "action_sheet" in OS.get_cmdline_user_args():
			ui.visible=false
			var actions:=Image.create(2520,1280,false,Image.FORMAT_RGB8)
			for slot in roots.size():
				_open(roots[slot])
				elapsed=.401
				for j in 5:await get_tree().process_frame
				elapsed=.4+tell*.54
				for j in 6:await get_tree().process_frame
				await RenderingServer.frame_post_draw
				var pose:=get_viewport().get_texture().get_image()
				pose.convert(Image.FORMAT_RGB8)
				pose.resize(418,256,Image.INTERPOLATE_LANCZOS)
				actions.blit_rect(pose,Rect2i(29,0,360,256),Vector2i(slot%7*360,floori(slot/7.)*256))
			actions.save_png(ProjectSettings.globalize_path("res://../EnemyActions.png"))
	print("REVIEWED ",i)
	get_tree().quit()

func _review_poses() -> void:
	ui.visible=false
	var samples:=[["lost_miner",0],["tunnel_rat",0],["foreman",0],["foreman",1],["prop_warden",0],["prop_warden",2],["halfhelm",1],["rune_caller",0],["bell_ringer",0],["bell_ringer",1],["forge_golem",0],["shield_brother",0],["slag_thrower",0],["forge_guard",0],["rune_elder",0],["cave_spider",0]]
	var close:="close_check" in OS.get_cmdline_user_args()
	for page in (1 if close else 4):
		var sheet:=Image.create(1920,1200,false,Image.FORMAT_RGB8)
		for row in 4:
			var item:Array=samples[page*4+row]
			_open(item[0])
			_attack(item[1])
			zoom=1.24 if kind in ["foreman","bell_ringer","forge_guard","rune_elder"] else 1.1
			if kind=="forge_golem":zoom=1.21
			var col:=0
			for target in [.19,.4+tell*.59,.4+tell,.4+tell+.34]:
				yaw=[.58,-1.22,0.,1.08][col]
				var advance:=.49 if DisplayServer.get_name()=="headless" else 1.49
				if close:
					yaw=[-1.55,-1.28,-1.57,1.43][col]
					zoom=.82
					focus.y=radius*.57
					focus.z=-radius*.25
				while elapsed+get_process_delta_time()*advance<target:await get_tree().process_frame
				if DisplayServer.get_name()!="headless":
					await RenderingServer.frame_post_draw
					var img:=get_viewport().get_texture().get_image()
					img.convert(Image.FORMAT_RGB8)
					img.resize(490,300,Image.INTERPOLATE_LANCZOS)
					sheet.blit_rect(img,Rect2i(5,0,480,300),Vector2i(col*480,row*300))
				if col==2 and rig and rig.hand and not attacks[attack_index].name.begins_with("Shield"):
					print("CONTACT ",kind," ",attacks[attack_index].name," ",(dress.motion.measured if dress.motion.kind!="" and not dress.motion.contacts.is_empty() else rig.hand.global_transform*rig.lead_tip())," ",dress.motion.gap)
				if dress.board:
					var ratio:float=dress.board.scale.y/dress.board_scale.y
					print("SHIELD scale ",ratio)
					assert(is_equal_approx(ratio,2.36))
				if col==2 and rig is GolemRig:print("SLAM ",rig._mv," ",rig._mt," ",rig.p.fore_r.global_position)
				col+=1
			if DisplayServer.get_name()!="headless":sheet.save_png(ProjectSettings.globalize_path("res://../%s%d.png"%[("MinerDetail" if close else "PoseReview"),page]))
		if DisplayServer.get_name()!="headless":sheet.save_png(ProjectSettings.globalize_path("res://../%s%d.png"%[("MinerDetail" if close else "PoseReview"),page]))
		print("PAGE ",page)
	if not close:get_tree().quit()

# Capture whole moves at a fixed cadence. Keep orbit and time consistent per row.
func _film(id:String) -> void:
	show_target=true
	ui.visible=false
	var golem:=id=="forge_golem"
	var sheet:=Image.create(2400,1680,false,Image.FORMAT_RGB8)
	for view in 2:
		_open(id)
		_attack(1 if id in ["halfhelm","slag_thrower","forge_foreman","gearmaster","smeltwarden","master_of_works","foreman","bell_ringer"] and view==1 else 0)
		yaw=[-1.49,.28][view]
		pitch=.12
		zoom=1.03 if golem else 1.15
		focus.z=-radius*.28
		focus.y=radius*(.44 if golem else .68)
		for k in 18:
			var at:float=([.10,.44,.71,.95,1.04,1.11,1.16,1.21,1.26,1.30,1.36,1.44,1.53,1.62,1.74,1.89,2.12,2.51][k] if not golem else [.15,.79,1.58,2.25,2.45,2.53,2.60,2.67,2.75,2.89,3.03,3.17,3.31,3.48,3.71,4.,4.56,5.17][k])
			if id=="cave_spider":at=.05+k*period/18.
			while elapsed+get_process_delta_time()*1.49<at:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img:=get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(456,280,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(img,Rect2i(28,0,400,280),Vector2i((k%6)*400,(view*3+floori(k/6.))*280))
	sheet.save_png(ProjectSettings.globalize_path("res://../"+id+".png"))
	print("FILMED ",id)
	get_tree().quit()

func _inspect_moves() -> void:
	ui.visible=false
	show_target=true
	var sheet:=Image.create(1920,1200,false,Image.FORMAT_RGB8)
	var row:=0
	for arg in OS.get_cmdline_user_args().slice(2):
		var item:=arg.split(":")
		_open(item[0])
		_attack(int(item[1]))
		var side:=float(item[2])
		var col:=0
		for offset in [-.37*tell,-.11,0.,.12,.26,.46]:
			yaw=side
			zoom=.87 if data.shape=="ghost" else 1.06
			focus.z=-radius*.27
			if item.size()>3:pitch=float(item[3])
			elif kind=="cave_spider":pitch=.35
			while elapsed+get_process_delta_time()*1.49<.4+tell+offset:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img:=get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(490,300,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(img,Rect2i(85,0,320,300),Vector2i(col*320,(row%4)*300))
			col+=1
		print("CHECKED ",arg)
		sheet.save_png(ProjectSettings.globalize_path("res://../Motion%d.png"%floori(row/4.)))
		row+=1
		if row%4==0:sheet.fill(Color.BLACK)
	get_tree().quit()
