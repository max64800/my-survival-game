extends TestCase
## F594 Step 1: Valheim-style stun meter. Stun fill = weapon base damage × tier × combo mult × stun type factor.
## Counts hits-to-stun per weapon vs each monster at tier 1 (iron).


## Count sword (or any weapon) hits until the stun meter fills. Returns hit count (capped at 20).
func _hits_to_stun(weapon: String, heavy: bool, tier: int, stun_max: float) -> int:
	var meter := StunMeter.new(stun_max, 3.0)
	var combo_size: int = (Combat.WEAPONS[weapon].combo as Array).size()
	var hits := 0
	while not meter.is_stunned() and hits < 20:
		meter.add(Combat.stun_value(weapon, heavy, tier, hits % combo_size))
		hits += 1
	return hits if meter.is_stunned() else -1


# ------------------------------------------------------------------ lost_miner (skeleton, hp 110, stun 50)

func test_sword_stuns_skeleton_in_full_combo() -> void:
	var hits := _hits_to_stun("sword", false, 1, Monsters.info("lost_miner").stun)
	check_eq(hits, 3, "iron sword stuns the skeleton in exactly 3 light hits (one full combo)")


func test_mace_stuns_skeleton_before_finisher() -> void:
	var hits := _hits_to_stun("mace", false, 1, Monsters.info("lost_miner").stun)
	check_eq(hits, 3, "iron mace stuns the skeleton in 3 of 4 hits (~75% of combo, before the finisher)")


func test_spear_needs_more_hits_than_sword_on_skeleton() -> void:
	var spear := _hits_to_stun("spear", false, 1, Monsters.info("lost_miner").stun)
	var sword := _hits_to_stun("sword", false, 1, Monsters.info("lost_miner").stun)
	check(spear > sword, "pierce factor (0.8) means the spear needs more hits than the sword to stun")


# ------------------------------------------------------------------ rock_beetle (hp 100, stun 45)

func test_sword_stuns_beetle_in_full_combo() -> void:
	var hits := _hits_to_stun("sword", false, 1, Monsters.info("rock_beetle").stun)
	check_eq(hits, 3, "iron sword stuns the rock beetle in one full 3-hit combo")


func test_mace_stuns_beetle_fast() -> void:
	var hits := _hits_to_stun("mace", false, 1, Monsters.info("rock_beetle").stun)
	check(hits <= 3, "blunt weapon stuns the beetle in at most 3 hits (beetles are soft to blunt)")


# ------------------------------------------------------------------ cave_spider (hp 30, stun 13)

func test_sword_one_hit_stuns_spider() -> void:
	var hits := _hits_to_stun("sword", false, 1, Monsters.info("cave_spider").stun)
	check_eq(hits, 1, "one iron sword hit stuns the fragile cave spider")


func test_mace_one_hit_stuns_spider() -> void:
	var hits := _hits_to_stun("mace", false, 1, Monsters.info("cave_spider").stun)
	check_eq(hits, 1, "one iron mace hit stuns the cave spider")


# ------------------------------------------------------------------ stun meter thresholds

func test_normal_stun_max_is_about_45_pct_hp() -> void:
	for kind in ["rock_beetle", "cave_spider", "lost_miner"]:
		var d := Monsters.info(kind)
		var pct := float(d.stun) / float(d.hp)
		check(pct >= 0.40 and pct <= 0.50,
			"%s stun max is ~45%% of hp (got %.0f%%" % [kind, pct * 100])


func test_boss_stun_harder_than_normal() -> void:
	var normal_pct := float(Monsters.info("lost_miner").stun) / float(Monsters.info("lost_miner").hp)
	var boss_pct := float(Monsters.info("foreman").stun) / float(Monsters.info("foreman").hp)
	check(boss_pct > normal_pct * 1.5, "boss stun threshold is much higher % of HP than a normal enemy")


func test_blunt_factor_higher_than_slash_higher_than_pierce() -> void:
	check(Combat.STUN_FACTOR.blunt > Combat.STUN_FACTOR.slash, "blunt > slash stun factor")
	check(Combat.STUN_FACTOR.slash > Combat.STUN_FACTOR.pierce, "slash > pierce stun factor")


## F1084 (owner, Dec 2: "a mace + copper combo stuns them most of the time"): each stun makes the next one harder.
func test_each_stun_makes_the_next_harder() -> void:
	var meter := StunMeter.new(50.0, 3.0)
	meter.grow = Monster.STUN_GROW
	var needs := []
	for n in 4:
		var hits := 0
		while not meter.add(Combat.stun_value("mace", false, 0, hits % 4)) and hits < 40:
			hits += 1
		needs.append(hits + 1)
		meter.tick(3.1)
		meter.tick(Combat.STUN_IMMUNE_AFTER + 0.1)
	check(needs[1] > needs[0] and needs[2] > needs[1], "a copper mace needs more hits each time: %s" % [needs])
	check_near(meter.max_value, 50.0 * StunMeter.GROW_CAP, 0.01, "but it stops growing at %.2fx" % StunMeter.GROW_CAP)


## F1087 (owner, Dec 2) + F1219 (owner, Dec 8): a Bone Rot's shovel poisons with every hit that lands.
func test_bone_rots_poison_in_three_hits() -> void:
	var chop: Dictionary = Monsters.info("tunnel_rat").attacks[0]
	var a := Ailments.new()
	var got := []
	for i in 3:
		got.append(a.add("poison", float(chop.get("buildup", {}).get("poison", 0.0))))
	check_eq(got, ["poison", "poison", "poison"], "every hit poisons (F1219)")


## F1227 (owner, Dec 8: "his spin doesn't hurt me, I think I'm too short"): a tall creature's spin also reaches down
## to a dwarf's height; a dwarf-sized one's doesn't need to.
func test_tall_spins_reach_down_to_a_dwarf() -> void:
	var m := Monster.new()
	m.data = Monsters.info("halfhelm")
	check(MonsterManager.spin_reach_down(m) >= 0.9, "Halfhelm (2.35 m) swings low enough for a dwarf")
	m.data = Monsters.info("master_of_works")
	check(MonsterManager.spin_reach_down(m) >= 1.15, "the Master of the Works (2.6 m) swings low enough too (F1274)")
	m.data = Monsters.info("lost_miner")
	check(MonsterManager.spin_reach_down(m) < 0.3, "a Hollow Miner's spin stays where it is")
	m.free()
