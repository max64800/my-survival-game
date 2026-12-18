extends RefCounted

static var paints:Dictionary={}
static var mantles:Dictionary={}
const FINISH={"fur":0,"ears":1,"earin":2,"membrane":3,"cloak":3,"tailskin":3,"bones":4,"foldbone":4,"feet":4,"snout":5,"claws":6,"wingclaws":6}

static func apply_to(actor:Node3D,rig:Node3D) -> void:
	var body:=rig.find_child("body",true,false) as MeshInstance3D
	if not body: return
	var skin:String=actor.get_meta("look","mossy")
	var family:int=["mossy","ember","frost","spore"].find(skin)
	for mi:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		for i in mi.mesh.get_surface_count():
			var old:=mi.get_active_material(i) as StandardMaterial3D
			if not old: continue
			var id:=old.resource_name.get_slice("_",0)
			if id=="eye" or old in actor.get_meta("eye_mats",[]):
				# The eye paint belongs to this instance. Keep the combat flash.
				old.albedo_color=Color("995520")
				old.emission=Color("ff7414")
				continue
			if not FINISH.has(id): continue
			var key:=[old,family]
			if not paints.has(key):
				if old.albedo_texture:
					var mat:=ShaderMaterial.new()
					mat.shader=preload("res://src/art/bat.gdshader")
					mat.set_shader_parameter("part",FINISH[id])
					mat.set_shader_parameter("brood",family)
					mat.set_shader_parameter("paint",old.albedo_texture)
					paints[key]=mat
				else:
					var lid:=old.duplicate() as StandardMaterial3D
					lid.albedo_color=Color("452921")
					paints[key]=lid
			mi.set_surface_override_material(i,paints[key])
	if not mantles.has(skin): mantles[skin]=make_mantle(family)
	var ruff:=MeshInstance3D.new()
	ruff.name="Mantle"
	ruff.mesh=mantles[skin]
	body.add_child(ruff)
	actor.set_meta("bat_ruff",ruff)

# Two tapered sections per lock, with the broad roots buried in the chest.
static func lock(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,width:float,tint:Color) -> void:
	var side:=(c-a).normalized().cross(Vector3.FORWARD).normalized()*width
	var depth:=Vector3.BACK*width*.62
	var root:=[a-side,a+depth,a+side,a-depth]
	var bend:=[b-side*.71,b+depth*.71,b+side*.71,b-depth*.71]
	for k in 4:
		var j:=(k+1)%4
		for p:Vector3 in [root[k],root[j],bend[k],bend[k],root[j],bend[j],bend[k],bend[j],c]:
			st.set_color(tint*(.46 if p in root else (1.28 if p==c else 1.)))
			st.add_vertex(p)

static func make_mantle(family:int) -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var accent:Color=[Color("b2a14b"),Color("eb5921"),Color("a8e2f4"),Color("df70a7")][family]
	var root:Color=[Color("454227"),Color("512022"),Color("344661"),Color("542349")][family]
	for s:float in [-1.,1.]:
		for i in 9:
			var t:=i/8.
			var a:=Vector3(s*(.006+.078*t),.62+.09*t,.125+.065*sin(t*PI))
			var b:=a+Vector3(s*(.008+.041*t),-.056,.021)
			var c:=b+Vector3(s*(.008+.041*t),-.076+.049*t+.013*sin(i*4.),-.026)
			lock(st,a,b,c,.025,root.lerp(accent,t*.92))
		for i in 5:
			var a:=Vector3(s*.062,.63+i*.021,.207)
			lock(st,a,a+Vector3(s*.039,-.021,.003),a+Vector3(s*(.073+.012*sin(i*2.)),-.071+.012*i,-.019),.019,accent.darkened(.21))
		lock(st,Vector3(s*.011,.708,.264),Vector3(s*.054,.733,.252),Vector3(s*.116,.773,.212),.018,Color("502822"))
	st.generate_normals()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.91
	st.set_material(mat)
	return st.commit()
