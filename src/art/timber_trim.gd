extends RefCounted
## A single cached trim surface. All coordinates are relative to the original snap origin.
var st := SurfaceTool.new()
var offset := 0.0

# Octagonal section with broad hewn faces and narrow facets catching the light.
func timber(a: Vector3, b: Vector3, width: float, depth: float, front := Vector3.BACK, miter := false) -> void:
	var axis := (b-a).normalized()
	var across := front.cross(axis).normalized()
	var w := width * 0.5
	var h := depth * 0.5
	var c := minf(w * .27, h * .47)
	var ring := [Vector2(-w+c,-h),Vector2(w-c,-h),Vector2(w,-h+c),Vector2(w,h-c),
		Vector2(w-c,h),Vector2(-w+c,h),Vector2(-w,h-c),Vector2(-w,-h+c)]
	var ends := [[],[]]
	for point: Vector2 in ring:
		var delta := across*point.x + front*point.y
		# Cut the two ends of a knee against the post and the underside of the cap.
		ends[0].append(a+delta-axis*delta.x/axis.x if miter else a+delta)
		ends[1].append(b+delta-axis*delta.y/axis.y if miter else b+delta)

	for i in 8:
		var j := (i+1)%8
		var normal: Vector3 = (ends[0][j]-ends[0][i]).cross(axis).normalized()
		var u := across if absf(normal.dot(front)) > .6 else front
		var extent := width if u == across else depth
		var corners := [ends[0][i],ends[0][j],ends[1][j],ends[1][i]]
		for k in [0,2,1,0,3,2]:
			var v: Vector3 = corners[k]
			st.set_normal(normal)
			st.set_uv(Vector2(.5+.91*(v-a).dot(u)/extent,offset+(v-a).dot(axis)*1.1))
			st.add_vertex(v)
	for side in 2:
		for i in range(1,7):
			for k in ([0,i,i+1] if side==0 else [0,i+1,i]):
				var cap := -axis if side==0 else axis
				if miter:
					cap = Vector3(-signf(axis.x),0,0) if side==0 else Vector3(0,signf(axis.y),0)
				st.set_normal(cap)
				st.set_uv(Vector2(.5,.5)+ring[k]/maxf(width,depth)*.85)
				st.add_vertex(ends[side][k])
	offset = fposmod(offset+.38197,1.0)


func eave(angle: float, ridge: bool, hip: bool) -> void:
	var rot := Basis(Vector3.UP,angle)
	var normal := rot*Vector3.BACK
	var h := .094 if ridge else .246
	# Seat the fascia exactly on the wall cap. Return around a hip without overlapping ends.
	offset = .36
	var end := .80 if hip and angle==0.0 else 1.0
	timber(rot*Vector3(-1,h*.5,.90),rot*Vector3(end,h*.5,.90),h,.20,normal)


func frame(id: String) -> void:
	var w := .5 if id=="wall_narrow" else 1.0
	var h := 1.0 if id=="half_wall" else 2.0
	timber(Vector3(-w,h-.082,0),Vector3(w,h-.082,0),.164,.30)
	for side in [-1.0,1.0]:
		var z: float = side*.095
		# Knee braces frame the openings without crossing the glass or door swing.
		var span := .33
		if id in ["window_wall","window_wide","wall_narrow","half_wall"]: span=.18
		for hand in [-1.0,1.0]:
			var x: float = hand*(w-.10)
			timber(Vector3(x,h-.164-span,z*.82),Vector3(x-hand*span,h-.164,z*.82),.134,.104,Vector3.BACK,true)
		if id in ["wall","wall_narrow","half_wall"]:
			timber(Vector3(-w+.12,.145,z),Vector3(w-.12,.145,z),.155,.096)
			if id=="wall":
				for sign_x in [-1.0,1.0]:
					timber(Vector3(.80*sign_x,.19,z),Vector3(.80*sign_x,.55,z),.145,.101)
					timber(Vector3(.79*sign_x,.52,z),Vector3(.46*sign_x,.19,z),.13,.09)


# A continuous bevel following the round leaf. The outer shoulder seats in the old rim.
func rim() -> void:
	var profile := [Vector2(.618,.024),Vector2(.618,.049),Vector2(.634,.060),
		Vector2(.673,.060),Vector2(.689,.049),Vector2(.689,.024)]
	for i in 24:
		var points := [[],[]]
		for end in 2:
			var angle := (i+end)*TAU/24.0
			for v: Vector2 in profile:
				points[end].append(Vector3(cos(angle)*v.x,.731+sin(angle)*v.x*.965,v.y))
		for k in profile.size()-1:
			var a: Vector3=points[0][k]
			var b: Vector3=points[0][k+1]
			var c: Vector3=points[1][k+1]
			var normal := (b-a).cross(c-a).normalized()
			for index in [0,2,1,0,3,2]:
				var right := 1 if index in [2,3] else 0
				var step_id := k+1 if index in [1,2] else k
				st.set_normal(normal)
				st.set_uv(Vector2(.1+.16*step_id,(i+right)/6.0))
				st.add_vertex(points[right][step_id])


func build(id: String, mesh: ArrayMesh, paint: Material) -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if id.begins_with("roof_"):
		var hip := id.ends_with("_outer")
		var ridge := id.ends_with("_ridge")
		eave(0.0,ridge,hip)
		if hip or ridge:
			eave(PI if ridge else PI*.5,ridge,hip)
	elif id=="door":
		# A braced leaf with a framed Z on the inside, clear of the original ironwork.
		for y in [.405,1.045]:
			timber(Vector3(-.55,y,-.043),Vector3(.55,y,-.043),.142,.034)
		timber(Vector3(-.453,.455,-.043),Vector3(.453,.995,-.043),.124,.034)
		rim()
	else:
		frame(id)
	st.index()
	st.set_material(paint)
	st.commit(mesh)
