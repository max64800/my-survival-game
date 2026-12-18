class_name Rubble
extends StaticBody3D
## A building piece that fell down (owner, Nov 15, F90): it tumbles to where the host says it lands,
## then lies there as solid rubble you bump into and can stand on. Hit it with a pickaxe a few times
## to clear it and get half its materials back. Everyone sees it in the same place (co-op).

const HITS := 3
const TUMBLE_TIME := 0.7

var rubble_id := 0
var piece := ""
var family := ""
var hits := 0  ## host: pickaxe hits so far


## start = where the piece stood; end = where it lies (both world transforms).
func setup(p_id: int, p_piece: String, p_family: String, start: Transform3D, end: Transform3D, animate: bool) -> void:
	rubble_id = p_id
	piece = p_piece
	family = p_family
	collision_layer = World.TERRAIN_LAYER  # walk on it, bump into it, aim at it
	collision_mask = 0
	var s: Vector3 = (Pieces.LIST[piece].size as Vector3).max(Vector3.ONE * 0.2)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = s
	cs.shape = box
	cs.position = Vector3.UP * s.y * 0.5
	add_child(cs)
	var mi := MeshInstance3D.new()
	var made := fallen_look(piece, family)
	mi.mesh = made if made else PieceMesh.visual(piece, family)
	mi.material_override = null if made else PieceNode._mat(family)
	PieceNode.hide_when_far(mi)  # (F748: like the pieces)
	add_child(mi)
	global_transform = end
	if animate:
		mi.transform = end.affine_inverse() * start
		var tw := mi.create_tween()
		tw.tween_property(mi, "transform", Transform3D.IDENTITY, TUMBLE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Where a fallen piece ends up: on its side if it was standing tall, a little tilted, resting on
## whatever is below (`floor_y`). `tilt` and `turn` come from the host so everyone agrees.
static func landing(piece_id: String, standing: Transform3D, floor_y: float, tilt: float, turn: float) -> Transform3D:
	var s: Vector3 = (Pieces.LIST[piece_id].size as Vector3).max(Vector3.ONE * 0.2)
	var basis := standing.basis.orthonormalized()
	var lift := 0.0
	if s.y > maxf(s.x, s.z) * 0.9:  # tall pieces fall over
		basis = basis * Basis(Vector3.RIGHT, PI / 2.0 + tilt)
		lift = s.z * 0.5
	else:
		basis = basis * Basis(Vector3.FORWARD, tilt)
	basis = Basis(Vector3.UP, turn) * basis
	var origin := standing.origin
	origin.y = floor_y + lift
	return Transform3D(basis, origin)

# These two intentionally scattered assets fail the standing-building validator.
# Use them only on the rubble body, whose solid box was already set above.
static var _fallen := {}
static func fallen_look(id: String, mat: String) -> Mesh:
	if not PieceNode.use_models: return null
	if not ((id=="barrel_smashed" and mat=="plank_root") or (id=="door_broken" and mat=="cut_stone")):
		var made := PieceNode.forged_mesh(id,mat)
		if made and mat in ["cut_stone","clay_brick","plank_root"]:
			return PieceNode._finish(made,id,mat)
		return made
	if _fallen.has(id): return _fallen[id]
	var scene := Look.forged("build",PieceNode.model_key(id,mat))
	if not scene: return null
	var nodes := scene.find_children("*","MeshInstance3D",true,false)
	var raw: Mesh = nodes[0].mesh if nodes.size()==1 else null
	scene.free()
	if not raw: return null
	if id=="barrel_smashed": raw=_gather_staves(raw)
	if not Pieces.box(id,Vector3.ZERO,0).grow(.002).encloses(raw.get_aabb()): return null
	_fallen[id]=PieceNode.RuinFinish.look(raw)
	return _fallen[id]


# Preserve the shape of each splinter. Move only outlying fragments into the
# original footprint. Weld by position to keep hard-normal and UV seams together.
static func _gather_staves(raw: Mesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for surface in raw.get_surface_count():
		var arrays := raw.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var parent := {}
		var keys: Array[Vector3i] = []
		for v in vertices:
			var key := Vector3i((v*1000.).round())
			keys.append(key)
			parent[key]=key
		for i in range(0,indices.size(),3):
			var first := PieceMesh._root(parent,keys[indices[i]])
			for j in [1,2]:
				parent[PieceMesh._root(parent,keys[indices[i+j]])]=first
		var boxes := {}
		for i in vertices.size():
			keys[i]=PieceMesh._root(parent,keys[i])
			vertices[i]=vertices[i]*.93+Vector3(.11,.003,0)
			var box: AABB=boxes.get(keys[i],AABB(vertices[i],Vector3.ZERO))
			boxes[keys[i]]=box.expand(vertices[i])
		for i in vertices.size():
			var box: AABB=boxes[keys[i]]
			var limit := Vector3(.495,.8,.495)-box.size*.5
			var center := box.get_center()
			vertices[i]+=center.clamp(-limit,limit)-center
		arrays[Mesh.ARRAY_VERTEX]=vertices
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		out.surface_set_material(surface,raw.surface_get_material(surface))
	return out
