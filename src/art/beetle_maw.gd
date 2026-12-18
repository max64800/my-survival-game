extends RefCounted
## Local body coordinates, facing +Z. One shared body surface and two
## articulated hooks on the original mandible pivots.
const ROOT := Color(.094,.039,.019,.65)
const BONE := Color(.48,.315,.156,.69)
const TIP := Color(.76,.615,.382,.59)
const HIDE := Color(.025,.016,.021,.52)
const FLINT := Color(.076,.068,.061,.72)
var st := SurfaceTool.new()
var side := 1.

func point(x: float,y: float,z: float) -> Vector3:
	return Vector3(x*side,y,z)


# Parallel transport keeps the facets running along sharply curved horns.
func sweep(path: Array, radii: Array, colours: Array, flatten := 1., axis := Vector3.BACK, count := 7) -> void:
	var prev := []
	var up := axis
	var length := 0.
	for i in path.size():
		var center: Vector3=path[i]
		var t: Vector3=(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
		if absf(up.dot(t))>.985: up=Vector3.UP if absf(t.y)<.8 else Vector3.RIGHT
		var x:=t.cross(up).normalized()
		up=x.cross(t).normalized()
		if i: length+=center.distance_to(path[i-1])
		var ring := []
		for j in count+1:
			var a:=TAU*j/count
			var d:=x*cos(a)+up*sin(a)*flatten
			var n:=(x*cos(a)*flatten+up*sin(a)).normalized()
			ring.append([center+d*float(radii[i]),n,colours[i],Vector2(float(j)/count,length)])
		if i:
			for j in count:
				for v in [prev[j],prev[j+1],ring[j],ring[j],prev[j+1],ring[j+1]]:
					st.set_normal(v[1])
					st.set_color(v[2])
					st.set_uv(v[3])
					st.add_vertex(v[0])
		prev=ring


func body() -> ArrayMesh:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s:float in [-1.,1.]:
		side=s
		# Unequal swept spines break the dome without crowding the amber gland.
		for i in 4:
			var z:=.312-.194*i
			var x:=.322+.039*i
			var height:float=[.216,.314,.232,.147][i]*(1.+s*.085*cos(i*2.))
			var y:=.817-.014*i
			sweep([point(x-.035,y-.163,z+.017),point(x,y-.026,z),point(x+.057,y+.054,z-.041),
				point(x+.121,y+height*.74,z-.125),point(x+.141,y+height,z-.204-.031*sin(i*3.+s))],
				[.121,.107,.077,.035,.001],[HIDE,FLINT,ROOT,BONE,TIP],.67)
			sweep([point(x+.022,y-.1,z+.075),point(x+.072,y-.016,z+.044),point(x+.124,y+.056,z-.025)],
				[.056,.041,.002],[HIDE,ROOT,BONE],.64)
	st.index()
	return st.commit()


func hook(sign_x:float) -> ArrayMesh:
	side=sign_x
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A single lower cutting edge follows the original jaw to its tip.
	sweep([point(0,0,0),point(.047,-.017,.046),point(.068,-.042,.112),
		point(.057,-.061,.179),point(.017,-.085,.217),point(-.022,-.087,.229),point(-.045,-.079,.243)],
		[.047,.052,.046,.037,.023,.012,.001],[HIDE,FLINT,ROOT,BONE,BONE,TIP,TIP],.84,Vector3.UP)
	st.index()
	return st.commit()
