extends Skeleton3D
# One articulated study rig in metres. Each bone owns a single rigid frame.
# Use rigid joint frames. Fit the connecting mesh only after solving both ends.
const Gear=preload("res://src/art/tier_gear.gd")
const UPPER=.225
const FORE=.190
const THIGH=.256
const SHIN=.249
# Palm center relative to wrist, expressed in the sword frame.
const GRASP=Vector3(-.47,.64,.607) / sqrt(.47*.47+.64*.64+.607*.607)
const PALM=.089
const GRIP=Vector3(0,.115,0)
const HANDLE=Vector3(-.126,.272,-.097)
var frames:Dictionary={}
var parts:Array=[]
var digits:Dictionary={}
var cuffs:Dictionary={}
var hand_mesh:Dictionary={}

# The sculpt's X is the heel. Its Y points out through the thumb.
const SEAT=Basis(Vector3(.612,0,-.790855),Vector3.UP,Vector3(.790855,0,.612))

var ids:Dictionary={}
var sword:Node3D
var shield:Node3D
var mat:=StandardMaterial3D.new()
var joint:=StandardMaterial3D.new()
var rest_set:=false

func _bone(label:String,parent:String="") -> void:
	var id:=get_bone_count()
	add_bone(label)
	ids[label]=id
	if parent!="":set_bone_parent(id,ids[parent])

func _part(label:String,node:Node3D) -> void:
	add_child(node)
	parts.append([label,node,node.transform])

func _mass(label:String,at:Vector3,size:Vector3,dark:=false) -> void:
	var m:=MeshInstance3D.new()
	var sphere:=SphereMesh.new()
	sphere.radial_segments=24
	sphere.rings=14
	m.mesh=sphere
	m.material_override=joint if dark else mat
	m.position=at
	m.scale=size*2.
	_part(label,m)

func _limb(label:String,length:float,near:float,far:float) -> void:
	var m:=MeshInstance3D.new()
	var tube:=CylinderMesh.new()
	tube.top_radius=near
	tube.bottom_radius=far
	tube.height=length
	tube.radial_segments=24
	m.mesh=tube
	m.rotation.x=PI*.5
	m.position.z=-length*.5
	m.material_override=mat
	_part(label,m)
	_mass(label,Vector3.ZERO,Vector3.ONE*near)
	_mass(label,Vector3.FORWARD*length,Vector3.ONE*far,true)

func _foot(label:String) -> void:
	# Flat sole with a curved instep. The ankle sits 88 mm above the floor.
	var sole:=MeshInstance3D.new()
	var shape:=CylinderMesh.new()
	shape.radial_segments=24
	shape.top_radius=.097
	shape.bottom_radius=.094
	shape.height=.052
	sole.mesh=shape
	sole.scale.z=1.59
	sole.position=Vector3(0,-.062,-.048)
	sole.material_override=joint
	_part(label,sole)
	_mass(label,Vector3(0,-.031,-.048),Vector3(.098,.058,.155))
	_mass(label,Vector3(0,-.009,.004),Vector3(.086,.082,.095))

func build() -> void:
	mat.albedo_color=Color("c2b5a1")
	mat.roughness=.89
	joint.albedo_color=Color("998c7c")
	joint.roughness=.92
	_bone("pelvis")
	_bone("spine","pelvis")
	_bone("chest","spine")
	_bone("neck","chest")
	_bone("head","neck")
	_mass("pelvis",Vector3.ZERO,Vector3(.205,.138,.157),true)
	_mass("spine",Vector3(0,.018,-.012),Vector3(.204,.212,.174))
	_mass("chest",Vector3(0,-.073,0),Vector3(.264,.189,.175))
	_mass("neck",Vector3.ZERO,Vector3(.108,.125,.108),true)
	_mass("head",Vector3.ZERO,Vector3(.159,.178,.166))
	_mass("head",Vector3(0,-.078,-.049),Vector3(.131,.107,.129))
	_mass("head",Vector3(0,-.019,-.162),Vector3(.039,.036,.034))
	for side:String in ["_r","_l"]:
		_bone("shoulder"+side,"chest")
		_bone("arm"+side,"shoulder"+side)
		_bone("fore"+side,"arm"+side)
		_bone("hand"+side,"fore"+side)
		_bone("thigh"+side,"pelvis")
		_bone("shin"+side,"thigh"+side)
		_bone("foot"+side,"shin"+side)
		_limb("arm"+side,UPPER,.101,.074)
		_limb("fore"+side,FORE,.078,.037 if side=="_r" else .040)
		_limb("thigh"+side,THIGH,.123,.094)
		_limb("shin"+side,SHIN,.095,.074)
		_foot("foot"+side)
		_bone("grip"+side,"hand"+side)
		_bone("cuff"+side,"fore"+side)
		_bone("twist"+side,"fore"+side)
		_bone("radius"+side,"fore"+side)
		_bone("hinge"+side,"arm"+side)
		var fist:=MeshInstance3D.new()
		fist.name="Digits"+side
		for pose in ["grasp","loose"]:
			hand_mesh[pose+side]=load("res://assets/models/equipment/study_"+pose+side+".res")
		fist.mesh=hand_mesh["grasp"+side]
		fist.material_override=mat
		digits[side]=fist
		_part("grip"+side,fist)
		# Continuous wrist from inside the skinned forearm to inside the palm.
		var sleeve:=MeshInstance3D.new()
		sleeve.mesh=preload("res://assets/models/equipment/study_wrist_r.res")
		sleeve.material_override=mat
		add_child(sleeve)
		cuffs[side]=sleeve
	sword=Gear.make("sword_bronze")
	sword.basis=SEAT.orthonormalized().inverse()
	sword.position=-(sword.basis*GRIP)
	_part("grip_r",sword)
	shield=Gear.make("shield_bronze")
	var board:=shield.get_child(0) as MeshInstance3D
	board.material_override=board.get_active_material(0)
	board.mesh=_fit_strap(preload("res://assets/models/equipment/braced_bronze.res"))
	shield.scale=Vector3(1.52,1.58,1.)
	shield.position=-HANDLE*shield.scale
	_part("hand_l",shield)

# The strap was authored for the unscaled shield. Fit only its leather,
# piping, mounting plates and rivets, leaving the grip and board intact.
func _fit_strap(source:ArrayMesh) -> ArrayMesh:
	var a:=source.surface_get_arrays(0)
	var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	var fitted:={}
	for i in range(0,indices.size(),3):
		var center:=(points[indices[i]]+points[indices[i+1]]+points[indices[i+2]])/3.
		if absf(center.x-.008)>.055 or absf(center.y-.272)>.111 or center.z>-.021:continue
		for j in 3:fitted[indices[i+j]]=true
	var scale_by:=Vector3(.71,.47,.83)
	for j:int in fitted:
		var anchor:=Vector3(.008,.272,-.021)
		points[j]=anchor+(points[j]-anchor)*scale_by
		normals[j]=(normals[j]/scale_by).normalized()
	a[Mesh.ARRAY_VERTEX]=points
	a[Mesh.ARRAY_NORMAL]=normals
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},source.surface_get_format(0))
	return result

static func ray(yaw:float,elevation:float) -> Vector3:
	var y:=deg_to_rad(yaw)
	var p:=deg_to_rad(elevation)
	return Vector3(sin(y)*cos(p),sin(p),-cos(y)*cos(p))

func _pose_joint(label:String,pos:Vector3,b:Basis) -> void:
	var id:int=ids[label]
	var p:=get_bone_parent(id)
	var world:=Transform3D(b,pos)
	frames[label]=world
	var local:Transform3D=world if p<0 else frames[get_bone_name(p)].affine_inverse()*world
	if not rest_set:set_bone_rest(id,local)
	set_bone_pose_position(id,local.origin)
	set_bone_pose_rotation(id,local.basis.get_rotation_quaternion())

func _leg(side:String,sign_x:float,hip:Vector3,foot:Vector3,toe:float,pitch:float) -> void:
	var d:=foot-hip
	var axis:=d.normalized()
	var pole:=ray(toe*.65+sign_x*14.,0.).slide(axis).normalized()
	var along:=(THIGH*THIGH-SHIN*SHIN+d.length_squared())/(2.*d.length())
	var knee:=hip+axis*along+pole*sqrt(maxf(0.,THIGH*THIGH-along*along))
	_pose_joint("thigh"+side,hip,Basis.looking_at(knee-hip,Vector3.FORWARD))
	_pose_joint("shin"+side,knee,Basis.looking_at(foot-knee,Vector3.FORWARD))
	_pose_joint("foot"+side,foot,Basis(Vector3.UP,-deg_to_rad(toe))*Basis(Vector3.RIGHT,pitch))

func _arm(side:String,shoulder:Vector3,upper:Vector3,fore:Vector3,hand:Basis) -> void:
	var elbow:=shoulder+upper*UPPER
	var wrist:=elbow+fore*FORE
	# A sliding plate rides the deltoid. Keep its crown above the joint
	# as the upper arm swings, independent of forearm and grip twist.
	var torso:Basis=frames["chest"].basis
	var local:=torso.inverse()*upper
	var lift:=clampf(local.y+.42,-.32,1.)
	var swivel:=clampf(-local.z,-.8,1.)*(1. if side=="_r" else -1.)
	var side_sign:=1. if side=="_r" else -1.
	var cap:=Basis(Vector3.UP,.37*swivel)*Basis(Vector3.BACK,side_sign*.35*lift)
	# The inside edge rides on the clavicle as the socket protracts.
	var collar:Vector3=frames.chest*Vector3(.247*side_sign,.002,.006)
	var saddle:=collar.lerp(shoulder,.38)+torso.y*(-.01+.024*lift)+torso.x*side_sign*.004
	_pose_joint("shoulder"+side,saddle,torso*cap)
	# Both sleeves need the same roll reference through extension.
	var plane:=Quaternion(Vector3.FORWARD,upper)*Vector3.UP
	_pose_joint("arm"+side,shoulder,Basis.looking_at(upper,plane))
	var neutral:=GRASP if side=="_r" else Vector3.LEFT
	var reference:=hand*Basis.looking_at(neutral,Vector3.UP)
	var fore_frame:=Basis.looking_at(fore,reference.y)
	_pose_joint("fore"+side,elbow,fore_frame)
	var palm:=wrist+hand*GRASP*PALM if side=="_r" else wrist+fore*.081
	_pose_joint("hand"+side,palm,hand)

# Call once after the final wrist solve, including reach clamps and reload.
# The bone, visible fingers and carried prop use the same distal rotation.
func close_grip(side:String,frame:Basis,open:=false,twist:=0.) -> void:
	var h:Transform3D=frames["hand"+side]
	var f:Transform3D=frames["fore"+side]
	_pose_joint("grip"+side,h.origin,frame)
	# Transport the upper arm cross-section through half the bend. Keep
	# pronation at the cuff so the tattoo does not collapse through the joint.
	var upper:Basis=frames["arm"+side].basis
	var swing:=Quaternion(-upper.z,-f.basis.z)
	var bisector:=Basis(Quaternion.IDENTITY.slerp(swing,.5))*upper
	_pose_joint("radius"+side,f.origin,Basis(swing)*upper*Basis(Vector3.FORWARD,twist*.46))
	_pose_joint("hinge"+side,f.origin,bisector)
	_pose_joint("twist"+side,f.origin,f.basis*Basis(Vector3.FORWARD,twist))
	var hand:MeshInstance3D=digits[side]
	hand.mesh=hand_mesh[("loose" if open else "grasp")+side]
	var wrist:=f*(Vector3.FORWARD*FORE)
	var start:=wrist+f.basis.z*.057
	var stop:=h.origin+frame.x*.038-frame.y*.011
	var line:=stop-start
	var axis:=line.normalized()
	var across:=frame.z.slide(axis)
	if across.length_squared()<.001:across=frame.y.slide(axis)
	across=across.normalized()
	var basis:=Basis(axis.cross(across),axis,across)
	_pose_joint("cuff"+side,(start+stop)*.5,basis)
	cuffs[side].transform=Transform3D(basis*Basis.from_scale(Vector3(1.,line.length(),1.)),(start+stop)*.5)

func update_parts() -> void:
	for part in parts:
		part[1].transform=frames[part[0]]*part[2]

func apply(k:PackedFloat64Array) -> void:
	var yaw:=deg_to_rad(k[0])
	var lean:=-deg_to_rad(k[1])
	var hips:=Vector3(k[2],.543-k[3],-k[4])
	var base:=Basis(Vector3.UP,deg_to_rad(k[13]))
	var right:=Vector3(k[14],.088+k[17],k[15])
	var left:=Vector3(k[18],.088+k[21],k[19])
	# The trailing knee keeps a little flex even at maximum reach.
	for delta in [right-base.x*.112,left+base.x*.112]:
		var reach:=Vector2(hips.x-delta.x,hips.z-delta.z).length_squared()
		var ceiling:float=delta.y+sqrt(maxf(0.,pow(THIGH+SHIN-.008,2.)-reach))
		hips.y-=.5*(hips.y-ceiling+sqrt(pow(hips.y-ceiling,2.)+.0001))
	# Keep the gaze up while the rib cage tips over the supporting hip.
	var bank:=clampf(-k[2]*1.42,-.13,.13)
	var torso:=Basis(Vector3.BACK,bank)*Basis(Vector3.RIGHT,lean)*Basis(Vector3.UP,yaw)
	var mid:=hips+Basis(Vector3.RIGHT,lean*.48)*Vector3.UP*.181
	var chest:=mid+torso.y*.244
	_pose_joint("pelvis",hips,base)
	_pose_joint("spine",mid,base.slerp(torso,.45))
	_pose_joint("chest",chest,torso)
	var neck:=chest+torso.y*.096
	_pose_joint("neck",neck,Basis(Vector3.UP,yaw*.47))
	_pose_joint("head",neck+Vector3(0,.129,-.027),Basis(Vector3.UP,yaw*.11)*Basis(Vector3.RIGHT,lean*.16))
	_leg("_r",1.,hips+base.x*.112,right,k[16],k[22])
	_leg("_l",-1.,hips-base.x*.112,left,k[20],k[23])
	var axis:=ray(k[9],k[10])
	var edge:=ray(k[9]+90.,0.).rotated(axis,deg_to_rad(k[11]))
	var blade:=Basis(edge,axis,edge.cross(axis))
	var handle:=blade*Basis(Vector3.UP,deg_to_rad(k[29]))
	# Two bounded wrist channels. The palm stays at the same offset on
	# the grip as the forearm rotates through the elbow bend plane.
	var bend:=Basis(Vector3.RIGHT,deg_to_rad(clampf(k[7],-10.,10.)))
	var deviation:=Basis(Vector3.BACK,deg_to_rad(clampf(k[8],-7.,7.)))
	var fore:=handle*bend*deviation*GRASP
	# Extend through both diagonals, then let the elbow absorb the stop.
	var extension:=k[25]
	var upper:=ray(k[5],k[6]).slerp(fore,extension)
	var raised:=smoothstep(56.,115.,k[10])
	var shoulder:=chest+torso.x*(.248+.065*raised)+Vector3.UP*.062*raised
	shoulder.x+=.118*k[32]
	shoulder.z+=.034*k[32]-.067*k[28]
	var brace:=Vector3(-.130,.541,-.493)
	upper=upper.slerp((brace-shoulder).normalized(),k[28])
	upper=upper.slerp(ray(99.,17.),k[30])
	# Relax outside the belt and bracers. Fade back to the same combat keys.
	upper=upper.slerp(ray(102.,-51.),k[31])
	_arm("_r",shoulder,upper,fore,handle)
	var guard:=k[12]
	# Roll the cuff around the board normal so the elbow folds down,
	# leaving room for the grip even with the left shoulder drawn back.
	var tuck:=smoothstep(-20.,55.,k[0])
	var sweep:=k[27]
	var relaxed:=k[31]
	# Retract the shield before the low sword reversal crosses the rim.
	var clear:=k[26]*sweep
	var normal:=ray(lerpf(lerpf(-21.+9.*guard-16.*tuck,-88.-17.*clear,sweep),-88.,relaxed),(5.+5.*guard)*(1.-relaxed))
	var up:=Vector3.UP.slide(normal).normalized()
	var grip_axis:=up.cross(normal).rotated(normal,deg_to_rad(lerpf(-17.-25.*tuck+21.*sweep-32.*clear,62.,relaxed)))
	var board:=Basis(grip_axis,normal.cross(grip_axis),normal)
	# The socket is fixed in chest space. Only the upper arm and cuff move.
	var socket:=chest-torso.x*.24
	var elbow_yaw:=lerpf(-48.-39.*tuck,-98.-53.*k[26],sweep)
	var shield_arm:=ray(elbow_yaw,-23.-9.*tuck-9.*k[24]-9.*sweep)
	_arm("_l",socket,shield_arm.slerp(ray(-103.,-48.),relaxed),-grip_axis,board)
	# Keep the proximal guide for the elbow. Carry the roll through the
	# distal forearm and sculpt. No prop transform is patched afterwards.
	close_grip("_r",handle*Basis(Vector3.UP,-deg_to_rad(k[29]))*SEAT.orthonormalized(),false,-deg_to_rad(k[29]))
	close_grip("_l",board)
	rest_set=true
	update_parts()
