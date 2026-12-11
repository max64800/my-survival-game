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
		"The Kingdom Door is sealed. Only the King's Key opens it. The last king went on an expedition and never came back. Find him: dungeon bosses carry pages of his journal, and bosses of stone and brick dungeons carry pieces of his seal."],
	["open_foundry", "Open Cinderhold Foundry",
		"The king's last page led to Cinderhold Foundry (it's marked on your map, M). The King's Seal opens its sealed front door."],
	["free_king", "Free the Iron King",
		"The lost king is the Iron King, cursed into a ghost in the Throne Hall. Beat him to lift the curse."],
	["walk_home", "Open the Kingdom Door",  # (id kept for old saves)
		"The Iron King dropped the King's Key. Take it home and open the Kingdom Door."],
	["done", "The Kingdom Door is open",
		"The curse is lifted. The Great Hall is yours, and the stairs lead deeper."],
]
## F1163 (owner, Dec 5: the card "explains too much", wants it "shorter and more mysterious"): the one line the big
## quest card shows when a step starts. The journal's Quest page keeps the longer what-to-do text above.
const CARD := {
	find_king = "The king went into the deep and never came back. The key to the Kingdom Door went with him.",
	open_foundry = "His last page points to Cinderhold Foundry. His seal opens its door.",
	free_king = "Something wears the king's crown in the Throne Hall.",
	walk_home = "The King's Key is yours. The Kingdom Door waits.",
	done = "The Kingdom Door is open.",
}


## The card's short line for the step with this title (`fallback` if it has none).
static func card_line(title: String, fallback: String) -> String:
	for s in STEPS:
		if s[1] == title:
			return CARD.get(s[0], fallback)
	return fallback


## F1130 (owner, Dec 3): the king's expedition pages (story: docs/design/zone1-quest.md "The story, round 2").
## Every dungeon boss (once per dungeon) leaves the next page in story order in its dungeon's recipe stand, beside the
## recipe (F1196, Dec 8; no stand: in its stone body). Take it and it opens as a scroll (ScrollReveal), then stays in
## the journal. Stone and brick dungeons' bosses also give a
## seal piece; the 3rd piece comes with LAST_PAGE, and reading it gives the King's Seal. id -> [title, two paragraphs]
const PAGES := {
	p1 = ["The Stone Sickness", "It began in the lowest halls. A smith stopped at his anvil, and by morning he was grey stone from beard to boots. Then a baker, then two children at their game. Now not a day passes without a new statue in my kingdom.\n\nMy scholars have no answer, and my healers have no cure. Whatever does this, it comes from below. So I will go below. Tomorrow I take my King's Guard into the deep roads, and I will not come back without the cause."],
	p2 = ["The Deep Roads", "The Kingdom Door rolled shut behind us this morning. My people stood on the stairs and watched us go, and no one said a word. Their faces will stay with me.\n\nThe deep roads are older than any song we sing. Our grandfathers' grandfathers dug them, then left them to the dark. Moss has eaten the old signposts. The way is long, but we know its direction: down."],
	p3 = ["The Empty Diggings", "We found the old diggings empty. Picks lay where they fell, and supper sat cold on the tables. And in every tunnel stood the miners, turned to stone in the middle of their work.\n\nSo the sickness is not new. It was here long before it reached our halls, maybe hundreds of years before. Whatever wakes it is deep, and old, and patient. We go on."],
	p4 = ["No Answers", "We have searched the tombs of the old lords and the vaults of the old merchants. We have read every carving on every wall. They tell of feasts and wars and great kings. Not one of them tells why a dwarf turns to stone.\n\nMy guards are tired, but none complain. Each night we sit by the fire and speak the names of the ones we left behind in stone. It keeps us walking. It keeps us dwarves."],
	p5 = ["The Cold Hand", "In a sunken hall the dead rose against us, with rusted blades and empty eyes. We fought our way out, back to back, by torchlight. A cold blade found my left hand in the last doorway.\n\nIt is only a small cut. But it does not bleed, and it does not close. It has not stopped aching since."],
	p6 = ["The Voice", "My left hand has gone grey and cold. It is not stone, like my people's. It is something worse, and it is spreading.\n\nAt night a voice speaks to me. It is low and kind, like my father's voice when I was small. It says my crown is heavy, and that I have carried it long enough. I have not answered it. Not yet."],
	p7 = ["Four Sent Home", "Today I chose four of my guard and sent them back to the Kingdom Door. They are to tell the halls what we have found, and bring help: healers, scholars, more axes. They are the bravest I have, and the fastest.\n\nThey did not want to leave me. I made it an order, and they obeyed, as dwarves always have. I watched them go until their lanterns were gone. May the stone be kind to them on the road home."],
	p8 = ["Green Eyes", "No help has come. Weeks have passed, maybe months. Down here it is hard to tell. Either the four never reached the door, or the halls had no help to send.\n\nToday the guards would not meet my eyes. I did not understand why, until I saw myself in the polished face of a shield. A pale green light burned where my eyes should be."],
	p9 = ["The Broken Seal", "I know now that I will not go home as I left. Something is growing in me, and soon it will wear my crown. I will not let it walk back to my people.\n\nSo I broke the Seal of Cinderhold in three, and gave each piece to a guardian of the old stone halls. Only one who is worthy can gather them all. What is sealed cannot be opened by the thing I am becoming."],
	p10 = ["Rest", "The voice is louder now, and I no longer pretend I cannot hear it. Go down to the foundry, it says. Sit upon your throne, and rest. Rest sounds very good to me.\n\nToday I tried to remember my wife's name, and it would not come. I remember the colour of her hair and the song she sang at the forge, but not her name. I am going down to Cinderhold while I still remember why."],
	last = ["The Last Page", "If you are reading this, then you have gathered my broken seal, and I am lost. I have locked myself in Cinderhold Foundry with what is left of my guard. Whatever sits on that throne now, it is no longer your king.\n\nTake the seal and open the door. Do not pity the thing you find there. The King's Key hangs at its belt: take it, open the Kingdom Door, and find what I could not. Why do our people turn to stone? Someone must find out."],
}
const PAGE_ORDER := ["p1", "p2", "p3", "p4", "p5", "p6", "p7", "p8", "p9", "p10"]
const PAGE_ITEM := "kings_page_"  ## + page id: the page waiting in the recipe stand (never goes in the bag)
const LAST_PAGE := "last"
const SEAL_PIECES := 3
const SEAL_ITEM := "kings_seal"
const KEY_ITEM := "kings_key"  ## F1319: the Iron King drops it; it opens the Kingdom Door
const KING_HOME := "cinderhold_foundry"


## Does this dungeon's boss give a seal piece? Stone (medium) and brick (big) dungeons, not wood ones or the king's own.
static func gives_piece(dungeon_id: String) -> bool:
	return dungeon_id != KING_HOME and DungeonList.get_dungeon(dungeon_id).get("size", "small") != "small"


## The next page in story order the group hasn't read or been given yet ("" when all 10 are out).
static func next_page(state: Dictionary) -> String:
	for id in PAGE_ORDER:
		if not id in pages(state) and not id in owed(state):
			return id
	return ""


## Pages handed out (lying in a boss's stone body or on the floor) that nobody has picked up yet.
static func owed(state: Dictionary) -> Array:
	return state.quest.get("owed", []) if started(state) else []


## Dungeons (DungeonList ids) the king's pages marked on the map.
static func marks(state: Dictionary) -> Array:
	return state.quest.get("marks", []) if started(state) else []


## "p3" from "kings_page_p3"; "" for any other item.
static func page_of_item(item_id: String) -> String:
	return item_id.trim_prefix(PAGE_ITEM) if item_id.begins_with(PAGE_ITEM) else ""


## Item data for Items: one rolled page per page id, and the King's Seal.
static func item_data() -> Dictionary:
	var out := {}
	for id in PAGES:
		out[PAGE_ITEM + id] = {name = "The King's Page", color = Color(0.86, 0.74, 0.5), short = "Pg", kind = "quest_page",
			icon_of = "kings_page", stack = 1}  # (F1358: its own torn-out diary page, not a recipe's look: make_kings_page_icon.py)
	return out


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
	return {step = 0, done = {}, pages = [], owed = [], beaten = [], pieces = 0, marks = []}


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
		elif a.get("parry", "any") == "none":  # F1190
			out.append("Its %s can't be parried: roll aside, or block it with a shield." % a.name)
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
