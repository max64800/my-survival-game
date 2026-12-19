class_name WorldRules
## Shared game rules and the generation choices fixed when a world is created.

const OPTIONS := [
	["light_fuel", "Lantern and torch fuel", ["Crystal refills", "Unlimited"], [true, false]],
	["full_rebuild_cost", "Ruin rebuild cost", ["Reduced", "Full material cost"], [false, true]],
	["difficulty", "Enemy difficulty", ["Easy", "Normal", "Hard"], [0, 1, 2]],
	["keep_items", "Items on death", ["Drop for recovery", "Keep carried items"], [false, true]],
	["gathering", "Gathering yield", ["1×", "2×", "3×", "5×", "10×"], [1, 2, 3, 5, 10]],
	["xp", "XP gain", ["1×", "2×", "3×", "5×", "10×"], [1, 2, 3, 5, 10]],
	["relaxed_stamina", "Stamina use", ["Normal", "Relaxed"], [false, true]],
]
const GENERATION := [
	["deposits", "Resource deposits", ["Sparse", "Normal", "Rich"], [0, 1, 2]],
	["terrain", "Terrain slopes", ["Flatter", "Normal", "Steeper"], [0, 1, 2]],
]
const DEFAULTS := {
	light_fuel = true, full_rebuild_cost = false, difficulty = 1, keep_items = false,
	gathering = 1, xp = 1, relaxed_stamina = false, deposits = 1, terrain = 1,
}
const ENEMY_SCALE := [0.8, 1.0, 1.25]


static func read(data: Dictionary) -> Dictionary:
	var rules := DEFAULTS.duplicate()
	for option in OPTIONS + GENERATION:
		var key: String = option[0]
		var value: Variant = data.get(key, DEFAULTS[key])
		if typeof(value) == typeof(DEFAULTS[key]) and option[3].has(value):
			rules[key] = value
	return rules


static func from_snapshot(snap: Dictionary) -> Dictionary:
	return read(snap.get("rules", {}))


static func plan_key(seed: int, layout: int, rules: Dictionary) -> String:
	var key := "%d:%d" % [seed, layout]
	var deposits := int(rules.get("deposits", 1))
	var terrain := int(rules.get("terrain", 1))
	return key if deposits == 1 and terrain == 1 else "%s:%d:%d" % [key, deposits, terrain]
