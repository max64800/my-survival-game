extends RefCounted
## All added plates are in body space. The limb pivots and the attack paints stay on the actor.
const SLATE = preload("res://assets/textures/kit/greystone_b.png")
const MOSS = preload("res://assets/textures/kit/bark_tree_moss.png")
const TONES = {"mossy":Vector3(.055,.101,.032),"ember":Vector3(.112,.026,.011),
	"frost":Vector3(.11,.28,.41),"spore":Vector3(.155,.037,.184)}
static var paints := {}
static var plates: ArrayMesh
static var lenses: ArrayMesh
static var amber: GradientTexture1D
const Maw = preload("res://src/art/beetle_maw.gd")
static var spines: ArrayMesh
static var hooks := {}
static var horn_material: ShaderMaterial
static var socket: StandardMaterial3D


static func pigment(texture: Texture2D, part: int, skin: String) -> ShaderMaterial:
	var key := [texture,part,skin]
	if paints.has(key): return paints[key]
	var m := ShaderMaterial.new()
	m.shader = preload("res://src/art/beetle_shell.gdshader")
	m.set_shader_parameter("slate",SLATE)
	m.set_shader_parameter("lichen",MOSS)
	m.set_shader_parameter("paint",texture)
	m.set_shader_parameter("part",part)
	m.set_shader_parameter("tone",TONES[skin])
	m.set_shader_parameter("tint",Vector3.ONE)
	m.set_shader_parameter("growth",1. if skin=="mossy" else (.36 if skin=="spore" else 0.))
	paints[key]=m
	return m


static func apply_to(actor: Node3D, creature: Node3D) -> void:
	var skin: String=actor.get_meta("look","mossy")
	var carapace:=creature.find_child("body",true,false) as MeshInstance3D
	if carapace: preload("res://src/art/brood.gd").fit(carapace,skin,false)
	if not plates: forge()
	# Hold per-instance shader copies until all child render instances are gone.
	var stone_paints: Array = creature.get_meta("stone_mats",[])
	for mi: MeshInstance3D in creature.find_children("*","MeshInstance3D",true,false):
		if not mi.mesh: continue
		if mi.name in ["mandible_l","mandible_r"]:
			attach(mi,"Hook",hooks[String(mi.name)],horn_material)
		for i in mi.mesh.get_surface_count():
			var m := mi.get_active_material(i) as StandardMaterial3D
			if not m: continue
			var id := m.resource_name
			if id.begins_with("eye") and mi.name=="body":
				# Use the original per-enemy material on the amber facets, so the
				# charge, flash and stun markers follow the same surface.
				m.albedo_texture=amber
				m.emission_texture=amber
				m.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
				m.albedo_color=Color("ffda91")
				m.emission=Color(1.,.52,.12)
				m.emission_energy_multiplier=.55
				m.roughness=.29
				m.cull_mode=BaseMaterial3D.CULL_DISABLED
				m.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL
				mi.set_surface_override_material(i,socket)
				attach(mi,"AmberEyes",lenses,m)
				attach(mi,"Spines",spines,horn_material)
				attach(mi,"Shale",plates,pigment(SLATE,4,skin))
				continue
			if not m.albedo_texture: continue
			if id.begins_with("stone"):
				var rock := pigment(m.albedo_texture,0,skin).duplicate() as ShaderMaterial
				var tint := m.albedo_color
				rock.set_shader_parameter("tint",Vector3(tint.r,tint.g,tint.b))
				stone_paints.append(rock)
				mi.set_surface_override_material(i,rock)
			elif id.begins_with("leg") or id.begins_with("face") or id.begins_with("bodychitin") or id.begins_with("belly"):
				mi.set_surface_override_material(i,pigment(m.albedo_texture,1,skin))
			elif id.begins_with("claw") or id.begins_with("tusk"):
				mi.set_surface_override_material(i,pigment(m.albedo_texture,3 if id.begins_with("tusk") else 2,skin))


static func attach(parent: Node3D, label: String, mesh: ArrayMesh, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name=label
	mi.mesh=mesh
	mi.set_surface_override_material(0,mat)
	mi.set_meta("forged",true)
	if label=="AmberEyes": mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func forge() -> void:
	spines=Maw.new().body()
	hooks={"mandible_l":Maw.new().hook(-1.),"mandible_r":Maw.new().hook(1.)}
	horn_material=ShaderMaterial.new()
	horn_material.shader=preload("res://src/art/beetle_maw.gdshader")
	horn_material.set_shader_parameter("mottling",SLATE)
	amber=GradientTexture1D.new()
	amber.width=64
	var g:=Gradient.new()
	g.offsets=PackedFloat32Array([0.,.28,.56,.86,1.])
	g.colors=PackedColorArray([Color("5b210b"),Color("ca4d0d"),Color("ff9327"),Color("ffcf55"),Color("fff4bc")])
	amber.gradient=g
	socket=StandardMaterial3D.new()
	socket.albedo_color=Color("211713")
	socket.roughness=.52
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.,1.]:
		# Angular shield over the eye and a smaller tapering cheek.
		scute(st,Vector3(side*.134,.626,.585),Vector3(side*.34,.18,1.),Vector3(side,.35,-.37),.132,.06,.041)
		scute(st,Vector3(side*.199,.504,.522),Vector3(side*.81,-.15,.61),Vector3(side*.67,.72,-.53),.103,.047,.033)
		# Swept shoulder flakes follow the shell edge above the articulating legs.
		# The front lip overlaps the rear root. Keep the amber back exposed.
		for j in 3:
			var center:=Vector3(side*[.463,.521,.558][j],.638+.012*j,.27-.215*j)
			var normal:=Vector3(side,.24,.37-.126*j)
			var along:=Vector3(side*.23,-.56,-1.)
			scute(st,center,normal,along,.177+.015*j,.121-.009*j,.071,false,true)
	scute(st,Vector3(0,.522,.583),Vector3(0,-.12,1),Vector3(0,-1,0),.094,.052,.033)
	st.index()
	plates=st.commit()
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.,1.]:
		var n:=Vector3(side*.33,-.23,.94).normalized()
		var c:=Vector3(side*.108,.565,.517)+n*.081
		scute(st,c,n,Vector3(side,.35,-.27),.048,.021,.014,true)
		scute(st,Vector3(side*.201,.561,.566),n,Vector3(side,.51,-.32),.016,.013,.011,true)
		scute(st,Vector3(side*.173,.519,.592),n,Vector3(side,.4,-.31),.015,.011,.009,true)
	st.index()
	lenses=st.commit()


# Three irregular rings form an inset root, a worn bevel and a pitched crown.
static func scute(st: SurfaceTool,c: Vector3,normal: Vector3,along: Vector3,w: float,h: float,d: float,lens := false,swept := false) -> void:
	var n:=normal.normalized()
	var v:=n.cross(along).normalized()
	if along.x<0: v=-v
	var u:=(along-n*along.dot(n)).normalized()
	var corners: Array[Vector2]=[Vector2(-1,.13),Vector2(-.68,-.76),Vector2(.18,-1),
		Vector2(.87,-.48),Vector2(1,.36),Vector2(.44,.91),Vector2(-.55,.75)]
	if swept:
		if v.y<0.: v=-v
		corners=[Vector2(-.89,.44),Vector2(-1.,-.31),Vector2(-.45,-.82),
			Vector2(.19,-.72),Vector2(.34,-.48),Vector2(.39,-.64),
			Vector2(1.18,-.37),Vector2(.61,.43),Vector2(.12,.96),Vector2(-.54,.86)]
	elif not lens:
		corners[0]=Vector2(-1.,-.29)
		corners[2]=Vector2(.14,-.72)
		corners[4]=Vector2(1.12,.48)
	var roundness:=.16 if lens else .06
	var rim: Array[Vector2]=[]
	for i in corners.size():
		if swept:
			rim.append(corners[i])
			continue
		rim.append(corners[i].lerp(corners[i-1],roundness))
		rim.append(corners[i].lerp(corners[(i+1)%corners.size()],roundness))
	for j in rim.size():
		var a:=rim[j]
		var b:=rim[(j+1)%rim.size()]
		var l:=u*a.x*w+v*a.y*h
		var r:=u*b.x*w+v*b.y*h
		var p:=c+l
		var q:=c+r
		var x:=c+l*.87+n*d*.65
		var y:=c+r*.87+n*d*.65
		var peak:=c+n*d+u*w*(.02 if swept else .11)
		tri(st,p,q,c+r*.9-n*d*1.52,n,.45,0.,lens,c,u,v,w,h)
		tri(st,p,c+r*.9-n*d*1.52,c+l*.9-n*d*1.52,n,.45,0.,lens,c,u,v,w,h)
		tri(st,p,x,y,n,.94,.29,lens,c,u,v,w,h)
		tri(st,p,y,q,n,.94,.29,lens,c,u,v,w,h)
		tri(st,x,peak,y,n,.86,.02,lens,c,u,v,w,h)


static func tri(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,outward: Vector3,value: float,
		wear: float,lens: bool,center: Vector3,u: Vector3,v: Vector3,w: float,h: float) -> void:
	var n:=(c-a).cross(b-a).normalized()
	var flip:=n.dot(outward)<0.
	if flip: n=-n
	for point: Vector3 in ([a,c,b] if flip else [a,b,c]):
		var offset:=point-center
		var x:=offset.dot(u)/w
		var y:=offset.dot(v)/h
		var smooth_normal:=(outward+u*x*.61+v*y*.88).normalized()
		st.set_normal(n.lerp(smooth_normal,.62 if lens else .31).normalized())
		st.set_color(Color(value,value,value,wear))
		var gem:=clampf(.97-.54*Vector2(x,y).length()+.29*y-.12*x,0.,1.)
		st.set_uv(Vector2(gem,.5) if lens else Vector2(x,y)*.4+Vector2(.5,.5))
		st.add_vertex(point)
