class_name Quest
## F1128 (owner, Dec 2): zone 1's quest, "The Lost King" (docs/design/zone1-quest.md). One quest per world, shared by
## the whole group (co-op), kept in GameAuthority.world_state.quest (saved with the world, sent to friends who join):
##   {step = index into STEPS, done = {step id: play seconds when done}, pages = [expedition page ids found]}
## The host moves it on (GameAuthority.quest_start / quest_reach / quest_add_page); everyone's journal (J) shows it,
## and each new step comes up as the big title card (Compass.show_title).
## Later steps hook in as they are built: F1129 the Kingdom Door starts it, F1130 the expedition pages and the King's
## Seal, F1131 the Iron King's ending. Until the door is built the quest starts a few seconds into a real game.

const NAME := "The Lost King"
## [id, title, what to do now]
const STEPS := [
	["find_king", "Find the lost king",
		"The Kingdom Door is sealed. Only the King's Key opens it. The last king went on an expedition and never came back. Find him: dungeon bosses may carry pages of his journal."],
	["open_foundry", "Open Cinderhold Foundry",
		"The king's last page led to Cinderhold Foundry. The King's Seal opens its sealed front door."],
	["free_king", "Free the Iron King",
		"The lost king is the Iron King, cursed into a ghost in the Throne Hall. Beat him to lift the curse."],
	["walk_home", "Bring the king home",
		"The king's calm ghost gave you the King's Key. Walk with him to the Kingdom Door."],
	["done", "The Kingdom Door is open",
		"The king is home. The Great Hall is yours, and the stairs lead deeper."],
]
## The king's expedition pages (F1130 fills these in: which bosses, the words). id -> [title, text]
const PAGES := {}


static func index_of(step_id: String) -> int:
	for i in STEPS.size():
		if STEPS[i][0] == step_id:
			return i
	return -1


static func started(state: Dictionary) -> bool:
	return state.has("quest")


## The step you are on now (its index), or -1 before the quest starts.
static func step(state: Dictionary) -> int:
	return int(state.quest.get("step", 0)) if started(state) else -1


static func step_id(state: Dictionary) -> String:
	var i := step(state)
	return STEPS[i][0] if i >= 0 else ""


static func pages(state: Dictionary) -> Array:
	return state.quest.get("pages", []) if started(state) else []


## The quest as it starts.
static func fresh() -> Dictionary:
	return {step = 0, done = {}, pages = []}


# ---------------------------------------------------------------- the Creatures page

## Hand-written tips for creatures whose data doesn't say the main thing. kind -> line
const TIPS := {
	"rock_snail": "Slow and harmless until you hit it. Its shell is hard: a hammer or a mace cracks it best.",
	"cave_bat": "Flies in fast and bites. Swing as it dives at you.",
}
const WEAPON_WORDS := {slash = "swords and axes", blunt = "hammers and maces", pierce = "spears and crossbow bolts"}
const ILL_WORDS := {poison = "poisons you", burn = "sets you on fire", chill = "freezes you"}


## What a creature does and how to beat it, made from its own numbers (Monsters.LIST) plus TIPS. Each line short.
static func creature_lines(kind: String) -> Array[String]:
	var d: Dictionary = Monsters.LIST.get(kind, {})
	var out: Array[String] = []
	if d.is_empty():
		return out
	var names := PackedStringArray()
	for a in d.get("attacks", []):
		if not names.has(a.name):
			names.append(a.name)
	if not names.is_empty():
		out.append("Attacks: %s." % ", ".join(names))
	if TIPS.has(kind):
		out.append(TIPS[kind])
	var best := ""
	var worst := ""
	for t in WEAPON_WORDS:
		var m := float(d.get(t, 1.0))
		if m > 1.0 and (best == "" or m > float(d.get(best, 1.0))):
			best = t
		if m < 1.0 and (worst == "" or m < float(d.get(worst, 1.0))):
			worst = t
	if best != "":
		out.append("Hurt most by %s." % WEAPON_WORDS[best])
	if worst != "":
		out.append("%s do less." % WEAPON_WORDS[worst].capitalize())
	for a in d.get("attacks", []):
		if a.get("parry", "any") == "shield":
			out.append("Its %s can only be stopped with a shield: block it or step aside." % a.name)
		for ill in ILL_WORDS:
			if a.get("buildup", {}).has(ill):
				out.append("Its %s %s." % [a.name, ILL_WORDS[ill]])
	if d.has("bolt"):
		out.append("It shoots from far away: get close, or hide behind rock.")
	if d.get("front_shield", false) or d.has("shield_stops"):
		out.append("It holds a shield in front: hit it from the side or behind.")
	if float(d.get("soft_back", 0.0)) > 1.0:
		out.append("Its back is soft: hit it from behind.")
	if d.get("boss", false):
		out.append("A boss: learn its warning sounds, then parry or dodge.")
	return out
