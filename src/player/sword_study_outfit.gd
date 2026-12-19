extends RefCounted
## Fit the V3 sculpt to the study skeleton. The weapon sockets are never rescaled.
const ROOT := "res://assets/characters/dwarf/"
const V3 := ROOT+"v3/"
const LOOKS := ["cloth","leather","copper","bronze"]
const FINISH := preload("res://src/player/dwarf_outfit.gdshader")
var actor: Skeleton3D
var sets := {}
var materials := {}
var face:="happy"
var tunic_index:=0
var dye:=Color("184546")
var current := -1
var mannequin:Array[MeshInstance3D]=[]
var braid_bones:Dictionary={}
var locks:Dictionary={}
var neck:=BoneAttachment3D.new()
const LIFT:=.024
var collar:=Node3D.new()
var fingers := StandardMaterial3D.new()

func _init(rig:Skeleton3D) -> void:
	actor=rig
	# Preserve the individually curled fingers, sword and shield.
	for part in rig.get("parts"):
		if part[1] is MeshInstance3D:
			if part[0].begins_with("grip"):
				part[1].material_override=fingers
			else:
				mannequin.append(part[1])
	for cuff in rig.cuffs.values():cuff.material_override=fingers
	_sources("dwarf_body")
	actor.add_child(neck)
	neck.bone_name="neck"
	var throat:=MeshInstance3D.new()
	var shape:=SphereMesh.new()
	shape.radius=.099
	shape.height=.274
	throat.mesh=shape
	throat.position=Vector3(0,.046,-.012)
	var skin:=StandardMaterial3D.new()
	skin.albedo_color=Color("b7714f")
	skin.roughness=.91
	throat.material_override=skin
	neck.add_child(throat)
	neck.add_child(collar)
	# A rolled leather lining closes the gap between the cuirass and neck.
	for j in 3:
		var roll:=MeshInstance3D.new()
		var rim:=TorusMesh.new()
		rim.inner_radius=.086-j*.004
		rim.outer_radius=.14-j*.009
		rim.rings=28
		rim.ring_segments=8
		roll.mesh=rim
		roll.position.y=-.016+.021*j
		roll.scale=Vector3(1.1,.7,1.)
		var leather:=StandardMaterial3D.new()
		leather.albedo_color=Color("482718") if j!=1 else Color("70452a")
		leather.roughness=.78
		roll.material_override=leather
		collar.add_child(roll)
	# Independent controls follow the authored braid weights. Their offsets
	# are evaluated from the pose history so seeking and pausing are stable.
	for strand in ["a","m","b"]:
		for link in range(1,8):
			var label:="hair_braid_%s_%d"%[strand,link]
			var id:=actor.get_bone_count()
			actor.add_bone(label)
			actor.set_bone_parent(id,actor.find_bone("head"))
			braid_bones[label]=id

	# The loose hair follows the skull at its root and drapes down the back.
	for link in range(4,8):
		var label:="hair_back_m_%d"%link
		var id:=actor.get_bone_count()
		actor.add_bone(label)
		actor.set_bone_parent(id,actor.find_bone("head"))
		locks[label]=id

# Reuse the travel cape's baked collar and hanging cloth shader. The
# motion rig faces -Z, opposite the V3 bind pose.
var cape:MeshInstance3D
var fabric:ShaderMaterial
var cape_set:=-1
func sword_cape(active:bool,prior:PackedFloat64Array) -> void:
	if not active or current<0 or current>=LOOKS.size():
		if cape:cape.visible=false
		return
	if not cape:
		cape=MeshInstance3D.new()
		var grid:=PlaneMesh.new()
		grid.orientation=PlaneMesh.FACE_Z
		grid.subdivide_width=27
		grid.subdivide_depth=24
		cape.mesh=grid
		cape.custom_aabb=AABB(Vector3(-1,-1,-1),Vector3(2,3,2))
		fabric=ShaderMaterial.new()
		fabric.shader=preload("res://src/player/dwarf_cape.gdshader")
		fabric.set_shader_parameter("cloth",load(V3+"cape%d.res"%tunic_index))
		cape.material_override=fabric
		actor.add_child(cape)
	if cape_set!=current:
		cape_set=current
		fabric.set_shader_parameter("poses",load(V3+face+"_"+LOOKS[current]+"_cape.res"))
	cape.visible=true
	var chest:Transform3D=actor.frames.chest
	var hips:Vector3=actor.frames.pelvis.origin
	var rest:=Transform3D(Basis(Vector3.UP,PI),Vector3(0,.10,.018))
	var pin:=chest.translated_local(Vector3(0,-.965,0))*rest
	fabric.set_shader_parameter("to_body",pin)
	fabric.set_shader_parameter("rest_body",rest)
	fabric.set_shader_parameter("to_cape",Transform3D.IDENTITY)
	fabric.set_shader_parameter("back",Vector4(chest.origin.z,hips.z,sin(deg_to_rad(prior[0])),1.))
	fabric.set_shader_parameter("ground",Vector4(0,1,0,0))
	fabric.set_shader_parameter("up",Vector3.UP)

func follow(now:PackedFloat64Array,prior:PackedFloat64Array,older:PackedFloat64Array,paired:=false) -> void:
	var lag:=clampf(deg_to_rad((now[0]-prior[0])*.64-(prior[0]-older[0])*.12),-.44,.44)
	var pitch:=clampf((now[4]-prior[4])*1.45-(prior[4]-older[4])*.8+deg_to_rad(now[1])*.31,-.035,.22)
	for label:String in locks:
		var depth:=float(label.right(1).to_int()-4)/3.
		var pivot:=Vector3(0,-.052,.119)
		var yaw:=deg_to_rad(now[0])*.39+lag*.47
		var turn:=Basis(Vector3.UP,yaw*depth)*Basis(Vector3.RIGHT,(.14-pitch*.46)*depth)
		actor.set_bone_pose_position(locks[label],pivot-turn*pivot)
		actor.set_bone_pose_rotation(locks[label],turn.get_rotation_quaternion())
	for label:String in braid_bones:
		var id:int=braid_bones[label]
		var depth:=float(label.right(1).to_int())/7.
		var offset:=0. if "_m_" in label else (.105 if "_a_" in label else -.105)
		var pivot:=Vector3(offset,LIFT-.058,-.19)
		var turn:=Basis(Vector3.UP,deg_to_rad(now[0])*(.86 if paired else .46)*depth)*Basis(Vector3.BACK,lag*depth)*Basis(Vector3.RIGHT,(pitch-(.46 if paired else .55))*depth)
		actor.set_bone_pose_rotation(id,turn.get_rotation_quaternion())
		actor.set_bone_pose_position(id,pivot-turn*pivot)


func _sources(file:String) -> void:
	var model:Node=(load(ROOT+file+".glb") as PackedScene).instantiate()
	for mi:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		var surfaces: Array[Material]=[]
		for i in mi.mesh.get_surface_count():surfaces.append(mi.get_active_material(i))
		materials[String(mi.name)]=surfaces
	model.free()

func select(index:int) -> void:
	if index==current:return
	neck.visible=index!=4
	collar.visible=index==2 or index==3
	for mesh in mannequin:mesh.visible=index==4
	if index!=4 and not sets.has(index):
		sets[index]=[]
		_build(index)
	for i in sets:
		for node in sets[i]:node.visible=i==index
	current=index
	fingers.albedo_color=Color("c58264") if index<2 else Color("452718")
	if index==4:fingers.albedo_color=Color("c2b5a1")
	fingers.roughness=.84

# The model is authored facing +Z with arms extended sideways. Each bind
# maps a point in that space to one of the study's existing joint frames.
func _bind(skin:Skin,joint:String,boot:bool,bare:=false) -> void:
	var side:=joint.right(2)
	var sign_x:=1. if side=="_r" else -1.
	var bone:="chest"
	var origin:=Vector3(0,.807,-.033)
	var scale:=Vector3(.815,1.02,.83)
	var basis:=Basis(Vector3.UP,PI)
	if joint.begins_with("hinge_"):
		bone=joint
		origin=Vector3(-sign_x*.518,.774,-.035)
		scale=Vector3(1.1,1.13,1.10)
		basis=Basis.looking_at(Vector3.RIGHT*sign_x,Vector3.UP).inverse()*basis
	elif joint.begins_with("cap_"):
		bone="shoulder"+side
		origin=Vector3(-sign_x*.279,.767,-.033)
	elif joint.begins_with("hair_back"):
		bone=joint if locks.has(joint) else "head"
		origin=Vector3(0,.987,-.012)
		scale=Vector3(.93,.95,.93)
	elif joint.begins_with("hair") or joint.begins_with("Head") or joint.begins_with("neck"):
		bone=joint if braid_bones.has(joint) else "head"
		origin=Vector3(0,1.034-LIFT/.97,-.045)
		scale=Vector3(.93,.97,.94)
	elif joint=="waist":
		bone="spine"
		origin=Vector3(0,.595,-.031)
		scale=Vector3(.838,1.16,.947)
	elif joint=="skirt":
		bone="pelvis"
		origin=Vector3(0,.43,-.036)
		scale=Vector3(.84,1.08,.886)
	elif joint=="pelvis" or joint.begins_with("cloth"):
		bone="pelvis"
		origin=Vector3(0,.417,-.036)
		scale=Vector3(.82,1.05,.87)
	elif joint in ["spine_01","spine_02"]:
		bone="spine"
		origin=Vector3(0,.602,-.025)
		scale=Vector3(.81,1.05,.86)
	elif joint.begins_with("foot") or joint.begins_with("ball"):
		bone="foot"+side
		origin=Vector3(-sign_x*.142,.074 if boot else .088,.003)
		scale=Vector3(1.08,1.,1.)
	elif joint.begins_with("calf") or joint.begins_with("thigh"):
		var thigh:=joint.begins_with("thigh")
		bone=("thigh" if thigh else "shin")+side
		origin=Vector3(-sign_x*.14,.445 if thigh else .249,-.028)
		scale=Vector3(.98,1.31 if thigh else 1.54,1.)
		basis=Basis.looking_at(Vector3.DOWN,Vector3.FORWARD).inverse()*basis
	elif side in ["_r","_l"] and not joint.begins_with("clavicle"):
		var upper:=joint.begins_with("upperarm")
		bone=("arm" if upper else ("radius" if bare else "twist"))+side
		origin=Vector3(-sign_x*(.329 if upper else .518),.774,-.035)
		scale=Vector3(1.19,1.02,1.02) if upper else Vector3(1.05,1.04,1.04)
		basis=Basis.looking_at(Vector3.RIGHT*sign_x,Vector3.UP).inverse()*basis
	basis=basis*Basis.from_scale(scale)
	skin.add_bind(actor.find_bone(bone),Transform3D(basis,-(basis*origin)))

# The original glove has open fingers. Keep the bracer triangles only,
# leaving the live study grip visible through the entire turn.
func _bracer(mesh:ArrayMesh) -> ArrayMesh:
	var out:=ArrayMesh.new()
	out.set_meta("joints",mesh.get_meta("joints"))
	for i in mesh.get_surface_count():
		var a:=mesh.surface_get_arrays(i)
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var kept:=PackedInt32Array()
		for j in range(0,indices.size(),3):
			if absf((v[indices[j]].x+v[indices[j+1]].x+v[indices[j+2]].x)/3.)<.693:
				kept.append(indices[j])
				kept.append(indices[j+1])
				kept.append(indices[j+2])
		if kept.is_empty():continue
		a[Mesh.ARRAY_INDEX]=kept
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		out.surface_set_name(out.get_surface_count()-1,mesh.surface_get_name(i))
	return out

# Keep the shell rigid above the belt. Blend into the hip only under
# the overlapping trim, with one set of weights for all adjoining panels.
# Split by connected metal pieces. A position mask alone also grabs the
# backplate and stretches its engraving across the shoulder as it turns.
func _cap_vertices(v:PackedVector3Array,indices:PackedInt32Array) -> PackedByteArray:
	var parent:=PackedInt32Array()
	parent.resize(v.size())
	for j in v.size():parent[j]=j
	for i in range(0,indices.size(),3):
		var root:=indices[i]
		while parent[root]!=root:root=parent[root]
		for k in [1,2]:
			var j:=indices[i+k]
			while parent[j]!=j:
				parent[j]=parent[parent[j]]
				j=parent[j]
			parent[j]=root
	var bounds:={}
	for j in v.size():
		var root:=j
		while parent[root]!=root:root=parent[root]
		parent[j]=root
		var box:AABB=bounds.get(root,AABB(v[j],Vector3.ZERO))
		bounds[root]=box.expand(v[j])
	var mask:=PackedByteArray()
	mask.resize(v.size())
	for j in v.size():
		var box:AABB=bounds[parent[j]]
		var center:=box.get_center()
		if absf(center.x)>.29 and center.y>.68 and absf(center.z+.033)<.19 and box.size.x<.24:
			mask[j]=1
	return mask

func _cuirass(mesh:ArrayMesh,key:String) -> ArrayMesh:
	var out:=ArrayMesh.new()
	out.set_meta("joints",PackedStringArray(["chest","waist","skirt","upperarm_l","upperarm_r","cap_l","cap_r"]))
	for i in mesh.get_surface_count():
		var a:=mesh.surface_get_arrays(i)
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var ids:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var mail:=mesh.surface_get_name(i)=="mail"
		var cap_mask:=PackedByteArray()
		if "chest_plate" in key or "chest_rivet" in key:
			cap_mask=_cap_vertices(v,a[Mesh.ARRAY_INDEX])
		var belt:bool="belt" in key or "extras" in key
		for j in v.size():
			var point:=v[j]
			# Preserve the stepped profile of the lames. Keep the breastplate
			# and collar rigid instead of dragging them around the socket.
			var lateral:=absf(point.x)
			var shoulder:=1. if not cap_mask.is_empty() and cap_mask[j] else 0.
			if "spike" in key:shoulder=1.
			if not mail and not belt:
				var rim:=smoothstep(.346,.516,lateral)
				v[j].y-=(.015+.071*rim)*shoulder
				v[j].x-=signf(point.x)*.012*rim*shoulder
				v[j].z=lerpf(point.z,-.033+(point.z+.033)*.98,shoulder)
			if "chest_leather" in key:
				# This liner shares the shirt cut, including a second pair of
				# rigid sleeves. Recess those cuffs inside the armholes.
				v[j].x*=1.-.36*smoothstep(.205,.419,lateral)
				v[j].z*=.91
			var hip:=1.-smoothstep(.476,.55,point.y)
			var upper:=smoothstep(.558,.669,point.y)
			var k:=4*j
			ids[k]=0
			ids[k+1]=1
			ids[k+2]=2
			ids[k+3]=0
			weights[k]=upper
			weights[k+1]=1.-upper-hip
			weights[k+2]=hip
			weights[k+3]=0.
			if belt:
				weights[k]=0.
				weights[k+1]=1.
				weights[k+2]=0.
			# Leave the gorget anchored, blend the lining at the armhole.
			# The spike and its mounting ring must share one rigid frame.
			if not mail and not belt:
				ids[k+3]=5 if point.x>0. else 6
				weights[k+3]=shoulder
				if shoulder>0.:
					weights[k]=0.
					weights[k+1]=0.
					weights[k+2]=0.
			if mail:
				ids[k+1]=3 if point.x>0. else 4
				# A snug sleeve follows the humerus under the sliding cap.
				var sleeve:=lerpf(.51,.76,smoothstep(.378,.46,lateral))
				v[j].y=.774+(point.y-.774)*sleeve
				v[j].z=-.035+(point.z+.035)*sleeve
				v[j].x=signf(point.x)*(.329+(lateral-.329)*1.18)
				weights[k+1]=smoothstep(.212,.304,lateral)
				weights[k]=1.-weights[k+1]
		a[Mesh.ARRAY_VERTEX]=v
		a[Mesh.ARRAY_BONES]=ids
		a[Mesh.ARRAY_WEIGHTS]=weights
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		out.surface_set_name(i,mesh.surface_get_name(i))
	return out

# Tuck the hem inside the waistband and fit the padded liner beneath
# the metal skirt. Preserve the source mesh for other looks and gameplay.
func _tailor(mesh:ArrayMesh,key:String) -> ArrayMesh:
	var out:=ArrayMesh.new()
	var labels:=PackedStringArray(mesh.get_meta("joints")).duplicate()
	var hinge:=labels.size()
	if "body_torso" in key:
		labels.append_array(PackedStringArray(["hinge_l","hinge_r"]))
	out.set_meta("joints",labels)
	for i in mesh.get_surface_count():
		var a:=mesh.surface_get_arrays(i)
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var ids:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var hip:int=mesh.get_meta("joints").find("pelvis")
		for j in v.size():
			var p:=v[j]
			if "shirt" in key:
				if "base_plate" in key:
					# The separate fitted mail sleeves cover the armholes.
					p.x*=1.-.41*smoothstep(.18,.40,absf(p.x))
					p.z*=.78
					p.y=.748+(p.y-.748)*.86
				var tuck:=1.-smoothstep(.49,.575,p.y)
				p.y=maxf(p.y,.475+(p.y-.475)*.15)
				p.z*=1.-.29*tuck
				p.x*=1.-.21*tuck
			elif "hair" in key:
				# Recess the nose beneath the nasal, leaving the braid roots alone.
				p.z-=.042*smoothstep(.09,.17,p.z)*(1.-smoothstep(.035,.081,absf(p.x)))*smoothstep(.929,.976,p.y)
			else:
				var fit:=smoothstep(.22,.35,p.y) if "base_plate" in key else 0.
				# The legs rotate away from each other during a lunge. Keep
				# the top edge of both trouser legs on the shared waistband.
				if "shorts" in key and hip>=0:
					var band:=smoothstep(.335,.451,p.y)
					var slot:=4*j
					for n in 4:
						if ids[j*4+n]==hip:
							slot=j*4+n
							break
						if weights[j*4+n]<weights[slot]:slot=j*4+n
					for n in 4:weights[j*4+n]*=1.-band
					ids[slot]=hip
					weights[slot]+=band
					p.y+=.056*band
				if "torso" in key:
					fit=1.62*smoothstep(.235,.359,p.y)*(1.-smoothstep(.495,.625,p.y))
				p.z*=1.-.27*fit
				p.x*=1.-.12*fit
			if "base_plate_body_torso" in key and p.y>.625:
				var recess:=smoothstep(.205,.31,absf(p.x))*(1.-smoothstep(.408,.495,absf(p.x)))
				p.y=.774+(p.y-.774)*(1.-.44*recess)
				p.z=-.035+(p.z+.035)*(1.-.45*recess)
			if "body_torso" in key and absf(p.x)>.394 and p.y>.63:
				var width:=absf(p.x)
				# Give the humerus and radius distinct silhouettes. Keep the
				# twist transition local to the elbow, away from the muscle bellies.
				if "base_plate" in key:
					var hide:=1.-smoothstep(.459,.52,width)
					p.y=.774+(p.y-.774)*(1.-.26*hide)
					p.z=-.035+(p.z+.035)*(1.-.26*hide)
				if "cloth" in key:
					var biceps:=smoothstep(.394,.437,width)*(1.-smoothstep(.45,.497,width))
					var notch:=smoothstep(.464,.496,width)*(1.-smoothstep(.498,.518,width))
					var flexor:=smoothstep(.522,.556,width)*(1.-smoothstep(.567,.652,width))
					var taper:=smoothstep(.578,.661,width)*(1.-smoothstep(.664,.69,width))
					p.y=.774+(p.y-.774)*(1.+.19*biceps-.06*notch+.14*flexor-.1*taper)
					p.z=-.035+(p.z+.035)*(1.+.15*biceps-.04*notch+.17*flexor-.1*taper)
					# Offset the muscle bellies from the shaft and flatten the
					# inside of the elbow. Keep the wrist seam unchanged.
					p.y+=.009*biceps-.003*notch+.006*flexor
					p.z+=.008*biceps-.007*flexor
					if p.y<.774:p.y+=.008*flexor
				var blend:=smoothstep(.487,.514,width)*(1.-smoothstep(.524,.548,width))
				if width>.445:
					var side:="_l" if p.x>0. else "_r"
					var bone:=labels.find(("upperarm" if width<.518 else "lowerarm")+side)
					if bone>=0:
						var slot:=4*j
						ids[slot]=bone
						ids[slot+1]=hinge+(0 if p.x>0. else 1)
						weights[slot]=1.-blend
						weights[slot+1]=blend
						weights[slot+2]=0.
						weights[slot+3]=0.
			v[j]=p
		a[Mesh.ARRAY_BONES]=ids
		a[Mesh.ARRAY_WEIGHTS]=weights
		a[Mesh.ARRAY_VERTEX]=v
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		out.surface_set_name(i,mesh.surface_get_name(i))
	return out

func _piece(index:int,key:String,source:String="",finish:int=0) -> void:
	key=key.replace("happy_",face+"_")
	var path:=V3+key+".res"
	if not ResourceLoader.exists(path):return
	var mesh:=load(path) as ArrayMesh
	if "body_shirt" in key or "body_shorts" in key or "body_torso" in key or (index>=2 and key.ends_with("_hair")):
		mesh=_tailor(mesh,key)
	if "gauntlet" in key:
		mesh=_bracer(mesh)
		if mesh.get_surface_count()==0:return
	var node:=MeshInstance3D.new()
	node.name=key
	var skin:=Skin.new()
	if index>=2 and "chest" in key and not "gauntlet" in key:
		mesh=_cuirass(mesh,key)
	var helm:=index>=2 and ("_armor_head_" in key or "_head_extras" in key) and not key.ends_with("_hair")
	for joint:String in mesh.get_meta("joints"):
		if helm or ("hair" in key and joint.begins_with("spine")):joint="Head_even"
		_bind(skin,joint,"armor_feet" in key,"body_torso" in key)
		if helm:
			var j:=skin.get_bind_count()-1
			var bind:=skin.get_bind_pose(j)
			bind.origin.z-=.009
			bind.origin.y+=.003
			skin.set_bind_pose(j,bind)
	node.skin=skin
	node.mesh=mesh
	node.skeleton=NodePath("..")
	for i in mesh.get_surface_count():
		var group:=mesh.surface_get_name(i)
		var mat:BaseMaterial3D
		if materials.has(source):
			var surfaces:Array=materials[source]
			mat=surfaces[mini(i,surfaces.size()-1)]
		if not mat:
			mat=StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo=true
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			if group=="strap":mat.albedo_texture=load(V3+"strap0.res")
			if group=="metal":
				mat.metallic=.52
				mat.roughness=.42
		var part:int={"mail":8,"yoke":2}.get(group,finish)
		if key=="base_plate_body_torso":
			# Dark padded lining under the split cuisses and behind the mail.
			var lining:=StandardMaterial3D.new()
			lining.albedo_color=Color("483029")
			lining.roughness=.91
			node.set_surface_override_material(i,lining)
		elif part:
			var paint:=ShaderMaterial.new()
			paint.shader=FINISH
			paint.set_shader_parameter("piece",part)
			paint.set_shader_parameter("dye",dye)
			paint.set_shader_parameter("base",mat.albedo_color)
			paint.set_shader_parameter("paint",load(V3+"tunic%d.res"%tunic_index) if part==1 else mat.albedo_texture)
			paint.set_shader_parameter("bronze",index==3)
			paint.set_shader_parameter("metal",mat.metallic)
			paint.set_shader_parameter("rough",maxf(.48,mat.roughness) if part>=10 else mat.roughness)
			node.set_surface_override_material(i,paint)
		else:node.set_surface_override_material(i,mat)
	actor.add_child(node)
	sets[index].append(node)

# Three stepped underplates bridge the armhole below the ornate crown.
# Both rims and crown use the same shoulder frame during protraction.
func _shoulder_liner(index:int,side:String) -> void:
	var sign_x:=1. if side=="_r" else -1.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trim:=Color("e5ad57") if index==3 else Color("cd8251")
	var enamel:=Color("215052") if index==3 else Color("503326")
	var metal:=Color("ae7336") if index==3 else Color("9f5032")
	var colors:=[Color("35221b"),metal,metal.lightened(.12),trim,enamel,enamel,trim,metal.darkened(.35),Color("39241d")]
	# From collar to hem, each ring carries its own rolled edge.
	var offsets:=[0.,.008,.045,.048,.050,.060,.062,.065,.066]
	var relief:=[-.016,-.003,.0,.003,.002,.002,.004,.002,-.009]
	for band in 3:
		for i in offsets.size():
			var u:float=band*.056+offsets[i]
			var x:=u-.074
			var radius:float=.119+.008*sin(PI*u/.18)-.012*band+relief[i]
			var base:float=.009-.021*band
			for j in 40:
				var arc:=TAU*j/40.
				var y:=base+radius*cos(arc)*(1.19 if cos(arc)>0. else .67)
				var z:=radius*sin(arc)*lerpf(.72,1.12,smoothstep(-.065,.01,x))
				st.set_color(colors[i].srgb_to_linear())
				st.add_vertex(Vector3(sign_x*x,y,z))
				if i==0:continue
				var k:=(band*offsets.size()+i)*40+j
				var next:=k-j+(j+1)%40
				for tri in [[k-40,k,next],[k-40,next,next-40]]:
					if sign_x<0.:tri.reverse()
					for idx in tri:st.add_index(idx)
	st.generate_normals()
	var layer:=MeshInstance3D.new()
	layer.mesh=st.commit()
	var finish:=StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo=true
	finish.metallic=.32
	finish.roughness=.69
	finish.cull_mode=BaseMaterial3D.CULL_DISABLED
	layer.material_override=finish
	actor._part("shoulder"+side,layer)
	sets[index].append(layer)

func _build(index:int) -> void:
	if index>=2:
		for side in ["_r","_l"]:_shoulder_liner(index,side)
	var tier:String=LOOKS[index]
	var cut:String="happy_"+tier if index<2 else "base_plate"
	_piece(index,"happy_body_eyes","body_eyes")
	if index==0:
		_piece(index,"happy_body_head","body_head",7)
		_piece(index,"happy_body_rings","body_rings")
		_piece(index,"happy_harness")
	else:
		_piece(index,"happy_"+tier+"_armor_head_hair","body_head",7)
		if index==1:_piece(index,"happy_leather_armor_head_braid","body_rings")
		_piece(index,"happy_"+tier+"_head_extras")
		_piece(index,"happy_"+tier+"_chest_extras")
	for part in ["body_shirt","body_torso","body_shorts"]:
		var finish:int={"body_shirt":[1,2,9],"body_torso":[7,6,7]}.get(part,[0,5,0])[mini(index,2)]
		_piece(index,cut+"_"+part,part,finish)
	if index==0:
		for side in ["_r","_l"]:_piece(index,"happy_body_foot"+side,"body_foot"+side,7)
		return
	_sources("armor_hide")
	if index>1:
		# The metal sabatons cover the instep. Use the fitted hide boot below.
		_piece(index,"leather_armor_feet_leather","armor_feet_leather",4)
		_sources("armor_"+tier)
		_sources("armor_"+tier+"_plate")
	for part:String in materials:
		if not part.begins_with("armor_"):continue
		var finish:=0
		if index==1 and part.ends_with("_leather"):
			finish={"head":3,"feet":4,"chest":2}[part.get_slice("_",1)]
		elif part.ends_with("_plate"):
			finish=13 if "gauntlet" in part else {"head":11,"chest":12}.get(part.get_slice("_",1),10)
		_piece(index,tier+"_"+part,part,finish)
