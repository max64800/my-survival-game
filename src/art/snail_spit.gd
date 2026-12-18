extends MultiMeshInstance3D
## One time-sampled visual shared by the game and the scrubbable viewer.
## Damage and shield checks stay in combat code.
const FLIGHT:=.22
const END:=.68
static var sphere:SphereMesh
var travel:=Vector3.ZERO
var surface_normal:=Vector3.ZERO

func _init() -> void:
	if not sphere:
		sphere=SphereMesh.new()
		sphere.radius=1.
		sphere.height=2.
		sphere.radial_segments=12
		sphere.rings=6
		var wet:=StandardMaterial3D.new()
		wet.vertex_color_use_as_albedo=true
		wet.albedo_color=Color(.52,.65,.14)
		wet.roughness=.17
		wet.emission_enabled=true
		wet.emission=Color(.29,.39,.03)
		wet.emission_energy_multiplier=.34
		sphere.material=wet
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_colors=true
	multimesh.mesh=sphere
	multimesh.instance_count=16
	for i in 16:
		multimesh.set_instance_color(i,Color.WHITE.lerp(Color(.67,.83,.4),.3+.3*sin(i*4.)))
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible=false

func launch(parent:Node3D,start:Vector3,finish:Vector3) -> void:
	parent.add_child(self)
	global_position=start
	travel=global_basis.inverse()*(finish-start)
	sample(0.)
	var tween:=create_tween()
	tween.tween_method(sample,0.,END,END)
	tween.tween_callback(queue_free)

func arc(k:float) -> Vector3:
	return travel*k+Vector3.UP*sin(k*PI)*.25

func drop(index:int,pos:Vector3,r:float,velocity:Vector3,stretch:float) -> void:
	var basis:=Basis.IDENTITY
	if velocity.length_squared()>.0001:
		basis=Basis(Quaternion(Vector3.BACK,velocity.normalized()))
	multimesh.set_instance_transform(index,Transform3D(basis*Basis.from_scale(Vector3(r,r,r*stretch)),pos))

func sample(t:float) -> void:
	visible=t>=0. and t<END
	if not visible: return
	if t<FLIGHT:
		var k:=t/FLIGHT
		var count:=mini(8,1+int(k*35.))
		multimesh.visible_instance_count=count
		for i in count:
			var u:=k-.028*i
			var pos:=arc(u)+Vector3.UP*(.008*i*sin(i*5.))
			drop(i,pos,.07 if i==0 else .039/(1.+.35*i),travel+Vector3.UP*cos(u*PI)*.25*PI,1.28 if i==0 else 1.65)
	else:
		var dt:=t-FLIGHT
		var normal:=surface_normal if not surface_normal.is_zero_approx() else -travel.normalized()
		var right:=normal.cross(Vector3.UP).normalized()
		if right.length_squared()<.01: right=Vector3.RIGHT
		var up:=right.cross(normal)
		var fade:=1.-smoothstep(.19,END-FLIGHT,dt)
		multimesh.visible_instance_count=16
		drop(0,travel,(.06+.12*smoothstep(0.,.07,dt))*fade,normal,.19)
		for i in range(1,16):
			var a:=i*2.4
			var v:=(right*cos(a)+up*sin(a))*(.72+.86*absf(sin(i*7.)))+normal*(.45+.24*cos(i*5.))
			var p:=travel+v*dt+Vector3.DOWN*4.9*dt*dt
			drop(i,p,(.015+.02*absf(cos(i*3.6)))*fade,v+Vector3.DOWN*9.8*dt,1.57)
