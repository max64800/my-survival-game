extends RefCounted
## Combat choreography in the dwarf's frame. Angles describe the weapon shaft
## (azimuth, elevation), followed by ribcage twist and forward lean in degrees.
## Every track goes through load, contact, follow-through and recovery.
const PATHS={
	"sword":[
		[Vector4(101,48,29,-6),Vector4(4,6,-9,11),Vector4(-66,-19,-25,14)],
		[Vector4(-58,-25,-24,9),Vector4(-4,9,8,6),Vector4(86,46,23,-5)],
		[Vector4(34,83,21,-13),Vector4(-3,0,-8,17),Vector4(-30,-48,-18,19)]],
	"mace":[
		[Vector4(88,26,25,-5),Vector4(4,-2,-7,10),Vector4(-52,-21,-20,13)],
		[Vector4(-48,33,-23,0),Vector4(-6,-5,5,12),Vector4(63,-28,19,12)],
		[Vector4(67,-42,24,14),Vector4(3,6,-5,7),Vector4(-24,61,-18,-6)],
		[Vector4(21,92,12,-15),Vector4(-4,-9,-8,20),Vector4(-16,-62,-14,24)]],
	"spear":[
		[Vector4(18,9,20,-4),Vector4(0,2,-10,10),Vector4(-2,-2,-14,13)],
		[Vector4(14,-19,26,11),Vector4(0,8,-14,8),Vector4(-3,14,-19,4)],
		[Vector4(0,0,10,2),Vector4(0,0,0,8),Vector4(0,0,-9,7)]],
	"axe":[[Vector4(76,62,27,-9),Vector4(5,-12,-9,13),Vector4(-40,-49,-19,18)]],
	"pickaxe":[[Vector4(31,95,12,-12),Vector4(1,-19,-8,16),Vector4(-8,-53,-10,22)]],
	"axe_2h":[
		[Vector4(91,53,29,-6),Vector4(7,-3,-7,11),Vector4(-68,-22,-24,15)],
		[Vector4(-62,7,-25,9),Vector4(-4,6,7,8),Vector4(81,34,22,-4)],
		[Vector4(27,98,17,-13),Vector4(0,-8,-8,19),Vector4(-18,-49,-14,24)]],
	"mace_2h":[
		[Vector4(96,14,32,6),Vector4(6,0,-8,9),Vector4(-71,-8,-25,13)],
		[Vector4(18,102,16,-13),Vector4(-2,-10,-6,20),Vector4(-6,-49,-9,24)]],
	"shield":[[Vector4(0,0,-20,-6),Vector4(0,0,13,14),Vector4(0,0,18,16)]],
	"fists":[[Vector4(0,0,23,-3),Vector4(0,0,-14,12),Vector4(0,0,-18,10)],
		[Vector4(0,0,-20,-3),Vector4(0,0,14,9),Vector4(0,0,18,11)]]}
const BEATS={
	"sword":[.49,.44,.72], "mace":[.61,.59,.65,.85], "spear":[.48,.55,.92],
	"axe_2h":[.86,.82,1.12], "mace_2h":[1.01,1.27], "shield":[.49], "fists":[.36,.41]}
const CONTACT={
	"sword":[.36,.33,.48], "mace":[.42,.39,.4,.52], "spear":[.36,.41,.42],
	"axe_2h":[.45,.38,.53], "mace_2h":[.46,.55], "shield":[.34], "fists":[.36,.38]}

# Iron Trial timings in seconds. Contact is shared by damage, trail and pose.
const TRIAL_LENGTHS := {
	"sword":[.87,.82,1.03], "mace":[.96,.86,.92,1.12], "spear":[.81,.78,.85],
	"axe_2h":[.91,.83,1.08], "mace_2h":[1.01,1.14], "shield":[.68], "fists":[.49,.56]}
const TRIAL_CONTACT := {
	"sword":[.39,.40,.43], "mace":[.41,.40,.42,.46], "spear":[.38,.40,.45],
	"axe_2h":[.43,.42,.47], "mace_2h":[.44,.48], "shield":[.39], "fists":[.41,.43]}
const STEP_LENGTH := {"sword":.56,"mace":.57,"axe_2h":.72,"mace_2h":.68,"spear":.43,"fists":.21,"shield":.29}

# Cumulative side/forward travel. Integrate differences so slow frames cannot
# stretch the step. Horizontal travel goes through the normal collision solver.
static func footwork(w:String,power:bool,index:int,t:float,mirror:=false) -> Vector2:
	if w not in STEP_LENGTH:return Vector2.ZERO
	var beat:=hit(w,power,index)
	var side:=1. if index%2==0 else -1.
	if mirror:side=-side
	if w=="shield" or (w=="spear" and index==2):side=0.
	var load:=smoothstep(0.,beat*.57,t)
	var push:=smoothstep(beat*.46,beat+.105,t)
	var settle:=smoothstep(beat+.105,.96,t)
	var length:float=STEP_LENGTH[w]*(1.65 if w=="spear" and index==2 else (1.17 if power else 1.))
	return length*Vector2(side*(.105*load-.39*push+.09*settle),-.075*load+1.075*push)

static func duration(w:String,heavy:bool,index:int,fallback:float) -> float:
	if DwarfRig.iron_trial and w in TRIAL_LENGTHS:
		if heavy:return 1.43 if w=="mace_2h" else 1.28
		return TRIAL_LENGTHS[w][maxi(index,0)%TRIAL_LENGTHS[w].size()]
	if heavy: return float({"axe_2h":1.53,"mace_2h":1.89}.get(w,fallback))
	if w not in BEATS: return fallback
	return BEATS[w][maxi(index,0)%BEATS[w].size()]

static func hit(w:String,heavy:bool,index:int) -> float:
	if DwarfRig.iron_trial and w in TRIAL_CONTACT:
		if heavy:return .50
		return TRIAL_CONTACT[w][maxi(index,0)%TRIAL_CONTACT[w].size()]
	if heavy: return .43 if w=="axe_2h" else .49
	if w in ["axe","pickaxe"]:return .55
	if not CONTACT.has(w):return .4
	return CONTACT[w][maxi(index,0)%CONTACT[w].size()]

var weapon:=""
var heavy:=false
var step:=0
var contact:=.4
var phase:=0.
var duration_sec:=1.
var weight:=0.
var pose:=Vector4.ZERO
var direction:=Vector3.UP
var edge:=Vector3.FORWARD
var stride:=0.
var brace:=0.
var spin:=false
var mirror_cut:=false
# Trial only. The same input has a repeatable response from neutral,
# after a roll and after a parry. The damage combo and parry bonus remain
# the authority's. These keys describe yaw, elevation, body turn and reach.
var entry: String = ""
var point_attack := false
var overhead := false

func select_entry(w:String, index:int, counter:bool, evaded:bool) -> void:
	entry = ""
	point_attack = false
	overhead = false
	if w not in ["sword","mace","spear"]:
		return
	if counter:
		entry = "parry"
	elif evaded:
		entry = "roll"
	match w:
		"sword":
			point_attack = counter or evaded
			overhead = not point_attack and index==2
		"mace": overhead = counter or (not evaded and index==3)
		"spear": point_attack = counter or evaded or index==2

func reach_arc(fallback:float) -> float:
	if point_attack:return 58. if weapon=="spear" else 66.
	if overhead:return 94.
	if weapon=="mace" and entry=="roll":return 136.
	if weapon=="spear" and step==0:return 152.
	return fallback

func keyed_cut(start:Vector4,side:float,t:float) -> Vector4:
	# The weapon follows the ribcage through the beat. Positive chest yaw
	# advances the right shoulder, even when the cut travels in reverse.
	var load_end:=contact*.49
	var follow:=contact+.247
	var right:=Vector4(122.,34.,-49.,1.)
	var left:=Vector4(-113.,12.,83.,1.)
	var hit_pose:=Vector4(0.,3.,38.,1.)
	if weapon=="mace":
		right=Vector4(109.,62.,-40.,1.)
		left=Vector4(-98.,-34.,78.,1.)
		hit_pose.y=-9.
		if step==2:
			right=Vector4(126.,3.,-54.,1.)
			left=Vector4(-114.,-8.,80.,1.)
		if entry=="roll":
			right.y=-32.
			left.y=48.
	elif weapon=="spear":
		right=Vector4(99.,-17.,-42.,1.)
		left=Vector4(-92.,24.,75.,1.)
		hit_pose.y=-5.
	elif step==1:
		left.y=39.
		right.y=6.
	var wind:=right if side>0. else left
	var finish:=left if side>0. else right
	var guard:=finish*Vector4(.77,.65,.74,.86)
	if overhead:
		load_end=contact*.63
		wind=Vector4(47.,86.,-24.,1.)
		hit_pose=Vector4(-4.,-12.,38.,1.)
		finish=Vector4(-34.,-51.,55.,1.)
		guard=Vector4(18.,-20.,8.,.36)
	elif point_attack:
		load_end=contact*.61
		wind=Vector4(13.,-5.,-37.,.24)
		hit_pose=Vector4(-3.,-4.,45.,1.)
		finish=Vector4(-6.,-5.,50.,1.)
		guard=Vector4(19.,7.,-7.,.16)
	if t<load_end:return start.lerp(wind,smoothstep(0.,load_end,t))
	var before:=t<contact
	if t<follow:
		var u:=(t-contact)/(contact-load_end if before else follow-contact)
		var v:=absf(sin(u*PI*.5))
		var endpoint:=wind if before else finish
		var cut:=hit_pose.lerp(endpoint,v)
		# Start the body slightly ahead of the hand and soften the wrist at extension.
		cut.z+=side*6.*v*(1.-v)
		if not overhead and not point_attack:
			cut.y+=sin(PI*v)*5.
		return cut
	return finish.lerp(guard,smoothstep(follow+.045,1.,t))

var review_phase:=-1.
var review_start:=Vector4.ZERO

var impact_hold:=0.

# Hold the rendered strike briefly on an actual hit. Recover the lost time
# before the end of the move without delaying controls or the next swing.
func strike_phase() -> float:
	if impact_hold<=0. or phase<contact:return phase
	var pause:=impact_hold/duration_sec
	return contact+(1.-contact)*clampf((phase-contact-pause)/(1.-contact-pause),0.,1.)

static func trial_arc(w:String,index:int,power:bool,fallback:float) -> float:
	match w:
		"sword":return 186. if index!=2 else 166.
		"mace":return 176. if index!=3 else 150.
		"spear":return 58. if index==2 else 152.
		"axe_2h":return 228. if power else 208.
		"mace_2h":return 98. if power else (202. if index==0 else 172.)
	return fallback
var _ids:Dictionary={}

func begin(w:String,power:bool,index:int,seconds:float) -> void:
	impact_hold=0.
	weapon=w if PATHS.has(w) else ""
	heavy=power
	step=maxi(index,0)
	contact=hit(w,heavy,step)
	duration_sec=maxf(.01,seconds)
	spin=(power and not DwarfRig.iron_trial and w in ["axe_2h","mace_2h"]) or (not DwarfRig.iron_trial and w=="spear" and step==2)
	phase=0.
	weight=0.

func stop() -> void:
	weapon=""
	weight=0.

func advance(delta:float,active:bool,guard:bool,speed:float) -> void:
	stride=fmod(stride+delta*speed*4.6,TAU)
	brace=move_toward(brace,1. if guard else 0.,delta*8.)
	if weapon.is_empty():return
	phase=review_phase if review_phase>=0. else minf(1.,phase+delta/duration_sec)
	if phase>=1. or not active:
		stop()
		return
	var keys:Array=PATHS[weapon][step%PATHS[weapon].size()]
	var a:Vector4=keys[0]
	var b:Vector4=keys[1]
	var c:Vector4=keys[2]
	var load_end:=contact*.56
	var follow:=contact+(1.-contact)*.38
	weight=smoothstep(0.,load_end,phase)*(1.-smoothstep(follow,1.,phase))
	# Accelerate through contact. Split the arc at the actual damage tick.
	if phase<contact:
		pose=a.lerp(b,pow(clampf((phase-load_end)/(contact-load_end),0.,1.),1.65))
	else:
		pose=b.lerp(c,1.-pow(1.-clampf((phase-contact)/(follow-contact),0.,1.),2.35))
	if spin:
		pose=Vector4(0,0,0,6.*sin(phase*PI))
		return
	var yaw:=Basis(Vector3.UP,-deg_to_rad(pose.x))
	direction=yaw*Basis(Vector3.RIGHT,deg_to_rad(pose.y))*Vector3.FORWARD
	var tangent:=Vector3(b.x-a.x,b.y-a.y,0.).normalized()
	edge=(yaw*Basis(Vector3.RIGHT,deg_to_rad(pose.y))*tangent).normalized()

# Map strike time to the source clip's authored contact, preserving its weight shift.
func sample(t:float,key:float) -> float:
	if weight<=0.:return t
	if t<=contact:return key*t/contact
	return key+(1.-key)*(t-contact)/(1.-contact)

func turn(sk:Skeleton3D,bone:String,frame:Basis,degrees:Vector3) -> void:
	if not _ids.has(bone):_ids[bone]=sk.find_bone(bone)
	var id:int=_ids[bone]
	if id<0:return
	var g:=sk.get_bone_global_pose(id)
	g.basis=frame*Basis.from_euler(degrees*PI/180.)*frame.inverse()*g.basis
	var parent:=sk.get_bone_global_pose(sk.get_bone_parent(id)).basis
	sk.set_bone_pose_rotation(id,(parent.inverse()*g.basis).orthonormalized().get_rotation_quaternion())

func body(sk:Skeleton3D,axes:Basis,speed:float,look:String) -> void:
	if look not in PATHS and weight<=0.:return
	var frame:=sk.global_basis.orthonormalized().inverse()*axes
	var run:=smoothstep(.3,3.6,speed)
	var sway:=sin(stride)*run*(1.-weight)
	var mass:=1. if look in ["axe_2h","mace_2h"] else .48
	var x:float=-pose.w*weight-5.*brace-mass*(2.+run*3.)
	var y:float=pose.z*weight+4.*sway+brace*8.
	var twist:=Vector3(x,y,-3.*sway+weight*pose.z*.16)
	turn(sk,"spine_01",frame,twist*.54)
	turn(sk,"spine_03",frame,twist*.46)
	turn(sk,"neck_01",frame,-twist*.62)
	if weight>0. and not spin and weapon not in ["axe_2h","mace_2h","shield"]:
		turn(sk,"clavicle_r",frame,Vector3(0,pose.z*.36,pose.y*.11)*weight)
