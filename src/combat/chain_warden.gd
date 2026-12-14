class_name ChainWarden
extends Node3D
## The Chain Warden (F1305, owner Dec 8; concept assets/concepts/creatures/new_enemies/chain_warden_v2.png): an undead
## dwarf forge overseer for the last dungeons, slowly taking the parked King's Guards' place. Slim and hunched, our own
## size: the dwarf's own body, skeleton and moves (DwarfModel), in a hooded, tattered coat and a leather apron
## (tools/asset_forge/builds/chain_warden.py -> armor_chainwarden_plate.glb), dried skin, a grey braided beard with
## iron rings and glowing ember eyes. In his right hand a long chain with a hook (WardenChain), his only weapon.
## His moves and looks in a fight: ChainWardenRig. His brain: the usual Monster, with Monsters.LIST "chain_warden".

const PLATE := "res://assets/characters/dwarf/armor_chainwarden_plate.glb"
const SLOTS := ["head", "chest", "legs", "feet"]
const GT := KingsGuard.GT  ## (the King's Guards' dried-skin pictures: the same old dead dwarves)
const EYE := Color(1.0, 0.45, 0.12)  ## his eyes' ember glow
const BEARD := Color(0.5, 0.48, 0.45)  ## his beard, gone grey
const RING := Color(0.26, 0.25, 0.24)  ## his beard rings: dark iron
const HUNCH := -0.1  ## rad he leans forward (slim and hunched, the concept; ChainWardenRig.step keeps it)

var dm: DwarfModel
var chain: WardenChain


## The enemy's body (MonsterModel.build, shape "chain_warden"): a holder facing -Z like every monster, the Warden inside.
static func build_model(_kind: String, size: float) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Model"
	holder.set_meta("chain_warden_model", true)
	holder.set_meta("eye_mat", StandardMaterial3D.new())
	holder.scale = Vector3.ONE * size
	holder.add_child(ChainWarden.new())
	return holder


func _init() -> void:
	name = "ChainWarden"
	dm = DwarfModel.new()
	dm.player_motion = false
	dm.name = "Warden"
	add_child(dm)
	dm.ready.connect(_dress, CONNECT_ONE_SHOT)


func _dress() -> void:
	var rig := dm.dwarf_rig
	if rig == null or not ResourceLoader.exists(PLATE):
		return
	var before := {}  # (the outfit's meshes are moved onto the skeleton when he puts it on: the new ones are the outfit)
	for mi: MeshInstance3D in dm.find_children("*", "MeshInstance3D", true, false):
		before[mi] = true
	var ids := []
	for slot: String in SLOTS:
		var made: Node3D = rig._wear_built_armor(slot, PLATE)
		if made:
			var id := "armor_%s_chainwarden" % slot
			rig._worn[id] = made
			ids.append(id)
	rig.set_wear(ids)
	var dry := KingsGuard._skin_mat(GT + "dried_torso_col.jpg")
	var dry_tile := KingsGuard._tile_mat(GT + "dried_skin_tile_col.png", 3.0)
	var rag := KingsGuard._tile_mat(GT + "guard_apron_col.png", 2.0)
	for mi: MeshInstance3D in dm.find_children("*", "MeshInstance3D", true, false):
		if rig.grip.is_ancestor_of(mi) or rig.shield_grip.is_ancestor_of(mi) or not mi.visible:
			continue
		var nm := String(mi.name)
		if not before.has(mi):
			if not nm.begins_with("armor_head"):
				mi.set_meta("keep_skip", true)
			if nm.contains("glow"):
				var g := KingsGuard._flat(EYE)  # (the ember eye slits in his iron mask)
				g.emission_enabled = true
				g.emission = EYE
				g.emission_energy_multiplier = 3.0
				mi.material_override = g
			continue
		if nm.contains("foot"):
			mi.visible = false  # (inside his boots)
		elif nm.contains("ring"):
			mi.material_override = _tint(mi, RING, 0.45)
		elif nm.contains("beard") or nm.contains("brow"):
			mi.material_override = _tint(mi, BEARD, 0.0)
		elif nm.contains("eye"):
			var m := KingsGuard._flat(EYE)
			m.emission_enabled = true
			m.emission = EYE
			m.emission_energy_multiplier = 3.0
			mi.material_override = m
		elif nm.contains("torso"):
			mi.material_override = dry
		elif nm.contains("shirt") or nm.contains("hand"):
			mi.material_override = dry_tile  # (his shirt rotted away long ago: skin where it was)
		elif nm.contains("pants") or nm.contains("shorts"):
			mi.material_override = rag
	chain = WardenChain.new()
	chain.name = "Chain"
	chain.setup(rig.grip, self)
	add_child.call_deferred(chain)  # (we are called while he is still adding his own children)


## His own colour over a body part's picture (its picture's light and dark kept: a grey beard, iron rings).
static func _tint(mi: MeshInstance3D, c: Color, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var old := mi.get_active_material(0) as BaseMaterial3D
	if old != null and old.albedo_texture != null:
		m.albedo_texture = old.albedo_texture
		m.albedo_color = Color(c.r * 1.6, c.g * 1.6, c.b * 1.6).clamp()
	else:
		m.albedo_color = c
	m.metallic = metal
	m.roughness = 0.85 - metal * 0.4
	return m


## A faint ember glow over the apron (its own picture kept).
static func _ember(mi: MeshInstance3D) -> void:
	var old := mi.get_active_material(0) as BaseMaterial3D
	if old == null:
		return
	var m := old.duplicate() as BaseMaterial3D
	m.emission_enabled = true
	m.emission = Color(0.9, 0.3, 0.06)
	m.emission_energy_multiplier = 0.25
	mi.material_override = m
