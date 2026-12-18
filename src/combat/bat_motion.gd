extends RefCounted
var model:Node3D
var rig:Node3D
var wings:Array=[]
var webs:Array=[]
var lids:Array=[]
var folds:Array=[]
var grip:Vector3
var resting:=false
var legacy:=false
var clock:=0.
var pace:=0.
var turn:=0.
var waking:=1.
var base_pitch:=0.
var launch_at:=-999.
var last_yaw:=0.
var lean:=0.
var previous:=-999.
var stroke:=0.
var curl:=0.
var sweep:=0.
var wing_roll:=0.
var center:=Vector3.ZERO
var pivot:=Vector3.ZERO

# Use the last fraction of the tell for a continuous downstroke into contact.
func combat(tell:float,bite:float,hurt:float) -> void:
	var drop:=smoothstep(.82,1.,tell)
	attack(tell*(1.-drop),maxf(bite,drop),hurt)

func _init(actor:Node3D) -> void:
	model=actor
	rig=model.get_meta("forged_root")
	for piece:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		var side:float=-1. if piece.name.ends_with("_l") else 1.
		if piece.name.begins_with("wing_"): wings.append([piece,piece.rotation,side])
		if piece.name.begins_with("web_"): webs.append([piece,piece.rotation,side,2. if piece.name.begins_with("web_tip") else 1.])
		if piece.name.begins_with("fold"): folds.append(piece)
		if piece.name.begins_with("blink"): lids.append([piece,piece.basis])
	var marker:=rig.find_child("hang_feet",true,false) as Node3D
	if marker:
		grip=marker.position
		var parent:=marker.get_parent() as Node3D
		while parent and parent!=actor:
			grip=parent.transform*grip
			parent=parent.get_parent() as Node3D

func advance(time:float,speed:float,size:float,roost:bool,bank:=0.,wake:=-1.,before:=false) -> void:
	if resting and not roost: launch_at=time
	var dt:=time-previous
	if dt>0. and dt<.25:
		var rate:=angle_difference(last_yaw,model.rotation.y)/dt
		lean=lerpf(lean,clampf(rate*.28,-1.,1.),1.-exp(-8.*dt))
	else: lean=0.
	last_yaw=model.rotation.y
	previous=time
	clock=time
	resting=roost
	legacy=before
	pace=clampf(speed/3.,0.,1.)
	turn=bank if wake>=0. else lean
	waking=wake if wake>=0. else clampf((time-launch_at)/.72,0.,1.)
	rig.position.z=0.
	var y:float=model.get_meta("rest_y",0.)
	for f in folds: f.visible=roost
	for w in wings: w[0].visible=not roost
	if roost:
		model.rotation=Vector3(-PI/2.,model.rotation.y,0.)
		model.position=Vector3(0,y,0)-model.basis*grip
		return
	if not legacy:
		var phase:=time*9.
		phase-=.29*sin(phase)
		var power:=sin(phase)
		var recover:=maxf(0.,cos(phase))
		var glide:=pace*smoothstep(.08,.82,-cos(time*1.8))
		var beat:=1.-.84*glide
		var release:=smoothstep(0.,.65,waking)
		stroke=lerpf(-1.21,.09+.66*power*beat+.08*glide,release)
		curl=lerpf(-.47,beat*(.24*sin(phase-1.18)-.34*recover)-.11,release)
		sweep=.15*pace+.29*recover*beat+.59*(1.-release)
		wing_roll=.14*sin(phase-.55)*beat
		base_pitch=lerpf(-PI*.5,-.18*pace+.085*cos(phase)*beat,release)-.29*sin(PI*waking)
		model.rotation=Vector3(base_pitch,model.rotation.y,(-.48*turn+.035*sin(phase*2./7.))*release)
		var lift:=.047*sin(phase-1.72)*beat+.058*sin(phase*2./7.)*(1.-pace)
		var airborne:=Vector3(0,y+size*(lift-.16*sin(PI*waking)),0)
		model.position=(Vector3(0,y,0)-model.basis*grip).lerp(airborne,release)
		# Bank and pitch about the breastbone instead of swinging from the floor.
		pivot=Vector3.UP*.55*release
		center=model.position+Vector3.UP*pivot.y*model.scale.y
		attack(0.,0.,0.)
		return
	base_pitch=-.15*pace
	model.rotation=Vector3(base_pitch,model.rotation.y,0.)
	model.position=Vector3(0,y+size*(.12*sin(clock*2.2)+.03*sin(clock*9.)),0.)
	attack(0.,0.,0.)

func attack(tell:float,bite:float,hurt:float) -> void:
	if resting: return
	var raise:=smoothstep(0.,1.,tell)
	if not legacy:
		# Ease out of the loaded pose through the first third of contact.
		var impact:=sin(PI*bite)
		var slam:=smoothstep(.0,.89,bite)
		var loaded:=raise*(1.-hurt)
		model.rotation.x=base_pitch+.31*loaded-.55*slam+.23*hurt
		model.position=center-model.basis*pivot
		rig.position.z=.071*loaded-.135*slam+.046*hurt
		for w in wings:
			var side:float=w[2]
			var flap:=lerpf(lerpf(stroke,1.12,loaded),-.94,slam)
			flap+=side*turn*.165-.63*hurt+.065*impact
			w[0].rotation=w[1]+Vector3(wing_roll-.21*slam,side*(sweep+.37*slam-.18*loaded),side*flap)
		# Both fan panels share a wrist. Keep the seam closed through recovery.
		for row in webs:
			var side:float=row[2]
			var bend:=lerpf(curl,-.24,loaded)+.37*slam-.32*hurt
			row[0].rotation=row[1]+Vector3(0,side*(.19*sweep+.085*loaded),side*bend)
		return
	model.rotation.x=base_pitch+.25*raise-.45*bite
	rig.position.z=.08*raise-.2*bite
	for w in wings:
		w[0].rotation=w[1]+Vector3(0,0,w[2]*(.6*sin(clock*9.)+.8*raise-1.1*bite-.9*hurt))
	for row in webs:
		var d:float=row[3]
		var roll:=.24*sin(clock*9.-.8*d)-.22*maxf(0.,cos(clock*9.-.4*d))
		row[0].rotation=row[1]+Vector3(0,0,row[2]*roll)
