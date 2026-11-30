extends TestCase
## The Iron King's fight brain (F981, owner Nov 29: "because he's big, I want his attacks to be telegraphed. And a
## little bit slower."). IronKingBrain runs on the host only and hands out move orders; everyone plays them the same.
## Owner's look at the 3D moves page (Nov 29): phases at 75% / 25% (hammer + shield, greataxe, sword + rage), each
## phase change a ghost vanish, red marks for blows you can't block, every blow judged by his real weapon.


func test_every_attack_is_telegraphed_and_slow() -> void:
	for what: String in IronKingBrain.MOVES:
		var m: Dictionary = IronKingBrain.MOVES[what]
		var tell := float(m.windup) + float(m.hold)
		var least := IronKingBrain.MIN_TELL if m.arms == "sword" else 0.9
		check(tell >= least, "%s warns at least %.1f s before it lands (%.2f)" % [what, least, tell])
		check(float(m.hold) >= 0.25, "%s holds its wind-up a moment (%.2f s)" % [what, m.hold])
		check(float(m.strike) >= 0.18, "%s's blow is slower than a dwarf's (%.2f s)" % [what, m.strike])
		check(float(m.recover) >= 0.8, "%s leaves a heavy recovery to hit back in" % what)
		check(float(m.peak) < IronKingBrain.hit_at(what) - IronKing.HOLD_CREEP, "%s's wind-up tops out before the blow" % what)
		check(m.anim in ["bash", "smash", "great_chop", "great_spin", "dash", "slash", "sword_dash"], "%s reuses a move the dwarf already has" % what)
		check(not (m.hurts as Array).is_empty(), "%s hurts with a real part of him (his weapon, shield or body)" % what)


func test_the_sword_is_quicker_than_the_shield_bash() -> void:
	var bash: Dictionary = IronKingBrain.MOVES.bash
	for what: String in ["slash", "lunge"]:
		var m: Dictionary = IronKingBrain.MOVES[what]
		check(float(m.windup) + float(m.hold) < float(bash.windup) + float(bash.hold), "%s warns quicker than the Shield Bash" % what)
		check(float(m.strike) >= 0.18, "%s is still slower than your dwarf's sword" % what)
	var b := IronKingBrain.new()
	b.phase = IronKingBrain.Phase.RAGE
	var o := b.order("slash", Vector3.ZERO, Vector3(0, 0, -2))
	check_eq(int(o.combo), 2, "the slashes come two in a row")
	check(IronKingBrain.length(o) > IronKingBrain.hit_time(o) + float(o.gap), "the second slash fits in before the rest")
	o = b.order("lunge", Vector3.ZERO, Vector3(0, 0, -4))
	check(float(o.run) > 1.0, "the lunge steps forward")


func test_the_blow_lands_after_the_tell_and_the_marker() -> void:
	var b := IronKingBrain.new()
	for what: String in ["bash", "charge", "slam"]:
		var o := b.order(what, Vector3.ZERO, Vector3(0, 0, -3))
		check(IronKingBrain.hit_time(o) > IronKingBrain.tell(o), "%s lands after its warning" % what)
		check(IronKingBrain.length(o) > IronKingBrain.hit_time(o), "%s recovers after the blow" % what)


func test_three_phases_at_75_and_25_percent() -> void:
	check_eq(IronKingBrain.phase_for(1.0), IronKingBrain.Phase.GUARD, "full health: hammer and shield")
	check_eq(IronKingBrain.phase_for(0.8), IronKingBrain.Phase.GUARD, "80%: still the hammer")
	check_eq(IronKingBrain.phase_for(0.75), IronKingBrain.Phase.AXE, "75%: the greataxe")
	check_eq(IronKingBrain.phase_for(0.25), IronKingBrain.Phase.RAGE, "25%: the sword and ghost rage")
	var b := IronKingBrain.new()
	b.health = 0.7
	var me := Vector3.ZERO
	var you := Vector3(0, 0, -2)
	var o := b.think(0.1, me, you)
	check_eq(o.get("what", ""), "phase", "dropping under 75% starts the phase change")
	check_eq(b.act, IronKingBrain.Act.CHANGE, "nothing else happens during it")
	check(b.think(0.5, me, you).is_empty(), "no attack while he is ghost bubbles")
	var to: Vector3 = o.to
	check_near(to.distance_to(you), IronKingBrain.CHANGE_FROM, 0.05, "he comes back %.0f m from you" % IronKingBrain.CHANGE_FROM)
	check(to.distance_to(me) > 2.0, "somewhere else, not where he melted")
	check(IronKingBrain.forward(o).dot((you - to).normalized()) > 0.99, "facing you when he comes back")


func test_rage_tells_are_never_too_short() -> void:
	var b := IronKingBrain.new()
	b.phase = IronKingBrain.Phase.RAGE
	for what: String in ["slash", "lunge", "rush"]:
		var o := b.order(what, Vector3.ZERO, Vector3(0, 0, -2))
		check(IronKingBrain.tell(o) >= IronKingBrain.MIN_TELL - 0.001, "%s's tell is at least 0.5 s" % what)
		check(o.rings, "%s leaves a ghost-fire ring in phase 3" % what)


func test_each_phase_uses_its_own_weapon() -> void:
	var b := IronKingBrain.new()
	var me := Vector3.ZERO
	for ph: int in [IronKingBrain.Phase.GUARD, IronKingBrain.Phase.AXE, IronKingBrain.Phase.RAGE]:
		b.health = [1.0, 0.5, 0.2][ph]
		var seen := []
		for i in 600:
			# stand where the next attack wants you (the charge needs a run-up)
			var want: Array = IronKingBrain.MOVES[b._next_name()].want
			var o := b.think(0.1, me, Vector3(0, 0, -(float(want[0]) + float(want[1])) * 0.5))
			if not o.is_empty() and o.what != "phase" and not o.what in seen:
				seen.append(o.what)
		for what: String in IronKingBrain.ORDERS[ph]:
			check(what in seen, "phase %d uses %s (%s)" % [ph + 1, what, seen])
		for what: String in seen:
			check(ph in IronKingBrain.MOVES[what].phase, "phase %d only uses its own moves (%s)" % [ph + 1, what])


func test_red_marks_only_for_blows_you_cant_block() -> void:
	var b := IronKingBrain.new()
	check(IronKingBrain.marker(b.order("charge", Vector3.ZERO, Vector3(0, 0, -6))).red, "the Shield Charge's lane is red")
	for what: String in ["bash", "slam"]:
		check(not IronKingBrain.marker(b.order(what, Vector3.ZERO, Vector3(0, 0, -2))).red, "%s can be blocked: not red" % what)
	var mk := IronKingBrain.marker(b.order("slam", Vector3.ZERO, Vector3(0, 0, -2)))
	check(not mk.has("wave"), "the Hammer Slam is a plain slam: one circle, no shockwave ring")


func test_the_floor_shapes_sit_in_front_of_him() -> void:
	var b := IronKingBrain.new()
	var o := b.order("charge", Vector3.ZERO, Vector3(0, 0, -6))
	var mk := IronKingBrain.marker(o)
	check(mk.at.z - mk.size.y * 0.5 < -6.5, "the Shield Charge's lane runs on past you")
	for what: String in ["chop", "slam", "lunge"]:
		b.phase = IronKingBrain.MOVES[what].phase[0]
		o = b.order(what, Vector3.ZERO, Vector3(0, 0, -3))  # you are straight down -Z
		check(IronKingBrain.marker(o).at.z < -0.5, "%s's warning is in front of him" % what)


## He aims where his weapon really lands (owner Nov 29: the real weapon hit box decides; `ironhits` measured
## the Greataxe Chop landing 0.9 m to his right): he turns so that spot, and its floor warning, is on you.
func test_he_aims_where_his_weapon_lands() -> void:
	var b := IronKingBrain.new()
	b.phase = IronKingBrain.Phase.AXE
	var you := Vector3(0, 0, -2.4)
	var o := b.order("chop", Vector3.ZERO, you)
	var l: Vector2 = IronKingBrain.MOVES.chop.lands
	var fwd := IronKingBrain.forward(o)
	var spot := fwd * l.y + fwd.cross(Vector3.UP) * l.x
	check(spot.distance_to(you) < 0.2, "the axe lands on you, not beside you (%.2f m off)" % spot.distance_to(you))
	check(float(o.yaw) > 0.1, "so he faces a little to your left")
	var mk := IronKingBrain.marker(o)
	check(absf(mk.at.x) < 0.1, "the lane is drawn straight at you")
	b.phase = IronKingBrain.Phase.RAGE
	o = b.order("lunge", Vector3.ZERO, Vector3(0, 0, -4.5))
	check_near(float(o.run) + float(IronKingBrain.MOVES.lunge.lands.y), 4.5, 0.05, "the lunge steps just far enough to reach you")
	check(IronKingBrain.hit_at("lunge") < 0.3, "Sword_Dash's stab comes early in its clip")
	# (robots Nov 30: from 2 m his old 0.8 m step took him past the blade's reach, and on a bump he stabbed over you)
	o = b.order("lunge", Vector3(0, 0.4, 0), Vector3(0, 0, -2.0))
	check(float(o.run) <= 0.5, "close by, the lunge takes only a short step")
	check_near(float(o.floor_y), 0.0, 0.01, "the stab aims from your feet, not from his")


## The real weapon decides (owner, Nov 29: "every blow must use the real weapon hitbox"): a box touching a hurt
## bubble counts, one beside it doesn't.
func test_a_hit_box_only_counts_where_it_touches() -> void:
	var hs := HitShapes.new()
	tree.root.add_child(hs)
	var box := hs._new_part("weapon", false)
	box.kind = HitShapes.BOX
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.4, 0.4, 0.4)
	box.shape.shape = bs
	box.area.global_transform = Transform3D(Basis(), Vector3(0, 1, 0))
	var body := hs._new_part("body", true)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.6
	body.shape.shape = cap
	body.area.global_transform = Transform3D(Basis(), Vector3(0.45, 1, 0))
	check(HitShapes.touch(box, body), "the box touches the body beside it")
	body.area.global_transform = Transform3D(Basis(), Vector3(0.6, 1, 0))
	check(not HitShapes.touch(box, body), "10 cm away it misses")
	body.area.global_transform = Transform3D(Basis(), Vector3(0, 1.9, 0))
	check(HitShapes.touch(box, body), "the capsule's round end reaches down to the box")
	hs.free()
