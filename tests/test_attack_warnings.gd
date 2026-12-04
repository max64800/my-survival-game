extends TestCase
## F743: every enemy attack warns you first. The warning (tell) plus the swing must last at least about a third of a
## second (Dark Souls 3 analysis), heavy hits longer. One rule for every creature and boss.


## Every attack of every creature, combo follow-ups included: [[creature, attack name, attack, first blow?], ...].
static func every_attack() -> Array:
	var out: Array = []
	for kind: String in Monsters.LIST:
		for a: Dictionary in Monsters.LIST[kind].get("attacks", []):
			var step: Dictionary = a
			var name: String = a.name
			var first := true
			while true:
				out.append([kind, name, step, first])
				first = false
				if not step.has("follow"):
					break
				step = step.follow
				name += " > " + String(step.get("anim", "follow"))
	return out


func test_every_attack_warns_long_enough() -> void:
	var all := every_attack()
	check(all.size() > 50, "found the attacks (%d)" % all.size())
	for e: Array in all:
		var atk: Dictionary = e[2]
		if not atk.has("tell"):
			continue  # (a follow-up that keeps its first swing's tell)
		var least: float = Monsters.MIN_TELL if e[3] else Monsters.FOLLOW_TELL
		check(float(atk.tell) >= least, "%s: %s warns %.2f s (at least %.2f)" % [e[0], e[1], float(atk.tell), least])


func test_heavy_hits_warn_longer() -> void:
	for e: Array in every_attack():
		var atk: Dictionary = e[2]
		if atk.has("tell") and float(atk.get("damage", 0.0)) >= Monsters.HEAVY_HIT:
			check(float(atk.tell) >= Monsters.HEAVY_TELL, "%s: %s hits for %d but warns only %.2f s (heavy hits: at least %.2f)" % [
				e[0], e[1], int(atk.damage), float(atk.tell), Monsters.HEAVY_TELL])


func test_attacks_worked_out_in_play_warn_long_enough() -> void:
	# The bat's dive: its warning lasts until it reaches you; the shortest dive (from DIVE_MIN away, flying its fastest)
	# must still warn long enough.
	var bat: Dictionary = Monsters.LIST.cave_bat
	var dive_speed := float(bat.run) * Monster.DIVE_SPEED
	var glide := minf(Monster.DIVE_WIND * float(bat.walk), Monster.DIVE_MIN * 0.5)
	var shortest := Monster.DIVE_WIND + (Monster.DIVE_MIN - glide) / dive_speed
	check(shortest >= Monsters.MIN_TELL, "the bat's shortest dive warns %.2f s" % shortest)
	# The spider's ambush: it hisses, falls, then bites (the bite itself is quick: you dodge while it falls).
	check(Monster.HISS_TIME + Monster.DROP_BITE_TELL >= Monsters.MIN_TELL, "the spider's drop hisses long enough first")
	# The Iron King's own floor.
	check(IronKingBrain.MIN_TELL >= Monsters.MIN_TELL, "the Iron King never warns less than the rule")
	for what: String in IronKingBrain.MOVES:
		var mv: Dictionary = IronKingBrain.MOVES[what]
		if mv.has("combo"):
			check(float(mv.gap) + float(mv.strike) >= Monsters.FOLLOW_TELL, "the Iron King's %s: each later blow warns long enough" % what)
