extends TestCase
const Body=preload("res://src/player/sword_study_rig.gd")
const Motion=preload("res://src/player/sword_study_motion.gd")

func test_sword_study() -> void:
	var body:=Body.new()
	body.build()
	var low:=INF
	var peak:=0.
	var worst:=0.
	var min_board:=INF
	var previous:=Quaternion.IDENTITY
	var first:=true
	var travel:=[]
	for i in 4:
		var start:=Motion.sample(i,0.)
		var last:=Motion.sample((i+3)%4,1.)
		check(start==last,"seamless key at "+str(i))
		var count:=ceili(Motion.LENGTH[i]*60.)
		var left:=INF
		var right:=-INF
		var tips:Array[Vector3]=[]
		var edges:Array[Vector3]=[]
		var axes:Array[Vector3]=[]
		for frame in count+1:
			var t:=float(frame)/count
			body.apply(Motion.sample(i,t))
			var hand:Transform3D=body.frames["hand_r"]
			var wrist:=body.get_bone_pose_rotation(body.ids["hand_r"])
			if not first:peak=maxf(peak,rad_to_deg(wrist.angle_to(previous)))
			previous=wrist
			first=false
			var tip:=body.sword.transform*(Vector3.UP*1.176)
			tips.append(tip)
			edges.append(body.sword.basis.x)
			axes.append(hand.basis.y)
			low=minf(low,tip.y)
			left=minf(left,hand.origin.x)
			right=maxf(right,hand.origin.x)
			var palm:Transform3D=body.frames["hand_l"]
			var cuff:=body.shield.transform*Vector3(.008,.272,-.097)
			var elbow:Transform3D=body.frames["fore_l"]
			var center:Transform3D=body.frames["chest"]
			var board:=body.shield.transform.affine_inverse()*(center*Vector3(0,-.073,0))
			min_board=minf(min_board,Vector2(maxf(0.,Vector2(board.x,board.y-.272).length()-.228),maxf(0.,absf(board.z)-.025)).length())
			check((body.sword.transform*Body.GRIP).distance_to(hand.origin)<.0001,"unaligned sword")
			check((body.shield.transform*Body.HANDLE).distance_to(palm.origin)<.0001,"unaligned handle")
			check(Geometry3D.get_closest_point_to_segment(cuff,palm.origin,elbow.origin).distance_to(cuff)<.001,"cuff left arm")
			for side:String in ["_r","_l"]:
				var foot:Transform3D=body.frames["foot"+side]
				var shin:Transform3D=body.frames["shin"+side]
				check_near(shin.origin.distance_to(foot.origin),Body.SHIN,.0005,"leg length")
				check(foot.origin.y>=.0879,"foot under floor")
			if i==2 and frame==roundi(.34*count):
				var head:Transform3D=body.frames["head"]
				check(hand.origin.y>head.origin.y+.1 and hand.origin.z>head.origin.z,"wind up behind head")
		travel.append(right-left)
		if i<2:check(right-left>.72,"insufficient cross-body swing")
		if i<3:
			for frame in range(1,count):
				if absf(float(frame)/count-Motion.BEAT[i])>.045:continue
				var cut:=(tips[frame+1]-tips[frame-1]).slide(axes[frame]).normalized()
				worst=maxf(worst,rad_to_deg(acos(clampf(absf(cut.dot(edges[frame])),0.,1.))))
	print("SWORD 60fps peak wrist ",peak," min tip ",low," cross travel ",travel," worst contact deviation ",worst," min board ",min_board)
	check(peak<3.,"wrist snap")
	check(low>.045,"tip clearance")
	check(worst<10.,"cut led with blade flat")
	check(min_board>.19,"shield enters chest core")
	body.free()

func test_sword_review_controls() -> void:
	var studio=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(studio)
	studio.set_process(false)
	for i in 4:
		studio._choose(i)
		studio._contact()
		check(studio.target.visible and not studio.playing,"contact preview")
		studio._process(0.)
		var saved:Transform3D=studio.actor.sword.transform
		studio._toggle_path()
		studio._process(0.)
		check(studio.path_preview.mesh!=null and saved.is_equal_approx(studio.actor.sword.transform),"path changed pose")
		studio._toggle_path()
		check(studio.target_mat.albedo_color.g>.9,"target missed at contact "+str(i))
	studio._choose(-1)
	studio._step(-1)
	check(studio.index==3 and studio.phase>.98,"step back across loop")
	studio._step(1)
	studio._step(1)
	check(studio.index==0 and studio.phase<.02,"step forward across loop")
	var widest:=0.
	for i in 4:
		studio._choose(i)
		studio._process(0.)
		var last:Quaternion=studio.actor.get_bone_pose_rotation(studio.actor.ids["hand_r"])
		for j in ceili((Motion.LENGTH[i]+studio.RESET_TIME+.03)*60.):
			studio._process(1./60.)
			var now:Quaternion=studio.actor.get_bone_pose_rotation(studio.actor.ids["hand_r"])
			widest=maxf(widest,rad_to_deg(now.angle_to(last)))
			last=now
			var point:Vector3=studio.actor.sword.transform*Vector3(0,1.176,0)
			check(point.y>.04,"single loop floor")
		check(studio.index==i and studio.phase<.1,"repeat same strike")
	studio._seek(.8)
	studio._process(0.)
	check(studio.connector>0.,"scrub through recovery")
	studio._step(1)
	studio._process(.05)
	check(studio.connector>0.,"step inside recovery")
	studio._seek(.25)
	studio._process(0.)
	var before:Transform3D=studio.actor.sword.transform
	studio._angle(PI,.17)
	studio._process(.1)
	check(before.is_equal_approx(studio.actor.sword.transform),"pause and rotate without drift")
	studio._step(1)
	studio._process(.05)
	check(not before.is_equal_approx(studio.actor.sword.transform),"frame stepping")
	studio._choose(-1)
	var duration:=0.
	for seconds in Motion.LENGTH:duration+=seconds
	for j in ceili(duration*60.)+2:studio._process(1./60.)
	check(studio.index==0 and studio.phase<.3,"full combo repeats")
	print("SWORD largest single-loop wrist change ",widest)
	check(widest<3.,"isolated loop snap")
	studio.free()


func test_sword_footwork_and_point() -> void:
	var body:=Body.new()
	body.build()
	for i in 4:
		var max_lift:=0.
		var line:=AABB()
		for frame in 121:
			var phase:=frame/120.
			body.apply(Motion.sample(i,phase))
			var shield:Transform3D=body.frames["hand_l"]
			# The board guards forward at the load and opens to the left on attack.
			var facing:=shield.basis.z.dot(Vector3.FORWARD)
			if i==0 and phase>=.23 and phase<=.25:
				check(facing>.84,"shield failed to return to guard")
			if absf(phase-Motion.BEAT[i])<.025:
				check(shield.basis.z.dot(Vector3.LEFT)>.9,"shield blocks attack")
			var chest:Transform3D=body.frames["chest"]
			var shoulder:Transform3D=body.frames["arm_l"]
			check(shoulder.origin.distance_to(chest*Vector3(-.24,0,0))<.001,"floating shield arm")
			var right:Transform3D=body.frames["foot_r"]
			var left:Transform3D=body.frames["foot_l"]
			for foot:Transform3D in [left,right]:
				var sole:=foot*Vector3(0,-.088,-.048)
				var floor_y:=sole.y-.094*Vector2(foot.basis.x.y,1.59*foot.basis.z.y).length()
				check(floor_y>-.0001,"sole below floor")
			var lead:=left if i==1 else right
			if phase<=Motion.BEAT[i]:max_lift=maxf(max_lift,lead.origin.y-.088)
			check(minf(left.origin.y,right.origin.y)<.0881,"both feet airborne")
			if absf(phase-Motion.BEAT[i])<.03:
				check(maxf(left.origin.y,right.origin.y)<.0881,"unplanted contact")
			if i==3 and frame>=28 and frame<=58:
				var tip:=body.sword.transform*Vector3(0,1.176,0)
				# The point rises from the belt before settling on the target line.
				var lift:=.165*smoothstep(.23,.385,phase)
				tip.y-=lift
				line=AABB(tip,Vector3.ZERO) if frame==28 else line.expand(tip)
		check(max_lift>.05,"missing lead step "+str(i))
		if i==3:
			print("SWORD thrust bounds ",line.size)
			check(line.size.x<.035 and line.size.y<.035 and line.size.z>.70,"thrust strayed off line")
	body.free()


func test_sword_grip_and_arc() -> void:
	var body:=Body.new()
	body.build()
	var mesh:=body.sword.get_child(0) as MeshInstance3D
	var pommel:=PackedVector3Array()
	for vertex:Vector3 in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if vertex.y<Body.GRIP.y:pommel.append(mesh.transform*vertex)
	check(not pommel.is_empty(),"missing pommel")
	var clearance:=INF
	var bend:=0.
	var fastest:=0.
	for i in 4:
		var last:=Vector3.ZERO
		for j in 121:
			var phase:=j/120.
			body.apply(Motion.sample(i,phase))
			var fore:Transform3D=body.frames["fore_r"]
			var hand:Transform3D=body.frames["hand_r"]
			var wrist:=fore*(Vector3.FORWARD*Body.FORE)
			var axis:=hand.basis*Body.GRASP
			check(wrist.distance_to(hand.origin-axis*Body.PALM)<.0001,"palm slipped")
			bend=maxf(bend,rad_to_deg(axis.angle_to(-fore.basis.z)))
			var local:=fore.affine_inverse()*body.sword.transform
			for vertex in pommel:
				var v:=local*vertex
				var t:=clampf(-v.z/Body.FORE,0.,1.)
				clearance=minf(clearance,v.distance_to(Vector3.FORWARD*t*Body.FORE)-lerpf(.078,.037,t))
			var tip:=body.sword.transform*(Vector3.UP*1.176)
			if j>0:
				fastest=maxf(fastest,tip.distance_to(last)*120./Motion.LENGTH[i])
				# The thrust reaches full extension on its beat, then withdraws.
				# Cuts pass through contact and keep going on the far side.
				var after:=0. if i==3 else .10
				if phase>Motion.BEAT[i]-.10 and phase<Motion.BEAT[i]+after:
					var direction:Vector3=[Vector3.LEFT,Vector3.RIGHT,Vector3.DOWN,Vector3.FORWARD][i]
					check((tip-last).dot(direction)>-.0001,"blade reversed during strike")
			last=tip
	print("SWORD grip deviation ",bend," clearance ",clearance," peak tip speed ",fastest)
	check(bend<11.,"excessive wrist bend")
	check(clearance>.004,"pommel crowded wrist")
	check(fastest<24.,"blade speed spike")
	body.free()


func test_sword_extension_and_low_guard() -> void:
	var body:=Body.new()
	body.build()
	for i in 4:
		for j in 121:
			var phase:=j/120.
			body.apply(Motion.sample(i,phase))
			var h:Transform3D=body.frames["hand_r"]
			var head:Transform3D=body.frames["head"]
			if i<2 and absf(phase-Motion.BEAT[i])<.075:
				var upper:Transform3D=body.frames["arm_r"]
				var fore:Transform3D=body.frames["fore_r"]
				check(upper.basis.z.angle_to(fore.basis.z)<deg_to_rad(15.),"elbow folded during diagonal")
			if i==0 and j==100:
				var tip:=h*Vector3.UP
				check(tip.x<-.75 and tip.y<.20,"crosscut stopped at the waist")
			if (i==0 and j==0) or (i==2 and phase>.82) or i==3:
				check(h.origin.y<head.origin.y-.22,"guard crowded chin")
			body.apply(Motion.recover(i,phase))
			var recovery:Transform3D=body.frames["hand_r"]
			var skull:Transform3D=body.frames["head"]
			check(recovery.origin.distance_to(skull.origin)>.35,"hand crowded face on repeat")
	body.free()


func test_sword_leading_edge() -> void:
	# Track the same physical edge at two points along the blade. An
	# unsigned dot product also passes a back-edge return.
	var body:=Body.new()
	body.build()
	var spans:=[Vector2(.30,.68),Vector2(.15,.65),Vector2(.40,.60)]
	for i in 3:
		var peak:=0.
		var worst:=0.
		for j in 101:
			var phase:=j*.01
			if phase<spans[i].x or phase>spans[i].y:continue
			body.apply(Motion.sample(i,phase-.005))
			var before:=body.sword.transform
			body.apply(Motion.sample(i,phase+.005))
			var after:=body.sword.transform
			body.apply(Motion.sample(i,phase))
			var frame:=body.sword.transform
			for station in [.70,1.176]:
				var p:Vector3=Vector3.UP*station
				var cut:=(after*p-before*p).slide(frame.basis.y)
				var angle:=rad_to_deg((-frame.basis.x).angle_to(cut))
				if angle>peak:
					peak=angle
					worst=phase
		print("Leading edge ",i," peak ",peak," at ",worst)
		check(peak<16.,"flat or trailing edge during "+Motion.NAMES[i])
	body.free()


func test_sword_low_turn_and_chamber() -> void:
	var body:=Body.new()
	body.build()
	body.apply(Motion.sample(0,.83))
	var anchor:Vector3=body.frames["fore_r"].origin
	var first:Vector3=body.sword.basis.x
	var drift:=0.
	for j in range(83,111):
		var t:=j*.01
		body.apply(Motion.sample(0,t) if j<100 else Motion.sample(1,t-1.))
		drift=maxf(drift,anchor.distance_to(body.frames["fore_r"].origin))
	print("Low turn elbow travel from anchor ",drift)
	check(drift<.025,"elbow swept around the low turn")
	body.apply(Motion.sample(1,.23))
	check(first.dot(body.sword.basis.x)<-.88,"blade did not turn over")
	body.apply(Motion.sample(3,.23))
	var fore:Transform3D=body.frames["fore_r"]
	var shoulder:Transform3D=body.frames["arm_r"]
	var wrist:=fore*(Vector3.FORWARD*Body.FORE)
	var belt:Vector3=body.frames["pelvis"].origin
	var grip:Vector3=body.frames["hand_r"].origin
	check(grip.y-belt.y<.22 and grip.y>belt.y,"thrust grip must draw near waist")
	check(absf(body.sword.basis.y.y)<.08,"thrust must load level")
	check(wrist.z>shoulder.origin.z+.015 and wrist.x>shoulder.origin.x+.12,"thrust wrist must draw behind and outside the shoulder")
	check(Motion.sample(3,.23)[0]<-55. and Motion.sample(3,.48)[0]>40.,"missing torso reversal")
	body.free()


func test_sword_opening_and_top_turn() -> void:
	var body:=Body.new()
	body.build()
	for j in range(25,41):
		body.apply(Motion.sample(0,j*.01))
		var palm:Vector3=body.frames["hand_r"].origin
		var joint:Vector3=body.frames["arm_r"].origin
		check(palm.y<joint.y+.08 and body.sword.basis.y.y>.50,"raised fist or dropped tip on opening draw")
	for j in range(41,53):
		body.apply(Motion.sample(0,j*.01))
		var arm:Transform3D=body.frames["arm_r"]
		var fore:Transform3D=body.frames["fore_r"]
		check(arm.basis.z.angle_to(fore.basis.z)<deg_to_rad(6.),"bent opening at "+str(j))
	body.apply(Motion.sample(0,.51))
	var shoulder:Vector3=body.frames["arm_r"].origin
	var elbow:Transform3D=body.frames["fore_r"]
	var wrist:=elbow*(Vector3.FORWARD*Body.FORE)
	var tip:=body.sword.transform*Vector3(0,1.176,0)
	check(shoulder.x>elbow.origin.x and elbow.origin.x>wrist.x and wrist.x>tip.x,"blade hooked back across the forearm at contact")
	body.apply(Motion.sample(1,.72))
	var anchor:Vector3=body.frames["fore_r"].origin
	var drift:=0.
	for j in range(73,101):
		body.apply(Motion.sample(1,j*.01))
		drift=maxf(drift,anchor.distance_to(body.frames["fore_r"].origin))
	print("High turn elbow travel from anchor ",drift)
	check(drift<.01,"elbow swept around the high turn")
	body.free()


func test_relaxed_carry_and_release() -> void:
	var body:=Body.new()
	body.build()
	for k in [Motion.sample(0,0.),Motion.sample(3,1.)]:
		body.apply(k)
		var hips:Vector3=body.frames["pelvis"].origin
		var hand:Vector3=body.frames["hand_r"].origin
		var board:Transform3D=body.frames["hand_l"]
		check(absf(body.sword.basis.y.y)<.01,"sword must rest level")
		check(absf(hand.y-hips.y)<.09 and hand.x>hips.x+.23,"sword hand away from hip")
		check(absf(board.origin.y-hips.y)<.09 and board.basis.z.x<-.95,"shield must hang beside hip")
	body.apply(Motion.sample(0,.25))
	var upper:Transform3D=body.frames["arm_r"]
	var fore:Transform3D=body.frames["fore_r"]
	check(upper.basis.z.angle_to(fore.basis.z)>deg_to_rad(45.),"elbow locked before release")
	check(Motion.sample(1,.1)[1]>20.,"torso rose before the low turn")
	body.free()


func test_descending_hand_and_direct_thrust() -> void:
	var body:=Body.new()
	body.build()
	var previous:=INF
	for j in range(38,64):
		body.apply(Motion.sample(0,j*.01))
		var hand:Vector3=body.frames["hand_r"].origin
		var head:Vector3=body.frames["head"].origin
		check(hand.y<head.y-.20 and hand.y<=previous+.001,"hand climbed toward face at "+str(j))
		previous=hand.y
	var start:=Motion.sample(3,0.)
	var back:=0.
	for j in range(55):
		var k:=Motion.sample(3,j*.01)
		body.apply(k)
		for channel in [7,8,11,29]:
			check(is_equal_approx(k[channel],start[channel]),"thrust rotated grip at "+str(j))
		var hand:Vector3=body.frames["hand_r"].origin
		check(absf(hand.y-.63)<.06,"thrust left waist height")
		if j>0 and j<=23:check(hand.z>=back-.001,"pullback reversed")
		if j>23 and j<=48:check(hand.z<=back+.001,"drive reversed")
		back=hand.z
	body.free()


func test_thrust_elbow_extension() -> void:
	var body:=Body.new()
	body.build()
	for j in range(42,72):
		body.apply(Motion.sample(3,j*.01))
		var upper:Transform3D=body.frames["arm_r"]
		var fore:Transform3D=body.frames["fore_r"]
		var wrist:=fore*(Vector3.FORWARD*Body.FORE)
		var line:=upper.origin.lerp(wrist,Body.UPPER/(Body.UPPER+Body.FORE))
		check(fore.origin.y<=line.y+.001,"elbow rose above the reach line at "+str(j))
		if j>=47 and j<=55:
			var bend:=rad_to_deg(upper.basis.z.angle_to(fore.basis.z))
			check(bend>1. and bend<6.,"thrust must finish with slight elbow flexion")
	body.free()


func test_outfit_switch_preserves_pose() -> void:
	var studio=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(studio)
	studio.set_process(false)
	studio._choose(3)
	studio._contact()
	studio._process(0.)
	var weapon:Transform3D=studio.actor.sword.transform
	var board:Transform3D=studio.actor.shield.transform
	var time:float=studio.phase
	for i in [3,1,2,0,4,3]:
		studio._dress(i)
		studio._process(0.)
		check(studio.outfit.current==i and studio.outfits.get_child(i).button_pressed,"outfit selection")
		check(studio.phase==time and not studio.playing,"outfit changed playback")
		check(weapon.is_equal_approx(studio.actor.sword.transform) and board.is_equal_approx(studio.actor.shield.transform),"outfit moved a weapon")
		check(studio.outfit.mannequin[0].visible==(i==4),"study body visibility")
		if i<4:check(studio.outfit.sets[i].size()>=8,"missing clothing")
		for slot in studio.outfit.sets:
			for part in studio.outfit.sets[slot]:
				check(part.visible==(slot==i),"mixed outfit")
	studio.free()


func test_wardrobe_clearance_and_braid_motion() -> void:
	var studio=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(studio)
	studio.set_process(false)
	studio._rest()
	studio._process(0.)
	var body:Skeleton3D=studio.actor
	var pelvis:Transform3D=studio.actor.frames.pelvis
	for side in ["_l","_r"]:
		var hand:Transform3D=studio.actor.frames["hand"+side]
		var elbow:Transform3D=studio.actor.frames["fore"+side]
		check(absf(hand.origin.x-pelvis.origin.x)>.35,"hand overlaps belt")
		check(absf(elbow.origin.x-pelvis.origin.x)>.35,"elbow crowded by tunic")
	var root:=body.find_bone("hair_braid_m_1")
	var end:=body.find_bone("hair_braid_m_7")
	var base:=body.get_bone_pose_rotation(end)
	studio._choose(0)
	studio.playing=false
	studio.phase=.51
	studio._process(0.)
	var moved:=body.get_bone_pose_rotation(end)
	check(base.angle_to(moved)>.08,"beard stays rigid in a cut")
	check(body.get_bone_pose_rotation(root).angle_to(moved)>.08,"braid has no bend")
	studio._process(.05)
	check(moved.is_equal_approx(body.get_bone_pose_rotation(end)),"paused beard drifted")
	studio.free()


func test_study_weapon_cycles() -> void:
	var viewer=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(viewer)
	viewer.set_process(false)
	var kit=viewer.kit
	for id in range(1,kit.LABELS.size()):
		viewer._equip(id)
		var first:=Transform3D.IDENTITY
		var prior:=Quaternion.IDENTITY
		var min_y:=INF
		var samples:=maxi(100,ceili(kit.duration()*60.))
		for frame in samples+1:
			viewer._seek(float(frame)/samples)
			viewer._process(0.)
			var rig:Skeleton3D=viewer.actor
			var tr:Transform3D=kit.model.transform
			if frame==0:first=tr
			var hand:Transform3D=rig.get_bone_global_pose(rig.find_bone("hand_r"))
			var elbow:Transform3D=rig.get_bone_global_pose(rig.find_bone("fore_r"))
			var q:=hand.basis.get_rotation_quaternion()
			if frame>0:check(prior.angle_to(q)<deg_to_rad(22.),"sudden palm roll "+kit.LABELS[id])
			prior=q
			check_near(hand.origin.distance_to(elbow.origin),Body.FORE+Body.PALM,.0002,"forearm changed length")
			check(hand.origin.distance_to(kit.grip)<.0001,"grip detached")
			check(tr.is_finite() and absf(tr.basis.determinant()-1.)<.001,"invalid weapon basis")
			if kit.SPAN[id]>0.:
				var other:Transform3D=rig.get_bone_global_pose(rig.find_bone("hand_l"))
				check(other.origin.distance_to(kit.support)<.0001,"support hand detached")
				if id!=5:check((other.origin-hand.origin).cross(tr.basis.y).length()<.0001,"off shaft")
			if id in [3,4,8]:check(kit.grip.distance_to(kit.support)>.18,"overlapping fists")
			if id==6:
				var free_hand:Vector3=rig.get_bone_global_pose(rig.find_bone("hand_l")).origin
				check(free_hand.distance_to(hand.origin)>.25,"pick must stay one-handed")
			if id==8:min_y=minf(min_y,(tr*(kit.SIZE[id]*Vector3(0,1.09,0))).y)
		check(kit.model.transform.is_equal_approx(first),"cycle popped "+kit.LABELS[id])
		if id==8:check(min_y>=-.095 and min_y<=.005,"spade missed ground")
		viewer._contact()
		viewer._process(0.)
		check_near(viewer.phase,kit.HIT[id],.0001,"wrong contact frame")
		var held:Transform3D=kit.model.transform
		viewer._dress(id%4)
		viewer._process(.03)
		check(held.is_equal_approx(kit.model.transform),"wardrobe moved paused implement")
		if id==5:
			viewer._seek(.41)
			viewer._process(0.)
			check(kit.arrow.position.distance_to(kit.model.position)>1.,"bolt stuck on rail")
			viewer._seek(.62)
			viewer._process(0.)
			check(not kit.arrow.visible,"second bolt before reload")
	viewer._equip(0)
	check(viewer.actor.sword.visible and viewer.actor.shield.visible,"sword and board did not return")
	viewer.free()


func test_study_low_reversal_and_draw_clearance() -> void:
	var rig:=Body.new()
	rig.build()
	for i in range(80,111):
		rig.apply(Motion.sample(0,i*.01) if i<100 else Motion.sample(1,(i-100)*.01))
		var a:Transform3D=rig.frames.arm_r
		var e:Transform3D=rig.frames.fore_r
		var wrist:=e*Vector3(0,0,-Body.FORE)
		check(e.origin.y<=a.origin.lerp(wrist,Body.UPPER/(Body.UPPER+Body.FORE)).y+.002,"low elbow inverted")
		check(a.basis.z.angle_to(e.basis.z)<deg_to_rad(36.),"folded diagonal stop")
	for j in range(10,36):
		rig.apply(Motion.sample(3,j*.01))
		var belt:Vector3=rig.frames.spine.origin
		var nearest:=Geometry3D.get_closest_point_to_segment(belt,rig.sword.position,rig.sword.transform*Vector3(0,1.176,0))
		check(nearest.distance_to(belt)>.298,"blade crossed the waist")
	rig.free()


func test_weapon_review_tour() -> void:
	var viewer=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(viewer)
	viewer.set_process(false)
	viewer.tour.set_pressed_no_signal(true)
	viewer._tour()
	viewer.index=3
	viewer.phase=.999
	viewer._process(.04)
	for i in range(1,9):
		check(viewer.kit.kind==i and viewer.tour.button_pressed,"tour missed "+str(i))
		for j in (2 if i in [3,4] else 1):
			check(viewer.kit.heavy==(j==1),"missing alternate")
			viewer.phase=.999
			viewer._process(.04)
	check(viewer.kit.kind==0 and viewer.index==0,"tour did not return to sword")
	viewer._equip(2)
	check(not viewer.tour.button_pressed,"manual choice did not stop tour")
	viewer.free()


func test_combo_controls_and_reload() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	for id in range(1,5):
		v._equip(id)
		var hits:Array=v.kit.contacts()
		check(hits.size()==3,"missing combo")
		for i in 3:
			v._action(i+1)
			v._process(0.)
			check_near(v.phase,hits[i],.001,"contact selector")
		if id in [3,4]:
			v._action(4)
			check(v.kit.heavy and v.kit.contacts().size()==1,"heavy selection")
			var prev:=Quaternion.IDENTITY
			for frame in 151:
				v._seek(frame/150.)
				v._process(0.)
				var q:Quaternion=v.actor.frames.hand_r.basis.get_rotation_quaternion()
				if frame:check(prev.angle_to(q)<deg_to_rad(22.),"heavy hand jump")
				prev=q
				check(v.kit.grip.distance_to(v.kit.support)>.18,"heavy fists overlap")
	v._equip(5)
	check(v.loaded and not v.playing,"crossbow should wait for Fire")
	v._action(6)
	for i in 40:v._process(.06)
	check(not v.playing and not v.loaded and not v.kit.arrow.visible,"shot failed to stay empty")
	v._action(6)
	check(not v.playing,"fired without reload")
	v._action(7)
	for i in 10:v._process(.06)
	check(v.reloading and not v.loaded and not v.kit.arrow.visible,"bolt appeared before cocking")
	v._action(6)
	check(v.reloading,"fired during reload")
	for i in 25:v._process(.06)
	check(v.loaded and not v.reloading and v.kit.arrow.visible,"bolt not seated")
	v.tour.set_pressed_no_signal(true)
	v._tour()
	check(v.kit.kind==0 and v.playing,"manual bow stalled tour")
	v.free()

func test_study_two_hand_clearance_and_contact() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	v._dress(3)
	for clip in [[3,false],[4,false],[3,true],[4,true],[8,false]]:
		v._equip(clip[0])
		var kit=v.kit
		kit.heavy=clip[1]
		var widest:=0.
		var narrowest:=INF
		var last:Dictionary={}
		var frames:=ceili(kit.duration()*60.)
		for i in frames+1:
			kit.sample(float(i)/frames)
			var f:Dictionary=v.actor.frames
			var inv:Transform3D=f.chest.affine_inverse()
			var span:float=kit.grip.distance_to(kit.support)
			widest=maxf(widest,span)
			narrowest=minf(narrowest,span)
			for side in ["_l","_r"]:
				var hand:Transform3D=f["hand"+side]
				var elbow:Vector3=f["fore"+side].origin
				var q:=hand.basis.get_rotation_quaternion()
				if i:check(last[side].angle_to(q)<deg_to_rad(22.),"wrist jump "+str(clip))
				last[side]=q
				check((inv*hand.origin).length()>.33,"fist inside guard "+str(clip))
				for n in 9:
					var point:=inv*elbow.lerp(hand.origin,n/8.)
					check(Vector2(point.x,point.z).length()>.24,"forearm through ribs "+str(clip))
		check(widest>.28 and narrowest>.18,"grip range "+str(clip))
		if kit.kind==8:continue
		for hit in kit.contacts():
			var center:=Vector3.UP*(1.18 if kit.kind==3 else 1.06)
			kit.sample(hit-.001)
			var before:Vector3=kit.model.transform*center
			kit.sample(hit+.001)
			var travel:Vector3=(kit.model.transform*center-before).normalized()
			kit.sample(hit)
			var face:Vector3=kit.model.basis.x
			if kit.kind==4 and not kit.heavy and hit==kit.contacts()[1]:face=-face
			check(face.dot(travel)>.89,"wrong striking face "+str(clip)+" "+str(hit))
	v.free()

func test_study_moving_pauldrons() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	v._dress(3)
	v._equip(3)
	var actor:Skeleton3D=v.actor
	for side in ["_r","_l"]:
		var joint:=actor.find_bone("shoulder"+side)
		var bound:=false
		for piece in v.outfit.sets[3]:
			if "chest_spike" not in piece.name:continue
			var a:Array=piece.mesh.surface_get_arrays(0)
			for j in a[Mesh.ARRAY_VERTEX].size():
				var slot:int=a[Mesh.ARRAY_BONES][4*j+3]
				if piece.skin.get_bind_bone(slot)==joint:
					bound=true
					check(a[Mesh.ARRAY_WEIGHTS][4*j+3]>.999,"loose shoulder spike")
		check(bound,"missing metal shoulder binding "+side)
		v.kit.sample(.16)
		var start:=actor.get_bone_pose_rotation(joint)
		v.kit.sample(.295)
		var finish:=actor.get_bone_pose_rotation(joint)
		check(start.angle_to(finish)>.08,"fixed shoulder "+side)
	v.free()

func test_study_wrist_and_recovery() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	for clip in [[1,false],[3,false],[4,false],[6,false],[8,false],[3,true],[4,true]]:
		v._equip(clip[0])
		var kit=v.kit
		kit.heavy=clip[1]
		var count:=ceili(kit.duration()*60.)
		var bent:=false
		var prev:Dictionary={}
		for j in count+1:
			kit.sample(float(j)/count)
			var f:Dictionary=v.actor.frames
			for side in ["_r","_l"]:
				var hand:Transform3D=f["hand"+side]
				var elbow:Vector3=f["fore"+side].origin
				var fore:Vector3=(hand.origin-elbow).normalized()
				var heel:=hand.basis*(Body.GRASP if side=="_r" else Vector3.LEFT)
				check(heel.angle_to(fore)<deg_to_rad(36.),"wrist folded "+str(clip)+side)
				var q:Quaternion=f["fore"+side].basis.get_rotation_quaternion()
				if j:check(prev[side].angle_to(q)<deg_to_rad(24.),"cuff snap "+str(clip)+side)
				prev[side]=q
			if f.arm_r.origin.distance_to(f.hand_r.origin)<.48:bent=true
		check(bent,"no elbow recovery "+str(clip))
	v.free()

# Check the *rendered* endpoints. Joint origins alone missed daylight at
# the wrist and did not detect the independent rotation of the sword mesh.
func test_visible_grips_and_wrist_seams() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	var actor:Body=v.actor
	var kit=v.kit
	for clip in [[0,0],[0,1],[0,2],[0,3],[1,0],[2,0],[3,0],[3,1],[4,0],[4,1],[5,0],[6,0],[7,0],[8,0]]:
		var id:int=clip[0]
		v._equip(id)
		kit.heavy=id in [3,4] and clip[1]==1
		var duration:float=Motion.LENGTH[clip[1]] if id==0 else kit.duration()
		var frames:=ceili(duration*60.)
		var locked:=Transform3D.IDENTITY
		for j in frames+1:
			var t:=float(j)/frames
			if id==0:actor.apply(Motion.sample(clip[1],t))
			else:kit.sample(t)
			for side in ["_l","_r"]:
				var fore:Transform3D=actor.frames["fore"+side]
				var palm:Transform3D=actor.digits[side].transform
				var cuff:Transform3D=actor.cuffs[side].transform
				var root:=cuff*(Vector3.DOWN*.5)
				var end:=cuff*(Vector3.UP*.5)
				check(root.distance_to(fore*Vector3(0,0,-.133))<.001,"wrist missing forearm")
				check(end.distance_to(palm*Vector3(.038,-.011,0))<.001,"wrist missing palm")
				check(cuff.basis.y.length()<.19,"stretched wrist")
				check(palm.is_equal_approx(actor.frames["grip"+side]),"digits lost grip")
			var grip:Transform3D=actor.digits["_r"].transform
			var weapon:Transform3D=actor.sword.transform if id==0 else kit.model.transform
			if id in [0,1,2,5]:
				var relative:=grip.affine_inverse()*weapon
				if j==0:locked=relative
				check(relative.is_equal_approx(locked),"weapon slipped "+str(clip))
			if id in [0,1,2,3,4,6,7,8]:
				check(grip.basis.y.dot(weapon.basis.y)>.999,"thumb reversed")
			if id==2:
				var elbow:Transform3D=actor.frames.fore_r
				check(elbow.origin.y>grip.origin.y+.03,"overhand spear")
				check((elbow*Vector3(0,0,-Body.FORE)).y>grip.origin.y+.01,"shaft above wrist")
				check(absf(weapon.basis.y.y)<.08,"spear tilted")
		if id==1:
			for hit in kit.contacts():
				kit.sample(hit-.01)
				var before:Vector3=kit.model.transform*Vector3(0,.69,0)
				kit.sample(hit+.01)
				var after:Vector3=kit.model.transform*Vector3(0,.69,0)
				check(after.y<before.y-.1,"mace rising at impact")
	v.free()

# Sample actual mesh vertices in the wrist sleeve, including the outfit's
# weighted arm surface. An aligned bone cannot establish visible contact.
func test_study_visible_skin_overlap() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	var actor:Body=v.actor
	for dress in [0,1,3]:
		v._dress(dress)
		var ends:={"_r":[],"_l":[]}
		for part in v.outfit.sets[dress]:
			if "body_torso" not in part.name:continue
			var a:Array=part.mesh.surface_get_arrays(0)
			for j in a[0].size():
				var p:Vector3=a[0][j]
				if absf(p.x)<.665:continue
				var weights:=[]
				for n in 4:
					var slot:int=a[Mesh.ARRAY_BONES][4*j+n]
					var weight:float=a[Mesh.ARRAY_WEIGHTS][4*j+n]
					if weight>.001:
						var bone:=actor.get_bone_name(part.skin.get_bind_bone(slot))
						weights.append([bone,part.skin.get_bind_pose(slot)*p,weight])
				ends["_l" if p.x>0. else "_r"].append(weights)
		for sample in [[0,.86],[1,.29],[2,.743],[3,.16],[4,.505],[5,.37],[5,.62],[5,.78],[6,.37],[7,.32],[8,.41]]:
			v._equip(sample[0])
			if sample[0]:v.kit.sample(sample[1])
			else:actor.apply(Motion.sample(0,sample[1]))
			for side in ["_l","_r"]:
				var local:Transform3D=actor.cuffs[side].transform.affine_inverse()
				var arm_touch:=false
				for weights in ends[side]:
					var point:=Vector3.ZERO
					for w in weights:point+=(actor.frames[w[0]]*w[1])*w[2]
					var p:=local*point
					if absf(p.y)<.39 and Vector2(p.x,p.z).length()<.034:
						arm_touch=true
						break
				var hand_touch:=false
				var visible:MeshInstance3D=actor.digits[side]
				var tf:=local*visible.transform
				for vertex:Vector3 in visible.mesh.surface_get_arrays(0)[0]:
					var p:=tf*vertex
					if absf(p.y)<.39 and Vector2(p.x,p.z).length()<.034:
						hand_touch=true
						break
				check(arm_touch and hand_touch,"seam %s %s %s arm %s hand %s"%[dress,sample,side,arm_touch,hand_touch])
	v.free()

# Shaft direction alone cannot distinguish mirrored meshes.
func test_study_thumb_side_and_spear_seat() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	var actor:Body=v.actor
	for key:String in actor.hand_mesh:
		var z:=0.
		var count:=0
		for p:Vector3 in actor.hand_mesh[key].surface_get_arrays(0)[0]:
			if p.y>.054:
				z+=p.z
				count+=1
		check(count>0 and z*(1. if key.ends_with("_r") else -1.)>.025*count,"mirrored thumb "+key)
	var band:=PackedFloat32Array()
	for p:Vector3 in actor.shield.get_child(0).mesh.surface_get_arrays(0)[0]:
		if p.z<-.06 and absf(p.x-.008)<.055:band.append(p.y*actor.shield.scale.y)
	band.sort()
	check(band.size()>1 and band[-1]-band[0]>.13 and band[-1]-band[0]<.18,"shield strap fit")
	for id in [0,1,2,6,7]:
		v._equip(id)
		for j in 151:
			var t:=j/150.
			if id==0:actor.apply(Motion.sample(2,t))
			else:v.kit.sample(t)
			var g:Transform3D=actor.digits["_r"].transform
			check(g.basis.z.x<-.23,"outside thumb "+str(id))
			check(actor.digits["_l"].transform.basis.z.x<-.2,"outside left thumb "+str(id))
			if id!=2:continue
			var shaft:Transform3D=v.kit.model.transform
			var elbow:Vector3=actor.frames.fore_r.origin
			var back:=(g.origin.z-elbow.z)/shaft.basis.y.z
			var below:=g.origin-shaft.basis.y*back
			check_near(g.origin.distance_to(shaft.origin),Body.FORE+Body.PALM+.155,.001,"spear butt beyond elbow")
			check(absf(back-Body.FORE-Body.PALM)<.006 and absf(below.x-elbow.x)<.005 and elbow.y>below.y+.03 and elbow.y<below.y+.065,"shaft missed elbow")
	v.free()

func test_study_plant_and_guard_clearance() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	var actor:Body=v.actor
	var kit=v.kit
	for id in [3,4]:
		v._equip(id)
		var pivot:=Vector3.ZERO
		var turned:=0.
		var prev:=Vector3.FORWARD
		for j in 241:
			kit.sample(j/240.)
			var forward:Vector3=-actor.basis.z
			turned+=prev.signed_angle_to(forward,Vector3.UP)
			prev=forward
			if not actor.basis.is_equal_approx(Basis.IDENTITY):
				var foot:Vector3=actor.transform*actor.frames.foot_l.origin
				if pivot==Vector3.ZERO:pivot=foot
				check(foot.distance_to(pivot)<.001,"pivot foot skated")
				check(actor.frames.foot_r.origin.y>.088,"turn with grounded trailing boot")
		check(absf(turned-TAU)<.001,"missing full turn")
		kit.sample(.68)
	v._equip(1)
	check(actor.transform.is_equal_approx(Transform3D.IDENTITY),"weapon switch retained spin")
	var box:AABB=actor.shield.get_child(0).mesh.get_aabb().grow(.018)
	for id in [1,2,0]:
		v._equip(id)
		var item:Node3D=actor.sword if id==0 else kit.model
		var points:PackedVector3Array=item.get_child(0).mesh.surface_get_arrays(0)[0]
		for move in (4 if id==0 else 1):
			for j in 241:
				if id==0:actor.apply(Motion.sample(move,j/240.))
				else:kit.sample(j/240.)
				var relative:Transform3D=actor.shield.transform.affine_inverse()*item.transform
				var clear:=true
				for point in points:
					if box.has_point(relative*point):
						clear=false
						break
				check(clear,"shield overlap %s move %d sample %d"%[kit.LABELS[id],move,j])
	v.free()

func test_study_striking_arcs() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	var actor:Body=v.actor
	var kit=v.kit
	v._equip(1)
	var head:=Vector3.UP*.69
	for i in 3:
		kit.sample([.145,.446,.757][i])
		check(kit.grip.z>actor.frames.chest.origin.z+.15,"mace failed to load behind torso")
		var hit:float=kit.contacts()[i]
		kit.sample(hit)
		var contact:Vector3=kit.model.transform*head
		kit.sample(hit+.05)
		var end:Vector3=kit.model.transform*head
		check(end.distance_to(contact)>.64 and end.x<contact.x-.35,"mace stopped short")
	v._equip(2)
	for t in [0.,.115,.36,.59]:
		kit.sample(t)
		var upper:Vector3=actor.frames.fore_r.origin-actor.frames.arm_r.origin
		check(upper.normalized().dot(Vector3.DOWN)>.99,"spear guard elbow flared")
	for id in [3,4]:
		v._equip(id)
		head=Vector3.UP*(1.18 if id==3 else 1.06)
		var prev:=Vector3.ZERO
		var travel:=0.
		for j in 401:
			var t:=j/400.
			kit.sample(t)
			var world:Transform3D=actor.transform*kit.model.transform
			var pt:=world*head
			if kit._turn(t)>.01 and kit._turn(t)<.99:
				check(absf(world.basis.y.y)<.01,"shaft tilted during turn")
				check(world.basis.x.dot((pt-prev).normalized())>.85,"wrong face led spin")
				check(pt.y>.65 and pt.y<.91,"spin outside strike band")
				travel+=pt.distance_to(prev)
			prev=pt
		check(travel>7.,"insufficient sweep distance")
	v.free()

func test_shovel_leverage_and_axe_return() -> void:
	var v=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(v)
	v.set_process(false)
	var kit=v.kit
	v._equip(8)
	for j in 121:
		kit.sample(j/120.)
		var inv:Transform3D=kit.model.transform.affine_inverse()
		var butt:Vector3=inv*v.actor.digits["_r"].position
		var guide:Vector3=inv*v.actor.digits["_l"].position
		check(absf(butt.y-.105*1.17)<.001 and guide.y>butt.y+.2,"shovel hands reversed")
		check(Vector2(guide.x,guide.z).length()<.001,"guide palm off shaft")
	v._equip(4)
	var head:=Vector3.UP*1.06
	kit.sample(.323)
	var low:Vector3=kit.model.transform*head
	kit.sample(.47)
	var high:Vector3=kit.model.transform*head
	check(high.x>low.x+1.3 and high.y>low.y+1.,"axe lost rising return")
	v.free()
