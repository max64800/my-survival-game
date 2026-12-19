extends TestCase
## F789 fair hitboxes (owner, Dec 4: "dwarf +40 cm, enemies -15 cm"): the dwarf's swing lands a little past where his
## weapon looks to reach, an enemy's swing a little short of where its weapon looks to reach. The looks are measured
## from the real swings (tools/reach_measure.gd write=1 -> FairReachTable).

const DWARF_SKIN := 0.36  ## the dwarf's body capsule (Dwarf: cap.radius)


func test_the_tilt_favours_the_dwarf() -> void:
	check(FairReach.DWARF_EXTRA >= 0.3 and FairReach.DWARF_EXTRA <= 0.6, "the dwarf reaches a little past his weapon (%.2f m)" % FairReach.DWARF_EXTRA)
	check(FairReach.ENEMY_SHORT >= 0.1 and FairReach.ENEMY_SHORT <= 0.3, "enemies fall a little short of theirs (%.2f m)" % FairReach.ENEMY_SHORT)


func test_every_dwarf_weapon_lands_a_little_past_its_look() -> void:
	for w: String in ["sword", "axe", "mace", "spear", "axe_2h", "mace_2h", "pickaxe"]:
		check(FairReachTable.WEAPON.has(w), "%s was measured" % w)
		var look := float(FairReachTable.WEAPON.get(w, 0.0))
		check(look > 0.8 and look < 2.5, "%s looks like it reaches %.2f m (a real weapon length)" % [w, look])
		check_near(FairReach.dwarf_reach(w, false) - look, FairReach.DWARF_EXTRA, 0.001, "%s lands %.2f m past its look" % [w, FairReach.DWARF_EXTRA])
		# Still no further than it did before the fix: it got tighter, never looser.
		check(FairReach.dwarf_reach(w, false) <= float(Combat.WEAPONS[w].reach) + 0.5, "%s reaches no further than before" % w)
	for w: String in FairReachTable.HEAVY:
		check_near(FairReach.dwarf_reach(w, true) - float(FairReachTable.HEAVY[w]), FairReach.DWARF_EXTRA, 0.001, "%s heavy lands past its look" % w)
	check(FairReach.dwarf_reach("fists", false) < 0.0 and FairReach.dwarf_reach("shield", false) < 0.0, "punches and bashes keep their old reach")


func test_every_enemy_swing_lands_a_little_short_of_its_look() -> void:
	check(FairReachTable.ATTACK.size() >= 30, "most skeleton creatures' swings were measured (%d)" % FairReachTable.ATTACK.size())
	for key: String in FairReachTable.ATTACK:
		var kind := key.get_slice("|", 0)
		var name := key.get_slice("|", 1)
		var atk := {}
		for a: Dictionary in Monsters.LIST.get(kind, {}).get("attacks", []):
			if a.name == name:
				atk = a
		check(not atk.is_empty(), "%s is still a real attack (measure again if it was renamed)" % key)
		if atk.is_empty():
			continue
		check(not atk.get("lunge", false) and not atk.has("leap"), "%s doesn't travel to you (those keep their own rule)" % key)
		var look := float(FairReachTable.ATTACK[key]) + FairReachTable.DWARF_BODY
		var lands := FairReach.enemy_reach(kind, name)
		check(lands <= look - FairReach.ENEMY_SHORT + 0.001 or lands == FairReach.LEAST, "%s lands at %.2f m, short of its look %.2f m" % [key, lands, look])
		check(lands < float(atk.reach) + 0.8, "%s lands nearer than before (%.2f < %.2f m)" % [key, lands, float(atk.reach) + 0.8])
		# It starts its swing near enough that a dwarf standing still is hit...
		var start := FairReach.enemy_start(kind, atk)
		check(start <= lands - 0.2, "%s starts at %.2f m, inside where it lands (%.2f m)" % [key, start, lands])
		check(start >= float(atk.get("min_reach", 0.0)), "%s can still start (min reach)" % key)
		# ...but not so near that its body would have to stand inside the dwarf.
		var skin := 0.35 * float(Monsters.LIST[kind].get("size", 1.0)) + 0.1 + DWARF_SKIN
		check(start > skin + 0.1, "%s starts at %.2f m, outside both bodies (%.2f m)" % [key, start, skin])
		# Leaders are bigger: their weapon reaches further, so does their swing.
		check(FairReach.enemy_reach(kind, name, true) > lands, "%s: a leader's swing reaches further" % key)


func test_creatures_come_near_enough_to_swing() -> void:
	# A no_push creature stops chasing short of you, and a step-in swinger stops stepping: both inside their swing.
	for kind: String in Monsters.LIST:
		var m := Monster.new()
		m.kind = kind
		m.data = Monsters.LIST[kind]
		for a: Dictionary in m.data.get("attacks", []):
			if FairReach.enemy_reach(kind, a.name) < 0.0:
				continue
			if m.data.get("no_push", false):
				check(m._no_push_stop() < FairReach.enemy_start(kind, a), "%s stops chasing at %.2f m, near enough to start %s (%.2f m)" % [
					kind, m._no_push_stop(), a.name, FairReach.enemy_start(kind, a)])
			check(m.fair_stop(a, Monster.STEP_IN_STOP) <= FairReach.enemy_reach(kind, a.name) - FairReach.START_ROOM + 0.001, "%s %s: stepping in stops inside its swing" % [kind, a.name])
		m.free()


func test_unmeasured_attacks_keep_the_old_rule() -> void:
	check(FairReach.enemy_reach("cave_spider", "Bite") < 0.0, "a spider's bite isn't judged by the table (no skeleton swing)")
	var bite: Dictionary = Monsters.LIST.cave_spider.attacks[0]
	check_near(FairReach.enemy_start("cave_spider", bite), float(bite.reach), 0.001, "so it starts where it always did")


func test_ghost_contact_on_flat_ground_and_stairs() -> void:
	var room := Node3D.new()
	tree.root.add_child(room)
	var mgr := MonsterManager.new()
	mgr._root = room
	var target := Node3D.new()
	room.add_child(target)
	for kind in Ghost.LOOKS:
		var mob := Monster.new()
		mob.setup(1, kind, false, Vector3.ZERO)
		room.add_child(mob)
		for atk in mob.data.attacks:
			if atk.has("bolt"):
				continue
			var reach := MonsterManager.hit_reach(mob, atk)
			var label := "%s %s" % [kind, atk.name]
			if atk.get("lunge", false):
				check(reach + 0.8 <= 1.37, "no extended charge hit " + label)
				target.position = Vector3(1.2, 0, 0)
				check(mgr._in_reach(mob, target, reach), "touches at lunge stop " + label)
			else:
				check_near(reach + 0.8, FairReach.enemy_reach(kind, atk.name), 0.001, "measured swing " + label)
			target.position = Vector3(reach + 0.79, 0, 0)
			check(mgr._in_reach(mob, target, reach), "inside " + label)
			target.position.y = 0.8
			check(not mgr._in_reach(mob, target, reach), "above " + label)
			target.position = Vector3(reach + 0.81, 0, 0)
			check(not mgr._in_reach(mob, target, reach), "outside " + label)
	mgr.free()
	room.free()
