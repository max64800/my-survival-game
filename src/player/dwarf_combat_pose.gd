extends RefCounted
## Map one gameplay action to one authored contact. Gameplay owns damage,
## motion, interruption and cooldowns. The visual rig never emits a hit.
const Body=preload("res://src/player/sword_study_rig.gd")
const Outfit=preload("res://src/player/sword_study_outfit.gd")
const Motion=preload("res://src/player/sword_study_motion.gd")
const Kit=preload("res://src/player/weapon_study.gd")
const Gear=preload("res://src/art/tier_gear.gd")
const CUTS={1:[0.,.301,.602,1.],2:[0.,.30,.55,1.],3:[0.,.343,.61,1.],4:[0.,.323,.545,1.]}
var body:Body
var clothes:Outfit
var kit:=Kit.new()
var base:DwarfRig
var item:="?"
var shield:="?"
var worn:Array=[]
var ready:=false
var hand_mount:Node3D
var belt_mount:Node3D
var elapsed:=0.
var length:=0.
var beat:=0.
var start:=0.
var end:=1.
var contact:=0.
var move:=0
var action:=""

func _init(rig:DwarfRig) -> void:
	base=rig

func stop() -> void:
	if action.is_empty():return
	action=""
	_mount(hand_mount,base.left_hand)
	_mount(belt_mount,base.hip)
	body.visible=false
	base.visible=true

func _mount(source:Node3D,target:Node3D) -> void:
	for child in source.get_children():
		if child is Lantern:child.reparent(target,false)

func _dress(slots:Dictionary) -> void:
	# Each piece belongs to one equipment slot, even on a mixed set.
	for i in slots.values():clothes.select(i)
	clothes.select(slots.chest)
	for i in clothes.sets:
		for node in clothes.sets[i]:
			var key:=String(node.name)
			var slot:="chest"
			if "head" in key or "body_eyes" in key or "body_rings" in key:slot="head"
			elif "feet" in key or "body_foot" in key:slot="feet"
			elif "legs" in key or "body_shorts" in key:slot="legs"
			node.visible=slots[slot]==i

func configure(held:String,board:String,ids:Array) -> void:
	if held==item and shield==board and worn==ids:return
	stop()
	var changed:=not ready or held!=item
	var dress:=not ready or worn!=ids
	var replace_board:=not ready or board!=shield
	ready=false
	item=held
	shield=board
	worn=ids.duplicate()
	var id:=Kit.MODELS.find(base.tool_look)
	if id<0 or (id!=8 and not Gear.includes(item)):return
	if board!="" and not Gear.includes(board):return
	var slots:={"head":0,"chest":0,"legs":0,"feet":0}
	for part:String in ids:
		var slot:=part.get_slice("_",1)
		var tier:=part.get_slice("_",2)
		if slot not in slots:return
		slots[slot]=Outfit.LOOKS.find("leather" if tier=="hide" else tier)
		if slots[slot]<0:return
	if not body:
		body=Body.new()
		body.name="CombatPose"
		body.visible=false
		base.get_parent().add_child(body)
		body.build()
		hand_mount=Node3D.new()
		belt_mount=Node3D.new()
		body.add_child(hand_mount)
		body.add_child(belt_mount)
		clothes=Outfit.new(body)
		clothes.face=base.outfit.face
		clothes.tunic_index=base.outfit.index
		clothes.dye=base.outfit.DYES[base.outfit.index]
		changed=true
		replace_board=true
	if dress:_dress(slots)
	if changed or kit.kind!=id:
		kit.equip(body,id,item)
		if id==0:
			var tool:=Gear.make(item)
			body.sword.get_child(0).mesh=tool.get_child(0).mesh
			tool.free()
	body.shield.visible=board!="" and id in [0,1,2]
	if board!="" and replace_board:
		var mesh:=load("res://assets/models/equipment/braced_"+board.get_slice("_",1)+".res") as ArrayMesh
		body.shield.get_child(0).mesh=body._fit_strap(mesh)
	for mesh:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		mesh.layers=2
	ready=true

func play(weapon:String,seconds:float,impact:float,power:=false,step:=0,event:="strike") -> void:
	stop()
	if not ready or weapon!=Kit.MODELS[kit.kind] or seconds<=0.:return
	var id:=kit.kind
	kit.heavy=power and id in [3,4]
	move=maxi(step,0)
	start=0.
	end=1.
	if id==0:
		move=3 if power else move%3
		contact=Motion.BEAT[move]
	elif id==5:
		match event:
			"shoot":start=.37;end=.46
			"reload":start=.46;end=.94
			"aim":start=.36;end=.36
			_:return
		contact=lerpf(start,end,impact)
	elif CUTS.has(id) and not kit.heavy:
		if id==3:move=2 if move%2 else 0
		elif power:move=2
		elif id==1:move=[0,1,0,2][move%4]
		else:move=move%3
		start=CUTS[id][move]
		end=CUTS[id][move+1]
		contact=kit.contacts()[move]
	else:
		contact=kit.contacts()[0]
	action=event
	elapsed=0.
	length=seconds
	beat=clampf(impact,.01,.99)
	body.visible=true
	base.visible=false
	advance(0.)
	_mount(base.left_hand,hand_mount)
	_mount(base.hip,belt_mount)

func opening_cut() -> bool:
	return action=="strike" and kit.kind==0 and move==0 and shield!=""

func advance(delta:float) -> void:
	if action=="":return
	elapsed+=delta
	if elapsed>=length:
		stop()
		return
	var u:=elapsed/length
	var t:=lerpf(start,contact,u/beat) if u<beat else lerpf(contact,end,(u-beat)/(1.-beat))
	if clothes.cape:clothes.cape.visible=false
	if kit.kind==0:
		var p:=Motion.sample(move,t,body.shield.visible)
		body.transform=Transform3D.IDENTITY
		body.apply(p)
		var prior:=Motion.sample(move,maxf(0.,t-.085/length),body.shield.visible)
		clothes.follow(p,prior,Motion.sample(move,maxf(0.,t-.17/length),body.shield.visible))
		clothes.sword_cape(opening_cut(),prior)
	else:
		var p:=kit.sample(t)
		var lag:=(end-start)*.085/length
		clothes.follow(p,kit.body_pose(kit.key(maxf(start,t-lag))),kit.body_pose(kit.key(maxf(start,t-2.*lag))),kit.kind in [3,4,8])
		# The live projectile is spawned by DwarfFight.
		if kit.kind==5 and action=="shoot":kit.arrow.visible=false

	hand_mount.position=body.frames.hand_l.origin
	belt_mount.position=body.frames.pelvis.origin

func tool(fallback:Node3D) -> Node3D:
	if action=="":return fallback
	return body.sword if kit.kind==0 else kit.model
