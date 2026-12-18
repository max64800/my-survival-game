class_name DwarfFist
extends SkeletonModifier3D
## The dwarf's fists (owner, Nov 19: "the handle runs past his hand and his fingers stay open; he isn't really gripping
## it"). Runs after every animation frame, after the dwarf shaping (DwarfProportions), and changes only the hands:
##  - Holding a tool or weapon with a handle: the right fingers close into a tight fist, the thumb folded over them
##    (owner's pick). With a shield on: the left fingers close round its strap.
##  - The wrist turns so the hole through the fist points along the handle, and the tool slides so the handle runs
##    through the middle of the fist with a small stub (STUB) poking out below the little finger.
##    The tool itself still points exactly where the old grip put it (DwarfRig.GRIPS, the running shoulder carry, the
##    spear's level thrust: DwarfRig.hold_turn), so every swing looks as before; only the hand follows the handle now.
## The animations themselves are untouched (owner: "keep the moves"). Purely a look: nothing here is shared in co-op.
## By the dwarf-animations Claude, chat 3, Nov 19, 2026.

## How far each finger joint closes: [joint 1, joint 2, joint 3] in degrees, about the bend axis the pack's own
## standing animation curls that joint about (made by hand, so the bend directions are right).
const CURL := {
	"index": [80.0, 85.0, 70.0], "middle": [80.0, 85.0, 70.0], "ring": [80.0, 85.0, 70.0], "pinky": [80.0, 85.0, 70.0],
	"thumb": [20.0, 30.0, 60.0],
}
## Tools held by a handle through the fist (the rest, like a stone or a mushroom, sit in the open hand as before).
const HANDLE_LOOKS := ["pickaxe", "axe", "axe_2h", "sword", "mace", "mace_2h", "hammer", "shovel", "spear"]
const STUB := 0.05        ## m of handle below the fist (owner's pick: "a small stub, about a thumb's width")
const FINGER_HALF := 0.012  ## half a finger's thickness (m): the fist's edge is this far past the outer knuckle
## The most the wrist turns to line the fist up with the handle (degrees). Most tools need 20-45; past this a wrist
## looks broken (the spear, held pointing along the forearm, needed 110-130), so the tool tilts the rest of the way.
const WRIST_MAX := 45.0

## Off = the old way, for the page's "Before" (tools/asset_forge/dwarf_anim_export.gd hands=1): fingers as the
## animation has them, the tool turned in the open hand about the wrist.
static var use_fist := true

var rig: DwarfRig
var _hands := {}   ## "_r"/"_l" -> hand bone index
var _joints := {}  ## "_r"/"_l" -> [[bone, rest rotation, bend axis (bone space), degrees], ...]
var _ring := {}    ## "_r"/"_l" -> bones whose joints ring the handle (index..pinky 01, 02, 03, tips)
var _knuckles := {}  ## "_r"/"_l" -> [index_01, pinky_01]
## Measured each frame from the closed fingers (world space), for the grip and for the test:
var fist_center := Vector3.ZERO  ## the middle of the hole through the right fist
var fist_axis := Vector3.UP      ## the hole's direction, from the little finger to the index finger
var fist_radius := 0.0           ## how far the finger joints sit from the middle (m)
var fist_half := 0.0             ## half the fist's width along the handle (m)
var holding := false             ## the right fist is closed round a handle this frame
var wrist_turn := 0.0            ## how far the wrist turned this frame to line the fist up (degrees)
var _was_from := Quaternion.IDENTITY  ## (the swing's blend keeps going the same way round: _hold)
var _was_aim := Quaternion.IDENTITY
var _was_w := 0.0  ## (last frame's swing weight)
## The held tool's handle, measured from its model (tool holder space): [the handle's middle line's offset from the
## holder's axis, where the handle ends along that axis]. Measured, not assumed (Nov 19, owner: "the axe still needs
## work"): the axe's handle sits 5.5 cm off the axis in its model (the stone axe 7 cm), and every handle ends at the
## holder, not 10 cm below it as the old note said.
var handle := [Vector3.ZERO, 0.0]
## The shield's back (tools/asset_forge/builds/items_tools.py shield_back, in the shield model's space; the same on
## every shield): the upright hand grip near the rim and the wide forearm strap in the middle. Worn like a real round
## shield (owner, Nov 19: "his hand should hold the grip, the forearm goes through the straps"): the left fist closes
## on the grip and the forearm runs through the two leather loops toward the middle.
const SHIELD_GRIP := Vector3(0.211, 0.355, -0.12)
const SHIELD_GRIP_DIR := Vector3.UP
const SHIELD_STRAP := Vector3(0.056, 0.355, -0.12)  ## toward the loops, flat along the board (the forearm runs grip -> loops)
const SHIELD_FACE := Vector3.BACK  ## the painted front (+Z of the model)
const SHIELD_LOOPS := [Vector3(0.111, 0.41, -0.08), Vector3(0.056, 0.41, -0.08)]  ## the forearm loops' middles
const GRIP_SLIDE_MAX := 0.05  ## m the fist may sit off the grip's middle
## F1368 (owner, Dec 13): hanging at his side, his arm plates by the elbow poked out through the shield's face: the
## board turns this many degrees round its own grip (like a door on its hinge), its elbow end away from his arm. The
## fist stays on the grip. (Moving the whole board out lifted the grip out of his fist.)
static var shield_tilt := 6.0
## Two-handed weapons (owner, Nov 19: "the great axe and great maul are two-handed"; F389, from a photo of a warrior
## with a long axe): the LEFT fist at the very end of the handle, the RIGHT fist high up it, wide apart. The body moves
## are the Lampwick Foreman's (DwarfGreatSwing); both arms reach the handle (two-bone reach) and it runs through both
## fists. Walking or running (not swinging), the weapon rests on his right shoulder in one hand instead.
const TWO_HANDED := ["axe_2h", "mace_2h"]
## One-handed weapons that swing the pack's moves (DwarfOneSwing, F389 chat 12; the owner didn't like their old moves).
const ONE_HANDED := ["sword", "mace", "spear"]  ## (the spear: only its spin, chat 16; its thrusts are "stab")
## The spear points along its holder's -Z, a sword's blade along +Y: in a pack move the spear turns so its tip leads.
const SPEAR_IN_SWING := Quaternion(Vector3.FORWARD, Vector3.UP)
const SHIELD_ARM := ["clavicle_l", "upperarm_l", "lowerarm_l", "hand_l"]
var _ual := false  ## the sword swing playing (or fading out) is one of UAL 2's
var _one_w := 0.0  ## how much of the one-handed swing's pose he takes this frame (0..1)
var _one: Dictionary = {}  ## that pose
const ELBOW_OUT := Vector3(0.8, 0.5, 0.2)  ## where the great weapons' elbows point: out, down, back (shares)
const ELBOW_OWN := 0.6  ## share of the move's own elbow bend kept (the rest: ELBOW_OUT)
const GAP_MOST := 0.75  ## m: the furthest up the handle the right fist goes (below the head)
const MIN_GAP := 0.07  ## m: the closest the fists come (the slam: the right hand slides down to the left)
## Someone bigger than a dwarf (the Iron King, 2x, F981 owner Nov 30: "he holds the hammer by the tip", "his hands
## are too close on the axe"): STUB, GAP, MIN_GAP and GAP_MOST are a dwarf's metres, so they grow by this much,
## and a one-handed handle shows `stub_more` m more below his fist.
var grip_scale := 1.0
var stub_more := 0.0
var keep_room_more := 0.0  ## m more handle (past HANDLE_ROOM) kept off his body: the King's Guard's tall helmet (F985 round 7)
var two_hand := 0.0  ## 1 = both hands on a great weapon this frame
var left_gap := 0.0  ## m between the fists' middles this frame
var left_miss := 0.0  ## how far the left fist ended from its key-pose spot this frame (m)
var right_miss := 0.0  ## the same for the right fist
var target_l := Vector3.ZERO  ## the fists' key-pose spots this frame (world; for the preview tool)
var target_r := Vector3.ZERO
var left_center := Vector3.ZERO  ## the middle of the hole through the left fist (world), measured like the right
var left_axis := Vector3.UP
var _handles := {}  ## tool node id -> handle


func setup(sk: Skeleton3D, owner_rig: DwarfRig) -> void:
	rig = owner_rig
	var idle: Animation = rig.tree.get_animation(DwarfRig.ANIMS.idle) if rig.tree.has_animation(DwarfRig.ANIMS.idle) else null
	for side in ["_r", "_l"]:
		_hands[side] = sk.find_bone("hand" + side)
		var joints := []
		var ring := []
		for f: String in CURL:
			for j in 3:
				var b := sk.find_bone("%s_0%d%s" % [f, j + 1, side])
				if b < 0:
					continue
				var rest := sk.get_bone_rest(b).basis.get_rotation_quaternion()
				joints.append([b, rest, _bend_axis(sk, idle, b, rest), (CURL[f] as Array)[j]])
				if f != "thumb":
					ring.append(b)
			var tip := sk.find_bone("%s_04_leaf%s" % [f, side])
			if f != "thumb" and tip >= 0:
				ring.append(tip)
		_joints[side] = joints
		_ring[side] = ring
		_knuckles[side] = [sk.find_bone("index_01" + side), sk.find_bone("pinky_01" + side)]


## The axis a finger joint bends about (in its own space): from the pack's standing animation, which curls every finger.
static func _bend_axis(sk: Skeleton3D, idle: Animation, b: int, rest: Quaternion) -> Vector3:
	if idle:
		var name := ":" + sk.get_bone_name(b)
		for t in idle.get_track_count():
			if idle.track_get_type(t) == Animation.TYPE_ROTATION_3D and str(idle.track_get_path(t)).ends_with(name):
				var d := rest.inverse() * idle.rotation_track_interpolate(t, 0.0)
				if d.get_angle() > 0.05:
					return d.get_axis().normalized()
	return Vector3.RIGHT


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or rig == null or not is_instance_valid(rig.grip):
		return
	if DwarfRig.iron_trial and rig.player_motion and rig._roll_on():
		_support_roll(sk)
	var has_tool := rig.grip.get_child_count() > 0
	if not use_fist:
		holding = false
		_old_hold(sk)
		return
	holding = has_tool and rig.tool_look in HANDLE_LOOKS
	if holding:
		_close("_r", sk)
	# the sword's and the mace's swings (DwarfOneSwing, F389 chat 12): the pack's move over his own arms, eased in and out
	var two:=holding and rig.tool_look in TWO_HANDED
	var live:bool=rig.player_motion and not rig.tree.get("parameters/full/active") and not _floppy(sk)
	if rig.player_motion:
		rig.style.advance(_delta*rig.swing_rate,live and (rig._upper_clip!="" or rig.free_swing(rig.style.weapon)),rig._hold in ["block","shield"],rig.move_speed)
	_was_w = _one_w
	_one_w = 0.0
	if not rig.tool_look in TWO_HANDED:  # (standing, the legs and hips take the swing's moves; walking, they keep the walk)
		_plant = move_toward(_plant, 1.0 if rig.move_speed < 0.3 else 0.0, _delta * 4.0)
	_counter=0.
	if not live or not rig.free_swing(rig.tool_look) or rig.style.weapon=="shield":
		_exit_weapon=""
	if live and holding and rig.free_swing(rig.tool_look) and rig.style.weapon in ["",rig.tool_look]:
		two_hand = 0.
		_free_swing(sk,two,_delta)
		if rig.shield_grip.get_child_count()>0:
			_close("_l",sk)
			_wear_shield(sk)
		return
	if holding and rig.tool_look in ONE_HANDED:
		var op := rig.one_pose(_delta)
		if rig.one_weight > 0.0 and not op.is_empty():
			_one_w = rig.one_weight
			_one = op
			var keep := {}
			if rig.one_move != "":
				_ual = rig.one_move.begins_with("Ual")  # (kept through the fade back to standing)
			if _ual and rig.shield_grip.get_child_count() > 0:
				for b: String in SHIELD_ARM:  # (owner, chat 15: the shield arm keeps his standing pose, fixed to his chest)
					keep[b] = sk.get_bone_pose_rotation(sk.find_bone(b))
			_apply_pose(sk, op, _plant, _one_w)
			for b: String in keep:
				sk.set_bone_pose_rotation(sk.find_bone(b), keep[b])
	if live and not two:
		rig.style.body(sk,rig.global_basis.orthonormalized(),rig.move_speed,rig.tool_look)
	if rig.shield_grip.get_child_count() > 0:
		_close("_l", sk)
		_wear_shield(sk)
	two_hand = 0.0
	# F1354 (owner, Dec 11, Root Mine: "I got hit by a ball while holding the two-handed hammer and my dwarf didn't
	# ragdoll"): the great weapon's pose sets his whole body (hips, spine, arms) after the rag doll, so it undid the
	# fall every frame. While he's floppy, the weapon just stays in his right fist.
	if holding and rig.tool_look in TWO_HANDED and rig.shield_grip.get_child_count() == 0 and rig.great_two_hands() \
			and not _floppy(sk):
		two_hand = 1.0
		_close("_l", sk)
		_great_hold(sk, _delta)
		return
	if rig.tool_look != "crossbow":
		_bow_aim = 0.0
		_reload_blend = 0.0
	if has_tool:
		if rig.player_motion and rig.tool_look == "crossbow" and not _floppy(sk) and not rig.tree.get("parameters/full/active"):
			_crossbow_hold(sk, _delta)
			return
		var spear_ready: bool = rig.tool_look == "spear" and rig._spear_aim <= 0.0 and _one_w <= 0.0 and not rig.tree.get("parameters/upper/active")
		if rig.player_motion and holding and (rig._carry > 0.0 or spear_ready) and not rig.tree.get("parameters/full/active") and not _floppy(sk):
			_carry_arm(sk)
		if rig.player_motion and rig._spear_aim > 0.0 and rig.tool_look == "spear" and not _floppy(sk) and not rig.tree.get("parameters/full/active"):
			_thrust_arm(sk)
		_hold(sk)


var _ragdoll: DwarfRagdoll


# The imported roll pivots around a human pelvis. Estimate floor support
# from the posed dwarf's boots, back and helmet instead of a fixed sine lift.
const ROLL_CONTACTS:={"foot_l":.07,"foot_r":.07,"ball_l":.042,"ball_r":.042,"pelvis":.205,
	"spine_02":.24,"spine_03":.235,"upperarm_l":.145,"upperarm_r":.145}
func _support_roll(sk:Skeleton3D) -> void:
	var sw:=sk.global_transform
	var floor_y:=rig.global_position.y
	var low:=INF
	for bone:String in ROLL_CONTACTS:
		var joint:=sw*sk.get_bone_global_pose(sk.find_bone(bone)).origin
		low=minf(low,joint.y-float(ROLL_CONTACTS[bone]))
	var head:=sk.find_bone("Head")
	var skull:Transform3D=sw*sk.get_bone_global_pose(head)*rig._bind_poses[head].affine_inverse()*rig._model_to_skel
	low=minf(low,(skull*Vector3(0.,1.07,0.)).y-.208)
	var hips:=sk.find_bone("pelvis")
	var parent:=sw*sk.get_bone_global_pose(sk.get_bone_parent(hips))
	var correction:=clampf(floor_y-low,-.22,.86)
	sk.set_bone_pose_position(hips,sk.get_bone_pose_position(hips)+parent.basis.inverse()*Vector3.UP*correction)

func _floppy(sk: Skeleton3D) -> bool:
	if _ragdoll == null or not is_instance_valid(_ragdoll):
		_ragdoll = null
		for c in sk.get_children():
			if c is DwarfRagdoll:
				_ragdoll = c
		if _ragdoll == null:
			return false
	return _ragdoll.floppy()


## Closes one hand's fingers into a fist.
func _close(side: String, sk: Skeleton3D) -> void:
	for j: Array in _joints[side]:
		sk.set_bone_pose_rotation(j[0], (j[1] as Quaternion) * Quaternion(j[2], deg_to_rad(j[3])))


## Keep the elbow out and below the spear through anticipation, extension and recovery.
func _thrust_arm(sk: Skeleton3D) -> void:
	var axes := rig.global_basis.orthonormalized()
	var world := sk.global_transform
	var upper := sk.find_bone("upperarm_r")
	var lower := sk.find_bone("lowerarm_r")
	var hand: int = _hands["_r"]
	var shoulder := world * sk.get_bone_global_pose(upper).origin
	var wrist := world * sk.get_bone_global_pose(hand).origin
	# Remove punch twist before solving the elbow and palm around the shaft.
	for bone in [upper, lower]:
		var rest := sk.get_bone_rest(bone).basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(bone, sk.get_bone_pose_rotation(bone).slerp(rest, rig._spear_aim))
	var neutral := sk.get_bone_rest(hand).basis.get_rotation_quaternion()
	sk.set_bone_pose_rotation(hand, sk.get_bone_pose_rotation(hand).slerp(neutral, rig._spear_aim))
	var reach := clampf((shoulder - wrist).dot(axes.z) / grip_scale, 0.05, 0.25)
	if rig.style.weapon=="spear" and not rig.style.spin:
		var beat:float=rig.style.contact
		var phase:float=rig.style.phase
		var push:=smoothstep(beat*.48,beat,phase)*(1.-smoothstep(beat+.08,.89,phase))
		reach=lerpf(reach,.08+.4*push,rig.style.weight)
	var goal := shoulder + axes * Vector3(0.08, -0.18, -reach) * grip_scale
	if rig.style.weapon=="spear":
		goal+=axes.y*rig.style.direction.y*rig.style.weight*.31*grip_scale
	var target := wrist.lerp(goal, rig._spear_aim)
	var inv := world.affine_inverse()
	_reach(sk, upper, lower, hand, inv * target, (inv.basis * axes * Vector3(0.6, -1.0, -0.5)).normalized())


## Keep some stride motion but move the loaded arm out of the leg and beard.
func _carry_arm(sk: Skeleton3D) -> void:
	var upper := sk.find_bone("upperarm_r")
	var lower := sk.find_bone("lowerarm_r")
	var hand: int = _hands["_r"]
	var world := sk.global_transform
	var axes := rig.global_basis.orthonormalized()
	var shoulder := world * sk.get_bone_global_pose(upper).origin
	var wrist := world * sk.get_bone_global_pose(hand).origin
	var offset := Vector3(0.13, -0.25, -0.07) if rig.tool_look in DwarfRig.LOW_CARRY else Vector3(0.11, 0.03, -0.24)
	var weight := rig._carry * 0.83
	if rig.tool_look == "spear":
		weight = 0.83
	if rig.tool_look == "pickaxe":
		offset = Vector3(0.17, -0.18, -0.04)
	var target := wrist.lerp(shoulder + axes * offset * grip_scale, weight)
	var inv := world.affine_inverse()
	var pole := (inv.basis * axes * Vector3(0.55, -0.65, 0.75)).normalized()
	_reach(sk, upper, lower, hand, inv * target, pole)


var _bow_aim := 0.0
var _reload_blend := 0.0


## The stock follows the right palm. The other hand supports it, reaches out,
## then returns along the stock in phase with the existing reload clip.
func _crossbow_hold(sk: Skeleton3D, delta: float) -> void:
	var clip := rig._upper_clip if rig.tree.get("parameters/upper/active") else ""
	var phase := 0.0
	if clip.begins_with("c/"):
		phase = clampf(rig.upper_elapsed * rig._upper_scale / rig.tree.get_animation(clip).length, 0.0, 1.0)
	var reload_pose := 0.0
	var pull := 0.0
	var recoil := 0.0
	if clip == "c/Reload":
		reload_pose = smoothstep(0.0, 0.19, phase) * (1.0 - smoothstep(0.82, 1.0, phase))
		pull = smoothstep(.21,.53,phase)*(1.-smoothstep(.59,.75,phase))
	elif clip == "c/Shoot":
		recoil = smoothstep(0.0, 0.14, phase) * (1.0 - smoothstep(0.14, 0.86, phase))
	# Walking can interrupt a reload at any point. Blend out of the last pose.
	_reload_blend = move_toward(_reload_blend, reload_pose, delta * 10.0)
	reload_pose = _reload_blend
	_bow_aim = move_toward(_bow_aim, 1.0 if rig._hold == "aim" else 0.0, delta * 7.0)
	var aim := _bow_aim * (1.0 - reload_pose)
	var axes := rig.global_basis.orthonormalized()
	var world := sk.global_transform
	var right := sk.find_bone("upperarm_r")
	var left := sk.find_bone("upperarm_l")
	# Keep a level gaze and remove the imported clip's backward lean. Let
	# the pelvis carry the stride, with a small amount of upper-body motion.
	for joint in ["spine_01", "spine_02", "spine_03", "neck_01", "Head", "clavicle_l", "clavicle_r"]:
		var id := sk.find_bone(joint)
		var neutral := sk.get_bone_rest(id).basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(id, neutral.slerp(sk.get_bone_pose_rotation(id), 0.12))
	var head := sk.find_bone("Head")
	var gaze := sk.get_bone_global_pose(head)
	gaze.basis = Basis(Vector3.RIGHT, 0.11 + 0.09 * reload_pose) * gaze.basis
	_set_turn(sk, head, gaze)
	var center := world * ((sk.get_bone_global_pose(right).origin + sk.get_bone_global_pose(left).origin) * 0.5)
	var run := smoothstep(1.6, 4.0, rig.move_speed)
	var offset := Vector3(0.16, -0.125 + 0.035 * run, -0.405).lerp(Vector3(0.06, -0.015, -0.385), aim)
	offset = offset.lerp(Vector3(0.19, -0.115, -0.415), reload_pose)
	offset+=Vector3(-.076,-.026,.075)*pull+Vector3(0,.034,.067)*recoil
	var yaw := lerpf(1.05 + 0.12 * run, 0.0, aim) + 0.30 * reload_pose
	var pitch := -0.24 * (1.0 - aim) + .14*reload_pose+.27*pull+.21*recoil
	var bow := axes * Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	_close("_r", sk)
	var anchor := center + axes * offset * grip_scale
	_reach_shoulder(sk, "_r", anchor)
	_fist_to(sk, "_r", right, sk.find_bone("lowerarm_r"), _hands["_r"], anchor, bow.y)
	_measure(sk)
	var origin := fist_center + bow.y * 0.019 * grip_scale
	if rig.shield_grip.get_child_count() == 0:
		_close("_l", sk)
		var support := Vector3(0, .036+.073*reload_pose+.052*sin(PI*clampf((phase-.55)/.34,0.,1.))*reload_pose, -.235+.12*aim-.124*reload_pose+.195*pull)
		var target := origin + bow * support * grip_scale
		_reach_shoulder(sk, "_l", target)
		_fist_to(sk, "_l", left, sk.find_bone("lowerarm_l"), _hands["_l"], target, -bow.z)
		_measure(sk, "_l")
		# Match the actual span of his short arms as the shoulders rock during a stride.
		var span := left_center - origin - bow.y * support.y * grip_scale
		if span.length() > 0.08:
			var align := Quaternion(-bow.z, span.normalized())
			bow = Basis(Quaternion.IDENTITY.slerp(align, (1.0 - aim) * (1.0 - reload_pose))) * bow
	var palm := world * sk.get_bone_global_pose(_hands["_r"])
	rig.right_hand.scale = Vector3.ONE / palm.basis.get_scale()
	rig.grip.transform = (palm * rig.right_hand.transform).affine_inverse() * Transform3D(bow, origin)


## Turns the wrist so the fist's hole lies along the handle, then puts the tool in it.
func _hold(sk: Skeleton3D) -> void:
	var hand: int = _hands["_r"]
	var sk_world := sk.global_transform
	var socket: Node3D = rig.right_hand
	var hand_world := sk_world * sk.get_bone_global_pose(hand)
	socket.scale = Vector3.ONE / hand_world.basis.get_scale()  # (things held keep their own size)
	# Where the old grip put the tool (the look the owner approved), plus the carry and the spear's aim.
	var want := hand_world * socket.transform * rig.grip_local
	want.basis = want.basis.orthonormalized()
	var extra := rig.hold_turn(want.basis)
	want.basis = Basis(extra) * want.basis
	if _one_w > 0.0:  # (a sword or mace swing: the weapon points the way the pack's does, its edge leading)
		var aim := _one_aim(sk, _one).get_rotation_quaternion()
		if rig.tool_look == "spear":
			aim = aim * SPEAR_IN_SWING  # (its -Z where the sword's +Y would be: the tip leads the spin)
		# (mid-blend, the same way round as last frame: when the swing's aim and the resting grip are nearly
		# opposite, the shortest way flipped sides from one frame to the next and the weapon spun in the fist, Nov 22.
		# At full swing or just starting, the way round can't show, so it's picked fresh: the shortest.)
		var from := want.basis.get_rotation_quaternion()
		if from.dot(_was_from) < 0.0:
			from = -from
		if _one_w >= 0.999 or _was_w <= 0.0:
			if aim.dot(from) < 0.0:
				aim = -aim
		elif aim.dot(_was_aim) < 0.0:
			aim = -aim
		_was_from = from
		_was_aim = aim
		want.basis = Basis(from.slerpni(aim, _one_w).normalized())
	if rig.player_motion and rig.tool_look == "spear" and _one_w <= 0.0 and not rig._roll_on():
		var axes := rig.global_basis.orthonormalized()
		var point := axes * Vector3(0.10, lerpf(0.14, -0.05, rig._spear_aim), -1.0).normalized()
		want.basis = Basis(Quaternion(-want.basis.z, point)) * want.basis
	if rig.player_motion and rig.style.weight>0. and not rig.style.spin and rig.style.weapon==rig.tool_look:
		var axes:=rig.global_basis.orthonormalized()
		var shaft:=(-want.basis.z if rig.tool_look=="spear" else want.basis.y).normalized()
		var path:Vector3=axes*rig.style.direction
		var factor:float=rig.style.weight*(.8 if rig.tool_look=="spear" else .89)
		var aimed:=shaft.slerp(path,factor).normalized()
		want.basis=Basis(Quaternion(shaft,aimed))*want.basis
	var before := sk.get_bone_global_pose(hand).basis.get_rotation_quaternion()
	var inv := sk_world.basis.inverse()  # (directions in skeleton space: the dwarf is a bit wider than tall)
	var ax := Vector3.FORWARD if rig.tool_look == "spear" else Vector3.UP  # (the spear points along its holder's -Z)
	# A trailing sword exits beside the little finger. Keep the knuckles forward
	# instead of rotating the wrist half a turn to put the thumb behind him.
	var carry := rig.low_carry() if rig.player_motion and rig.tool_look in ["sword", "pickaxe"] and _one_w <= 0.0 else 0.0
	# Let the handle pivot across the palm while changing grips.
	var fixed_grip := DwarfRig.iron_trial and rig.player_motion and not rig._roll_on()
	var grip_weight := 1.0 if fixed_grip else smoothstep(0.0, 0.36, absf(carry - 0.5))
	if carry > 0.0:
		var end := Vector3(0.12, 0, 1) if rig.tool_look == "sword" else Vector3(0.2, 0.21, 1)
		if fixed_grip:
			end = Vector3(.40,.31,-.84) if rig.tool_look=="pickaxe" else Vector3(.32,.08,-.94)
		var arc := Vector3(-0.28, 0.8, -0.52).normalized().slerp(end.normalized(), carry)
		var path := want.basis.y.slerp((rig.global_basis * arc).normalized(), smoothstep(0.0, 0.25, carry))
		want.basis = Basis(Quaternion(want.basis.y, path)) * want.basis
	var reverse := carry > 0.5 and not fixed_grip
	var handle_dir := want.basis * ax * (-1.0 if reverse else 1.0)
	if holding:
		if rig.player_motion and not _floppy(sk) and not rig.tree.get("parameters/full/active"):
			_roll_forearm(sk, handle_dir, inv, grip_weight)
		elif not rig.player_motion and _one_w > 0.0:
			_enemy_roll_forearm(sk, handle_dir, inv)
	# The wrist's turn (skeleton space). The dwarf's stretched arm bones can't hold every turn exactly (a turned bone
	# under a squashed parent loses a little), so the fist's hole is lined up again until it lies along the handle.
	for i in 8:
		var turn: Quaternion
		if holding:
			fist_axis = _grip_axis(sk, "_r")
			# (F1359: stopping at 0.5 deg let the number of tries flip between 1 and 2 as the idle pose swayed, and the
			# weapon's head popped about 1 cm twice a breath; this close, a flip can't be seen)
			if fist_axis.angle_to(handle_dir) < deg_to_rad(0.02):
				break
			turn = Quaternion((inv * fist_axis).normalized(), (inv * handle_dir).normalized())
		else:  # (an open hand holding a stone or a mushroom: the wrist makes the carry's turn, once)
			if i > 0:
				break
			var q := sk_world.basis.get_rotation_quaternion()
			turn = q.inverse() * extra * q
		if turn.is_equal_approx(Quaternion.IDENTITY):
			break
		var g := sk.get_bone_global_pose(hand)
		g.basis = Basis(turn) * g.basis
		_set_turn(sk, hand, g)
	var g := sk.get_bone_global_pose(hand)
	var made := g.basis.get_rotation_quaternion() * before.inverse()
	if made.w < 0.0:
		made = -made  # (the short way round)
	wrist_turn = rad_to_deg(made.get_angle())
	var most := lerpf(WRIST_MAX, 65.0 if rig.player_motion else 180.0, maxf(rig._spear_aim, _one_w))
	if not rig.player_motion:
		most = lerpf(WRIST_MAX, 180.0, maxf(maxf(rig._spear_aim, _one_w), rig.low_carry()))
	most *= grip_weight
	if wrist_turn > most:
		g.basis = Basis(Quaternion.IDENTITY.slerp(made, most / wrist_turn) * made.inverse()) * g.basis
		_set_turn(sk, hand, g)
		wrist_turn = most
	hand_world = sk_world * sk.get_bone_global_pose(hand)
	socket.scale = Vector3.ONE / hand_world.basis.get_scale()
	var at := (hand_world * socket.transform * rig.grip_local).origin
	if holding:
		_measure(sk)
		# what the wrist couldn't do, the tool does: it tilts into the fist
		if fixed_grip and carry>0. and rig.tool_look in ["pickaxe","sword"] and not rig.tree.get("parameters/full/active"):
			var axes := rig.global_basis.orthonormalized()
			var chest := sk_world*sk.get_bone_global_pose(sk.find_bone("spine_02")).origin
			var bob := sin(rig.style.stride)
			var target := chest+axes*Vector3(.39,-.19+.035*bob,-.21-.045*bob)*grip_scale
			var amount := smoothstep(0.,.82,carry)
			var shaft := fist_axis.slerp(handle_dir.normalized(),amount).normalized()
			_fist_to(sk,"_r",sk.find_bone("upperarm_r"),sk.find_bone("lowerarm_r"),hand,fist_center.lerp(target,amount),shaft)
			_measure(sk)
			hand_world = sk_world*sk.get_bone_global_pose(hand)
			socket.scale = Vector3.ONE/hand_world.basis.get_scale()
		var aligned := fist_axis if fixed_grip else handle_dir.normalized().slerp(fist_axis, smoothstep(0.3, 0.5, absf(carry - 0.5)))
		if rig.player_motion and _ual and _one_w > 0.0 and rig.tool_look in ["sword", "mace"]:
			# The capped wrist can undo the clearance computed before the solve.
			aligned = _clear_torso(sk, aligned)
			_turn_fist(sk, "_r", (inv * aligned).normalized())
			_measure(sk)
			hand_world = sk_world * sk.get_bone_global_pose(hand)
			socket.scale = Vector3.ONE / hand_world.basis.get_scale()
			aligned = _clear_torso(sk, fist_axis)
		want.basis = Basis(Quaternion(handle_dir.normalized(), aligned)) * want.basis
		handle = _handle_of(rig.grip.get_child(rig.grip.get_child_count() - 1), ax)
		var off: Vector3 = handle[0]
		if rig.tool_look == "spear":  # (the spear is held a third of the way up its shaft: ToolModels)
			at = fist_center - want.basis * off
		else:  # the handle's end a small stub past the little finger
			var slide := 0.32 * rig.low_carry() if not DwarfRig.iron_trial and rig.player_motion and rig.tool_look == "pickaxe" else 0.0
			at = fist_center - (want.basis * ax) * (fist_half + (STUB + slide) * grip_scale + stub_more) - want.basis * (off + ax * float(handle[1]))
	rig.grip.transform = (hand_world * socket.transform).affine_inverse() * Transform3D(want.basis, at)


## A sword/mace swing (F389 chat 13): the forearm rolls (like turning a doorknob, up to ROLL_MAX) so the fist's hole
## already lies nearly along the weapon, and the wrist has to bend less (owner, Nov 20: "his wrist is weirdly turned").
const ROLL_MAX := 90.0
func _roll_forearm(sk: Skeleton3D, handle_dir: Vector3, inv: Basis, strength := 1.0) -> void:
	var low := sk.find_bone("lowerarm_r")
	var sw := sk.global_transform
	fist_axis = _grip_axis(sk, "_r")
	var fa := ((sw * sk.get_bone_global_pose(_hands["_r"]).origin) - (sw * sk.get_bone_global_pose(low).origin)).normalized()
	# Solve the roll continuously rather than hopping between ten-degree samples.
	var a := fist_axis - fa * fa.dot(fist_axis)
	var b := handle_dir - fa * fa.dot(handle_dir)
	if a.length_squared() < 0.0001 or b.length_squared() < 0.0001:
		return
	var angle := a.signed_angle_to(b, fa)
	var limit := deg_to_rad(ROLL_MAX)
	var weight := smoothstep(0.03, 0.35, b.length())
	var g := sk.get_bone_global_pose(low)
	g.basis = Basis((inv * fa).normalized(), clampf(angle, -limit, limit) * weight * strength) * g.basis
	_set_turn(sk, low, g)



## Preserve the original swing-dependent roll for shared monster rigs.
func _enemy_roll_forearm(sk: Skeleton3D, handle_dir: Vector3, inv: Basis) -> void:
	var low := sk.find_bone("lowerarm_r")
	var sw := sk.global_transform
	fist_axis = _grip_axis(sk, "_r")
	var fa := ((sw * sk.get_bone_global_pose(_hands["_r"]).origin) - (sw * sk.get_bone_global_pose(low).origin)).normalized()
	var best := 0.0
	var least := fist_axis.angle_to(handle_dir)
	for i in range(-9, 10):
		var a := deg_to_rad(ROLL_MAX * i / 9.0)
		var off := fist_axis.rotated(fa, a).angle_to(handle_dir)
		if off < least - 0.01:
			least = off
			best = a
	if best != 0.0:
		var g := sk.get_bone_global_pose(low)
		g.basis = Basis((inv * fa).normalized(), best * _one_w) * g.basis
		_set_turn(sk, low, g)


## Two-handed (DwarfGreatSwing: the Lampwick Foreman's moves, F389 Nov 20): every big bone takes the move's turn
## (walking, the legs and hips keep the walk), then both fists go on the handle: the LEFT at its very end (where the
## move put his left hand), the handle pointing the way the Foreman's weapon points, the RIGHT fist slid up it as far
## as GAP or his short arm reaches (the owner: "high up, near the head"). The keep-out guard keeps the handle out of
## his body, then the weapon is laid through both fists, the blade facing the way the move swings it.
func _great_hold(sk: Skeleton3D, delta: float) -> void:
	var p: Dictionary = rig.great_pose(delta)
	if p.is_empty():  # (the baked moves are missing: one hand, as any tool)
		two_hand = 0.0
		_hold(sk)
		return
	_plant = move_toward(_plant, 1.0 if rig.move_speed < 0.3 else 0.0, delta * 4.0)
	# F1210 (owner, Dec 8: "doing the spin attack with the two-handed hammer, my body is rotating but my legs are
	# not"): the whirl turns his whole body round, hips and legs too, so walking or not his legs take its turns.
	if DwarfGreatSwing.LOOPS.has(rig.great_move):
		_plant = 1.0
	_apply_pose(sk, p, _plant)
	if rig.player_motion:rig.style.body(sk,rig.global_basis.orthonormalized(),rig.move_speed,rig.tool_look)
	var sk_world := sk.global_transform
	var rb := rig.global_basis.orthonormalized()
	var D := (sk_world.basis * (p.handle as Vector3)).normalized()
	# Blend the hands back and up in anticipation. Keep the full rotation
	# clips untouched, including the quick spin and continuous whirl.
	var draw := 0.0
	var drive := 0.0
	if rig.player_motion and rig.style.weight>0. and not rig.style.spin:
		D=D.slerp(rb*rig.style.direction,rig.style.weight*.94).normalized()
		draw=rig.style.weight*maxf(0.,rig.style.direction.y)
	elif rig.player_motion and rig.great_move in ["Slice", "Chop", "Stab"]:
		var t := rig.great_t
		draw = smoothstep(0.0, 0.22, t) * (1.0 - smoothstep(0.22, 0.4, t))
		if rig.great_move == "Stab":
			drive = smoothstep(0.18, 0.38, t) * (1.0 - smoothstep(0.52, 0.82, t))
			D = D.slerp(-rb.z, drive).normalized()
		else:
			var high := rig.great_move == "Chop"
			var raised := Vector3(0.42, 0.84, 0.35) if high else Vector3(0.92, 0.38, 0.17)
			if high and rig.axe_finisher:
				raised = Vector3(-0.2, 0.96, 0.2)
			D = D.slerp(rb * raised.normalized(), draw * 0.66).normalized()
	_measure(sk, "_l")
	var right_goal := left_center + D * DwarfGreatSwing.GAP * grip_scale
	if drive > 0.0:
		var chest := sk_world * sk.get_bone_global_pose(sk.find_bone("spine_02")).origin
		right_goal = right_goal.lerp(chest + rb * Vector3(-0.30, 0.0, -0.60), drive)
	_reach_shoulder(sk, "_r", right_goal)
	# the hands turn first (the handle through each fist): then it's known where each wrist must go for its fist
	if rig.player_motion and rig.tool_look == "mace_2h" and rig.great_move in ["Slice", "Stab"]:
		_roll_forearm(sk, D, sk_world.basis.inverse())
	var arms := _arms(sk, D)
	var L := left_center
	if draw > 0.0:
		L += rb * Vector3(0.0, 0.10, 0.075) * draw
	if drive > 0.0:
		var chest := sk_world * sk.get_bone_global_pose(sk.find_bone("spine_02")).origin
		L = L.lerp(chest + rb * Vector3(-0.255, -0.025, -0.145), drive)
	# the handle tips round the left fist (if it must) so the right fist can reach it: in the Foreman's spin his
	# other hand lets go, ours never does
	var D2 := _within_reach(L, D, arms["_r"])
	if D2.angle_to(D) > 0.01:
		D = D2
		arms = _arms(sk, D)
		if drive == 0.0 and draw == 0.0:
			L = left_center
	# never through his body, at any moment of any swing (also one cut short by the next): see _keep_out. It starts
	# from where it pushed the fist last frame (easing back, KEEP_EASE): from scratch, the lift over his right shoulder
	# past his head got a different answer each frame (10 cm, then 50 cm) and missed some
	var natural := L
	_keep_carry *= 1.0 - drive
	var rbi := rig.global_basis.orthonormalized()
	var kept := _keep_out(sk, L + rbi * _keep_carry, D, arms["_l"], arms["_r"])
	if not (kept[1] as Vector3).is_equal_approx(D):  # (the handle tipped: the hands turn again to fit it)
		arms = _arms(sk, kept[1])
	L = kept[0]
	D = kept[1]
	_keep_carry = rbi.inverse() * (L - natural) * KEEP_EASE
	var D3 := _within_reach(L, D, arms["_r"])  # (the left fist may have moved: the right must still reach the handle)
	if D3.angle_to(D) > 0.01:
		D = D3
		arms = _arms(sk, D)
	# the right fist: GAP up the handle, or the nearest spot his arm reaches (down toward the left fist, or further up
	# when his arms swing wide)
	var ar: Array = arms["_r"]
	var w: Vector3 = L - ar[5] - ar[3]
	var wd := w.dot(D)
	var disc := wd * wd - w.length_squared() + float(ar[4]) * float(ar[4])
	var s: float = clampf(DwarfGreatSwing.GAP * grip_scale, -wd - sqrt(disc), -wd + sqrt(disc)) if disc >= 0.0 else -wd
	s = clampf(s, MIN_GAP * grip_scale, GAP_MOST * grip_scale)
	if drive > 0.0:
		# Shorten the gap instead of letting the rear hand swing the head sideways.
		D = D.slerp(-rb.z, drive).normalized()
		s = lerpf(s, 0.31 * grip_scale, drive)
	var R := L + D * s
	for side in ["_r", "_l"]:
		var arm: Array = arms[side]
		_fist_to(sk, side, arm[0], arm[1], arm[2], R if side == "_r" else L, D)
	_measure(sk)
	_measure(sk, "_l")
	var dir := D
	if fist_center.distance_to(left_center) > 0.04:
		dir = (fist_center - left_center).normalized()
		for side in ["_r", "_l"]:  # (the fists' holes along the handle as it really lies)
			_turn_fist(sk, side, (sk_world.affine_inverse().basis * dir).normalized())
		_measure(sk)
		_measure(sk, "_l")
		dir = (fist_center - left_center).normalized()
	left_gap = fist_center.distance_to(left_center)
	left_miss = left_center.distance_to(L)
	right_miss = fist_center.distance_to(R)
	target_l = L
	target_r = R
	wrist_turn = 0.0
	var blade_edge:=sk_world.basis*(p.edge as Vector3)
	if rig.player_motion and rig.style.weight>0. and not rig.style.spin:
		blade_edge=blade_edge.normalized().slerp(rb*rig.style.edge,rig.style.weight)
	_lay_weapon(sk, blade_edge, dir, fist_half + STUB * grip_scale, -rb.z)


## The move's bone turns (whole-skeleton space, parents first). `legs` 0..1: how much the legs and hips take theirs
## (standing 1; walking 0, they keep the walk). The hips also move as the Foreman's do (at the dwarf's leg size).
var _bone_ids := {}
var _leg_rest := 0.0
var _keep_carry := Vector3.ZERO  ## the guard's push last frame (the dwarf's own space), its start this frame
const KEEP_EASE := 0.85  ## share of last frame's push kept as this frame's start
func _apply_pose(sk: Skeleton3D, p: Dictionary, legs: float, w := 1.0) -> void:
	# The whole pose is put on first, then every bone is blended from its own turn before to its turn in that pose.
	# (Blending bone by bone on the way down made each one aim from a half-blended parent: at one weight a bone's
	# shortest way round flipped and the arm and the weapon jumped. Owner, Nov 22: the ghosts' maces "teleport a
	# little bit at the last second" easing back after a swing.)
	var blend: Array = []
	for n: String in DwarfGreatSwing.ORDER:
		# Retargeted global head rotations fight the dwarf's shortened neck.
		# Keep local neck and head turns relative to the moving chest.
		if rig.player_motion and n in ["neck_01", "Head"]:
			continue
		if not p.bones.has(n):
			continue
		if not _bone_ids.has(n):
			_bone_ids[n] = sk.find_bone(n)
		var b: int = _bone_ids[n]
		if b < 0:
			continue
		var leg := n in DwarfGreatSwing.LEGS
		if leg and legs <= 0.0:
			continue
		var before := sk.get_bone_pose_rotation(b)
		_set_turn(sk, b, Transform3D(Basis(p.bones[n] as Quaternion), Vector3.ZERO))
		var k := w * (legs if leg else 1.0)
		if k < 1.0:
			blend.append([b, before, k])
	for e: Array in blend:
		var b: int = e[0]
		sk.set_bone_pose_rotation(b, (e[1] as Quaternion).slerp(sk.get_bone_pose_rotation(b), e[2]))
	var pel: int = _bone_ids.get("pelvis", -1)
	if pel >= 0 and legs > 0.0:
		var th := sk.find_bone("thigh_l")
		var ft := sk.find_bone("foot_l")
		if _leg_rest <= 0.0:
			_leg_rest = sk.get_bone_global_rest(th).origin.distance_to(sk.get_bone_global_rest(sk.find_bone("calf_l")).origin) \
				+ sk.get_bone_global_rest(sk.find_bone("calf_l")).origin.distance_to(sk.get_bone_global_rest(ft).origin)
		var cl := sk.find_bone("calf_l")
		var leg_now := sk.get_bone_global_pose(th).origin.distance_to(sk.get_bone_global_pose(cl).origin) \
			+ sk.get_bone_global_pose(cl).origin.distance_to(sk.get_bone_global_pose(ft).origin)
		var move: Vector3 = ((p.pelvis as Vector3) - sk.get_bone_rest(pel).origin) * (leg_now / maxf(_leg_rest, 0.01))
		sk.set_bone_pose_position(pel, sk.get_bone_pose_position(pel) + move * legs * w)


## One collarbone turned (up to CLAVICLE_MAX) so the shoulder reaches toward `target` (world).
func _reach_shoulder(sk: Skeleton3D, side: String, target: Vector3) -> void:
	var cb := sk.find_bone("clavicle" + side)
	if cb < 0:
		return
	var sk_world := sk.global_transform
	var c := sk_world * sk.get_bone_global_pose(cb).origin
	var sh := sk_world * sk.get_bone_global_pose(sk.find_bone("upperarm" + side)).origin
	var turn := Quaternion((sh - c).normalized(), (target - c).normalized())
	var most := deg_to_rad(CLAVICLE_MAX)
	if turn.get_angle() > most:
		turn = Quaternion.IDENTITY.slerp(turn, most / turn.get_angle())
	var g := sk.get_bone_global_pose(cb)
	g.basis = Basis(_to_sk_turn(sk_world.affine_inverse().basis, turn)) * g.basis
	_set_turn(sk, cb, g)


# Hold the exit guard briefly between cuts. The next windup begins at
# that guard, including when the player is holding the attack button.
func _step_base(sk:Skeleton3D,frame:Basis,axes:Basis,yaw:float,drive:float,plant:float,side:float,t:float,beat:float) -> void:
	var hips:=sk.find_bone("pelvis")
	var sw:=sk.global_transform
	var feet:=[sk.find_bone("foot_l"),sk.find_bone("foot_r")]
	var anchors:=[sk.get_bone_global_pose(feet[0]),sk.get_bone_global_pose(feet[1])]
	var push:=smoothstep(beat*.36,beat+.08,t)
	var recovery:=smoothstep(beat+.16,1.,t)
	var weight:=side*(.05-.105*push)*(1.-recovery)*plant
	var shift:=Vector3(weight,-.036*plant-.068*drive*plant,-.079*drive*plant)
	var parent:=sw*sk.get_bone_global_pose(sk.get_bone_parent(hips))
	sk.set_bone_pose_position(hips,sk.get_bone_pose_position(hips)+parent.basis.inverse()*axes*shift)
	rig.style.turn(sk,"pelvis",frame,Vector3(0.,yaw,weight*-51.))
	for i in 2:
		var sign_x:=1. if i==1 else -1.
		var lead:=sign_x==side
		var step:=push if lead else recovery
		var offset:=Vector3(sign_x*.052*plant,.073*sin(PI*step)*plant,(-.15 if lead else .085)*(push-recovery)*plant)
		var goal:Transform3D=anchors[i]
		goal.origin+=sw.basis.inverse()*axes*offset
		var suffix:="_r" if i==1 else "_l"
		var pole:=sw.basis.inverse()*axes*Vector3(sign_x*.48,0.,-1.)
		_reach(sk,sk.find_bone("thigh"+suffix),sk.find_bone("calf"+suffix),feet[i],goal.origin,pole)
		goal.basis=frame*Basis(Vector3.UP,deg_to_rad(yaw*(.34 if lead else .61)))*frame.inverse()*goal.basis
		_set_turn(sk,feet[i],goal)

var _exit_weapon := ""
var _exit_age := 1.
var _cut := Vector4.ZERO
var _from_cut := Vector4.ZERO
var _last_phase := 1.
var _counter := 0.

func _free_swing(sk: Skeleton3D, great: bool, delta:float) -> void:
	var axes := rig.global_basis.orthonormalized()
	var style := rig.style
	var active := style.weapon == rig.tool_look
	var power := active and style.heavy
	var hammer := rig.tool_look == "mace_2h"
	var sword := rig.tool_look == "sword"
	var spear:=rig.tool_look=="spear"
	var run := smoothstep(.3,4.6,rig.move_speed)
	var sway := sin(style.stride)*run
	var center_bone:=sk.find_bone("spine_02")
	var center:=sk.global_transform*sk.get_bone_global_pose(center_bone).origin
	var rest:=Vector3(.395,-.27+.025*sway,.12+.055*run) if great else Vector3(.36,-.19+.035*sway,-.19-.04*run)
	var shaft:=(.99 if hammer else .91)*grip_scale
	var drag:=-rad_to_deg(asin(clampf((center.y+rest.y*grip_scale-rig.global_position.y-.16)/shaft,0.,.90)))
	# yaw, elevation, torso rotation and extension
	var idle:=Vector4(155.+3.*sway,drag,-7.,0.) if great else Vector4(23.-run*8.,53.-run*37.,-4.,0.)
	if sword:
		rest=Vector3(.426,-.18+.024*sway,-.24-.04*run)
		idle=Vector4(22.-run*10.,-18.+run*29.,-7.,0.)
	if spear:
		idle=Vector4(12.,13.-run*12.,-6.,0.)
	idle=idle.lerp(Vector4(25.,68.,10.,.12),style.brace)
	if _exit_weapon!=rig.tool_look:
		_exit_weapon=rig.tool_look
		_cut=idle
		_last_phase=1.
		_exit_age=1.
	var t:=style.strike_phase() if active else 1.
	var thrust:=active and style.point_attack and not great
	var side:=1. if (style.step%2==0)!=style.mirror_cut else -1.
	var drive:=0.
	if active and not great:
		if t<_last_phase:_from_cut=_cut
		_exit_age=0.
		_cut=style.keyed_cut(style.review_start if style.review_phase>=0. else _from_cut,side,t)
		drive=smoothstep(style.contact*.48,style.contact,t)*(1.-smoothstep(style.contact+.04,.94,t))
	elif active:
		if t<_last_phase and style.review_phase<0.:
			_from_cut=_cut
		_exit_age=0.
		# Great weapons keep their separate drag, cutting and braced poses.
		var beat:=style.contact
		var ready:=beat*.60
		var through:=beat+.172
		var arc:=126. if power else 116.
		var high:float=32. if power else [8.,-21.,44.][style.step%3]
		var low:float=-19. if power else [-16.,22.,-22.][style.step%3]
		var twist:=56.
		var contact_pitch:=-5.
		if hammer:
			arc=111. if style.step==0 else 98.
			high=-18. if style.step==0 else 51.
			low=26. if style.step==0 else -25.
			twist=54.
			contact_pitch=-8.
			if power:
				arc=22.
				high=84.
				low=-31.
				contact_pitch=-29.
				twist=20.
		var wind:=Vector4(side*arc,high,(-twist if side>0. else twist*1.43),.95)
		var finish:=Vector4(-side*arc,low,(twist*1.43 if side>0. else -twist),.95)
		var guard:=Vector4(-side*70.,16.,side*24.,.69)
		if hammer and power:guard=Vector4(32.,-15.,-6.,.52)
		if t<ready:
			_cut=_from_cut.lerp(wind,smoothstep(0.,ready,t))
		elif t<through:
			var u:=(t-beat)/(beat-ready if t<beat else through-beat)
			var travel:=sin(u*PI*.5)
			_cut=wind.lerp(finish,.5+.5*travel)
			_cut.y=lerpf(contact_pitch,high if travel<0. else low,absf(travel))
			_cut.z+=24.*(1.-travel*travel)
			_cut.w=1.-.05*absf(travel)
		else:
			_cut=finish.lerp(guard,smoothstep(through+.035,1.,t))
		drive=smoothstep(ready*.7,beat,t)*(1.-smoothstep(beat+.10,.94,t))
	else:
		if _last_phase<1.:_from_cut=_cut
		_exit_age+=delta*(1.+run+style.brace*3.)
		if _exit_age<.72:
			var settle:=smoothstep(.18,.72,_exit_age)
			_cut=_from_cut.lerp(idle,settle)
			if great and _from_cut.x<0.:
				_cut.y+=65.*sin(PI*settle)
		else:
			_cut=idle
	_last_phase=t
	var frame:=sk.global_basis.orthonormalized().inverse()*axes
	# Feet carry the pelvis. Turn the chest about that moving base before
	# calculating the arm. A center-relative fist target collapses on backhands.
	var plant:=_cut.w*(1.-smoothstep(1.2,4.3,rig.move_speed))
	var pelvis_yaw:=_cut.z*.30*plant
	if plant>.001:
		_step_base(sk,frame,axes,pelvis_yaw,drive,plant,side,t,style.contact)
	var turn:=Vector3(-3.-drive*(19. if great else 14.)+6.*_cut.w,_cut.z-pelvis_yaw,clampf(_cut.z*.16,-9.,9.)-2.)
	style.turn(sk,"spine_01",frame,turn*.48)
	style.turn(sk,"spine_03",frame,turn*.52)
	style.turn(sk,"neck_01",frame,-Vector3(turn.x*.62,_cut.z*.76,turn.z*.75))
	center=sk.global_transform*sk.get_bone_global_pose(center_bone).origin
	var yaw:=deg_to_rad(_cut.x)
	var pitch:=deg_to_rad(_cut.y)
	var lead:=clampf(yaw*.82-.19,-1.66,1.68)
	var upper:=sk.find_bone("upperarm_r")
	var origin:=sk.global_transform*sk.get_bone_global_pose(upper).origin
	var reach:=axes.inverse()*(origin-center)/grip_scale
	var lift:=.29*sin(pitch)+.012
	if sword:lift+=.035
	if thrust:
		lead=-.21
		lift=-.055
	elif (hammer and power) or (not great and style.overhead):
		lead=.12
		lift=.37*sin(pitch)
	var radius:=sqrt(maxf(.021,.445*.445-lift*lift))
	var strike:=reach+Vector3(sin(lead)*radius,lift,-cos(lead)*radius)
	# Sweep around the beard at the crossing, including during the return.
	strike.z=minf(strike.z,-.20-.40*(1.-smoothstep(.08,.55,absf(strike.x))))
	var target:=center+axes*rest.lerp(strike,_cut.w)*grip_scale
	var dir:=axes*Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))
	var edge:=axes*Vector3(-cos(yaw),0.,-sin(yaw))
	if great and not hammer:
		edge=edge.rotated(dir,lerpf(-1.13,0. if side>0. else -PI,_cut.w))
	elif sword:
		var bevel:=-1.45 if thrust or style.overhead else (.29 if side>0. else -.30)
		edge=edge.rotated(dir,lerpf(-1.32,bevel,_cut.w))
	_counter=clampf(_cut.z/43.,-1.,1.)*_cut.w
	var brace_maul:=hammer and power
	if (great or rig.shield_grip.get_child_count()==0) and not brace_maul:
		var balance:=Vector3(-.37,-.21-.06*sway,-.16-.09*sway)
		balance=balance.lerp(Vector3(-.51,.10+.10*_counter,.40*_counter-.055),_cut.w)
		_fist_to(sk,"_l",sk.find_bone("upperarm_l"),sk.find_bone("lowerarm_l"),_hands["_l"],center+axes*balance*grip_scale,axes.y)
	_reach_shoulder(sk,"_r",target)
	_fist_to(sk,"_r",sk.find_bone("upperarm_r"),sk.find_bone("lowerarm_r"),_hands["_r"],target,dir)
	_measure(sk)
	if spear:
		var palm:=sk.global_transform*sk.get_bone_global_pose(_hands["_r"])
		rig.right_hand.scale=Vector3.ONE/palm.basis.get_scale()
		var basis:=Basis.looking_at(dir,axes.y)
		var offset:Vector3=_handle_of(rig.grip.get_child(-1),Vector3.FORWARD)[0]
		rig.grip.transform=(palm*rig.right_hand.transform).affine_inverse()*Transform3D(basis,fist_center-basis*offset)
		return
	if brace_maul:
		# Catch the haft above the grip to lever the head down. Release
		# into the trailing carry once the blow has settled.
		var catch_weight:=smoothstep(0.,.24,t)*(1.-smoothstep(.73,1.,t))
		var offhand:=center+axes*Vector3(-.37,-.21,-.16)*grip_scale
		var close:=fist_center+dir*.17*grip_scale
		var goal:=offhand.lerp(close,catch_weight)
		_reach_shoulder(sk,"_l",goal)
		if catch_weight>.5:_close("_l",sk)
		_fist_to(sk,"_l",sk.find_bone("upperarm_l"),sk.find_bone("lowerarm_l"),_hands["_l"],goal,dir)
	_lay_weapon(sk,edge,dir,(.14 if great else .10)*grip_scale,axes.x,true)

func _lay_weapon(sk: Skeleton3D, E: Vector3, dir: Vector3, back: float, fallback: Vector3, from_right := false) -> void:
	var sk_world := sk.global_transform
	var hand_world := sk_world * sk.get_bone_global_pose(_hands["_r"])
	var socket: Node3D = rig.right_hand
	socket.scale = Vector3.ONE / hand_world.basis.get_scale()
	var tool: Node3D = rig.grip.get_child(rig.grip.get_child_count() - 1)
	handle = _handle_of(tool, Vector3.UP)
	var blade := _blade_of(tool)
	E = E - E.dot(dir) * dir
	if E.length() < 1e-3:
		E = fallback - fallback.dot(dir) * dir
	E = E.normalized()
	var lb := Basis(blade, Vector3.UP, blade.cross(Vector3.UP))
	var wb := Basis(E, dir, E.cross(dir))
	var B := wb * lb.inverse()
	var off: Vector3 = handle[0]
	var at := (fist_center if from_right else left_center) - dir * back - B * (off + Vector3.UP * float(handle[1]))
	rig.grip.transform = (hand_world * socket.transform).affine_inverse() * Transform3D(B, at)
	if measure_clearance:
		_clearance(sk, left_center - dir * back, dir)


## Each hand turned so the handle (along D) runs through its fist, then per arm: [upper arm, forearm, hand bones,
## shoulder (world), reach, fist middle - wrist].
func _arms(sk: Skeleton3D, D: Vector3) -> Dictionary:
	var sk_world := sk.global_transform
	var to_sk := sk_world.affine_inverse()
	var arms := {}
	for side in ["_l", "_r"]:
		var up_b := sk.find_bone("upperarm" + side)
		var low_b := sk.find_bone("lowerarm" + side)
		var hand_b: int = _hands[side]
		_turn_fist(sk, side, (to_sk.basis * D).normalized())
		_measure(sk, side)
		var sh := sk_world * sk.get_bone_global_pose(up_b).origin
		var el := sk_world * sk.get_bone_global_pose(low_b).origin
		var wr := sk_world * sk.get_bone_global_pose(hand_b).origin
		var c := left_center if side == "_l" else fist_center
		arms[side] = [up_b, low_b, hand_b, sh, (sh.distance_to(el) + el.distance_to(wr)) * 0.985, c - wr]
	return arms


## The handle keeps KEEP_OUT from his body at every moment (owner, F389: "never through his belly or beard"). Chat 8:
## tuning the key poses alone never managed it: the strike covers most of its arc in 2% of the swing and the handle
## brushed his belly in between, and a combo starts each swing from wherever the last one was. So: once, his skin
## (body, beard, kilt; not arms, hands or braids) is covered with small balls, one per KEEP_CELL patch, each riding
## on the bone that moves it (one egg per bone was tried first: far too fat, it shoved the axe round to his front).
## Every frame, where the handle comes too close to a ball, the left fist (and the handle with it) slides out, and
## where his arm can't reach that far, the handle tips away round the left fist.
const KEEP_OUT := 0.055  ## m (2 cm more than the rules ask: the balls sit a little inside the skin between their points,
	## and the hands start each frame from where they were)
## More room for someone in thick armour over the skin the balls sit on (the King's Guard, F985 round 3, owner Nov 29:
## "in every attack his hands go deep into his body": the handle kept 5 cm off his skin, inside his plate).
var keep_extra := 0.0
const KEEP_CELL := 0.07  ## m, the patch each ball covers
const KEEP_ROUNDS := 20  ## pushes per frame at most (the Foreman's lift over the right shoulder needs 10+ round his head)
const KEEP_SKIP := ["arm", "hand", "index", "middle", "ring", "pinky", "thumb", "clavicle", "hair", "foot", "ball", "calf"]
var _shapes: Array = []  ## [bone, middle (bone space), radius (m)]
var keep_push := 0.0  ## m the guard moved the left fist this frame (the tools)
## F1102 (Dec 2): fitting the balls walks every skin point in script (140 ms), and every King's Guard of a round did
## it again in his first swing (a freeze as you walked into his room). The same body (same meshes, same size) gets
## the same balls, so they are worked out once and handed out as a copy.
static var _shape_memo := {}
static var shape_memo_hits := 0  ## (for the tests)
func _fit_shapes(sk: Skeleton3D) -> void:
	var key := _shape_key(sk)
	if _shape_memo.has(key):
		shape_memo_hits += 1
		_shapes = (_shape_memo[key] as Array).duplicate(true)
		return
	_fit_shapes_work(sk)
	_shape_memo[key] = _shapes.duplicate(true)
func _shape_key(sk: Skeleton3D) -> int:
	var parts := [sk.get_bone_count(), sk.global_transform.basis.get_scale().snapped(Vector3.ONE * 0.001)]
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", false, false):
		if not mi.visible or mi.skin == null or mi.mesh == null or mi.has_meta("keep_skip"):
			continue
		var counts := []
		for sf in mi.mesh.get_surface_count():
			counts.append(mi.mesh.surface_get_array_len(sf))
		parts.append([String(mi.name), mi.mesh.resource_path, mi.skin.get_bind_count(), counts])
	return parts.hash()
func _fit_shapes_work(sk: Skeleton3D) -> void:
	var sk_world := sk.global_transform
	var cells := {}  # Vector3i -> [bone, sum of points (world), count, points]
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", false, false):
		if not mi.visible or mi.skin == null or mi.mesh == null or mi.has_meta("keep_skip"):
			continue  # (keep_skip: thick plate over the skin, counted by keep_extra instead: the King's Guard, round 4)
		var skin := mi.skin
		var bind_bone := []
		var bind_x := []
		for i in skin.get_bind_count():
			var bi := sk.find_bone(skin.get_bind_name(i))
			bind_bone.append(bi)
			bind_x.append(sk_world * sk.get_bone_global_pose(maxi(bi, 0)) * skin.get_bind_pose(i))
		for sf in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(sf)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones = arr[Mesh.ARRAY_BONES]
			var weights = arr[Mesh.ARRAY_WEIGHTS]
			if bones == null or weights == null or verts.is_empty():
				continue
			var per: int = (bones as PackedInt32Array).size() / verts.size()
			for vi in verts.size():
				var top := 0
				var p := Vector3.ZERO
				for k in per:
					var wgt: float = weights[vi * per + k]
					if wgt <= 0.0:
						continue
					p += ((bind_x[bones[vi * per + k]] as Transform3D) * verts[vi]) * wgt
					if wgt > float(weights[vi * per + top]):
						top = k
				var bi: int = bind_bone[bones[vi * per + top]]
				if bi < 0:
					continue
				var bname := sk.get_bone_name(bi)
				var skipped := false
				for word: String in KEEP_SKIP:
					if word in bname:
						skipped = true
						break
				if skipped:
					continue
				var key := Vector3i((p / KEEP_CELL).floor())
				key = Vector3i(key.x, key.y, key.z * 64 + bi % 64)  # (one ball per patch and bone)
				if not cells.has(key):
					cells[key] = [bi, Vector3.ZERO, 0, []]
				var c: Array = cells[key]
				c[1] = (c[1] as Vector3) + p
				c[2] = int(c[2]) + 1
				(c[3] as Array).append(p)
	_shapes.clear()
	for key: Vector3i in cells:
		var c: Array = cells[key]
		if int(c[2]) < 3:
			continue
		var mid: Vector3 = (c[1] as Vector3) / float(c[2])
		var r := 0.0
		for p: Vector3 in c[3]:
			r = maxf(r, p.distance_to(mid))
		var bone_world := sk_world * sk.get_bone_global_pose(c[0])
		_shapes.append([c[0], bone_world.affine_inverse() * mid, maxf(r, 0.01)])


## L, D moved so the handle (from its end, HANDLE_ROOM long) keeps KEEP_OUT from every ball. `arm` = the left arm
## ([.., .., .., shoulder, reach, fist - wrist]) so the fist never goes past his reach; `right` = the right arm, so the
## handle only tips as far as the right fist can still follow it (chat 8: it floated 13 cm off the handle).
func _keep_out(sk: Skeleton3D, L: Vector3, D: Vector3, arm: Array, right: Array) -> Array:
	if _shapes.is_empty():
		_fit_shapes(sk)
	var start := L
	var sk_world := sk.global_transform
	var bone_world := {}
	var balls: Array = []  # [middle (world), radius]
	for shape: Array in _shapes:
		if not bone_world.has(shape[0]):
			bone_world[shape[0]] = sk_world * sk.get_bone_global_pose(shape[0])
		balls.append([(bone_world[shape[0]] as Transform3D) * (shape[1] as Vector3), shape[2]])
	for _r in KEEP_ROUNDS:
		var worst := Vector3.ZERO
		var worst_at := 0.0
		var a := L - D * (fist_half + STUB * grip_scale)
		for ball: Array in balls:
			var c: Vector3 = ball[0]
			var along := clampf((c - a).dot(D), 0.0, HANDLE_ROOM * grip_scale + keep_room_more)
			var q := a + D * along
			var need: float = float(ball[1]) + KEEP_OUT + keep_extra - q.distance_to(c)
			if need <= 0.0:
				continue
			var out := (q - c).normalized() if q.distance_to(c) > 1e-3 else -rig.global_basis.z
			if need > worst.length():
				worst = out * (need + 0.005)
				worst_at = along - (fist_half + STUB * grip_scale)  # (how far up the handle from the left fist)
		if worst == Vector3.ZERO:
			break
		var sh: Vector3 = arm[3]
		var wrist: Vector3 = L + worst - (arm[5] as Vector3)
		if wrist.distance_to(sh) <= float(arm[4]) or worst_at < 0.08:
			L = sh + (wrist - sh).limit_length(float(arm[4])) + (arm[5] as Vector3)
			D = _within_reach(L, D, right)  # (the right fist must still reach the handle)
		else:  # (his arm can't reach that far: the handle tips away round the left fist instead)
			D = _within_reach(L, (D * worst_at + worst).normalized(), right)
	keep_push = L.distance_to(start)
	return [L, D]


## `D` turned (round L) just enough that the handle's line still passes within the right fist's reach.
const REACH_SAFE := 0.9  ## share of his reach counted on (0.97 left the right fist 3-8 cm short at the Foreman's chop)
static func _within_reach(L: Vector3, D: Vector3, right: Array) -> Vector3:
	var c: Vector3 = (right[3] as Vector3) + (right[5] as Vector3)  # (where the right fist can be: round this, reach far)
	var to := c - L
	if to.length() < 1e-3:
		return D
	var most := asin(clampf(float(right[4]) * REACH_SAFE / to.length(), 0.0, 1.0))
	var ang := D.angle_to(to)
	if ang <= most:
		return D
	var ax := to.cross(D)
	if ax.length() < 1e-5:
		return D
	return to.normalized().rotated(ax.normalized(), most)


var _plant := 0.0  ## how much the legs take the great weapon move's turns (standing 1, walking 0)


## The handle's room in front of his body (owner, F389: "never through his chest or beard"): how close the handle,
## from its end to where the head starts, comes to his skin, shirt and beard (his arms and hands don't count: they
## hold it). For the test and the preview tool (slow: it skins every point of the body by hand).
const CLAVICLE_MAX := 25.0  ## degrees the collarbones turn toward the fists
const HANDLE_ROOM := 0.75  ## m of handle checked from its end (past that the head sits beside his shoulder)
var measure_clearance := false
var clearance := 0.0  ## m, this frame (measure_clearance on)
var clear_part := ""  ## the body bone nearest the handle
var clear_along := 0.0  ## m along the handle from its end, where it comes nearest (the tools)
var clearance_hair := 0.0  ## the same for his hair and beard braids (they hang down his front)
func _clearance(sk: Skeleton3D, end: Vector3, dir: Vector3) -> void:
	clearance = INF
	clearance_hair = INF
	var skip := ["arm", "hand", "index", "middle", "ring", "pinky", "thumb", "clavicle"]
	var sk_world := sk.global_transform
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", false, false):
		if not mi.visible or mi.skin == null or mi.mesh == null:
			continue
		var skin := mi.skin
		var bind_bone := []
		var bind_x := []
		for i in skin.get_bind_count():
			var bi := sk.find_bone(skin.get_bind_name(i))
			bind_bone.append(bi)
			bind_x.append(sk.get_bone_global_pose(maxi(bi, 0)) * skin.get_bind_pose(i))
		for sf in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(sf)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones = arr[Mesh.ARRAY_BONES]
			var weights = arr[Mesh.ARRAY_WEIGHTS]
			if bones == null or weights == null or verts.is_empty():
				continue
			var per: int = (bones as PackedInt32Array).size() / verts.size()
			for vi in range(0, verts.size(), 2):
				var top := 0
				var p := Vector3.ZERO
				for k in per:
					var wgt: float = weights[vi * per + k]
					if wgt <= 0.0:
						continue
					var bi: int = bones[vi * per + k]
					p += ((bind_x[bi] as Transform3D) * verts[vi]) * wgt
					if wgt > float(weights[vi * per + top]):
						top = k
				var main: int = bind_bone[bones[vi * per + top]]
				var bname := sk.get_bone_name(main) if main >= 0 else ""
				var skipped := false
				for word: String in skip:
					if word in bname:
						skipped = true
						break
				if skipped:
					continue
				var wp := sk_world * p
				var along := clampf((wp - end).dot(dir), 0.0, HANDLE_ROOM * grip_scale)
				var dist := wp.distance_to(end + dir * along)
				if bname.begins_with("hair"):
					clearance_hair = minf(clearance_hair, dist)
				elif dist < clearance:
					clearance = dist
					clear_part = bname
					clear_along = along


## A world turn as the same turn in skeleton space (the skeleton is a little wider than tall).
static func _to_sk_turn(to_sk: Basis, q: Quaternion) -> Quaternion:
	var ax := q.get_axis() if q.get_angle() > 1e-5 else Vector3.UP
	return Quaternion((to_sk * ax).normalized(), q.get_angle())


## One fist to `target` (world), its hole along `dir`: the hand turns, then the arm reaches (three rounds: each
## changes the other a little). The elbow stays on the side the animation bent it.
func _fist_to(sk: Skeleton3D, side: String, up_b: int, low_b: int, hand_b: int, target: Vector3, dir: Vector3) -> void:
	var to_sk := sk.global_transform.affine_inverse()
	# the elbow out to his side and down, a little back (owner, Nov 19: the arms were folded into his belly), mixed with
	# where the move itself bends it (ELBOW_OWN: the Foreman's elbows)
	var rb := rig.global_basis.orthonormalized()
	var out := rb.x if side == "_r" else -rb.x
	var pole := (to_sk.basis * (out * ELBOW_OUT.x - rb.y * ELBOW_OUT.y + rb.z * ELBOW_OUT.z)).normalized()
	var dir_sk := (to_sk.basis * dir).normalized()
	var t_sk := to_sk * target
	var A := sk.get_bone_global_pose(up_b).origin
	var line := (t_sk - A).normalized()
	var own := sk.get_bone_global_pose(low_b).origin - A
	own = own - own.dot(line) * line
	if DwarfRig.iron_trial and rig.player_motion and side=="_l" and rig.shield_grip.get_child_count()>0:
		pole=(to_sk.basis*(out*1.28-rb.y*.57+rb.z*.22)).normalized()
	elif rig.player_motion and rig.tool_look == "crossbow":
		pole = (to_sk.basis * (out * 0.88 - rb.y * 0.55 - rb.z * 0.26)).normalized()
	elif own.length() > 1e-3:
		pole = pole.lerp(own.normalized(), ELBOW_OWN).normalized()
	for i in 8:
		_turn_fist(sk, side, dir_sk)
		if i>=2 and DwarfRig.iron_trial and rig.free_swing(rig.tool_look):
			# Resolve the free rotation about the handle. A direction alone
			# leaves palm roll undefined, particularly on the shield hand.
			var wrist:=sk.get_bone_global_pose(hand_b)
			var kn:Array=_knuckles[side]
			var palm:Vector3=(sk.get_bone_global_pose(kn[0]).origin+sk.get_bone_global_pose(kn[1]).origin)*.5-wrist.origin
			var reach:=wrist.origin-sk.get_bone_global_pose(low_b).origin
			var a:=palm.slide(dir_sk)
			var b:=reach.slide(dir_sk)
			if a.length()>.001 and b.length()>.001 and (side=="_l" or b.length()>.35*reach.length()):
				var turn:=a.signed_angle_to(b,dir_sk)
				wrist.basis=Basis(dir_sk,turn*.65)*wrist.basis
				_set_turn(sk,hand_b,wrist)
		var hand_basis := sk.get_bone_global_pose(hand_b).basis
		_measure(sk, side)
		var c := left_center if side == "_l" else fist_center
		var wrist_at := t_sk - ((to_sk * c) - sk.get_bone_global_pose(hand_b).origin)
		_reach(sk, up_b, low_b, hand_b, wrist_at, pole)
		var g := sk.get_bone_global_pose(hand_b)
		g.basis = hand_basis
		_set_turn(sk, hand_b, g)


## Turns one hand so the hole through its fist points along `dir_sk` (skeleton space).
func _turn_fist(sk: Skeleton3D, side: String, dir_sk: Vector3) -> void:
	var to_sk := sk.global_transform.affine_inverse()
	var a := _grip_axis(sk, side)
	var hand_b: int = _hands[side]
	var g := sk.get_bone_global_pose(hand_b)
	g.basis = Basis(Quaternion((to_sk.basis * a).normalized(), dir_sk)) * g.basis
	_set_turn(sk, hand_b, g)


## Stay perpendicular even when both the baked edge and the preferred
## fallback point along the handle. A zero axis makes the wrist basis singular.
static func _swing_tangent(normal: Vector3, preferred: Vector3, fallback: Vector3) -> Vector3:
	var tangent := preferred.slide(normal)
	if tangent.length_squared() < 1e-6:
		tangent = fallback.slide(normal)
	if tangent.length_squared() < 1e-6:
		tangent = normal.cross(Vector3.UP if absf(normal.y) < 0.9 else Vector3.RIGHT)
	return tangent.normalized()


## Project an inward swing onto the tangent at the fist. Follow the moving
## torso, including the turning third hit, instead of clamping to world forward.
func _clear_torso(sk: Skeleton3D, dir: Vector3) -> Vector3:
	var world := sk.global_transform
	_measure(sk)
	var axis := dir
	for joint in ["spine_02", "spine_03", "Head"]:
		var center := world * sk.get_bone_global_pose(sk.find_bone(joint)).origin
		var radial := fist_center - center
		var distance := radial.length()
		if distance < 0.001:
			continue
		var normal := radial / distance
		var radius := 0.25 if joint == "Head" else 0.34
		var limit := -sqrt(maxf(0.0, 1.0 - pow(radius / distance, 2)))
		var dot := axis.dot(normal)
		if dot < limit:
			var tangent := _swing_tangent(normal, axis, normal.cross(rig.global_basis.y))
			axis = (tangent * sqrt(1.0 - limit * limit) + normal * limit).normalized()
	return axis


## The tool holder's turn (world) for a one-handed pack swing: the handle along the pack weapon's, the blade's edge
## facing the way the pack's weapon leads the swing.
func _one_aim(sk: Skeleton3D, p: Dictionary) -> Basis:
	var skb := sk.global_transform.basis
	var dir := (skb * (p.handle as Vector3)).normalized()
	if p.has("tip"):  # (the owner's filmed moves: the weapon's tip at the filmed spot against his body)
		# (only for a low weapon: the hit and after it; raised, his stick's own direction looked right; owner, Nov 20)
		var low_share := clampf(-(p.tip as Vector3).y * 2.0, 0.0, 1.0)
		if low_share > 0.0:
			dir = dir.slerp(_tip_dir(sk, p.tip as Vector3, p.handle as Vector3), low_share)
		dir = _clear_head(sk, dir)
	if rig.player_motion and rig.tool_look in ["sword", "mace"]:
		dir = _clear_torso(sk, dir)
	var E := _swing_tangent(dir, skb * (p.edge as Vector3), -rig.global_basis.z)
	var blade := _blade_of(rig.grip.get_child(rig.grip.get_child_count() - 1))
	var lb := Basis(blade, Vector3.UP, blade.cross(Vector3.UP))
	return Basis(E, dir, E.cross(dir)) * lb.inverse()


## The way the weapon points from the right fist so its tip aims at `tip` (F389 chat 13): the stick tip's spot against
## the owner's body from the middle of his shoulders (skeleton space), in shoulder widths (x his left, z front) and
## shoulder heights above the floor (y up), measured on the dwarf in his own; the lean to the front stays the handle's. The owner's long arm carries his fist far out, the dwarf's short one
## can't, so the wrist turns the weapon further out instead (owner, Nov 20: "my sword is so much further out").
func _tip_dir(sk: Skeleton3D, tip: Vector3, handle: Vector3) -> Vector3:
	var sw := sk.global_transform
	var l := sw * sk.get_bone_global_pose(sk.find_bone("upperarm_l")).origin
	var r := sw * sk.get_bone_global_pose(sk.find_bone("upperarm_r")).origin
	var hand := sw * sk.get_bone_global_pose(_hands["_r"]).origin
	var b := sw.basis.orthonormalized()  # (directions only: his skeleton is squashed)
	var mid := (l + r) * 0.5
	var height := (mid - rig.global_position).dot(rig.global_basis.y.normalized())  # (his shoulders above his feet)
	var at := mid + b * Vector3(tip.x * l.distance_to(r), tip.y * height, 0.0)
	# (only left-right and up-down come from the spot, what the owner sees from the front and behind; the lean toward
	# the front keeps the filmed handle's: measured in shoulder widths it tipped the raised sword far forward)
	var d := b.inverse() * (at - hand)
	d.z = 0.0
	var flat := sqrt(maxf(1.0 - handle.z * handle.z, 0.0))
	d = d.normalized() * flat if d.length() > 1e-4 else Vector3(handle.x, handle.y, 0.0)
	return (b * Vector3(d.x, d.y, handle.z)).normalized()


## A raised sword/mace tips back until it clears his head (F389 chat 13: the owner's stick passes just behind his head
## in the wind-up; the dwarf's head is much bigger next to his short arm, and the same direction cut through it).
## Also his face and beard (chat 14: sword hit 3's twirl cut through the beard): the keep-out balls on the head and neck
## bones, the blade turned away from the ball it touches (and a little back, as before) until it clears them all.
const HEAD_ROOM := 0.17  ## m round the middle of his head (and hair)
const HEAD_FROM := 0.10  ## m of handle past the fist left out (his fist really sits beside his ear in the twirl)
const HEAD_KEEP := 0.03  ## m the blade stays off his face and beard
func _clear_head(sk: Skeleton3D, dir: Vector3) -> Vector3:
	if _shapes.is_empty():
		_fit_shapes(sk)
	var sw := sk.global_transform
	var head_b := sk.find_bone("Head")
	var balls: Array = [[sw * sk.get_bone_global_pose(head_b).origin + rig.global_basis.y.normalized() * 0.10, HEAD_ROOM]]
	for shape: Array in _shapes:
		if shape[0] == head_b or sk.get_bone_name(shape[0]) == "neck_01":
			balls.append([sw * sk.get_bone_global_pose(shape[0]) * (shape[1] as Vector3), float(shape[2]) + HEAD_KEEP])
	var hand := sw * sk.get_bone_global_pose(_hands["_r"]).origin
	var back := rig.global_basis.z.normalized()  # (he faces -Z)
	var length := 0.8
	var d := dir
	for i in 16:
		var worst := 0.0
		var away := Vector3.ZERO
		for ball: Array in balls:
			var c: Vector3 = ball[0]
			var t := clampf((c - hand).dot(d), HEAD_FROM, length)
			var q := hand + d * t
			var need: float = float(ball[1]) - q.distance_to(c)
			if need > worst:
				worst = need
				away = (q - c).normalized() if q.distance_to(c) > 1e-3 else back
		if worst <= 0.0:
			return d
		var axis := d.cross((away + back * 0.5).normalized())
		if axis.length() < 1e-3:
			axis = d.cross(back)
		if axis.length() < 1e-3:
			return d
		d = d.rotated(axis.normalized(), deg_to_rad(8.0))
	return d


## Which way the blade sticks out from the handle (tool holder space, square to the handle; cached per tool): the
## model's points in the top quarter of the handle's length, away from the handle's middle line. A maul's head
## sticks out both ways evenly: then any side does.
var _blades := {}
func _blade_of(tool: Node3D) -> Vector3:
	var id := tool.get_instance_id()
	if _blades.has(id):
		return _blades[id]
	var off: Vector3 = _handle_of(tool, Vector3.UP)[0]
	var pts: Array[Vector3] = []
	var lo := INF
	var hi := -INF
	for mi: MeshInstance3D in tool.find_children("*", "MeshInstance3D", true, false):
		var x := Transform3D()
		var n: Node = mi
		while n != tool and n is Node3D:
			x = (n as Node3D).transform * x
			n = n.get_parent()
		x = tool.transform * x
		if mi.mesh:
			for sf in mi.mesh.get_surface_count():
				for v: Vector3 in mi.mesh.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]:
					var pt := x * v
					pts.append(pt)
					lo = minf(lo, pt.y)
					hi = maxf(hi, pt.y)
	# the way the head spreads out most (a double-bit great axe sticks out both ways evenly: its two sides cancel in a
	# plain sum, which then pointed the flat side forward, owner chat 11), then which of the two ways sticks out more
	var sum := Vector3.ZERO
	var xx := 0.0
	var zz := 0.0
	var xz := 0.0
	for pt in pts:
		if pt.y > hi - (hi - lo) * 0.25:
			var out := Vector3(pt.x - off.x, 0, pt.z - off.z)
			sum += out * out.length()  # (the far points count most: the blade's edge)
			xx += out.x * out.x
			zz += out.z * out.z
			xz += out.x * out.z
	var ang := 0.5 * atan2(2.0 * xz, xx - zz)  # (the main spread's direction in the x-z plane)
	var found := Vector3(cos(ang), 0, sin(ang))
	if found.dot(sum) < 0.0:
		found = -found
	_blades[id] = found
	return found


## Gives a bone the turn of `pose` (skeleton space), keeping its own size (DwarfProportions). Setting the whole pose
## (set_bone_global_pose) also rewrote the size from the squashed bones above it, and it grew a little every frame
## (the left hand reached millions, Nov 19).
static func _set_turn(sk: Skeleton3D, bone: int, pose: Transform3D) -> void:
	var parent := sk.get_bone_parent(bone)
	var above := sk.get_bone_global_pose(parent).basis if parent >= 0 else Basis()
	sk.set_bone_pose_rotation(bone, (above.inverse() * pose.basis).get_rotation_quaternion())


## Two-bone reach: turns the upper arm and the forearm so the wrist (hand bone) lands on `at` (skeleton space).
static func _reach(sk: Skeleton3D, up_b: int, low_b: int, hand_b: int, at: Vector3, pole := Vector3.ZERO) -> void:
	for i in 2:  # (the squashed dwarf bones lose a little of each turn: twice)
		var A := sk.get_bone_global_pose(up_b).origin
		var B := sk.get_bone_global_pose(low_b).origin
		var C := sk.get_bone_global_pose(hand_b).origin
		var a := (B - A).length()
		var b := (C - B).length()
		var to := at - A
		var d := clampf(to.length(), absf(a - b) + 0.001, a + b - 0.001)
		var dir := to.normalized()
		var bend := (B - A) - (B - A).dot(dir) * dir  # (where the elbow points now)
		if pole != Vector3.ZERO:  # (or where it's told to point: the great weapons' elbows out to the sides)
			bend = pole - pole.dot(dir) * dir
		if bend.length() < 1e-4:
			bend = (C - A).cross(Vector3.UP).cross(dir)
		bend = bend.normalized()
		var cos_a := clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
		var elbow := A + a * (dir * cos_a + bend * sqrt(1.0 - cos_a * cos_a))
		var g := sk.get_bone_global_pose(up_b)
		g.basis = Basis(Quaternion((B - A).normalized(), (elbow - A).normalized())) * g.basis
		_set_turn(sk, up_b, g)
		B = sk.get_bone_global_pose(low_b).origin
		C = sk.get_bone_global_pose(hand_b).origin
		g = sk.get_bone_global_pose(low_b)
		g.basis = Basis(Quaternion((C - B).normalized(), (A + dir * d - B).normalized())) * g.basis
		_set_turn(sk, low_b, g)


## Swinging the sword or the mace, the shield is held up in front of his chest (owner's videos, F389 chat 13: his
## left fist stays at his chest the whole combo). Copying the video's arm directions put the dwarf's fist out at his side
## (his chest and belly are much wider than the owner's), so the fist reaches for a spot in front of his chest instead:
## GUARD (in his own arm lengths, along the low spine's turned axes: front, to his right, up), the elbow out and down.
const GUARD := Vector3(0.72, 0.42, -0.30)
const GUARD_TWIST := 0.25  ## share of his body's twist the guard spot follows
var guard_pole := Vector2(0.7, -0.7)  ## where the guard's elbow points: out to his left, up (shares)
var guard_miss := 0.0  ## how far the left fist ended from its guard spot (share of his arm; tools)
func _guard(sk: Skeleton3D) -> void:
	var up_b := sk.find_bone("upperarm_l")
	var low_b := sk.find_bone("lowerarm_l")
	var hand_b: int = _hands["_l"]
	var ch := sk.find_bone("spine_01")  # (halfway between the hips and the chest: turning with the chest, the guard swung
	# off to his side when the wind-up turns his chest; owner, Nov 20: "the left arm should be like in my picture")
	var turn := sk.get_bone_global_pose(ch).basis.get_rotation_quaternion() * sk.get_bone_global_rest(ch).basis.get_rotation_quaternion().inverse()
	# (only a quarter of his twist: the owner holds the shield in front of him all through the swing; owner, Nov 20:
	# "the arm should be exactly the same as picture 3", with the guard following the low spine it moved at the start)
	turn = Quaternion.IDENTITY.slerp(turn, GUARD_TWIST)
	var front := turn * Vector3.BACK  # (the skeleton faces +Z, his left is +X)
	var left := turn * Vector3.RIGHT
	var up := turn * Vector3.UP
	var A := sk.get_bone_global_pose(up_b).origin
	var arm := A.distance_to(sk.get_bone_global_pose(low_b).origin) + sk.get_bone_global_pose(low_b).origin.distance_to(sk.get_bone_global_pose(hand_b).origin)
	# (measured from the middle of his chest and where the shoulder sits standing straight: the twist at the start brought
	# his left shoulder far forward, and a spot measured from it popped the elbow up)
	var c3 := sk.find_bone("spine_03")
	var calm := sk.get_bone_global_pose(c3).origin + turn * (sk.get_bone_global_rest(up_b).origin - sk.get_bone_global_rest(c3).origin)
	var at := calm + arm * (front * GUARD.x - left * GUARD.y + up * GUARD.z)
	var before := [sk.get_bone_pose_rotation(up_b), sk.get_bone_pose_rotation(low_b)]
	_reach(sk, up_b, low_b, hand_b, at, left * guard_pole.x + up * guard_pole.y)
	guard_miss = (sk.get_bone_global_pose(hand_b).origin - at).length() / maxf(arm, 0.001)  # (share of his arm)
	if _one_w < 1.0:  # (eases in and out with the swing)
		sk.set_bone_pose_rotation(up_b, (before[0] as Quaternion).slerp(sk.get_bone_pose_rotation(up_b), _one_w))
		sk.set_bone_pose_rotation(low_b, (before[1] as Quaternion).slerp(sk.get_bone_pose_rotation(low_b), _one_w))


## Not blocking, the shield hangs upright at his side (owner, Nov 19: "tilt the shield more", a picture with the line
## straight up and down): the shield lies along the forearm, and the animation's forearm slants in over his round
## belly, so the forearm hangs straight down from the elbow instead, a little out from his side.
const SHIELD_HANG_OUT := 10.0  ## degrees out from straight down
var _hang := 0.0  ## 0 = the animation's arm (blocking, bashing), 1 = hanging straight


## Puts the shield on: the left fist round its grip, its strap along the forearm, its face away from his body.
var shield_elbow:=Vector3.ZERO

func _braced_shield(sk: Skeleton3D, board: Node3D) -> void:
	var axes := rig.global_basis.orthonormalized()
	var root := sk.global_transform
	var center := root*sk.get_bone_global_pose(sk.find_bone("spine_02")).origin
	if rig._roll_on():
		var spine:=sk.find_bone("spine_02")
		var body:Transform3D=root*sk.get_bone_global_pose(spine)*rig._bind_poses[spine].affine_inverse()*rig._model_to_skel
		axes=body.basis.orthonormalized()*Basis(Vector3.UP,PI)
	var bash := 0.
	if rig.style.weapon=="shield":
		bash=smoothstep(.06,.34,rig.style.phase)*(1.-smoothstep(.45,.89,rig.style.phase))
	var guard := maxf(rig.style.brace,bash)
	# Reach from the moving shoulder. A chest-relative target can pass
	# behind the elbow when the torso turns into a cross-body strike.
	var upper:=sk.find_bone("upperarm_l")
	var fore:=sk.find_bone("lowerarm_l")
	var shoulder:=root*sk.get_bone_global_pose(upper).origin
	var counter:=_counter*(1.-guard)
	var arm:=Vector3(.161-.032*counter,-.108+.056*absf(counter),-.334+.078*counter)
	var at:=axes.inverse()*(shoulder-center)+arm*grip_scale
	at.x=minf(at.x,(-.145-.022*counter)*grip_scale)
	var goal:=center+axes*at.lerp(Vector3(-.07,.018,-.49-.115*bash)*grip_scale,guard)
	var up:=axes*Vector3(-.11,1.,.06).normalized()
	_reach_shoulder(sk,"_l",goal)
	_fist_to(sk,"_l",upper,fore,_hands["_l"],goal,up)
	_measure(sk,"_l")
	# Grip and elbow define the cuff axis. The hand supplies roll only.
	var elbow:=root*sk.get_bone_global_pose(fore).origin
	shield_elbow=elbow
	var along:=(elbow-left_center).normalized()
	var vertical:=left_axis.slide(along).normalized()
	if vertical.dot(up)<0.:vertical=-vertical
	if vertical.length_squared()<.01:vertical=up.slide(along).normalized()
	var orient:=Basis(along,vertical,along.cross(vertical))
	var model := board.get_child(0) as Node3D
	var fit := Transform3D(orient*Basis.from_scale(model.scale),left_center)
	fit.origin -= fit.basis*Vector3(-.126,.272,-.097)
	var hand := root*sk.get_bone_global_pose(_hands["_l"])
	rig.left_hand.scale=Vector3.ONE/hand.basis.get_scale()
	rig.shield_grip.transform=(hand*rig.left_hand.transform).affine_inverse()*fit*(board.transform*model.transform).affine_inverse()

func _wear_shield(sk: Skeleton3D) -> void:
	var board := rig.shield_grip.get_child(-1) as Node3D
	if board.has_meta("arm_strap"):
		_braced_shield(sk,board)
		return
	# (a sword/mace swing's pose holds the shield in front of his chest: the owner's videos, F389 chat 13)
	# (UAL 2's moves keep the standing shield, hanging at his side: the pack's own guard sank it into his belly and
	# face; owner, chat 15: "the left one with the shield should not move at all")
	var ual := _one_w > 0.0 and _ual
	var blocking: bool = rig._hold != "" or (bool(rig.tree.get("parameters/upper/active")) and not ual) or (_one_w > 0.0 and not ual)
	_hang = move_toward(_hang, 0.0 if blocking else 1.0, get_process_delta_time() * 6.0) if rig.is_inside_tree() else _hang
	# (UAL 2's moves bring their own shield arm, held still against his chest: one_ual_bake.gd; owner, chat 15)
	if _one_w > 0.0 and not _ual:
		_guard(sk)
	if rig.player_motion and rig._hold == "shield":
		var world := sk.global_transform
		var axes := rig.global_basis.orthonormalized()
		var center := world * sk.get_bone_global_pose(sk.find_bone("spine_02")).origin
		var bash:=0.
		if rig.style.weapon=="shield":
			bash=smoothstep(.14,.34,rig.style.phase)*(1.-smoothstep(.45,.89,rig.style.phase))
		var at := center + axes * Vector3(.035-.09*bash,.02+.055*bash,-.37-.21*bash)
		_reach_shoulder(sk, "_l", at)
		_fist_to(sk, "_l", sk.find_bone("upperarm_l"), sk.find_bone("lowerarm_l"), _hands["_l"], at, axes.y)
	if _hang > 0.0:
		var sk_world := sk.global_transform
		var up_b := sk.find_bone("upperarm_l")
		var low_b := sk.find_bone("lowerarm_l")
		var hand_b: int = _hands["_l"]
		var elbow := sk_world * sk.get_bone_global_pose(low_b).origin
		var wrist := sk_world * sk.get_bone_global_pose(hand_b).origin
		var out := -rig.global_basis.x.normalized()  # (his left: he faces -Z)
		var down := (-rig.global_basis.y.normalized()).rotated(rig.global_basis.z.normalized(), deg_to_rad(SHIELD_HANG_OUT))
		if down.dot(out) < 0.0:
			down = (-rig.global_basis.y.normalized()).rotated(rig.global_basis.z.normalized(), -deg_to_rad(SHIELD_HANG_OUT))
		var hang_at := elbow + down * elbow.distance_to(wrist)
		_reach(sk, up_b, low_b, hand_b, sk_world.affine_inverse() * wrist.lerp(hang_at, _hang))
	var shield := rig.shield_grip.get_child(rig.shield_grip.get_child_count() - 1) as Node3D
	var model := shield.get_child(0) as Node3D if shield.get_child_count() > 0 else null
	if model == null:
		return
	var sk_world := sk.global_transform
	_measure(sk, "_l")
	var wrist := sk_world * sk.get_bone_global_pose(_hands["_l"]).origin
	var elbow := sk_world * sk.get_bone_global_pose(sk.get_bone_parent(_hands["_l"])).origin
	# the shield's own directions (in its holder's space): along the grip, grip -> strap, and its face
	var m := shield.transform * model.transform
	var g := m * SHIELD_GRIP
	var u := (m.basis * SHIELD_GRIP_DIR).normalized()
	var v := (m * SHIELD_STRAP - g)
	v = (v - v.dot(u) * u).normalized()
	var own := Basis(u, v, u.cross(v))
	var face := (m.basis * SHIELD_FACE).normalized()
	var chest := sk_world * sk.get_bone_global_pose(sk.find_bone("spine_03")).origin
	var best: Transform3D
	var best_out := -INF
	for flip: float in [1.0, -1.0]:  # (the grip fits the fist both ways round: the one with the face out is right)
		var U: Vector3 = left_axis * flip
		var V := elbow - wrist
		V = (V - V.dot(U) * U).normalized()
		var b := Basis(U, V, U.cross(V)) * own.inverse()
		var out := (b * face).dot((left_center - chest).normalized())
		if out > best_out:
			best_out = out
			best = Transform3D(b, left_center - b * g)
	# the fist slides along the grip (its wrap is 16 cm) until the loops sit on the forearm
	var mid := Vector3.ZERO
	for l: Vector3 in SHIELD_LOOPS:
		mid += best * (m * l)
	mid /= SHIELD_LOOPS.size()
	var fore := (elbow - wrist).normalized()
	var on_arm := wrist + fore * (mid - wrist).dot(fore)
	var grip_dir := (best.basis * u).normalized()
	best.origin += grip_dir * clampf((on_arm - mid).dot(grip_dir), -GRIP_SLIDE_MAX, GRIP_SLIDE_MAX)
	if rig.player_motion and rig._hold == "shield":
		# Pivot around the grip so the two strap centres track the forearm.
		var radial := mid - left_center
		var tangent := grip_dir.cross(radial)
		var correction := (on_arm - mid).dot(tangent) / maxf(tangent.length_squared(), 0.001)
		var adjust := Basis(grip_dir, clampf(correction, -0.20, 0.20))
		best = Transform3D(adjust * best.basis, left_center + adjust * (best.origin - left_center))
	if _hang > 0.0 and shield_tilt != 0.0:
		var pivot := left_center
		var face_w := (best.basis * face).normalized()
		var to_elbow := elbow - pivot
		var turn := Basis(grip_dir, deg_to_rad(shield_tilt) * _hang)
		if (turn * to_elbow - to_elbow).dot(face_w) < 0.0:
			turn = turn.inverse()
		best = Transform3D(turn * best.basis, pivot + turn * (best.origin - pivot))
	var hand_world := sk_world * sk.get_bone_global_pose(_hands["_l"])
	var socket: Node3D = rig.left_hand
	socket.scale = Vector3.ONE / hand_world.basis.get_scale()
	rig.shield_grip.transform = (hand_world * socket.transform).affine_inverse() * best * shield.transform.affine_inverse()


## Measures a tool's handle from its model (cached per tool): its middle line (the points 3-12 cm from its end) and
## its end, along the holder's axis `ax`.
func _handle_of(tool: Node, ax: Vector3) -> Array:
	var id := tool.get_instance_id()
	if _handles.has(id):
		return _handles[id]
	var pts: Array[Vector3] = []
	for mi: MeshInstance3D in tool.find_children("*", "MeshInstance3D", true, false):
		var x := Transform3D()  # (the mesh's place in the tool, from the nodes in between)
		var n: Node = mi
		while n != tool and n is Node3D:
			x = (n as Node3D).transform * x
			n = n.get_parent()
		x = (tool as Node3D).transform * x
		if mi.mesh:
			for sf in mi.mesh.get_surface_count():
				for v: Vector3 in mi.mesh.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]:
					pts.append(x * v)
	var found := [Vector3.ZERO, 0.0]
	if not pts.is_empty():
		var lo := INF
		var hi := -INF
		for p in pts:
			lo = minf(lo, p.dot(ax))
			hi = maxf(hi, p.dot(ax))
		var from := lo if ax == Vector3.UP else (lo + hi) / 2.0 - 0.1  # (the spear: round its middle, where he holds it)
		var mid := Vector3.ZERO
		var k := 0
		for p in pts:
			var along := p.dot(ax)
			if along > from + 0.03 and along < from + 0.12:
				mid += p - ax * along
				k += 1
		found = [mid / maxf(k, 1), lo]
	_handles[id] = found
	return found


## The way it was before the fists (for the page's "Before"): the carry and the spear's aim turned the tool holder
## about the wrist, and the fingers stayed as the animation had them.
func _old_hold(sk: Skeleton3D) -> void:
	var socket: Node3D = rig.right_hand
	var hand_world := sk.global_transform * sk.get_bone_global_pose(_hands["_r"])
	socket.scale = Vector3.ONE / hand_world.basis.get_scale()
	var s_world := hand_world * socket.transform
	var was := s_world * rig.grip_local
	was.basis = was.basis.orthonormalized()
	var turn := Basis(rig.hold_turn(was.basis))
	var now := Transform3D(turn * was.basis, s_world.origin + turn * (was.origin - s_world.origin))
	rig.grip.transform = s_world.affine_inverse() * now


## Measures the hole through the right fist (world space): the finger joints ring the handle. (side "_l": the left
## fist, into left_center / left_axis.)
func _measure(sk: Skeleton3D, side := "_r") -> void:
	if side == "_l":
		var keep := [fist_center, fist_axis, fist_radius, fist_half]
		_measure_side(sk, "_l")
		left_center = fist_center
		left_axis = fist_axis
		fist_center = keep[0]; fist_axis = keep[1]; fist_radius = keep[2]; fist_half = keep[3]
		return
	_measure_side(sk, side)


# Direction-only iterations need two knuckles. Fit the full circle only
# when the caller needs the palm centre, width or radius.
func _grip_axis(sk: Skeleton3D, side: String) -> Vector3:
	var world := sk.global_transform
	var kn: Array = _knuckles[side]
	var index := world * sk.get_bone_global_pose(kn[0]).origin
	var pinky := world * sk.get_bone_global_pose(kn[1]).origin
	return (index - pinky).normalized()


func _measure_side(sk: Skeleton3D, side: String) -> void:
	var sk_world := sk.global_transform
	var ring: Array = _ring[side]
	var kn: Array = _knuckles[side]
	var index := sk_world * sk.get_bone_global_pose(kn[0]).origin
	var pinky := sk_world * sk.get_bone_global_pose(kn[1]).origin
	fist_axis = (index - pinky).normalized()
	fist_half = (index - pinky).length() / 2.0 + FINGER_HALF
	# A circle through the ring of joints, seen along the axis (least squares).
	var u := fist_axis.cross(Vector3.UP if absf(fist_axis.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := fist_axis.cross(u)
	var mid := (index + pinky) / 2.0
	var sxx := 0.0; var sxy := 0.0; var syy := 0.0; var sx := 0.0; var sy := 0.0
	var sxz := 0.0; var syz := 0.0; var sz := 0.0
	var n := float(ring.size())
	for bone: int in ring:
		var p := sk_world * sk.get_bone_global_pose(bone).origin
		var x := (p - mid).dot(u)
		var y := (p - mid).dot(v)
		var z := x * x + y * y
		sxx += x * x; sxy += x * y; syy += y * y; sx += x; sy += y
		sxz += x * z; syz += y * z; sz += z
	# x^2 + y^2 + a x + b y + c = 0
	var m := Basis(Vector3(sxx, sxy, sx), Vector3(sxy, syy, sy), Vector3(sx, sy, n))  # (columns; symmetric)
	if absf(m.determinant()) < 1e-12:
		fist_center = mid
		return
	var abc := m.inverse() * Vector3(-sxz, -syz, -sz)
	var cx := -abc.x / 2.0
	var cy := -abc.y / 2.0
	fist_center = mid + u * cx + v * cy
	fist_radius = sqrt(maxf(cx * cx + cy * cy - abc.z, 0.0))
