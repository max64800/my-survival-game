## V3 player wardrobe. The game still owns animations, slot rules and hand sockets.
extends RefCounted

const DIR := "res://assets/characters/dwarf/v3/"
const FACES := ["happy", "topknot", "oldsly", "blond"]
const DYES := [Color("184546"), Color("591922"), Color("273e2c"), Color("1e3553")]
const SETS := ["leather", "copper", "bronze"]
var rig: DwarfRig
var skel: Skeleton3D
var index: int
var face: String
var body := {}
var original := {}
var harness: MeshInstance3D
var cape: MeshInstance3D
var fabric := ShaderMaterial.new()
var straps: ShaderMaterial
var chest := "initial"
var legs := "initial"
var cycle := 0.0
var stride := 0.0
var _swing_lag:=0.
var _swing_velocity:=0.
var _cape_turn:=0.
var _tuck:=0.
var joints := {}
const CLOTH_BONES := ["spine_03", "clavicle_l", "upperarm_l", "clavicle_r", "upperarm_r"]
var _cloth_indices := PackedInt32Array()
var _inverse_rest: Array[Transform3D] = []

func _init(owner: DwarfRig) -> void:
	rig = owner
	skel = rig.skeleton
	# Bind transforms stay fixed for the life of this outfit. Pose transforms still update every frame.
	for joint in CLOTH_BONES:
		var i := skel.find_bone(joint)
		_cloth_indices.append(i)
		_inverse_rest.append((rig._bind_poses[i] as Transform3D).affine_inverse())
	index = maxi(0,FACES.find(rig.face))
	face = FACES[index]
	# The sculpt carries the build. Keep the gameplay skeleton at its calibrated
	# scale so a nonuniform viewer transform cannot skew hand attachments.
	for child in skel.get_children():
		if child is MeshInstance3D and child.name.begins_with("body_"):
			body[child.name] = child
			original[child.name] = child.get_active_material(0)
			_swap(child,face+"_"+child.name)
			if child.name in ["body_head","body_foot_l","body_foot_r"]:
				child.set_surface_override_material(0,_paint(7,original[child.name]))
	harness = _extra(face+"_harness")
	_make_cape()
	change({})
	skel.skeleton_updated.connect(_pose)

func _swap(mi: MeshInstance3D, key: String) -> bool:
	var path := DIR+key+".res"
	if not ResourceLoader.exists(path):
		return false
	var mesh: ArrayMesh = load(path)
	var mats := []
	if mi.mesh:
		for i in mi.mesh.get_surface_count():
			mats.append(mi.get_active_material(i))
	var names: PackedStringArray = mesh.get_meta("joints")
	if not joints.has(names):
		var skin := Skin.new()
		for joint in names:
			var alias: String = rig._even.get(joint,joint)
			var bone := skel.find_bone(alias)
			if bone < 0:
				bone = skel.find_bone(rig._even.get("Head","Head"))
			var pose: Transform3D = rig._bind_poses[bone]
			skin.add_bind(bone,pose.affine_inverse()*rig._model_to_skel)
		joints[names] = skin
	mi.skin = joints[names]
	mi.mesh = mesh
	for i in mini(mats.size(),mesh.get_surface_count()):
		mi.set_surface_override_material(i,mats[i])
	return true

func _paint(piece: int, source: BaseMaterial3D = null, bronze := false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://src/player/dwarf_outfit.gdshader")
	mat.set_shader_parameter("piece",piece)
	mat.set_shader_parameter("dye",DYES[index])
	mat.set_shader_parameter("bronze",bronze)
	if source:
		mat.set_shader_parameter("base",source.albedo_color)
		mat.set_shader_parameter("paint",source.albedo_texture)
		mat.set_shader_parameter("rough",source.roughness)
		mat.set_shader_parameter("metal",source.metallic)
	if piece == 1:
		mat.set_shader_parameter("paint",load(DIR+"tunic%d.res"%index))
	if piece == 2:
		if straps:
			return straps
		straps = mat
	return mat

func _extra(key: String) -> MeshInstance3D:
	if not ResourceLoader.exists(DIR+key+".res"):
		return null
	var mi := MeshInstance3D.new()
	mi.name = key
	skel.add_child(mi)
	mi.skeleton = NodePath("..")
	mi.layers = rig._body_head.layers
	_swap(mi,key)
	for i in mi.mesh.get_surface_count():
		var group: String = mi.mesh.surface_get_name(i)
		var mat := StandardMaterial3D.new()
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.vertex_color_use_as_albedo = true
		mat.roughness = .86
		if group == "strap":
			mat.albedo_texture = load(DIR+"strap%d.res"%index)
		if group == "metal":
			mat.metallic = .52
			mat.roughness = .42
		var piece: int = {"mail":8,"yoke":2}.get(group,0)
		mi.set_surface_override_material(i,_paint(piece) if piece else mat)
	return mi

func equip(id: String, holder: Node3D) -> void:
	var bits := id.split("_")
	var slot := bits[1]
	var tier := bits[2]
	if tier == "hide":
		tier = "leather"
	if tier not in SETS or not holder.has_meta("meshes"):
		return
	var prefix := face+"_"+tier+"_"
	for mi: MeshInstance3D in holder.get_meta("meshes"):
		var part := String(mi.get_meta("outfit_piece"))
		if part == "armor_head_hair":
			if _swap(mi,prefix+part):
				holder.set_meta("no_rings",true)
				if tier == "leather":
					var tie := _extra(prefix+"armor_head_braid")
					tie.material_override = original.body_rings
					DwarfRig._free_with(holder,tie)
			continue
		var key := tier+"_"+part
		if slot == "head" and tier == "leather" and face == "blond":
			key = "blond_"+key
		if not _swap(mi,key):
			continue
		var piece := 0
		if tier == "leather" and part.ends_with("_leather"):
			piece = {"head":3,"chest":2,"feet":4}.get(slot,0)
		elif tier != "leather" and part.ends_with("_plate"):
			piece = 13 if "gauntlet" in part else {"head":11,"chest":12}.get(slot,10)
		if piece:
			for i in mi.mesh.get_surface_count():
				mi.set_surface_override_material(i,_paint(piece,mi.get_active_material(i),tier=="bronze"))
	var extra := _extra(prefix+slot+"_extras")
	if extra:
		DwarfRig._free_with(holder,extra)

func change(worn: Dictionary) -> void:
	var top := ""
	var pants := ""
	var boots := false
	for id: String in worn:
		if id.begins_with("armor_chest_"):
			top = id.get_slice("_",2)
		if id.begins_with("armor_legs_"):
			pants = id.get_slice("_",2)
		if id.begins_with("armor_feet_"):
			boots = id.get_slice("_",2) in SETS or id.ends_with("_hide")
	for foot in ["body_foot_l","body_foot_r"]:
		if body.has(foot):
			body[foot].visible = not boots
	if top == "hide":
		top = "leather"
	if top == chest and pants == legs:
		return
	chest = top
	legs = pants
	harness.visible = chest.is_empty()
	cape.visible = harness.visible or chest in SETS
	var mode := "cloth" if chest.is_empty() else chest
	if cape.visible:
		fabric.set_shader_parameter("poses",load(DIR+face+"_"+mode+"_cape.res"))
	for part in ["body_shirt","body_torso","body_pants","body_shorts"]:
		if not body.has(part):
			continue
		var lower: bool = part in ["body_pants","body_shorts"]
		var cut: String = pants if lower and not pants.is_empty() else mode
		var prefix := face+"_"+cut if cut in ["cloth","leather"] else "base_plate"
		var mi: MeshInstance3D = body[part]
		_swap(mi,prefix+"_"+part)
		var piece := 0
		if part == "body_shirt" and cut == "cloth":
			piece = 1
		if part == "body_shirt" and cut == "leather":
			piece = 2
		if part == "body_torso":
			piece = 6 if cut == "leather" else 7
		if lower and cut == "leather":
			piece = 5
		mi.set_surface_override_material(0,_paint(piece,original[part]) if piece else original[part])
	_pose()

func _make_cape() -> void:
	var grid := PlaneMesh.new()
	grid.orientation = PlaneMesh.FACE_Z
	grid.subdivide_width = 27
	grid.subdivide_depth = 24
	cape = MeshInstance3D.new()
	cape.name = "TravelCape"
	cape.mesh = grid
	cape.custom_aabb = AABB(Vector3(-1,-1,-2),Vector3(2,3,3))
	cape.layers = rig._body_head.layers
	fabric.shader = preload("res://src/player/dwarf_cape.gdshader")
	fabric.set_shader_parameter("cloth",load(DIR+"cape%d.res"%index))
	cape.material_override = fabric
	skel.add_child(cape)

func _cloth_pose(slot: int) -> Transform3D:
	return skel.get_bone_global_pose(_cloth_indices[slot])*_inverse_rest[slot]*rig._model_to_skel

func _pose() -> void:
	if not cape.visible:
		return
	cape.transform = _cloth_pose(0)
	var t := rig.global_transform.affine_inverse()*cape.global_transform
	if DwarfRig.iron_trial and rig.player_motion:
		var local := rig.global_transform.affine_inverse()*skel.global_transform
		var shoulder := local*skel.get_bone_global_pose(_cloth_indices[0]).origin
		var waist := local*skel.get_bone_global_pose(skel.find_bone("spine_01")).origin
		var chest_axes:=local.basis*skel.get_bone_global_pose(_cloth_indices[0]).basis*_inverse_rest[0].basis*rig._model_to_skel.basis
		_cape_turn=clampf(chest_axes.orthonormalized().z.x,-.85,.85)
		fabric.set_shader_parameter("back",Vector4(shoulder.z,waist.z,_swing_lag,0. if rig.tree.get("parameters/full/active") else 1.))
		fabric.set_shader_parameter("to_body",t)
		fabric.set_shader_parameter("to_cape",t.affine_inverse())
		fabric.set_shader_parameter("rest_body",local*rig._model_to_skel)
	fabric.set_shader_parameter("ground",Vector4(t.basis.x.y,t.basis.y.y,t.basis.z.y,t.origin.y))
	fabric.set_shader_parameter("up",t.basis.inverse()*Vector3.UP)
	if chest == "leather" and straps:
		straps.set_shader_parameter("left_strap", _cloth_pose(1).interpolate_with(_cloth_pose(2),.18).affine_inverse())
		straps.set_shader_parameter("right_strap", _cloth_pose(3).interpolate_with(_cloth_pose(4),.18).affine_inverse())

func advance(delta: float) -> void:
	if not cape.visible:
		return
	if DwarfRig.iron_trial and rig.player_motion:
		var dt:=minf(delta,.033)
		_swing_velocity+=((_cape_turn-_swing_lag)*72.-_swing_velocity*12.)*dt
		_swing_lag+=_swing_velocity*dt
		_tuck=move_toward(_tuck,1. if rig._roll_on() else 0.,dt*6.)
		fabric.set_shader_parameter("tuck",_tuck)
	var speed := rig.move_speed
	var aim := speed/1.6 if speed<1.6 else 1.+(speed-1.6)/1.4 if speed<3. else 2.+(speed-3.)/2.2
	stride = move_toward(stride,clampf(aim,0,3),delta*6.)
	cycle = fposmod(cycle+delta*(.23+.54*stride),1.)
	fabric.set_shader_parameter("cycle",cycle)
	fabric.set_shader_parameter("stride",stride)
