# The Hammerfall Works (dungeon map 11): every brick piece, stair, trap, chest, skeleton and ghost, laid out on the
# dungeon's rooms (read from src/world/dungeon_map.gd's HAMMERFALL, so the rock and the pieces always match).
#   python tools/dungeons/make_hammerfall.py   -> blueprints/dungeons/the_hammerfall_works.json (the game builds from it)
# Positions are the dungeon's own metres (x right, z toward the cave, y up), like DungeonMap. The plan:
# docs/design/zone1-dungeons/2026-11-28-hammerfall-decisions.md (owner, Nov 28, F984: a giant works of Hearthbrick, grand
# but wrecked; skeletons + smith ghosts; the Gearmaster, the Smeltwarden, the Master of the Works). Three levels: the
# works at 0, the gear galleries at GEARS = +10 (up the Gear Stair), the undercroft at UNDER = -10 (down the Undercroft
# Stair, and down the Ore Stair to the Master's halls). The two keys open the two-lock gate; the treasury's portcullis
# lifts when the Master falls; the chain hoist rises 10 m to the room behind the barred gate in the Works Gate.
# Step 1 of the decisions file: rooms, stairs, hoist, monsters, the old traps. (The new traps and looks: steps 2-6.)
import json, math, random, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = (ROOT / "src/world/dungeon_map.gd").read_text(encoding="utf-8").split("const HAMMERFALL")[1].split("\n}\n")[0]
U, UP = -10.0, 10.0  # DungeonMap.UNDER, DungeonMap.GEARS
SPACES = []
for m in re.findall(r'\["(\w+)",([^\]]*)\]', SRC):
	if '"' in m[1]:
		continue  # (a list of names, not a space)
	SPACES.append([m[0]] + [float(eval(v.split("#")[0], {"UNDER": U, "GEARS": UP})) for v in m[1].split(",")])
SP = {s[0]: s for s in SPACES}
MOUTH_X, MOUTH_Z = 60.0, 104.0
CAVE_Z = MOUTH_Z + 4.0  # the round door at the end of the way in (DungeonMap.FACE)
GAP = 0.5               # DungeonMap.GAP: the rock stands this far behind the wall lines
rng = random.Random(11021)

NOT_ROOMS = {"molten_channel"}   # a space that is no floor cells of its own (you fall into it)
BELT_PITS = [s[0] for s in SPACES if s[0].startswith("belt_pit")]   # F1082: the Belt Walk's spike pits (1 m deep)
NOT_ROOMS |= set(BELT_PITS)
GROUP = {}
for n in ("gear_door", "gear_a", "gear_b", "gear_c", "gear_d", "gear_e"):
	GROUP[n] = "gear_stair"
for n in ("under_a", "under_b", "under_c", "under_d", "under_e", "under_foot"):
	GROUP[n] = "under_stair"
for n in ("ore_a", "ore_b", "ore_c", "ore_d", "ore_e", "ore_foot"):
	GROUP[n] = "ore_stair"
NATURAL = {"gear_stair", "under_stair", "ore_stair"}   # rock overhead (no brick ceiling): the stairs
# The stairs: cell (x, z, level) -> (its bottom, rot). A straight stair piece climbs 2 m over its 2 m cell, from its
# front (+z at rot 0) to its back; rot 1 turns the front to +x.
STAIRS = {}
for z in (44, 46):
	for i, x in enumerate((44, 42, 40, 38, 36)):   # the Gear Stair: up west from the Gear Door (x 46) to the landing (x 36)
		STAIRS[(x, z, 1)] = (2.0 * i, 1)
	for i, x in enumerate((74, 76, 78, 80, 82)):   # the Undercroft Stair: down east from its door (x 74) to its foot (x 84)
		STAIRS[(x, z, 2)] = (-2.0 - 2.0 * i, 1)
for x in (16, 18):   # the Ore Stair: down south from the bridge's end (z 28) to its foot (z 38)
	for i, z in enumerate((28, 30, 32, 34, 36)):
		STAIRS[(x, z, 2)] = (-2.0 - 2.0 * i, 0)
# Junctions between rooms of different levels (the stairs' tops): open like any other doorway.
CROSS = {("gear_stair", "gear_landing"), ("under_stair", "under_door"), ("ore_stair", "bridge_end")}
NO_PIECES = set()   # (F1088, owner Dec 2: the Slag Nook was bare rock with gaps round the chest: now it has floor and walls)
DARK = {"entry", "hoist_top", "yard_door", "clerk_door", "tool_door", "smithy_nook", "gear_stair", "oil_door", "oil_vault",
	"loft_door", "under_door", "under_stair", "rest_door", "channel_door", "slag_door", "slag_cellar", "slag_nook",
	"smelt_door", "lock_gate", "press_alcove", "prove_door", "pattern_door", "ore_stair", "quiet_door", "master_door",
	"treasury_gate", "hoist_door", "hoist_walk", "hoist_shaft", "chain_chasm", "gear_trough"}
DOOR_SCALE = 1.5   # the round doorway at 1.5x: a hole about 2 m wide and 2.6 m high
# Grand but wrecked (owner): more fallen than Emberdeep, worn brick about 1 in 4. (The collapsed tops and fallen
# ceiling blocks are step 6.)
WORN = 0.25

# The Chain Chasm (x 22-32, z 20-28): its own cells on a 4th level (the chasm's walls, from its bottom up to the bridge's
# ceiling). The Bridge of Chains (z 22-26) runs over its middle: no side walls there; under the bridge's ends only walls
# up to 0.
PIT = SP["chain_chasm"]
BRIDGE_Z = (22.0, 26.0)
# The chain hoist: the shaft (level 2) is open up into the hoist room (level 1) behind the barred gate: no ceiling over
# the shaft, no floor in the hoist room (the platform is the floor), and the shaft's walls stop at 0 (the room's go on up).
LIFT_SHAFT_H = 10


def level(name):
	g = GROUP.get(name, name)
	if g == "gear_stair":
		return 1   # (its top reaches the level above)
	if g in ("under_stair", "ore_stair"):
		return 2   # (their tops reach the level above)
	if name == "chain_chasm":
		return 4   # (the chasm's own cells: it hangs under the level-1 bridge)
	return cell_floor_level(SP[name][5])


def cell_floor_level(fy):
	return 3 if fy > 5.0 else 1 if fy > -5.0 else 2


def space_of(x, z, lvl):
	for s in SPACES:
		if s[0] not in NOT_ROOMS and level(s[0]) == lvl and s[1] <= x < s[3] and s[2] <= z < s[4]:
			return s
	return None


def height(g):
	"""How high the room's brick goes (its ceiling): 3 m, or its height down to whole 2 m (4, 6, 8, 12 m)."""
	if g == "hoist_shaft":
		return LIFT_SHAFT_H
	h = SP[g][6] if g in SP else 3.5
	return 3 if h < 4 else int(h) // 2 * 2


pieces, props, creatures, chests, lights = [], [], [], [], []


def r3(v):
	return [round(float(c), 3) for c in v]


def piece(pid, x, y, z, rot, scale=1.0, mat="clay_brick"):
	pieces.append({"id": pid, "mat": mat, "pos": r3((x, y, z)), "rot": rot, **({"scale": scale} if scale != 1.0 else {})})


def prop(model, x, y, z, yaw=0.0, scale=1.0, role="decor", label="", tilt=0.0, **extra):
	props.append({"model": model, "pos": r3((x, y, z)), "yaw": round(yaw, 1), "scale": scale, "role": role, "label": label,
		**({"tilt": tilt} if tilt else {}), **extra})


# (The bosses wear stand-in bodies for now: the Gearmaster the Rune Elder's, the Smeltwarden and the Master the Forge
# Foreman's. Their own looks: steps 4 and 5.)
CREATURE_MODEL = {"lost_miner": "creatures/lost_miner_frost.glb", "tunnel_rat": "creatures/tunnel_rat_soot.glb",
	"slag_thrower": "creatures/lost_miner_rime.glb", "forge_guard": "creatures/foreman.glb",
	"rune_caller": "creatures/lost_miner_ghost.glb", "ghost_a": "creatures/ghost_a.glb", "ghost_b": "creatures/ghost_b.glb",
	"ghost_c": "creatures/ghost_c.glb", "gearmaster": "creatures/gearmaster.glb", "smeltwarden": "creatures/smeltwarden.glb",
	"master_of_works": "creatures/master_of_works.glb"}
for n in (1, 2, 3, 4):  # the King's Guards (F985): the game dresses them itself (KingsGuard); the plan's stand-in model
	CREATURE_MODEL["kings_guard_%d" % n] = "creatures/foreman.glb"
CREATURE_MODEL["chain_warden"] = "creatures/foreman.glb"
CREATURE_MODEL["soot_moth"] = "monsters/soot_moth_v0.glb"
CREATURE_MODEL["forge_golem"] = "monsters/forge_golem_v0.glb"  # (F1305: the game dresses him itself, ChainWarden)


def creature(kind, x, z, yaw=0.0, floor=0.0, wake=None, up=0.25, near=None, keeps_room=False):
	"""`near`: wakes up when you come this close (m), instead of its kind's own rise_near (F1086). `keeps_room`: never
	follows you out of its room (F1270)."""
	tough = {**({"rise_near": near} if near else {}), **({"keeps_room": True} if keeps_room else {})}
	creatures.append({"kind": kind, "model": CREATURE_MODEL[kind], "pos": r3((x, floor + up, z)), "yaw": yaw, "scale": 1.0,
		"floor": floor, **({"wake": wake} if wake else {}), **({"tough": tough} if tough else {})})


def pack(kind, room, cx, cz, n, floor=0.0, avoid=(), gap=1.4, margin=1.2):
	"""F1076 (owner, Dec 2): small skeletons come in packs of 8-10. `n` of `kind` round (cx, cz), about `gap` apart, in
	rings outwards, all inside `room` (kept `margin` off its walls) and over 1 m from each `avoid` (x, z) spot."""
	s, out, ring = SP[room], [], 0
	while len(out) < n and ring < 8:
		spots = [(cx, cz)] if ring == 0 else [(cx + ring * gap * math.cos(a), cz + ring * gap * math.sin(a))
			for a in [2.0 * math.pi * i / (6 * ring) + ring * 0.4 for i in range(6 * ring)]]
		for x, z in spots:
			if len(out) >= n:
				break
			if not (s[1] + margin <= x <= s[3] - margin and s[2] + margin <= z <= s[4] - margin):
				continue
			if any(math.hypot(x - ax, z - az) < 1.0 for ax, az in avoid):
				continue
			out.append((x, z))
		ring += 1
	assert len(out) == n, "pack in %s: room for only %d of %d" % (room, len(out), n)
	for x, z in out:
		creature(kind, x, z, math.degrees(math.atan2(x - cx, z - cz)) + rng.uniform(-40.0, 40.0), floor=floor)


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


# The Clerk's Office's loose stone hides a buried chest.
SPECIAL_FLOOR = {(44, 76, 1): "floor_loose_flagstone"}
# The Molten Hall's channel (z 24-28) runs across the whole hall: open, but for a narrow beam (x 89). The drop plank
# (x 94-96) stands on the far bank until you shoot its chain: then it is the bridge (room 15, below).
# The hoist room: open (the platform). The chasm: open.
QUENCH = SP["molten_channel"]
PLANKS = set()
OPEN = {(x, z, 2) for z in (24, 26) for x in range(int(QUENCH[1]), int(QUENCH[3]), 2)}
OPEN |= {(48, 84, 1), (50, 84, 1), (48, 86, 1), (50, 86, 1)}
OPEN |= {k for k, g in cells.items() if g == "chain_chasm"}
PIT_CELLS = {(x, z, 3) for n in BELT_PITS for x in range(int(SP[n][1]), int(SP[n][3]), 2)
	for z in range(int(SP[n][2]), int(SP[n][4]), 2)}
OPEN |= PIT_CELLS
NO_CEILING_CELLS = {k for k, g in cells.items() if g == "hoist_shaft"} | \
	{k for k, g in cells.items() if g == "chain_chasm" and BRIDGE_Z[0] <= k[1] < BRIDGE_Z[1]}
for key, g in cells.items():
	if key in NO_PIECES:
		continue
	x, z, lvl = key
	cx, cz, fy = x + 1.0, z + 1.0, cell_floor[key]
	if key in STAIRS:
		bottom, rot = STAIRS[key]
		piece("stairs", cx, bottom, cz, rot)
	elif key in OPEN:
		pass
	elif key in PLANKS:
		piece("floor", cx, fy, cz, 0, mat="plank_root")
	elif key in SPECIAL_FLOOR:
		prop("dungeon/%s.glb" % SPECIAL_FLOOR[key], cx, fy, cz, 0.0, role="secret", label="Loose stone")
	else:
		piece("floor", cx, fy, cz, 0)
	if g in NATURAL or g == "entry" or key in NO_CEILING_CELLS:
		continue
	piece("floor", cx, fy + float(height(g)), cz, 0)
# F1082: the Belt Walk's spike pits: a floor 1 m down, a 1 m brick lip where the pit meets the walk's floor, and whole
# walls under the room's own walls (from 2 m down up to its floor), spikes on every tile.
for (x, z, lvl) in sorted(PIT_CELLS):
	fy = SP["belt_walk"][5] - 1.0
	piece("floor", x + 1.0, fy, z + 1.0, 0)
	for (dx, dz), side in (((-2, 0), "w"), ((2, 0), "e"), ((0, -2), "n"), ((0, 2), "s")):
		nb = (x + dx, z + dz, lvl)
		if nb in PIT_CELLS:
			continue
		rot = 1 if side in "we" else 0
		lx, lz = (x if side == "w" else x + 2.0, z + 1.0) if rot == 1 else (x + 1.0, z if side == "n" else z + 2.0)
		if cells.get(nb) == "belt_walk":
			piece("half_wall", lx, fy, lz, rot)
		else:
			piece("wall", lx, fy - 1.0, lz, rot)
for z in (24.0, 26.0):   # the narrow beam over the channel
	piece("beam", 89.0, U, z + 1.0, 1, mat="plank_root")

# --- 2. Walls round every room (rock behind them) and doorways where two spaces meet. ---
DIRS = [((-2, 0), "w"), ((2, 0), "e"), ((0, -2), "n"), ((0, 2), "s")]
INWARD_YAW = {"w": 90.0, "e": 270.0, "n": 0.0, "s": 180.0}  # a wall model's front (+z) turned to face into the room
junctions = {}
rock_edges = []
for (x, z, lvl), g in cells.items():
	if (x, z, lvl) in NO_PIECES:
		continue
	for (dx, dz), side in DIRS:
		if g == "bridge_of_chains" and PIT[1] <= x < PIT[3] and side in "ns":
			continue   # (the bridge over the pit: open both sides)
		nkey = (x + dx, z + dz, lvl)
		other = cells.get(nkey)
		if other is None:   # a stair's top meets a room of another level
			for l2 in (1, 2, 3):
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
			rock_edges.append((g, side, line, along, rot, (x, z, lvl)))
		elif nkey not in NO_PIECES:
			key = (min(g, other), max(g, other), side in "we", line, min(lvl, nkey[2]))
			j = junctions.setdefault(key, {"spots": set(), "y": -99.0, "low": 99.0, "top": -99.0})
			j["spots"].add(along)
			j["y"] = max(j["y"], top_at((x, z, lvl)), top_at(nkey))
			j["low"] = min(j["low"], cell_floor[(x, z, lvl)], cell_floor[nkey])
			j["top"] = max(j["top"], cell_floor[(x, z, lvl)] + height(g), cell_floor[nkey] + height(other))


def wall_pos(rot, line, along):
	return (line, along) if rot == 1 else (along, line)


# Step 6 (Dec 1): the big halls' (7 m+) top rows broken off now and then (their own dice, so the worn walls stay put).
COLLAPSED = 0.3
NO_BREAK = {"hoist_shaft", "chain_chasm"}   # (shafts: their walls' tops meet the room above)
_rng_top = random.Random(11066)


def wall_piece(x, y, z, rot, top_row=False, g=""):
	"""One 2 m wall piece: sooty brick, now and then cracked and worn; a big hall's top row now and then broken off
	(then True: no half wall goes on it, the rock shows over the break)."""
	worn = rng.random() < WORN
	if top_row and g in SP and SP[g][6] >= 7 and g not in NO_BREAK and _rng_top.random() < COLLAPSED:
		piece("ruin_wall_collapsed", x, y, z, rot)
		return True
	piece("ruin_wall_worn" if worn else "wall", x, y, z, rot)
	return False


# The dart wall: the Slag Cellar's north wall at x 80-82 (a tripwire runs south across the cellar from its hole).
DART = {("slag_cellar", "n", 14, 81.0)}
# The push walls: the Gear Walk's whole west wall (F1081, owner Dec 2: "pistons all along the walls") shoves you east
# into the gear trough. The walk is one tile wide (x 24-26), so there's no dodging them.
# F1260 (owner, Dec 8: "the first one can push you into the wall"): the two end ones (z 27, 39) stood past the trough's
# ends (z 28-38) and slammed you into its end wall: plain wall there now (placed without the dice, so nothing reshuffles).
PUSH = {("gear_walk", "w", 24, z) for z in (29.0, 31.0, 33.0, 35.0, 37.0)}
PUSH_GONE = {("gear_walk", "w", 24, z) for z in (27.0, 39.0)}
torch_every = {}
for g, side, line, along, rot, key in rock_edges:
	x, z = wall_pos(rot, line, along)
	yaw = INWARD_YAW[side]
	fy = cell_floor[key]
	h = height(g)
	if key in STAIRS:
		h = min(6, int(SP[space_of(key[0], key[1], key[2])[0]][6] // 2 * 2))
	if g == "chain_chasm" and side in "we" and BRIDGE_Z[0] <= along < BRIDGE_Z[1]:
		h = int(-fy)   # (under the bridge's ends: the pit's wall stops at the bridge's floor)
	rows = h // 2
	broke = False
	for r in range(rows):
		y = fy + 2.0 * r
		if r == 0 and (g, side, line, along) in DART:
			prop("dungeon/trap_tripwire_wall.glb", x, y, z, yaw, role="trap", label="Dart hole (green stain under it)")
		elif r == 0 and (g, side, line, along) in PUSH:
			prop("dungeon/trap_push_wall_brick.glb", x, y, z, yaw, role="trap",
				label="Push wall (it shoves you into the trough)" if along == 31.0 else "")
		elif r == 0 and (g, side, line, along) in PUSH_GONE:
			piece("wall", x, y, z, rot)
		else:
			broke = wall_piece(x, y, z, rot, r == rows - 1 and r > 0, g)
	if h % 2 and not broke:
		piece("half_wall", x, fy + 2.0 * rows, z, rot)
	# A lamp on about every eighth wall of a lit room (the dark places get none: your lantern).
	n = torch_every.get(g, 0)
	torch_every[g] = n + 1
	if g not in DARK and key not in STAIRS and (g, side, line, along) not in DART | PUSH and n % 8 == 2:
		ox, oz = {"w": (0.2, 0), "e": (-0.2, 0), "n": (0, 0.2), "s": (0, -0.2)}[side]
		prop("decor/furn_wall_torch_iron.glb", x + ox, fy + 1.2, z + oz, yaw, role="light")
		lights.append([round(x + ox * 3, 2), fy + 2.0, round(z + oz * 3, 2)])

# The molten channel's own walls: 2 m deep under the hall's floor, all round.
for z in range(int(QUENCH[2]), int(QUENCH[4]), 2):
	for x in (QUENCH[1], QUENCH[3]):
		piece("wall", x, QUENCH[5], z + 1.0, 1)
for x in range(int(QUENCH[1]), int(QUENCH[3]), 2):
	for z in (QUENCH[2], QUENCH[4]):
		piece("wall", x + 1.0, QUENCH[5], z, 0)

# Junctions: the round doorway (1.5x) in the middle of a 4 m opening, 1 m narrow walls beside it, two high, walls over
# it up to the taller room's ceiling, and (a stair's top, the chute's mouth) walls under it down to the lower floor.
# Special ones: the cracked wall to the Hidden Smithy, the Heart's and the Study's round doors, the locked Forge door, the
# barred way-out gate, and the Slag Trough's long open side (a 1 m step down off the Bellows Walk, no doorway).
# Hammerfall: the cracked wall to the Oil Vault, the boss rooms' round doors, the two-lock gate, the Smelter's Hall
# ambush portcullis, the treasury's portcullis (down until the Master falls), the barred way-out gate, the gear trough's
# long open side, and three wide openings between rooms of the same height (no doorway: one big room).
SPECIAL_J = {("oil_store", "oil_vault"): "cracked", ("gearmasters_loft", "loft_door"): "hand_door",
	("master_door", "masterwork_hall"): "hand_door", ("great_anvil_hall", "lock_gate"): "locked",
	("smelt_door", "smelters_hall"): "portcullis", ("masterwork_treasury", "treasury_gate"): "treasury",
	("hoist_top", "works_gate"): "gate", ("gear_trough", "gear_walk"): "trough",
	("furnace_undercroft", "under_stair"): "open",
	("belt_walk", "gear_walk"): "narrow", ("gear_walk", "gearworks"): "narrow", ("gear_landing", "gearworks"): "open", ("antechamber", "ore_stair"): "open"}
GATE_LEVER = None
for (a, b, along_z, line, lvl), j in junctions.items():
	spots = sorted(j["spots"])
	y = j["y"]
	lo, hi = spots[0] - 1.0, spots[-1] + 1.0
	mid = (lo + hi) / 2.0
	rot = 1 if along_z else 0
	kind = SPECIAL_J.get((a, b), "")

	def p(al):
		return wall_pos(rot, line, al)
	if kind == "open":
		continue
	if kind == "narrow":   # (F1081: the one-tile Gear Walk's ends: open the walk's whole width, wall above its ceiling)
		x, z = p(mid)
		top = j["top"]
		if top - y > 4.5:
			piece("half_wall", x, y + 4.0, z, rot)
		for wy in range(int(y + 5.0), int(top), 2):
			piece("wall", x, float(wy), z, rot)
		continue
	if kind == "trough":   # (a 1 m brick lip under the walk's edge; over the trough, a half wall up to the walk's ceiling)
		for al in spots:
			x, z = p(al)
			piece("half_wall", x, j["low"], z, rot)
			piece("half_wall", x, j["low"] + height(b), z, rot)
		continue
	if kind == "cracked":
		x, z = p(mid)
		prop("dungeon/wall_cracked.glb", x, y, z, 90.0 if along_z else 0.0, role="secret", label="Cracked wall (hollow sound)",
			floor=y)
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
	if kind == "portcullis":   # (the Smeltwarden's ambush: it drops behind you, lifts when the room is won)
		prop("dungeon/portcullis.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door", label="Portcullis",
			room="smelters_hall")
	elif kind == "treasury":   # (down from the start; it lifts when the Master of the Works falls)
		prop("dungeon/portcullis.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door",
			label="Treasury portcullis (it lifts when the Master falls)", room="masterwork_hall", starts_shut=True)
	else:
		piece("doorway", x, y, z, rot, DOOR_SCALE)
	if kind == "hand_door":
		prop("dungeon/door_loot.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door", label="Round door: E to open", opens="hand")
	if kind == "locked":   # (DungeonKeys: two locks; the Gearmaster holds the Gear Key, the Smeltwarden the Hammer Key)
		prop("dungeon/door_loot.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door",
			label="Two-lock gate (locked: the Gear Key and the Hammer Key)")
	if kind == "gate":
		prop("dungeon/gate_iron.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door", label="Barred gate: the way out")
		# The lever: on the hoist room's north wall, 1.2 m in from the gate (west of it), its back on the wall's face.
		GATE_LEVER = (line - 1.2, y, SP["hoist_top"][2] + 0.15)
		prop("dungeon/lever_iron.glb", GATE_LEVER[0], y, GATE_LEVER[2], 0.0, role="door", label="Lever: E to open the gate")
	for edge in (lo + 0.5, hi - 0.5):
		x, z = p(edge)
		piece("wall_narrow", x, y, z, rot)
		piece("wall_narrow", x, y + 2.0, z, rot)
	top = j["top"]   # the taller room's ceiling
	if top - y > 3.0:
		x, z = p(mid)
		piece("half_wall", x, y + 3.0, z, rot)
	for wy in range(int(y + 4.0), int(top), 2):   # (a tall room: whole walls on up)
		for al in (mid - 1.0, mid + 1.0):
			x, z = p(al)
			piece("wall", x, float(wy), z, rot)
	for wy in range(int(j["low"]), int(y), 2):    # (a stair's top, the chute's mouth: walls under the doorway down to the low floor)
		for al in (mid - 1.0, mid + 1.0):
			x, z = p(al)
			piece("wall", x, float(wy), z, rot)
if GATE_LEVER is None:
	sys.exit("the barred gate is missing")

# --- 3. The way in: the round stone door where the tunnel meets the cave. ---
prop("dungeon/entrance_stone.glb", MOUTH_X, 0.0, CAVE_Z, 0.0, role="door", label="The way in: round stone door")
for x in (MOUTH_X - 1.5, MOUTH_X + 1.5):
	piece("wall_narrow", x, 0.0, CAVE_Z, 0, mat="cut_stone")
for x in (MOUTH_X - 1.0, MOUTH_X + 1.0):
	piece("half_wall", x, 2.0, CAVE_Z, 0, mat="cut_stone")
# F1314 (owner, Dec 10): the grand brick front round the door (tools/dungeons/grand_entrance.py, twist "hammers").
sys.path.insert(0, str(Path(__file__).resolve().parent))
import grand_entrance  # noqa: E402
grand_entrance.build(prop, lights, "hammers", MOUTH_X, CAVE_Z, piece)


# --- 4. The rooms, one by one. F / G / H = the floor tops of the works, the gear galleries, the undercroft. ---
F = 0.25
G = UP + 0.25
H = U + 0.25
COLUMNS = []   # (x, z, level): pillars, kept clear by the decor and the junk (none yet: the works' look is step 6)

# The Works (level 1). 5 Gatehouse Tunnel: two anvils swing on chains along it (out of step: time your run).
# (A bolt in a chain drops its anvil for good.)
# F1077 (owner, Dec 2): not in one straight line: each hangs off to one side, the next to the other, so you weave
# between them (no walking past along one wall).
# F1077 2nd round (owner, Dec 2: "now they're all on the sides, I don't need to dodge them; they clip into the other
# room"): they swung ALONG the tunnel, so the middle stayed free and they poked out of both ends. Now three hang in
# the middle and swing ACROSS it (yaw 90; their girders run along the ceiling, end to end, inside the tunnel), only
# 20 degrees each way so the anvil never goes into a wall: at the far side of its swing it still reaches the wall
# you hug, so you must time each one (out of step).
# F1258 (owner, Dec 8: "far too slowly and hang too far apart"): four, 2.9 m apart (were three, 4.15 m), a whole swing
# in 1.7 s (was 3.4). Their girders now overlap end to end: every other one sits 3 cm east and 3 cm lower (no shimmer).
for i, (z, ph) in enumerate(((58.15, 0.0), (61.05, 0.55), (63.95, 1.1), (66.85, 0.3))):
	off = 0.03 if i % 2 else 0.0
	prop("dungeon/trap_swing_anvil.glb", 60.0 + off, F - off, z, 90.0, role="trap", phase=ph, max=20.0, period=1.7,
		label="Swinging anvil (shoot its chain)" if i == 0 else "")

# 2 Yard: Bone Rots among the old carts; bear jaws in the dust.
pack("tunnel_rat", "yard", 60.0, 77.0, 9, avoid=[(57.4, 76.2), (62.8, 73.6)])
prop("dungeon/trap_bear_jaws.glb", 57.4, F - 0.01, 76.2, 40.0, role="trap", label="Bear jaws (a rusty glint in the dust)")
prop("dungeon/trap_bear_jaws.glb", 62.8, F - 0.01, 73.6, 160.0, role="trap")

# 3 Clerk's Office: a chest; the loose stone (44-46, 76-78) hides a buried chest.
chest("chest_small", 43.0, 73.0, 90.0, "Clerk's chest")
# F1257 (owner, Dec 8: "the chest stands on the stone floor patch and faces the wrong way"): off the loose stone,
# its back on the south wall, facing into the room (it faced the west wall).
chest("chest_small", 45.0, 79.1, 180.0, "Buried chest (under the loose stone)", True, "buried")

# 4 Toolroom: Hollow Miners among the racks; a chest. 30 Smithy Nook: a tiny forge, a chest.
for x, z, yaw in [(72.4, 73.6, 120.0), (76.4, 78.4, 250.0), (75.6, 74.0, 200.0)]:
	creature("lost_miner", x, z, yaw)
chest("chest_small", 71.0, 79.0, 90.0, "Toolroom chest")
chest("chest_small", 81.0, 77.0, 270.0, "Smithy nook chest")

# 6 Great Anvil Hall: the broken giant anvil in the middle (step 6, owner Dec 1: "huge, climbable"; 10 m long, its two
# halves 2.5 m and ~2.3 m high, a rubble step and a fallen chunk up its south side: DungeonBuild.BOXES). The ways
# through the hall go round it. Hollow Miners round it, the Slag Throwers up on its two halves.
ANVIL = (59.5, 45.5)
ANVIL_TOP = {"heel": (-2.6, 2.5), "horn": (2.0, 2.33)}   # (x from the anvil's middle, top over the floor)
prop("decor/hw_giant_anvil.glb", ANVIL[0], 0.25, ANVIL[1], 0.0, label="The broken giant anvil")
for x, z, yaw in [(54.0, 40.0, 30.0), (66.0, 40.0, 210.0), (60.0, 51.0, 180.0)]:
	creature("lost_miner", x, z, yaw)
# F1080 (owner, Dec 2 2nd round: "they throw ember through the big anvil, and some of them are in the big anvil"):
# off the anvil, onto the floor in the hall's two south corners, either side of the way in: open floor between them
# and you, nothing to throw through.
for x, z, yaw in ((50.6, 53.6, 135.0), (65.2, 54.2, 225.0)):
	creature("slag_thrower", x, z, yaw)

# The King's Guards (F985, owner Nov 30): old armour on display, standing still until you come close. Two flank the
# round gate to the Press Hall (gate: x 58-62 on the north wall), facing into the hall, off the way through.
# F1270 (owner, Dec 8: "the enemies all got stuck in the doorway because the big guy with the top hat blocked them"):
# they keep to this hall, so they never squeeze into the round gate after you.
# F1305 (owner, Dec 8): the Chain Warden takes the west one's place, the first of his kind (he whips his chain round
# and throws his hook; he replaces the King's Guards over time).
creature("chain_warden", 55.4, 35.2, 0.0, keeps_room=True)
creature("chain_warden", 64.6, 35.2, 0.0, keeps_room=True)   # (F1305, Dec 10: both Wardens now)

# 20 Press Hall: the great press (F984 step 3, owner Nov 30: "only way across", "bait it"). A wrecked brick wall cuts
# the hall in two along z 26 (x 52-58 and 62-68, two rows, the top row worn); the press stands in the only gap (x 58-62),
# its bait plates in front and behind (z 23.55, 28.45). Step on one, jump back, and run under while it climbs.
# MineTraps "press". 23 its alcove: a chest.
PRESS = (60.0, 26.0)
PRESS_CLEAR = [[57.4, 22.7, 62.6, 29.3], [52.0, 25.3, 68.0, 26.7]]   # (no junk on the press, its plates, the wall)
prop("dungeon/trap_press.glb", PRESS[0], 0.25, PRESS[1], 0.0, role="trap",
	label="The great press (step on its plate, jump back, run under as it climbs)")
for x in (53.0, 55.0, 57.0, 63.0, 65.0, 67.0):
	piece("wall", x, 0.0, PRESS[1], 0)
	piece("ruin_wall_worn", x, 2.0, PRESS[1], 0)
chest("chest_small", 71.0, 24.0, 270.0, "Alcove chest")

# 21 Proving Ground: the big fight (a Forge Guard, Hollow Miners, Bone Rots, Slag Throwers).
creature("forge_guard", 42.0, 24.0, 270.0)
for x, z, yaw in [(38.0, 19.0, 60.0), (46.0, 29.0, 240.0), (37.0, 29.0, 120.0)]:
	creature("lost_miner", x, z, yaw)
pack("tunnel_rat", "proving_ground", 45.0, 26.0, 8, avoid=[(42.0, 24.0), (44.0, 21.6), (39.0, 26.6), (46.0, 29.0)])
for x, z, yaw in [(44.0, 21.6, 210.0), (39.0, 26.6, 90.0)]:
	creature("slag_thrower", x, z, yaw)

# 24 The Bridge of Chains: three pendulum blades sweep across it, out of step (a blade knocks you off: into the chasm).
# A bolt in a blade's chain drops it onto the bridge. The Chain Chasm under it: 10 m down, spikes at the bottom.
# F1272 (owner, Dec 8: "add 2 more and make them swing faster"): five, 2 m apart (were three), 2.8 s a swing (was 4.2).
for x, ph in ((23.0, 0.0), (25.0, 1.1), (27.0, 2.2), (29.0, 0.55), (31.0, 1.65)):
	prop("dungeon/trap_pendulum_blade.glb", x, F, 24.0, 0.0, role="trap", phase=ph, period=2.8,
		label="Pendulum blades (they sweep you off the bridge)" if ph == 0.0 else "")
for x in range(int(PIT[1]), int(PIT[3]), 2):
	for z in range(int(PIT[2]), int(PIT[4]), 2):
		prop("dungeon/trap_spikes.glb", x + 1.0, PIT[5], z + 1.0, rng.choice([0, 90, 180, 270]), role="trap",
			label="The chain chasm (falling in kills)" if (x, z) == (26, 20) else "")

# 25 Pattern Room: Rune Callers among the casting patterns; a chest.
for x, z, yaw in [(15.0, 9.0, 60.0), (21.0, 10.0, 240.0), (18.0, 14.4, 0.0)]:
	creature("rune_caller", x, z, yaw)
chest("chest_small", 13.0, 7.0, 90.0, "Pattern room chest")

# The gear galleries (level 3). 7 Gear Walk's trough: broken gear teeth all along it (they bite: map "bites").
for z in (29.0, 31.0, 33.0, 35.0, 37.0):
	prop("dungeon/trough_gear_teeth.glb", 27.0, G - 1.0, z, rng.choice([0, 90, 180, 270]), role="trap",
		label="Broken gear teeth (they bite)" if z == 29.0 else "")

# 9 Belt Walk (F1082, owner Dec 2: no safe spot, several flails, spike pits on the edges): three spiked flails in a
# zig-zag, their balls crossing each other's paths 30 degrees out of step (worked out so balls, chains and posts never
# meet: 0.9 m to spare), spiked collars on their posts. A hit throws you far, maybe into the spike pits round the edge.
for i, (x, z) in enumerate([(23.0, 18.0), (26.8, 20.0), (23.0, 22.8)]):
	prop("dungeon/trap_spiked_flail.glb", x, G, z, 0.0, role="trap", phase=round(0.2 * i, 2),
		label="Spiked flails (shoot a chain to stop one)" if i == 0 else "")
_rng_pit = random.Random(1082)   # (their own dice: the main dice stay as they were)
for (x, z, lvl) in sorted(PIT_CELLS):
	prop("dungeon/trap_spikes.glb", x + 1.0, G - 1.0, z + 1.0, _rng_pit.choice([0, 90, 180, 270]), role="trap",
		label="Spike pits (they bite)" if (x, z) == (18, 20) else "")

# 8 Gearworks: Bone Rots and Rune Callers among the broken gears.
pack("tunnel_rat", "gearworks", 24.0, 45.0, 8, floor=UP, avoid=[(28.4, 43.4), (30.0, 46.4)])
for x, z, yaw in [(28.4, 43.4, 200.0), (30.0, 46.4, 270.0)]:
	creature("rune_caller", x, z, yaw, floor=UP)

# 11 Oil Store: Bone Rots among the oil jars; 12 the Oil Vault behind its cracked west wall.
pack("tunnel_rat", "oil_store", 14.0, 46.0, 8, floor=UP, gap=1.3)
chest("chest_small", 7.0, 46.0, 90.0, "The oil vault's chest (always)", True, "vault", y=G)

# 10 Gearmaster's Loft: the Gearmaster (the Gear Key on him).
creature("gearmaster", 39.0, 16.0, 270.0, floor=UP)
# F1083 (owner, Dec 2): a King's Guard with him. F1104 (owner, Dec 2 2nd round: "the hardest boss ever"): only one
# (was one each side).
creature("forge_golem", 36.0, 12.6, 270.0, floor=UP)

# The undercroft (level 2). 14 Furnace Undercroft: Drifting Shades among the cold furnaces.
# F1085 (owner, Dec 2: "ghosts are hard to beat"): 2 Drifting Shades + the King's Guard (was 3 + 1).
for x, z, yaw in [(92.0, 40.0, 30.0), (93.0, 49.0, 150.0)]:
	creature("ghost_a", x, z, yaw, floor=U)
for x, z in [(98.8, 37.2), (96.0, 40.0)]:   # Soot Moths in the north-east corner (the channel door: x 92-96)
	creature("soot_moth", x, z, 315.0, floor=U, up=3.0)  # a King's Guard in the north-east corner (the channel door: x 92-96)
# Tipping braziers hang over the way through: walk under one and it creaks, then tips its burning coals in front of
# it (step back!). A bolt tips it early.
for x, z, yaw in [(90.5, 46.0, 90.0), (94.0, 40.0, 0.0), (97.5, 48.5, 270.0)]:
	prop("dungeon/trap_tipping_brazier.glb", x, H, z, yaw, role="trap",
		label="Tipping brazier (it creaks: step back)" if z == 40.0 else "")

# 18 Rest Shrine: the healing basin on the south wall.
prop("decor/healing_fountain.glb", 94.0, H + 0.01, 60.4, 180.0, role="heal", label="Healing basin")
lights.append([94.0, U + 1.6, 60.4])

# 15 Molten Hall: the channel across the middle (falling in kills); Wrathful Shades on the far (north) side.
for x, z, yaw in [(90.0, 20.0, 180.0), (99.0, 21.0, 180.0)]:
	creature("ghost_b", x, z, yaw, floor=U, near=10.5)  # F1086: they wake as you come up to the channel and float over it
creature("chain_warden", 100.8, 32.8, 315.0, floor=U, near=8.0)  # a King's Guard on the near (south) bank's east end (F1086: wakes as you come in)
# The drop plank stands on the far bank, held up by a chain: shoot the chain and it falls across as the bridge.
prop("dungeon/trap_plank_drop.glb", 95.0, H, 23.9, 0.0, role="trap", label="Plank on a chain (shoot the chain)")
# (F1086, owner Dec 2: "the pit should have spikes"): iron stakes stand up out of the molten channel all along it.
for x in range(int(QUENCH[1]), int(QUENCH[3]), 2):
	for z in (QUENCH[2] + 1.0, QUENCH[4] - 1.0):
		prop("dungeon/trap_spikes.glb", x + 1.0, QUENCH[5], z, rng.choice([0, 90, 180, 270]), role="decor")
# (F1101, owner Dec 2: "still no spikes"): they stood in a black, floorless, unlit trench 2 m down, so nobody saw them.
# Now glowing molten metal fills the bottom (as in Emberdeep's Quench Hall) and lamps light it: the dark stakes
# stand out against the glow. (Own dice: the hall's other pieces keep their places.)
_rng_melt = random.Random(1101)
for x in range(int(QUENCH[1]), int(QUENCH[3]), 2):
	for z in range(int(QUENCH[2]), int(QUENCH[4]), 2):
		prop("dungeon/molten_pool.glb", x + 1.0, QUENCH[5], z + 1.0, _rng_melt.choice([0, 90, 180, 270]), role="trap",
			label="The molten channel (falling in kills)" if (x, z) == (94, 24) else "")
for x in (89.0, 95.0, 101.0):
	lights.append([x, QUENCH[5] + 1.2, 26.0])

# 17 Slag Cellar: Bone Rots; the tripwire runs south across the cellar from the dart hole in the north wall.
pack("tunnel_rat", "slag_cellar", 79.0, 21.5, 8, floor=U, gap=1.3, avoid=[(81.12, 19.0)])
prop("dungeon/tripwire_iron.glb", 81.12, U + 0.24, 19.0, 90.0, role="trap", label="Tripwire (step over it, or cut it)",
	stretch=round(10.0 - 0.3, 2))
# (F1089, owner Dec 2: "no pressure plate, so it can't go off"): a cracked plate 2.6 m out in front of the dart hole too.
prop("dungeon/trap_dart_plate.glb", 81.12, U - 0.01, 16.6, 0.0, role="trap", label="Cracked floor plate", fires=True)
# The hidden boulder fills the gap to the Slag Nook (west wall, z 16-20); the chest on the spike holes waits behind it
# (the clue: holes in the floor; shoot it first).
prop("cave/boulder_round.glb", 76.4, U, 18.0, 30.0, scale=2.4, role="secret", label="Hidden boulder (hit it)")
prop("dungeon/trap_chest_spikes.glb", 73.4, U, 18.0, 90.0, role="trap", label="Spike holes round the chest")
chest("chest_small", 73.0, 18.0, 90.0, "The slag-men's chest (always): shoot it first", True, "buried", y=U + 0.24)

# 16 Smelter's Hall: the Smeltwarden (the Hammer Key on him) and two Bearded Shades; the portcullis drops behind you.
creature("smeltwarden", 114.0, 20.0, 270.0, floor=U)
for x, z, yaw in [(110.0, 15.0, 240.0), (117.0, 25.0, 300.0)]:
	creature("ghost_c", x, z, yaw, floor=U)

# 22 Ore Stair: loose bricks over the steps (cracks and dust): shoot them down, or run under them.
for x, z, m, fl in [(17.0, 31.0, "trap_drip_fat", -3.0), (18.8, 33.4, "trap_drip_cluster", -5.0), (17.4, 35.2, "trap_drip_thin", -7.0)]:
	top = SP[space_of(int(x) // 2 * 2, int(z) // 2 * 2, 2)[0]]
	prop("dungeon/%s.glb" % m, x, top[5] + top[6] + GAP + 0.1, z, rng.choice([0, 120, 240]), role="trap", tilt=180.0, floor=fl,
		warn=0.35, fall=0.45, label="Loose bricks overhead (cracks and dust)" if m == "trap_drip_fat" else "")

# 26 Antechamber: Bone Rots in rows, two Drifting Shades.
pack("tunnel_rat", "antechamber", 18.0, 44.6, 9, floor=U, avoid=[(18.0, 47.0), (18.0, 51.4)])
for x, z, yaw in [(18.0, 47.0, 0.0), (18.0, 51.4, 180.0)]:
	creature("ghost_a", x, z, yaw, floor=U)

# 27 Quiet Forge: the healing basin before the last fight (west wall).
prop("decor/healing_fountain.glb", 1.6, H + 0.01, 48.0, 90.0, role="heal", label="Healing basin")
lights.append([1.6, U + 1.6, 48.0])

# 28 Masterwork Hall: the Master of the Works (the middle kept clear).
creature("master_of_works", 18.0, 68.0, 0.0, floor=U)
# F1094 (owner, Dec 2): a couple of King's Guards with him.
for x in (13.0, 18.0, 23.0):   # F1305 (Dec 10): Soot Moths instead of the King's Guards
	creature("soot_moth", x, 72.0, 0.0, floor=U, up=3.0)

# 31 Masterwork Treasury (behind the portcullis that lifts when the Master falls): the recipe stand on the north wall,
# the big chest by the east wall. (Dec 8: stand faces into the room, yaw 0; it faced the wall like F1255.)
RECIPE_STAND = {"pos": [37.0, H, 68.6], "yaw": 0.0, "page": "scroll_hammerfall", "kind": "recipe_stand"}
prop("dungeon/recipe_stand.glb", 37.0, H, 68.6, 0.0, role="loot", label="Recipe stand (same recipe every time)")
prop("dungeon/recipe_scroll.glb", 37.0, H + 0.90, 68.6 + 0.007, 0.0, role="loot", tilt=20.0)
chest("chest_copper", 41.0, 74.0, 270.0, "The Master's chest (always)", True, "big", y=H)

# 29 The chain hoist: a 4 x 4 platform in the shaft; it waits at the bottom and rises 10 m when a dwarf stands on it
# (DungeonBuild: the lift). At the top the barred gate's lever (above) lets you out. (Its chains and hammer
# counterweight: step 6.)
LS = SP["hoist_shaft"]
LIFT = {"pos": [(LS[1] + LS[3]) / 2.0, LS[5], (LS[2] + LS[4]) / 2.0], "rise": float(LIFT_SHAFT_H), "size": LS[3] - LS[1]}

# --- 4b. Decor from the catalogue (step 6, Dec 1: grand but wrecked): the works' machines, racks and boards where the
# catalogue puts them (DECOR-CATALOG.md, hw_), the wrecked giants (dungeon_hammerfall_wreck.py). Nothing in the
# Masterwork Hall (the Master's leap and shock ring need all of it) or on the paths and stairs. ---
sys.path.insert(0, str(Path(__file__).resolve().parent))
import decor  # noqa: E402
import junk  # noqa: E402

LEVELS = (1, 2, 3)


def _d(n):
	return "decor/%s.glb" % n



W = decor.wall
DECOR = [
	# 1 Works Gate (x 52-68, z 84-96): the shift board and the shift whistle on the east wall (the hoist gate is west).
	("hw_shift_board", "works_gate", W(_d("hw_shift_board"), "e", 68, 93.8), 0.5),
	("hw_signal_whistle", "works_gate", W(_d("hw_signal_whistle"), "e", 68, 87.0)),
	# 2 Yard (x 52-68, z 70-82): the chain hoist on the north wall (no room for its snapped chain: walk lines), a hook rail, the
	# ingot cart and the ingot pallet on the east wall, the derailed cart in the south-west corner, plate on skids.
	("hw_chain_hoist", "yard", W(_d("hw_chain_hoist"), "n", 70, 65.6)),
	("hw_chain_hook_wall", "yard", W(_d("hw_chain_hook_wall"), "n", 70, 54.6), 0.4),
	("hw_ingot_cart", "yard", W(_d("hw_ingot_cart"), "e", 68, 80.6)),
	("hw_ingot_stack", "yard", W(_d("hw_ingot_stack"), "e", 68, 72.0)),
	("hw_derailed_cart", "yard", decor.corner(_d("hw_derailed_cart"), "s", 82, "w", 52)),
	("hw_plate_stack", "yard", W(_d("hw_plate_stack"), "s", 82, 65.6)),
	# 3 Clerk's Office (x 42-50, z 72-80): the shift board on the west wall.
	("hw_shift_board", "clerks_office", W(_d("hw_shift_board"), "w", 42, 77.6), 0.5),
	# 4 Toolroom (x 70-78, z 72-80): the parts rack on the back wall, the tool board and the spare shaft opposite.
	("hw_parts_rack", "toolroom", W(_d("hw_parts_rack"), "n", 72, 74.4)),
	("hw_tool_board", "toolroom", W(_d("hw_tool_board"), "s", 80, 73.4), 0.4),
	("hw_spare_shaft", "toolroom", W(_d("hw_spare_shaft"), "n", 72, 76.8)),
	# 30 Smithy Nook (x 78-82, z 74-78): the rivet brazier in the back corner.
	("hw_rivet_brazier", "smithy_nook", decor.corner(_d("hw_rivet_brazier"), "n", 74, "e", 82)),
	# 6 Great Anvil Hall (x 48-72, z 34-56): the giant anvil in the middle (a prop of its own, below), the trip hammer on
	# the west wall and the jammed one on the east wall, the hammer heads on the west wall, the sunk gear in the south-east
	# corner.
	("hw_trip_hammer", "great_anvil_hall", W(_d("hw_trip_hammer"), "w", 48, 52.4)),
	("hw_jammed_hammer", "great_anvil_hall", W(_d("hw_jammed_hammer"), "e", 72, 39.5)),
	("hw_hammer_head_rack", "great_anvil_hall", W(_d("hw_hammer_head_rack"), "w", 48, 39.0), 0.4),
	("hw_giant_gear_sunk", "great_anvil_hall", decor.mid(_d("hw_giant_gear_sunk"), 68.8, 53.0, 200.0)),
	# 8 Gearworks (x 20-32, z 40-52, up): the leaning giant gear on the south wall, the fallen one flat on the floor beside
	# it, the gear train in the south-west corner, the signal levers by the way in from the Gear Walk.
	("hw_giant_gear_leaning", "gearworks", W(_d("hw_giant_gear_leaning"), "s", 52, 24.4)),
	("hw_giant_gear_fallen", "gearworks", decor.mid(_d("hw_giant_gear_fallen"), 28.8, 49.2, 15.0)),
	("hw_gear_train", "gearworks", decor.corner(_d("hw_gear_train"), "s", 52, "w", 20)),
	("hw_signal_lever_wall", "gearworks", W(_d("hw_signal_lever_wall"), "n", 40, 27.4), 0.2),
	# 10 Gearmaster's Loft (x 32-44, z 10-22): spare gears on the back wall.
	("hw_gear_wall", "gearmasters_loft", W(_d("hw_gear_wall"), "n", 10, 36.0), 0.2),
	# 9 Belt Walk (x 18-30, z 14-26): the belt drum board on the west wall, well outside the flail's ring.
	("hw_belt_pulley_wall", "belt_walk", W(_d("hw_belt_pulley_wall"), "w", 18, 16.0), 0.1),
	# 11 Oil Store (x 10-18, z 42-50): the grease shelf on the north wall (the cracked wall is west).
	("hw_grease_shelf", "oil_store", W(_d("hw_grease_shelf"), "n", 42, 14.0), 0.4),
	# 20 Press Hall (x 52-68, z 18-32): the overseer's platform and the line shaft on the north wall behind the press,
	# hammer heads on the west wall on the near side.
	("hw_overseer_platform", "press_hall", W(_d("hw_overseer_platform"), "n", 18, 54.6)),
	("hw_line_shaft", "press_hall", W(_d("hw_line_shaft"), "n", 18, 64.0)),
	("hw_hammer_head_rack", "press_hall", W(_d("hw_hammer_head_rack"), "e", 68, 30.0), 0.4),
	# 21 Proving Ground (x 34-50, z 16-32): plate anvils in a row along the north side, the shears at its end, plate.
	("hw_plate_anvil", "proving_ground", decor.mid(_d("hw_plate_anvil"), 36.0, 18.4, 10.0)),
	("hw_plate_anvil", "proving_ground", decor.mid(_d("hw_plate_anvil"), 41.6, 18.2, -8.0)),
	("hw_plate_shears", "proving_ground", W(_d("hw_plate_shears"), "e", 50, 18.4)),
	("hw_plate_stack", "proving_ground", W(_d("hw_plate_stack"), "s", 32, 42.0)),
	# 25 Pattern Room (x 12-24, z 6-18): the broken cog on its trestle by the west wall.
	("hw_broken_cog", "pattern_room", W(_d("hw_broken_cog"), "w", 12, 14.5)),
	# 14 Furnace Undercroft (x 88-100, z 36-52, under): the dry water wheel, the sluice and the flume on the back wall.
	("hw_wheel_trough", "furnace_undercroft", W(_d("hw_wheel_trough"), "e", 100, 42.6)),
	("hw_sluice_gate", "furnace_undercroft", W(_d("hw_sluice_gate"), "e", 100, 44.9)),
	("hw_flume_trough", "furnace_undercroft", W(_d("hw_flume_trough"), "e", 100, 46.6)),
	# 31 Masterwork Treasury (x 32-42, z 68-78): an ingot pallet on the side wall.
	("hw_ingot_stack", "masterwork_treasury", W(_d("hw_ingot_stack"), "n", 68, 39.6)),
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
	dw = [_dxz(p) for p in pieces if p["id"] == "doorway" and _plvl(p) == l]
	return dw + [_dxz(p) for p in props if p["model"] in ("dungeon/entrance_stone.glb", "dungeon/wall_cracked.glb")
		and _plvl(p) == l]


def _things(l):
	t = [_dxz(c) for c in chests if _plvl(c) == l] + [_dxz(p) for p in props if "lever" in p["model"] and _plvl(p) == l]
	return t + ([(RECIPE_STAND["pos"][0], RECIPE_STAND["pos"][2])] if l == 2 else [])


def _traps(l, hung=False):   # (hung: for the wall decor, the spike pits' spikes 1 m under it don't count)
	return [_dxz(p) for p in props if p["role"] in ("trap", "secret") and p["model"] not in _flatj and _plvl(p) == l
		and not (hung and p["model"] == "dungeon/trap_spikes.glb" and (int(p["pos"][0]) // 2 * 2, int(p["pos"][2]) // 2 * 2, 3) in PIT_CELLS)]


def _doors(l):
	return _doorways(l) + [_dxz(p) for p in props if p["role"] == "door" and "lever" not in p["model"] and _plvl(p) == l]


_problems = []
for l in LEVELS:
	_obst = [(p["pos"][0], p["pos"][2], max(junk.size(p["model"])[:2]) / 2, 0.0, decor.height(p["model"])) for p in props
		if p["role"] in ("decor", "heal") and p["model"] not in _flatj and _plvl(p) == l]
	_obst += [(p["pos"][0], p["pos"][2], 0.4, 1.0, 2.4) for p in props if p["role"] == "light" and _plvl(p) == l]
	_obst += [(c["pos"][0], c["pos"][2], 0.5, 0.0, 1.5) for c in creatures if _plvl(c) == l]
	_pr, _ = decor.check(_items[l], _cells_l[l], junk.walk_lines(_spaces_l[l], _group, _cells_l[l], _doorways(l)),
		doors=_doors(l), things=_things(l), traps=_traps(l, True), obstacles=_obst)
	_problems += _pr
if _problems:
	sys.exit("decor breaks the placement rules:\n  " + "\n  ".join(_problems))
for l in LEVELS:
	props += decor.props(_items[l], lambda g: SP[g][5])

# --- 4c. Junk: a giant works long left: slag, broken tools, bones, dropped torches, crates, fallen brick
# (tools/dungeons/junk.py; tests/test_dungeon_junk.gd). (The full grand-but-wrecked look is step 6.)
WORKS = ["bones", "tools", "slag", "rubble_brick", "rubble_brick", "torch_dropped", "furn_bucket_metal"]
JUNK_THEMES = {
	"works_gate": ["bones", "rubble_brick", "torch_dropped", "lantern"],
	"yard": WORKS + ["furn_crate_iron"],
	"clerks_office": ["candles", "furn_bookcase", "bones", "rags"],
	"toolroom": WORKS + ["furn_crate_iron", "furn_whetstone"],
	"smithy_nook": ["tools", "slag", "furn_anvil_log"],
	"gatehouse_tunnel": ["rubble_brick", "bones", "torch_dropped"],
	"great_anvil_hall": WORKS + ["furn_anvil_log"],
	"gearworks": WORKS,
	"gear_walk": ["rubble_brick", "bones"],
	"belt_walk": ["tools", "rubble_brick", "bones"],
	"gearmasters_loft": ["tools", "candles", "bones"],
	"oil_store": ["furn_bucket_wood", "rubble_brick", "bones", "urns"],
	"oil_vault": ["urns", "candles"],
	"furnace_undercroft": WORKS,
	"rest_shrine": ["bedroll_rotten", "candles", "meal", "rags"],
	"molten_hall": ["slag", "bones", "furn_bucket_wood", "torch_dropped"],
	"slag_cellar": ["slag", "slag", "bones", "rubble_brick"],
	"smelters_hall": ["slag", "bones", "tools", "torch_dropped"],
	"press_hall": ["rubble_brick", "bones", "tools"],
	"proving_ground": WORKS + ["furn_weapon_stand"],
	"bridge_end": ["bones", "rubble_brick"],
	"pattern_room": ["candles", "tools", "furn_crate_iron", "bones"],
	"antechamber": ["bones", "rubble_brick", "torch_dropped"],
	"quiet_forge": ["candles", "candles", "urns"],
	"masterwork_hall": ["slag", "bones", "tools", "torch_dropped"],
	"masterwork_treasury": ["candles", "furn_crate_iron"],
}
_jcounts = {}
for g in JUNK_THEMES:
	_floor = [c for c, v in cells.items() if v == g]
	_lv = level(g)
	_there = sum(1 for p in props if p["role"] in ("decor", "light", "heal") and p["model"] not in _flatj
		and SP[g][5] - 0.5 < p["pos"][1] < SP[g][5] + 1.0 and cells.get((*junk.cell_of(p["pos"][0], p["pos"][2]), _lv)) == g)
	_there += sum(1 for c in chests if cells.get((*junk.cell_of(c["pos"][0], c["pos"][2]), _lv)) == g)
	_jcounts[g] = max(2, round(1.8 * len(_floor) * 4 / 10) - _there)
for l in LEVELS:
	_new = junk.place_junk(
		_spaces_l[l], _group, _cells_l[l], lambda g, l=l: SP[g][5] if g in SP else {1: 0.0, 2: U, 3: UP}[l],
		{r for r in JUNK_THEMES if level(r) == l}, JUNK_THEMES,
		doors=_doors(l), path_doors=_doorways(l), things=_things(l), traps=_traps(l),
		furniture=[(p["pos"][0], p["pos"][2], max(junk.size(p["model"])[:2]) / 2) for p in props
			if p["role"] in ("decor", "light", "heal") and p["model"] not in _flatj and _plvl(p) == l],
		keep_off=PRESS_CLEAR if l == level("press_hall") else (), seed=11013, skip={"entry"}, counts={r: n for r, n in _jcounts.items() if level(r) == l},
	)

	def _ok(j):   # (no junk on a stair or its foot, an open cell, the lift, or near the channel)
		x, z = j["pos"][0], j["pos"][2]
		k = (*junk.cell_of(x, z), l)
		if k not in cells or cells[k] in NATURAL or k in OPEN or k in PLANKS:
			return False
		return not any(SP[n][1] - 0.8 < x < SP[n][3] + 0.8 and SP[n][2] - 0.8 < z < SP[n][4] + 0.8 and level(n) == l
			for n in NOT_ROOMS)
	props += [j for j in _new if _ok(j)]

# F1095 (owner, Dec 2: "the lantern at the very end faces the wall: turn it 180°"): the dropped lantern by the lift top.
for _p in props:
	if _p["model"] == "dungeon/junk_lantern.glb" and _p["role"] == "junk" and abs(_p["pos"][0] - 56.4) < 0.5 and abs(_p["pos"][2] - 90.9) < 0.5:
		_p["yaw"] = 170.0  # F1276 (owner, Dec 8: 63.2 and 243.2 both face a wall): its broken front (+Z) faces the way in, north

# --- Write it out. ---
import brick_variety  # noqa: E402
brick_variety.vary(pieces, props)  # F1269: about 1 plain brick wall in 4 mossy or with a barred window
missing = sorted({p["model"] for p in props if not (ROOT / "assets/models" / p["model"]).exists()} |
	{c["model"] for c in creatures if not (ROOT / "assets/models" / c["model"]).exists()} |
	{"build/%s__%s.glb" % (p["id"], p["mat"]) for p in pieces if not (ROOT / ("assets/models/build/%s__%s.glb" % (p["id"], p["mat"]))).exists()})
if missing:
	sys.exit("missing models: %s" % missing)
plan = {"name": "The Hammerfall Works", "map": "hammerfall", "pieces": pieces, "props": props, "creatures": creatures,
	"chests": chests, "lights": lights, "fires": grand_entrance.fires(props), "recipe_stand": RECIPE_STAND, "lift": LIFT}
out = ROOT / "blueprints/dungeons/the_hammerfall_works.json"
out.write_bytes(json.dumps(plan, indent=0, separators=(",", ":")).encode("utf-8"))
print("WROTE %s: %d pieces, %d props, %d creatures, %d chests, %d junctions, %d lights" % (out.name,
	len(pieces), len(props), len(creatures), len(chests), len(junctions), len(lights)))
