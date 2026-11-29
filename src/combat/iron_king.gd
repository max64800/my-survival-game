class_name IronKing
extends Node3D
## The Iron King (F981, owner Nov 28; design: docs/design/combat-and-monsters.md 8.2). Step 1, the MOVES TEST:
## "keep the moves, swap the body". He is a dwarf model (DwarfModel: the dwarf's own skeleton and the moves the owner
## already OK'd on it), twice the dwarf's size, wearing the plate armour painted dark iron as a STAND-IN for his own
## hand-built armour (next step: spiky crown, mist beard, cloak). The ghost shows through: his face and hands glow
## pale green (the ghost shader), and every attack lights a green glow on the weapon during its wind-up (the warning).
##
## No retargeting anywhere (ANIMATION-RULES.md): every move here already plays on the dwarf's skeleton by the names
## the game uses (DwarfRig.ANIMS). Only looks: the fight brain (host picks, everyone sees) comes after the owner's OK.

const SIZE := 2.0  ## x the dwarf (1.3 m with a helmet) = about 2.6 m (owner's pick)
const WEAR := ["armor_head_ironking", "armor_chest_ironking", "armor_legs_ironking", "armor_feet_ironking"]
const IRON := Color(0.42, 0.43, 0.46)  ## multiplies the bronze pictures: dark, cold iron
const GLOW := Color(0.55, 1.0, 0.72)  ## his ghost light
const HAMMER := "mace_bronze"  ## (gives the moves their hand pose; his own models are swapped in: _iron_weapons)
const SHIELD := "shield_bronze"
const AXE := "axe_2h_bronze"
const OWN_HAMMER := "ironking_warhammer"  ## his own (assets/models/items/), swapped in over the stand-ins' models
const OWN_SHIELD := "ironking_shield"
const OWN_AXE := "ironking_greataxe"
## His own shield's grip bar (its model's origin, the bar along its X, his forearm down its -Y, face +Z) is put on
## the stand-in bronze shield's grip (DwarfFist.SHIELD_GRIP: along its Y, the forearm loops toward its -X), so the
## fist the game already closes round that grip closes round his bar (owner Nov 28: "sits right in his hand").
const SHIELD_ON_GRIP := Transform3D(Basis(Vector3.BACK, -PI / 2.0), DwarfFist.SHIELD_GRIP)
## Then turned to face out to his side (round 3, Nov 29) and its top tipped out away from him, round its grip bar
## (round 5, owner's red line: "the shield is still not in the right place"; turning it round his forearm only
## turned its face, the top stayed upright).
const SHIELD_TURN := 0.38  ## rad (about 22 degrees), round his forearm
const SHIELD_TILT := 0.45  ## rad (about 26 degrees), round the grip bar
const PADDED := "res://assets/textures/armor/kingapron_col.png"  ## his padded leather under the armour
const MAIL := "res://assets/textures/armor/kingmail_col.png"  ## his chainmail skirt under the thigh plates (tools/art/make_king_mail.py)
const MAIL_NRM := "res://assets/textures/armor/kingmail_nrm.png"
const PADDED_GLOW := 1.2  ## how much the padded leather lights itself (so it never looks like a black hole in shadow)
## Each attack: [weapon set, how long the whole swing takes (s), the move, its name on the sign]. The blow lands at
## 0.40 of the swing (DwarfOneSwing.HIT_AT / DwarfGreatSwing), so the wind-up (the green glow) is 0.40 x the time.
const ATTACKS := {
	"bash": ["shield", 1.1, "Shield Bash"],
	"charge": ["shield", 1.3, "Shield Charge"],
	"slam": ["shield", 1.6, "Hammer Slam"],
	"chop": ["axe", 1.5, "Greataxe Chop"],
	"spin": ["axe", 2.2, "Greataxe Spin"],
}
const HIT_AT := 0.4
const CHARGE_RUN := 5.0  ## m he runs during the Shield Charge (the show only)

var dm: DwarfModel
var weapons := ""  ## "shield" (hammer + shield) or "axe" (greataxe)
var busy := 0.0  ## s the attack still plays
var _glow: OmniLight3D
var _glow_t := 0.0  ## s left of the warning glow
var _glow_len := 0.0
var _charge := 0.0  ## s left of the charge's run
var _charge_speed := 0.0


func _init() -> void:
	name = "IronKing"
	scale = Vector3.ONE * SIZE
	dm = DwarfModel.new()
	dm.name = "King"
	add_child(dm)
	dm.ready.connect(_dress, CONNECT_ONE_SHOT)


func _dress() -> void:
	if dm.dwarf_rig == null:
		return
	var before := {}  # (the armour's meshes are moved onto the skeleton when he puts it on: the new ones are the armour)
	for mi: MeshInstance3D in dm.find_children("*", "MeshInstance3D", true, false):
		before[mi] = true
	dm.dwarf_rig.set_wear(WEAR)
	var ghost := _ghost_mat(0.2)
	for mi: MeshInstance3D in dm.find_children("*", "MeshInstance3D", true, false):
		if dm.dwarf_rig.grip.is_ancestor_of(mi) or dm.dwarf_rig.shield_grip.is_ancestor_of(mi) or not mi.visible:
			continue
		var nm := String(mi.name)
		if before.has(mi):
			# his own dwarf body under the armour: only seen in the gaps (joints), as the dark glowing ghost.
			# His beard, hair and beard rings are the dwarf's: the mist beard replaces them. His feet are inside the iron
			# sabatons (round 3, Nov 29: they poked through the smoothed toes as pale cracks).
			# His shorts and pants are under the padded under-skirt (round 8, Nov 29: they poked through it as dark holes).
			if nm.contains("beard") or nm.contains("ring") or nm.contains("hair") or nm.contains("brow") or nm.contains("foot") \
					or nm.contains("pants") or nm.contains("shorts"):
				mi.visible = false
			elif nm.contains("shirt"):
				# padded leather under the plates (round 5, Nov 29, owner: "missing textures underneath": the ghost's
				# pale rim shone mint-green in the gaps under his skirt)
				mi.material_override = _padded_mat()
			elif nm.contains("torso"):  # (his bare legs are part of the torso: leather below the waist, ghost above)
				mi.material_override = _legs_padded_mat()
			else:
				mi.material_override = ghost
		elif nm.begins_with("armor_legs_underskirt"):
			mi.material_override = _mail_mat()  # (round 9, Nov 29, owner: "a piece of chainmail just missing" under the thigh plates)
		elif nm.begins_with("armor_head_hair"):
			mi.material_override = ghost
		elif nm.begins_with("armor_head_beard") and not nm.contains("ring"):
			mi.material_override = _ghost_mat(0.45, 0.42)  # (the mist beard: pale green, see-through; round 2: 1.1 unshaded looked like paint)
	_glow = OmniLight3D.new()
	_glow.light_color = GLOW
	_glow.omni_range = 1.6
	_glow.light_energy = 0.0
	dm.dwarf_rig.grip.add_child(_glow)
	_glow.position = Vector3(0, 0.6, 0)
	arm("shield")


## Dark quilted leather (the apron's picture): what he wears under the plates.
static func _padded_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(PADDED):
		m.albedo_texture = load(PADDED)
	m.albedo_color = Color(0.8, 0.8, 0.8)
	m.uv1_scale = Vector3(3.0, 3.0, 1.0)
	m.roughness = 0.95
	# (a soft glow of its own, his ghost light: under the skirt it sat in deep shadow and looked black, like a hole;
	# round 7, Nov 29, owner: "still missing this part")
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission = Color(1.0, 1.0, 1.0)
	m.emission_energy_multiplier = PADDED_GLOW
	return m


## His chainmail skirt: dark iron rings with his brown padding between them. Like the padding it glows a little by
## itself, or it sits in the skirt's deep shadow and reads as a black hole again.
static func _mail_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(MAIL):
		m.albedo_texture = load(MAIL)
		m.emission_enabled = true
		m.emission_texture = m.albedo_texture
		m.emission = Color(1.0, 1.0, 1.0)
		m.emission_energy_multiplier = PADDED_GLOW * 0.3
	if ResourceLoader.exists(MAIL_NRM):
		m.normal_enabled = true
		m.normal_texture = load(MAIL_NRM)
	m.albedo_color = Color(0.7, 0.7, 0.7)  # (as dark as his hammered iron)
	m.metallic = 0.55
	m.roughness = 0.5
	return m


## The torso: padded leather below WAIST (model height), the dark glowing ghost above. The 3D page's file can't keep a
## shader, so it gets the plain padded leather (meta "page_look", used by iron_king_show.gd).
const WAIST := 0.52
const LEGS_SHADER := """
shader_type spatial;
uniform sampler2D leather : source_color, repeat_enable, filter_linear_mipmap;
uniform float waist = 0.52;
uniform float self_glow = 1.2;
uniform vec3 glow : source_color = vec3(0.55, 1.0, 0.72);
varying float h;
void vertex() { h = VERTEX.y; }
void fragment() {
	float leg = 1.0 - smoothstep(waist - 0.02, waist + 0.02, h);
	ALBEDO = mix(vec3(0.05, 0.08, 0.07), texture(leather, UV * 3.0).rgb * 0.8, leg);
	ROUGHNESS = mix(1.0, 0.95, leg);
	EMISSION = glow * 0.2 * (1.0 - leg) + texture(leather, UV * 3.0).rgb * 0.8 * self_glow * leg;
	RIM = 1.0 - leg;
	RIM_TINT = 0.0;
}
"""


static func _legs_padded_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = LEGS_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	if ResourceLoader.exists(PADDED):
		m.set_shader_parameter("leather", load(PADDED))
	m.set_shader_parameter("waist", WAIST)
	m.set_shader_parameter("self_glow", PADDED_GLOW)
	m.set_shader_parameter("glow", GLOW)
	m.set_meta("page_look", _padded_mat())
	return m


## The ghost inside the armour: dark with a pale green glow and a bright rim; alpha < 1 = see-through mist.
static func _ghost_mat(energy: float, alpha := 1.0) -> StandardMaterial3D:
	var g := StandardMaterial3D.new()
	g.albedo_color = Color(0.05, 0.08, 0.07, alpha) if alpha >= 1.0 else Color(0.45, 0.85, 0.62, alpha)
	g.emission_enabled = true
	g.emission = GLOW
	g.emission_energy_multiplier = energy
	g.rim_enabled = true
	g.rim = 1.0
	g.rim_tint = 0.0
	g.roughness = 1.0
	if alpha < 1.0:
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	return g


## The bronze plate pictures, darkened and cooled to old iron (a copy of each paint, so the player's armour stays bronze).
static func _paint_iron(mi: MeshInstance3D) -> void:
	if mi.mesh == null:
		return
	if mi.material_override is StandardMaterial3D:
		mi.material_override = _iron_of(mi.material_override)
		return
	for s in mi.mesh.get_surface_count():
		var m := mi.get_active_material(s)
		if m is StandardMaterial3D:
			mi.set_surface_override_material(s, _iron_of(m))


static func _iron_of(m: StandardMaterial3D) -> StandardMaterial3D:
	var iron := m.duplicate() as StandardMaterial3D
	iron.albedo_color = m.albedo_color * IRON
	iron.metallic = 0.55
	iron.roughness = maxf(iron.roughness, 0.62)
	return iron


## Phase 1: hammer + shield. Phase 2: the greataxe (two hands, no shield).
func arm(which: String) -> void:
	weapons = which
	if dm.dwarf_rig == null:
		return
	if which == "axe":
		dm.set_shield("")
		dm.set_held(AXE)
	else:
		dm.set_held(HAMMER)
		dm.set_shield(SHIELD)
	_iron_weapons.call_deferred()


func _iron_weapons() -> void:
	# The stand-in items give the moves their hand poses (mace, shield, great axe); his own hand-built weapons
	# (tools/asset_forge/builds/iron_king_weapons.py, same layout) are swapped in where their models sit.
	_swap_model(dm.dwarf_rig.grip, OWN_AXE if weapons == "axe" else OWN_HAMMER)
	_swap_model(dm.dwarf_rig.shield_grip, OWN_SHIELD)


func _swap_model(g: Node3D, id: String) -> void:
	for old: Node in g.find_children("*", "Node3D", true, false):
		if not old.scene_file_path.ends_with(".glb") or old.has_meta("king_own") or not (old as Node3D).visible:
			continue  # (the stand-in's model is the loaded .glb scene inside ToolModels' holder)
		var own := Look.forged("items", id)
		if own == null:
			break
		own.transform = (old as Node3D).transform
		if id == OWN_SHIELD:  # (his shield has its own back: placed by its grip bar, face out of the back of his hand)
			own.transform = (old as Node3D).transform * SHIELD_ON_GRIP * Transform3D(Basis(Vector3.UP, -SHIELD_TURN) * Basis(Vector3.RIGHT, -SHIELD_TILT), Vector3.ZERO)
		own.set_meta("king_own", true)
		old.get_parent().add_child(own)
		for mi: MeshInstance3D in own.find_children("*", "MeshInstance3D", true, false):
			mi.layers = DwarfModel.VISUAL_LAYER
		(old as Node3D).visible = false  # (hidden, not freed: freeing it mid-frame left the renderer null materials)
		return
	_paint_iron_all(g)  # (no model file: at least paint the stand-in iron)


func _paint_iron_all(g: Node3D) -> void:
	for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		_paint_iron(mi)


## Plays one attack (ATTACKS): the green warning glow on the weapon during the wind-up, then the blow at 0.40.
func attack(what: String, run := CHARGE_RUN) -> void:
	var a: Array = ATTACKS[what]
	if a[0] != weapons:
		arm(a[0])
	var t: float = a[1]
	busy = t
	_glow_t = t * HIT_AT
	_glow_len = _glow_t
	match what:
		"bash":
			dm.attack(t, false, -1, "shield")
		"slam":
			dm.attack(t, true, -1, "mace")
		"charge":
			dm.dwarf_rig.play_full("b/Shield_Dash", t)
			_charge = t * 0.55
			_charge_speed = run / _charge
		"chop":
			dm.attack(t, false, 0)
		"spin":
			dm.attack(t, true)


func _process(delta: float) -> void:
	busy = maxf(0.0, busy - delta)
	if _glow:
		# grows brighter through the wind-up, flashes at the blow, then fades
		if _glow_t > 0.0:
			_glow_t -= delta
			_glow.light_energy = lerpf(0.4, 3.5, 1.0 - _glow_t / maxf(_glow_len, 0.01))
		else:
			_glow.light_energy = move_toward(_glow.light_energy, 0.0, delta * 8.0)
	if _charge > 0.0:
		_charge -= delta
		global_position -= global_transform.basis.z.normalized() * _charge_speed * delta


## Walking and standing (the dwarf's own walk, played at his speed: m/s in the world).
func walk(speed: float) -> void:
	if dm.dwarf_rig:
		dm.set_motion(speed / SIZE, true, false)
		dm.set_pose(false, false, weapons == "shield" and busy <= 0.0)
