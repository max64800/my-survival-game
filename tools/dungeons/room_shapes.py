# Which rooms of each dungeon have a shape (F1304, owner Dec 8: "all the rooms are square boxes"; owner's picks: round
# rooms, rounded-corner halls, half-round ends, round towers in corners; 2-4 rooms in every dungeon). The shapes are
# put on a finished plan by tools/dungeons/shapes.py apply(): a maker calls shape_plan() just before it writes its
# JSON, and for a JSON that its maker no longer rebuilds exactly (or must never rebuild: the Hammer Works),
#   python tools/dungeons/room_shapes.py <json name>     -> shapes that JSON in place (once: it refuses a shaped room)
# Each room: (name, its old box x0 z0 x1 z1 from DungeonMap, rounded corners, corner towers, round Conan floor).
# (Hald's Tomb shapes its rooms in make_hald.py itself.)
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import shapes  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
ALL = shapes.CORNERS
SPECS = {
	# Mossgate Hold: the Tombs a round hall, the Shrine's north end half round behind the rune shield, round towers
	# in the Pack Hall's east corners (either side of the way to the Loot Room), the Loot Room's corners rounded.
	"mossgate_hold": [
		("tombs", (6, 34, 18, 46), ALL, (), False),
		("shrine", (6, 16, 18, 26), ("nw", "ne"), (), False),
		("pack_hall", (56, 0, 72, 18), (), ("ne", "se"), False),
		("loot_room", (74, 4, 84, 16), ALL, (), False),
	],
	# Lampwick Drift: round towers in the Foreman's Office's east corners, the Old Shaft's north side rounded over the
	# plank walk (the Bat Gallery's cracked wall and crossing doors leave it square).
	"lampwick_drift": [
		("office", (38, 18, 48, 28), (), ("ne", "se"), False),
		("old_shaft", (26, 0, 36, 8), ("nw", "ne"), (), False),
	],
	# Old Pell's Diggings: the Last Dig a big round hall, Pell's hut's south end half round. (The Sorting room keeps its
	# corners: since the walk lines count every door, its sieves and scales find no free spot by the new walls.)
	"old_pells_diggings": [
		("dig", (36, 40, 54, 58), ALL, (), False),
		("pells_hut", (32, 44, 40, 52), ("sw", "se"), (), False, 0),
	],
	# Mossprop Workings (small rooms on stacked decks, so each names its floor): the Roost's north-west and the Store
	# Shed's south-east corners rounded (away from doors, traps and the cracked wall). The Prop Room keeps its square
	# corners (its tripwire runs across the room: a tower would push the work table onto it), the Climbers' Rest too
	# (a notch for the spear wall).
	"mossprop_workings": [
		("roost", (14, 12, 20, 18), ("nw",), (), False, 10),
		("store_shed", (24, 18, 30, 24), ("se",), (), False, 5),
	],
	# Quiet Graves (levels stack, so each names its floor): the First Ring a round hall, the Hunter's Barrow round
	# with a Conan triangle floor, round towers in the Keeper's Barrow's north corners, the King's Barrow round.
	"the_quiet_barrows": [
		("first_ring", (34, 30, 46, 42), ALL, (), False, 0),
		("hunter_barrow", (24, 20, 32, 28), ALL, (), True, 0),
		("keepers_barrow", (56, 4, 68, 16), (), ("nw", "ne"), False, -8),
		("kings_barrow", (14, 44, 28, 56), ALL, (), False, -16),
	],
	# Brass Vault: the Toll Hall a round hall, the Inner Door round with a Conan triangle floor, round towers in the
	# Weighing Hall's north corners (its west wall holds the tripwire), the Old Mint round.
	"brassgate_vault": [
		("toll_hall", (34, 40, 46, 52), ALL, (), False, 0),
		("inner_door", (24, 18, 32, 26), ALL, (), True, 0),   # (the Back Stair comes up its north door: shapes.py lays that doorstep inside)
		("weighing_hall", (34, 16, 46, 28), (), ("nw", "ne"), False, 0),
		("old_mint", (52, 28, 64, 40), ALL, (), False, -8),
	],
	# Shield Hall (the drill cellars lie under it, so each names its floor): the Mess Hall a round hall, round towers in
	# the Parade Ground's north corners, the Captain's Hall round, the Captain's Armoury round with a Conan floor.
	"hall_of_the_shieldbearers": [
		("mess_hall", (40, 26, 52, 38), ALL, (), False, 0),
		("parade_ground", (40, 40, 52, 52), (), ("nw", "ne"), False, 0),
		("captains_hall", (2, 52, 14, 66), ALL, (), False, 0),
		("captains_armoury", (16, 56, 24, 64), ALL, (), True, 0),
	],
	# Orrin's Watch (three levels, so each names its floor): the Robing Room round, the Acolytes' Sanctum round with a
	# Conan floor, round towers in the Rune Gallery's north corners, the Antechamber round.
	"vigil_of_orrin_stonejaw": [
		("robing_room", (54, 40, 62, 48), ALL, (), False, 0),
		("acolytes_sanctum", (4, 12, 12, 20), ALL, (), True, 8),
		("rune_gallery", (16, 36, 28, 48), (), ("nw", "ne"), False, 8),
		("antechamber", (24, 62, 32, 70), ALL, (), False, 16),
	],
	# Ember Deep (three levels, each names its floor; rooms with a barred window keep that wall square): round towers
	# in the Furnace Gallery's north corners, the Smelters' Rest's south end half round, the Hidden Smithy's and the
	# Anvil Shrine's east ends half round.
	"emberdeep_forge": [
		("furnace_gallery", (66, 34, 82, 46), (), ("nw", "ne"), False, -20),
		("smelters_rest", (4, 60, 12, 68), ("sw", "se"), (), False, -10),
		("hidden_smithy", (8, 74, 16, 82), ("ne", "se"), (), False, 0),
		("anvil_shrine", (56, 50, 64, 58), ("ne", "se"), (), False, -20),
	],
	# The Hammerfall Works (edit the JSON only: never rebuild it with make_hammerfall.py; each room names its floor):
	# a round Gearmaster's Loft up on the gear level, the Toolroom's and the Yard's far ends half round, round towers
	# in the Press Hall's north corners. (The Toolroom can't be fully round: its wall rack is wider than the curved walls.)
	"the_hammerfall_works": [
		("gearmasters_loft", (32, 10, 44, 22), ("nw", "ne", "se", "sw"), (), False, 10),
		("toolroom", (70, 72, 78, 80), ("nw", "ne"), (), False, 0),
		("yard", (52, 70, 68, 82), ("se", "sw"), (), False, 0),
		("press_hall", (52, 18, 68, 32), (), ("nw", "ne"), False, 0),
	],
}


def shapes_of(plan, name):
	"""Each spec: (room, its box, rounded corners, tower corners, Conan floor[, its floor height: two levels overlap])."""
	return [shapes.from_plan(plan, sp[0], sp[1], sp[2], towers=sp[3], conan=sp[4], floor=sp[5] if len(sp) > 5 else None)
		for sp in SPECS.get(name, [])]


def shape_plan(plan, name):
	"""Shapes the rooms SPECS lists for `name` (a JSON's name without .json) on `plan`. Returns what moved."""
	got = shapes_of(plan, name)
	moved = shapes.apply(plan, got) if got else []
	# F1339 (owner, Dec 11): then every wall-hung piece gets its back on the wall it hangs on (a shape moves some
	# walls in, not all, and some makers hung things a few cm off): tools/dungeons/hung_check.py.
	import hung_check
	return moved + [m for m, _d in hung_check.seat(plan)]


if __name__ == "__main__":
	name = sys.argv[1].removesuffix(".json")
	path = ROOT / "blueprints/dungeons" / (name + ".json")
	text = path.read_text(encoding="utf-8")
	plan = json.loads(text)
	styles = [{"indent": 0, "separators": (",", ":")}, {"indent": 1}]   # (the makers' two ways of writing: Mossprop's is indent 1)
	style = next((st for st in styles if json.dumps(plan, **st) == text), None)
	if style is None:
		sys.exit("%s does not write back the same: it was not written by json.dumps(indent=0 or 1)" % path.name)
	done = {s["room"] for s in plan.get("shapes", [])} & {s[0] for s in SPECS.get(name, [])}
	if done:
		sys.exit("%s: already shaped: %s" % (path.name, sorted(done)))
	moved = shape_plan(plan, name)
	path.write_text(json.dumps(plan, **style), encoding="utf-8", newline="\n")
	print("shaped %s: %s; moved to fit (%d): %s" % (path.name, [s[0] for s in SPECS[name]], len(moved), moved))
