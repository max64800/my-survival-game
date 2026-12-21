extends RefCounted
const Surface=preload("res://src/art/crypt_surface.gd")
var skins:=[]
var shade_parts:=[]
var board:Node3D
var board_scale:=Vector3.ONE
const Motion=preload("res://src/combat/relic_motion.gd")
const Finish=preload("res://src/art/relic_finish.gdshader")
const SCENE=preload("res://assets/models/monsters/deep_relics.glb")
const GROUPS={
"Forge":["forge_golem","soot_moth","slag_thrower","forge_guard","forge_foreman","gearmaster","smeltwarden","master_of_works"],
"Skeletons":["lost_miner","tunnel_rat","foreman","prop_warden","halfhelm","shield_guard","vault_guard","vault_captain","rune_caller","rune_elder","bell_ringer"],
"Shades":["ghost_a","ghost_b","ghost_c","ghost_lord","shield_brother","hald_shade","hald_ironbrow","barrow_warden","barrow_keeper"],
"The Old King":["iron_king"],
"Cavern":["cave_spider","rock_snail","rock_beetle","great_rock_beetle","cave_bat"]}
const REFS=["rock_snail","cave_bat","rock_beetle","great_rock_beetle"]
const FORGE=["forge_foreman","forge_guard","smeltwarden","slag_thrower","gearmaster","master_of_works","forge_golem","soot_moth"]
const RUNE=["rune_caller","rune_elder","bell_ringer"]
const COLORS=["303439","a46030","e5b970","cbbc91","1c1716","ff9833","763535","48464c"]
static var pieces:={}
var paints:={}
var palette:=COLORS.duplicate()
var family:=""
var kind:=""
var accent:Color
var motion:Motion
var extras:Array=[]
var clock:=0.
var stride:=0.
var spectral:=false
var profile:=0
var original:=[]
var plume:=[]
var bones:={}
var mods:=[]
var primary:Node3D
var replaced:=[]
var masked:=[]
var enabled:=true
var stone:GolemRig
var base_moves:Dictionary
var weighted_moves:Dictionary

func _knuckle(side:int) -> Vector3:
	var pair:Array=stone._fist_pts[side]
	var low:=Vector3(0,INF,0)
	for vertex:Vector3 in pair[1]:
		var point:Vector3=pair[0].global_transform*vertex
		if point.y<low.y:low=point
	return low

# Track the same knuckle through compression. Solve the two shoulder
# angles against the floor plane before fitting height to the lowest vertex.
func _floor_error(q:Dictionary,local:Vector3,anchor:Vector3) -> Vector2:
	stone.pose(q)
	var d:Vector3=stone.p.fore_r.global_transform*local-anchor
	return Vector2(d.x,d.z)

func _plant(q:Dictionary,local:Vector3,anchor:Vector3) -> void:
	for iteration in 6:
		var e:=_floor_error(q,local,anchor)
		if e.length()<.001:break
		var x:=(_floor_error(GolemRig.with(q,{Rx=q.Rx+.002}),local,anchor)-e)/.002
		var z:=(_floor_error(GolemRig.with(q,{Rz=q.Rz+.002}),local,anchor)-e)/.002
		var det:=x.cross(z)
		if absf(det)<.0001:break
		q.Rx-=clampf(e.cross(z)/det,-.12,.12)
		q.Rz-=clampf(x.cross(e)/det,-.12,.12)
	q.Lx=q.Rx
	q.Lz=-q.Rz

func _weight_strikes(rig:CreatureRig) -> void:
	stone=rig as GolemRig
	base_moves=stone.moves
	weighted_moves=base_moves.duplicate(true)
	# Compress into the rear knee, turn the breastplate past contact, unwind.
	var right:Array=weighted_moves.fg_hay_r
	for i in [1,2]:
		var pose:Dictionary=right[i][1]
		pose.by+=.18
		pose.hy-=.14
		pose.dip+=.068
		pose.rk+=.15
		pose.bz-=.066
	right[5][1].by-=.19
	right[5][1].Rz-=.12
	right[5][1].lk+=.11
	for i in right.size():weighted_moves.fg_hay_l[i][1]=GolemRig.mirror(right[i][1])
	var slam:Array=weighted_moves.fg_slam
	var crouch:=GolemRig.full({dip=.17,lk=.25,rk=.25,bx=.14,Le=-.38,Re=-.38})
	slam.insert(1,[.42,crouch,"io"])
	# The original 2.20 and 3.10 keys were identical. Absorb the load
	# through the elbows and knees, rock back, then press off the floor.
	var ground:Array=slam.filter(func(k):return is_equal_approx(k[0],2.2))[0]
	var index:=slam.find(ground)
	stone.pose(ground[1])
	var anchor:=_knuckle(1)
	var local:Vector3=stone.p.fore_r.to_local(anchor)
	slam.remove_at(index+1)
	for stage in [[2.32,.72,.82,-.88,-.89,.53],[2.54,.39,.48,-.47,-.15,.13],[2.83,.61,.66,-.70,-.72,.08],[3.09,.28,.36,-.45,-.08,-.21]]:
		var q:=GolemRig.with(ground[1],{bx=stage[1],lk=stage[2],rk=stage[2],llx=-stage[2]*.65,lrx=-stage[2]*.65,Lx=stage[3],Rx=stage[3],Le=stage[4],Re=stage[4],hx=stage[5]})
		_plant(q,local,anchor)
		stone.pose(q)
		q.dip+=stone._lowest(stone._fist_pts)-GolemRig.SLAM_FIT
		index+=1
		slam.insert(index,[stage[0],q,"io"])
	stone.pose(GolemRig.full({}))
	stone.moves=weighted_moves

func fit(actor:Node3D,id:String,d:Dictionary,rig:CreatureRig) -> void:
	kind=id
	family=d.shape
	if id in REFS:return
	if pieces.is_empty():
		var scene:=SCENE.instantiate()
		for node in scene.find_children("*","MeshInstance3D",true,false):
			pieces[String(node.name)]=node.mesh
		scene.free()
	spectral=family=="ghost"
	var lord:bool=d.get("mini_boss",false) or d.get("boss",false) or id in ["foreman","iron_king","ghost_lord","master_of_works"]
	profile=2 if id in FORGE else (0 if id in RUNE or id=="iron_king" else 1)
	if spectral:
		profile=2 if lord else (1 if id in ["ghost_b","ghost_c","hald_ironbrow","barrow_warden"] else 0)
		palette=["152839","447082","bbedd7","a3ccc8","0e1b29","56ffe0","31556b","294355"]
	elif id in RUNE:palette=["243644","95664b","c4bf90","c6b58e","15202c","66e7db","214d57","324c56"]
	elif id in FORGE:palette=["2e2524","99502e","efae60","c6ad82","22191c","ff690e","6c2820","40363a"]
	elif id=="iron_king":palette=["242d39","ac7740","ffda81","cbb57f","1b1b25","74e4e0","2c4855","394858"]
	elif id in ["lost_miner","tunnel_rat","cave_spider"]:palette=["3c3933","895533","d9a669","ccbc95","1c201b","ffb345","43584a","404c40"]
	if id in ["vault_captain","shield_guard","ghost_b","barrow_keeper"]:
		palette[6]="7c2926"
		palette[5]="ff7745"
	if id in ["smeltwarden","forge_guard","halfhelm"]:
		profile=2
	elif id in ["gearmaster","vault_captain"]:
		profile=1
		palette[3]="c39454"
	if id in ["ghost_c","hald_shade","barrow_keeper"]:
		palette[1]="7b4376"
		palette[5]="ed9ac3"
	accent=Color(palette[5])
	if rig and rig.skel and rig.skel.find_bone("chest")>=0:
		for mi:MeshInstance3D in rig.skel.find_children("*","MeshInstance3D",true,false):
			if mi.visible and mi.mesh:Surface.refine(mi,kind,skins)
	elif family!="forge_golem":_repaint(actor)
	if family=="forge_golem":
		_weight_strikes(rig)
	elif family=="soot_moth":
		for sign_x in [-1,1]:
			var suffix:="_l" if sign_x==1 else "_r"
			var sc:=Vector3(-sign_x,1,1)
			_add(actor.find_child("antenna_tip"+suffix,true,false),"plume",Vector3.ZERO,sc)
			_add(actor.find_child("web_mid"+suffix,true,false),"lace",Vector3(0,0,-.08),sc)
			var spot:=_add(actor.find_child("web_out"+suffix,true,false),"ocellus",Vector3(-sign_x*.058,.008,-.06),sc)
			spot.rotation.x=0.
	elif family=="cave_spider":
		primary=actor.find_child("body",true,false)
		var variant:=0
		var mat:Material=primary.mesh.surface_get_material(0)
		if mat:variant=1 if "beetle" in mat.resource_name else (2 if "shell" in mat.resource_name else 0)
		palette[7]=["573c34","3e513b","514739"][variant]
		palette[3]="bda176"
		palette[0]="382c29"
		palette[1]=["975a36","9c7939","816d55"][variant]
		masked.append([primary,primary.layers])
		primary.layers=0
		_add(primary,"spider_body",Vector3.ZERO,Vector3.ONE)
		for leg in actor.get_meta("legs"):
			var node:MeshInstance3D=leg[0]
			masked.append([node,node.layers])
			node.layers=0
			_add(node,"stride"+String(node.name).right(1),Vector3.ZERO,Vector3(signf(node.position.x),1,1))
		for side in [-1,1]:_add(primary,"fang",Vector3(.066*side,.1199,.08177),Vector3(side,1,1))
	else:
		var skels:=actor.find_children("*","Skeleton3D",true,false)
		if skels.is_empty():return
		var sk:=skels[0] as Skeleton3D
		motion=Motion.new()
		motion.actor=actor
		motion.spectral=spectral
		motion.weight=.56 if family=="iron_king" else (1.2 if id=="tunnel_rat" else .92)
		sk.add_child(motion)
		var miner:=sk.find_bone("chest")>=0
		if spectral:
			if id=="ghost_b":_wrath_hands(actor)
			if id=="shield_brother":
				board=rig.dm.dwarf_rig.shield_grip.get_child(0)
				board_scale=board.scale
				board.scale=board_scale*2.36
				# Separate the shield from the jade robe in silhouette.
				for panel:MeshInstance3D in board.find_children("*","MeshInstance3D",true,false):
					if panel.material_override is ShaderMaterial:
						panel.material_override.set_shader_parameter("tint",Color("75ab97"))
						panel.material_override.set_shader_parameter("core",.91)
		elif miner:
			for child in sk.get_children():
				if child is MeshInstance3D and ("beard" in String(child.name).to_lower() or ("cape" in String(child.name).to_lower() and id not in RUNE)) and child.visible:
					replaced.append(child)
					child.visible=false
			motion.kind=id
			motion.contacts=rig.tips
			motion.axis=Vector3.ZERO
			for tip in rig.tips:motion.axis+=tip
			motion.length_hint=motion.axis.length()/maxi(1,rig.tips.size())
			motion.axis=motion.axis.normalized() if not rig.tips.is_empty() else Vector3.UP
			if id in Motion.WORKS_BOSSES or id in ["shield_guard","vault_guard"]:motion.axis=Vector3.UP
		elif id=="iron_king":
			var head:=_socket(sk,"Head_even")
			plume.append([_add(head,"nimbus2",Vector3(0,.233,-.241),Vector3(.99,1.18,1.)),0.])

func _socket(sk:Skeleton3D,joint:String) -> Node3D:
	var idx:=sk.find_bone(joint)
	assert(idx>=0,joint)
	var a:=BoneAttachment3D.new()
	sk.add_child(a)
	a.bone_idx=idx
	var mount:=Node3D.new()
	a.add_child(mount)
	mount.basis=sk.get_bone_global_rest(idx).basis.inverse()
	return mount

func _add(owner:Node3D,key:String,offset:Vector3,size:Vector3) -> MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name="Relic_"+key
	part.mesh=pieces[key]
	owner.add_child(part)
	part.position=offset
	part.scale=size
	extras.append(part)
	for i in part.mesh.get_surface_count():
		var label:=part.mesh.surface_get_material(i).resource_name.trim_prefix("relic_")
		var index:=["iron","bronze","edge","bone","coal","fire","cloth","slate"].find(label)
		if not paints.has(label):
			var m:=ShaderMaterial.new()
			m.shader=Finish
			if family=="cave_spider":m.set_shader_parameter("shell",1 if label=="slate" else (2 if label=="iron" else 3))
			m.set_shader_parameter("pigment",Color(palette[index]))
			m.set_shader_parameter("alloy",.67 if index<3 else .07)
			m.set_shader_parameter("heat",1.55 if index==5 else 0.)
			m.set_shader_parameter("spectral",1. if spectral else 0.)
			paints[label]=m
		part.set_surface_override_material(i,paints[label])
	return part

func _repaint(actor:Node3D) -> void:
	for part:MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
		if not part.visible or not part.mesh:continue
		if kind=="iron_king" and String(part.name).to_lower().begins_with("armor_head_beard") and part.material_override is StandardMaterial3D:
			var mist:=part.material_override.duplicate() as StandardMaterial3D
			mist.albedo_color=Color(.095,.29,.26,.8)
			mist.emission=Color("52bcb6")
			mist.emission_energy_multiplier=.28
			mist.rim=.19
			original.append([part,-1,part.material_override,mist])
			part.material_override=mist
			continue
		if spectral and part.material_override is ShaderMaterial:
			var old:=part.material_override as ShaderMaterial
			if old.shader==preload("res://src/art/ghost.gdshader"):
				var shade:=old.duplicate() as ShaderMaterial
				shade.set_shader_parameter("tint",Color(["427d88","476893","427968"][profile]))
				shade.set_shader_parameter("eye_color",accent)
				shade.set_shader_parameter("core",.74)
				shade.set_shader_parameter("rim_power",2.2)
				original.append([part,-1,old,shade])
				part.material_override=shade
			continue
		if part.material_override:continue
		for i in part.mesh.get_surface_count():
			var before:=part.get_active_material(i)
			if not before:continue
			var after:=before.duplicate() as Material
			var label:=before.resource_name.to_lower()
			var dye:=Color("dfd3c1")
			if "bone" in label or "skull" in label:dye=Color("f6e1b7")
			elif "iron" in label or "metal" in label:dye=Color("a4b6bb")
			elif "cloth" in label or "cape" in label:dye=Color(palette[6]).lightened(.28)
			elif "wing" in label or "web" in label:dye=Color("ffc69b")
			if after is StandardMaterial3D:
				if after.emission_enabled or "eye" in label:continue
				after.albedo_color*=dye
				after.roughness=clampf(after.roughness,.4,.86)
			elif after is ShaderMaterial and after.shader==preload("res://src/art/worn_import.gdshader"):
				after.set_shader_parameter("dye",after.get_shader_parameter("dye")*dye)
			else:continue
			original.append([part,i,part.get_surface_override_material(i),after])
			part.set_surface_override_material(i,after)

func show_new(on:bool) -> void:
	enabled=on
	for row in skins:Surface.apply_look(row,on)
	for row in shade_parts:row[0].mesh=row[2] if on else row[1]
	if board:board.scale=board_scale*(2.36 if on else 1.)
	if stone:stone.moves=weighted_moves if on else base_moves
	for part in extras:part.visible=on
	for part in replaced:part.visible=not on
	for row in masked:row[0].layers=0 if on else row[1]
	if motion:motion.active=on
	for row in original:
		if not is_instance_valid(row[0]):continue
		var m:Material=row[3] if on else row[2]
		if row[1]<0:row[0].material_override=m
		else:row[0].set_surface_override_material(row[1],m)

var dust_sent:=false
func step(dt:float,speed:float,draw:float,follow:float,hurt:float) -> void:
	if not enabled:return
	if stone:
		if stone._mv!="fg_slam" or stone._mt<2.2:dust_sent=false
		elif not dust_sent:
			dust_sent=true
			for side in 2:
				var at:=_knuckle(side)
				at.y=stone.forged.global_position.y+.05
				Fx.dust(stone.forged,at,Color("a28b70"),17,.68,Vector3(.46,.045,.42))
	clock+=dt
	stride+=dt*(5.+speed*2.3)
	if motion:
		motion.phase=clock
		motion.clock=stride
		motion.gait=minf(speed,1.)
		motion.load_back=draw
		motion.release=follow
		motion.hit=hurt
	for m in paints.values():
		m.set_shader_parameter("phase",clock)
		m.set_shader_parameter("flare",draw+.6*follow)
	for row in plume:
		var side:float=row[1]
		var part:Node3D=row[0]
		if side==0.:
			part.rotation.z=.08*sin(clock*1.8)+.21*draw-.15*follow
		elif side==2.:
			part.rotation.x=-.04-.09*sin(stride)*minf(speed,1.)-.28*follow-.09*draw
		else:
			part.rotation.x=.13*sin(clock*2.6+side)-.43*follow-.29*draw
			part.rotation.z=side*(.12+.18*draw)+.09*cos(clock*2.1)

# Narrow the Wrathful Shade's gloves around the grip in bind space.
# Keep bone lengths, weapon scale and the sleeve overlap unchanged.
func _wrath_hands(actor:Node3D) -> void:
	for part:MeshInstance3D in actor.find_children("ghost_b_*","MeshInstance3D",true,false):
		var gloves:=part.name=="ghost_b_fists"
		if not gloves and part.name!="ghost_b_body":continue
		var source:=part.mesh
		var fitted:=ArrayMesh.new()
		for i in source.get_surface_count():
			var a:=source.surface_get_arrays(i)
			var pts:PackedVector3Array=a[0]
			for j in pts.size():
				var v:=pts[j]
				var weight:=smoothstep(.51,.65,absf(v.x))
				var center:=Vector3(signf(v.x)*.736,.774,-.012)
				var slim:=Vector3(.89,.74,.76) if gloves else Vector3(1.,.80,.80)
				pts[j]=v.lerp(center+(v-center)*slim,weight)
			a[0]=pts
			fitted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			fitted.surface_set_material(i,source.surface_get_material(i))
		shade_parts.append([part,source,fitted])
		part.mesh=fitted

# Shared with the study. The host still owns attack choice, travel and damage.
static func supports(id:String) -> bool:
	if id in REFS:return false
	for ids in GROUPS.values():
		if id in ids:return true
	return false

func attack_clip(clip:String) -> String:
	if kind=="forge_guard":return "1H_Melee_Attack_Chop"
	if kind in ["gearmaster","smeltwarden","rune_caller","rune_elder"]:return "1H_Melee_Attack_Stab"
	return clip

func playback_tell(clip:String,tell:float) -> float:
	if "Spin" in clip and kind in ["foreman","bell_ringer","prop_warden","forge_foreman","master_of_works"]:
		return (tell-(.028 if kind=="prop_warden" else 0.))*.8/1.21
	return tell

func _lead(clip:String,title:String,t:float,wind:float) -> float:
	if "Chop" in clip and kind in ["forge_foreman","gearmaster","smeltwarden","master_of_works","foreman","bell_ringer","shield_guard","vault_guard"]:
		return .89*smoothstep(.36,.55,wind)*(1.-smoothstep(.72,.86,wind))
	if kind=="forge_guard" or (kind in ["halfhelm","prop_warden"] and title=="Axe Chop"):
		return .70*smoothstep(.40,.57,t)*(1.-smoothstep(.72,.83,t))
	if kind=="slag_thrower" and title=="Tongs Swipe":
		return .54*smoothstep(.44,.56,t)*(1.-smoothstep(.71,.85,t))
	if kind=="tunnel_rat":
		return .84*smoothstep(.40,.59,wind)*(1.-smoothstep(.79,.95,wind))
	if kind=="lost_miner":
		return .96*smoothstep(.46,.61,t)*(1.-smoothstep(.72,.84,t))
	return 0.

func pose_attack(rig:CreatureRig,dt:float,title:String,clip:String,t:float,tell:float,wind:float,hit:float,surge:float) -> void:
	var active:=title!=""
	if active and rig.ap and rig.ap.current_animation==clip and rig._busy>0.:
		var lead:=_lead(clip,title,t,wind)
		rig.ap.speed_scale=1.+lead
		# Leave the end of the clip to CreatureRig.step so it lowers the shield.
		rig._busy=maxf(.00001,rig._busy-lead*dt)
	if rig.shield and title in ["Shield Bash","Shield Charge"]:rig.shield.brace=maxf(hit,surge)
	if motion:
		motion.turn_age=t
		motion.strike=title
		motion.progress=wind
		motion.since=t-tell
		motion.spinning=active and "Spin" in clip
		motion.cycle=smoothstep(0.,.34,wind)*(1.-smoothstep(.13,.77,t-tell))

var move_name:=""
var move_clip:=""
var duration:=1.
var elapsed:=3.
var hurt_time:=1.

func begin(title:String,clip:String,tell:float,again:=false) -> void:
	if motion:
		motion.turn_follow = again and "Spin" in clip
		motion.slam_follow = title=="Rage Slams" and move_name==title and absf(elapsed-duration)<.15
	move_name=title
	move_clip=clip
	duration=maxf(.01,tell)
	elapsed=0.

func stop_motion() -> void:
	move_name=""
	if motion:motion.active=false

# Live enemies already move, turn and jump. Only add secondary motion here. Never replace network yaw or a leap's height.
func live_step(actor:Node3D,rig:CreatureRig,dt:float,speed:float,flinch:float) -> void:
	var custom:=motion!=null and motion.kind!=""
	var interrupted:=rig!=null and (rig.dead or rig.lying or rig.knocked_down or rig.dazed or (rig._busy_kind=="rise" and rig._busy>0.))
	if interrupted or elapsed>duration+1.4:
		move_name=""
		move_clip=""
	if motion and motion.active==interrupted:motion.active=not interrupted
	elapsed+=dt
	hurt_time+=dt
	var wind:=clampf(elapsed/duration,0.,1.) if move_name!="" else 0.
	var draw:=smoothstep(0.,.69,wind)*(1.-smoothstep(.71,1.,wind))
	var hit:=smoothstep(.79,1.,wind)*(1.-smoothstep(.035,.62,elapsed-duration))
	var hurt:=maxf(flinch,smoothstep(0.,.092,hurt_time)*(1.-smoothstep(.1,.69,hurt_time)))
	if custom:
		var surge:=smoothstep(.22,.92,wind)*(1.-smoothstep(.06,.56,elapsed-duration))
		pose_attack(rig,dt,move_name,move_clip,elapsed,duration,wind,hit,surge)
		# Keep the two-handed grip between blows, even while chasing.
		var holding := rig._busy<=0. or (kind in Motion.WORKS_BOSSES and rig._busy_kind=="attack")
		if move_name=="" and not interrupted and holding and (kind in Motion.WORKS_BOSSES or kind in ["shield_guard","vault_guard","rune_elder"]):
			motion.strike="Guard"
			motion.since=2.
	elif spectral and rig is GhostRig:
		# GhostRig already floats vertically and leans into real movement.
		var body:Node3D=rig.dm
		body.position.x=.07*sin(clock*1.9)
		body.position.y+=.095*draw-.05*hit
		body.rotation.z=.061*cos(clock*1.8)+.08*draw
	elif family=="cave_spider":
		CritterMoves.pose(actor,draw,hit,hurt)
		actor.position.y+=.05*draw+.034*hit
		for fang in extras:
			if fang.name.begins_with("Relic_fang"):
				fang.basis=Basis(Vector3.UP,signf(fang.position.x)*(.45*draw-.33*hit)).scaled(Vector3(signf(fang.position.x),1,1))
	elif family=="soot_moth":
		CritterMoves.pose(actor,draw,hit,hurt)
		for web in actor.get_meta("webs",[]):
			var depth:float=web[3]
			web[0].rotation.y+=web[2]*(.035*sin(clock*9.-.49*depth)+.16*draw-.073*hit)
		actor.rotation.z+=.26*draw-.17*hit
		actor.position.y+=.15*draw-.145*hit
	step(dt,speed,draw,hit,hurt)
