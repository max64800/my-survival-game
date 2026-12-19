class_name DwarfModel
extends Node3D
## The dwarf's body. Normally the real rigged, animated dwarf (DwarfRig, src/player/dwarf_rig.gd).
## The old placeholder made of simple shapes is still here as a backup: -- art=shapes
## Faces -Z (Godot's "forward").
## The right arm holds the pickaxe and can swing; the left hand holds the lantern.

signal swing_impact  ## the pickaxe just hit (time to dig)
signal reacted(what: String, duration: float)  ## a reaction played (the Dwarf sends it to co-op friends)

const SKIN := Color(0.93, 0.72, 0.58)
const BEARD := Color(0.72, 0.33, 0.14)
const TUNIC := Color(0.25, 0.38, 0.55)
## Shirt colors, so co-op friends look different: host blue, then red, green, gold.
const TUNICS := [Color(0.25, 0.38, 0.55), Color(0.6, 0.22, 0.2), Color(0.25, 0.48, 0.25), Color(0.7, 0.55, 0.2)]

var tunic := TUNIC
## Which look: "dwarf" (the real rigged dwarf, default), "shapes" (boxes and spheres) or
## "quaternius" (an older CC0 test model from assets/art_candidates). Command line: -- art=shapes
static var art := "dwarf"
var dwarf_rig: DwarfRig
const CombatPose=preload("res://src/player/dwarf_combat_pose.gd")
var combat_pose:CombatPose
var _worn_visuals:Array=[]
var _loaded_visual:=true

func _prepare_pose() -> void:
	if combat_pose:combat_pose.configure(_held,"" if _shield=="?" else _shield,_worn_visuals)

func _trail_socket() -> Node3D:
	return combat_pose.tool(_hand) if combat_pose else _hand

var player_motion := true  # Shared enemy rigs keep their own timing and carry poses.
var face := ""  ## (F737) which head this dwarf wears (DwarfFace); "" = the rig's own default (a test's face=)
const RIG_PATH := "res://assets/art_candidates/quaternius_adventurer.glb"
var rig: Node3D
var anim: AnimationPlayer
var _rig_anim := ""
const LEATHER := Color(0.33, 0.21, 0.12)
const METAL := Color(0.6, 0.6, 0.63)

var right_arm: Node3D  ## shoulder pivot, rotates on X to swing
var left_hand: Node3D  ## where the lantern hangs
var hip: Node3D  ## follows the hips: the Hip Lantern hangs from the belt here (F562)
const HIP_OUT := 0.26  ## the belt's side, from the middle of the hips (metres)
const HIP_BACK := 0.0  ## a little behind the side, out of the shield's way
var swinging := false
var _mats := {}
var _hand: Node3D  ## what the right hand holds
var _held := "?"
var whoosh_db := 0.0  ## F1242: extra loudness for the swing whoosh (a King's Guard's, heard from a few metres off: +8 dB)
var hit_shapes: HitShapes  ## the hurt bubbles and the weapon's hit box (HitShapes; F9 shows them)


## Dwarf bodies live on their own visual layer (layer 2). Lanterns don't let this
## layer cast shadows, so a dwarf never blocks their own lantern light.
const VISUAL_LAYER := 2
## How a tool sits in the rigged dwarf's right hand (handle through the fist): the base grip. DwarfRig.GRIPS turns
## each tool from here per animation (the pick's points and the axe's blade into the swing).
static var hand_tool_rot := Vector3(PI / 2.0, 0, 0)  ## tool "up" = the hand bone's Z (the thumb side)
static var hand_tool_pos := Vector3(0, 0.08, 0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		# Detach geometry while its materials are still alive. Freeing a dressed model directly can
		# otherwise leave the rendering server looking up a deleted surface or override material.
		for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			mesh.mesh = null
			mesh.material_overlay = null
			mesh.material_override = null


func _ready() -> void:
	if art == "dwarf":
		_build_dwarf_rig()
		return
	if art == "quaternius" and ResourceLoader.exists(RIG_PATH):
		_build_rig()
		return
	# Legs
	for x in [-0.13, 0.13]:
		_part(_cyl(0.09, 0.11, 0.36), LEATHER, Vector3(x, 0.18, 0))
		_part(_box(Vector3(0.18, 0.1, 0.28)), LEATHER.darkened(0.3), Vector3(x, 0.05, -0.04))
	# Body, belt
	_part(_capsule(0.33, 0.78), tunic, Vector3(0, 0.68, 0))
	_part(_cyl(0.34, 0.34, 0.08), LEATHER, Vector3(0, 0.55, 0))
	_part(_box(Vector3(0.12, 0.09, 0.04)), Color(0.85, 0.7, 0.3), Vector3(0, 0.55, -0.34))
	# Head, nose, eyes
	_part(_sphere(0.2), SKIN, Vector3(0, 1.12, 0))
	_part(_sphere(0.065), SKIN.darkened(0.08), Vector3(0, 1.1, -0.2))
	for x in [-0.075, 0.075]:
		_part(_sphere(0.025), Color(0.08, 0.06, 0.05), Vector3(x, 1.16, -0.18))
	# Beard: a big wedge hanging from the chin
	var beard := _part(_cyl(0.2, 0.05, 0.42), BEARD, Vector3(0, 0.88, -0.17))
	beard.rotation.x = deg_to_rad(-12)
	_part(_sphere(0.16), BEARD, Vector3(0, 1.0, -0.12))
	# Helmet with a nose guard
	var helm := _part(_hemisphere(0.23), METAL, Vector3(0, 1.17, 0))
	helm.scale = Vector3(1, 0.9, 1)
	_part(_box(Vector3(0.04, 0.14, 0.03)), METAL, Vector3(0, 1.15, -0.22))
	# Arms
	right_arm = Node3D.new()
	right_arm.position = Vector3(0.38, 0.95, 0)
	add_child(right_arm)
	_part(_capsule(0.08, 0.5), tunic, Vector3(0, -0.22, 0), right_arm)
	_part(_sphere(0.08), SKIN, Vector3(0, -0.47, 0), right_arm)
	_hand = Node3D.new()
	_hand.position = Vector3(0, -0.47, 0)
	_hand.rotation.x = deg_to_rad(-90)
	right_arm.add_child(_hand)
	set_held("")
	var left_arm := Node3D.new()
	left_arm.position = Vector3(-0.38, 0.95, 0)
	left_arm.rotation.x = deg_to_rad(-35)
	add_child(left_arm)
	_part(_capsule(0.08, 0.5), tunic, Vector3(0, -0.22, 0), left_arm)
	_part(_sphere(0.08), SKIN, Vector3(0, -0.47, 0), left_arm)
	left_hand = Node3D.new()
	left_hand.position = Vector3(0, -0.55, 0)
	left_arm.add_child(left_hand)
	hip = Node3D.new()
	hip.position = Vector3(0, 0.55, 0)  # the belt
	add_child(hip)
	_rest()


## Where the Hip Lantern's belt loop sits (world space): the belt at the left-hand side, a little behind.
func hip_point() -> Vector3:
	var b := global_basis.orthonormalized()
	if combat_pose and combat_pose.action!="":
		return combat_pose.belt_mount.global_position+combat_pose.body.global_basis*Vector3(-HIP_OUT,0.,HIP_BACK)
	var side := -1.0 if to_local(left_hand.global_position).x < 0.0 else 1.0
	return hip.global_position + b * Vector3(side * HIP_OUT, 0.0, HIP_BACK)


## Working on a build site with the Build Hammer: the same strong overhead swing, but it hits nothing.
func work(duration: float) -> void:
	if swinging or dwarf_rig == null:
		return
	swinging = true
	dwarf_rig.play_upper("dig", duration)
	get_tree().create_timer(duration).timeout.connect(func(): swinging = false)


## Swing the pickaxe: wind up, strike (emits swing_impact), recover.
func swing(duration: float) -> void:
	if swinging:
		return
	swinging = true
	if dwarf_rig:
		_prepare_pose()
		if combat_pose:combat_pose.play(dwarf_rig.tool_look,duration,.55)
		# An axe chops (roots); everything else digs with a big overhead mining swing.
		dwarf_rig.play_upper("chop" if Items.kind(_held) == "axe" else "dig", duration)
		if player_motion and Items.kind(_held) in ["axe","pickaxe"]:
			dwarf_rig.style.begin(Items.kind(_held),false,0,duration)
		get_tree().create_timer(duration * 0.55).timeout.connect(func(): swing_impact.emit())
		get_tree().create_timer(duration * 0.3).timeout.connect(func() -> void:  # a dusty swoosh as it comes down
			WeaponTrail.follow(_trail_socket(), duration * 0.27, Color(0.95, 0.88, 0.75, 0.35)))
		get_tree().create_timer(duration).timeout.connect(func(): swinging = false)
		return
	if rig:
		_rig_play("Sword_Slash", duration)
		var t0 := get_tree().create_timer(duration * 0.6)
		t0.timeout.connect(func(): swing_impact.emit())
		get_tree().create_timer(duration).timeout.connect(func(): swinging = false)
		return
	var t := create_tween()
	t.tween_property(right_arm, "rotation:x", deg_to_rad(150), duration * 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_property(right_arm, "rotation:x", deg_to_rad(10), duration * 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(swing_impact.emit)
	t.tween_property(right_arm, "rotation:x", deg_to_rad(35), duration * 0.38).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): swinging = false)


## Weapon attack: wind up, strike at 40% of the time, recover.
## `move` = a weapon whose move to play instead of the held one's ("shield": the shield bash while blocking).
func attack(duration: float, heavy: bool, combo_step: int = -1, move: String = "") -> void:
	swinging = true
	if dwarf_rig:
		# Each weapon its own move (DwarfRig.ATTACKS): spear thrust, mace smash, shield bash, sword slash/chop.
		var weapon := move if move != "" else Combat.weapon_of(_held)
		dwarf_rig.attack(duration, heavy, weapon, combo_step)
		var beat:float=dwarf_rig.style.hit(weapon,heavy,combo_step) if player_motion else .4  # (hit 1, hit 2 of the combo take turns)
		if combat_pose and weapon!="crossbow":
			_prepare_pose()
			combat_pose.play(weapon,duration,beat,heavy,combo_step)
		if hit_shapes:  # the hit box lights up in F9 for the strike itself (the window the new check will use)
			var part := "fists" if weapon == "fists" else ("shield" if weapon == "shield" else "weapon")
			if part == "weapon":  # measured again now the weapon sits in the hand (the first box, made the moment
				_fit_weapon_box(dwarf_rig.tool_look)  # it was picked up, sat beside the spear: owner, Nov 22)
			hit_shapes.flash(part,duration*(beat-.12),duration*.25)
			if weapon == "mace_2h" and heavy:
				hit_shapes.flash("slam",duration*(beat-.02), duration * 0.12)
		# A pale swoosh behind the blade (brighter for a heavy blow). Not for a spear's thrust or a shield's push.
		if dwarf_rig.free_swing(weapon):
			# Restrict the trail to the cutting edge. The final spear thrust
			# uses sound only and does not draw a sweeping ribbon.
			get_tree().create_timer(duration*beat-.095).timeout.connect(func() -> void:
				if not is_instance_valid(_hand) or dwarf_rig.tool_look!=weapon:return
				var big:=weapon in DwarfFist.TWO_HANDED
				Sfx.play("swing_heavy" if big else "swing_light",_hand.global_position,whoosh_db-4.,.86 if big else 1.)
				if dwarf_rig.style.point_attack or (weapon=="spear" and _trail_socket()!=_hand):return
				var axis:=Vector3.FORWARD if weapon=="spear" else Vector3.UP
				var tip:=WeaponTrail._tool_length(_trail_socket(),axis)
				WeaponTrail.follow(_trail_socket(),.20 if big else .17,Color(1.,.91,.75,.42 if big else .30),tip*.67,tip,axis))
		elif weapon in DwarfFist.TWO_HANDED:  # (great weapons, F389: the strike starts after the slow wind-up and its
			# hold, DwarfGreatSwing: from 0.31 to the hit at 0.40 and a little past; only the head end of the long handle)
			get_tree().create_timer(duration * (beat-.11)).timeout.connect(func() -> void:
				Sfx.play("swing_heavy", _hand.global_position, (-4.0 if heavy else -7.0) + whoosh_db)  # F707: the big slow whoosh (owner's pick, Nov 26)
				var tip := WeaponTrail._tool_length(_trail_socket())
				WeaponTrail.follow(_trail_socket(), duration * 0.16, Color(1.0, 0.95, 0.85, 0.75 if heavy else 0.55), tip * 0.55, tip))
		elif weapon not in ["spear", "shield","crossbow"] or (_trail_socket()==_hand and weapon == "spear" and combo_step == DwarfFight.SPEAR_SPIN_STEP):
			# (during the strike itself, not the wind-up: owner, Nov 18, "juicy swipes"; the spear only in its spin)
			var spin := weapon == "spear"
			if weapon != "fists" and not (combat_pose and combat_pose.opening_cut()):
				get_tree().create_timer(duration * (beat-.15)).timeout.connect(func() -> void:  # F707: a quick swish (owner's pick, Nov 26)
					Sfx.play("swing_light", _hand.global_position, (-6.0 if heavy else -9.0) + whoosh_db, randf_range(0.92, 1.08)))
			get_tree().create_timer(duration * (beat-.15)).timeout.connect(func() -> void:
				WeaponTrail.follow(_trail_socket(), duration * 0.4, Color(1.0, 0.95, 0.85, 0.7 if (heavy or spin) else 0.5), -1.0, -1.0,
					Vector3.FORWARD if spin else Vector3.UP))  # (the spear points along its holder's -Z)
		get_tree().create_timer(duration).timeout.connect(func(): swinging = false)
		return
	if rig:
		_rig_play("Sword_Slash" if heavy else "Punch_Right", duration)
		get_tree().create_timer(duration).timeout.connect(func(): swinging = false)
		return
	var t := create_tween()
	t.tween_property(right_arm, "rotation:x", deg_to_rad(165 if heavy else 120), duration * 0.3).set_trans(Tween.TRANS_SINE)
	t.tween_property(right_arm, "rotation:x", deg_to_rad(-15), duration * 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(right_arm, "rotation:x", deg_to_rad(35), duration * 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): swinging = false)


## Shows the right thing in the hand: pickaxe, sword, mace… (models in src/art/tool_models.gd)
var _bow_material:ShaderMaterial
var _last_bow_state:=Vector2(0,1)

func bow_pose(loaded:bool,left:float,total:float) -> void:
	_loaded_visual=loaded
	if not _bow_material:return
	var t:=1.-left/maxf(.01,total) if left>=0. else 0.
	var state:=Vector2(0,1) if loaded else Vector2(1.-smoothstep(.21,.53,t),smoothstep(.64,.84,t))
	if state!=_last_bow_state:
		_bow_material.set_shader_parameter("bow_state",state)
		_last_bow_state=state

func set_held(item: String) -> void:
	if item == _held:
		return
	if combat_pose:combat_pose.stop()
	_held = item
	_bow_material=null
	if dwarf_rig:
		dwarf_rig.carrying = item != ""
		dwarf_rig.style.stop()
		dwarf_rig.tool_look = ""
	for c in _hand.get_children():
		c.queue_free()
	if item == "":
		return
	var col := Items.color(item)
	var kind := Items.kind(item)
	if kind == "shield" and dwarf_rig:
		dwarf_rig.carrying = false
		return  # the shield goes on the left arm (set_shield), never in the right fist (owner, Nov 17)
	var look := Combat.weapon_of(item) if kind in ["weapon", "shield", "axe"] else kind
	var tool:=ToolModels.build(look,col,VISUAL_LAYER,item)
	_hand.add_child(tool)
	if look=="crossbow" and preload("res://src/art/tier_gear.gd").includes(item):
		var bow:=tool.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
		_bow_material=bow.get_active_material(0).duplicate()
		_last_bow_state=Vector2(0,1)
		bow.material_override=_bow_material
	if dwarf_rig:
		dwarf_rig.tool_look = look
		dwarf_rig.snap_grip()
	_fit_weapon_box.call_deferred(look)


func _fit_shield_box() -> void:
	if hit_shapes and is_inside_tree():
		hit_shapes.weapon_box(dwarf_rig.shield_grip, "shield", "shield")


## The held weapon's hit box, measured from the model now in the hand (HitShapes.WEAPON).
func _fit_weapon_box(look: String) -> void:
	if hit_shapes == null or not is_inside_tree():
		return
	hit_shapes.remove("weapon")
	if Combat.WEAPONS.has(look) and look not in ["fists", "crossbow", "shield"]:
		hit_shapes.weapon_box(_hand, look)


## The rigged look: a CC0 character squashed into dwarf proportions, tools in its right hand,
## the lantern in its left.
func _build_rig() -> void:
	rig = (load(RIG_PATH) as PackedScene).instantiate()
	add_child(rig)
	rig.rotation.y = PI  # the model faces +Z; our dwarf faces -Z
	var sk: Skeleton3D = rig.find_children("*", "Skeleton3D", true, false)[0]
	# Measure the real height from the head bone in the world (skinned meshes report tiny boxes,
	# and the skeleton inside is turned and scaled ×100 because it came from Blender).
	var head_world := sk.global_transform * sk.get_bone_global_rest(sk.find_bone("Head")).origin
	var head_y := head_world.y - rig.global_position.y
	var s := 1.2 / head_y if head_y > 0.1 else 1.0
	rig.scale = Vector3(s * 1.25, s, s * 1.25)
	anim = rig.find_children("*", "AnimationPlayer", true, false)[0]
	var right := BoneAttachment3D.new()
	right.bone_name = "Wrist.R"
	sk.add_child(right)
	_hand = Node3D.new()
	_hand.rotation.x = deg_to_rad(-90)
	right.add_child(_hand)
	var left := BoneAttachment3D.new()
	left.bone_name = "Wrist.L"
	sk.add_child(left)
	left_hand = Node3D.new()
	left.add_child(left_hand)
	# Cancel every scale above the hands (our dwarf scale AND the model's hidden ×100),
	# so tools and the lantern keep their normal size.
	for h in [_hand, left_hand]:
		h.scale = Vector3.ONE / h.get_parent().global_transform.basis.get_scale()
	right_arm = Node3D.new()  # (not used by the rigged look, kept so other code works)
	add_child(right_arm)
	set_held("")
	_rig_play("Idle", 1.0)


func _rig_play(name: String, duration: float = 0.0) -> void:
	if anim == null:
		return
	var full := "CharacterArmature|" + name
	if not anim.has_animation(full):
		return
	var speed := 1.0
	if duration > 0.0 and name in ["Sword_Slash", "Punch_Right", "Roll"]:
		speed = anim.get_animation(full).length / duration
	anim.play(full, 0.15, speed)
	_rig_anim = name


## Walking/running/rolling animation for the rigged look (the shapes look ignores this).
## roll_duration: how long the current roll is on track to last (F702, so a held dash gets a longer roll clip).
## jump_duration: how long this jump should hang in the air (F807, so a long running jump gets a longer jump clip).
func set_motion(speed: float, on_floor: bool, rolling: bool, roll_duration: float = Combat.DODGE_TIME, jump_duration: float = 0.0) -> void:
	if dwarf_rig:
		if rolling and combat_pose:combat_pose.stop()
		dwarf_rig.set_motion(speed, on_floor, rolling, roll_duration, jump_duration)
		return
	if rig == null or (swinging and not rolling):
		return
	var want := "Idle"
	if rolling:
		want = "Roll"
	elif not on_floor:
		want = _rig_anim if _rig_anim in ["Run", "Walk"] else "Idle"
	elif speed > 5.0:
		want = "Run"
	elif speed > 0.5:
		want = "Walk"
	if want != _rig_anim:
		_rig_play(want, 0.45 if want == "Roll" else 0.0)


## On a rope ladder (DwarfRig plays the climbing loop).
func set_climbing(on: bool, delta: float) -> void:
	if dwarf_rig:
		if on and combat_pose:combat_pose.stop()
		dwarf_rig.set_climbing(on, delta)


## Seated on a chair, stool or bench (DwarfRig plays the sitting loop).
func set_sitting(on: bool, delta: float) -> void:
	if dwarf_rig:
		if on and combat_pose:combat_pose.stop()
		dwarf_rig.set_sitting(on, delta)


## F1300: exhausted: hunched and panting (DwarfRig's DwarfTired).
func set_tired(on: bool) -> void:
	if dwarf_rig:
		dwarf_rig.set_tired(on)


## Crouched (F735, DwarfRig plays the crouch loops).
func set_crouching(on: bool, delta: float) -> void:
	if dwarf_rig:
		if on and combat_pose:combat_pose.stop()
		dwarf_rig.set_crouching(on, delta)


## What the dwarf wears (armor, Spore Mask…): item ids. See DwarfRig.set_wear.
func set_wear(ids: Array) -> void:
	if dwarf_rig:
		dwarf_rig.set_wear(ids)
		if combat_pose:
			if _worn_visuals!=ids:_worn_visuals=ids.duplicate()
			_prepare_pose()


## The shield on the left arm ("" = none): DwarfFight.shield_item. The rigged dwarf only (the weapon stays in the right hand).
var _shield := "?"
func set_shield(item: String) -> void:
	if item == _shield or dwarf_rig == null:
		return
	if combat_pose:combat_pose.stop()
	_shield = item
	for c in dwarf_rig.shield_grip.get_children():
		c.queue_free()
	if item != "":
		var board := ToolModels.build("shield", Items.color(item), VISUAL_LAYER, item)
		if DwarfRig.iron_trial and dwarf_rig.player_motion and preload("res://src/art/tier_gear.gd").includes(item):
			board.set_meta("arm_strap",true)
			var back:=load("res://assets/models/equipment/braced_"+item.get_slice("_",1)+".res") as ArrayMesh
			var plate:=board.get_child(0).get_child(0) as MeshInstance3D
			plate.material_override=plate.get_active_material(0)
			plate.mesh=back
			(board.get_child(0) as Node3D).scale *= 1.34
		dwarf_rig.shield_grip.add_child(board)
	if hit_shapes:
		hit_shapes.remove("shield")
		if item != "":
			_fit_shield_box.call_deferred()


## Held poses for the rigged dwarf: block (sword up), shield up (left arm), crossbow aim.
func set_pose(blocking: bool, aiming: bool, shield: bool) -> void:
	if dwarf_rig:
		if combat_pose:
			if blocking or (not aiming and combat_pose.action=="aim"):combat_pose.stop()
			elif aiming and combat_pose.action=="" and dwarf_rig.tool_look=="crossbow" and _loaded_visual:
				_prepare_pose()
				combat_pose.play("crossbow",INF,.5,false,0,"aim")
		dwarf_rig.set_hold("aim" if aiming else (("shield" if shield else "block") if blocking else ""))


## A short reaction: "hit", "knock", "stunned", "die", "parry", "block", "eat", "throw", "whirlwind".
## duration: how long it plays (-1 = its usual time). The crossbow reload passes the real reload time.
const WHIRL_TIME := 0.55
const KNOCK_FADE_IN := 0.25  ## s the knock-back blends in (F1133)
const STUN_HOLD_MAX := 3.0  ## s he can lie after a stun fall at most (the get-up always comes sooner)
## How long "stun_fall" may lie (s). A King's Guard (F1205, F1278) lies for his whole stun, or for good when he dies.
var stun_hold := STUN_HOLD_MAX


func react(what: String, duration := -1.0) -> void:
	# A hit or a shield break can arrive on the same frame as the fall. Keep the fall on co-op screens too.
	if _down_left > 0.0 and what in ["hit", "stunned"]:
		return
	reacted.emit(what, duration)
	if dwarf_rig == null:
		return
	if combat_pose:
		combat_pose.stop()
		if what in ["shoot","reload"]:
			_prepare_pose()
			combat_pose.play("crossbow",.4 if what=="shoot" else (duration if duration>0. else 1.),.5,false,0,what)
	match what:
		"hit":
			dwarf_rig.play_full("hit", 0.45)
		"knock":  # (F1133: blends in over 0.25 s, so he tips back instead of popping into the clip's first pose)
			dwarf_rig.play_full("knock", 0.9, KNOCK_FADE_IN)
			_down_left = INF
		"stun_fall":  # F1133: the same fall, then he lies there until "get_up" comes (taps make that sooner)
			dwarf_rig.play_full("knock", duration if duration > 0.0 else 0.8, KNOCK_FADE_IN, stun_hold)
			_down_left = INF
		"stunned":  # (owner, chat 15: UAL 2's Shield broken when you're stunned or your guard breaks)
			dwarf_rig.play_full("stunned", duration if duration > 0.0 else 1.1)
		"die":  # F1181: his own death fall (knees give, he crumples back), lying still after it; "wake" ends it
			dwarf_rig.play_full("die", duration if duration > 0.0 else DwarfFight.DIE_TIME, KNOCK_FADE_IN, stun_hold)
			_down_left = INF
		"parry":  # F1181: a quick deflect with the weapon (the shield arm already shows its block)
			dwarf_rig.play_upper("parry", 0.45)
		"eat":
			dwarf_rig.play_upper("eat", 1.2)
		"throw":
			dwarf_rig.play_upper("throw", 0.6)
		"wake":
			dwarf_rig.play_full("wake", 1.6)
			_down_left = 0.0  # (F1133: never left lifted after a death or stun, or he'd float after coming back)
		"get_up":  # after a knock-down (F234): the waking-up move, a bit quicker
			get_up(duration if duration > 0.0 else 1.1)
		"shoot":
			dwarf_rig.play_upper("c/Shoot", 0.4)
		"reload":
			dwarf_rig.play_upper("c/Reload", duration if duration > 0.0 else 1.0)
		"reload_stop":
			dwarf_rig.stop_upper()
		"use":
			dwarf_rig.play_upper("use", 0.7)
		"whirlwind":  # Whirlwind (owner, Nov 27: "spin"): a level sweep with the weapon while the whole body turns once
			dwarf_rig.play_upper("attack_a", WHIRL_TIME)
			var tw := dwarf_rig.create_tween()
			tw.tween_property(dwarf_rig, "rotation:y", TAU, WHIRL_TIME).from(0.0).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(func(): dwarf_rig.rotation.y = 0.0)


## Ragdoll recovery starts on each peer locally, so it uses this without sending another reaction.
func get_up(duration: float, fade_in := 0.2) -> void:
	dwarf_rig.play_full("wake", duration, fade_in)
	_down_left = duration


## F1133: the pack's fall was made for a thinner body: lying, our chunky dwarf's back, seat and legs sank into the
## floor (he looked gone). While he's down (and getting up) he's lifted every frame by just what his lowest bit of skin
## needs (BodyFloor), so no pose goes through the floor. (Round 1 was one fixed 33 cm lift: his legs still sank.)
const FLOOR_GAP := -0.04  ## his lowest firm bit sinks this far into the floor (owner: "he can sink in a little bit")
const LIFT_UP := 6.0  ## m/s the lift can rise (fast: a fall drops him quickly)
const LIFT_DOWN := 2.0  ## m/s it settles back
var _down_left := 0.0  ## s more he's kept off the floor (INF while lying, until "get_up")
var lift_need := 0.0  ## (for the tests) the lift the last frame asked for


func _process(delta: float) -> void:
	if combat_pose:
		var step:=delta*dwarf_rig.swing_rate
		# One crossing per cut, even if hit stop pauses the animation.
		if combat_pose.opening_cut():
			var release:=combat_pose.length*combat_pose.beat*CombatPose.Motion.RELEASE/combat_pose.contact
			if combat_pose.elapsed<release and combat_pose.elapsed+step>=release:
				Sfx.play("swing_light",_trail_socket().global_position,whoosh_db-9.)
		combat_pose.advance(step)
	if dwarf_rig == null or (_down_left <= 0.0 and dwarf_rig.position.y == 0.0):
		return
	_down_left -= delta
	if player_motion and _down_left > 0.0:
		return  # the player's final pose is only available during skeleton_updated
	_apply_floor_lift(delta)


func _keep_final_pose_above_floor() -> void:
	if _down_left > 0.0:
		_apply_floor_lift(get_process_delta_time())


func _apply_floor_lift(delta: float) -> void:
	lift_need = maxf(0.0, FLOOR_GAP - BodyFloor.lowest(dwarf_rig)) if _down_left > 0.0 else 0.0
	var y := dwarf_rig.position.y
	if player_motion:
		dwarf_rig.position.y = maxf(lift_need, y - delta * LIFT_DOWN)
	else:
		dwarf_rig.position.y = move_toward(y, lift_need, delta * (LIFT_UP if lift_need > y else LIFT_DOWN))


## The real dwarf (see DwarfRig). Tools go in its right hand, the lantern in its left.
func _build_dwarf_rig() -> void:
	dwarf_rig = DwarfRig.new()
	dwarf_rig.player_motion = player_motion
	dwarf_rig.name = "Rig"
	if face != "":
		dwarf_rig.face = face
	add_child(dwarf_rig)
	dwarf_rig.build(tunic)
	if player_motion:
		dwarf_rig.skeleton.skeleton_updated.connect(_keep_final_pose_above_floor)
	if player_motion and is_instance_valid(dwarf_rig._body_head):
		dwarf_rig.outfit = preload("res://src/player/dwarf_outfit.gd").new(dwarf_rig)
		if not DwarfRig.iron_trial:combat_pose=CombatPose.new(dwarf_rig)
	_hand = dwarf_rig.grip  # (the rig turns it in the fist per tool and animation: DwarfRig.GRIPS)
	left_hand = dwarf_rig.left_hand
	hip = dwarf_rig.hip
	right_arm = Node3D.new()  # (only used by the shapes look; kept so other code works)
	add_child(right_arm)
	if not (get_parent() != null and get_parent().has_meta("ghost_model")):  # (a shade gets its own: HitShapes)
		hit_shapes = HitShapes.for_dwarf(self)
	set_held("")


## You got hurt (F695, owner Nov 22): the body flashes a warm pale for a blink, like monsters do when
## you hit them, so you can see the hit on your dwarf instead of across the whole screen.
const HURT_FLASH_HOLD := 0.05
const HURT_FLASH_FADE := 0.15
var _hurt_glow: StandardMaterial3D
var _hurt_tween: Tween


func hurt_flash() -> void:
	if not is_inside_tree():
		return
	if _hurt_glow == null:
		_hurt_glow = StandardMaterial3D.new()
		_hurt_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_hurt_glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_hurt_glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_hurt_glow.albedo_color = Color(1.0, 0.75, 0.65, 0.55)
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if mi.material_overlay == null:
			mi.material_overlay = _hurt_glow
	if _hurt_tween:
		_hurt_tween.kill()  # a new hit restarts the blink
	_hurt_tween = create_tween()
	_hurt_tween.tween_interval(HURT_FLASH_HOLD)
	_hurt_tween.tween_property(_hurt_glow, "albedo_color:a", 0.0, HURT_FLASH_FADE)
	_hurt_tween.tween_callback(func():
		for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			if mi.material_overlay == _hurt_glow:
				mi.material_overlay = null)


func _rest() -> void:
	if right_arm:
		right_arm.rotation.x = deg_to_rad(35)


# ---------------------------------------------------------------- shape helpers

func _part(mesh: Mesh, color: Color, pos: Vector3, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	mi.layers = VISUAL_LAYER  # so the dwarf's own lantern can ignore its body for shadows
	parent.add_child(mi)
	return mi


func _mat(c: Color) -> Material:
	return Look.mat(c)


func _cyl(top: float, bottom: float, h: float) -> Mesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = 8
	m.rings = 1
	return m


func _capsule(r: float, h: float) -> Mesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = 10
	m.rings = 4
	return m


func _sphere(r: float) -> Mesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 10
	m.rings = 6
	return m


func _hemisphere(r: float) -> Mesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r
	m.is_hemisphere = true
	m.radial_segments = 10
	m.rings = 4
	return m


func _box(size: Vector3) -> Mesh:
	var m := BoxMesh.new()
	m.size = size
	return m
