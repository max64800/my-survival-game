extends RefCounted
## Visual additions only. Keep the original mesh as the source of collision bounds.
const Timber = preload("res://src/art/timber_trim.gd")
const IRON = preload("res://assets/textures/kit/rust_dark.png")
const BRICK = [preload("res://assets/textures/kit/hbbrick_b.png"),
	preload("res://assets/textures/kit/hbbrick_ochre.png"),preload("res://assets/textures/kit/hbbrick_f.png")]
static var _sets := [{},{}]


static func paint(tex: Texture2D, id: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = id
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = tex
	mat.roughness = .84
	return mat


static func dress(model: String, mesh: Mesh, origin: Vector3, variant := 0) -> Mesh:
	if model not in ["dungeon/mine_frame_fallen.glb","dungeon/mine_frame_cracked.glb",
			"dungeon/junk_rubble_brick.glb","dungeon/railing_broken.glb"] or not mesh is ArrayMesh: return mesh
	var cache: Dictionary = _sets[variant]
	if cache.has(mesh): return cache[mesh]
	var out := mesh.duplicate() as ArrayMesh
	# Keep the fallen frame inside the 16-paint batch. Its tiny dark wedge
	# shares a surface with the new iron bands.
	var combine := model.ends_with("fallen.glb") and mesh.surface_get_material(0).resource_name.begins_with("wood_dark")
	if combine:
		out.clear_surfaces()
		for i in range(1,mesh.get_surface_count()):
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,mesh.surface_get_arrays(i))
			out.surface_set_material(i-1,mesh.surface_get_material(i))
	var wood: Material
	var boards := Timber.new()
	var bands := Timber.new()
	boards.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	bands.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if combine:
		var a := mesh.surface_get_arrays(0)
		for index in a[Mesh.ARRAY_INDEX]:
			bands.st.set_normal(a[Mesh.ARRAY_NORMAL][index])
			bands.st.set_uv(a[Mesh.ARRAY_TEX_UV][index])
			bands.st.add_vertex(a[Mesh.ARRAY_VERTEX][index])
	for i in mesh.get_surface_count():
		var mat := mesh.surface_get_material(i)
		if mat.resource_name.begins_with("shackplank"): wood = mat
		if model.ends_with("junk_rubble_brick.glb") and mat.resource_name.begins_with("brick_"):
			var index := ["a","b","c"].find(mat.resource_name.get_slice("_",1))
			if index>=0: out.surface_set_material(i,paint(BRICK[index],"hbbrick_"+str(index)))
	if model.ends_with("junk_rubble_brick.glb"):
		wood = out.surface_get_material(0)
		boards.timber(Vector3(-.25,.092,.03),Vector3(.034,.13,.1),.137,.077,Vector3.UP)
		boards.timber(Vector3(.08,.086,-.15),Vector3(.21,.072,-.21),.115,.082,Vector3.UP)
		boards.timber(Vector3(-.14,.071,-.19),Vector3(-.048,.076,-.13),.073,.067,Vector3.UP)
	elif model.ends_with("railing_broken.glb"):
		boards.timber(Vector3(-.89,.19,.058),Vector3(-.48,.85,.058),.082,.045)
		boards.timber(Vector3(.89,.17,.058),Vector3(.68,.54,.058),.084,.045)
		for x: float in [-.93,.93]:
			bands.timber(Vector3(x,.148,0),Vector3(x,.211,0),.142,.133)
	else:
		var fallen := model.ends_with("fallen.glb")
		for side: float in ([-1.] if fallen else [-1.,1.]):
			var x := side*1.55
			for y: float in [.29,2.39]:
				bands.timber(Vector3(x,y,0)-origin,Vector3(x,y+.104,0)-origin,.389,.38)
			var knee := Vector3(side*(.91 if fallen else .86),2.31 if fallen else 2.78,.04)
			boards.timber(Vector3(x,1.67 if fallen else 2.0,.04)-origin,knee-origin,.198,.194)
			boards.timber(Vector3(x,1.99,.193)-origin,Vector3(x,2.65,.193)-origin,.141,.053)
		if fallen:
			# The broken right support and its splinters sit beside the fallen log.
			for j in 4:
				var foot := Vector3(1.37+.083*j,.045,.23)
				var height := [.51,.36,.64,.43][j] as float
				boards.timber(foot-origin,foot+Vector3(.031,height,.01)-origin,.084,.144)
			bands.timber(Vector3(1.50,.26,.23)-origin,Vector3(1.50,.35,.23)-origin,.38,.18)
			bands.timber(Vector3(1.5,.19,1.89)-origin,Vector3(1.5,.19,2.0)-origin,.395,.39,Vector3.UP)
			if variant==0:
				boards.timber(Vector3(-1.51,.07,.26)-origin,Vector3(-1.14,1.95,.09)-origin,.17,.12)
				boards.timber(Vector3(1.45,.38,.51)-origin,Vector3(.81,.05,1.49)-origin,.19,.068,Vector3.UP)
			else:
				boards.timber(Vector3(-1.62,.43,.14)-origin,Vector3(-1.36,.056,1.21)-origin,.21,.105,Vector3.RIGHT)
				boards.timber(Vector3(1.48,.07,.69)-origin,Vector3(.54,1.1,.12)-origin,.137,.18)
			for j in 5:
				var start := Vector3(1.15-.085*j,.038,.42+.19*j)
				boards.offset = .17*j
				boards.timber(start-origin,start+Vector3(.27+.058*j,.014*j,.11*cos(j*2.0))-origin,.088,.049,Vector3.UP)
	commit(boards,out,wood)
	if not model.ends_with("junk_rubble_brick.glb"):
		commit(bands,out,paint(IRON,"iron_rust"))
	cache[mesh]=out
	return out


static func commit(trim: Timber, out: ArrayMesh, mat: Material) -> void:
	trim.st.index()
	trim.st.set_material(mat)
	trim.st.commit(out)
