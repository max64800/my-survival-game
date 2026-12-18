extends RefCounted
## Continuous attacks share a stance at the loop boundary. The rig still owns the hip, feet and sockets.
const Motion=preload("res://src/player/sword_study_motion.gd")
const Rig=preload("res://src/player/sword_study_rig.gd")
const LABELS=["Sword","Mace","Spear","War hammer","Great axe","Crossbow","Pickaxe","Wood axe","Shovel"]
const MODELS=["sword","mace","spear","mace_2h","axe_2h","crossbow","pickaxe","axe","shovel"]
const SECONDS=[0.,4.65,2.55,4.75,3.84,3.48,1.65,1.32,2.32]
const HIT=[0.,.218,.20,.245,.2,.37,.57,.5,.41]
const CONTACTS=[[],[.218,.524,.837],[.2,.432,.743],[.245,.525,.813],[.2,.417,.77],[.37],[.57],[.5],[.41]]
const GRIP=[0.,.112,Rig.FORE+Rig.PALM+.155,.06,.06,.286,.143,.087,.105]
const SPAN=[0.,0.,0.,.305,.30,.152,0.,0.,.332]
const SIZE=[Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE,Vector3.ONE,
	Vector3(1.29,1.48,1.15),Vector3(1.42,1.64,1.18),Vector3(1.32,1.17,1.22)]
var heavy:=false

func duration() -> float:
	if heavy:return 2.24 if kind==3 else 2.06
	return SECONDS[kind]

func contacts() -> Array:
	if heavy:return [.59 if kind==3 else .54]
	return CONTACTS[kind]

# Time, chest turn, lean, sink, drive, grip relative to chest (x,y,z),
# shaft azimuth, elevation and edge roll. Combo keys also author palm rolls.
const KEYS=[
	[],
	[ # Mace. Cross-body blow, rechamber, descending blow, overhead crush.
		[0,-8,3,2,0,36,-29,-26,18,33,0,-119],
		[.085,-47,-6,7,-8,49,5,13,125,43,0,-34],
		[.145,-63,-7,8,-11,42,10,32,155,26,0,-23],
		[.183,-32,1,6,-2,56,10,-9,89,22,4,-51],
		[.218,25,8,8,13,17,0,-57,3,6,12,-93],
		[.269,57,15,12,17,-19,-13,-49,-83,-13,22,-108],
		[.301,55,14,12,16,-20,-15,-47,-88,-15,21,-123],
		[.368,-7,4,7,2,45,-7,-32,49,41,5,-96],
		[.446,-64,-8,8,-12,40,18,31,152,52,2,-36],
		[.479,-49,-3,6,-7,52,16,10,121,43,2,-41],
		[.524,19,18,13,13,23,-13,-53,6,-6,11,-93],
		[.574,49,25,16,17,-10,-29,-46,-67,-40,15,-108],
		[.602,47,24,15,14,-12,-31,-44,-72,-41,12,-107],
		[.683,-31,0,5,-4,47,10,-7,69,73,0,-83],
		[.757,-46,-14,2,-12,33,35,19,10,148,0,-130],
		[.789,-22,-2,5,0,32,33,-14,4,122,0,-112],
		[.837,25,24,13,19,16,-12,-55,-6,-4,0,-96],
		[.887,42,34,16,21,1,-32,-42,-32,-52,0,-105],
		[.91,40,32,15,18,2,-33,-41,-33,-54,0,-105],
		[.962,8,14,7,7,30,-28,-36,-1,-5,0,-86]],
	[ # Three underarm thrusts. Retract beside the ribs between drives.
		[0,-12,3,3,0,44,-23,-19,-4,4,0,0],
		[.115,-36,2,6,-4,46,-24,8,-5,3,0,0],
		[.2,24,11,7,14,31,-19,-62,-6,2,0,0],
		[.227,27,11,7,15,31,-19,-62,-6,2,0,0],
		[.327,-28,4,6,1,44,-23,-5,-4,3,0,0],
		[.36,-34,2,7,-2,46,-24,6,-4,3,0,0],
		[.432,30,9,5,17,32,-18,-64,-5,2,0,0],
		[.465,28,9,5,17,32,-18,-64,-5,2,0,0],
		[.59,-44,0,10,-5,46,-24,12,-5,4,0,0],
		[.65,-48,1,11,-5,47,-24,13,-5,4,0,0],
		[.743,41,17,10,27,31,-20,-67,-6,1,0,0],
		[.79,43,17,10,27,31,-20,-67,-6,1,0,0],
		[.9,-8,8,6,7,44,-22,-20,-4,3,0,0]],
	[ # Hammer. Re-chamber the flat face between blows. Never hit with the beak.
		[0,-12,5,3,0,2,-14,-42,12,43,116],
		[.105,-37,0,7,-7,8,3,-40,57,61,137],
		[.16,-32,-6,5,-6,10,11,-39,68,66,140],
		[.245,17,13,9,13,0,-5,-46,-4,9,143],
		[.295,37,21,12,16,-7,-16,-42,-48,-14,139],
		[.343,34,18,11,12,-6,-16,-41,-45,-10,129],
		[.411,-13,2,6,0,4,7,-41,12,65,96],
		[.455,-18,-4,4,-3,5,12,-40,23,86,95],
		[.525,8,19,12,14,1,-11,-46,0,1,103],
		[.56,14,23,14,15,0,-15,-43,-7,-10,104],
		[.61,-9,10,10,3,1,-6,-44,19,0,180],
		[.716,-25,6,8,-3,3,-5,-44,31,0,180],
		[.813,15,9,9,14,0,-6,-46,-21,0,180],
		[.88,47,13,11,16,-6,-9,-43,-66,0,180],
		[.916,42,15,12,10,-5,-12,-42,-59,-5,167]],
	[ # Great axe. Low draw cut, quick rising back edge, held wind-up, level sweep.
		[0,-12,4,3,0,3,-14,-42,10,48,130],
		[.082,-43,4,8,-6,7,0,-42,63,36,157],
		[.135,-52,4,9,-9,8,-1,-42,72,34,157],
		[.2,16,14,11,13,1,-10,-45,1,-3,160],
		[.26,51,22,14,17,-7,-17,-43,-64,-20,161],
		[.323,45,24,15,10,-7,-19,-42,-68,-24,154],
		[.417,-10,9,7,12,1,-5,-45,1,6,149],
		[.47,-33,-5,4,2,6,6,-42,54,34,148],
		[.535,-42,6,10,-5,7,-6,-42,57,0,180],
		[.616,-43,7,11,-7,6,-7,-44,55,0,180],
		[.77,20,8,9,15,0,-6,-46,-19,0,180],
		[.842,54,15,12,18,-7,-10,-43,-70,0,180],
		[.91,32,14,9,10,-5,-16,-42,-49,-6,153]],
	[ # Raise stock, aim, release, recoil, lower and re-span.
		[0,-15,4,3,0,14,-23,-34,-19,-21,0],
		[.23,-29,8,6,5,14,1,-32,-8,1,0],
		[.36,-30,9,6,5,14,2,-32,-8,0,0],
		[.37,-30,9,6,5,14,2,-32,-8,0,0],
		[.402,-33,6,5,2,14,4,-29,-8,5,0],
		[.51,-29,8,6,4,14,1,-32,-8,0,0],
		[.65,-12,15,9,2,12,-16,-35,-14,-35,0],
		[.81,-7,17,10,1,10,-21,-37,-17,-41,0],
		[.9,-16,10,6,0,14,-19,-34,-18,-30,0]],
	[ # One-handed pick. Reach up, drive the tine, hold and wrench free.
		[0,-8,6,4,0,39,-26,-26,18,17,113],
		[.24,-35,-2,5,-5,48,10,-12,65,60,110],
		[.37,-41,-7,2,-7,42,31,-4,28,119,99],
		[.445,-21,1,4,0,39,29,-26,19,92,103],
		[.52,8,16,8,10,30,0,-50,5,22,111],
		[.57,29,28,13,16,28,-31,-47,-10,-22,107],
		[.62,30,29,14,16,28,-32,-46,-11,-24,107],
		[.72,24,25,11,11,29,-25,-44,-5,-13,112],
		[.84,11,14,8,4,33,-23,-37,8,7,114]],
	[ # Wood axe. Open the shoulder, bite, then lever the axe loose.
		[0,-9,4,3,0,37,-30,-21,14,19,45],
		[.21,-49,-2,6,-6,46,7,3,128,45,46],
		[.32,-42,0,5,-3,55,12,-11,106,38,47],
		[.42,-7,6,6,4,45,5,-43,53,24,45],
		[.5,36,15,10,14,9,-11,-58,-9,0,42],
		[.55,46,18,11,16,-1,-16,-55,-24,-7,40],
		[.65,42,17,11,15,2,-14,-56,-21,-4,41],
		[.81,4,9,6,3,34,-21,-41,5,22,43]],
	[ # Right hand levers the butt, left guides the blade, then tip to the right.
		[0,7,6,4,0,0,-11,-41,-12,-23,0],
		[.15,10,2,4,-6,-2,3,-41,-9,-33,0],
		[.265,7,9,6,-1,-1,0,-43,-8,-36,0],
		[.41,4,24,13,12,0,-6,-42,-9,-35,0],
		[.49,0,28,15,16,0,-10,-42,-7,-28,0],
		[.565,-4,27,16,13,0,-15,-41,-2,-22,0],
		[.675,-12,11,8,5,1,-13,-44,10,-7,-3],
		[.76,-29,3,4,1,4,-4,-43,36,7,-17],
		[.831,-43,6,5,4,5,-5,-42,54,3,-105],
		[.872,-38,9,6,4,4,-9,-42,45,-5,-109],
		[.954,-4,9,5,1,0,-12,-41,2,-19,-17]]
]
const HEAVIES=[
	[ # Load beside the right shoulder, step through a diagonal crush.
		[0,-12,5,3,0,2,-14,-42,12,43,21],
		[.14,-32,11,9,-5,4,-17,-39,42,24,42],
		[.31,-52,0,6,-10,9,2,-41,78,51,53],
		[.405,-51,-7,3,-10,10,12,-42,85,69,56],
		[.464,-44,-5,4,-6,10,14,-41,82,70,55],
		[.532,-12,6,7,5,6,7,-43,49,47,47],
		[.59,25,20,13,18,0,-9,-46,-5,1,45],
		[.662,49,28,16,22,-6,-18,-42,-54,-18,46],
		[.731,46,26,14,17,-6,-17,-41,-51,-16,46],
		[.861,15,16,9,6,-2,-20,-43,-15,2,32]],
	[ # Step back under the axe, shift to the leading foot, split straight down.
		[0,-12,4,3,0,3,-14,-42,10,40,32],
		[.118,-34,13,10,-6,23,-26,-35,19,18,30],
		[.26,-38,-2,4,-7,19,13,-31,31,83,14],
		[.362,-24,-10,1,-8,10,30,-26,12,132,4],
		[.429,-13,-7,2,-3,7,33,-28,8,134,1],
		[.492,8,10,9,11,5,10,-41,1,72,0],
		[.54,24,29,16,21,0,-20,-40,-6,-11,3],
		[.584,26,34,17,22,-2,-27,-38,-9,-21,4],
		[.682,24,33,17,21,-2,-26,-38,-9,-20,4],
		[.771,15,23,12,12,2,-19,-39,-11,-8,11],
		[.9,-3,10,6,5,10,-26,-37,-18,22,18]]
]
var model:Node3D
var kind:=0
var support:=Vector3.ZERO
var grip:=Vector3.ZERO
var arrow:Node3D
var strings:Array[MeshInstance3D]=[]
var rig:Rig
var saved_board:=true
var launch_point:=Vector3.ZERO

func equip(body:Rig,id:int,item:="") -> void:
	rig=body
	rig.transform=Transform3D.IDENTITY
	if kind==0:saved_board=rig.shield.visible
	if model:
		if kind==5:
			arrow.queue_free()
			strings.clear()
		rig.remove_child(model)
		model.queue_free()
		model=null
	kind=id
	heavy=false
	rig.sword.visible=id==0
	rig.shield.visible=saved_board and id in [0,1,2]
	if not id:return
	model=load("res://assets/models/items/masons_shovel.glb").instantiate() if id==8 else Rig.Gear.make(item if Rig.Gear.includes(item) else MODELS[id]+"_bronze")
	rig.add_child(model)
	if id==2:_slim_spear()
	model.get_child(0).scale=SIZE[id]
	if id==5:
		_split_bolt()
		sample(.37)
		launch_point=grip

# Reshape only the study copy. Keep shaft, socket base and material intact.
func _slim_spear() -> void:
	var part:=model.get_child(0) as MeshInstance3D
	var mesh:=ArrayMesh.new()
	var a:=part.mesh.surface_get_arrays(0)
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	for i in v.size():
		var u:=smoothstep(1.08,1.2,v[i].y)
		var scale:=Vector3(1.-.49*u,1.,1.-.57*u)
		v[i].y+=.34*clampf((v[i].y-.49)/.56,0.,1.)
		v[i]*=scale
		normals[i]=(normals[i]/scale).normalized()
	a[Mesh.ARRAY_VERTEX]=v
	a[Mesh.ARRAY_NORMAL]=normals
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},part.mesh.surface_get_format(0))
	mesh.surface_set_material(0,part.get_active_material(0))
	part.mesh=mesh

# The workshop mesh includes its loaded bolt. Split its triangles once so
# the projectile leaves the rail and the empty stock stays in the hands.
func _split_bolt() -> void:
	var bow:=model.get_child(0) as MeshInstance3D
	var a:=bow.mesh.surface_get_arrays(0)
	var material:=bow.get_active_material(0)
	var v:PackedVector3Array=a[0]
	var faces:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var parts:=[PackedInt32Array(),PackedInt32Array()]
	for j in range(0,faces.size(),3):
		var center:Vector3=(v[faces[j]]+v[faces[j+1]]+v[faces[j+2]])/3.
		# The nock, fletching and head sit above the rail. Both string
		# halves span from the nock to the bow tips at y=.441.
		var string_face:=true
		var flight:=true
		for u in 3:
			var point:=v[faces[j+u]]
			string_face=string_face and absf(point.y-.292-.389*absf(point.x))<.005 and absf(point.z-.053)<.004
			flight=flight and absf(point.x)<.023 and point.y>.292 and (point.z>.045 or point.y>.737)
		if string_face:continue
		var n:=int(flight and center.y>.292)
		for u in 3:parts[n].append(faces[j+u])
	for j in 2:
		var mesh:=ArrayMesh.new()
		a[Mesh.ARRAY_INDEX]=parts[j]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},bow.mesh.surface_get_format(0))
		if j==0:
			bow.mesh=mesh
			bow.material_override=material
		else:
			var bolt:=MeshInstance3D.new()
			arrow=bolt
			bolt.mesh=mesh
			bolt.material_override=material
			rig.add_child(bolt)

	for sign_x in [-1.,1.]:
		var cord:=MeshInstance3D.new()
		var line:=CylinderMesh.new()
		line.top_radius=.003
		line.bottom_radius=.003
		line.height=1.
		line.radial_segments=8
		cord.mesh=line
		var hemp:=StandardMaterial3D.new()
		hemp.albedo_color=Color("a38b65")
		cord.material_override=hemp
		model.add_child(cord)
		strings.append(cord)

func _string_point(t:float) -> Vector3:
	var draw:=smoothstep(.37,.395,t)*(1.-smoothstep(.555,.692,t))
	return Vector3(0,lerpf(.292,.44,draw),.053)

func key(t:float) -> PackedFloat64Array:
	var keys:Array=HEAVIES[kind-3] if heavy else KEYS[kind]
	var i:=0
	while i+1<keys.size() and t>keys[i+1][0]:i+=1
	var a:Array=keys[maxi(0,i-1)]
	var b:Array=keys[i]
	var c:Array=keys[(i+1)%keys.size()]
	var d:Array=keys[(i+2)%keys.size()]
	var end:float=1. if c[0]==0. else c[0]
	var dt:float=end-b[0]
	var u:=clampf((t-b[0])/dt,0.,1.)
	var result:=PackedFloat64Array([t])
	for j in range(1,b.size()):
		var rate:float=(c[j]-b[j])/dt
		var left:=Motion.slope((b[j]-a[j])/maxf(.001,b[0]-a[0]),rate)
		var right:=Motion.slope(rate,(d[j]-c[j])/maxf(.001,(1. if d[0]==0. else d[0])-end)) if end<1. else 0.
		result.append(lerpf(b[j],c[j],u*u*(3.-2.*u))+dt*u*(1.-u)*((1.-u)*left-u*right))
	return result

func body_pose(k:PackedFloat64Array) -> PackedFloat64Array:
	var p:=Motion.sample(0,0.)
	var t:=k[0]
	p[0]=k[1]
	p[1]=k[2]
	p[2]=.0009*k[1]
	p[3]=k[3]*.01
	p[4]=k[4]*.01
	p[13]=k[1]*.57
	if kind in [1,3,4,6,8]:
		# Start the turn from the hips a few frames before the shoulders.
		var next:=key(minf(1.,t+.085/duration()))
		var shift:=smoothstep(0.,.09,t)*(1.-smoothstep(.91,1.,t))
		p[13]=lerpf(k[1],next[1],.76*shift)*.57
		p[2]+=.0012*(next[1]-k[1])*shift
	var strike:float=contacts()[0]
	var lead:=Vector3(.196,-(.31 if kind==2 else .176),11.)
	if heavy:lead=Vector3(.196,-.26,8.)
	if kind in [5,6,7,8]:lead=Vector3(.21,.06,23.)
	var steps:=[[Motion.R0,strike*.29,strike*.91,lead],[lead,.73,.99,Motion.R0]]
	if contacts().size()>1:
		var plant:=Vector3(.22,-.095,17.)
		var finish:float=contacts()[2]
		steps=[[Motion.R0,.055,strike-.018,plant],[plant,finish-.147,finish-.02,lead],[lead,finish+.055,.997,Motion.R0]]
	if kind in [3,4]:
		_heavy_steps(p,t)
	else:
		_boot_pose(p,14,Motion.boot(Motion.R0,steps,t))
	p[27]=smoothstep(strike-.22,strike-.025,t)*(1.-smoothstep(strike+.12,.9,t))
	if contacts().size()>1:p[27]=smoothstep(.09,strike,t)*(1.-smoothstep(.85,.99,t))
	p[31]=0. if kind<=2 else 1.
	return p

func _boot_pose(p:PackedFloat64Array,slot:int,foot:Array) -> void:
	for i in 4:p[slot+i]=foot[i]
	p[22 if slot==14 else 23]=foot[4]

const PIVOT=Vector3(-.134,-.038,-24.)
func _turn(t:float) -> float:
	if heavy or kind not in [3,4]:return 0.
	var stop:float=contacts()[2]+.035
	return smoothstep(contacts()[1]+(.085 if kind==3 else .128),stop,t)

func _heavy_steps(p:PackedFloat64Array,t:float) -> void:
	var hits:=contacts()
	var back:=Vector3(.246,.214,49.)
	var reach:=Vector3(.19,-.262,7.)
	var brace:=Vector3(-.243,.048,-36.)
	var right:Array
	var left:Array
	if heavy:
		right=[[Motion.R0,.04,.21,back],[back,.33,hits[0]-.024,reach],[reach,.8,.99,Motion.R0]]
		left=[[Motion.L0,.214,.326,brace],[brace,.674,.795,Motion.L0]]
	else:
		var step:=Vector3(.235,-.132,12.)
		var pivot_start:float=hits[1]+(.085 if kind==3 else .128)
		var plant:float=hits[2]+.035
		right=[[Motion.R0,.045,hits[0]-.022,step],[step,pivot_start-.01,plant,reach],[reach,.905,.999,Motion.R0]]
		left=[[Motion.L0,.296 if kind==3 else .24,hits[1]-.025,PIVOT],[PIVOT,plant+.005,.905,Motion.L0]]
	_boot_pose(p,14,Motion.boot(Motion.R0,right,t))
	_boot_pose(p,18,Motion.boot(Motion.L0,left,t))
	var gather:=pow(sin(PI*_turn(t)),2.)
	# Tuck the free boot into the turn and drop into each plant.
	p[14]-=.069*gather
	p[15]+=.212*gather
	p[17]+=.055*gather
	p[2]+=clampf((p[21]-p[17])*.64,-.074,.048)
	p[3]+=.024*(1.-cos(TAU*t))*.5
	for hit in hits:
		var load:=smoothstep(hit-.137,hit-.082,t)*(1.-smoothstep(hit-.082,hit,t))
		p[2]-=.037*load
		p[3]+=.046*load
		p[4]-=.054*load

# Authored palm roll, in degrees, at tenths of a cycle. A projected
# forearm has no stable twist when it lines up with a shaft. Unwrapped
# angles let the hands reverse naturally without a spin at that point.
const ROLL={
	6:[133,154,179,151,132,151,145,142,147,140,133],
	7:[91,123,160,154,145,99,99,103,104,91,91]}
var cycle:=0.
var current:PackedFloat64Array

func _twist() -> float:
	if current.size()>11:return deg_to_rad(current[11])
	var row:Array=ROLL[kind]
	var x:=cycle*10.
	var i:=mini(9,floori(x))
	return deg_to_rad(cubic_interpolate(row[i],row[i+1],row[maxi(0,i-1)],row[mini(10,i+2)],x-i))

func _reach(side:String,shoulder:Vector3,hand:Vector3,axes:Basis) -> void:
	var sign_x:=1. if side=="_r" else -1.
	var line:=hand-shoulder
	var length:=line.length()
	var aim:=line/length
	var lower:=Rig.FORE+(.081 if side=="_l" else Rig.PALM)
	var along:float=(length*length+Rig.UPPER*Rig.UPPER-lower*lower)/(2.*length)
	var pole:=Vector3(sign_x*.78,-1.,.56).slide(aim).normalized()
	if kind in [3,4,6,8]:
		var chest:Basis=rig.frames.chest.basis
		pole=(chest*Vector3(sign_x*1.32,-.78,-1.16 if side=="_l" else .08)).slide(aim).normalized()
		if kind==8:
			pole=(chest*Vector3(sign_x*1.32,-.78,-1.16 if side=="_r" else .08)).slide(aim).normalized()
		elif side=="_l" and kind in [3,4]:
			# As the haft comes across, lead with the support elbow so
			# the forearm doesn't fold back in line with the handle.
			var lead:=smoothstep(.12,.60,chest.x.dot(axes.y))
			pole=pole.slerp((chest*Vector3(-.62,-.32,-1.5)).slide(aim).normalized(),.66*lead)
	if side=="_l" and kind in [6,7]:
		var ribs:Basis=rig.frames.chest.basis
		pole=(ribs*Vector3(-.72,-.52,.94)).slide(aim).normalized()
	if side=="_r" and kind in [1,7]:
		var drive:=0.
		for hit in CONTACTS[kind]:
			drive=maxf(drive,smoothstep(hit-.06,hit+.015,cycle)*(1.-smoothstep(hit+.07,hit+.13 if kind==1 else hit+.30,cycle)))
		pole=pole.slerp(Vector3(.98,.85,.15).slide(aim).normalized(),drive)
	if side=="_r" and kind==6:
		var strike:=smoothstep(.43,.58,cycle)*(1.-smoothstep(.7,.86,cycle))
		pole=pole.slerp(Vector3(.62,1.,.0).slide(aim).normalized(),strike)
	var elbow:=shoulder+aim*along+pole*sqrt(maxf(0.,Rig.UPPER*Rig.UPPER-along*along))
	var fore:=(hand-elbow).normalized()
	var hand_frame:=axes
	if kind in [3,4,8]:
		# Rotate around the shaft to seat the heel of the hand against
		# the forearm. The blade roll is independent of this grip.
		var heel:=Rig.GRASP if sign_x>0. else Vector3.LEFT
		if kind==8:heel=Vector3.LEFT
		var rest:Vector3=(axes*heel).slide(axes.y)
		var desired:=fore.slide(axes.y)
		hand_frame=axes.rotated(axes.y,rest.signed_angle_to(desired,axes.y))
		if kind==8:
			# Exchange the palm angles along with the hand positions.
			hand_frame=hand_frame*Basis(Vector3.UP,deg_to_rad(-21. if sign_x>0. else 41.))
			if sign_x>0.:hand_frame=hand_frame*Basis(Quaternion(Rig.GRASP,Vector3.LEFT))
			else:hand_frame=hand_frame*Basis(Quaternion(Vector3.LEFT,Vector3(-.768,.64,0.).normalized()))
	elif kind==5:
		if sign_x>0.:
			hand_frame=Basis(-axes.y,axes.z,-axes.x)*Rig.SEAT.orthonormalized().inverse()
		else:
			hand_frame=Basis(-axes.z,axes.y,axes.x)

	else:
		if sign_x>0.:
			hand_frame=axes.rotated(axes.y,_twist())
		elif kind in [6,7]:
			# The free fist follows the forearm through the backswing.
			var inner:=Vector3.RIGHT.slide(fore).normalized()
			hand_frame=Basis(-fore,inner.cross(fore),-inner)
	rig._arm(side,shoulder,(elbow-shoulder).normalized(),fore,hand_frame)
	rig._pose_joint("hand"+side,hand,hand_frame)

# Ease into extension so the elbow never snaps straight when the
# requested grip crosses the reach limit. The offset is shared by both hands.
func _soft_reach(offset:Vector3,limit:float) -> Vector3:
	var distance:=offset.length()
	var ease:=.057
	if distance<=limit-ease:return offset
	var u:=(distance-limit+ease)/ease
	return offset*((limit-ease*exp(-u))/distance)

func sample(t:float) -> PackedFloat64Array:
	cycle=t
	var k:=key(t)
	current=k
	var p:=body_pose(k)
	# Rotate the whole assembly around the planted ankle, including equipment.
	var angle:=_turn(t)
	var turn:=Basis(Vector3.UP,TAU*angle) if angle>0. and angle<1. else Basis.IDENTITY
	var pivot:=Vector3(PIVOT.x,0.,PIVOT.y)
	rig.transform=Transform3D(turn,pivot-turn*pivot)
	rig.apply(p)
	var chest:Transform3D=rig.frames.chest
	var r:=chest*Vector3(.248,0,0)
	var l:=chest*Vector3(-.24,0,0)
	var axis:=Rig.ray(k[8],k[9])
	var edge:=Rig.ray(k[8]+90.,0.).rotated(axis,deg_to_rad(k[10]))
	var axes:=Basis(edge,axis,edge.cross(axis))
	if kind==7:axes=axes.rotated(axis,deg_to_rad(112.))
	if heavy:
		var offset:=5. if kind==3 else 8.
		axes=axes.rotated(axis,deg_to_rad(90.+offset))
	var socket:=Vector3(-.049 if kind==7 else 0.,GRIP[kind],-.065 if kind==5 else 0.)
	socket*=SIZE[kind]
	var span:float=SPAN[kind]
	var paired:=kind in [3,4,8]
	if kind in [3,4]:
		span+=.067*smoothstep(16.,88.,k[9])
	if paired:
		# Slide the driving hand toward the butt as the haft points
		# forward. Keep the rear fist in front of the breastplate.
		var depth:=absf(chest.basis.z.dot(axis))
		span=lerpf(span,.185,smoothstep(.52,.97,depth))
		if kind==8:span=lerpf(.205,.304,smoothstep(.03,.17,t)*(1.-smoothstep(.18,.32,t)))
	var delta:=axes*Vector3(-.026 if kind==5 else 0.,span,.009 if kind==5 else 0.)
	grip=chest.origin+Vector3(k[5],k[6],k[7])*.01
	if paired:
		# Author the midpoint in rib space. This keeps both elbows on
		# their own side even as the chest turns through the strike.
		var mid:=Vector3(k[5],k[6],k[7])*.01
		if heavy and kind==4:
			var load_weight:=smoothstep(0.,.24,t)*(1.-smoothstep(.78,1.,t))
			mid=mid.lerp(Vector3(mid.x*.08,mid.y*.52,-.433),load_weight)
			mid.y+=.138*smoothstep(.49,.58,t)*(1.-smoothstep(.69,.81,t))
		var local:=chest.basis.inverse()*delta
		var lift:=smoothstep(.02,.28,mid.y+local.y*.5)
		r=chest*Vector3(.246,.048*lift,-.122-.032*lift)
		l=chest*Vector3(-.248,.012,-.104)
		if kind==8:
			# Bring the spade in on the lift, then reach into the dump.
			var scoop:=smoothstep(.44,.63,t)*(1.-smoothstep(.67,.795,t))
			l+=chest.basis*Vector3(.018,.016,-.064-.037*scoop)
		var backstop:=-.374-sqrt(local.z*local.z+.0004)*.5
		var gap:=mid.z-backstop
		mid.z-=.5*(gap+sqrt(gap*gap+.0004))
		grip=chest*mid-delta*.5
	elif kind==5:
		r+=Vector3(-.033,.01,-.139)
		l+=Vector3(.033,.01,-.139)
	elif kind==1:
		grip.x+=.025
	elif kind==7:grip.x+=.042
	if kind==5:
		grip.x+=.19-.15*smoothstep(.445,.55,t)*(1.-smoothstep(.91,1.,t))
		grip.z-=.09
	var leading:=paired and kind!=8
	if leading:
		grip+=delta
		delta=-delta
	if paired or kind in [1,6]:
		grip=r+_soft_reach(grip-r,.501)
		if paired:grip=l+_soft_reach(grip+delta-l,.493)-delta
	for i in 14:
		grip=r+(grip-r).limit_length(.501)
		if span>0.:
			grip=l+(grip+delta-l).limit_length(.493)-delta
	support=grip+delta
	if kind==5:
		# Hook the released string, pull to the catch, take a bolt from
		# the off-side hip and press it onto the rail before regripping.
		var rail:=grip+axes*(_string_point(t)-socket+Vector3(-.026,.01,.02))
		var hip:=chest.origin+Vector3(-.40,-.33,-.19)
		var seat:=grip+axes*Vector3(-.032,.117,.137)
		var hand:=support.lerp(rail,smoothstep(.455,.555,t))
		hand=hand.lerp(hip,smoothstep(.696,.774,t))
		hand=hand.lerp(seat,smoothstep(.783,.908,t))
		hand=hand.lerp(support,smoothstep(.919,.99,t))
		support=l+(hand-l).limit_length(.493)
	if kind==2:
		# Drive from a hanging upper arm. The elbow stays behind the fist
		# and the forearm runs along the shaft throughout the thrust.
		var drive:=smoothstep(.13,.65,-k[7]*.01)
		r.x=chest.origin.x+.311-.03*drive
		var upper:=Rig.ray(0.,lerpf(-90.,-29.,drive))
		var fore:=Rig.ray(k[8],-8.)
		var hand:=Basis(axes.z,axes.y,-axes.x)*Rig.SEAT.orthonormalized().inverse()
		grip=r+upper*Rig.UPPER+fore*(Rig.FORE+Rig.PALM)
		rig._arm("_r",r,upper,fore,hand)
		rig._pose_joint("hand_r",grip,hand)
	else:
		_reach("_r",r,grip,axes)
	if kind==1:
		# The mace is round. Let the handle follow a neutral fist when
		# the arm folds rather than wrenching the wrist to preserve aim.
		var palm:Basis=rig.frames.hand_r.basis
		var lower:Vector3=(grip-rig.frames.fore_r.origin).normalized()
		var adjust:=Quaternion(palm*Rig.GRASP,lower)
		var follow:=Basis(Quaternion.IDENTITY.slerp(adjust,.66))
		axes=follow*palm
		rig._pose_joint("hand_r",grip,follow*palm)
	if span>0.:
		_reach("_l",l,support,axes)
	elif kind==6:
		var drive:=smoothstep(.30,.63,t)*(1.-smoothstep(.66,.94,t))
		var load:=smoothstep(.03,.34,t)*(1.-smoothstep(.29,.60,t))
		var free:=Vector3(-.144,-.366+.068*load+.047*drive,-.161-.113*load+.27*drive)
		_reach("_l",l,l+chest.basis*free,Basis.IDENTITY)
	elif kind>2:
		_reach("_l",l,l+chest.basis*Vector3(-.15,-.375,-.175+.24*p[27]),Basis.IDENTITY)
	# Resolve every visible part from the final solve, after the grip clamp.
	var seated:Basis=rig.frames.hand_r.basis*Rig.SEAT.orthonormalized()
	var left:Basis=rig.frames.hand_l.basis
	if kind==8:
		seated=rig.frames.hand_r.basis*Basis(Quaternion(Vector3.LEFT,Rig.GRASP))
		left=left*Basis(Quaternion(Vector3(-.768,.64,0.).normalized(),Vector3.LEFT))
	rig.close_grip("_r",seated)
	rig.close_grip("_l",left,kind in [6,7] or (kind==5 and t>.46 and t<.94))
	rig.update_parts()
	model.transform=Transform3D(axes,(support if leading else grip)-axes*socket)
	if kind==5:
		var nock:=_string_point(t)
		for j in 2:
			var tip:=Vector3(-.381 if j==0 else .381,.44,.053)
			var cord:=strings[j]
			cord.transform=Transform3D(Basis(Quaternion(Vector3.UP,(tip-nock).normalized()))*Basis.from_scale(Vector3(1.,tip.distance_to(nock),1.)),(tip+nock)*.5)
		arrow.visible=t<.46 or t>=.774
		if t<=.37 or t>=.774:
			arrow.transform=model.transform
			if t>=.774 and t<.92:
				arrow.position=(support-axes*Vector3(-.032,.403,.072)).lerp(model.position,smoothstep(.875,.92,t))
		else:
			var shot:=key(.37)

			# Use the launch pose even when the user scrubs into flight.
			var origin:=launch_point
			var direction:=Rig.ray(shot[8],shot[9])
			var right:=Rig.ray(shot[8]+90.,0.)
			var launch:=Basis(right,direction,right.cross(direction))
			arrow.transform=Transform3D(launch,origin-launch*socket+direction*((t-.37)*37.))
	return p
