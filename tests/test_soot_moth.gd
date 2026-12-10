extends TestCase
## The Soot Moth (F1305, owner Dec 8): a dwarf-sized moth of the last dungeons (Ember Deep first). It flutters round
## you like a bat and takes turns diving; before a dive its wings fold back and its spots blaze; one touch sets you on
## fire at once; killed, it bursts into ash and embers. Model: tools/asset_forge/builds/monster_soot_moth.py.


func test_it_flies_and_dives_like_a_bat() -> void:
	var d: Dictionary = Monsters.LIST["soot_moth"]
	check(d.get("flies", false) and d.get("swoops", false), "it flies and swoops")
	check(d.get("dungeon_only", false), "a dungeon creature")
	check_eq(d.attacks.size(), 1, "one attack: the dive")
	var dive: Dictionary = d.attacks[0]
	check(dive.get("dive", false), "the attack is a dive (Monster._circle_and_dive, turns by DIVE_GAP)")
	check_eq(String(dive.get("warn_sound", "")), "moth_warn", "its own warning sound")
	check_eq(String(d.get("flap_sound", "")), "moth_flap", "its own wing sound")
	for s in ["moth_warn", "moth_flap", "moth_death"]:
		check(ResourceLoader.exists("res://assets/sfx/%s_0.ogg" % s), "%s is there" % s)
	check_eq(MonsterManager.death_sound("soot_moth"), "moth_death", "it dies with its own sound")


func test_one_touch_sets_you_on_fire() -> void:
	var dive: Dictionary = Monsters.LIST["soot_moth"].attacks[0]
	var burn := float((dive.get("buildup", {}) as Dictionary).get("burn", 0.0))
	check(burn >= Ailments.FULL, "the burn meter fills in one hit (%.0f)" % burn)
	var a := Ailments.new()
	check_eq(a.add("burn", burn), "burn", "one hit: burning")
	# F1317 (owner, Dec 10): the dive poisons too
	var poison := float((dive.get("buildup", {}) as Dictionary).get("poison", 0.0))
	check(poison > 0.0 and poison < Ailments.FULL, "a dive poisons you too, 2 dives fill the meter (%.0f)" % poison)
	check_eq(a.add("poison", poison * 2.0), "poison", "two dives: poisoned")


func test_the_model_flies_and_folds_its_wings_to_dive() -> void:
	var m := Monster.new()
	m.setup(1, "soot_moth", false, Vector3.ZERO)
	tree.root.add_child(m)
	check(m.model.has_meta("forged_root"), "the hand-built model")
	# F1317 (owner, Dec 10: "looks great, implement it in the game"): always the new v1 moth, 6-joint wings, wing embers
	check(m.model.get_meta("web_chain", false), "the new moth (soot_moth_v1.glb) with its 6-joint wings")
	check_eq((m.model.get_meta("webs", []) as Array).size(), 10, "5 wing joints after each wing root")
	var embers: Array = m.model.get_meta("wing_embers", [])
	check_eq(embers.size(), 2, "an ember trail off each wing")
	MonsterModel.animate(m.model, 0.0, 1.0, 0.1)
	check(embers.all(func(e: CPUParticles3D) -> bool: return e.emitting), "embers stream while it flies")
	var tip: MeshInstance3D = (m.model.get_meta("webs") as Array).filter(func(w: Array) -> bool: return String((w[0] as Node).name).begins_with("web_end"))[0][0]
	var a0 := tip.rotation.z
	MonsterModel.animate(m.model, 0.0, 1.0, 0.27)
	check(absf(tip.rotation.z - a0) > 0.05, "the wing tip joint beats too")
	check(m.model.get_meta("flyer", false), "it hovers like the bat")
	var wings: Array = m.model.get_meta("wings", [])
	check_eq(wings.size(), 2, "two flapping wing parts (fore and hind wing each side)")
	check(not (m.model.get_meta("glow_mats", []) as Array).is_empty(), "glowing wing spots and embers")
	m.show_tell(1.0, "Ember Dive")
	check(m.model.get_meta("dive_fold", false), "the warning: wings folded back")
	check(m.model.get_meta("angry", false), "the warning: its spots blaze")
	MonsterModel.animate(m.model, 0.0, 1.0, 0.5)
	if wings.size() == 2:
		var w: MeshInstance3D = wings[0][0]
		var rest: Vector3 = wings[0][1]
		check(absf(w.rotation.y - rest.y) > 0.5, "the wing swept back along the body")
	m._creature_fx(1.5)
	check(not m.model.get_meta("dive_fold", false), "after the dive: flapping again")
	check(not m.model.get_meta("angry", false), "after the dive: the glow calms")
	m.free()


func test_in_a_dive_its_eyes_go_red_antennae_bend_and_claws_reach_out() -> void:
	# (owner, Dec 9): more wing bones like the bat; red eyes, bent antennae and claws pointing at you in a dive
	var m := Monster.new()
	m.setup(1, "soot_moth", false, Vector3.ZERO)
	tree.root.add_child(m)
	check_eq((m.model.get_meta("webs", []) as Array).size(), 10, "each wing has five more joints that wave out to the tip (F1317)")
	var feelers: Array = m.model.get_meta("feelers", [])
	var grabs: Array = m.model.get_meta("grabs", [])
	check_eq(feelers.size(), 4, "two antennae in two pieces each")
	check_eq(grabs.size(), 4, "two front legs, each with a claw hand")
	var eyes: Array = m.model.get_meta("eye_mats", [])
	check(not eyes.is_empty(), "it has eyes")
	m.show_tell(1.0, "Ember Dive")
	for i in 30:  # (the dive pose eases in over a quarter second)
		MonsterModel.animate(m.model, 0.0, 1.0, 0.5 + i * 0.02)
	if not eyes.is_empty():
		var e: Color = (eyes[0] as StandardMaterial3D).emission
		check(e.r > 0.8 and e.g < 0.3, "the eyes glow red (%s)" % e)
	for g in grabs:
		if not g[2]:
			check(absf((g[0] as Node3D).rotation.x - (g[1] as Vector3).x) > 1.2, "the leg swung forward at you")
		else:
			check((g[0] as Node3D).scale.x > 1.2, "the claws opened up")
	for f in feelers:
		check((f[0] as Node3D).rotation.x - (f[1] as Vector3).x < -0.3, "the antenna bent back in the wind")
	m.free()


func test_it_flutters_in_zig_zags_like_a_moth() -> void:
	# (owner, Dec 9: "add moth flutter"): the bat's circling, plus a jittery zig-zag of the model (picture only)
	var m := Monster.new()
	m.setup(1, "soot_moth", false, Vector3.ZERO)
	tree.root.add_child(m)
	check(m.model.get_meta("flutter", false), "the moth flutters")
	var xs := []
	for i in 20:
		MonsterModel.animate(m.model, 0.0, 1.0, i * 0.13)
		xs.append(m.model.position.x)
	check(xs.max() - xs.min() > 0.08, "it zig-zags side to side (%.2f m)" % (xs.max() - xs.min()))
	check(m.position == Vector3.ZERO, "only the picture moves, not the monster itself")
	m.free()


func test_it_bursts_into_ash() -> void:
	var d: Dictionary = Monsters.LIST["soot_moth"]
	check(d.get("ash_burst", false), "an ash burst when it dies (Fx.ash_burst)")
	check(d.get("loose_loot", false), "no stone body: its loot falls loose")
	var m := Monster.new()
	m.setup(2, "soot_moth", false, Vector3.ZERO)
	tree.root.add_child(m)
	var before := tree.root.get_child_count()
	m.die_visual(-1)
	var parts := 0
	for c in tree.root.get_children():
		parts += 1 if c is CPUParticles3D else 0
	check(parts >= 3, "ash, soot and embers fly (%d)" % parts)
	check(tree.root.get_child_count() > before, "the burst is left behind as it goes")
	for c in tree.root.get_children():
		if c is CPUParticles3D or c is OmniLight3D:
			c.free()


func test_moths_live_in_ember_deep() -> void:
	var n := 0
	for c in DungeonBuild.load_plan("emberdeep").creatures:
		if String(c.kind) == "soot_moth":
			n += 1
			check(float(c.pos[1]) - float(c.get("floor", 0.0)) >= 2.0, "it starts high in the air")
	check(n >= 2, "Soot Moths in Ember Deep (%d)" % n)
