extends RefCounted
## The silhouette is built in the forged snail's +Z space. All additions
## inherit their parent's retreat, with no extra collision or attack nodes.
const STONE=preload("res://assets/textures/kit/greystone_b.png")
const MOSS=preload("res://assets/textures/kit/bark_tree_moss.png")
const PALETTES={
	"mossy":[Vector3(.065,.092,.043),Vector3(.182,.263,.045)],
	"frost":[Vector3(.143,.325,.462),Vector3(.213,.49,.56)],
	"ember":[Vector3(.135,.04,.021),Vector3(.397,.071,.009)],
	"spore":[Vector3(.152,.049,.20),Vector3(.333,.077,.19)]}
static var paints:Dictionary={}
static var shapes:Dictionary={}
const DARK=Color(.023,.023,.026)
const GREY=Color(.105,.107,.108)
const EDGE=Color(.253,.223,.174)
var tool:=SurfaceTool.new()

static func coat(tex:Texture2D,part:int,skin:String) -> ShaderMaterial:
	var key:=[tex,part,skin]
	if not paints.has(key):
		var m:=ShaderMaterial.new()
		m.shader=preload("res://src/art/snail.gdshader")
		m.set_shader_parameter("paint",tex)
		m.set_shader_parameter("slate",STONE)
		m.set_shader_parameter("lichen",MOSS)
		m.set_shader_parameter("stone",PALETTES[skin][0])
		m.set_shader_parameter("herb",PALETTES[skin][1])
		m.set_shader_parameter("part",part)
		paints[key]=m
	return paints[key]

static func add_detail(parent:MeshInstance3D,label:String,skin:String,part:int) -> MeshInstance3D:
	var child:=MeshInstance3D.new()
	child.name=label
	if not shapes.has(label): shapes[label]=new().build(label)
	child.mesh=shapes[label]
	child.set_surface_override_material(0,coat(STONE,part,skin))
	child.set_meta("snail_detail",true)
	child.set_meta("forged",true)
	parent.add_child(child)
	return child

static func apply_to(actor:Node3D,rig:Node3D) -> void:
	var skin:String=actor.get_meta("look","mossy")
	var carapace:=rig.find_child("body",true,false) as MeshInstance3D
	if carapace: preload("res://src/art/brood.gd").fit(carapace,skin,true)
	for piece:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
		for i in piece.mesh.get_surface_count():
			var m:=piece.get_active_material(i) as StandardMaterial3D
			if not m: continue
			var id:=m.resource_name
			if id.begins_with("eye"):
				m.albedo_color=Color("ce8e38")
				m.emission=Color("e38b24")
				if m.albedo_texture: m.emission_texture=m.albedo_texture
				continue
			var part:=-1
			if id.begins_with("stone"):
				part=0
				var tint:=m.albedo_color
				piece.set_instance_shader_parameter("shell_tint",Vector3(tint.r,tint.g,tint.b))
			elif id.begins_with("skin") or id.begins_with("stalk"): part=1
			elif id.begins_with("foot"): part=2
			elif id.begins_with("moustache"): part=3
			elif id.begins_with("moss"): part=4
			if part>=0: piece.set_surface_override_material(i,coat(m.albedo_texture if m.albedo_texture else STONE,part,skin))
		if piece.name=="soft_body":
			actor.set_meta("snail_fringe",add_detail(piece,"Lichen",skin,6))
		if piece.name.begins_with("stalktip"):
			add_detail(piece,"Hood_"+String(piece.name).right(1),skin,5)

func tri(a:Vector3,b:Vector3,c:Vector3,tone:Color) -> void:
	var normal:=(b-a).cross(c-a).normalized()
	for p:Vector3 in [a,c,b]:
		tool.set_normal(normal)
		tool.set_color(tone)
		tool.set_uv(Vector2(p.x,p.y))
		tool.add_vertex(p)

# Cut the outer face back to leave a chipped bevel around each block.
func shield(center:Vector3,out:Vector3,w:float,h:float,depth:float,angle:float) -> void:
	var x:=Vector3.UP.cross(out).normalized().rotated(out,angle)
	var y:=out.cross(x)
	var rim:=[Vector2(-.91,.23),Vector2(-.52,-.61),Vector2(.16,-1.),Vector2(.89,-.39),
		Vector2(1.,.27),Vector2(.46,.79),Vector2(-.37,.91),Vector2(-1.,.56)]
	for i in rim.size():
		var p:Vector2=rim[i]
		var q:Vector2=rim[(i+1)%rim.size()]
		var a:=x*w*p.x+y*h*p.y
		var b:=x*w*q.x+y*h*q.y
		var front:=center+out*depth
		var u:=front+a*.78
		var v:=front+b*.78
		var light:=EDGE if a.y>0. else GREY
		tri(front+out*depth*.21,u,v,GREY.lerp(EDGE,.17+.16*sin(i*2.1)))
		tri(center+a,center+b,u,light)
		tri(u,center+b,v,light)
		tri(center+a-out*depth,center+b-out*depth,center+a,DARK)
		tri(center+a,center+b-out*depth,center+b,DARK)

# A broad centre part and swept overlapping locks. Each starts inside
# the muzzle and follows its own arc to the turned-up tip.
func whisker(side:float,layer:int) -> void:
	var previous:Array=[]
	var previous_normals:Array=[]
	var previous_color:=Color.WHITE
	for j in 21:
		var u:=float(j)/20.
		var arch:=sin(PI*u)
		var tip:=smoothstep(.68,1.,u)
		var x:=.024+.321*u-.017*tip
		var y:=.041+.024*sin(u*TAU)-.062*smoothstep(.12,.66,u)+.087*tip+.008*side*u
		var z:=.731+.052*arch-.066*u*u
		var radius:=(.06+.034*sin(u*PI))*(1.-pow(u,2.55))+.001
		var tone:=.52+.18*u
		if layer==1:
			# Upper curl folds into the centre of the moustache.
			x-=.026*arch
			y+=.029*arch+.017
			z+=.038+.009*arch
			radius*=.59
			tone+=.14
		elif layer==2:
			# A shorter lower lobe tucks up beneath the main sweep.
			x*=.84
			y-=.021+.037*arch+.041*tip
			z+=.027+.017*arch
			radius*=.56
			tone-=.07
		elif layer==3:
			x*=.93
			y-=.004+.012*arch
			z+=.057+.019*arch
			radius*=.31
			tone+=.05
		var pos:=Vector3(side*x,y,z)
		var direction:=Vector3(side,.36*cos(u*TAU)-.46*arch+.79*tip,.18-u*.35).normalized()
		var up:=Vector3.BACK.cross(direction).normalized()*side
		var forward:=direction.cross(up)*side
		var color:=Color(tone,.3+.47*u,.04*layer)
		var ring:Array=[]
		var normals:Array=[]
		for i in 10:
			var a:=TAU*i/10.
			var normal:=up*cos(a)+forward*sin(a)
			ring.append(pos+normal*radius)
			normals.append(normal)
		if j>0:
			for i in 10:
				var k:=(i+1)%10
				var order:=[i,k,i+10,i+10,k,k+10]
				if side>0.: order.reverse()
				for index:int in order:
					var back:=index<10
					var q:=index%10
					tool.set_normal(previous_normals[q] if back else normals[q])
					tool.set_color(previous_color if back else color)
					tool.set_uv(Vector2((j-1 if back else j)/20.,float(q)/10.))
					tool.add_vertex(previous[q] if back else ring[q])
		previous=ring
		previous_normals=normals
		previous_color=color

func build(label:String) -> ArrayMesh:
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	if label=="Lichen":
		for side:float in [-1.,1.]:
			for layer in 4: whisker(side,layer)
	else:
		var s:float=-1. if label=="Hood_l" else 1.
		shield(Vector3(.052*s,.159,.066),Vector3(s*.13,.51,.85).normalized(),.101,.059,.038,s*.38)
		shield(Vector3(.099*s,.134,.051),Vector3(s*.81,.25,.47).normalized(),.061,.067,.035,s*.16)
	tool.index()
	return tool.commit()
