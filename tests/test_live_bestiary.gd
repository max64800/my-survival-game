extends TestCase

const Relics = preload("res://src/art/enemy_relics.gd")

func test_live_roster() -> void:
	var count := 0
	for group in Relics.GROUPS.values():
		for id in group:
			count += 1
			var m := Monster.new()
			m.setup(count, id, false, Vector3.ZERO)
			m.position = Vector3(31, 4, 26)
			tree.root.add_child(m)
			m.model.rotation.y = 1.24
			m._process(.016)
			check((m.relics != null) == (id not in Relics.REFS), id + " has its intended look")
			if id in MonsterModel.RIG_LOOKS:
				check(m.relics.motion != null and m.relics.motion.kind == id, id + " uses its new motion")
			m.free()
	check_eq(count, 34, "all Bestiary entries spawn")

func test_live_swings() -> void:
	for id in ["tunnel_rat", "lost_miner", "halfhelm", "bell_ringer"]:
		var m := Monster.new()
		m.setup(10, id, false, Vector3.ZERO)
		m.state = Monster.State.CHASE
		m.position = Vector3(87, 12, -46)
		tree.root.add_child(m)
		m.model.rotation.y = 1.47
		var atk: Dictionary = m.data.attacks[1 if id == "halfhelm" else 0]
		m.show_tell(atk.tell, atk.name)
		m.set_process(false)
		m.rig.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for i in roundi(atk.tell * 60):
			m._process(1./60.)
			m.rig.ap.advance(1./60.)
		await tree.process_frame
		await tree.process_frame
		var pose = m.relics.motion
		check_eq(pose.strike, atk.name, id + " follows live tell")
		check(pose.cycle > .95, id + " reaches contact")
		if id in ["tunnel_rat", "lost_miner"]:
			var local := m.model.to_local(pose.measured)
			check(absf(local.x) < .15 and local.z < -.4, id + " swings straight ahead after moving and turning " + str(local))
		if id == "bell_ringer":
			check(pose.spinning and pose.gap < .01, "hammer stays in both hands")
		if id == "halfhelm":
			check(m.rig.shield.brace > .9, "shield pushes through contact")
		m._process(1.6)
		m._process(.016)
		check_eq(pose.cycle, 0., id + " returns to guard")
		m.free()

func test_all_rigged_swings_and_interrupts() -> void:
	for id in MonsterModel.RIG_LOOKS:
		if not Relics.supports(id): continue
		var m := Monster.new()
		m.setup(17, id, false, Vector3.ZERO)
		m.state = Monster.State.CHASE
		tree.root.add_child(m)
		m.set_process(false)
		m.rig.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for atk in m.data.attacks:
			m.show_tell(atk.tell, atk.name)
			var pose = m.relics.motion
			for i in 12:
				var dt: float = atk.tell / 12.
				m._process(dt)
				m.rig.ap.advance(dt)
				await tree.process_frame
			check_eq(pose.strike, atk.name, id + " plays " + atk.name)
			check(pose.measured.is_finite(), id + " has a finite tool position")
			if atk.has("follow") and atk.follow.has("whirl_speed"):
				m.show_tell(atk.follow.tell, atk.name, null, true)
				m._process(.01)
				check(pose.spinning and pose.progress < .1, id + " begins the next turn")
				for i in 9:
					m._process(.1)
					m.rig.ap.advance(.1)
					await tree.process_frame
			for i in 16:
				m._process(.1)
				m.rig.ap.advance(.1)
				await tree.process_frame
			check(pose.cycle == 0. and not pose.spinning, id + " finishes " + atk.name)
		m.show_tell(m.data.attacks[0].tell, m.data.attacks[0].name)
		m.rig.knock_down()
		m._process(.05)
		check(not m.relics.motion.active and m.relics.move_name == "", id + " releases the pose on knockdown")
		m.free()

func test_golem_uses_both_hands_and_slam() -> void:
	var m := Monster.new()
	m.setup(7, "forge_golem", false, Vector3.ZERO)
	tree.root.add_child(m)
	var golem := m.rig as GolemRig
	var left: Dictionary = m.data.attacks[0].follow
	m.show_tell(left.tell, left.name)
	check_eq(golem._mv, "fg_hay_l", "left follow-up plays the opposite arm")
	check(golem.moves.fg_slam.size() > m.relics.base_moves.fg_slam.size(), "slam uses the compressed recovery")
	m.free()

func test_bestiary_viewer_loads() -> void:
	var viewer := load("res://src/debug/enemy_study.tscn") as PackedScene
	check(viewer != null, "Bestiary scene loads")
	var controls := load("res://src/debug/enemy_study.gd") as GDScript
	check(controls != null and controls.can_instantiate(), "Bestiary controls compile")


func test_pit_boss_leads_the_whirl_with_the_long_point() -> void:
	# The pick is asymmetric. Measure both ends of the actual tool in the
	# modified hand, independent of the combat code's choice of impact point.
	var m := Monster.new()
	m.setup(500, "foreman", false, Vector3.ZERO)
	m.state = Monster.State.CHASE
	tree.root.add_child(m)
	m.set_process(false)
	m.model.rotation.y = PI
	m.rig.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var sk := m.rig.skel
	var left := sk.find_bone("handslot.l")
	var right := sk.find_bone("handslot.r")
	var tips := m.rig.tips
	check_eq(tips.size(), 2, "Pit Boss pick has a point and a poll")
	var sharp := tips[0] if absf(tips[0].x)>absf(tips[1].x) else tips[1]
	var blunt := tips[1] if sharp == tips[0] else tips[0]
	var sample := [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	var capture := func():
		var hand := sk.get_bone_global_pose(right)
		sample[0] = hand*sharp
		sample[1] = hand*blunt
		sample[2] = hand.affine_inverse()*sk.get_bone_global_pose(left).origin
	sk.skeleton_updated.connect(capture)
	var attack: Dictionary = m.data.attacks[0]
	var dt := 1./60.
	var strikes := 0
	var worst := 0.
	var previous := Vector3.ZERO
	var spread := 1.
	var off := 0.
	var deadline := 0
	var f := -30
	while not attack.is_empty() or f <= deadline + 114:
		if f == deadline+1 and not attack.is_empty():
			m.show_tell(attack.tell, "Pick Whirl", null, f>1)
			deadline += roundi(attack.tell / dt)
			attack = attack.get("follow", {})
		m._process(dt)
		m.rig.ap.advance(dt)
		await tree.process_frame
		var point: Vector3 = sample[0]
		var grip: Vector3 = sample[2]
		if f >= 0:
			spread = minf(spread,grip.y)
			off = maxf(off,Vector2(grip.x,grip.z).length())
		if f > 0 and f == deadline:
			strikes += 1
			check((point-previous).dot(point-Vector3(sample[1])) > 0., "sharp edge leads hit %d" % strikes)
			check(absf(point.x)<.15 and point.z>1., "point crosses in front on hit %d" % strikes)
		if f > deadline + 36: worst = maxf(worst,point.distance_to(previous))
		previous = point
		f += 1
	check_eq(strikes,5,"all five hits sampled")
	check(spread>.39 and off<.025, "supporting hand stays up the shaft")
	check(worst<.25, "no weapon snap when returning to guard")
	sk.skeleton_updated.disconnect(capture)
	m.free()
