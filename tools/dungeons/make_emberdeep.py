# Emberdeep Forge (dungeon map 10): every brick piece, stair, trap, chest and skeleton, laid out on the dungeon's rooms
# (read from src/world/dungeon_map.gd's EMBERDEEP, so the rock and the pieces always match).
#   python tools/dungeons/make_emberdeep.py   -> blueprints/dungeons/emberdeep_forge.json (the game builds from it)
# Positions are the dungeon's own metres (x right, z toward the cave, y up), like DungeonMap. The plan:
# docs/design/zone1-dungeons/10-emberdeep-forge.md + 2026-11-28-emberdeep-decisions.md (owner, Nov 28, F982: sooty but
# solid Hearthbrick; skeletons, Slag Throwers, Forge Guards; the Forge Foreman boss). Three levels going DOWN: the forge
# halls at 0, the cooling halls at COOL = -10, the deep furnace at FURNACE = -20. The way down: the Coal Chute (a 10 m drop
# onto coal) or the Deep Stair (two flights of five 2 m steps); the Back Stair climbs from the cooling halls to the Great
# Door. The way out: the Ember Lift, a platform that rises 20 m from the lift shaft to the room behind the barred gate.
# Step 1 of the decisions file: rooms, stairs, chute, lift, monsters, the old traps. (The forge traps: step 2.)
import json, math, random, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = (ROOT / "src/world/dungeon_map.gd").read_text(encoding="utf-8").split("const EMBERDEEP")[1].split("\n}\n")[0]
C, D = -10.0, -20.0  # DungeonMap.COOL, DungeonMap.FURNACE
SPACES = []
for m in re.findall(r'\["(\w+)",([^\]]*)\]', SRC):
	if '"' in m[1]:
		continue  # (a list of names, not a space)
	SPACES.append([m[0]] + [float(eval(v.split("#")[0], {"COOL": C, "FURNACE": D})) for v in m[1].split(",")])
SP = {s[0]: s for s in SPACES}
MOUTH_X, MOUTH_Z = 38.0, 90.0
CAVE_Z = MOUTH_Z + 4.0  # the round door at the end of the way in (DungeonMap.FACE)
GAP = 0.5               # DungeonMap.GAP: the rock stands this far behind the wall lines
rng = random.Random(10021)

NOT_ROOMS = {"quench_channel"}   # a space that is no floor cells of its own (you fall into it)
GROUP = {}
for n in ("back_foot", "back_a", "back_b", "back_c", "back_d", "back_e"):
	GROUP[n] = "back_stair"
for n in ("deep_a", "deep_b", "deep_c", "deep_d", "deep_e", "deep_landing"):
	GROUP[n] = "deep_stair"
for n in ("deep_f", "deep_g", "deep_h", "deep_i", "deep_j", "deep_foot"):
	GROUP[n] = "deep_stair2"
NATURAL = {"back_stair", "deep_stair", "deep_stair2"}   # rock overhead (no brick ceiling): the stairs
# The stairs: cell (x, z, level) -> (its bottom, rot). A straight stair piece climbs 2 m over its 2 m cell, from its
# front (+z at rot 0) to its back; rot 1 turns the front to +x.
STAIRS = {}
for x in (8, 10):    # the Back Stair: up north from its foot (z 56) to the Great Door (z 46)
	for i, z in enumerate((54, 52, 50, 48, 46)):
		STAIRS[(x, z, 2)] = (C + 2.0 * i, 0)
for z in (26, 28):   # the Deep Stair: down east from the bridge's end (x 48) to the landing (x 58), on down to its foot (x 72)
	for i, x in enumerate((48, 50, 52, 54, 56)):
		STAIRS[(x, z, 2)] = (-2.0 - 2.0 * i, 1)
	for i, x in enumerate((62, 64, 66, 68, 70)):
		STAIRS[(x, z, 3)] = (C - 2.0 - 2.0 * i, 1)
# Junctions between rooms of different levels (the stairs' tops, the chute's mouth): open like any other doorway.
CROSS = {("back_stair", "great_door"), ("deep_stair", "bridge_end"), ("deep_stair", "deep_stair2"),
	("coal_chute", "coal_store")}
NO_PIECES = {(56, 62, 1), (56, 64, 1)}   # the Coal Store's nook: bare rock behind the hidden boulder
DARK = {"entry", "ash_door", "coal_door", "coal_nook", "coal_chute", "dorm_door", "anvils_door", "ramp_alcove", "deep_alcove",
	"coal_cellar", "cool_door", "sort_door", "collapsed_tunnel", "rubble_way", "office_door", "rest_door", "gallery_door", "slag_door",
	"study_door", "shrine_door", "heart_door", "forge_lock", "lift_walk", "lift_shaft", "lift_top", "back_stair",
	"deep_stair", "deep_stair2", "crucible_pit"}
DOOR_SCALE = 1.5   # the round doorway at 1.5x: a hole about 2 m wide and 2.6 m high
# Sooty but solid (owner): the brick mostly whole, cracked here and there (worn about 1 in 5), no fallen tops or ceilings.
WORN = 0.2

# The Crucible Pit (x 32-42, z 22-34): its own cells on a 4th level (the pit's walls, from its bottom up to the bridge's
# ceiling). The bridge (z 26-30) runs over its middle: no side walls there; under the bridge's ends only walls up to 0.
PIT = SP["crucible_pit"]
BRIDGE_Z = (26.0, 30.0)
# The Ember Lift: the shaft (level 3) is open up into the lift room (level 1) behind the barred gate: no ceiling over the
# shaft, no floor in the lift room (the platform is the floor), and the shaft's walls stop at 0 (the room's go on up).
LIFT_SHAFT_H = 20


def level(name):
	g = GROUP.get(name, name)
	if g in ("back_stair", "deep_stair") or name == "coal_chute":
		return 2   # (the stairs' and the chute's tops reach the level above)
	if g == "deep_stair2":
		return 3
	if name == "crucible_pit":
		return 4   # (the pit's own cells: it hangs under the level-1 bridge)
	f = SP[name][5]
	return 1 if f > -5.0 else 2 if f > -15.0 else 3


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


def r3(v):
	return [round(float(c), 3) for c in v]


def piece(pid, x, y, z, rot, scale=1.0, mat="clay_brick"):
	pieces.append({"id": pid, "mat": mat, "pos": r3((x, y, z)), "rot": rot, **({"scale": scale} if scale != 1.0 else {})})


def prop(model, x, y, z, yaw=0.0, scale=1.0, role="decor", label="", tilt=0.0, **extra):
	props.append({"model": model, "pos": r3((x, y, z)), "yaw": round(yaw, 1), "scale": scale, "role": role, "label": label,
		**({"tilt": tilt} if tilt else {}), **extra})


# (The Slag Throwers, the Forge Guards and the Foreman wear the miners' bodies for now: their looks are step 3.)
CREATURE_MODEL = {"lost_miner": "creatures/lost_miner_frost.glb", "tunnel_rat": "creatures/tunnel_rat_soot.glb",
	"slag_thrower": "creatures/slag_thrower.glb", "forge_guard": "creatures/forge_guard.glb",
	"forge_foreman": "creatures/forge_foreman.glb", "soot_moth": "monsters/soot_moth_v0.glb",
	"forge_golem": "monsters/forge_golem_v0.glb", "chain_warden": "creatures/foreman.glb"}
for n in (1, 2, 3, 4):  # the King's Guards (F985): the game dresses them itself (KingsGuard); the plan's stand-in model
	CREATURE_MODEL["kings_guard_%d" % n] = "creatures/foreman.glb"


def creature(kind, x, z, yaw=0.0, floor=0.0, wake=None, up=0.25):
	creatures.append({"kind": kind, "model": CREATURE_MODEL[kind], "pos": r3((x, floor + up, z)), "yaw": yaw, "scale": 1.0,
		"floor": floor, **({"wake": wake} if wake else {})})


def pack(kind, room, cx, cz, n, floor=0.0, avoid=(), gap=1.4, margin=1.2):
	"""F1076 (owner, Dec 2; here F1238/F1239, Dec 8): small skeletons come in packs of 8-10 (as make_hammerfall.py).
	`n` of `kind` round (cx, cz), about `gap` apart, in rings outwards, all inside `room` (kept `margin` off its walls)
	and over 1 m from each `avoid` (x, z) spot."""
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


# The Dorm's loose stone hides a buried chest.
# (F1055, owner Dec 2: the chest stood "on a patch of grey stone, not the brick": the loose slab is cracked brick now.)
SPECIAL_FLOOR = {(4, 78, 1): "floor_crumbling_brick"}
# The Quench Hall's molten channel (x 20-24) runs across the whole hall: open, except a narrow beam (z 53); the plank
# bridge on a chain (z 48-50) stands on the west bank until you shoot it down (step 2). The lift room: open (the
# platform). The pit: open.
QUENCH = SP["quench_channel"]
PLANKS = set()
OPEN = {(x, z, 2) for x in (20, 22) for z in range(int(QUENCH[2]), int(QUENCH[4]), 2)} - PLANKS
OPEN |= {(42, 74, 1), (44, 74, 1), (42, 76, 1), (44, 76, 1)}
OPEN |= {k for k, g in cells.items() if g == "crucible_pit"}
NO_CEILING_CELLS = {k for k, g in cells.items() if g == "lift_shaft"} | \
	{k for k, g in cells.items() if g == "crucible_pit" and BRIDGE_Z[0] <= k[1] < BRIDGE_Z[1]}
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
for x in (20.0, 22.0):   # the narrow beam over the channel (1 m in from the bridge)
	piece("beam", x + 1.0, C, 53.0, 0, mat="plank_root")

# --- 2. Walls round every room (rock behind them) and doorways where two spaces meet. ---
DIRS = [((-2, 0), "w"), ((2, 0), "e"), ((0, -2), "n"), ((0, 2), "s")]
INWARD_YAW = {"w": 90.0, "e": 270.0, "n": 0.0, "s": 180.0}  # a wall model's front (+z) turned to face into the room
junctions = {}
rock_edges = []
for (x, z, lvl), g in cells.items():
	if (x, z, lvl) in NO_PIECES:
		continue
	for (dx, dz), side in DIRS:
		if g == "crucible_bridge" and PIT[1] <= x < PIT[3] and side in "ns":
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


def wall_piece(x, y, z, rot):
	"""One 2 m wall piece: sooty brick, now and then cracked and worn."""
	piece("ruin_wall_worn" if rng.random() < WORN else "wall", x, y, z, rot)


# The dart wall: the Collapsed Tunnel's north wall at x 54-56 (a cracked plate 2.5 m out in front of it).
DART = {("collapsed_tunnel", "n", 40, 55.0)}
# The push walls (F982 step 2; F1056, owner Dec 2: "the whole wall pistons, the hallway only 1 square wide"): a line of
# them one square in from the Bellows Walk's west wall (x 2, z 48-58), so the walk beside the slag is 2 m wide: no safe
# side. They shove you east into the slag. (The room keeps its 4 m ends for the doorways; the strip behind is shut off.)
PUSH = set()
PUSH_LINE = (2.0, (49.0, 51.0, 53.0, 55.0, 57.0))
PUSH_WAIT = 0.45   # (s of click before the slam, like Old Pell's: F1240, owner Dec 8: at 0.18 "running through you can't avoid them")
torch_every = {}
for g, side, line, along, rot, key in rock_edges:
	x, z = wall_pos(rot, line, along)
	yaw = INWARD_YAW[side]
	fy = cell_floor[key]
	h = height(g)
	if key in STAIRS:
		h = min(6, int(SP[space_of(key[0], key[1], key[2])[0]][6] // 2 * 2))
	if g == "crucible_pit" and side in "we" and BRIDGE_Z[0] <= along < BRIDGE_Z[1]:
		h = int(-fy)   # (under the bridge's ends: the pit's wall stops at the bridge's floor)
	rows = h // 2
	for r in range(rows):
		y = fy + 2.0 * r
		if r == 0 and (g, side, line, along) in DART:
			prop("dungeon/trap_tripwire_wall.glb", x, y, z, yaw, role="trap", label="Dart hole (green stain under it)")
		elif r == 0 and (g, side, line, along) in PUSH:
			prop("dungeon/trap_push_wall_brick.glb", x, y, z, yaw, role="trap",
				label="Push wall (it shoves you into the slag)" if along == 51.0 else "")
		else:
			wall_piece(x, y, z, rot)
	if h % 2:
		piece("half_wall", x, fy + 2.0 * rows, z, rot)
	# A lamp on about every eighth wall of a lit room (the dark places get none: your lantern).
	n = torch_every.get(g, 0)
	torch_every[g] = n + 1
	hidden = g == "bellows_walk" and side == "w" and 48.0 < along < 58.0   # (behind the push walls)
	if g not in DARK and key not in STAIRS and (g, side, line, along) not in DART | PUSH and not hidden and n % 8 == 2:
		ox, oz = {"w": (0.2, 0), "e": (-0.2, 0), "n": (0, 0.2), "s": (0, -0.2)}[side]
		prop("decor/furn_wall_torch_iron.glb", x + ox, fy + 1.2, z + oz, yaw, role="light")
		lights.append([round(x + ox * 3, 2), fy + 2.0, round(z + oz * 3, 2)])

# The Bellows Walk's push-wall line (F1056) one square in, a brick wall over it up to the ceiling, the ends shut.
for z in PUSH_LINE[1]:
	prop("dungeon/trap_push_wall_brick.glb", PUSH_LINE[0], 0.0, z, INWARD_YAW["w"], role="trap", wait=PUSH_WAIT, zone=1.05,
		damage=14.0, label="Push wall (it shoves you into the slag)" if z == 53.0 else "")
	wall_piece(PUSH_LINE[0], 2.0, z, 1)
for z in (48.0, 58.0):
	for y in (0.0, 2.0):
		wall_piece(1.0, y, z, 0)

# The Quench channel's own walls: 2 m deep under the hall's floor, all round.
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
SPECIAL_J = {("dorm", "hidden_smithy"): "cracked", ("heart_door", "heart_of_emberdeep"): "hand_door",
	("forge_lock", "heart_of_emberdeep"): "locked",
	("ember_gate", "lift_top"): "gate", ("bellows_walk", "slag_trough"): "trough"}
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
	piece("doorway", x, y, z, rot, DOOR_SCALE)
	if kind == "hand_door":   # (the Study's door and its secret lever are gone: F1254, owner Dec 8 "just no door at all")
		prop("dungeon/door_loot.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door", label="Round door: E to open", opens="hand")
	if kind == "locked":   # (DungeonKeys: the Forge Key opens it; the Forge Foreman holds the key)
		prop("dungeon/door_loot.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door", label="Forge door (locked: the Forge Key)")
	if kind == "gate":
		prop("dungeon/gate_iron.glb", x, y, z, 90.0 if along_z else 0.0, DOOR_SCALE, role="door", label="Barred gate: the way out")
		# The lever: on the lift room's north wall, 1.2 m in from the gate, its back on the wall's face.
		GATE_LEVER = (line + 1.2, y, SP["lift_top"][2] + 0.15)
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
# F1314 (owner, Dec 10): the grand brick front round the door (tools/dungeons/grand_entrance.py, twist "embers").
sys.path.insert(0, str(Path(__file__).resolve().parent))
import grand_entrance  # noqa: E402
grand_entrance.build(prop, lights, "embers", MOUTH_X, CAVE_Z, piece)


# --- 4. The rooms, one by one. F / G / H = the floor tops of the forge halls, the cooling halls, the deep furnace. ---
F = 0.25
G = C + 0.25
H = D + 0.25
COLUMNS = []   # (x, z, level): pillars, kept clear by the decor and the junk (none yet: the forge look is step 4)


def cell_floor_level(fy):
	return 1 if fy > -5.0 else 2 if fy > -15.0 else 3


# 2 Ash Hall: Bone Rots in the grey ash; a chest.
for x, z, yaw in [(34.0, 64.0, 30.0), (42.0, 62.0, 200.0), (38.6, 69.0, 150.0)]:
	creature("tunnel_rat", x, z, yaw)
chest("chest_small", 31.0, 61.0, 90.0, "Ash Hall chest")
# F1305 (owner, Dec 8): three Soot Moths flutter high under the Ash Hall's 6 m ceiling (they start 3 m up) and take
# turns diving at you; one touch sets you on fire.
for x, z, yaw in [(37.0, 65.5, 0.0), (40.5, 67.5, 120.0), (34.5, 68.0, 240.0)]:
	creature("soot_moth", x, z, yaw, up=3.0)

# 9 Coal Store: bear jaws in the coal dust; 10 the Coal Chute in its north wall (step in: 10 m down onto the coal).
prop("dungeon/trap_bear_jaws.glb", 50.6, F - 0.01, 63.4, 40.0, role="trap", label="Bear jaws (a rusty glint in the coal dust)")
prop("dungeon/trap_bear_jaws.glb", 53.4, F - 0.01, 66.2, 160.0, role="trap")
prop("decor/coal_pile_shovel.glb", 50.2, F, 61.2, 20.0, label="Coal")
# The hidden boulder fills the gap to the nook (east wall, z 62-66); the chest waits in the bare rock behind it.
prop("cave/boulder_round.glb", 55.6, 0.0, 64.0, 30.0, scale=2.4, role="secret", label="Hidden boulder (hit it)")
chest("chest_small", 57.2, 64.0, 270.0, "The coal-men's hoard (always)", True, "buried", y=0.0)  # (on the bare rock, F1053)

# 4 Tool Hall: Hollow Miners among the racks; a chest.
for x, z, yaw in [(4.0, 64.0, 120.0), (11.0, 68.6, 250.0)]:
	creature("lost_miner", x, z, yaw)
chest("chest_small", 1.0, 70.0, 90.0, "Tool Hall chest")

# 7 Apprentices' Dorm: Bone Rots in the bunks; the loose stone (4-6, 78-80) hides a buried chest.
# (F1238, owner Dec 8: "a lot more small skeletons where the hidden door is": a pack of 8, like Hammerfall's)
pack("tunnel_rat", "dorm", 3.6, 77.4, 8, avoid=[(5.0, 79.0)], gap=1.3, margin=1.0)
chest("chest_small", 5.0, 79.0, 270.0, "Buried chest (under the loose stone)", True, "buried")

# 8 Hidden Smithy: behind the dorm's cracked east wall, the vault chest.
chest("chest_small", 15.0, 78.0, 270.0, "The hidden smithy's chest (always)", True, "vault")

# 6 Great Door: Hollow Miners and Bone Rots by the broken door (F1241, owner Dec 8: "only one skeleton" after the pistons).
creature("lost_miner", 3.0, 41.0, 60.0)
creature("lost_miner", 9.6, 43.6, 220.0)
for x, z, yaw in [(6.0, 40.0, 0.0), (5.0, 44.0, 150.0), (10.0, 40.0, 300.0)]:
	creature("tunnel_rat", x, z, yaw)

# 20 Hall of Anvils: the big fight (Hollow Miners and Bone Rots among the rows).
for x, z, yaw in [(4.0, 28.0, 30.0), (12.0, 32.0, 210.0)]:
	creature("lost_miner", x, z, yaw)
for x, z, yaw in [(8.0, 26.0, 90.0), (6.0, 33.0, 300.0), (13.0, 27.0, 180.0)]:
	creature("tunnel_rat", x, z, yaw)

# The King's Guards (F985, owner Nov 30): old armour on display along the big halls' walls, facing into the room, off
# the doorways and the ways through. They stand still until you come close (Monsters.LIST kings_guard_*).
creature("chain_warden", 1.2, 26.6, 90.0)      # Hall of Anvils, west wall (the east wall's gap at z 26-30 is the ramp)
for x, z in [(11.0, 31.5), (9.0, 29.0)]:   # F1305: Soot Moths take the King's Guards' place
	creature("soot_moth", x, z, 270.0, up=3.0)    #   and the east wall's far end
creature("chain_warden", 45.0, 61.2, 315.0)    # Ash Hall, its north-east corner (the chest is in the north-west one)

# 22 Deep Alcove: a chest at the back.
chest("chest_small", 26.0, 19.0, 0.0, "Alcove chest")

# 23 The Crucible Pit under the bridge: 10 m down into glowing molten metal (falling in kills).
for x in range(int(PIT[1]), int(PIT[3]), 2):
	for z in range(int(PIT[2]), int(PIT[4]), 2):
		prop("dungeon/molten_pool.glb", x + 1.0, PIT[5], z + 1.0, rng.choice([0, 90, 180, 270]), role="trap",
			label="The crucible pit (falling in kills)" if (x, z) == (36, 22) else "")
for x, z in ((35.0, 26.0), (39.0, 30.0)):
	lights.append([x, PIT[5] + 1.0, z])

# The forge traps (F982 step 2). 21 Ingot Ramp: the giant anvil on its trolley at the east end; step onto the ramp
# and it rolls west down it (dark ruts and scratches down the middle: the clue). The Ramp Alcove (south side) is safe.
# (F1058, owner Dec 2: it rolls on out through the door and across the Hall of Anvils to its far wall.)
ANVIL_STOP = 2.0
prop("dungeon/trap_roll_anvil.glb", 28.4, F, 28.0, 270.0, role="trap", label="Rolling anvil (hide in the alcove)",
	path=[[28.4, F, 28.0], [ANVIL_STOP, F, 28.0]], lane=[19.0, 26.0, 25.0, 30.0], spaces=["ingot_ramp", "hall_of_anvils"], hit=1.0)
# (F1247, owner Dec 8: its wheel ruts are gone.) F1248: Bone Rots wait in both side alcoves (no hiding there for free).
for x, z, yaw in [(21.4, 32.6, 0.0), (22.8, 31.4, 300.0)]:
	creature("tunnel_rat", x, z, yaw)
for x, z, yaw in [(25.4, 20.0, 160.0), (26.6, 22.4, 200.0), (25.6, 24.6, 180.0)]:
	creature("tunnel_rat", x, z, yaw)
# 23 Crucible Bridge: the crucible of glowing metal swings across the bridge, out over the pit (shoot its chain).
# (F1059, owner Dec 2: "a lot more of them swinging": four across the bridge, out of step.)
for x, ph in ((33.0, 0.0), (35.7, 1.1), (38.4, 2.2), (41.1, 3.3)):
	prop("dungeon/trap_swing_crucible.glb", x, F, 28.0, 0.0, role="trap", phase=ph,
		label="Swinging crucible (shoot its chain)" if ph == 0.0 else "")
	lights.append([x, F + 1.6, 28.0])
# (F1054, owner Dec 2: the braziers tip a lot faster, swing back up after, and their coals spread wide and stay hot.)
BRAZIER = {"wait": 0.3, "spread": 1.5, "hot": True}
# 3 Soot Corridor: low tipping braziers over the way through (walk under one and it creaks: step back).
for x, z, yaw in [(26.5, 66.0, 270.0), (23.0, 65.2, 90.0), (19.5, 66.8, 270.0)]:
	prop("dungeon/trap_tipping_brazier_low.glb", x, F, z, yaw, role="trap", **BRAZIER,
		label="Tipping brazier (it creaks: step back)" if x == 23.0 else "")
# 5 Bellows Walk's slag trough (1 m down, east of the push walls): hot slag all along it (it burns: map "bites").
for z in (49.0, 51.0, 53.0, 55.0, 57.0):
	prop("dungeon/slag_bed.glb", 5.0, F - 1.0, z, rng.choice([0, 90, 180, 270]), role="trap",
		label="Hot slag (it burns)" if z == 53.0 else "")
# (F1239, owner Dec 8: a horde of small skeletons in the push-wall walk too: the walls shove them into the slag as well.)
for z in (48.9, 50.4, 51.9, 53.4, 54.9, 56.4):
	creature("tunnel_rat", 3.1, z, rng.choice([0.0, 180.0]))
# ... and at the Crucible Bridge's far end (by the crucibles).
pack("tunnel_rat", "bridge_end", 46.0, 28.0, 7, gap=1.3, margin=0.9)

# Cooling halls (level 2). 11 Coal Cellar: the coal heap under the chute (a soft landing; there is no fall damage);
# Bone Rots in the dark.
for x, z, yaw, lab in [(54.0, 58.4, 0.0, "Coal heap (a soft landing)"), (55.4, 57.0, 140.0, "")]:
	prop("decor/coal_pile_shovel.glb", x, G, z, yaw, label=lab)
for x, z, yaw in [(56.0, 50.0, 40.0), (59.0, 54.0, 250.0)]:
	creature("tunnel_rat", x, z, yaw, floor=C)

# 12 Cooling Room: Slag Throwers (they fight up close for now; their ledge and the slag are step 2).
for x, z, yaw in [(43.6, 50.0, 90.0), (43.6, 54.4, 90.0)]:
	creature("slag_thrower", x, z, yaw, floor=C)

# 18 Ore Sorting: Bone Rots, a chest.
for x, z, yaw in [(45.0, 41.0, 30.0), (48.6, 44.0, 220.0)]:
	creature("tunnel_rat", x, z, yaw, floor=C)
chest("chest_small", 43.0, 39.0, 90.0, "Sorting room chest", y=G)

# 19 Collapsed Tunnel: the dart hole in the north wall, a cracked plate 2.5 m out in front of it; a chest at the
# far end. (F1246, owner Dec 8, no dead ends: the Rubble Way goes on south to the Deep Stair's landing: a loop.)
prop("dungeon/trap_dart_plate.glb", 54.88, G - 0.01, 42.5, 0.0, role="trap", label="Cracked floor plate", fires=True)
# (F1067, owner Dec 2: "rig that chest with spikes and poison"): open it unshot and the spikes stab up (they poison).
prop("dungeon/trap_chest_spikes.glb", 62.6, C, 42.0, 270.0, role="trap", label="Spike holes round the chest", on_open=True)
chest("chest_small", 63.0, 42.0, 270.0, "Tunnel chest: shoot it first", y=C + 0.24)

# 13 Hammer Row: Bone Rots; three anvils swing on chains along the row (out of step: time your run; a bolt in a
# chain drops its anvil for good).
for x, z, yaw in [(34.0, 51.0, 90.0), (39.0, 53.0, 270.0)]:
	creature("tunnel_rat", x, z, yaw, floor=C)
# (F1068, owner Dec 2: "shift each a bit left or right": no walking past along one side of the row)
for x, z, ph in ((32.7, 51.2, 0.0), (35.85, 52.8, 0.4), (39.0, 51.2, 0.8)):  # (a little out of step: they never clash)
	prop("dungeon/trap_swing_anvil.glb", x, G, z, 90.0, role="trap", phase=ph,
		label="Swinging anvil (shoot its chain)" if ph == 0.0 else "")

# 14 Quench Hall: the molten channel across the middle (falling in kills); a Hollow Miner on the far (west) side.
creature("lost_miner", 16.4, 50.0, 90.0, floor=C)
for z in range(int(QUENCH[2]), int(QUENCH[4]), 2):
	for x in (20, 22):
		prop("dungeon/molten_pool.glb", x + 1.0, QUENCH[5], z + 1.0, rng.choice([0, 90, 180, 270]), role="trap",
			label="The molten channel (falling in kills)" if (x, z) == (20, 44) else "")
for z in (46.0, 54.0):
	lights.append([22.0, QUENCH[5] + 1.2, z])
# (F1069, owner Dec 2: "no spikes below at all"): iron stakes stand up out of the molten channel all along it.
for z in range(int(QUENCH[2]), int(QUENCH[4]), 2):
	for x in (21.0, 23.0):
		prop("dungeon/trap_spikes.glb", x, QUENCH[5], z + 1.0, rng.choice([0, 90, 180, 270]), role="decor")
# The plank bridge stands on the far (west) bank, held up by a chain: shoot the chain and it falls east across.
prop("dungeon/trap_plank_drop.glb", 19.9, G, 49.0, 90.0, role="trap", label="Plank on a chain (shoot the chain)")

# 15 Foreman's Office: the Forge Guard and his pack, a chest.
creature("forge_guard", 18.0, 62.0, 0.0, floor=C)
for x, z, yaw in [(15.4, 60.0, 60.0), (20.6, 64.4, 230.0)]:
	creature("tunnel_rat", x, z, yaw, floor=C)
chest("chest_small", 21.0, 65.0, 270.0, "Foreman's chest", y=G)

# 16 Smelters' Rest: the healing basin on the west wall.
prop("decor/healing_fountain.glb", 5.6, G + 0.01, 64.0, 90.0, role="heal", label="Healing basin")
lights.append([5.6, C + 1.6, 64.0])

# Deep furnace (level 3). 25 Furnace Gallery: tipping braziers over the way through (north door to south door).
for x, z, yaw in [(73.0, 37.5, 0.0), (75.0, 42.5, 180.0)]:
	prop("dungeon/trap_tipping_brazier.glb", x, H, z, yaw, role="trap", **BRAZIER,
		label="Tipping brazier (it creaks: step back)" if z == 37.5 else "")
# Slag Throwers among the cold furnaces.
for x, z, yaw in [(70.0, 38.0, 30.0), (78.0, 40.0, 210.0), (74.0, 44.0, 180.0)]:
	creature("slag_thrower", x, z, yaw, floor=D)

# The Forge Golem (F1305, owner Dec 9) in the Furnace Gallery's west half, where the King's Guard stood: room all round
# him to run circles (he turns slowly), away from the doors (the middle of the north and south walls: x 72-76).
creature("forge_golem", 69.6, 42.4, 135.0, floor=D)

# 26 Slag Pits: Bone Rots.
for x, z, yaw in [(69.0, 51.0, 60.0), (79.0, 53.0, 240.0), (74.0, 58.0, 0.0)]:
	creature("tunnel_rat", x, z, yaw, floor=D)
creature("chain_warden", 80.8, 58.8, 225.0, floor=D)   # King's Guard: the Slag Pits' south-east corner (the study door: z 52-56)

# (The Study's secret lever and its door are gone: F1254, owner Dec 8, "just no door at all".)

# 27 Master's Study: the master's chest on the spike holes (the clue: holes in the floor; shoot it first).
prop("dungeon/trap_chest_spikes.glb", 90.6, D, 54.0, 270.0, role="trap", label="Spike holes round the chest")
chest("chest_small", 91.0, 54.0, 270.0, "The master's chest (always): shoot it first", True, "buried", y=D + 0.24)

# 28 Shrine of the Anvil: the healing basin before the last fight (south wall).
prop("decor/healing_fountain.glb", 60.0, H + 0.01, 56.4, 180.0, role="heal", label="Healing basin")
lights.append([60.0, D + 1.6, 56.4])

# 29 Heart of Emberdeep: the Forge Foreman (the Forge Key on him) and two Forge Guards.
creature("forge_foreman", 68.0, 72.0, 0.0, floor=D)
for x, z, yaw in [(62.8, 70.0, 90.0), (73.2, 70.0, 270.0)]:  # (F1070: in the open, between the blocks, not jammed in a corner)
	creature("forge_guard", x, z, yaw, floor=D)

# The Molten Pour (step 2b): the great furnace on the south wall, its pour chain hanging in front of it (the Foreman
# hauls it: MonsterManager.pour_info finds the prop with pour_chain). The whole floor floods with glowing metal, so four
# raised brick blocks (1 m high: jump up) stand round the room: on a block you are safe (MonsterManager.pour_catches).
prop("decor/ef_forge_hearth.glb", 68.0, H, 77.0, 180.0, role="decor", label="The great furnace")
prop("decor/ef_chimney_hood.glb", 68.0, H + 0.88, 77.0, 180.0, role="decor")   # (step 4: its copper hood on top)
# F1253 (owner, Dec 8: "the lava pours from nowhere, and a chain goes up for no reason"): the chain now hangs from the
# hood's hook rail (no chain up to the ceiling), and the metal wells up in the furnace's fire pot (`pot`) and spills
# over its front rim (`spout`) onto the floor (MonsterManager._pour_fx).
prop("dungeon/chain_hanging.glb", 67.55, H + 2.08, 76.25, 180.0, role="trap", label="The furnace's pour chain", pour_chain=True,
	spout=[68.0, H + 0.75, 76.44], pot=[68.0, H + 0.76, 77.0])
lights.append([68.0, D + 2.0, 76.0])
POUR_BLOCKS = [(64.0, 66.5), (72.0, 66.5), (64.0, 73.5), (72.0, 73.5)]
for x, z in POUR_BLOCKS:
	piece("foundation", x, H, z, 0)
# F1252 (owner, Dec 8: "the Foreman can't reach you on the raised blocks"): each block's top is a popping spike floor
# (MineTraps "spike_pop", like Shield Hall's Barracks Row): with no lava the spikes rattle, slam up and poison you, so
# you can't wait up there; from his pour's wind-up until the metal has cooled they stay down (pour_room). Diagonal
# pairs take turns. The plate sinks into the block, its top 1 cm above the block's (no shimmer).
for i, (x, z) in enumerate(POUR_BLOCKS):
	prop("dungeon/trap_floor_spikes_stone.glb", x, H + 0.76, z, 0.0, role="trap",
		label="Spike holes on the block (they rattle first; down while the lava flows)",
		phase=0.0 if i in (0, 3) else 1.5, pour_room="heart_of_emberdeep")

# F1255 (owner, Dec 8: "the lectern holding the recipe faces the wall"): turned to face into the room (yaw 0 on a north
# wall, like Mossgate's; was 180).
# 31 Forge Treasury: the recipe stand on the north wall, the big chest by the south wall.
RECIPE_STAND = {"pos": [54.0, H, 70.6], "yaw": 0.0, "page": "scroll_emberdeep", "kind": "recipe_stand"}
prop("dungeon/recipe_stand.glb", 54.0, H, 70.6, 0.0, role="loot", label="Recipe stand (same recipe every time)")
prop("dungeon/recipe_scroll.glb", 54.0, H + 0.90, 70.6 + 0.007, 0.0, role="loot", tilt=20.0)
chest("chest_copper", 54.0, 77.0, 0.0, "The Foreman's chest (always)", True, "big", y=H)

# 30 The Ember Lift: a 4 x 4 platform in the shaft; it waits at the bottom and rises 20 m when a dwarf stands on it
# (DungeonBuild: the lift). At the top the barred gate's lever (above) lets you out.
LS = SP["lift_shaft"]
LIFT = {"pos": [(LS[1] + LS[3]) / 2.0, LS[5], (LS[2] + LS[4]) / 2.0], "rise": float(LIFT_SHAFT_H), "size": LS[3] - LS[1]}

# --- 4b. The forge look (F982 step 4): the Emberdeep decor set (docs/art/DECOR-CATALOG.md, prefix ef_) at the spots
# the catalogue gives, cold hearths with their hoods, troughs and coal, anvils down the Hall of Anvils, racks of tongs,
# hammers and blades. decor.check keeps every piece off the walk lines, doors, chests, traps and creatures. ---
sys.path.insert(0, str(Path(__file__).resolve().parent))
import decor  # noqa: E402
import junk  # noqa: E402

LEVELS = (1, 2, 3)


def _d(n):
	return "decor/%s.glb" % n


W = decor.wall
HOOD_UP = 0.88   # the chimney hood sits on its hearth (ef_forge_hearth is 0.87 m high)


def _hearth(room, side, line, along, scuttle=True, trough=True):
	"""A cold forge hearth against a wall, its copper hood on top, the quench trough on its left, the coal scuttle on
	its right (the catalogue's group). Left/right as you face the hearth."""
	out = [("ef_forge_hearth", room, W(_d("ef_forge_hearth"), side, line, along)),
		("ef_chimney_hood", room, W(_d("ef_chimney_hood"), side, line, along), HOOD_UP)]
	sgn = {"n": -1, "s": 1, "w": 1, "e": -1}[side]   # (which way "left" runs along this wall)
	if trough:
		out.append(("ef_quench_trough", room, W(_d("ef_quench_trough"), side, line, along + sgn * 1.75)))
	if scuttle:
		out.append(("ef_coal_scuttle", room, W(_d("ef_coal_scuttle"), side, line, along - sgn * 1.35)))
	return out


DECOR = [
	# 2 Ash Hall (x 30-46, z 60-72): the smashed chandelier in the middle, a torn-down hood by the west wall, an ember pan.
	("chandelier_fallen", "ash_hall", decor.mid(_d("chandelier_fallen"), 35.5, 62.6, 15.0)),
	("ef_fallen_hood", "ash_hall", W(_d("ef_fallen_hood"), "w", 30, 70.4)),
	("ef_ember_pan", "ash_hall", decor.mid(_d("ef_ember_pan"), 44.2, 70.4, 40.0)),
	# 9 Coal Store (x 48-56, z 60-68): a brick coal bunker along the south wall.
	("ef_coal_bunker", "coal_store", W(_d("ef_coal_bunker"), "s", 68, 51.2)),
	# 4 Tool Hall (x 0-16, z 60-72): tongs and hammers on the long north wall, the whetstone table with its file board
	# over it, the bar stock and the mould shelf, the treadle grinding wheel in the middle.
	("ef_tong_rack", "tool_hall", W(_d("ef_tong_rack"), "n", 60, 6.6)),
	("ef_hammer_rack", "tool_hall", W(_d("ef_hammer_rack"), "n", 60, 11.4)),
	("ef_whetstone_table", "tool_hall", W(_d("ef_whetstone_table"), "s", 72, 12.0)),
	("ef_file_board", "tool_hall", W(_d("ef_file_board"), "s", 72, 12.0), 1.0),
	("ef_bar_stock_rack", "tool_hall", W(_d("ef_bar_stock_rack"), "w", 0, 67.6)),
	("ef_mould_shelf", "tool_hall", W(_d("ef_mould_shelf"), "e", 16, 61.4)),
	("ef_grinding_wheel", "tool_hall", decor.mid(_d("ef_grinding_wheel"), 9.0, 66.0, 20.0)),
	# 7 Apprentices' Dorm (x 0-8, z 74-82): the bent blade in the vise on the end wall, a tidy bench.
	("ef_bent_blade_vise", "dorm", W(_d("ef_bent_blade_vise"), "s", 82, 2.0)),
	("ef_apprentice_bench", "dorm", W(_d("ef_apprentice_bench"), "w", 0, 79.0)),
	# 8 Hidden Smithy (x 8-16, z 74-82): the little forge on the back wall (hood, scuttle), the bellows beside it, the
	# cracked anvil in front, the apprentice's bench and the ring mandrel.
	*_hearth("hidden_smithy", "s", 82, 12.4, trough=False),
	("forge_bellows_broken", "hidden_smithy", W(_d("forge_bellows_broken"), "s", 82, 14.6)),
	("forge_anvil_cracked", "hidden_smithy", decor.mid(_d("forge_anvil_cracked"), 12.4, 79.4, 0.0)),
	("ef_apprentice_bench", "hidden_smithy", W(_d("ef_apprentice_bench"), "n", 74, 13.0)),
	("ef_ring_mandrel", "hidden_smithy", decor.mid(_d("ef_ring_mandrel"), 10.0, 75.4, 0.0)),
	# 6 Great Door (x 0-12, z 38-46): torn banners either side of the way on into the Hall of Anvils.
	("banner_torn_faded", "great_door", W(_d("banner_torn_faded"), "n", 38, 2.2)),
	("banner_torn_faded", "great_door", W(_d("banner_torn_faded"), "n", 38, 9.8)),
	# 20 Hall of Anvils (x 0-16, z 24-36): two cold hearths 4 m apart on the back (north) wall, each with its hood,
	# trough and scuttle; anvils with dropped hammers in two rows down the hall, swage blocks between, the tong rack
	# on the west wall, a scrap bin in the back corner, the smiths' lintel over the way in.
	*_hearth("hall_of_anvils", "n", 24, 2.8),
	*_hearth("hall_of_anvils", "n", 24, 11.0),
	("ef_blade_on_anvil", "hall_of_anvils", decor.mid(_d("ef_blade_on_anvil"), 2.6, 30.5, 0.0)),
	("ef_blade_on_anvil", "hall_of_anvils", decor.mid(_d("ef_blade_on_anvil"), 13.5, 33.8, 180.0)),  # (off the rolling anvil's way, F1058)
	("ef_blade_on_anvil", "hall_of_anvils", decor.mid(_d("ef_blade_on_anvil"), 8.0, 31.0, 10.0)),
	("ef_blade_on_anvil", "hall_of_anvils", decor.mid(_d("ef_blade_on_anvil"), 2.6, 33.6, 170.0)),
	("ef_swage_block", "hall_of_anvils", decor.mid(_d("ef_swage_block"), 5.3, 30.8, 0.0)),
	("ef_swage_block", "hall_of_anvils", decor.mid(_d("ef_swage_block"), 6.4, 25.6, 0.0)),
	("ef_tong_rack", "hall_of_anvils", W(_d("ef_tong_rack"), "w", 0, 30.0)),
	("ef_scrap_bin", "hall_of_anvils", decor.corner(_d("ef_scrap_bin"), "n", 24, "e", 16)),
	("ef_smiths_lintel", "hall_of_anvils", W(_d("ef_smiths_lintel"), "s", 36, 6.0), 2.3),
	# 11 Coal Cellar (x 52-60, z 48-56, dark): a coal bunker on the east wall, an iron cage hanging in a dark corner.
	("ef_coal_bunker", "coal_cellar", W(_d("ef_coal_bunker"), "e", 60, 50.4)),
	("hanging_cage", "coal_cellar", decor.corner(_d("hanging_cage"), "n", 48, "w", 52), 2.27),
	# 12 Cooling Room (x 42-50, z 48-56): the blade rack on the back (south) wall, racks of finished blades, a broken
	# grindstone in the front corner.
	("ef_blade_rack", "cooling_room", W(_d("ef_blade_rack"), "s", 56, 44.4)),
	("ef_cooling_rack", "cooling_room", decor.mid(_d("ef_cooling_rack"), 47.8, 54.5, 0.0)),
	("ef_broken_grindstone", "cooling_room", decor.corner(_d("ef_broken_grindstone"), "n", 48, "e", 50)),
	# 18 Ore Sorting (x 42-50, z 38-46): the ingot cabinet on the back (north) wall, the bar stock on the west wall.
	("ef_ingot_wall", "ore_sorting", W(_d("ef_ingot_wall"), "n", 38, 45.0)),
	("ef_bar_stock_rack", "ore_sorting", W(_d("ef_bar_stock_rack"), "w", 42, 44.0)),
	# 14 Quench Hall (x 14-30, z 44-56): the cracked tub and a quench trough well east of the molten channel (x 20-24).
	("ef_cracked_quench", "quench_hall", W(_d("ef_cracked_quench"), "n", 44, 27.6)),
	("ef_quench_trough", "quench_hall", W(_d("ef_quench_trough"), "s", 56, 27.6)),
	# 15 Foreman's Office (x 14-22, z 58-66): the board of order tablets by the door.
	("ef_commission_board", "foremans_office", W(_d("ef_commission_board"), "n", 58, 21.0), 0.6),
	# 25 Furnace Gallery (x 66-82, z 34-46): two cold furnaces (hearths and hoods) on the west wall with the mould shelf
	# between, a torn-down hood on the east wall, a burst crucible and an ember pan in the middle.
	*_hearth("furnace_gallery", "w", 66, 35.6, scuttle=False, trough=False),
	("ef_mould_shelf", "furnace_gallery", W(_d("ef_mould_shelf"), "w", 66, 40.0)),
	*_hearth("furnace_gallery", "w", 66, 42.6, scuttle=False, trough=False),
	("ef_fallen_hood", "furnace_gallery", W(_d("ef_fallen_hood"), "e", 82, 40.0)),
	("ef_burst_crucible", "furnace_gallery", decor.mid(_d("ef_burst_crucible"), 70.5, 40.0, 30.0)),
	("ef_ember_pan", "furnace_gallery", decor.mid(_d("ef_ember_pan"), 77.5, 42.0, 0.0)),
	# 26 Slag Pits (x 66-82, z 48-60): a burst crucible at a pit's edge, a scrap bin in the south-west corner.
	("ef_burst_crucible", "slag_pits", decor.mid(_d("ef_burst_crucible"), 79.0, 58.0, 200.0)),
	("ef_scrap_bin", "slag_pits", decor.corner(_d("ef_scrap_bin"), "s", 60, "w", 66)),
	# 27 Master's Study (x 84-92, z 50-58): the master's wall on the south wall, the axe in six steps and the ring
	# mandrel on the north wall (away from the chest on the spike holes).
	("ef_master_display", "masters_study", W(_d("ef_master_display"), "s", 58, 88.0)),
	("ef_axe_progression", "masters_study", W(_d("ef_axe_progression"), "n", 50, 88.0)),
	("ef_ring_mandrel", "masters_study", decor.mid(_d("ef_ring_mandrel"), 90.6, 51.0, 0.0)),
	# 31 Forge Treasury (x 50-58, z 70-78): the ingot cabinet and the blade rack, clear of the stand and the chest.
	("ef_ingot_wall", "forge_treasury", W(_d("ef_ingot_wall"), "n", 70, 51.4)),
	("ef_blade_rack", "forge_treasury", W(_d("ef_blade_rack"), "s", 78, 56.6)),
]


def _plvl(p):
	return cell_floor_level(p["pos"][1] + 0.5)


_flatj = {"dungeon/wall_cracked.glb", "dungeon/floor_crumbling_brick.glb"}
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
	return t + ([(RECIPE_STAND["pos"][0], RECIPE_STAND["pos"][2])] if l == 3 else [])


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

# --- 4c. Junk: a forge long left: slag, broken tools, ash-grey bones, dropped torches, crates
# (tools/dungeons/junk.py; tests/test_dungeon_junk.gd). (The full forge look is step 4.)
FORGE = ["bones", "tools", "slag", "rubble_brick", "torch_dropped", "furn_bucket_metal"]
JUNK_THEMES = {
	"ember_gate": ["bones", "rubble_brick", "torch_dropped", "lantern"],
	"ash_hall": FORGE + ["rags"],
	"coal_store": ["tools", "furn_bucket_metal", "rubble_brick", "bones"],
	"soot_corridor": ["bones", "slag", "torch_dropped"],
	"tool_hall": FORGE + ["furn_crate_iron", "furn_whetstone"],
	"dorm": ["rags", "rags", "bedroll_rotten", "candles", "meal", "stone_stool"],
	"hidden_smithy": ["tools", "slag", "furn_anvil_log"],
	"great_door": FORGE,
	"hall_of_anvils": FORGE + ["furn_anvil_log"],
	"ingot_ramp": ["slag", "rubble_brick", "bones"],
	"coal_cellar": ["bones", "rubble_brick", "tools"],
	"cooling_room": FORGE + ["furn_weapon_stand"],
	"ore_sorting": FORGE + ["ore_basket", "furn_crate_iron"],
	"collapsed_tunnel": ["rubble_brick", "rubble_brick", "bones", "tools"],
	"hammer_row": FORGE,
	"quench_hall": ["slag", "bones", "furn_bucket_wood", "torch_dropped"],
	"foremans_office": ["furn_crate_iron", "candles", "meal", "bones", "rags"],
	"smelters_rest": ["bedroll_rotten", "candles", "meal", "rags"],
	"furnace_gallery": FORGE,
	"slag_pits": ["slag", "slag", "bones", "tools", "rubble_brick"],
	"masters_study": ["candles", "furn_bookcase", "bones"],
	"anvil_shrine": ["candles", "candles", "urns"],
	"heart_of_emberdeep": ["slag", "bones", "tools", "torch_dropped"],
	"forge_treasury": ["candles", "furn_crate_iron"],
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
		_spaces_l[l], _group, _cells_l[l], lambda g, l=l: SP[g][5] if g in SP else {1: 0.0, 2: C, 3: D}[l],
		{r for r in JUNK_THEMES if level(r) == l}, JUNK_THEMES,
		doors=_doors(l), path_doors=_doorways(l), things=_things(l), traps=_traps(l),
		furniture=[(p["pos"][0], p["pos"][2], max(junk.size(p["model"])[:2]) / 2) for p in props
			if p["role"] in ("decor", "light", "heal") and p["model"] not in _flatj and _plvl(p) == l],
		seed=10013, skip={"entry"}, counts={r: n for r, n in _jcounts.items() if level(r) == l},
	)

	def _ok(j):   # (no junk on a stair or its foot, an open cell, the lift, or near the channel)
		x, z = j["pos"][0], j["pos"][2]
		k = (*junk.cell_of(x, z), l)
		if k not in cells or cells[k] in NATURAL or k in OPEN or k in PLANKS:
			return False
		return not any(SP[n][1] - 0.8 < x < SP[n][3] + 0.8 and SP[n][2] - 0.8 < z < SP[n][4] + 0.8 and level(n) == l
			for n in NOT_ROOMS)
	props += [j for j in _new if _ok(j)]

# --- Write it out. ---
import brick_variety  # noqa: E402
brick_variety.vary(pieces, props)  # F1269: about 1 plain brick wall in 4 mossy or with a barred window
missing = sorted({p["model"] for p in props if not (ROOT / "assets/models" / p["model"]).exists()} |
	{c["model"] for c in creatures if not (ROOT / "assets/models" / c["model"]).exists()} |
	{"build/%s__%s.glb" % (p["id"], p["mat"]) for p in pieces if not (ROOT / ("assets/models/build/%s__%s.glb" % (p["id"], p["mat"]))).exists()})
if missing:
	sys.exit("missing models: %s" % missing)
plan = {"name": "Emberdeep Forge", "map": "emberdeep", "pieces": pieces, "props": props, "creatures": creatures,
	"chests": chests, "lights": lights, "fires": grand_entrance.fires(props), "recipe_stand": RECIPE_STAND, "lift": LIFT}
# F1304 part 2 (Dec 8): round and shaped rooms (tools/dungeons/room_shapes.py, tests/test_dungeon_shapes.gd).
import room_shapes  # noqa: E402
room_shapes.shape_plan(plan, "emberdeep_forge")
out = ROOT / "blueprints/dungeons/emberdeep_forge.json"
out.write_bytes(json.dumps(plan, indent=0, separators=(",", ":")).encode("utf-8"))
print("WROTE %s: %d pieces, %d props, %d creatures, %d chests, %d junctions, %d lights" % (out.name,
	len(pieces), len(props), len(creatures), len(chests), len(junctions), len(lights)))
