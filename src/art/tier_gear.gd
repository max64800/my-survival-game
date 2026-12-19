extends RefCounted

const TYPES=["pickaxe","axe","sword","axe_2h","mace","mace_2h","spear","shield","crossbow"]
const METALS=["copper","bronze","silver"]
const STARTERS=["sword","shield","crossbow","axe","axe_2h","pickaxe","mace_2h"]

static func tiers(kind:String) -> Array:
	return ["stone"]+METALS if kind in STARTERS else METALS

static var meshes:Dictionary={}
static var finish:ShaderMaterial

static func includes(id:String) -> bool:
	var parts:=id.rsplit("_",true,1)
	return parts.size()==2 and parts[0] in TYPES and parts[1] in tiers(parts[0])

static func make(id:String) -> Node3D:
	if not meshes.has(id):
		var mesh:=load("res://assets/models/equipment/"+id+".res") as ArrayMesh
		if not finish:
			finish=preload("res://src/art/workshop_sculpt.gd").shared_finish().duplicate()
			finish.set_shader_parameter("equipment",true)
		mesh.surface_set_material(0,finish)
		meshes[id]=mesh
	var holder:=Node3D.new()
	holder.set_meta("tier_item", id)
	var mi:=MeshInstance3D.new()
	mi.mesh=meshes[id]
	holder.add_child(mi)
	return holder
