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


func test_the_model_flies_and_folds_its_wings_to_dive() -> void:
	var m := Monster.new()
	m.setup(1, "soot_moth", false, Vector3.ZERO)
	tree.root.add_child(m)
	check(m.model.has_meta("forged_root"), "the hand-built model (soot_moth_v0.glb)")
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
