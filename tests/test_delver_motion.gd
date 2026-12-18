extends TestCase
const Motion=preload("res://src/player/delver_motion.gd")

func test_player_contact_tracks() -> void:
	for kind:String in Motion.PATHS:
		var cfg:Dictionary=Combat.WEAPONS[kind]
		var n:=Combat.combo_hits(kind,2)
		for index in n+(1 if Combat.has_heavy(kind,2) else 0):
			var heavy:=index==n
			var secs:=Motion.duration(kind,heavy,index,cfg.light_speed)
			var hit:=Motion.hit(kind,heavy,index)
			var style:=Motion.new()
			style.begin(kind,heavy,index,secs)
			style.advance(secs*hit,true,false,0.)
			check(is_equal_approx(style.weight,1.),kind+" contact is fully weighted")
			check(is_equal_approx(style.sample(hit,.4),.4),kind+" lands at the authored strike")
			check(style.direction.is_normalized(),kind+" has a valid weapon axis")
			style.advance(secs,true,false,0.)
			check(style.weapon.is_empty() and style.weight==0.,kind+" releases both arms")

func test_interrupt_and_combo_pacing() -> void:
	var style:=Motion.new()
	style.begin("sword",false,0,.5)
	style.advance(.15,false,false,0.)
	check(style.weapon.is_empty(),"full body reactions cancel the overlay")
	for i in range(1,Combat.RELOAD.size()):
		check(Combat.RELOAD[i]<Combat.RELOAD[i-1],"better crossbows span faster")


func test_trial_steps_and_strike_clocks() -> void:
	var previous:=DwarfRig.iron_trial
	DwarfRig.iron_trial=true
	for w:String in Motion.STEP_LENGTH:
		for j in (1 if w=="shield" else 2):
			var duration:=Motion.duration(w,false,j,0.)
			var t:=Motion.hit(w,false,j)
			var end:=Motion.footwork(w,false,j,1.)
			check(end.y>.2,w+" advances")
			if w not in ["spear","shield"]:
				check(end.x*(-1. if j==0 else 1.)>0.,w+" steps into alternating cuts")
				check(is_equal_approx(Motion.footwork(w,false,j,1.,true).x,-end.x),w+" mirrors the next combo")
			check(Motion.footwork(w,false,j,t).y>end.y*.64,w+" has planted by contact")
			check(duration*t>=.18 and duration*t<=.56,w+" responds before recovery")
			check(duration*(1.-t)>.24,w+" has a visible follow-through")
			for fps in [30,60,144]:
				var summed:=Vector2.ZERO
				var dt:float=1./(float(fps)*duration)
				for k in ceili(1./dt):
					summed+=Motion.footwork(w,false,j,dt*(k+1))-Motion.footwork(w,false,j,dt*k)
				check(summed.distance_to(end)<.0001,w+" step independent of frame rate")
	var motion:=Motion.new()
	motion.begin("mace_2h",true,0,Motion.duration("mace_2h",true,0,0.))
	check(not motion.spin,"trial maul power hit does not spin")
	motion.begin("spear",false,2,Motion.duration("spear",false,2,0.))
	check(not motion.spin,"spear thrust stays planted")
	check(Motion.trial_arc("spear",2,false,360.)<70.,"thrust cannot hit behind")
	for w in ["sword","mace","spear"]:
		check(Motion.trial_arc(w,0,false,70.)>=150.,w+" opening swing covers the flanks")
	motion.impact_hold=.05
	motion.phase=motion.contact+.03/motion.duration_sec
	check(is_equal_approx(motion.strike_phase(),motion.contact),"a hit catches the weapon")
	motion.phase=1.
	check(is_equal_approx(motion.strike_phase(),1.),"hit catch never delays the next swing")
	DwarfRig.iron_trial=previous

func test_trial_weapon_choices() -> void:
	var motion:=Motion.new()
	for kind:String in ["sword","mace","spear"]:
		for index in (4 if kind=="mace" else 3):
			for choice:String in ["normal","roll","parry"]:
				motion.select_entry(kind,index,choice=="parry",choice=="roll")
				motion.begin(kind,false,index,1.)
				var initial:=Vector4(23.,-12.,-6.,0.)
				check(motion.keyed_cut(initial,1.,0.).is_equal_approx(initial),"wind-up starts from the current grip")
				var hit:=motion.keyed_cut(initial,1.,motion.contact)
				check(is_equal_approx(hit.w,1.),"reach peaks at the hit")
				var last:=initial
				for tick in 121:
					var current:=motion.keyed_cut(initial,1.,tick/120.)
					check(current.is_finite() and last.distance_to(current)<20.,"no pose jump on "+kind)
					last=current
				if choice=="parry":
					check(motion.reach_arc(180.)<=94.,"counter is a directed blow")
	motion.select_entry("sword",0,false,true)
	check(motion.point_attack,"post-roll sword uses the point")
	motion.select_entry("sword",0,false,false)
	check(not motion.point_attack,"neutral sword keeps its cut")
	motion.select_entry("mace",0,true,false)
	check(motion.overhead,"mace punishes a parry from above")
	motion.select_entry("spear",2,false,false)
	check(motion.point_attack,"spear keeps a thrust finisher")

func test_trial_roll_travel() -> void:
	for extended in [false,true]:
		var duration:=DwarfFight.TRIAL_LONG if extended else DwarfFight.TRIAL_ROLL
		for fps in [30,60,144]:
			var distance:=0.
			for tick in ceili(duration*float(fps)):
				var a:=DwarfFight.roll_distance(float(tick)/fps,extended)
				var b:=DwarfFight.roll_distance(float(tick+1)/fps,extended)
				check(b>=a,"roll never reverses")
				distance+=b-a
			check(is_equal_approx(distance,5. if extended else 3.),"roll distance does not depend on frame rate")
			check(DwarfFight.roll_distance(duration+.1,extended)==DwarfFight.roll_distance(duration,extended),"no travel after recovery")

func test_studio_sword_arcs() -> void:
	var style:=Motion.new()
	var start:=Vector4(22.,-18.,-7.,0.)
	for k in 3:
		style.select_entry("sword",k,false,false)
		style.begin("sword",false,k,1.)
		var side:=1. if k%2==0 else -1.
		var wind:=style.keyed_cut(start,side,style.contact*.49)
		var finish:=style.keyed_cut(start,side,style.contact+.247)
		if k<2:
			check(side*wind.x>100. and side*finish.x< -100.,"cut crosses both flanks")
			check(side*(finish.z-wind.z)>110.,"shoulders drive the cut")
		else:
			check(style.overhead and not style.point_attack,"standing sword finisher chops")
			check(style.keyed_cut(start,side,style.contact*.63).y>80.,"overhead clears the helmet")
		start=style.keyed_cut(start,side,1.)
