# Cinderhold Foundry (dungeon map 12, zone 1's last): every brick piece, stair, trap, chest and guard, laid out on the
# dungeon's rooms (read from src/world/dungeon_map.gd's CINDERHOLD, so the rock and the pieces always match).
#   python tools/dungeons/make_cinderhold.py   -> blueprints/dungeons/cinderhold_foundry.json (the game builds from it)
# Positions are the dungeon's own metres (x right, z toward the cave, y up), like DungeonMap. The plan:
# docs/design/zone1-dungeons/2026-11-30-cinderhold-decisions.md (owner, Nov 30, F988: the Iron King's foundry, the
# grand finale). Three levels: the docks at 0, the crucible floor at CRUCIBLE = +10 (up the Ash Stair, over the chasm),
# the crown floor at CROWN = +20 (up the lift). The front door is sealed (an empty socket); the Crucible Captain holds
# the Foundry Key, the Watch Captain the Crown Key; both open the throne door; the treasury's portcullis lifts when the
# Iron King falls; the Ash Slide runs from the treasury down to the ledge over the front hall (the way out).
# Step 1 of the decisions file: rooms, stairs, lift, slide, monsters, the old traps. Step 2: the three star traps (the
# swinging crucibles on the First Bridge, the iron lids on the casting moulds, the dropping chain bridge; models:
# tools/asset_forge/builds/dungeon_cinderhold_traps.py). (The King, the captains' looks and the foundry's look: 3-5.)
import json, random, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = (ROOT / "src/world/dungeon_map.gd").read_text(encoding="utf-8").split("const CINDERHOLD")[1].split("\n}\n")[0]
CR, CW = 10.0, 20.0  # DungeonMap.CRUCIBLE, DungeonMap.CROWN
SPACES = []
for m in re.findall(r'\["(\w+)",([^\]]*)\]', SRC):
	if '"' in m[1]:
		continue  # (a list of names, not a space)
	SPACES.append([m[0]] + [float(eval(v.split("#")[0], {"CRUCIBLE": CR, "CROWN": CW})) for v in m[1].split(",")])
SP = {s[0]: s for s in SPACES}
MOUTH_X, MOUTH_Z = 60.0, 112.0
CAVE_Z = MOUTH_Z + 4.0  # the round door at the end of the way in (DungeonMap.FACE)
GAP = 0.5               # DungeonMap.GAP: the rock stands this far behind the wall lines
rng = random.Random(12021)

NOT_ROOMS = {"chasm", "casting_moulds", "gantry_pit"}   # spaces that are no floor cells of their own (you fall into them)
GROUP = {}
for n in ("ash_door", "ash_a", "ash_b", "ash_c", "ash_d", "ash_e", "ash_niche_w", "ash_niche_e"):
	GROUP[n] = "ash_stair"
for n in ("slide_top", "slide_a", "slide_b", "slide_c", "slide_d", "slide_e", "slide_f", "slide_g", "slide_run", "exit_ledge"):
	GROUP[n] = "slide"
NATURAL = {"ash_stair", "slide"}   # rock overhead (no brick ceiling)
# The stairs: cell (x, z, level) -> (its bottom, rot). A straight stair piece climbs 2 m over its 2 m cell, from its
# front (+z at rot 0, +x at rot 1, -z at rot 2, -x at rot 3) to its back.
STAIRS = {}
for x in (94, 96):   # the Ash Stair: up north from the Ash Door (z 68) to the chasm ledge (z 58)
	for i, z in enumerate((66, 64, 62, 60, 58)):
		STAIRS[(x, z, 1)] = (2.0 * i, 0)
for z in (94, 96):   # the Ash Slide: down west from the slide's top (x 98, the crown floor) to its run (x 84, at 6)
	for i, x in enumerate((96, 94, 92, 90, 88, 86, 84)):
		STAIRS[(x, z, 1)] = (CW - 2.0 - 2.0 * i, 3)
# Junctions between rooms of different levels (the stairs' tops): open like any other doorway.
CROSS = {("ash_stair", "chasm_ledge"), ("slide", "slide_door")}
NO_PIECES = {(110, 74, 1), (110, 76, 1), (112, 74, 1), (112, 76, 1)}   # the Slag Nook: bare rock behind the hidden boulder
DARK = {"entry", "dock_door", "sort_door", "crib_door", "weigh_door", "slag_door", "slag_nook", "ash_stair", "pattern_door",
	"pattern_vault", "west_door", "rest_door", "crucible_door", "lift_door", "lift_shaft", "lift_top", "gantry_alcove",
	"bellows_door", "coal_door", "watch_door", "shrine_door", "throne_door", "treasury_gate", "slide_door", "slide",
	"first_bridge", "chain_bridge"}
DOOR_SCALE = 1.5   # the round doorway at 1.5x: a hole about 2 m wide and 2.6 m high
WORN = 0.125       # step 5 (owner): proud, mostly whole brick, about 1 wall in 8 worn

# The chasm (x 30-90, z 40-52, 20 m under the crown floor): natural rock, open. The two bridges cross it (no side
# walls, no ceilings); the rooms on its edges have railings there instead of walls (x < 90: over the chasm).
PIT = SP["chasm"]
BRIDGES = {"first_bridge", "chain_bridge"}
RAIL_SIDES = {("chasm_ledge", "n"), ("far_landing", "s"), ("upper_gantry", "s")}
# The lift: the shaft (level 3) is open up into the lift's top (level 5): no ceiling over the shaft, no floor at the
# top (the platform is the floor), and the shaft's walls go up to the crown floor.
LIFT_SHAFT_H = 10


def level(name):
	g = GROUP.get(name, name)
	if g in ("ash_stair", "slide"):
		return 1   # (their tops reach the levels above)
	return cell_floor_level(SP[name][5])


def cell_floor_level(fy):
	return 5 if fy > 15.0 else 3 if fy > 5.0 else 1


def space_of(x, z, lvl):
	for s in SPACES:
		if s[0] not in NOT_ROOMS and level(s[0]) == lvl and s[1] <= x < s[3] and s[2] <= z < s[4]:
			return s
	return None


def height(g):
	"""How high the room's brick goes (its ceiling): 3 m, or its height down to whole 2 m (4, 6, 8, 12 m)."""
	if g == "lift_shaft":
		return LIFT_SHAFT_H
	h = SP[g][6] if g in SP else 3.5
	return 3 if h < 4 else int(h) // 2 * 2


pieces, props, creatures, chests, lights = [], [], [], [], []

# F1295 / F1296 / F1292 (owner, Dec 8: "the arenas should be better than a square box"; F1304's helper,
# tools/dungeons/shapes.py): the two Captains' halls and the Iron King's hall get all four corners rounded (30 + 60 deg
# walls), the Cinder Gate its west end. Every doorway stays on a flat side.
sys.path.insert(0, str(Path(__file__).resolve().parent))
import shapes  # noqa: E402
SHAPES = [shapes.Shape(r, SP[r][1:5], c, SP[r][5], height(r), level(r)) for r, c in (
	("crucible_hall", shapes.CORNERS), ("captains_watch", shapes.CORNERS), ("throne_hall", shapes.CORNERS),
	("cinder_gate", ("nw", "sw")))]
SHAPE_OF = {s.room: s for s in SHAPES}
SHAPE_RNG = random.Random(1295)   # (their walls' own dice: the rest of the foundry stays as it was)
DOORWAYS = []   # (x, z, level) of every doorway, for the decor and junk checks


def r3(v):
	return [round(float(c), 3) for c in v]


def piece(pid, x, y, z, rot, scale=1.0, mat="clay_brick"):
	pieces.append({"id": pid, "mat": mat, "pos": r3((x, y, z)), "rot": rot, **({"scale": scale} if scale != 1.0 else {})})


def prop(model, x, y, z, yaw=0.0, scale=1.0, role="decor", label="", tilt=0.0, **extra):
	props.append({"model": model, "pos": r3((x, y, z)), "yaw": round(yaw, 1), "scale": scale, "role": role, "label": label,
		**({"tilt": tilt} if tilt else {}), **extra})


# (The captains and the Iron King wear the Forge Foreman's body for now: their own looks are steps 3 and 4. The King's
# Guards are dressed by the game itself, KingsGuard.)
CREATURE_MODEL = {"lost_miner": "creatures/lost_miner_frost.glb", "tunnel_rat": "creatures/tunnel_rat_soot.glb",
	"slag_thrower": "creatures/lost_miner_rime.glb", "rune_caller": "creatures/lost_miner_ghost.glb",
	"kings_captain_1": "creatures/foreman.glb", "kings_captain_2": "creatures/foreman.glb",
	"iron_king": "creatures/foreman.glb",
	# F1305 (owner, Dec 10): the new enemies take every King's Guard's place (the Chain Warden is dressed by the game).
	"soot_moth": "monsters/soot_moth_v0.glb", "forge_golem": "monsters/forge_golem_v0.glb", "chain_warden": "creatures/foreman.glb"}
for n in (1, 2, 3, 4):
	CREATURE_MODEL["kings_guard_%d" % n] = "creatures/foreman.glb"


def creature(kind, x, z, yaw=0.0, floor=0.0, wake=None, up=0.25):
	creatures.append({"kind": kind, "model": CREATURE_MODEL[kind], "pos": r3((x, floor + up, z)), "yaw": yaw, "scale": 1.0,
		"floor": floor, **({"wake": wake} if wake else {})})


def chest(kind, x, z, yaw, label, sure=False, loot="random", y=0.25):
	"""A chest (the game makes it a real chest with loot: DungeonBuild.LOOT[loot]). Not `sure`: there in about 2 of 3 worlds."""
	chests.append({"kind": kind, "pos": r3((x, y, z)), "yaw": yaw, "label": label, "always": sure, "loot": loot})


# --- 1. The cells (x, z, level): brick floors, brick ceilings, the stairs. ---
cells, cell_floor = {}, {}
for s in SPACES:
	if s[0] in NOT_ROOMS:
		continue
	for x in range(int(s[1]), int(s[3]), 2):
		for z in range(int(s[2]), int(s[4]), 2):
			key = (x, z, level(s[0]))
			if key not in cells:
				cells[key] = GROUP.get(s[0], s[0])
				cell_floor[key] = s[5]
for z in range(int(MOUTH_Z), int(CAVE_Z), 2):  # the way in runs on through the rock to the round door
	for x in (MOUTH_X - 2, MOUTH_X):
		cells[(int(x), z, 1)] = "entry"
		cell_floor[(int(x), z, 1)] = 0.0


def top_at(key):
	"""A cell's floor height where you step off it (a stair's: its top)."""
	return cell_floor[key] + (2.0 if key in STAIRS else 0.0)


# The Weighmaster's loose stone hides a buried chest.
SPECIAL_FLOOR = {(78, 68, 1): "floor_loose_flagstone"}
# The casting moulds: open pits in the Casting Floor (2 m deep), but for the walkway across (z 30-32) and the edge
# round them. The lift's top: open (the platform).
MOULDS = SP["casting_moulds"]
WALK_Z = 30
OPEN = {(x, z, 3) for x in range(int(MOULDS[1]), int(MOULDS[3]), 2) for z in range(int(MOULDS[2]), int(MOULDS[4]), 2)
	if z != WALK_Z}
OPEN |= {k for k, g in cells.items() if g == "lift_top"}
# The Chain Bridge's dropping section (x 84-88, z 44-48): the trap's own deck lies there instead of brick.
DROP_DECK = {(x, z, 5) for x in (84, 86) for z in (44, 46)}
OPEN |= DROP_DECK
# The Gantry Pit (owner, Dec 4: "add a 3 m drop"): the middle of the Upper Gantry (x 88-96, z 32-38) sunk 3 m. A
# walkway runs round it; four push walls in the walkway's rock walls shove you in (it hurts, never kills), and a ladder
# on the pit's west wall climbs back out.
GPIT = SP["gantry_pit"]
GPIT_CELLS = {(x, z, 5) for x in range(int(GPIT[1]), int(GPIT[3]), 2) for z in range(int(GPIT[2]), int(GPIT[4]), 2)}
OPEN |= GPIT_CELLS
# The Ash Stair's slag drums (F1283, owner Dec 8: instead of the steps that folded into a slide): every 10 s a long
# slag drum drops out of the dark over the stair's top, thuds onto its top edge and rolls down the whole stair, faster
# and faster, and smashes in the Ash Door at its foot (Smelter Row stays safe). It fills the stair's width: hide in a side niche halfway up, or jump it.
DRUM_X, DRUM_R = 96.0, 0.435   # (DRUM_R: dungeon_cinderhold_traps.py trap_slag_barrel, its hoops' radius)
prop("dungeon/trap_slag_barrel.glb", DRUM_X, 15.2, 57.3, 180.0, role="trap", label="Slag drums roll down (hide in a niche)",
	path=[[DRUM_X, 15.2, 57.3], [DRUM_X, 10.25, 57.3], [DRUM_X, 10.35, 57.9], [DRUM_X, 0.35, 67.9], [DRUM_X, 0.25, 69.0]],
	roll=DRUM_R, period=10.0)
for x, z, yaw in ((92.6, 63.0, 90.0), (99.4, 63.0, 270.0)):   # (a broken drum in each niche: the clue what they're for)
	prop("dungeon/junk_slag.glb", x, 4.75, z, yaw, scale=0.6)
# (room, side, wall line, along): the push walls' spots. North: either side of the Bellows Door; east: by the lift;
# south: across from the ladder.
PUSH = {("upper_gantry", "n", 30, 89.0), ("upper_gantry", "n", 30, 95.0), ("upper_gantry", "e", 98, 37.0),
	("upper_gantry", "s", 40, 93.0)}
NO_CEILING_CELLS = {k for k, g in cells.items() if g == "lift_shaft" or g in BRIDGES}
for key, g in cells.items():
	x, z, lvl = key
	cx, cz, fy = x + 1.0, z + 1.0, cell_floor[key]
	if key in NO_PIECES:
		piece("floor", cx, fy, cz, 0)   # (F1282: a brick floor under the hidden spike holes; rock walls, no ceiling)
		continue
	if key in STAIRS:
		bottom, rot = STAIRS[key]
		piece("stairs", cx, bottom, cz, rot)
	elif key in OPEN:
		pass
	elif key in SPECIAL_FLOOR:
		prop("dungeon/%s.glb" % SPECIAL_FLOOR[key], cx, fy, cz, 0.0, role="secret", label="Loose stone")
	else:
		piece("floor", cx, fy, cz, 0)
	if g in NATURAL or g == "entry" or key in NO_CEILING_CELLS:
		continue
	piece("floor", cx, fy + float(height(g)), cz, 0)

# --- 2. Walls round every room (rock behind them), railings on the chasm's edges, doorways where two spaces meet. ---
DIRS = [((-2, 0), "w"), ((2, 0), "e"), ((0, -2), "n"), ((0, 2), "s")]
INWARD_YAW = {"w": 90.0, "e": 270.0, "n": 0.0, "s": 180.0}  # a wall model's front (+z) turned to face into the room
junctions = {}
rock_edges = []
rail_edges = []
for (x, z, lvl), g in cells.items():
	if (x, z, lvl) in NO_PIECES:
		continue
	for (dx, dz), side in DIRS:
		if g in BRIDGES and side in "we":
			continue   # (a bridge over the chasm: open both sides)
		nkey = (x + dx, z + dz, lvl)
		other = cells.get(nkey)
		if other is None:   # a stair's top meets a room of another level
			for l2 in (1, 3, 5):
				k2 = (x + dx, z + dz, l2)
				if l2 != lvl and k2 in cells and ((g, cells[k2]) in CROSS or (cells[k2], g) in CROSS):
					nkey, other = k2, cells[k2]
		if side in "we":
			line, along, rot = (x if side == "w" else x + 2), z + 1.0, 1
		else:
			line, along, rot = (z if side == "n" else z + 2), x + 1.0, 0
		if other == g:
			continue
		if other is None:
			if g == "entry" and side == "s":
				continue  # the cave
			if (g, side) in RAIL_SIDES and x < PIT[3]:
				rail_edges.append((g, side, line, along, rot, (x, z, lvl)))
			else:
				rock_edges.append((g, side, line, along, rot, (x, z, lvl)))
		elif nkey not in NO_PIECES:
			key = (min(g, other), max(g, other), side in "we", line, min(lvl, nkey[2]))
			j = junctions.setdefault(key, {"spots": set(), "y": -99.0, "low": 99.0, "top": -99.0, "lvls": set()})
			j["spots"].add(along)
			j["lvls"] |= {lvl, nkey[2]}
			j["y"] = max(j["y"], top_at((x, z, lvl)), top_at(nkey))
			j["low"] = min(j["low"], cell_floor[(x, z, lvl)], cell_floor[nkey])
			j["top"] = max(j["top"], cell_floor[(x, z, lvl)] + height(g), cell_floor[nkey] + height(other))


def wall_pos(rot, line, along):
	return (line, along) if rot == 1 else (along, line)


def wall_piece(x, y, z, rot):
	"""One 2 m wall piece: sooty brick, now and then cracked and worn."""
	piece("ruin_wall_worn" if rng.random() < WORN else "wall", x, y, z, rot)


torch_every = {}
for g, side, line, along, rot, key in rock_edges:
	x, z = wall_pos(rot, line, along)
	yaw = INWARD_YAW[side]
	fy = cell_floor[key]
	h = height(g)
	if key in STAIRS:
		h = min(6, int(SP[space_of(key[0], key[1], key[2])[0]][6] // 2 * 2))
	rows = h // 2
	gone = g in SHAPE_OF and SHAPE_OF[g].replaces(side, line, along)   # (its shape's walls stand there instead)
	for r in range(rows):
		if gone:
			rng.random()   # (the dice still roll: every other wall keeps its look)
		elif r == 0 and (g, side, line, along) in PUSH:
			prop("dungeon/trap_push_wall_brick.glb", x, fy, z, yaw, role="trap",
				label="Push wall (it shoves you into the pit)" if along == 89.0 else "")
		else:
			wall_piece(x, fy + 2.0 * r, z, rot)
	if h % 2 and not gone:
		piece("half_wall", x, fy + 2.0 * rows, z, rot)
	# A lamp on about every eighth wall of a lit room (the dark places get none: your lantern).
	n = torch_every.get(g, 0)
	torch_every[g] = n + 1
	if g not in DARK and key not in STAIRS and (g, side, line, along) not in PUSH and n % 8 == 2:
		ox, oz = {"w": (0.2, 0), "e": (-0.2, 0), "n": (0, 0.2), "s": (0, -0.2)}[side]
		prop("decor/furn_wall_torch_iron.glb", x + ox, fy + 1.2, z + oz, yaw, role="light")
		lights.append([round(x + ox * 3, 2), fy + 2.0, round(z + oz * 3, 2)])

# The railings along the chasm's edges (a hand's width in from the edge, on the floor's top).
for g, side, line, along, rot, key in rail_edges:
	x, z = wall_pos(rot, line, along)
	inward = {"n": 0.15, "s": -0.15}[side]
	piece("railing", x, cell_floor[key] + 0.24, z + inward, rot)

# The shaped rooms' walls: rows of them up to the ceiling, now and then worn like the others.
for sh in SHAPES:
	doors = {}
	for (a, b, along_z, line, lvl), j in junctions.items():
		if sh.room not in (a, b):
			continue
		side = [k for k, v in sh.old.items() if (k in "we") == along_z and abs(v - line) < 1e-6]
		if side:
			doors.setdefault(side[0], []).append((min(j["spots"]) - 1.0, max(j["spots"]) + 1.0))
	rows = sh.height // 2
	for pid, x, z, rot in sh.walls(doors):
		for r in range(rows):
			worn = pid == "wall" and SHAPE_RNG.random() < WORN
			piece("ruin_wall_worn" if worn else pid, x, sh.floor_y + 2.0 * r, z, rot)

# The moulds' own walls: 2 m deep under the Casting Floor, round each pit (and along both sides of the walkway).
for z in range(int(MOULDS[2]), int(MOULDS[4]), 2):
	if z == WALK_Z:
		continue
	for x in (MOULDS[1], MOULDS[3]):
		piece("wall", x, MOULDS[5], z + 1.0, 1)
for x in range(int(MOULDS[1]), int(MOULDS[3]), 2):
	for z in (MOULDS[2], WALK_Z, WALK_Z + 2, MOULDS[4]):
		piece("wall", x + 1.0, MOULDS[5], float(z), 0)

# The Gantry Pit: its brick floor 3 m down, its walls (2 m + a half wall up to the walkway's floor), the ladder out (on
# the west wall, 1.5x: 3 m) and a lamp on the south wall.
GPIT_F = GPIT[5]
for x, z, _l in sorted(GPIT_CELLS):
	piece("floor", x + 1.0, GPIT_F, z + 1.0, 0)
for z in range(int(GPIT[2]), int(GPIT[4]), 2):
	for x in (GPIT[1], GPIT[3]):
		piece("wall", x, GPIT_F, z + 1.0, 1)
		piece("half_wall", x, GPIT_F + 2.0, z + 1.0, 1)
for x in range(int(GPIT[1]), int(GPIT[3]), 2):
	for z in (GPIT[2], GPIT[4]):
		piece("wall", x + 1.0, GPIT_F, float(z), 0)
		piece("half_wall", x + 1.0, GPIT_F + 2.0, float(z), 0)
GPIT_LADDER = (GPIT[1] + 0.3, 35.0)
piece("ladder", GPIT_LADDER[0], GPIT_F + 0.25, GPIT_LADDER[1], 1, 1.5)
prop("decor/furn_wall_torch_iron.glb", 93.0, GPIT_F + 1.2, GPIT[4] - 0.2, 180.0, role="light")
lights.append([93.0, GPIT_F + 2.0, GPIT[4] - 0.6])

# Junctions: the round doorway (1.5x) in the middle of a 4 m opening, 1 m narrow walls beside it, two high, walls over
# it up to the taller room's ceiling, and (a stair's top, the slide's foot) walls under it down to the lower floor.
# Cinderhold: the SEALED front door (an empty socket), the two-lock throne door, the Crucible Hall's ambush portcullis,
# the treasury's portcullis (down until the King falls), the Watch's round door, two cracked walls, and the bridges'
# ends (open: no doorway).
SPECIAL_J = {("cinder_gate", "entry"): "seal", ("throne_door", "throne_hall"): "locked",
	("crucible_door", "crucible_hall"): "portcullis", ("foundry_treasury", "treasury_gate"): "treasury",
	("captains_watch", "watch_door"): "hand_door", ("pattern_store", "pattern_vault"): "cracked",
	("gantry_alcove", "upper_gantry"): "cracked", ("chasm_ledge", "first_bridge"): "open",
	("far_landing", "first_bridge"): "open", ("chain_bridge", "upper_gantry"): "open"}
for k in SPECIAL_J:
	if k != tuple(sorted(k)):
		sys.exit("SPECIAL_J key %s must be in name order" % (k,))
SEAL = None
for (a, b, along_z, line, lvl), j in junctions.items():
	spots = sorted(j["spots"])
	y = j["y"]
	lo, hi = spots[0] - 1.0, spots[-1] + 1.0
	mid = (lo + hi) / 2.0
	rot = 1 if along_z else 0
	yaw = 90.0 if along_z else 0.0
	kind = SPECIAL_J.get((a, b), "")

	def p(al):
		return wall_pos(rot, line, al)
	if kind == "open":
		continue
	if kind == "cracked":
		x, z = p(mid)
		prop("dungeon/wall_cracked.glb", x, y, z, yaw, role="secret", label="Cracked wall (hollow sound)", floor=y)
		for al in spots:
			x, z = p(al)
			piece("wall", x, y + 2.0, z, rot)
			if abs(al - mid) >= 3.0:
				piece("wall", x, y, z, rot)
		for edge in [e for e in (mid - 1.5, mid + 1.5) if lo < e < hi]:
			x, z = p(edge)
			piece("wall_narrow", x, y, z, rot)
		continue
	if hi - lo != 4.0:
		sys.exit("junction %s/%s is %.0f m wide (doorways need 4 m)" % (a, b, hi - lo))
	x, z = p(mid)
	for lv in j["lvls"]:
		DOORWAYS.append((x, z, lv))
	if kind == "portcullis":   # (the Crucible Captain's ambush: it drops behind you, lifts when the room is won)
		prop("dungeon/portcullis.glb", x, y, z, yaw, DOOR_SCALE, role="door", label="Portcullis", room="crucible_hall")
	elif kind == "treasury":   # (down from the start; it lifts when the Iron King falls)
		prop("dungeon/portcullis.glb", x, y, z, yaw, DOOR_SCALE, role="door",
			label="Treasury portcullis (it lifts when the King falls)", room="throne_hall", starts_shut=True)
	else:
		piece("doorway", x, y, z, rot, DOOR_SCALE)
	if kind == "hand_door":
		prop("dungeon/door_loot.glb", x, y, z, yaw, DOOR_SCALE, role="door", label="Round door: E to open", opens="hand")
	if kind == "locked":   # (DungeonKeys: two locks; the Crucible Captain holds the Foundry Key, the Watch Captain the Crown Key)
		prop("dungeon/door_loot.glb", x, y, z, yaw, DOOR_SCALE, role="door",
			label="Two-lock door (locked: the Foundry Key and the Crown Key)")
	if kind == "seal":   # (DungeonKeys.SEALS: shut until its item goes in the socket; a switch in the test world)
		prop("dungeon/door_loot.glb", x, y, z, yaw, DOOR_SCALE, role="door", label="Sealed door (an empty socket)",
			opens="seal")
		SEAL = (x, y, z)
	for edge in (lo + 0.5, hi - 0.5):
		ex, ez = p(edge)
		piece("wall_narrow", ex, y, ez, rot)
		piece("wall_narrow", ex, y + 2.0, ez, rot)
	top = j["top"]   # the taller room's ceiling
	if top - y > 3.0:
		piece("half_wall", x, y + 3.0, z, rot)
	for wy in range(int(y + 4.0), int(top), 2):   # (a tall room: whole walls on up)
		for al in (mid - 1.0, mid + 1.0):
			wx, wz = p(al)
			piece("wall", wx, float(wy), wz, rot)
	for wy in range(int(j["low"]), int(y), 2):    # (a stair's top, the slide's foot: walls under the doorway down to the low floor)
		for al in (mid - 1.0, mid + 1.0):
			wx, wz = p(al)
			piece("wall", wx, float(wy), wz, rot)
if SEAL is None:
	sys.exit("the sealed door is missing")

def fire_brazier(x, y, z, scale=1.3, yaw=0.0):
	"""A grand brazier with a real fire in its bowl (the plan's "fires": DungeonBuild; F1292, F1296)."""
	prop("decor/th_brazier_grand.glb", x, y, z, yaw, scale, label="A burning brazier", flame=round(0.8 * scale, 2))


# --- 3. The way in: the round stone door where the tunnel meets the cave. ---
prop("dungeon/entrance_stone.glb", MOUTH_X, 0.0, CAVE_Z, 0.0, role="door", label="The way in: round stone door")
for x in (MOUTH_X - 1.5, MOUTH_X + 1.5):
	piece("wall_narrow", x, 0.0, CAVE_Z, 0, mat="cut_stone")
for x in (MOUTH_X - 1.0, MOUTH_X + 1.0):
	piece("half_wall", x, 2.0, CAVE_Z, 0, mat="cut_stone")
# F1292 (owner, Dec 8: "the entrance needs to be much more grand"): the foundry's front. A 12 x 8 m hole through the
# rock (DungeonMap CINDERHOLD.porch) with a brick front wall round the round door, an iron girder across its top, two
# statues of the King, two grand braziers burning with real fire, the King's banners and a smith's lintel over the door.
PORCH_W, PORCH_H = 12.0, 8.0
for x in (MOUTH_X - 5.0, MOUTH_X - 3.0, MOUTH_X + 3.0, MOUTH_X + 5.0):   # (each side of the door: 4 m wide, 8 m up)
	for y in range(0, int(PORCH_H), 2):
		piece("wall", x, float(y), CAVE_Z, 0)
for x in (MOUTH_X - 1.0, MOUTH_X + 1.0):   # (over the door's stone: 3 m up to the top)
	for y in (3.0, 5.0):
		piece("wall", x, y, CAVE_Z, 0)
	piece("half_wall", x, 7.0, CAVE_Z, 0)
prop("dungeon/cinder_girder.glb", MOUTH_X, 6.7, CAVE_Z + 0.3, 90.0, label="")
prop("decor/ef_smiths_lintel.glb", MOUTH_X, 3.0, CAVE_Z + 0.22, 0.0)
prop("decor/banner_anvil.glb", MOUTH_X, 3.75, CAVE_Z + 0.2, 0.0, 1.5)
for s in (-1, 1):
	prop("decor/kd_king_statue.glb", MOUTH_X + s * 4.4, 0.0, CAVE_Z + 1.25, 0.0, 0.7, label="The Iron King, in stone")
	fire_brazier(MOUTH_X + s * 2.4, 0.0, CAVE_Z + 1.4, 1.3)
	prop("decor/furn_banner_tall_%d.glb" % (1 if s < 0 else 2), MOUTH_X + s * 3.0, 4.0, CAVE_Z + 0.2, 0.0, 1.5)


# --- 4. The rooms, one by one. F / C / W = the floor tops of the docks, the crucible floor, the crown floor. ---
F = 0.25
C = CR + 0.25
W = CW + 0.25

# The docks (level 1). 1 Cinder Gate: the heap of old rags under the exit ledge's hole (high in the east wall, z 94-98):
# jump down onto it.
for x, z, yaw in [(66.4, 95.4, 30.0), (66.6, 97.0, 200.0), (65.6, 96.2, 110.0)]:
	prop("dungeon/junk_rags%s.glb" % rng.choice(["", "_b", "_c"]), x, F, z, yaw, label="Old rags (a soft heap)" if yaw == 30.0 else "")

# F1292: the Cinder Gate is the foundry's grand front hall: the King in stone each side of the sealed door, burning
# braziers in front of them, his banners high on the walls (its west end is rounded: SHAPES).
for s in (-1, 1):
	prop("decor/kd_king_statue.glb", 60.0 + s * 3.8, F, 102.5, 180.0, 0.8, label="The Iron King, in stone")
	fire_brazier(60.0 + s * 2.4, F, 100.6)
prop("decor/furn_banner_tall_1.glb", 52.45, 5.0, 98.0, 90.0, 2.0)
prop("decor/banner_anvil.glb", 60.0, 5.2, 92.2, 0.0, 2.0)

# 2 Ore Dock: Bone Rots among the dead carts; two King's Guards stand like statues by the dock door (south wall, x 58-62).
for x, z, yaw in [(54.0, 80.0, 30.0), (66.0, 82.0, 200.0), (56.0, 86.0, 150.0)]:
	creature("tunnel_rat", x, z, yaw)
creature("chain_warden", 60.0, 87.6, 180.0)

# 3 Ore Sorters: Hollow Miners. 4 Tool Crib: a chest. 5 Cart Tunnel: Bone Rots.
for x, z, yaw in [(41.0, 80.6, 60.0), (45.4, 86.0, 240.0), (40.0, 85.0, 120.0)]:
	creature("lost_miner", x, z, yaw)
chest("chest_small", 77.0, 88.0, 270.0, "Tool crib chest")
for x, z, yaw in [(74.0, 77.2, 90.0), (80.0, 78.8, 270.0)]:
	creature("tunnel_rat", x, z, yaw)

# 6 Weighmaster's Room: a chest; the loose stone (78-80, 68-70) hides a buried chest.
chest("chest_small", 75.0, 68.0, 90.0, "Weighmaster's chest")
# F1281 (owner, Dec 8: "a chest stands on the stone foundation", the Hammer Works fix F1257): off the loose stone,
# its back on the north wall, facing into the room.
chest("chest_small", 79.0, 66.9, 0.0, "Buried chest (under the loose stone)", True, "buried")

# 7 Smelter Row: Slag Throwers and Bone Rots among the cold smelters; tipping braziers over the way through (walk under
# one and it creaks, then tips its burning coals in front of it: step back! A bolt tips it early).
for x, z, yaw in [(88.0, 73.0, 150.0), (97.0, 81.0, 300.0)]:
	creature("slag_thrower", x, z, yaw)
for x, z, yaw in [(90.0, 81.0, 60.0), (97.0, 75.6, 200.0)]:
	creature("tunnel_rat", x, z, yaw)
for x, z, yaw in [(88.5, 77.0, 90.0), (93.0, 74.0, 0.0)]:
	prop("dungeon/trap_tipping_brazier.glb", x, F, z, yaw, role="trap",
		label="Tipping brazier (it creaks: step back)" if yaw == 90.0 else "")

# 8 Slag Heap: Hollow Miners; bear jaws in the slag. The hidden boulder fills the gap to the Slag Nook (east wall,
# z 74-78); the chest on the spike holes waits behind it (the clue: holes in the floor; shoot it first).
for x, z, yaw in [(106.0, 80.0, 200.0), (104.0, 74.6, 30.0)]:
	creature("lost_miner", x, z, yaw)
prop("dungeon/trap_bear_jaws.glb", 105.4, F - 0.01, 77.4, 40.0, role="trap", label="Bear jaws (a rusty glint in the slag)")
prop("dungeon/trap_bear_jaws.glb", 107.6, F - 0.01, 75.0, 160.0, role="trap")
prop("cave/boulder_round.glb", 109.6, 0.0, 76.0, 30.0, scale=2.4, role="secret", label="Hidden boulder (hit it)")
# F1282/F1291: the spike holes hide in the brick floor under coal dust (no platform) and fire when the chest is opened.
prop("dungeon/trap_chest_spikes_brick.glb", 112.6, F, 76.0, 270.0, role="trap", label="Spike holes round the chest",
	on_open=True)
chest("chest_small", 113.0, 76.0, 270.0, "The slag-men's chest (always): shoot it first", True, "buried", y=F)
prop("dungeon/junk_slag.glb", 111.0, F, 74.7, 40.0, scale=0.9)
prop("dungeon/junk_slag.glb", 111.2, F, 77.4, 200.0, scale=0.7)

# The crucible floor (level 3). 10 Chasm Ledge: two spear Guards by the first bridge's foot.
for x, z, yaw in [(77.0, 55.6, 90.0), (84.4, 55.6, 270.0), (80.7, 54.0, 180.0)]:   # Soot Moths over the bridge foot
	creature("soot_moth", x, z, yaw, floor=CR, up=3.0)
# The chasm: 8 m down from the crucible floor (F1286, owner Dec 8: "the void under them is too big and not all of it
# has spikes": it was 20 m, spikes only under the bridges), spikes over its whole floor (falling in kills).
for x in range(int(PIT[1]), int(PIT[3]), 2):
	for z in range(int(PIT[2]), int(PIT[4]), 2):
		prop("dungeon/trap_spikes.glb", x + 1.0, PIT[5], z + 1.0, rng.choice([0, 90, 180, 270]), role="trap",
			label="The chasm (falling in kills)" if (x, z) == (80, 44) else "")
# Step 5 (still burning): a channel of glowing molten metal runs the chasm's whole length (z 44-48), seen from every
# bridge; the spikes stand up dark against it. (Own dice: everything else keeps its place.)
_rng_melt = random.Random(9885)
for x in range(int(PIT[1]), int(PIT[3]), 2):
	for z in (44, 46):
		prop("dungeon/molten_pool.glb", x + 1.0, PIT[5], z + 1.0, _rng_melt.choice([0, 90, 180, 270]), role="trap")
for x in (38.0, 54.0, 70.0, 86.0):
	lights.append([x, PIT[5] + 1.2, 46.0])

# 11 First Bridge (star trap 1): three crucibles of glowing metal swing across it, out over the chasm, out of step, from
# an iron girder over the bridge (it has no ceiling). Time your run, or shoot their chains.
prop("dungeon/cinder_girder.glb", 80.0, C + 5.76, 46.0, 0.0, role="decor_flat")
# F1284 (owner, Dec 8: "a lot faster"): each swings in 2.2 s (the model's usual 3.6 s), still out of step.
for z, ph in ((43.0, 0.0), (46.0, 0.73), (49.0, 1.47)):
	prop("dungeon/trap_swing_crucible.glb", 80.0, C, z, 90.0, role="trap", phase=ph, period=2.2,
		label="Swinging crucible (time it, or shoot its chain)" if ph == 0.0 else "")
	lights.append([80.0, C + 1.6, z])

# 12 Far Landing: Bone Rots and a Guard.
for x, z, yaw in [(75.0, 33.0, 60.0), (85.0, 37.0, 220.0), (76.0, 37.6, 150.0)]:
	creature("tunnel_rat", x, z, yaw, floor=CR)
creature("chain_warden", 86.6, 31.4, 315.0, floor=CR)

# 14 Pattern Store: Rune Callers among the casting patterns; a chest. 15 the Pattern Vault behind its cracked east wall.
for x, z, yaw in [(77.0, 21.0, 60.0), (83.0, 25.0, 240.0)]:
	creature("rune_caller", x, z, yaw, floor=CR)
chest("chest_small", 75.0, 20.0, 90.0, "Pattern store chest", y=C)
chest("chest_small", 89.0, 22.0, 270.0, "The pattern vault's chest (always)", True, "vault", y=C)

# 17 Casting Floor: Slag Throwers on the solid edges round the moulds (falling in kills).
# (Star trap 2) Iron lids over every mould; the cracked ones glow from the molten metal under them and give way when
# you stand on them. The iron walkway (z 30) is safe.
_lrng = random.Random(988)
for (x, z, lvl) in sorted(k for k in OPEN if k[2] == 3 and cells.get(k) == "casting_floor"):
	cracked = _lrng.random() < 0.5
	prop("dungeon/mould_lid%s.glb" % ("_cracked" if cracked else ""), x + 1.0, CR + 0.01, z + 1.0,
		_lrng.choice([0.0, 90.0, 180.0, 270.0]), role="trap" if cracked else "floor",
		label="Cracked lid (it glows: stay on the iron walkway)" if (x, z) == (56, 28) else "")
	if cracked:
		prop("dungeon/molten_pool.glb", x + 1.0, MOULDS[5], z + 1.0, _lrng.choice([0, 90, 180, 270]), role="trap")
for x, z, yaw in [(60.0, 37.0, 180.0), (69.0, 26.0, 270.0)]:
	creature("slag_thrower", x, z, yaw, floor=CR)

# 13 Rest Shrine: the healing basin on the north wall.
prop("decor/healing_fountain.glb", 60.0, C + 0.01, 12.6, 0.0, role="heal", label="Healing basin")
lights.append([60.0, CR + 1.6, 12.6])

# 16 Crucible Hall: the Crucible Captain (the Foundry Key on him) and two Guards; the portcullis drops behind you.
creature("kings_captain_1", 38.0, 30.0, 90.0, floor=CR)
creature("soot_moth", 42.0, 25.0, 90.0, floor=CR, up=3.0)
creature("soot_moth", 42.0, 35.0, 90.0, floor=CR, up=3.0)
for z in (25.6, 34.4):   # F1295: a round arena (SHAPES); burning braziers behind the Captain
	fire_brazier(34.8, C, z, 1.4)

# 18 Lift Gate: two Guards by the shaft (east wall, z 32-36).
creature("forge_golem", 93.0, 35.0, 90.0, floor=CR)   # (between the shaft's two sides: you get past him to the lift)

# 19 The lift: a 4 x 4 platform in the shaft; it waits at the bottom and rises 10 m to the crown floor when a dwarf
# stands on it (DungeonBuild: the lift).
LS = SP["lift_shaft"]
LIFT = {"pos": [(LS[1] + LS[3]) / 2.0, LS[5], (LS[2] + LS[4]) / 2.0], "rise": float(LIFT_SHAFT_H), "size": LS[3] - LS[1]}

# The crown floor (level 5). 21 Upper Gantry: Hollow Miners. 20 Gantry Alcove behind its cracked west wall: a chest.
creature("lost_miner", 86.0, 33.0, 60.0, floor=CW)
creature("lost_miner", 92.0, 35.0, 220.0, floor=GPIT_F)   # (down in the Gantry Pit: waits for whoever is shoved in)
chest("chest_small", 79.0, 34.0, 90.0, "The alcove's chest (always)", True, "vault", y=W)

# 22 Bellows Hall: Rune Callers and a Guard. F1290 (owner Dec 8: "too simple, make it like Hammer Works' room with 3"):
# three spiked flails in the Belt Walk's zig-zag (make_hammerfall.py: the same spacing and steps, so balls, chains and
# posts never meet), right inside the door: no safe spot. Shoot a chain to stop one.
for x, z, yaw in [(86.5, 24.5, 60.0), (98.0, 25.5, 240.0)]:
	creature("rune_caller", x, z, yaw, floor=CW)
creature("chain_warden", 98.4, 15.4, 315.0, floor=CW)
for i, (x, z) in enumerate([(91.0, 19.0), (94.8, 21.0), (91.0, 23.8)]):
	prop("dungeon/trap_spiked_flail.glb", x, W, z, 0.0, role="trap", phase=round(0.2 * i, 2),
		label="Spiked flails (shoot a chain to stop one)" if i == 0 else "")

# 24 Chain Bridge (star trap 3): its middle section (z 44-48) drops into the chasm when you step on its cracked plate
# (the north end, met first coming from the gantry), then is winched back up. Bait it, step back, wait, run.
prop("dungeon/trap_chain_drop.glb", 86.0, CW + 0.01, 48.0, 180.0, role="trap",
	label="Cracked plate (the bridge drops: bait it, wait, run)")

# 23 Coal Bunker: the chest on spike holes (shoot it first).
prop("dungeon/trap_chest_spikes_brick.glb", 108.6, W, 20.0, 270.0, role="trap", label="Spike holes round the chest",
	on_open=True)   # (F1291: was a wooden platform you could rob from the side)
chest("chest_small", 109.0, 20.0, 270.0, "The coal bunker's chest: shoot it first", True, "buried", y=W)

# 30 Captain's Watch: the Watch Captain (the Crown Key on him) and two Guards.
creature("kings_captain_2", 72.0, 20.0, 90.0, floor=CW)
for x, z in [(78.0, 15.0), (78.0, 25.0), (76.0, 20.0)]:
	creature("soot_moth", x, z, 90.0, floor=CW, up=3.0)
for z in (15.6, 24.4):   # F1295: a round arena (SHAPES); burning braziers behind the Captain
	fire_brazier(68.8, W, z, 1.4)

# 25 Tapping Hall: six Guard statues in two rows along the way to the throne door (z 68, x 82-86), two Slag Throwers;
# tipping braziers over the way through.
# F1305: two Chain Wardens and two Forge Golems stand as the statues now.
for kind, x, z, yaw in [("chain_warden", 80.4, 56.0, 90.0), ("chain_warden", 89.6, 56.0, 270.0),
		("forge_golem", 80.4, 62.0, 90.0), ("forge_golem", 89.6, 62.0, 270.0)]:
	creature(kind, x, z, yaw, floor=CW)
for x, z, yaw in [(78.0, 66.4, 30.0), (94.0, 66.0, 300.0)]:
	creature("slag_thrower", x, z, yaw, floor=CW)
for x, z, yaw in [(85.0, 57.5, 90.0), (85.0, 62.5, 270.0)]:
	prop("dungeon/trap_tipping_brazier.glb", x, W, z, yaw, role="trap",
		label="Tipping brazier (it creaks: step back)" if yaw == 90.0 else "")

# 26 Ash Shrine: the healing basin before the King (east wall).
prop("decor/healing_fountain.glb", 105.4, W + 0.01, 60.0, 270.0, role="heal", label="Healing basin")
lights.append([105.4, CW + 1.6, 60.0])

# 27 Throne Hall: the Iron King on his iron throne (F988 step 3, owner Dec 4): three brick steps by the north wall, two
# cold braziers before them (they light green when he wakes). He waits at the foot of the steps (his body; his look sits
# on the throne, IronKingRig.SEAT_BACK = 3.35 m behind): the throne's middle is 2.9 m behind him. The middle kept clear.
prop("dungeon/iron_throne.glb", 83.0, W, 86.0 + 2.9, 180.0, label="The Iron King's throne")
# F1296 (owner: a lot more grand, real fire round the throne): four burning braziers round the throne's steps, the King
# in stone on each side wall, tall banners behind the throne. The middle stays clear for the fight.
for x in (77.6, 88.4):
	for z in (85.0, 89.6):
		fire_brazier(x, W, z, 1.5)
prop("decor/kd_king_statue.glb", 74.0, W, 76.0, 90.0, 0.9, label="The Iron King, in stone")
prop("decor/kd_king_statue.glb", 92.0, W, 76.0, 270.0, 0.9, label="The Iron King, in stone")
for x in (76.0, 90.0):
	prop("decor/furn_banner_tall_%d.glb" % (1 if x < 83 else 2), x, W + 4.5, 91.55, 180.0, 2.2)
creature("iron_king", 83.0, 86.0, 180.0, floor=CW)

# 29 Foundry Treasury (behind the portcullis that lifts when the King falls): the recipe stand on the east wall, the big
# chest by the north wall. The slide door (south wall, x 98-102) is the way out.
RECIPE_STAND = {"pos": [107.4, W, 83.0], "yaw": 270.0, "page": "scroll_cinderhold", "kind": "recipe_stand"}
prop("dungeon/recipe_stand.glb", 107.4, W, 83.0, 270.0, role="loot", label="Recipe stand (same recipe every time)")
prop("dungeon/recipe_scroll.glb", 107.4 - 0.007, W + 0.90, 83.0, 270.0, role="loot", tilt=20.0)
chest("chest_copper", 104.0, 77.0, 0.0, "The Iron King's chest (always)", True, "big", y=W)

# --- 4a. Step 5, the still-burning royal look (owner, Nov 30; statues: the Iron King, owner Dec 11). ---
# The King in stone in a brick niche (a column each side, his banner over his head, a burning brazier by each column).
def king_niche(room, side, line, along):
	fy = SP[room][5]   # (pieces stand on the floor line, props on the boards: + 0.25)
	nx, nz = {"n": (0, 1), "s": (0, -1), "w": (1, 0), "e": (-1, 0)}[side]
	yaw = {"n": 0.0, "s": 180.0, "w": 90.0, "e": 270.0}[side]
	at = lambda d, a: (line + nx * d, along + a) if side in "we" else (along + a, line + nz * d)
	x, z = at(0.2 + 0.85, 0.0)   # (statue at 0.6: 1.8 x 1.7 m, 3.3 m tall)
	prop("decor/kd_king_statue.glb", x, fy + 0.25, z, yaw, 0.6, label="The Iron King, in stone")
	for a in (-1.45, 1.45):
		x, z = at(0.6, a)
		for r in (0, 1):
			piece("column", x, fy + 2.0 * r, z, 0)
		x, z = at(0.75, 2.6 * (1 if a > 0 else -1))
		fire_brazier(x, fy + 0.25, z, 1.1)
	x, z = at(0.45, 0.0)
	prop("decor/furn_banner_tall_1.glb", x, fy + 3.8, z, yaw, 1.5)


king_niche("ore_dock", "n", 76.0, 60.0)
king_niche("smelter_row", "s", 84.0, 92.0)
# The King's faded-red banners on the big walls (high up: nothing to walk into).
for model, x, y, z, yaw, sc in (
		("furn_banner_tall_1", 55.0, C + 3.6, 22.45, 0.0, 1.5), ("furn_banner_tall_1", 65.0, C + 3.6, 22.45, 0.0, 1.5),
		("furn_banner_tall_1", 75.0, C + 3.1, 30.45, 0.0, 1.3), ("furn_banner_tall_1", 85.0, C + 3.1, 30.45, 0.0, 1.3),
		("furn_banner_tall_1", 79.0, W + 3.6, 67.55, 180.0, 1.5), ("furn_banner_tall_1", 89.0, W + 3.6, 67.55, 180.0, 1.5)):
	prop("decor/%s.glb" % model, x, y, z, yaw, sc)
# Burning braziers on the Far Landing, either side of the Pattern Door.
for x in (75.5, 84.5):
	fire_brazier(x, C, 31.0, 1.1)

# --- 4b. Decor from the catalogue (step 5: lit crucible furnaces, the moulders' tools). ---
sys.path.insert(0, str(Path(__file__).resolve().parent))
import decor  # noqa: E402
import junk  # noqa: E402

LEVELS = (1, 3, 5)
FLOOR_OF = {1: 0.0, 3: CR, 5: CW}


def _d(n):
	return "decor/%s.glb" % n


W_ = decor.wall
DECOR = [
	# 7 Smelter Row: two crucible furnaces, burning, on the north wall (west of the Ash Door).
	("cf_crucible_furnace", "smelter_row", W_(_d("cf_crucible_furnace"), "n", 70, 87.0)),
	("cf_crucible_furnace", "smelter_row", W_(_d("cf_crucible_furnace"), "n", 70, 90.6)),
	# 17 Casting Floor: a furnace each side of the Rest Door (north wall).
	("cf_crucible_furnace", "casting_floor", W_(_d("cf_crucible_furnace"), "n", 22, 53.0)),
	("cf_crucible_furnace", "casting_floor", W_(_d("cf_crucible_furnace"), "n", 22, 67.0)),
	# 2 Ore Dock: ingot stacks and a loaded ingot cart by the west wall.
	("hw_ingot_cart", "ore_dock", W_(_d("hw_ingot_cart"), "w", 50, 87.5)),
	("cf_ingot_stack", "ore_dock", W_(_d("cf_ingot_stack"), "w", 50, 78.0)),
	# 14 Pattern Store: the mould boards and the crucible shelf.
	("cf_mould_board", "pattern_store", W_(_d("cf_mould_board"), "w", 74, 25.0)),
	("cf_crucible_shelf", "pattern_store", W_(_d("cf_crucible_shelf"), "n", 18, 83.0)),
	# 25 Tapping Hall: an ingot mould row along the east wall.
	("cf_ingot_mould_row", "tapping_hall", W_(_d("cf_ingot_mould_row"), "e", 96, 64.0)),
]


def _plvl(p):
	return cell_floor_level(p["pos"][1] + 0.5)


_flatj = {"dungeon/wall_cracked.glb", "dungeon/floor_loose_flagstone.glb"}
_dxz = lambda p: (p["pos"][0], p["pos"][2])
_cells_l = {l: {(k[0], k[1]): v for k, v in cells.items() if k[2] == l and k not in NO_PIECES} for l in LEVELS}
_spaces_l = {l: [s for s in SPACES if s[0] not in NOT_ROOMS and level(s[0]) == l] for l in LEVELS}
_group = lambda n: GROUP.get(n, n)
_items = {l: [] for l in LEVELS}
for n, room, at, *up in DECOR:
	_items[level(room)].append((_d(n), at[0], at[1], at[2], room) + tuple(up))


def _doorways(l):
	dw = [(x, z) for x, z, lv in DOORWAYS if lv == l]
	return dw + [_dxz(p) for p in props if p["model"] in ("dungeon/entrance_stone.glb", "dungeon/wall_cracked.glb")
		and _plvl(p) == l]


def _things(l):
	t = [_dxz(c) for c in chests if _plvl(c) == l] + [_dxz(p) for p in props if "lever" in p["model"] and _plvl(p) == l]
	return t + ([(RECIPE_STAND["pos"][0], RECIPE_STAND["pos"][2])] if l == 5 else [])


def _traps(l):
	return [_dxz(p) for p in props if p["role"] in ("trap", "secret") and p["model"] not in _flatj and _plvl(p) == l]


def _doors(l):
	return _doorways(l) + [_dxz(p) for p in props if p["role"] == "door" and "lever" not in p["model"] and _plvl(p) == l]


_problems = []
for l in LEVELS:
	_obst = [(p["pos"][0], p["pos"][2], max(junk.size(p["model"])[:2]) / 2, 0.0, decor.height(p["model"])) for p in props
		if p["role"] in ("decor", "heal") and p["model"] not in _flatj and _plvl(p) == l]
	_obst += [(p["pos"][0], p["pos"][2], 0.4, 1.0, 2.4) for p in props if p["role"] == "light" and _plvl(p) == l]
	_obst += [(c["pos"][0], c["pos"][2], 0.5, 0.0, 1.5) for c in creatures if _plvl(c) == l]
	_pr, _ = decor.check(_items[l], _cells_l[l], junk.walk_lines(_spaces_l[l], _group, _cells_l[l], _doorways(l)),
		doors=_doors(l), things=_things(l), traps=_traps(l), obstacles=_obst)
	_problems += _pr
if _problems:
	sys.exit("decor breaks the placement rules:\n  " + "\n  ".join(_problems))
for l in LEVELS:
	props += decor.props(_items[l], lambda g: SP[g][5])
for p in props:
	if p["model"] == "decor/cf_crucible_furnace.glb":
		p["flame"] = 0.6   # (lit: its fire burns just over its mouth)

# --- 4c. Junk: an old foundry long left: slag, broken tools, bones, dropped torches, crates, fallen brick
# (tools/dungeons/junk.py; tests/test_dungeon_junk.gd). Step 5: broken crucible moulds on both sides of the chasm.
WORKS = ["bones", "tools", "slag", "crucible_mould", "torch_dropped", "furn_bucket_metal"]
JUNK_THEMES = {
	"cinder_gate": ["bones", "rubble_brick", "torch_dropped", "lantern"],
	"ore_dock": WORKS + ["furn_crate_iron"],
	"ore_sorters": WORKS + ["furn_crate_iron"],
	"tool_crib": ["tools", "furn_whetstone"],   # (no crate: the crib is too small to keep it off the walk line)
	"cart_tunnel": ["rubble_brick", "bones", "slag"],
	"weighmasters_room": ["candles", "furn_bookcase", "bones", "rags"],
	"smelter_row": WORKS + ["slag"],
	"slag_heap": ["slag", "slag", "bones", "rubble_brick"],
	"chasm_ledge": ["bones", "rubble_brick"],
	"far_landing": ["bones", "rubble_brick", "torch_dropped"],
	"pattern_store": ["candles", "tools", "furn_crate_iron", "bones"],
	"pattern_vault": ["urns", "candles"],
	"casting_floor": ["slag", "tools", "crucible_mould"],
	"rest_shrine": ["bedroll_rotten", "candles", "meal", "rags"],
	"crucible_hall": ["slag", "crucible_mould", "tools", "torch_dropped"],
	"lift_gate": ["bones", "rubble_brick", "tools"],
	"upper_gantry": ["bones", "rubble_brick", "tools"],
	"bellows_hall": WORKS,
	"coal_bunker": ["slag", "furn_bucket_metal", "bones"],
	"captains_watch": ["bones", "furn_weapon_stand", "torch_dropped"],
	"tapping_hall": ["slag", "crucible_mould", "torch_dropped"],
	"ash_shrine": ["candles", "candles", "urns"],
	"throne_hall": ["bones", "slag", "torch_dropped"],
	"foundry_treasury": ["candles", "furn_crate_iron"],
}
_jcounts = {}
for g in JUNK_THEMES:
	_floor = [c for c, v in cells.items() if v == g and c not in OPEN]
	_lv = level(g)
	_there = sum(1 for p in props if p["role"] in ("decor", "light", "heal") and p["model"] not in _flatj
		and SP[g][5] - 0.5 < p["pos"][1] < SP[g][5] + 1.0 and cells.get((*junk.cell_of(p["pos"][0], p["pos"][2]), _lv)) == g)
	_there += sum(1 for c in chests if cells.get((*junk.cell_of(c["pos"][0], c["pos"][2]), _lv)) == g)
	_jcounts[g] = max(2, round(1.8 * len(_floor) * 4 / 10) - _there)
for l in LEVELS:
	_new = junk.place_junk(
		_spaces_l[l], _group, _cells_l[l], lambda g, l=l: SP[g][5] if g in SP else FLOOR_OF[l],
		{r for r in JUNK_THEMES if level(r) == l}, JUNK_THEMES,
		doors=_doors(l), path_doors=_doorways(l), things=_things(l), traps=_traps(l),
		furniture=[(p["pos"][0], p["pos"][2], max(junk.size(p["model"])[:2]) / 2) for p in props
			if p["role"] in ("decor", "light", "heal") and p["model"] not in _flatj and _plvl(p) == l],
		seed=12013, skip={"entry"}, counts={r: n for r, n in _jcounts.items() if level(r) == l},
	)

	def _ok(j):   # (no junk on a stair, the slide, an open cell, the lift, a bridge, or by a mould or the chasm's edge)
		x, z = j["pos"][0], j["pos"][2]
		k = (*junk.cell_of(x, z), l)
		if k not in cells or cells[k] in NATURAL or cells[k] in BRIDGES or k in OPEN:
			return False
		if l != 1 and PIT[1] - 0.8 < x < PIT[3] + 0.8 and PIT[2] - 1.5 < z < PIT[4] + 1.5:
			return False   # (by the railings)
		if l == 5 and GPIT[1] - 0.8 < x < GPIT[3] + 0.8 and GPIT[2] - 0.8 < z < GPIT[4] + 0.8:
			return False   # (by the Gantry Pit's edge)
		return not (l == 3 and MOULDS[1] - 0.8 < x < MOULDS[3] + 0.8 and MOULDS[2] - 0.8 < z < MOULDS[4] + 0.8)
	props += [j for j in _new if _ok(j)]

_moved = shapes.fit(SHAPES, props, creatures, chests, lights)
FIRES = [[p["pos"][0], round(p["pos"][1] + 1.0 * p["scale"], 2), p["pos"][2], p["flame"]] for p in props if "flame" in p]

# --- Write it out. ---
import brick_variety  # noqa: E402
brick_variety.vary(pieces, props)  # F1269: about 1 plain brick wall in 4 mossy or with a barred window
missing = sorted({p["model"] for p in props if not (ROOT / "assets/models" / p["model"]).exists()} |
	{c["model"] for c in creatures if not (ROOT / "assets/models" / c["model"]).exists()} |
	{"build/%s__%s.glb" % (p["id"], p["mat"]) for p in pieces if not (ROOT / ("assets/models/build/%s__%s.glb" % (p["id"], p["mat"]))).exists()})
if missing:
	sys.exit("missing models: %s" % missing)
plan = {"name": "Cinderhold Foundry", "map": "cinderhold", "pieces": pieces, "props": props, "creatures": creatures,
	"chests": chests, "lights": lights, "fires": FIRES, "recipe_stand": RECIPE_STAND, "lift": LIFT,
	"shapes": [s.plan_entry() for s in SHAPES]}
out = ROOT / "blueprints/dungeons/cinderhold_foundry.json"
out.write_bytes(json.dumps(plan, indent=0, separators=(",", ":")).encode("utf-8"))
print("WROTE %s: %d pieces, %d props, %d creatures, %d chests, %d junctions, %d lights" % (out.name,
	len(pieces), len(props), len(creatures), len(chests), len(junctions), len(lights)))
print("shaped rooms: %d; moved to fit: %s" % (len(SHAPES), _moved))
