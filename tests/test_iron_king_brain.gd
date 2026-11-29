extends TestCase
## The Iron King's fight brain (F981, owner Nov 29: "because he's big, I want his attacks to be telegraphed. And a
## little bit slower."). IronKingBrain runs on the host only and hands out move orders; everyone plays them the same.


func test_every_attack_is_telegraphed_and_slow() -> void:
	for what: String in IronKingBrain.MOVES:
		var m: Dictionary = IronKingBrain.MOVES[what]
		var tell := float(m.windup) + float(m.hold)
		check(tell >= (0.5 if what == "rush" else 0.9), "%s warns at least %.1f s before it lands (%.2f)" % [what, 0.5 if what == "rush" else 0.9, tell])
		check(float(m.hold) >= 0.25, "%s holds its wind-up a moment (%.2f s)" % [what, m.hold])
		check(float(m.strike) >= 0.18, "%s's blow is slower than a dwarf's (%.2f s)" % [what, m.strike])
		check(float(m.recover) >= 0.8, "%s leaves a heavy recovery to hit back in" % what)
		check(float(m.peak) < IronKing.HIT_AT - IronKing.HOLD_CREEP, "%s's wind-up tops out before the blow" % what)
		check(m.anim in ["bash", "smash", "great_chop", "great_spin", "dash"], "%s reuses a move the dwarf already has" % what)


func test_the_blow_lands_after_the_tell_and_the_marker() -> void:
	var b := IronKingBrain.new()
	for what: String in ["bash", "charge", "slam"]:
		var o := b.order(what, Vector3.ZERO, Vector3(0, 0, -3))
		check(IronKingBrain.hit_time(o) > IronKingBrain.tell(o), "%s lands after its warning" % what)
		check(IronKingBrain.length(o) > IronKingBrain.hit_time(o), "%s recovers after the blow" % what)


func test_three_phases_at_60_and_25_percent() -> void:
	check_eq(IronKingBrain.phase_for(1.0), IronKingBrain.Phase.GUARD, "full health: hammer and shield")
	check_eq(IronKingBrain.phase_for(0.6), IronKingBrain.Phase.BROKEN, "60%: the shield breaks")
	check_eq(IronKingBrain.phase_for(0.25), IronKingBrain.Phase.RAGE, "25%: ghost rage")
	var b := IronKingBrain.new()
	b.health = 0.55
	var o := b.think(0.1, Vector3.ZERO, Vector3(0, 0, -2))
	check_eq(o.get("what", ""), "phase", "dropping under 60% starts the phase change")
	check_eq(b.act, IronKingBrain.Act.CHANGE, "nothing else happens during it")
	check(b.think(0.5, Vector3.ZERO, Vector3(0, 0, -2)).is_empty(), "no attack during the shield break")


func test_rage_tells_are_shorter_but_never_too_short() -> void:
	var b := IronKingBrain.new()
	b.phase = IronKingBrain.Phase.RAGE
	for what: String in ["chop", "spin", "rush"]:
		var o := b.order(what, Vector3.ZERO, Vector3(0, 0, -2))
		var base := float(IronKingBrain.MOVES[what].windup) + float(IronKingBrain.MOVES[what].hold)
		check(IronKingBrain.tell(o) >= minf(base, IronKingBrain.MIN_TELL) - 0.001, "%s's rage tell is at least 0.5 s" % what)
		check(IronKingBrain.tell(o) <= base + 0.001, "%s is faster in rage" % what)
		check(o.rings, "%s leaves a ghost-fire ring in phase 3" % what)


func test_phase_one_takes_turns_and_phase_two_uses_the_axe() -> void:
	var b := IronKingBrain.new()
	var seen := []
	var me := Vector3.ZERO
	for i in 400:
		# stand where the next attack wants you (the charge needs a run-up)
		var want: Array = IronKingBrain.MOVES[b._next_name()].want
		var o := b.think(0.1, me, Vector3(0, 0, -(float(want[0]) + float(want[1])) * 0.5))
		if not o.is_empty() and not o.what in seen:
			seen.append(o.what)
	for what in IronKingBrain.GUARD_ORDER:
		check(what in seen, "phase 1 uses %s" % what)
	check(not "chop" in seen, "no greataxe in phase 1")
	b.health = 0.5
	seen.clear()
	for i in 400:
		var o := b.think(0.1, me, Vector3(0, 0, -2))
		if not o.is_empty() and not o.what in seen:
			seen.append(o.what)
	check("chop" in seen and "spin" in seen, "phase 2 chops and spins (%s)" % [seen])
	check(not "bash" in seen, "no shield after it broke")


func test_the_floor_shape_matches_who_gets_hit() -> void:
	var b := IronKingBrain.new()
	var o := b.order("chop", Vector3.ZERO, Vector3(0, 0, -3))  # facing -Z
	check_eq(IronKingBrain.covers(o, Vector3(0, 0, -3)), 1, "the chop hits you right in front")
	check_eq(IronKingBrain.covers(o, Vector3(2, 0, -3)), 0, "a step to the side and it misses")
	check_eq(IronKingBrain.covers(o, Vector3(0, 0, 3)), 0, "it never hits behind him")
	o = b.order("spin", Vector3.ZERO, Vector3(0, 0, -3))
	check_eq(IronKingBrain.covers(o, Vector3(0, 0, 2.5)), 1, "the spin hits all round")
	check_eq(IronKingBrain.covers(o, Vector3(0, 0, 4.0)), 0, "out of the ring it misses")
	o = b.order("slam", Vector3.ZERO, Vector3(0, 0, -3))
	check_eq(IronKingBrain.covers(o, Vector3(0, 0, -1.7)), 1, "the slam hits under the hammer")
	check_eq(IronKingBrain.covers(o, Vector3(0, 0, -6.5)), 2, "further out only the shockwave")
	o = b.order("charge", Vector3.ZERO, Vector3(0, 0, -6))
	check_eq(IronKingBrain.covers(o, Vector3(0, 0, -6)), 1, "the charge runs you down in its lane")
	check_eq(IronKingBrain.covers(o, Vector3(2, 0, -6)), 0, "roll out of the lane and it misses")
	var mk := IronKingBrain.marker(o)
	check_near(mk.at.z, -4.0, 0.01, "the lane is drawn where he runs (7 m run + 1 m past you)")
