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
