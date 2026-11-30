class_name IronKing
extends Node3D
## The Iron King (F981, owner Nov 28; design: docs/design/combat-and-monsters.md 8.2). Step 1, the MOVES TEST:
## "keep the moves, swap the body". He is a dwarf model (DwarfModel: the dwarf's own skeleton and the moves the owner
## already OK'd on it), twice the dwarf's size, wearing the plate armour painted dark iron as a STAND-IN for his own
## hand-built armour (next step: spiky crown, mist beard, cloak). The ghost shows through: his face and hands glow
## pale green (the ghost shader), and every attack lights a green glow on the weapon during its wind-up (the warning).
##
## No retargeting anywhere (ANIMATION-RULES.md): every move here already plays on the dwarf's skeleton by the names
## the game uses (DwarfRig.ANIMS). His fight brain is IronKingBrain (host only): it hands every computer the same move
## orders, and play() shows them (wind-up, hold, blow, recovery; the floor warnings are IronKingMarks).

const SIZE := 2.0  ## x the dwarf (1.3 m with a helmet) = about 2.6 m (owner's pick)
const WEAR := ["armor_head_ironking", "armor_chest_ironking", "armor_legs_ironking", "armor_feet_ironking"]
const IRON := Color(0.42, 0.43, 0.46)  ## multiplies the bronze pictures: dark, cold iron
const GLOW := Color(0.55, 1.0, 0.72)  ## his ghost light
const UNBLOCKABLE_GLOW := Color(1.0, 0.18, 0.1)  ## the warning of a blow you can only roll out of
const HAMMER := "mace_bronze"  ## (gives the moves their hand pose; his own models are swapped in: _iron_weapons)
const SHIELD := "shield_bronze"
const AXE := "axe_2h_bronze"
const SWORD := "sword_bronze"
const OWN_HAMMER := "ironking_warhammer"  ## his own (assets/models/items/), swapped in over the stand-ins' models
const OWN_SHIELD := "ironking_shield"
const OWN_AXE := "ironking_greataxe"
const OWN_SWORD := "ironking_sword"
## What each of his weapon sets holds: [stand-in in the hand, its hit box kind (HitShapes.WEAPON), his own model]
const ARMS := {
	"shield": [HAMMER, "mace", OWN_HAMMER],
	"axe": [AXE, "axe_2h", OWN_AXE],
	"sword": [SWORD, "sword", OWN_SWORD],
}
const JUDGE_PAST := 0.08  ## s after the blow lands that his weapon still hurts (it is still moving through)
## His own shield's grip bar (its model's origin, the bar along its X, his forearm down its -Y, face +Z) is put on
## the stand-in bronze shield's grip (DwarfFist.SHIELD_GRIP: along its Y, the forearm loops toward its -X), so the
## fist the game already closes round that grip closes round his bar (owner Nov 28: "sits right in his hand").
const SHIELD_ON_GRIP := Transform3D(Basis(Vector3.BACK, -PI / 2.0), DwarfFist.SHIELD_GRIP)
## Then turned to face out to his side (round 3, Nov 29) and its top tipped out away from him, round its grip bar
## (round 5, owner's red line: "the shield is still not in the right place"; turning it round his forearm only
## turned its face, the top stayed upright).
const SHIELD_TURN := 0.38  ## rad (about 22 degrees), round his forearm
const SHIELD_TILT := 0.45  ## rad (about 26 degrees), round the grip bar
## The Greataxe Spin is the dwarf's own spin, and at his size it swept 1.1-1.9 m up: right over a dwarf's head
## (a dwarf's head is about 0.9 m up). So through the sweep he tips the axe this far down round his hand (rad, 12 deg: the sweep then passes about 0.9 m up).
const SPIN_DIP := 0.21
const HAMMER_STUB := 0.12  ## m more of the warhammer's handle below his fist (over the dwarf's stub x his size)
const PADDED := "res://assets/textures/armor/kingapron_col.png"  ## his padded leather under the armour
const MAIL := "res://assets/textures/armor/kingmail_col.png"  ## his chainmail skirt under the thigh plates (tools/art/make_king_mail.py)
const MAIL_NRM := "res://assets/textures/armor/kingmail_nrm.png"
const PADDED_GLOW := 1.2  ## how much the padded leather lights itself (so it never looks like a black hole in shadow)
## The moves' base length (s): IronKing.play sets each stage's speed from it (the move's progress 0..1 through
## the wind-up, the hold, the blow at 0.40 and the recovery, IronKingBrain.MOVES' seconds).
const BASE := 1.0
const BASH_STEP_ON := 0.35  ## s into the recovery the Shield Bash's step still slides on (eases to a stop)
const HOLD_CREEP := 0.015  ## how far the move still creeps on while he holds the wind-up (so it never looks frozen)
const TREMBLE := 0.012  ## m (x his size) he shakes while he holds it: the weight of the blow to come
const SHIELD_MOVES := ["bash", "charge"]  ## the shield glows for these, the weapon for the rest

signal struck(order: Dictionary)  ## the blow of a move order lands now (the end of its swing)
signal hit(order: Dictionary, who: HitShapes)  ## his weapon (shield, body) touched someone's hurt bubbles in this swing
signal changed_phase(phase: int)

enum Stage { NONE, FADE, WINDUP, HOLD, STRIKE, AGAIN, RECOVER }

var dm: DwarfModel
var weapons := ""  ## "shield" (hammer + shield), "axe" (greataxe) or "sword" (phase 3)
var busy := 0.0  ## s the move order still plays
var stage := Stage.NONE
var rage := false  ## phase 3: the ghost glow pours out of him
var marks: IronKingMarks  ## his floor warnings (and phase 3's fire rings)
var _o := {}  ## the move order playing now (IronKingBrain.order)
var _left := 0.0  ## s left in this stage
var _glow: OmniLight3D  ## on the weapon
var _shield_glow: OmniLight3D
var _body_glow: OmniLight3D  ## phase 3
var _lit: OmniLight3D  ## the one glowing for this attack
var _glow_t := 0.0  ## s left of the warning glow
var _glow_len := 0.0
var _run_from := Vector3.ZERO  ## the Shield Charge's / the lunge's start
var _blow := 0  ## which blow of the combo is swinging (0 = the first)
var _judge := 0.0  ## s his weapon still hurts this swing
var _hit_now := {}  ## HitShapes already hit by this swing (once each)


func _init() -> void:
	name = "IronKing"
	scale = Vector3.ONE * SIZE
	dm = DwarfModel.new()
	dm.name = "King"
	add_child(dm)
	dm.ready.connect(_dress, CONNECT_ONE_SHOT)
	marks = IronKingMarks.new()
	marks.name = "Marks"
	marks.top_level = true  # (on the floor in world metres, not scaled with him)
	add_child(marks)


func _dress() -> void:
	if dm.dwarf_rig == null:
		return
	var before := {}  # (the armour's meshes are moved onto the skeleton when he puts it on: the new ones are the armour)
	for mi: MeshInstance3D in dm.find_children("*", "MeshInstance3D", true, false):
		before[mi] = true
	dm.dwarf_rig.set_wear(WEAR)
	if dm.dwarf_rig.fist:  # (his hands are 2x a dwarf's: the room on the handles too)
		dm.dwarf_rig.fist.grip_scale = SIZE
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
	# (the glows are his own children, moved to the hands every frame: a weapon swap frees what the hands hold)
	_glow = OmniLight3D.new()
	_glow.light_color = GLOW
	_glow.omni_range = 1.6
	_glow.light_energy = 0.0
	_shield_glow = _glow.duplicate() as OmniLight3D
	_shield_glow.omni_range = 2.0
	_body_glow = _glow.duplicate() as OmniLight3D
	_body_glow.omni_range = 3.0
	_body_glow.position = Vector3(0, 0.8, 0)
	for l: OmniLight3D in [_glow, _shield_glow, _body_glow]:
		add_child.call_deferred(l)  # (he is still being set up)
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


## Phase 1: hammer + shield. Phase 2: the greataxe (two hands, no shield). Phase 3: the sword (one hand, no shield).
func arm(which: String) -> void:
	weapons = which
	if dm.dwarf_rig == null:
		return
	dm.set_held(ARMS[which][0])
	if dm.dwarf_rig.fist:  # (owner Nov 30: "he's holding it by the tip": a bit of the handle shows below his fist)
		dm.dwarf_rig.fist.stub_more = HAMMER_STUB if which == "shield" else 0.0
	dm.set_shield(SHIELD if which == "shield" else "")
	_iron_weapons.call_deferred()


func _iron_weapons() -> void:
	# The stand-in items give the moves their hand poses (mace, shield, great axe, sword); his own hand-built weapons
	# (tools/asset_forge/builds/iron_king_weapons.py, same layout) are swapped in where their models sit.
	_swap_model(dm.dwarf_rig.grip, ARMS[weapons][2])
	if weapons == "shield":
		_swap_model(dm.dwarf_rig.shield_grip, OWN_SHIELD)
	# His hit boxes, measured on HIS weapons now in his hands (owner Nov 29: "every blow must use the real weapon
	# hitbox"; the dwarf's own fitting measured the hidden stand-ins).
	var hs := dm.hit_shapes
	if hs:
		hs.weapon_box(dm.dwarf_rig.grip, ARMS[weapons][1])
		if weapons == "shield":
			hs.weapon_box(dm.dwarf_rig.shield_grip, "shield", "shield")
		else:
			hs.remove("shield")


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


## Plays one move order from the host (IronKingBrain.order), the same on every computer. Owner, Nov 29: "because
## he's big, I want his attacks to be telegraphed. And a little bit slower." So every attack:
##   WINDUP  the dwarf's own move, played up to the top of its wind-up (a low warning sound, the weapon starts to glow,
##           the blow's shape appears on the floor and fills up from him outward)
##   HOLD    he holds it there, shaking with the weight (a sharp sting sound, the glow at its brightest)
##   STRIKE  the blow (slower than a dwarf's), landing when the floor shape is full: `struck`
##   RECOVER a long, heavy recovery: your chance to hit back
## (A Fade and Rush first breaks into ghost dots and gathers again near you: FADE.)
func play(o: Dictionary) -> void:
	if dm.dwarf_rig == null:
		return
	_o = o
	global_position = o.pos if o.what != "rush" else o.get("from", o.pos)
	if o.what != "rush":  # (the rush turns once he is gone: IronKingFade)
		rotation.y = float(o.yaw)
	busy = IronKingBrain.length(o)
	if o.what == "phase":
		_change_phase(o)
		return
	var want := String(IronKingBrain.MOVES[o.what].arms)
	if want != weapons:
		arm(want)
	_blow = 0
	_lit = _shield_glow if o.what in SHIELD_MOVES else _glow
	# (a blow you can't block glows RED instead of green: owner Nov 30, the floor's red mark is gone)
	_lit.light_color = UNBLOCKABLE_GLOW if IronKingBrain.unblockable(o.what) else GLOW
	if float(o.get("fade", 0.0)) > 0.0:
		_begin(Stage.FADE, float(o.fade))
		_fade_to(o.pos, float(o.fade))
	else:
		_begin(Stage.WINDUP, float(o.windup))


func _begin(s: Stage, seconds: float) -> void:
	stage = s
	_left = seconds
	var m: Dictionary = IronKingBrain.MOVES.get(_o.get("what", ""), {})
	var rig := dm.dwarf_rig
	match s:
		Stage.WINDUP:
			dm.swinging = true
			_start_move(String(m.anim))
			_rate(float(m.peak), seconds)
			var tell := IronKingBrain.tell(_o)  # (no floor shapes: owner Nov 30, "we can do without it")
			_glow_t = tell + float(_o.strike)
			_glow_len = _glow_t
			Sfx.play("warn_ghost", global_position + Vector3.UP * 2.0, 2.0, 0.7)  # (lower: he is big)
		Stage.HOLD:
			_rate(HOLD_CREEP, seconds)
			Sfx.play("warn_ghost_sting", global_position + Vector3.UP * 2.0, 0.0, 0.8)
		Stage.STRIKE:
			dm.position = Vector3(0.0, dm.position.y, 0.0)
			_rate(IronKingBrain.hit_at(_o.what) - float(m.peak) - HOLD_CREEP, seconds)
			_run_from = global_position
			_judge = seconds + JUDGE_PAST
			_hit_now.clear()
			if dm.hit_shapes:  # (red in F9 while it can hurt)
				for part: String in m.hurts:
					dm.hit_shapes.flash(part, 0.0, _judge)
			Sfx.play("swing_heavy", global_position + Vector3.UP * 1.5, 0.0, 0.75)
			if rig.grip and _o.what != "charge":
				WeaponTrail.follow(rig.grip, seconds + 0.1, Color(0.8, 1.0, 0.85, 0.8))
		Stage.AGAIN:  # the combo's next blow: its own quick wind-up (no hold), then STRIKE again
			_blow += 1
			_start_move(String(m.anim))
			_rate(float(m.peak) + HOLD_CREEP, seconds)
			_glow_t = seconds + float(_o.strike)
			_glow_len = _glow_t
			Sfx.play("warn_ghost_sting", global_position + Vector3.UP * 2.0, 0.0, 0.9)
		Stage.RECOVER:
			_rate(1.0 - IronKingBrain.hit_at(_o.what), seconds)
		Stage.NONE:
			rig.set_swing_rate(1.0)
			dm.swinging = false
			dm.position = Vector3(0.0, dm.position.y, 0.0)


## The move's own clip (no new clips: the dwarf's moves the owner already OK'd).
func _start_move(anim: String) -> void:
	var rig := dm.dwarf_rig
	match anim:
		"bash": rig.attack(BASE, false, "shield")
		"smash": rig.attack(BASE, true, "mace")
		"great_chop": rig.attack(BASE, false, "axe_2h", 0)
		"great_spin": rig.attack(BASE, true, "axe_2h")
		"dash": rig.play_full("b/Shield_Dash", BASE)
		"slash": rig.attack(BASE, false, "sword", _blow)  # (the dwarf's own sword combo: hit 1, then hit 2)
		# (the lunge: an upright one-arm thrust on his upper body, his legs stepping it forward (walk()), the blade
		# aimed at a dwarf's chest where he lands (_aim_sword); owner Nov 30: Sword_Dash "bends too much, kneeling,
		# you can't see his hands, his feet are weird")
		"sword_dash": rig.play_upper("stab", BASE)


## This stage moves the clip on by `share` (of BASE) in `seconds`.
func _rate(share: float, seconds: float) -> void:
	dm.dwarf_rig.set_swing_rate(share * BASE / maxf(seconds, 0.01))


## The blow lands: the sound, the order to judge who it reached, phase 3's fire ring.
func _land() -> void:
	var what := String(_o.what)
	var at := IronKingBrain.ring_spot(_o)
	match what:
		"slam": Sfx.play("hit_warhammer", at, 4.0, 0.7); Sfx.play("dig_rock", at, 2.0, 0.6)
		"bash", "charge": Sfx.play("shell_clank", at, 2.0, 0.7)
		"slash", "lunge", "rush": Sfx.play("hit", at, 3.0, 0.75)  # (the plain "hit" is the sword landing)
		_: Sfx.play("hit_axe_2h", at, 3.0, 0.75)
	struck.emit(_o)
	if _o.get("rings", false):
		marks.fire_ring(at, IronKingBrain.RING_RADIUS, IronKingBrain.RING_TIME)


## The Fade and Rush (phase 3): he dissolves into tiny ghost dots, they fly to `to` (behind you) and he gathers there
## out of them (IronKingFade; owner Nov 30: "like ghosts").
var fading: IronKingFade  ## the dissolve playing now (the 3D page records it)


func _fade_to(to: Vector3, seconds: float) -> void:
	Sfx.play("ghost_notice", global_position + Vector3.UP, 2.0, 0.7)
	var yaw := float(_o.yaw)
	fading = IronKingFade.play(self, to, yaw, seconds, func() -> void:
		global_position = to
		rotation.y = yaw)


## The phase changes (no harm meanwhile; owner Nov 29): he dissolves into tiny ghost dots, they fly off, and he gathers
## out of them somewhere else (the order's `to`) holding his next weapon: 2 = the greataxe, 3 = the sword, in ghost
## rage (owner Nov 30: "he just disappears and appears, not like a ghost": IronKingFade).
func _change_phase(o: Dictionary) -> void:
	stage = Stage.NONE
	var p := int(o.phase)
	changed_phase.emit(p)
	var to: Vector3 = o.get("to", global_position)
	var yaw := float(o.yaw)
	Sfx.play("ghost_notice", global_position + Vector3.UP, 3.0, 0.6)
	fading = IronKingFade.play(self, to, yaw, IronKingBrain.CHANGE_TIME * 0.75, func() -> void:
		global_position = to
		rotation.y = yaw)
	var t := create_tween()
	t.tween_interval(IronKingBrain.CHANGE_TIME * 0.75 * (IronKingFade.OUT + IronKingFade.FLY) + 0.05)
	t.tween_callback(func() -> void:  # (as he starts to show again: his hit box is measured on what shows)
		arm("sword" if p == IronKingBrain.Phase.RAGE else "axe")
		Sfx.play("clink", global_position + Vector3.UP * 2.0, 2.0, 0.6)
		if p == IronKingBrain.Phase.RAGE:
			_rage())


## Phase 3: the ghost glow pours out of him.
func _rage() -> void:
	rage = true
	Ghost._dots(get_parent(), global_position, global_position, dm, false)
	Sfx.play("boss_notice", global_position + Vector3.UP * 2.0, 4.0, 0.7)
	var t := create_tween()
	t.tween_property(_body_glow, "light_energy", 6.0, 0.6)
	t.tween_property(_body_glow, "light_energy", 1.8, 1.2)


## Back to phase 1 (the moves test loops): hammer and shield in hand, no rage.
func revive() -> void:
	rage = false
	if _body_glow:
		_body_glow.light_energy = 0.0
	_begin(Stage.NONE, 0.0)
	busy = 0.0
	weapons = ""
	arm("shield")


func _process(delta: float) -> void:
	busy = maxf(0.0, busy - delta)
	_dip_axe()
	_face_shield()
	_keep_feet_up(delta)
	if _glow and _glow.is_inside_tree() and dm.dwarf_rig:
		_glow.global_position = dm.dwarf_rig.grip.global_transform * Vector3(0, 0.6, 0)
		_shield_glow.global_position = dm.dwarf_rig.shield_grip.global_position
	if _glow_t > 0.0 and _lit:  # brighter through the wind-up, flashes at the blow, then fades
		_glow_t -= delta
		var k := 1.0 - _glow_t / maxf(_glow_len, 0.01)
		_lit.light_energy = lerpf(0.2, 2.2, k * k)  # (was 4.5: it washed out his hands and beard)
	else:
		for l: OmniLight3D in [_glow, _shield_glow]:
			if l:
				l.light_energy = move_toward(l.light_energy, 0.0, delta * 8.0)
	if rage and _body_glow and stage != Stage.NONE:
		_body_glow.light_energy = 1.8 + 0.4 * sin(Time.get_ticks_msec() * 0.006)
	if stage == Stage.NONE:
		return
	_left -= delta
	match stage:
		Stage.HOLD:  # shaking with the weight of the blow to come
			dm.position = Vector3(randf_range(-1, 1) * TREMBLE, dm.position.y, randf_range(-1, 1) * TREMBLE)
		Stage.STRIKE, Stage.RECOVER:
			if _o.has("run"):  # the charge, the lunge, the bash's step: straight on the way he faces
				var strike := float(_o.strike)
				var t := strike - _left if stage == Stage.STRIKE else strike + float(_o.recover) - _left
				var bash := String(_o.what) == "bash"
				# (the bash's step: fast at first, then it slows and settles into the recovery; owner Nov 30: 1 m in
				# 0.2 s "teleports, not walking")
				var u := clampf(t / maxf(strike + (BASH_STEP_ON if bash else 0.0), 0.01), 0.0, 1.0)
				var k := 1.0 - pow(1.0 - u, 3.0) if bash else u
				global_position = _run_from + IronKingBrain.forward(_o) * float(_o.run) * k
	if _judge > 0.0:
		_judge -= delta
		_judge_blow()
	if _left > 0.0:
		return
	match stage:
		Stage.FADE: _begin(Stage.WINDUP, float(_o.windup))
		Stage.WINDUP: _begin(Stage.HOLD, float(_o.hold))
		Stage.HOLD: _begin(Stage.STRIKE, float(_o.strike))
		Stage.AGAIN: _begin(Stage.STRIKE, float(_o.strike))
		Stage.STRIKE:
			_land()
			if _blow + 1 < int(_o.get("combo", 1)):
				_begin(Stage.AGAIN, float(_o.gap))
			else:
				_begin(Stage.RECOVER, float(_o.recover))
		Stage.RECOVER: _begin(Stage.NONE, 0.0)


## Who his weapon touches in this swing (owner Nov 29: "every blow must use the real weapon hitbox"). Every
## computer checks this for its own player (the same move order plays the same everywhere) and asks the host for
## the damage; each one is hit once per swing.
func _judge_blow() -> void:
	var mine := dm.hit_shapes
	if mine == null or _o.is_empty() or _o.what == "phase":
		return
	mine.sync()  # (where his weapon is this very frame)
	var hurts: Array = IronKingBrain.MOVES[_o.what].hurts
	for n: Node in get_tree().get_nodes_in_group(HitShapes.GROUP):
		var other := n as HitShapes
		if other == mine or _hit_now.has(other) or not other.is_visible_in_tree():
			continue
		other.sync()
		if mine.touches(hurts, other):
			_hit_now[other] = true
			hit.emit(_o, other)


## The whole-body clips (Shield_Dash, Sword_Dash) crouch the hips 40 cm down, made for long human legs: a dwarf's
## short legs can't bend that far, so his feet went into the floor (owner Nov 29: "he sinks into the floor in the
## Shield Charge"). So every frame he is lifted just enough that his lowest foot stays where it is when he stands.
var _foot_rest := INF  ## his lowest foot bone above his feet spot, standing (m, world)


func _keep_feet_up(delta: float) -> void:
	var rig := dm.dwarf_rig
	if rig == null:
		return
	var low := INF
	for b: String in ["shin_l", "shin_r"]:  # (the hit bubbles read the shaped dwarf's bones; the skeleton outside its update is the pack's human)
		var p := dm.hit_shapes.get_part(b) if dm.hit_shapes else null
		if p and p.read:
			low = minf(low, p.pb.y)
	if low == INF:
		return
	low -= global_position.y + dm.position.y * SIZE  # (where the foot would be without our lift)
	if stage == Stage.NONE and busy <= 0.0:
		_foot_rest = low if _foot_rest == INF else minf(low, _foot_rest + delta * 0.5)  # (down at once, up slowly: a step's raised foot never counts)
	var whole: bool = stage != Stage.NONE and IronKingBrain.MOVES.get(_o.get("what", ""), {}).get("anim", "") == "dash"
	var lift := maxf(0.0, _foot_rest - low) if _foot_rest < INF and whole else 0.0  # (the swings only tip a foot)
	dm.position.y = lift / SIZE


var _shield_node: Node3D
var _shield_base := Transform3D.IDENTITY


## The Shield Charge (owner Nov 30: "his shield is sideways when he's doing the charge"): the dash clip holds it out
## to his side (where it hangs when he stands). Through the charge it turns round its grip bar until its face looks
## the way he runs: in through the wind-up, held through the blow, back through the recovery. (Its hit box rides on
## its model, so it turns too.)
func _face_shield() -> void:
	var k := 0.0
	if String(_o.get("what", "")) == "charge":
		match stage:
			Stage.WINDUP: k = 1.0 - _left / maxf(float(_o.windup), 0.01)
			Stage.HOLD, Stage.STRIKE: k = 1.0
			Stage.RECOVER: k = _left / maxf(float(_o.recover), 0.01)
	k = ease(clampf(k, 0.0, 1.0), -2.0)
	if _shield_node and not is_instance_valid(_shield_node):
		_shield_node = null
	if k <= 0.0:
		if _shield_node:
			_shield_node.transform = _shield_base
			_shield_node = null
		return
	if _shield_node == null:
		for n: Node in dm.dwarf_rig.shield_grip.find_children("*", "Node3D", true, false):
			if n.has_meta("king_own") and (n as Node3D).visible:
				_shield_node = n
				_shield_base = _shield_node.transform
				break
		if _shield_node == null:
			return
	_shield_node.transform = _shield_base
	var g := _shield_node.global_transform
	var face := g.basis.z.normalized()  # (his shield's painted front: +Z of its model)
	var want := IronKingBrain.forward(_o)
	var turn := Quaternion(face, want.normalized())
	g.basis = Basis(Quaternion.IDENTITY.slerp(turn, k)) * g.basis
	_shield_node.global_transform = g


var _dip_node: Node3D
var _dip_base := Transform3D.IDENTITY


## The Spin's low sweep (SPIN_DIP): every frame the axe starts from where the clip holds it, then tips down round his
## hand (eases in through the first part of the blow, back up through the recovery).
func _dip_axe() -> void:
	var what := String(_o.get("what", ""))
	var anim: String = IronKingBrain.MOVES.get(what, {}).get("anim", "")
	var sword := anim in ["slash", "sword_dash"]
	var axe: bool = stage != Stage.NONE and (anim in ["great_chop", "great_spin"] or sword)
	var k := 0.0
	if what == "spin":
		match stage:
			Stage.STRIKE: k = clampf(1.0 - _left / maxf(float(_o.strike), 0.01), 0.0, 1.0) * 2.0
			Stage.RECOVER: k = clampf(_left / maxf(float(_o.recover), 0.01), 0.0, 1.0) * 2.0 - 1.0
	k = clampf(k, 0.0, 1.0)
	if not axe:
		if _dip_node:
			if is_instance_valid(_dip_node):
				_dip_node.transform = _dip_base
			_dip_node = null
		return
	var g := dm.dwarf_rig.grip
	if _dip_node == null:
		for n: Node in g.find_children("*", "Node3D", true, false):
			if n.has_meta("king_own") and (n as Node3D).visible:
				_dip_node = n
				_dip_base = _dip_node.transform
				break
		if _dip_node == null:
			return
	_dip_node.transform = _dip_base
	var wp := dm.hit_shapes.get_part("weapon") if dm.hit_shapes else null
	var hand := g.global_position
	if k > 0.0:
		var d := (_axe_tip(wp) - hand).normalized()
		var axis := d.cross(Vector3.UP)
		if axis.length() > 0.1:
			_turn_axe(axis.normalized(), -SPIN_DIP * ease(k, -2.0), hand)
	if what == "spin" and stage == Stage.RECOVER:
		_flat_blades(wp, hand)
	if what == "spin" and stage == Stage.RECOVER:
		_flat_axe(wp, hand)
	if anim == "sword_dash":
		_aim_sword(wp, hand)
	_clear_head(wp, hand, sword)


## The Spin's end (owner Nov 30: "at the very end, for a brief moment, his axe is facing the wrong way"): coming out
## of the sweep the clip turns the head a quarter round the haft while the haft still lies level in front of him, so
## the blades stood on end, edges up and down. So while the haft is low, the head rolls round it to keep its blades
## flat (edges out the way it swept); as he lifts the haft the clip's own turn comes back, and it is gone at the end.
func _flat_blades(wp: HitShapes.Part, hand: Vector3) -> void:
	var haft := _axe_tip(wp) - hand
	if haft.length() < 0.1:
		return
	haft = haft.normalized()
	var w := (1.0 - absf(haft.y)) * clampf(_left / maxf(float(_o.recover) * 0.4, 0.01), 0.0, 1.0)
	var face := _dip_node.global_basis.z  # (the blades' flat side: the model's +Z; haft +Y, blades out along X)
	face = (face - haft * face.dot(haft)).normalized()
	var up := Vector3.UP - haft * haft.y
	if up.length() < 0.05 or w <= 0.0:
		return
	up = up.normalized() * signf(face.dot(Vector3.UP) + 0.0001)
	_turn_axe(haft, face.signed_angle_to(up, haft) * w, hand)


## The Spin's follow-through (owner Nov 30: "at the very end of the spin, for a brief moment, his axe is facing the
## wrong way"): the clip turns the head a quarter round the haft while the haft still lies level in front of him, so
## the blades stood on edge, pointing up and down. Now, while the haft is level, the head rolls round it to keep its
## blades flat (edges out front), letting go as he lifts the haft again and through the end of the recovery.
func _flat_axe(wp: HitShapes.Part, hand: Vector3) -> void:
	var h := _axe_tip(wp) - hand
	if h.length() < 0.1:
		return
	h = h.normalized()
	var w := clampf((1.0 - absf(h.y)) * 1.5, 0.0, 1.0) * clampf(_left / maxf(float(_o.recover) * 0.4, 0.01), 0.0, 1.0)
	if w <= 0.0:
		return
	# (the model: blades along its X; of the other two, the one along the haft is the haft, the last is the blades' face)
	var b := _dip_node.global_basis.orthonormalized()
	var face := b.z if absf(b.y.dot(h)) > absf(b.z.dot(h)) else b.y
	face = (face - h * face.dot(h)).normalized()
	var up := Vector3.UP - h * h.y
	if up.length() < 0.05:
		return
	up = up.normalized()
	if face.dot(up) < 0.0:  # (a double-bit head looks the same either way up)
		up = -up
	_turn_axe(h, face.signed_angle_to(up, h) * w, hand)


## The Lunge (owner Nov 30: in the whole-body dash "he bends too much, kneeling, you can't see his hands, his feet are
## weird"): now a straight punch (the spear's thrust) on his upper body, his legs stepping it, and the blade turned
## round his hand to point at where the blow lands, at a dwarf's chest height (he is twice as tall: he stabs down):
## in through the wind-up, held through the blow, back after.
const THRUST_AT := 0.9  ## m above the floor: a dwarf's chest


func _aim_sword(wp: HitShapes.Part, hand: Vector3) -> void:
	var k := 0.0
	match stage:
		Stage.WINDUP: k = 1.0 - _left / maxf(float(_o.windup), 0.01)
		Stage.HOLD, Stage.STRIKE: k = 1.0
		Stage.RECOVER: k = _left / maxf(float(_o.recover), 0.01)
	k = ease(clampf(k, 0.0, 1.0), -2.0)
	if k <= 0.0:
		return
	var d := (_axe_tip(wp) - hand).normalized()
	var aim := IronKingBrain.aim(_o)
	var spot: Vector3 = (_o.pos as Vector3) + (aim.dir as Vector3) * float(aim.far)
	spot.y = global_position.y + THRUST_AT
	var flat := (spot - hand) * Vector3(1, 0, 1)
	var ahead := IronKingBrain.forward(_o)
	if flat.dot(ahead) < 0.8:  # (he is already on it: point ahead and down)
		spot = hand + ahead * 0.8 + Vector3.DOWN * maxf(0.0, hand.y - spot.y)
	var want := (spot - hand).normalized()
	var turn := Quaternion(d, want).slerp(Quaternion.IDENTITY, 1.0 - k)
	var axis := turn.get_axis()
	if axis.is_finite() and absf(turn.get_angle()) > 0.001:
		_turn_axe(axis.normalized(), turn.get_angle(), hand)


## Where the axe's head is now (world).
func _axe_tip(wp: HitShapes.Part) -> Vector3:
	return wp.node.global_transform * wp.local.origin if wp else _dip_node.global_transform * Vector3(0, 1, 0)


func _turn_axe(axis: Vector3, angle: float, hand: Vector3) -> void:
	var turn := Transform3D(Basis(axis, angle), Vector3.ZERO)
	_dip_node.global_transform = Transform3D(Basis.IDENTITY, hand) * turn * Transform3D(Basis.IDENTITY, -hand) * _dip_node.global_transform


## The great swings were made for a human: on him the haft went right through his neck in the Chop's wind-up (owner
## Nov 29). So where the haft (hand to axe head) passes through his neck or head, it tips out round
## his hand just enough to pass beside them (his head bubble, HAFT outside it).
const HAFT := 0.12  ## m (world): half the haft's thickness and a little room, outside his head bubble


## The sword (owner Nov 30: "on the second slash his sword is literally in his body, the tip shows behind his head"):
## the dwarf's backhand brings the blade back across his own chest, and his big sword is long enough to go through
## him. So for the sword the whole blade (hand to point) keeps out of his head, neck and body too.
const BLADE := 0.1  ## m (world): half the blade's width and a little room, outside his body bubble


func _clear_head(wp: HitShapes.Part, hand: Vector3, sword := false) -> void:
	var hp := dm.hit_shapes.get_part("head") if dm.hit_shapes else null
	var bp := dm.hit_shapes.get_part("body") if dm.hit_shapes else null
	if hp == null or bp == null or not hp.read or not bp.read:
		return
	# (the head ball and the neck between it and the top of the body; the bubbles read the shaped dwarf's bones)
	var head_at := hp.pa + (hp.pb - hp.pa) * hp.ta
	var chest_top := bp.pa + (bp.pb - bp.pa) * bp.tb
	var spots := [head_at, head_at.lerp(chest_top, 0.5)]
	var clear := [hp.r + HAFT, hp.r * 0.8 + HAFT]
	if sword:
		var hips := bp.pa + (bp.pb - bp.pa) * bp.ta
		for i in 4:
			spots.append(hips.lerp(chest_top, (i + 0.5) / 4.0))
			clear.append(bp.r + BLADE)
	for _try in (4 if sword else 2):  # (once more: after tipping away from the neck it may still be near the head)
		var tip := _axe_tip(wp)
		if sword:  # (the hit box's middle: the point is as far again)
			tip = hand + (tip - hand) * 2.0
		var d := tip - hand
		var length := d.length()
		if length < 0.1:
			return
		d /= length
		var worst := 0.0
		var away := Vector3.ZERO
		var along := 0.0
		for n in spots.size():
			var p: Vector3 = spots[n]
			var t := clampf((p - hand).dot(d), 0.0, length)
			var off := hand + d * t - p
			var need := float(clear[n]) - off.length()
			if need > worst and t > 0.05:
				worst = need
				away = off.normalized() if off.length() > 0.01 else Vector3.UP.cross(d).normalized()
				along = t
		if worst <= 0.0:
			return
		var axis := d.cross(away)
		if axis.length() < 0.01:
			return
		_turn_axe(axis.normalized(), minf(worst / along, 0.7), hand)


## Walking and standing (the dwarf's own walk, played at his speed: m/s in the world).
func walk(speed: float) -> void:
	if stage in [Stage.STRIKE, Stage.RECOVER] and _o.has("run") and String(_o.what) in ["lunge", "rush"]:
		# (the lunge's legs step him forward through the blow, then settle)
		speed = float(_o.run) / maxf(float(_o.strike), 0.01) if stage == Stage.STRIKE else 0.0
	if dm.dwarf_rig:
		dm.set_motion(speed / SIZE, true, false)
		dm.set_pose(false, false, weapons == "shield" and busy <= 0.0)
