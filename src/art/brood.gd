extends RefCounted
# Anchors are sampled once from the baked shell, keeping each growth embedded.
static var cache:Dictionary={}
var st:=SurfaceTool.new()

static func fit(body:MeshInstance3D,skin:String,snail:bool) -> void:
	var key:=skin+str(snail)
	if not cache.has(key):
		for i in body.mesh.get_surface_count():
			var m:=body.mesh.surface_get_material(i)
			if m and m.resource_name.begins_with("stone"):
				cache[key]=new().forge(body.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX],skin,snail)
				break
	if not cache.has(key): return
	var growth:=MeshInstance3D.new()
	growth.name="Crown"
	growth.mesh=cache[key]
	growth.set_meta("forged",true)
	body.add_child(growth)

func section(a:Vector3,b:Vector3,r:float,s:float,ca:Color,cb:Color) -> void:
	for i in 7:
		var u:=Vector3(cos(i*TAU/7.),0,sin(i*TAU/7.))
		var v:=Vector3(cos((i+1)*TAU/7.),0,sin((i+1)*TAU/7.))
		for j in [0,1,2,2,1,3]:
			var edge:=u if j%2==0 else v
			st.set_color((ca if j<2 else cb)*(.88+.12*cos(i*2.)))
			st.add_vertex(a+edge*r if j<2 else b+edge*s)

func forge(points:PackedVector3Array,skin:String,snail:bool) -> ArrayMesh:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side:float in [-1.,1.]:
		for i in 3:
			var goal:=Vector3(side*(.245 if snail else .32),0,(.10 if snail else .24)-i*.21)
			var high:=-INF
			var root:=Vector3.ZERO
			for p in points:
				var score:=p.y-3.*Vector2(p.x-goal.x,p.z-goal.z).length()
				if score>high:
					high=score
					root=p
			var a:=root-Vector3.UP*.068
			var h:=.13+.05*sin(i*2.+side)
			var b:=root+Vector3(side*.065,h,-.07)
			match skin:
				"frost":
					section(a,b,.087,.051,Color("203b65"),Color("61bedb"))
					section(b,b+Vector3(side*.048,.103,-.05),.051,0.,Color("61bedb"),Color("e8ffff"))
				"spore":
					b.y-=.028
					section(a,b,.033,.023,Color("583655"),Color("ebada4"))
					section(b,b+Vector3.UP*.024,.018,.103,Color("ffe5ba"),Color("ff995c"))
					section(b+Vector3.UP*.024,b+Vector3.UP*.068,.103,.067,Color("852454"),Color("de5083"))
					section(b+Vector3.UP*.068,b+Vector3.UP*.083,.067,0.,Color("de5083"),Color("ff9c91"))
				"ember":
					b+=Vector3(side*.04,-.042,-.09)
					section(a,b,.103,.063,Color("211b23"),Color("4b2523"))
					section(b,b+Vector3.UP*.024,.063,.055,Color("e14714"),Color("ffc74e"))
					section(b+Vector3.UP*.024,b+Vector3(side*.032,.107,-.084),.055,0.,Color("512b1f"),Color("1e1419"))
				_:
					for j in 4:
						var apex:=root+Vector3(side*(.08+.03*j),.07+.048*sin(i+j),.11-j*.07)
						section(a,apex,.057,.039,Color("25301a"),Color("69822e"))
						section(apex,apex+Vector3(.067*side,.035,-.013),.039,0.,Color("69822e"),Color("bcba4e"))
	st.generate_normals()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.48 if skin=="frost" else .83
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	return st.commit()
