extends RefCounted
## Refine the original skinned triangles in bind space. Every new vertex
## interpolates weights and UVs. Paint coordinates survive the skin transform.
const FINISH=preload("res://src/art/crypt_finish.gdshader")
static var cache:={}

static func refine(part:MeshInstance3D,id:String,rows:Array) -> void:
	var mesh:=part.mesh
	var piece:=String(part.name).to_lower()
	if "beard" in piece or "eyes" in piece or not part.skin:return
	# The guards share the Foreman's source model but keep the cloth patch.
	var strip:=piece=="skeleton_body" and id in ["lost_miner","tunnel_rat","foreman","bell_ringer"]
	var key:=[mesh,id if strip or id=="slag_thrower" else "shared"]
	if not cache.has(key):
		var out:=ArrayMesh.new()
		var patch:=AABB()
		if strip:
			for k in mesh.get_surface_count():
				if "patch_cloth" in mesh.surface_get_material(k).resource_name:
					var pts:PackedVector3Array=mesh.surface_get_arrays(k)[0]
					patch=AABB(pts[0],Vector3.ZERO)
					for pt in pts:patch=patch.expand(pt)
					patch=patch.grow(.016)
		for i in mesh.get_surface_count():
			var mat:=mesh.surface_get_material(i)
			var label:=mat.resource_name.to_lower()
			var a:=mesh.surface_get_arrays(i)
			var v:PackedVector3Array=a[0]
			if id=="slag_thrower" and piece=="belt":
				# Bring the off-center strap in around the waist, keeping buckle depth.
				for j in v.size():
					var p:=v[j]
					p.x*=.77 if p.x<0. else 1.01
					p.z=.022+(p.z-.022)*(.59 if p.z<.022 else .94)
					v[j]=p
				a[0]=v
			if id=="slag_thrower" and piece=="apron":
				var weights:PackedFloat32Array=a[11]
				for j in v.size():
					var p:=v[j]
					var fall:=clampf((.672-p.y)/.59,0.,1.)
					var u:=p.x/(.227+.034*fall)
					p.x=u*(.133+.085*fall)
					p.y+=.155*fall
					p.z=.19+.075*fall-.099*u*u+.012*sin(9.*u)*fall
					v[j]=p
					for k in 4:
						var off:=4*j+k
						weights[off]=weights[off]*.23+(.77 if part.skin.get_bind_name(a[10][off])==&"hips" and weights[off]>0. else 0.)
				a[0]=v
				a[11]=weights
			# The original cloak and skirt share one material. Only the cloak
			# follows the chest. Keep the waist, legs and front buckle intact.
			if strip and a[12]!=null:
				var keep:=PackedInt32Array()
				var metal:bool="iron" in label or "rust" in label or "brass" in label
				for t in range(0,a[12].size(),3):
					var j:int=a[12][t]
					var joint:=String(part.skin.get_bind_name(a[10][4*j]))
					if joint=="chest" and ("wool" in label or "patch_cloth" in label):continue
					if "strap" in label and patch.has_point(v[j]):continue
					if metal and id=="foreman" and (joint.begins_with("upperarm") or (joint=="chest" and absf(v[j].x)>.155)):continue
					keep.append_array(a[12].slice(t,t+3))
				# Preserve original surface indices for the A/B material overrides.
				if keep.is_empty():keep=PackedInt32Array([0,0,0])
				a[12]=keep
			if "wool" in label and piece=="skeleton_body" and id in ["lost_miner","tunnel_rat"]:
				for j in v.size():
					var p:=v[j]
					var w:=1.-smoothstep(.25,.591,p.y)
					p.x*=1.+.19*w
					p.z*=1.+.3*w
					p.y-=.025*w
					v[j]=p
				a[0]=v
			if piece.begins_with("skeleton_") and piece!="skeleton_body" and v.size()<1600 and not "socket" in label:
				a=_round(a,.68 if "bone" in label or "robe" in label else .39)
				v=a[0]
			var bounds:=AABB(v[0],Vector3.ZERO)
			for p in v:bounds=bounds.expand(p)
			var size:=bounds.size.max(Vector3.ONE*.001)
			var rest:=PackedColorArray()
			for p in v:
				var r:Vector3=(p-bounds.position)/size
				rest.append(Color(r.x,r.y,r.z))
			a[Mesh.ARRAY_COLOR]=rest
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			out.surface_set_material(i,mat)
			out.set_meta("box"+str(i),AABB(bounds.position,size))
		cache[key]=out
	var polished:ArrayMesh=cache[key]
	var originals:=[]
	var paints:=[]
	for i in mesh.get_surface_count():
		originals.append(part.get_surface_override_material(i))
		var mat:=mesh.surface_get_material(i) as StandardMaterial3D
		var label:=mesh.surface_get_material(i).resource_name.to_lower()
		if not mat or mat.emission_enabled or "glow" in label or "socket" in label or "lamp" in label:
			paints.append(originals.back())
			continue
		var f:=ShaderMaterial.new()
		f.shader=FINISH
		var cat:=0
		if "bone" in label or "skull" in label:cat=1
		elif "iron" in label or "bronze" in label or "brass" in label or "steel" in label:cat=2
		elif "wool" in label or "robe" in label or "cloth" in label:cat=3
		elif "leather" in label or "strap" in label:cat=4
		var detail:=0
		if piece=="apron":detail=1
		elif "hood" in piece:detail=2
		elif cat==3 and piece.ends_with("_body") and piece!="skeleton_body":detail=3
		elif piece=="helmet" and cat==2 and id in ["forge_guard","bell_ringer","rune_elder","master_of_works","forge_foreman"]:detail=4
		var box:AABB=polished.get_meta("box"+str(i))
		f.set_shader_parameter("lower",box.position)
		f.set_shader_parameter("span",box.size)
		f.set_shader_parameter("family",cat)
		f.set_shader_parameter("detail",detail)
		f.set_shader_parameter("painted",mat.albedo_texture)
		f.set_shader_parameter("dye",mat.albedo_color)
		f.set_shader_parameter("trim",Color("e9bd70" if id in ["bell_ringer","rune_caller","rune_elder"] else "ce904c"))
		paints.append(f)
	rows.append([part,mesh,polished,originals,paints])
	apply_look(rows.back(),true)

static func apply_look(row:Array,on:bool) -> void:
	var part:MeshInstance3D=row[0]
	part.mesh=row[2 if on else 1]
	var mats:Array=row[4 if on else 3]
	for i in mats.size():part.set_surface_override_material(i,mats[i])

static func _round(a:Array,strength:float) -> Array:
	var v:PackedVector3Array=a[0]
	var normals:PackedVector3Array=a[1]
	var uv:PackedVector2Array=a[4]
	var bones:PackedInt32Array=a[10]
	var weights:PackedFloat32Array=a[11]
	var idx:PackedInt32Array=a[12]
	if idx.is_empty() or bones.size()!=v.size()*4 or uv.size()!=v.size():return a
	var smooth:={}
	for i in v.size():
		var key:=v[i].snapped(Vector3.ONE*.00005)
		smooth[key]=smooth.get(key,Vector3.ZERO)+normals[i]
	for i in v.size():
		var n:Vector3=smooth[v[i].snapped(Vector3.ONE*.00005)]
		if n.length_squared()>.001 and n.dot(normals[i])>0.:
			normals[i]=normals[i].lerp(n.normalized(),strength).normalized()
	var faces:=PackedInt32Array()
	var mids:={}
	for t in range(0,idx.size(),3):
		var corners:=[idx[t],idx[t+1],idx[t+2]]
		for k in 3:
			var i:int=corners[k]
			var j:int=corners[(k+1)%3]
			var key:=Vector2i(mini(i,j),maxi(i,j))
			if not mids.has(key):
				mids[key]=v.size()
				var edge:=v[j]-v[i]
				var curve:=(normals[j]*edge.dot(normals[j])-normals[i]*edge.dot(normals[i]))*.19*strength
				v.append((v[i]+v[j])*.5+curve.limit_length(.005))
				normals.append((normals[i]+normals[j]).normalized())
				uv.append((uv[i]+uv[j])*.5)
				var influence:={}
				for vert in [i,j]:
					for l in range(vert*4,vert*4+4):
						if weights[l]>0.:influence[bones[l]]=influence.get(bones[l],0.)+weights[l]
				var keys:=influence.keys()
				keys.sort_custom(func(x,y):return influence[x]>influence[y])
				var total:=0.
				for b in keys.slice(0,4):total+=influence[b]
				for b in 4:
					bones.append(keys[b] if b<keys.size() else 0)
					weights.append(influence[keys[b]]/total if b<keys.size() else 0.)
			corners.append(mids[key])
		for c in [0,3,5,3,1,4,5,4,2,3,4,5]:faces.append(corners[c])
	var out:=[]
	out.resize(Mesh.ARRAY_MAX)
	out[0]=v;out[1]=normals;out[4]=uv;out[10]=bones;out[11]=weights;out[12]=faces
	return out
