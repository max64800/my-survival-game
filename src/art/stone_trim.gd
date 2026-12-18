extends RefCounted
## Low-relief stonework. The face and bevel sit inside the original collision box.
var slate := preload("res://src/art/timber_trim.gd").new()
var copper := preload("res://src/art/timber_trim.gd").new()

# Points run counterclockwise on the front. Mirror the dressed side for the interior.
func tablet(t, outline: Array, z: float, back: float, side: float, inset: float) -> void:
	var center := Vector2.ZERO
	for p: Vector2 in outline: center += p
	center /= outline.size()
	var rings := [[],[],[]]
	for p: Vector2 in outline:
		var q := p.move_toward(center,inset)
		rings[0].append(Vector3(side*p.x,p.y,side*back))
		rings[1].append(Vector3(side*p.x,p.y,side*(z-inset*.45)))
		rings[2].append(Vector3(side*q.x,q.y,side*z))
	for i in outline.size():
		var j := (i+1)%outline.size()
		for r in 2:
			var corners := [rings[r][i],rings[r][j],rings[r+1][j],rings[r+1][i]]
			var n: Vector3 = (corners[1]-corners[0]).cross(corners[3]-corners[0]).normalized()
			for k in [0,2,1,0,3,2]:
				vertex(t,corners[k],n)
		if i>0 and j>0:
			for k in [0,j,i]: vertex(t,rings[2][k],Vector3.BACK*side)


func vertex(t, v: Vector3, n: Vector3) -> void:
	t.st.set_normal(n)
	t.st.set_uv(Vector2(v.x,v.y)*1.55)
	t.st.add_vertex(v)


func cap(w: float, y: float, depth: float) -> void:
	slate.timber(Vector3(-w,y-.056,0),Vector3(w,y-.056,0),.112,depth)
	for side in [-1.,1.]:
		var z: float = side*(depth*.5-.009)
		copper.timber(Vector3(-w,y-.122,z),Vector3(w,y-.122,z),.027,.018)


func crown(y: float, s: float, side: float) -> void:
	# Tapered central key with a cut copper lozenge.
	var outline := []
	for p: Vector2 in [Vector2(0,-.37),Vector2(.142,-.27),Vector2(.218,0),Vector2(-.218,0),Vector2(-.142,-.27)]:
		outline.append(Vector2(0,y)+p*s)
	tablet(slate,outline,.147,.096,side,.026)
	var jewel := []
	for v: Vector2 in [Vector2(0,-.292),Vector2(.106,-.164),Vector2(0,-.041),Vector2(-.106,-.164)]:
		jewel.append(Vector2(0,y)+v*s)
	tablet(copper,jewel,.15,.129,side,.039*s)


func door() -> void:
	# A polygonal forged rim and a raised spine between the two original straps.
	for i in 18:
		var sector := []
		var a := -1.115 + (PI+2.23)*i/18.
		var b := -1.115 + (PI+2.23)*(i+1)/18.
		for p: Vector2 in [Vector2(a,.675),Vector2(a,.748),Vector2(b,.748),Vector2(b,.675)]:
			sector.append(Vector2(cos(p.x)*p.y,.70+sin(p.x)*p.y))
		tablet(slate,sector,.036,.008,1.,.012)
		copper.timber(Vector3(cos(a)*.707,.70+sin(a)*.707,.036),Vector3(cos(b)*.707,.70+sin(b)*.707,.036),.021,.014)
	tablet(slate,[Vector2(0,.355),Vector2(.128,.57),Vector2(.128,.83),Vector2(0,1.045),Vector2(-.128,.83),Vector2(-.128,.57)],.044,.011,1.,.028)
	var points := [Vector3(0,.935,.044),Vector3(.104,.70,.044),Vector3(0,.465,.044),Vector3(-.104,.70,.044)]
	for i in 4:
		copper.timber(points[i],points[(i+1)%4],.029,.015)
	tablet(copper,[Vector2(0,.577),Vector2(.058,.70),Vector2(0,.823),Vector2(-.058,.70)],.059,.033,1.,.028)


func collar(base: bool) -> void:
	var y := .398 if base else .069
	var radius := .34 if base else .299
	for i in 12:
		var a := i*TAU/12.
		var b := (i+1)*TAU/12.
		var normal := Vector3(cos((a+b)*.5),0,sin((a+b)*.5))
		var left := Vector3(cos(a)*radius,y,sin(a)*radius)
		var right := Vector3(cos(b)*radius,y,sin(b)*radius)
		slate.timber(left,right,.114,.054,normal)
		copper.timber(left+.027*normal,right+.027*normal,.024,.013,normal)


func build(id: String, mesh: ArrayMesh) -> void:
	for t in [slate,copper]: t.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if id=="door":
		door()
	elif id in ["column_base","column_capital"]:
		collar(id=="column_base")
	elif id=="battlement":
		for x in [-.79,0.,.79]:
			slate.timber(Vector3(x-.21,.853,0),Vector3(x+.21,.853,0),.094,.40)
		copper.timber(Vector3(-1,.34,0),Vector3(1,.34,0),.036,.395)
	else:
		var h := 4. if id=="gateway" else (1. if id=="half_wall" else 2.)
		var w := 2. if id=="gateway" else (.5 if id=="wall_narrow" else 1.)
		cap(w,h,.30)
		for side in [-1.,1.]:
			if id in ["doorway","gateway"]: crown(h-.115,1.,side)
			if id in ["window_wall","window_wide"]:
				var wide := id=="window_wide"
				var span := .918 if wide else .674
				var y := 1.68 if wide else 1.63
				slate.timber(Vector3(-span,.536,side*.122),Vector3(span,.536,side*.122),.119,.056)
				slate.timber(Vector3(-span,y,side*.122),Vector3(span,y,side*.122),.092,.056)
				for x in [-span+.08,span-.08]:
					slate.timber(Vector3(x,.37,side*.121),Vector3(x,.49,side*.121),.13,.053)
				crown(h-.115,.63,side)
	for t in [slate,copper]:
		var mat := StandardMaterial3D.new()
		mat.resource_name = "slate" if t==slate else "inlay"
		mat.albedo_texture = preload("res://assets/textures/kit/greystone_dark.png") if t==slate else preload("res://assets/textures/kit/copper_b.png")
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.metallic = .0 if t==slate else .34
		t.st.index()
		t.st.set_material(mat)
		t.st.commit(mesh)
