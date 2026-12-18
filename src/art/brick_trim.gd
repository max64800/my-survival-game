extends RefCounted
## Profile sweeps for stone hood moulds and the bronze door surround.
var tool := preload("res://src/art/timber_trim.gd").new()

func band(y: float, radius: float, width: float, count: int, door: bool, side: float) -> void:
	var base := .012 if door else .104
	var face := .039 if door else .15
	var bevel := .009 if door else .014
	var start := -1.16 if door else .05
	var sweep := PI - 2.*start
	for i in count:
		var key := not door and i == count/2
		var r := radius - (.058 if key else 0.)
		var outer := radius + width + (.058 if key else 0.)
		var section := [Vector2(r,base),Vector2(r,face-bevel),Vector2(r+bevel,face),
			Vector2(outer-bevel,face),Vector2(outer,face-bevel),Vector2(outer,base)]
		var ends := [[],[]]
		for end in 2:
			var a := start + sweep*(i+end)/count
			for p: Vector2 in section:
				var cut := 0. if door else (1. if end==0 else -1.)*(.004 if p.y<face else .012)
				var height := y+sin(a+cut)*p.x
				if door and (i+end==0 or i+end==count): height = .01
				ends[end].append(Vector3(side*cos(a+cut)*p.x,height,side*p.y))
		for j in 5:
			var quad := [ends[0][j],ends[0][j+1],ends[1][j+1],ends[1][j]]
			var normal: Vector3 = (quad[1]-quad[0]).cross(quad[2]-quad[0]).normalized()
			for k in [0,2,1,0,3,2]:
				var v: Vector3 = quad[k]
				tool.st.set_normal(normal)
				tool.st.set_uv(Vector2(v.x,v.y)*1.6)
				tool.st.add_vertex(v)
		if door: continue
		for end in 2:
			var pts: Array = ends[end]
			var n: Vector3 = (pts[1]-pts[0]).cross(pts[2]-pts[0]).normalized()
			for j in range(1,5):
				for k in [0,j,j+1] if end==0 else [0,j+1,j]:
					tool.st.set_normal(-n if end==0 else n)
					tool.st.set_uv(section[k]*2.)
					tool.st.add_vertex(pts[k])


func build(id: String, mesh: ArrayMesh, paint: Material) -> void:
	tool.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if id == "door":
		band(.70,.692,.066,32,true,1.)
		# A folded diamond escutcheon between the existing straps.
		var diamond := [Vector3(0,.905,.032),Vector3(.139,.713,.032),Vector3(0,.521,.032),Vector3(-.139,.713,.032)]
		for i in 4:
			tool.timber(diamond[i],diamond[(i+1)%4],.037,.033)
	else:
		var h := 1. if id=="half_wall" else 2.
		var w := .5 if id=="wall_narrow" else 1.
		tool.timber(Vector3(-w,h-.023,0),Vector3(w,h-.023,0),.046,.30)
		tool.timber(Vector3(-w,h-.181,0),Vector3(w,h-.181,0),.035,.297)
		for side in [-1.,1.]:
			if id=="doorway": band(.7,.863,.084,15,false,side)
			if id=="window_wall":
				band(.92,.605,.102,11,false,side)
				tool.timber(Vector3(-.687,.528,side*.124),Vector3(.687,.528,side*.124),.092,.052)
				for x in [-.568,.568]:
					tool.timber(Vector3(x,.39,side*.124),Vector3(x,.514,side*.124),.119,.05)
	tool.st.index()
	tool.st.set_material(paint)
	tool.st.commit(mesh)
