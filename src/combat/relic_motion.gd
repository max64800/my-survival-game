extends SkeletonModifier3D
## Rotate the torso before its children so hands, weapons and elbows follow as one.
var _debug_move:=false
var load_back:=0.
var release:=0.
var hit:=0.
var phase:=0.
var gait:=0.
var spectral:=false
var weight:=1.
var handed:=1.
var chest:=-1
var skull:=-1
var clock:=0.
func _ready() -> void:
	_debug_move="single_move" in OS.get_cmdline_user_args()
	var s:=get_skeleton()
	chest=s.find_bone("chest")
	if chest<0:chest=s.find_bone("spine_03")
	skull=s.find_bone("head")
	if skull<0:skull=s.find_bone("Head_even")
func _process_modification_with_delta(_dt:float) -> void:
	var s:=get_skeleton()
	if not s or chest<0:return
	var breath:=sin(phase*2.3)
	var bias:=sin(clock)*gait
	var pitch:=.026*breath-.115*load_back+.142*release-.195*hit
	var twist:=handed*(.15*load_back-.112*release)+.052*bias
	var bank:=.045*bias+.109*hit+.019*sin(phase*1.6)
	if spectral:
		bank+=.071*sin(phase*2.1)
		twist+=.082*sin(phase*1.54)
	# Work in the parent frame, leaving the authored wrist and socket poses intact.
	var delta:=Quaternion.from_euler(Vector3(pitch,twist,bank)*weight)
	s.set_bone_pose_rotation(chest,(delta*s.get_bone_pose_rotation(chest)).normalized())
	if skull>=0:
		var look:=Vector3(-pitch*.45+.028*sin(phase*2.3-.7),-.55*twist+.078*sin(phase*1.3),-.48*bank)
		s.set_bone_pose_rotation(skull,(Quaternion.from_euler(look*weight)*s.get_bone_pose_rotation(skull)).normalized())

	if kind!="":
		_fight()
		if (kind in ["forge_guard","slag_thrower","lost_miner","tunnel_rat","rune_caller"] or (kind in ["halfhelm","prop_warden"] and strike=="Axe Chop")) and cycle>0.:
			_align_blow()
		if kind=="tunnel_rat" and strike!="" and cycle>0.:
			_shovel_roll()
		if not contacts.is_empty():measured=s.global_transform*_impact_point()
	if kind!="" and _debug_move:
		var h:=_pose("handslot.r")
		var w:=_pose("wrist.r").origin
		var e:=_pose("lowerarm.r").origin
		var top:=s.global_transform*_impact_point()
		var shoulder:=_pose("upperarm.r").origin
		print("ARC ",snappedf(since,.001)," ",_pose("hips").origin.z," ",_pose("head").origin.z," ",shoulder.z," ",w.z," ",shoulder.distance_to(w)/(shoulder.distance_to(e)+e.distance_to(w))," ",e.y-shoulder.y," ",e.z-shoulder.z," ",top.x," ",top.y," ",top.z," ",rad_to_deg((w-e).angle_to(h.origin-w))," ",gap)
		print("M ",snappedf(since,.001)," ",_pose("hips").origin.z," ",_pose("chest").origin.z," ",_pose("head").origin.z," ",h.origin.z," ",top.z," ",top.y," ",rad_to_deg((w-e).angle_to(h.origin-w))," ",top.x," ",h.origin.distance_to(_pose("handslot.l").origin)," ",(h.basis*axis).cross(_pose("handslot.l").origin-h.origin).length()," ",(h.basis*axis).dot(_pose("handslot.l").origin-h.origin)," ",minf(h.origin.distance_to(_pose("head").origin),_pose("handslot.l").origin.distance_to(_pose("head").origin)))

var actor:Node3D
var kind:=""
var axis:=Vector3.UP
var strike:=""
var progress:=0.
var since:=0.
var measured:=Vector3.ZERO
var spinning:=false
var cycle:=0.
var traced:=false

# Build a grip frame with the striking edge perpendicular to the shaft.
func _frame(shaft:Vector3,edge:Vector3) -> Basis:
	var y:=shaft.normalized()
	var x:=(edge-y*y.dot(edge)).normalized()
	return Basis(x,y,x.cross(y))

func _pose(bone:String) -> Transform3D:
	var sk:=get_skeleton()
	return sk.get_bone_global_pose(sk.find_bone(bone))

func _turn(bone:String,q:Quaternion) -> void:
	var sk:=get_skeleton()
	var idx:=sk.find_bone(bone)
	var basis:=sk.get_bone_global_pose(idx).basis.orthonormalized()
	var parent:=sk.get_bone_global_pose(sk.get_bone_parent(idx)).basis.orthonormalized()
	sk.set_bone_pose_rotation(idx,(parent.inverse()*Basis(q)*basis).get_rotation_quaternion().normalized())

# Solve both links from the shoulder to the wrist. Preserve the fixed grip
# offset from the wrist to the palm, including each tool's authored tilt.
func _grasp(suffix:String,target:Vector3,orientation:Basis,amount:float,pole:Vector3) -> void:
	var slot:=_pose("handslot"+suffix)
	var wrist:=_pose("wrist"+suffix)
	var old:=slot.basis.orthonormalized()
	var q:=old.get_rotation_quaternion().slerp(orientation.get_rotation_quaternion(),amount)
	var dest:=slot.origin.lerp(target,amount)+Basis(q)*old.inverse()*(wrist.origin-slot.origin)
	var shoulder:=_pose("upperarm"+suffix).origin
	var elbow:=_pose("lowerarm"+suffix).origin
	var a:=shoulder.distance_to(elbow)
	var b:=elbow.distance_to(wrist.origin)
	var aim:=shoulder.direction_to(dest)
	var d:=clampf(shoulder.distance_to(dest),absf(a-b)+.005,a+b-.003)
	var along:=(a*a+d*d-b*b)/(2.*d)
	var old_pole:=(elbow-shoulder).slide(aim).normalized()
	var bend:=old_pole.lerp(pole.slide(aim).normalized(),amount).normalized()
	var joint:=shoulder+aim*along+bend*sqrt(maxf(0.,a*a-along*along))
	_turn("upperarm"+suffix,Quaternion(shoulder.direction_to(elbow),shoulder.direction_to(joint)))
	var e:=_pose("lowerarm"+suffix).origin
	_turn("lowerarm"+suffix,Quaternion(e.direction_to(_pose("wrist"+suffix).origin),e.direction_to(shoulder+aim*d)))
	_turn("wrist"+suffix,q*_pose("handslot"+suffix).basis.orthonormalized().get_rotation_quaternion().inverse())

# The grip must be in the intersection of the two arms' reach spheres.
func _limit(side:String,grip:Basis,goal:Vector3) -> Vector3:
	var a:=_pose("upperarm"+side).origin
	var e:=_pose("lowerarm"+side).origin
	var w:=_pose("wrist"+side).origin
	var slot:=_pose("handslot"+side)
	var offset:=grip*slot.basis.orthonormalized().inverse()*(slot.origin-w)
	var center:=a+offset
	return center+(goal-center).limit_length(a.distance_to(e)+e.distance_to(w)-.012)

func _fight() -> void:
	var small:=kind in ["lost_miner","tunnel_rat"]
	if kind in WORKS_BOSSES and strike!="":
		_brace_palms()
		if not spinning:
			_lead_shoulder()
	if kind=="smeltwarden" and strike!="":
		_ladle()
		return
	if kind=="rune_caller":return
	if kind=="rune_elder" and strike!="":
		var cast:=smoothstep(.67,.99,progress)*(1.-smoothstep(.12,.68,since))
		var draw:=smoothstep(0.,.52,progress)*(1.-smoothstep(.58,1.,progress))
		var low:=smoothstep(-.10,.26,since)*(1.-smoothstep(.26,.61,since))
		var bolt:="Bolt" in strike
		var center:=(_pose("upperarm.r").origin+_pose("upperarm.l").origin)*.5
		var rear:=center+Vector3(-.24-.075*draw+.08*cast,-.22+(.11 if bolt else .30)*draw,.34+.11*cast)
		var elevation:=.82+(.05 if bolt else .63)*draw-(.87 if bolt else .82)*cast+(.09 if bolt else -.23)*low
		var dir:=Vector3(lerpf(.23,(-rear.x-.04)/length_hint,cast),sin(elevation),cos(elevation)).normalized()
		_pair(rear,dir,_frame(dir,Vector3(1,-.3,0))*_frame(axis,Vector3.RIGHT).inverse(),_frame(dir,Vector3.RIGHT),Vector3.RIGHT,.21)
		return
	if kind=="gearmaster" and strike!="":
		_gear_staff()
		return
	if kind in ["foreman","shield_guard","vault_guard","bell_ringer"] and strike!="" and not spinning:
		var line:=_pose("head").origin-_pose("spine").origin
		var brace:=smoothstep(.36,.72,progress)*(1.-smoothstep(.25,.69,since))
		var correction:=(.16-atan2(line.z,line.y))*brace
		_turn("spine",Quaternion(Vector3.RIGHT,correction))
		_turn("head",Quaternion(Vector3.RIGHT,-.6*correction))
	if kind in ["shield_guard","vault_guard"] and strike!="":
		_guard_pick()
		return
	if kind in WORKS_BOSSES and strike!="":
		_boss_swing()
		return
	if small:
		# Limit the imported clip's dive at the spine while the legs step.
		var line:=_pose("head").origin-_pose("spine").origin
		var brace:=smoothstep(.29,.59,progress)*(1.-smoothstep(.29,.63,since))
		var angle:=atan2(line.z,line.y)
		var bend:=(.26 if kind=="lost_miner" else .35)+.085*smoothstep(-.07,.10,since)
		var correction:=(bend-angle)*brace
		_turn("spine",Quaternion(Vector3.RIGHT,correction))
		_turn("head",Quaternion(Vector3.RIGHT,-.57*correction))
		_turn("upperarm.l",Quaternion(Vector3.RIGHT,.52*load_back-.68*release+.08*sin(phase*3.)))
		_turn("lowerarm.l",Quaternion(Vector3.RIGHT,-.28*load_back-.26*release))
	if cycle<=.0001:return
	if kind=="vault_captain" and strike=="Axe Chop":
		var finish:=smoothstep(-.045,.15,since)*(1.-smoothstep(.38,.71,since))
		var slot:=_pose("handslot.r")
		var hint:=Vector3(-.5,-1,.12)
		var old:=(_pose("lowerarm.r").origin-_pose("upperarm.r").origin).normalized()
		var pole:=old.lerp(hint,finish*.65)
		if finish>0.:
			var wrist:=_pose("wrist.r").origin
			var dir:=_pose("upperarm.r").origin.direction_to(wrist)
			var roll:=old.slide(dir).signed_angle_to(pole.slide(dir),dir)
			_turn("upperarm.r",Quaternion(dir,roll))
			_turn("wrist.r",Quaternion(dir,-roll*.5))
			_turn("handslot.r",Quaternion(dir,-roll*.5))
		return
	if strike=="Rally Slam" or kind=="vault_captain":return
	if kind=="prop_warden" and spinning:
		_turn("upperarm.r",Quaternion(Vector3.RIGHT,-.06*release))
		return
	if kind=="prop_warden" and strike=="Axe Chop":
		_turn("upperarm.r",Quaternion(Vector3.RIGHT,-.43*release))
		_turn("upperarm.l",Quaternion(Vector3.UP,.98*release))
		return
	if kind=="halfhelm":
		if strike=="Shield Bash":
			var shove:=smoothstep(.56,.99,progress)*(1.-smoothstep(.13,.55,since))
			var spread:=smoothstep(-.02,.24,since)*(1.-smoothstep(.34,.76,since))
			var shoulder:=_pose("upperarm.l").origin
			var upper:=_pose("lowerarm.l").origin-shoulder
			var extend:=Vector3(-.12,-.05,1.).normalized()
			var recoil:=Vector3(.15,-.78,.43).normalized()
			var dir:=upper.normalized().slerp(recoil,load_back).slerp(extend,shove)
			var old:=_pose("lowerarm.l").basis
			_turn("upperarm.l",Quaternion(upper.normalized(),dir))
			var undo:=old*_pose("lowerarm.l").basis.inverse()
			_turn("lowerarm.l",undo.orthonormalized().get_rotation_quaternion())
			_turn("upperarm.l",Quaternion(Vector3.UP,1.44*spread))
			_turn("lowerarm.l",Quaternion(Vector3.UP,.39*spread))
		elif strike=="Axe Chop":
			_turn("upperarm.r",Quaternion(Vector3.RIGHT,-.52*release))
			_turn("upperarm.l",Quaternion(Vector3.UP,1.15*release))
		return
	if strike=="Shield Bash" or strike=="Shield Charge":
		var drive:=release if strike=="Shield Bash" else cycle
		_turn("chest",Quaternion(Vector3.RIGHT,.17*drive))
		_turn("upperarm.l",Quaternion(Vector3.RIGHT,.22*load_back-.57*drive))
		_turn("lowerarm.l",Quaternion(Vector3.RIGHT,-.22*load_back+.57*drive))
		if strike=="Shield Bash":
			var open:=smoothstep(.06,.32,since)*(1.-smoothstep(.38,.74,since))
			_turn("upperarm.l",Quaternion(Vector3.UP,.97*open))
		return
	if kind=="forge_guard":
		var blow:=smoothstep(.66,.97,progress)*(1.-smoothstep(.02,.38,since))
		_turn("chest",Quaternion(Vector3.RIGHT,-.17*blow))
		_turn("upperarm.r",Quaternion(Vector3.RIGHT,-.56*blow))
		_turn("upperarm.l",Quaternion(Vector3.RIGHT,.26*load_back-.46*release))
		_turn("lowerarm.l",Quaternion(Vector3.RIGHT,.44*cycle))
		return
	if kind=="slag_thrower":
		# Keep the original finger and wrist tracks. Bring the tongs up
		# from the shoulder as the apron settles, then allow the overswing.
		var lob:=strike=="Slag Lob"
		var lift:=smoothstep(.72,1.,progress)*(1.-smoothstep(.02,.41,since))
		_turn("chest",Quaternion(Vector3.RIGHT,-.24*lift))
		_turn("upperarm.r",Quaternion(Vector3.RIGHT,(-.46 if lob else -.39)*lift))
		return
	if not small:return
	var shoulder:=_pose("upperarm.r").origin
	var blend:=smoothstep(.03,.43,progress)*(1.-smoothstep(.27,.68,since))
	if kind=="lost_miner":
		var reach:=smoothstep(-.34,-.085,since)
		var cut:=smoothstep(-.275,.142,since)
		var carry:=smoothstep(-.045,.28,since)
		var hand:=shoulder+Vector3(-.10+.28*reach+.13*carry,.31-.47*cut-.29*carry,.22+.43*reach-.26*carry)
		var pitch:=1.98-1.49*cut-.67*carry
		var shaft:=Vector3(.15+.22*carry,sin(pitch),cos(pitch)).normalized()
		var edge:=Vector3(0,-cos(pitch),sin(pitch))
		_grasp(".r",hand,_frame(shaft,edge)*_frame(axis,Vector3.RIGHT).inverse(),blend,Vector3(-1,-1,.12))
	else:
		_shovel(shoulder,blend)

func _shovel_roll() -> void:
	# F1362. The mesh already has -29.4 degrees of roll baked around local Y.
	# Keep its dished face parallel to the sweep, with a thin edge leading.
	var slot:=_pose("handslot.r")
	var shaft:=slot.basis.y.normalized()
	var width:=slot.basis*Vector3.RIGHT.rotated(Vector3.UP,deg_to_rad(-29.4))
	var tangent:=Vector3(1.,-.058,clampf(.086-8.2*since,-1.25,1.35))
	var edge:=Vector3.UP.cross(shaft).normalized().lerp(tangent.slide(shaft).normalized(),smoothstep(-.15,-.045,since)*(1.-smoothstep(.105,.2,since)))
	if edge.length_squared()<.001:return
	var roll:=width.signed_angle_to(edge.normalized(),shaft)
	var blend:=smoothstep(.25,.57,progress)*(1.-smoothstep(.26,.55,since))
	_turn("handslot.r",Quaternion(shaft,roll*blend))

func _shovel(shoulder:Vector3,blend:float) -> void:
	# The shovel trails the hand on a flat arc, ending across the left hip.
	var swing:=smoothstep(-.245,.19,since)
	var lead:=smoothstep(-.29,.11,since)
	var reach:=smoothstep(-.265,-.08,since)*(1.-smoothstep(.085,.31,since))
	var angle:=lerpf(-1.45,.78,swing)
	var shaft:=Vector3(sin(angle),.34-.31*swing,cos(angle)).normalized()
	var edge:=Vector3(cos(angle),-.42-1.1*swing,-sin(angle))
	var hand:=shoulder+Vector3(-.41+.90*lead,-.12-.26*lead,.21+.32*reach+.18*lead)
	_grasp(".r",hand,_frame(shaft,edge)*_frame(axis,Vector3.RIGHT).inverse(),blend,Vector3(-.69,-1,.21))

var gap:=0.
var length_hint:=1.

var contacts:Array[Vector3]=[]
func _impact_point() -> Vector3:
	var slot:=_pose("handslot.r")
	var point:=slot.origin
	if kind=="lost_miner" and contacts.size()==2:return slot*contacts[1]
	if contacts.size()==1:return slot*contacts[0]
	if kind in ["prop_warden","halfhelm"]:return slot*contacts[0 if spinning else -1]
	if kind in ["forge_foreman","master_of_works","foreman","bell_ringer","shield_guard","vault_guard"]:return slot*contacts[-1]
	for tip in contacts:
		var p:=slot*tip
		if p.z>point.z:point=p
	return point

func _align_blow() -> void:
	# Aim the active edge across the body. Rotate at the shoulder so the
	# forearm, wrist and weapon retain their relative rotations.
	var u:=smoothstep(.67,.97,progress)*(1.-smoothstep(.19,.55,since))
	if u<=0. or contacts.is_empty():return
	var a:=_pose("upperarm.r").origin
	var ray:=_impact_point()-a
	u*=smoothstep(.05,.48,ray.z)
	if u<=0.:return
	# Aim in the moving model frame, including its yaw and wall orientation.
	var mark:=actor.global_position+actor.global_basis.orthonormalized()*Vector3(0,.90,-1.4)
	var goal:=get_skeleton().to_local(mark)-a
	var scale_y:=get_skeleton().global_basis.y.length()
	var cast:=strike=="Slag Lob"
	if kind=="tunnel_rat":
		goal.x+=clampf(since*5.6,-.81,.78)/scale_y
		goal.y+=(clampf(since*2.18,-.44,.52)-.087)/scale_y
	if kind in ["prop_warden","halfhelm"]:goal.x+=.23*smoothstep(0.,.26,since)/scale_y
	if kind=="lost_miner":goal.x+=clampf(since*1.65,-.21,.39)/scale_y
	goal.y+=clampf(since*(1.6 if cast else -2.5),-.52,.44)/scale_y
	if kind not in ["lost_miner","tunnel_rat"] and not cast:
		goal.x+=clampf(since*1.25,-.21,.24)/scale_y
	goal.z=sqrt(maxf(.01,ray.length_squared()-goal.x*goal.x-goal.y*goal.y))
	var turn:=Quaternion(ray.normalized(),goal.normalized())
	_turn("upperarm.r",Quaternion.IDENTITY.slerp(turn,u))

# The carved fists are built around the rest hand slots. The original clips
# also animate those slots, so using them uncorrected slides the handle inside
# the right palm during a swing. Only these six bosses have this equipment.
const WORKS_BOSSES := ["foreman","bell_ringer","forge_foreman","master_of_works","gearmaster","smeltwarden"]
var turn_follow := false
var turn_age := 0.0
var slam_follow := false

func _brace_palms() -> void:
	var sk := get_skeleton()
	for suffix in [".r",".l"]:
		var id := sk.find_bone("handslot"+suffix)
		sk.set_bone_pose(id,sk.get_bone_rest(id))

# Fit both grips to the reach of both arms before aiming. The rear hand stays
# beside the right hip. Only the end of the tool needs to cross the target.
func _fit_haft(hand:Vector3, shaft:Vector3, span:float) -> Vector3:
	var right := _pose("upperarm.r").origin
	var left := _pose("upperarm.l").origin
	var r := _arm_span(".r")
	var l := _arm_span(".l")
	for i in 5:
		hand = left + (hand + shaft*span - left).limit_length(l) - shaft*span
		hand = right + (hand - right).limit_length(r)
	return hand

# The source chop pulls the left shoulder behind the neck. Turn the
# torso into the raised grip before solving the arms, keeping eyes ahead.
func _lead_shoulder() -> void:
	var casting := kind in ["gearmaster","smeltwarden"]
	var load := smoothstep(.10,.45,progress)*(1.-smoothstep(.68,.99,progress))
	if casting:
		load = smoothstep(0.,.28,progress)*(1.-smoothstep(.17,.64,since))
	if load <= 0.: return
	var line := (_pose("upperarm.l").origin-_pose("upperarm.r").origin).slide(Vector3.UP)
	var twist := line.signed_angle_to(Vector3(1.,0.,.23 if casting else .56),Vector3.UP)*load
	_turn("chest",Quaternion(Vector3.UP,twist))
	_turn("head",Quaternion(Vector3.UP,-twist))

func _boss_swing() -> void:
	var pick := kind == "foreman"
	var master := kind == "master_of_works"
	var span := .435 if pick else (.46 if master else .425)
	var right := _pose("upperarm.r").origin
	var left := _pose("upperarm.l").origin
	var center := (right+left)*.5
	var side := (left-right).slide(Vector3.UP).normalized()
	var forward := side.cross(Vector3.UP)
	var recover := smoothstep(.19,.76,since)
	var lift := smoothstep(.045,.55,progress)*(1.-smoothstep(.62,1.,progress))
	var drive := smoothstep(.60,1.,progress)*(1.-recover)
	var finish := smoothstep(-.025,.24,since)*(1.-recover)
	# Start angled across the hip with the forward hand above the rear hand.
	var pitch := .31
	var yaw := .75
	var roll := -.40
	var reach := .33
	var height := -.29
	var offset := -.35
	var aim := 0.
	var crossing := 0.
	var floor_hit := 0.
	if spinning:
		# A follow-up is already moving at waist height. Keep its edge and
		# speed across the seam instead of rewinding the wind-up for every hit.
		var sweep := (1. if turn_follow else smoothstep(.02,.43,progress))*(1.-recover)
		pitch = lerpf(pitch,-.095 if pick else -.13,sweep)
		roll = lerpf(roll,-PI*.5,sweep)
		yaw = lerpf(yaw,.38,sweep)
		reach += .085*sweep
		offset += .073*sweep
		height -= .022*sweep
		var sample := since
		if turn_follow and turn_age < .25:
			sample = turn_age
		aim = 1.-smoothstep(.018,.19,absf(sample))
		crossing = -sample*(11.5 if not turn_follow and sample<0. else 8.6)
		# The shoulder line continues through the turn, even when the game
		# restarts the leg clip a little before or after the crossing.
		var line := Vector3.BACK.rotated(Vector3.UP,crossing)
		forward = forward.rotated(Vector3.UP,forward.signed_angle_to(line,Vector3.UP)*aim)
		side = Vector3.UP.cross(forward)
	else:
		# Pull beside the shoulder, then drive the head in a diagonal arc.
		# Pitch through vertical without flipping the weapon around its shaft.
		var front := smoothstep(.25,.76,progress)*(1.-recover)
		# Chained slams start at the previous impact, not at the hip.
		var rebound := 0.
		if slam_follow and strike=="Rage Slams":
			rebound = 1.-smoothstep(.01,.30,progress)
			drive += rebound
			front = maxf(front,rebound)
			lift *= 1.-rebound
		forward = forward.slerp(Vector3.BACK,front).normalized()
		side = Vector3.UP.cross(forward)
		pitch += 1.34*lift - (.06 if pick else .30)*drive - .27*finish
		yaw -= .58*lift + .49*drive
		roll += .44*lift + .34*drive
		reach += .19*lift + .105*drive
		height += .39*lift + (.21 if pick else .155)*drive - .13*finish
		offset -= .035*lift
		offset += .076*drive + .14*finish
		if master and strike in ["Hammerfall","Rage Slams"]:
			height += .08*lift - .16*finish
			floor_hit = rebound + smoothstep(.78,1.,progress)*(1.-smoothstep(.21,.42,since))
			roll *= 1.-floor_hit
		aim = rebound + smoothstep(.73,.99,progress)*(1.-smoothstep(.015,.27,since))
	var hand := center + side*offset + Vector3.UP*height + forward*reach
	var ray := forward.rotated(Vector3.UP,yaw)
	var shaft := ray*cos(pitch)+Vector3.UP*sin(pitch)
	# The long sharpened pick point is local +X. For a right-to-left
	# revolution its leading direction is -side. Roll the head, never the path.
	var edge := (ray*sin(pitch)-Vector3.UP*cos(pitch))*cos(roll)+Vector3.UP.cross(ray)*sin(roll)
	_aim_haft(hand,_frame(shaft,edge),side,span,aim,crossing,floor_hit)

func _aim_haft(hand:Vector3, grip:Basis, side:Vector3, span:float, aim:float, crossing:=0., floor_hit:=0.) -> void:
	if (aim > 0. or floor_hit > 0.) and not contacts.is_empty():
		var initial := grip
		var point := contacts[-1]
		for i in 3:
			var rear := _fit_haft(hand,grip.y,span)
			var end := initial*point
			grip = initial
			if floor_hit > 0.:
				# The shock ring starts on the floor. Tip the flat face down
				# around the rear hand, leaving room for its lower rim.
				var target := asin(clampf((.05-rear.y)/end.length(),-.98,.98))
				var down := asin(clampf(end.normalized().y,-1.,1.))-target
				grip = Basis(Vector3.UP.cross(end).normalized(),down*floor_hit)*initial
				end = grip*point
			var radius := maxf(.01,end.slide(Vector3.UP).length())
			var lateral := rear.rotated(Vector3.UP,-crossing).x
			var angle := asin(clampf(-lateral/radius,-.88,.88)) + crossing
			var adjust := wrapf(angle-atan2(end.x,end.z),-PI,PI)
			grip = Basis(Vector3.UP,adjust*aim)*grip
	_skeleton_grip(hand,grip.y,grip,side,span)

# The two non-boss guards still use their previously approved carry and chop.
func _guard_pick() -> void:
	var frame:=_pose("chest").basis*get_skeleton().get_bone_global_rest(chest).basis.inverse()
	var f:Vector3=(frame*Vector3.BACK).slide(Vector3.UP).normalized()
	var midpoint:=(_pose("upperarm.r").origin+_pose("upperarm.l").origin)*.5
	var recover:=smoothstep(.25,.79,since)
	var close:=smoothstep(.63,1.035,progress+maxf(0.,since))*(1.-recover)
	var end:=smoothstep(-.10,.26,since)*(1.-recover)
	var load:=smoothstep(.07,.57,progress)*(1.-close)*(1.-recover)
	var pitch:=.40+1.49*load-.31*close-.30*end+.308*close
	f=f.slerp(Vector3.BACK,smoothstep(.35,.91,progress)*(1.-recover))
	var a:=Vector3.UP.cross(f)
	f=f.rotated(Vector3.UP,-.176*close)
	var shaft:=(f*cos(pitch)+Vector3.UP*sin(pitch)+a*(.13-.104*close)).normalized()
	var cutting:=(a*.55+f*sin(pitch)-Vector3.UP*cos(pitch)).normalized()
	var grip:=_frame(shaft,cutting)*_frame(axis,Vector3.RIGHT).inverse()
	var drive:=smoothstep(-.39,-.115,since)*(1.-smoothstep(.02,.3,since))
	var carry:=smoothstep(.0,.29,since)*(1.-recover)
	var hand:=midpoint+f*(.435-.085*close+.115*drive)+a*(-.16+.166*close-.24*load+.22*carry)
	hand.y+=-.22+.50*load+.13*close-.06*end-.08*carry
	_skeleton_grip(hand,shaft,grip,a,.24)

func _skeleton_grip(hand:Vector3,shaft:Vector3,tool:Basis,side:Vector3,span:float) -> void:
	var across:=_pose("upperarm.r").origin.direction_to(_pose("upperarm.l").origin)
	hand = _fit_haft(hand,shaft,span)
	_straight_grasp(".r",hand,shaft,Vector3.DOWN-across*.86,side)
	_turn("handslot.r",(tool*_pose("handslot.r").basis.inverse()).orthonormalized().get_rotation_quaternion())
	var goal:=_pose("handslot.r").origin+shaft*span
	_straight_grasp(".l",goal,shaft,Vector3.DOWN+across*.86,side)
	gap=goal.distance_to(_pose("handslot.l").origin)

func _arm_span(suffix:String) -> float:
	var e:=_pose("lowerarm"+suffix).origin
	var w:=_pose("wrist"+suffix).origin
	return _pose("upperarm"+suffix).origin.distance_to(e)+e.distance_to(w)+w.distance_to(_pose("handslot"+suffix).origin)-.016

func _straight_grasp(suffix:String,palm:Vector3,shaft:Vector3,pole:Vector3,side:Vector3) -> void:
	# Treat forearm and palm as a single link. Resolve the natural elbow
	# first, then match the palm roll to the handle without kinking the wrist.
	var start:=_pose("upperarm"+suffix).origin
	var elbow:=_pose("lowerarm"+suffix).origin
	var w:=_pose("wrist"+suffix).origin
	var slot:=_pose("handslot"+suffix)
	var a:=start.distance_to(elbow)
	var b:=elbow.distance_to(w)+w.distance_to(slot.origin)
	var d:=clampf(start.distance_to(palm),absf(a-b)+.005,a+b-.005)
	var aim:=start.direction_to(palm)
	var along:=(a*a+d*d-b*b)/(2.*d)
	var bend:=pole.slide(aim).normalized()
	var joint:=start+aim*along+bend*sqrt(maxf(0.,a*a-along*along))
	var forward:=joint.direction_to(palm)
	var guide:=forward if suffix==".r" else -forward
	var grip:=_frame(shaft,guide+side*.24)
	var offset:=grip*(slot.basis.inverse()*(slot.origin-w))
	grip=Basis(Quaternion(offset.normalized(),forward))*grip
	_grasp(suffix,palm,grip,1.,bend)


func _pair(hand:Vector3,shaft:Vector3,grip:Basis,second:Basis,a:Vector3,separation:float) -> void:
	for i in 6:
		hand=_limit(".l",second,hand+shaft*separation)-shaft*separation
		hand=_limit(".r",grip,hand)
	var pole:Vector3=grip*_pose("handslot.r").basis.inverse()*(_pose("wrist.r").origin-_pose("handslot.r").origin)
	_grasp(".r",hand,grip,1.,pole.normalized()-a*.43+Vector3.DOWN*.18)
	var right:=_pose("handslot.r")
	var goal:=right.origin+right.basis*axis*separation
	_grasp(".l",goal,second,1.,a+Vector3.DOWN*.48)
	gap=goal.distance_to(_pose("handslot.l").origin)

func _gear_staff() -> void:
	var fan:=strike=="Gear Fan"
	var roll:=strike=="Rolling Gear"
	var close:=smoothstep(.57,1.05,progress+maxf(0.,since))*(1.-smoothstep(.15,.66,since))
	var back:=smoothstep(.03,.5,progress)*(1.-smoothstep(.56,1.,progress))
	var drop:=smoothstep(-.10,.23,since)*(1.-smoothstep(.24,.64,since))
	var base:=(_pose("upperarm.r").origin+_pose("upperarm.l").origin)*.5
	var hand:=base+Vector3(-.355-.03*back+.075*close,-.26+(.08 if fan else .31)*back+.04*close-.08*drop,.36-.045*back+.072*close)
	var pitch:=.61+(.13 if fan else .74)*back- (.76 if fan else (.65 if roll else .675))*close+(.24 if fan else (-.34 if roll else -.20))*drop
	var axis_x:=lerpf(.54,-hand.x/length_hint-(.022 if roll else 0.),close)
	var shaft:=Vector3(axis_x,sin(pitch),cos(pitch)).normalized()
	_aim_haft(hand,_frame(shaft,Vector3(1,-.55,0)),Vector3.RIGHT,.40,close)

func _ladle() -> void:
	var pour:=strike=="Ladle Splash"
	var cast:=smoothstep(.59,1.,progress)*(1.-smoothstep(.16,.75,since))
	var pull:=smoothstep(.08,.56,progress)*(1.-smoothstep(.59,.97,progress))
	var follow:=smoothstep(-.12,.25,since)*(1.-smoothstep(.25,.69,since))
	var base:=(_pose("upperarm.r").origin+_pose("upperarm.l").origin)*.5
	var hand:=base+Vector3(-.36-.04*pull+.09*cast,-.3+.29*pull+.058*cast,.39-.09*pull+.035*cast)
	var pitch:=.32+(.27 if pour else 1.05)*pull-.37*cast-.28*follow
	var shaft:=Vector3(lerpf(.55,-hand.x/length_hint,cast),sin(pitch),cos(pitch)).normalized()
	var rim:=Vector3.UP.rotated(shaft,-1.13+(.91 if pour else .12)*follow)
	_aim_haft(hand,_frame(shaft,rim),Vector3.RIGHT,.43,cast)
