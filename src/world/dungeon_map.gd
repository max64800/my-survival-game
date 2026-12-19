class_name DungeonMap
## Dungeons dug into solid rock (owner, Nov 19, 2026: docs/decisions/2026-11-19-dungeons.md).
## A dungeon is part of how the world is made: the Cave Maker picks a spot behind a cave wall and carves the
## dungeon's rooms into the rock, lined with old dwarf stone (Mat.DWARF) that no pickaxe breaks. Every computer
## makes the same dungeon from the same world number, so nothing has to be sent to friends (co-op ready).
##
## A map is a list of boxes in its own metres (the 2 m building grid): x to the right, z toward the cave you come
## in from, y up from the floor. The way in ("mouth") is at `mouth`; the entry tunnel runs out from there through
## the cave wall. Root wood walls stand on the box edges; the rock is cut GAP further out, behind them.

const SHELL := 3.0  ## metres of old dwarf stone round every room (you can't dig round a trap)
const GAP := 0.5    ## the rock stands this far behind the line the root wood walls stand on
## The round stone door stands FACE metres out from the map's mouth, at the end of the root wood corridor. From there
## to the cave a hole just smaller than the door's stone frame (DOOR_HOLE wide x high) runs through the rock, so the
## frame always covers its edges (owner, Nov 19: you could see the corridor and rock beside the frame).
const FACE := 4.0
const DOOR_HOLE := Vector2(2.8, 2.55)

## Map 1, "Mossgate Hold" (small, 84 x 56 m, the sketch the owner OK'd on Nov 19). Each space:
## [name, x0, z0, x1, z1, floor_y, height]. Rooms are numbered like the sketch.
const MOSSGATE := {
	id = "mossgate",
	name = "Moss Gate",
	mouth = Vector2(34, 56),  ## the middle of the way in, on the dungeon's outer face
	porch = Vector2(6, 4.6),  # F1314 (owner, Dec 10): a bigger hole for the wooden mine frame round the door
	spaces = [
		["entry", 32, 44, 36, 56, 0, 3.5],           # the way in (it runs on out through the cave wall)
		["gate_hall", 26, 36, 42, 46, 0, 5],          # 1
		["dart_hall", 42, 38, 50, 42, 0, 3.5],        # 2
		["guard_room", 50, 34, 60, 46, 0, 5],         # 3
		["guard_store", 60, 38, 62, 42, 0, 3.5],
		["store_room", 62, 36, 70, 44, 0, 4.5],       # 4
		["vault_way", 64, 32, 66, 36, 0, 3],          # behind the cracked wall
		["vault", 62, 26, 68, 32, 0, 4.5],            # 5 (hidden)
		["rubble_tunnel", 18, 38, 26, 42, 0, 3.5],    # 6
		["tombs", 6, 34, 18, 46, 0, 4.5],             # 7
		["tombs_shrine", 10, 26, 14, 34, 0, 3.5],
		["shrine", 6, 16, 18, 26, 0, 4.5],            # 8
		["shrine_pillars", 18, 18, 24, 22, 0, 3.5],
		["gate_pillars", 32, 30, 36, 36, 0, 3.5],
		["pillar_hall", 24, 16, 46, 30, 0, 8],        # 9 (the tall one)
		["spike_pit", 36, 20, 42, 26, -4, 5],         # under the breaking floor (reaches 1 m up into the hall: no rock skin at 0)
		["pillar_chasm", 32, 12, 36, 16, 0, 3.5],
		["chasm_room", 24, 0, 46, 12, 0, 7],          # 10
		["chasm", 36, 0, 44, 12, -4, 11],             # the drop: 4 m onto spikes, like the spike pit (owner, Nov 20, 3rd play)
		["boulder_way", 46, 4, 50, 8, 0, 3],          # 11 the hidden boulder fills it (low, so it fills it)
		["crusher_hall", 50, 4, 56, 8, 0, 4.5],       # 12 the small hall before the Pack Hall's shut round door
		["pack_hall", 56, 0, 72, 18, 0, 6],           # 13 (the crushers hang just inside its door, owner Nov 20)
		["loot_door", 72, 8, 74, 12, 0, 3.5],
		["loot_room", 74, 4, 84, 16, 0, 4.5],         # 14
		["way_out_n", 76, 16, 80, 42, 0, 3.5],        # 15 the way out
		["way_out_w", 70, 38, 80, 42, 0, 3.5],
	],
}

## Map 2, "Lampwick Drift" (small; docs/design/zone1-dungeons/02-lampwick-drift.md, owner Nov 20: "Dungeon 2 should be a
## new dungeon. We planned it."). A dark old mine: you light its lamps as you go. Two levels: the Lamp Room and the Rail
## Tunnel at 0, then the Cart Junction's rails climb 3 m (UP) to everything else; the Back Rails run down again to the
## Lamp Room's barred gate (the way out). Corridors are 4 m wide like Mossgate's (the round doorway needs 3 m).
## The short "_door" spaces join two rooms with a 4 m opening (a round doorway). In new worlds from layout 15 on.
const UP := 3.0
const LAMPWICK := {
	id = "lampwick",
	name = "Lamp Tunnel",
	mouth = Vector2(26, 60),
	porch = Vector2(6, 4.6),  # F1314 (owner, Dec 10): a bigger hole for the wooden mine frame round the door
	since = 15,     ## the first cave layout that has it (older worlds keep only Mossgate)
	best = 120.0,   ## metres from the start it likes best (Mossgate: 150)
	chase_out = true,  ## owner, Nov 20: a woken creature follows you out of its room (Monster.chases_out)
	spaces = [
		["entry", 24, 52, 28, 60, 0, 3.5],            # the way in
		["lamp_room", 22, 46, 28, 52, 0, 4.5],        # 1 (the barred gate on its east wall)
		["rail_tunnel", 24, 36, 28, 46, 0, 3.5],      # 2 (the tripwire)
		["rail_bend", 22, 34, 28, 38, 0, 3.5],        #   (the tunnel turns west into the junction's foot)
		["cart_junction", 16, 22, 22, 40, 0, 8],      # 3 three rails climbing 3 m north (z 33.6 -> 22), the carts
		                                              #   (its level foot runs on 2 m past the way in: owner, Nov 20,
		                                              #   a crashed cart blocked the doorway after you died)
		["junction_top", 16, 18, 22, 22, UP, 4.5],    #   the landing at the top of the rails
		["tool_store", 10, 16, 16, 22, UP, 4.5],      # 4 (the loose stone)
		["drip_tunnel", 18, 8, 22, 18, UP, 4.5],      # 5 (stalactites)
		["bat_gallery", 14, 0, 24, 8, UP, 7],         # 6 (tall and dark; the cracked wall on its west side)
		["vault", 10, 2, 14, 4, UP, 3],               # 7 (hidden: the trapped chest on its spike floor)
		["shaft_door", 24, 2, 26, 6, UP, 3.5],
		["old_shaft", 26, 0, 36, 8, UP, 6],           # 8 the plank walk (z 2-6) and the swinging boulder
		["shaft_n", 28, 0, 36, 2, UP - 6.0, 7],       #   the deep shaft each side of the walk (falling in kills)
		["shaft_s", 28, 6, 36, 8, UP - 6.0, 7],
		["copper_door", 36, 2, 38, 6, UP, 3.5],
		["copper_face", 38, 0, 44, 6, UP, 4.5],       # 9 (bear jaws in the rubble)
		["niche", 44, 2, 50, 6, UP, 3],               #   behind the hidden boulder (a chest)
		["prop_corridor", 40, 6, 44, 16, UP, 3.5],    # 10
		["rest_door", 38, 12, 40, 16, UP, 3.5],
		["miners_rest", 32, 10, 38, 16, UP, 4.5],     # 11 (the healing basin)
		["office_door", 40, 16, 44, 18, UP, 3.5],
		["office", 38, 18, 48, 28, UP, 5],            # 12 the Foreman's Office
		["back_rails", 40, 28, 44, 46, 0, 7],         # 13 two rails down 3 m south (z 28 -> 39.6), then level
		["back_rails_w", 28, 46, 44, 50, 0, 3.5],     #   west to the gate
	],
}

## Map 3, "Old Pell's Diggings" (small; docs/design/zone1-dungeons/03-old-pells-diggings.md, owner Nov 20: "start
## working on dung 3", no 3D page, the Foreman again as the boss). A miner's hut at the cave's level, then a ladder
## shaft 6 m DOWN to what Pell dug out below; the way out is a lift shaft from Pell's Last Dig up behind the hut's
## barred gate. "shaft" and "lift" are the two 2 x 2 m holes joining the levels (a ladder in each). Only the spaces in
## `deadly` kill you when you fall in (the lower level is under 0 too). In new worlds from layout 16 on.
const DOWN := -6.0
const PELL := {
	id = "pell",
	name = "Pell's Dig",
	mouth = Vector2(36, 60),
	porch = Vector2(6, 4.6),  # F1314 (owner, Dec 10): a bigger hole for the wooden mine frame round the door
	since = 16,
	best = 100.0,
	chase_out = true,
	deadly = ["spike_pit"],
	crushers_always = true,  ## the Deep Seam's crushers never sleep (you watch their rhythm and run)
	spaces = [
		["entry", 34, 52, 38, 60, 0, 3.5],            # the way in
		["pells_hut", 32, 44, 40, 52, 0, 4.5],        # 1 bed, table, chest; the barred gate on its east wall
		["shed_door", 30, 46, 32, 50, 0, 3.5],
		["winch_shed", 24, 44, 30, 50, 0, 4.5],       # 2 the tripwire; the shaft in its north-west corner
		["pantry", 20, 48, 24, 52, 0, 3],             # 3 behind the cracked wall (Pell's stash)
		["lift_top", 40, 46, 46, 50, 0, 4.5],         #   behind the gate: the lever, the lift shaft's top
		["shaft", 24, 44, 26, 46, DOWN, 6.5],         # 4 the ladder down
		["lift", 44, 46, 46, 48, DOWN, 6.5],          #   the way out: up from the Last Dig
		["landing", 24, 40, 30, 46, DOWN, 4.5],       # 5 the shaft's foot (rats)
		["cave_in", 24, 36, 28, 40, DOWN, 3.5],       # 6 half fallen in: 4 m wide at its ends,
		["cave_squeeze", 24, 32, 26, 36, DOWN, 3.5],  #   2 m in the middle, a spear wall on each side there
		["cave_in_s", 24, 30, 28, 32, DOWN, 3.5],
		["sorting", 22, 22, 30, 30, DOWN, 4.5],       # 7 dart plate, bear jaws, Lost Miners
		["spoil", 14, 24, 22, 28, DOWN, 3.5],         # 8
		["den", 8, 22, 14, 28, DOWN, 4.5],            # 9 the rat pack, the loose stone
		["gallery_door", 30, 24, 32, 28, DOWN, 3.5],
		["gallery", 32, 20, 42, 28, DOWN, 5],         # 10 rotten boards over the spike pit
		["spike_pit", 34, 22, 38, 28, DOWN - 4.0, 5], #    (4 m down onto spikes: falling in kills)
		["seam", 38, 28, 42, 38, DOWN, 6],            # 11 the crushers (rock overhead)
		["shrine_door", 36, 32, 38, 36, DOWN, 3.5],
		["shrine", 30, 32, 36, 38, DOWN, 4.5],        # 12 the healing basin; the hidden boulder on its south side
		["niche", 32, 38, 34, 42, DOWN, 3],           #    behind the boulder (a chest)
		["dig_door", 38, 38, 42, 40, DOWN, 3.5],
		["pell_passage", 30, 38, 38, 48, DOWN, 5],    #    corridor from landing to dig; without this the rats stop at the room edge
		["dig", 36, 40, 54, 58, DOWN, 5],             # 13 Pell's Last Dig: the Foreman, the recipe stand, the lift (owner,
		                                              #    Nov 20: "a lot bigger"; F731, Nov 22: bigger again, 18 x 18 m,
		                                              #    2 miners and the boss)
	],
}

## Mossprop Workings: one tall mossy cave you climb. A rotten timber prop tower stands against its north cliff (decks at
## 5 and 10 m); the rooms are dug into the rock behind it. Boss: the Prop Warden. Built by tools/dungeons/make_mossprop.py
## (docs/design/zone1-dungeons/04-mossprop-workings.md). The way back down: a rope slide from the top deck to Base Camp.
const MOSSPROP := {
	id = "mossprop",
	name = "Root Mine",
	mouth = Vector2(30, 60),
	porch = Vector2(6, 4.6),  # F1314 (owner, Dec 10): a bigger hole for the wooden mine frame round the door
	since = 17,
	best = 130.0,
	chase_out = true,
	deadly = ["chasm"],
	no_raising = true,  ## (owner, Nov 21, F592: the Prop Warden doesn't bring the miners back here; kept for the next boss)
	crushers_always = true,  ## (owner, Nov 21, F590: "the crushers still don't work": they waited for a Pack Hall it hasn't got)
	spaces = [
		["entry", 28, 50, 32, 60, 0, 3.5],            # the way in
		["great_cave", 14, 24, 46, 50, 0, 16],        # the tall cave (natural rock, 16 m up): the tower stands in it
		["base_camp", 26, 40, 36, 50, 0, 4],          # 1 old camp at the cliff foot; the rope slide lands here
		["lower_walk", 14, 30, 16, 46, 2, 3],         # 2 rotten boards 2 m up along the west wall (Lost Miners shove)
		["rockfall_ledge", 14, 24, 20, 30, 2, 4],     # 3 under loose stalactites; the ladder up through the deck
		["second_floor_hall", 23, 23, 32, 29, 4, 7],  # the landing at the top of the first ladder (guards here wake when you arrive on floor 2)
		["tool_niche", 10, 26, 14, 30, 2, 3],         # 4 behind the hidden boulder: the spiked chest
		["prop_room", 16, 18, 24, 24, 5, 4],          # 5 dart wall
		["store_shed", 24, 18, 30, 24, 5, 4],         # 6 supplies, the cracked north wall
		["vault", 24, 14, 28, 18, 5, 3],              # 7 the hidden vault
		["chasm", 30, 24, 38, 34, -5, 5.5],           # 8 10 m under the bridge: spikes (falling in kills; F912: 0.5 m up into the cave, no rock sheet)
		["climbers_rest", 46, 28, 52, 34, 5, 4],      # 10 healing basin; a spear wall by the upper ladder
		["gallery", 20, 12, 24, 24, 10, 6],           # 12 crushers (rock overhead)
		["roost", 14, 12, 20, 18, 10, 4],             # 13 Tunnel Rats' roost, the loose stone
		["hall_door", 24, 12, 30, 16, 10, 4],
		["top_hall", 30, 10, 44, 24, 10, 6],          # 14 the Prop Warden; the barred gate out onto the top deck
	],
	## The great cave is natural rock (owner, Nov 21, F583: "still one big square"): its west, east and south walls and
	## its roof bulge in and dimple out (rough_bump); the floor and the north cliff (the tower's) stay flat. Near built
	## things the rock stays where the box puts it (mode 0) or may only dimple out (mode 1): [mode, x0, y0, z0, x1, y1, z1].
	## tools/dungeons/make_mossprop.py reads these to hang its stalactites from the roof; test_the_rock_keeps_off_the_tower.
	rough = {space = "great_cave", amp = 1.8, keep = [
		[0, 11.0, 0.0, 22.0, 21.0, 18.0, 31.5],   # the Rockfall Ledge, its doorway and its falling stalactites
		[1, 11.0, 0.0, 31.5, 17.5, 6.5, 45.0],    # behind the Lower Walk (its boards stand 0.5 m off the wall)
		[0, 11.0, 0.0, 45.0, 18.0, 4.0, 48.5],    # the ladder up onto the Lower Walk
		[0, 41.5, 0.0, 22.0, 49.0, 13.5, 37.5],   # the tower's east arm, the Climbers' Rest door, the ladder spikes
		[0, 24.5, 0.0, 46.0, 35.5, 5.5, 53.0],    # the way in and Base Camp's back
		[0, 30.5, 11.0, 22.0, 37.5, 18.0, 29.5],  # the swinging boulder's chain up to the roof
	]},
}

## The Tomb of Hald Ironbrow (owner, Nov 24, F843): a medium Stonehold-stone tomb, half fallen in and mossy, haunted
## by the four kinds of ghost; Hald himself is the boss. Two levels: the mourners' halls at 0 and the deep burial at
## DEEP = -8 m, joined by two stairs (the Grand Stair down from the Wardens' Hall; the Secret Stair up from the Grave
## Chamber to the way out behind the barred gate). Each stair is four 2 m steps of its own (floors -2 .. -8) so the rock
## fills in under them. Built by tools/dungeons/make_hald.py (docs/design/zone1-dungeons/2026-11-24-hald-decisions.md).
## `since = 20`: in every new world from layout 20 on (owner, Nov 28, F969: each dungeon gets its own cave).
const DEEP := -8.0
const HALD := {
	id = "hald",
	name = "Hald's Tomb",
	mouth = Vector2(42, 70),
	porch = Vector2(9, 6),  # F1314 (owner, Dec 10): a bigger hole for the carved stone arch round the door
	since = 20,
	mood = "tomb",  # F860 (owner, Nov 25: "make it darker"): Ambience.MOODS.tomb inside it, and dim torches
	torch_energy = 0.9,
	torch_range = 6.5,
	best = 130.0,
	chase_out = true,
	deadly = ["stair_pit", "chasm"],  # (F1207, Dec 8: the rooms' fake-floor pits are gone; the bridge slabs drop into the chasm)
	# F912: each pit's box reaches 0.5 m up into the room over it (like Pell's shaft). Ending exactly at the room's
	# floor, the two boxes met at 0 there and left a paper-thin sheet of rock over the pit: no spikes to see.
	no_raising = true,
	spaces = [
		["entry", 40, 62, 44, 70, 0, 3.5],                 # the way in
		["mourners_gate", 36, 54, 48, 62, 0, 5],           # 1 bell, banners; the barred gate on its east wall
		["exit_way", 48, 56, 66, 60, 0, 3.5],              #   behind the gate: the lever, the Secret Stair's top
		["candle_hall", 24, 56, 36, 60, 0, 3.5],           # 2 candle niches, the dart wall
		["offering_room", 16, 54, 24, 62, 0, 4.5],         # 3 offering tables and niches
		["scribe_niche", 12, 56, 16, 60, 0, 3],            # 4 the scribe's bones, the loose stone
		["statue_corridor", 18, 42, 22, 54, 0, 4],         # 5 honour guards, the falling stones
		["wardens_hall", 14, 30, 28, 42, 0, 6],            # 6 Bearded Shades
		["ossuary_door", 28, 34, 30, 38, 0, 3.5],
		["ossuary", 30, 32, 38, 40, 0, 4.5],               # 7 bone walls, Drifting Shades; the cracked north wall
		["ossuary_stash", 32, 28, 36, 32, 0, 3],           #   behind the cracked wall
		["broken_stair", 38, 34, 44, 38, 0, 8],            # 8 4 m up to the chapel; the south half gives way
		["stair_pit", 40, 34, 44, 36, -3, 3.5],              #   under the south half: spikes (falling in kills)
		["honour_chapel", 44, 30, 54, 42, 4, 5.5],         # 9 the Shield-Brother (the Bronze Key); F850: was 8 x 8 m
		["grand_stair_a", 18, 28, 22, 30, -2, 6],          # 10 the Grand Stair: 8 m down in four steps
		["grand_stair_b", 18, 26, 22, 28, -4, 8],
		["grand_stair_c", 18, 24, 22, 26, -6, 10],
		["grand_stair", 18, 20, 22, 24, DEEP, 12],         #    its foot (the old door lies broken)
		["names_hall", 14, 8, 28, 20, DEEP, 7],            # 11 name stones, carvings; Wrathful Shades
		["embalm_door", 12, 12, 14, 16, DEEP, 3.5],
		["embalmers", 4, 10, 12, 18, DEEP, 4.5],           # 12 stone tables, the drain grate; the hidden boulder west
		["embalm_niche", 2, 12, 4, 14, DEEP, 3],           #    behind the boulder (the spiked chest)
		["chapel_door", 6, 8, 10, 10, DEEP, 3.5],
		["quiet_chapel", 4, 0, 12, 8, DEEP, 4.5],          # 13 the healing basin
		["bridge_of_oaths", 28, 12, 42, 16, DEEP, 6],      # 14 cracked slabs over the chasm
		["chasm", 30, 12, 40, 16, DEEP - 10.0, 10.5],        #    10 m down onto spikes (falling in kills)
		["shield_hall", 42, 12, 46, 24, DEEP, 4],          # 15 shields down both walls
		["goods_door", 46, 14, 48, 18, DEEP, 3.5],
		["grave_goods", 48, 12, 56, 20, DEEP, 4.5],        # 19 the looted chest, the drinking horn
		["collapsed_tunnel", 56, 14, 66, 18, DEEP, 3.5],   # 20 the tripwire; a tomb robber under the rubble
		["antechamber", 40, 24, 48, 32, DEEP, 4.5],        # 16 guards and weapon racks; Bearded Shades
		["tomb_door", 42, 32, 46, 36, DEEP, 3.5],
		["halds_tomb", 40, 36, 52, 48, DEEP, 5],           # 17 Hald Ironbrow rises from his tomb
		["bronze_door", 44, 48, 48, 50, DEEP, 3.5],        #    the locked Bronze door behind him
		["grave_chamber", 42, 50, 50, 56, DEEP, 4.5],      # 21 the recipe stand, his armour and hammer
		["secret_landing", 50, 50, 54, 54, DEEP, 4.5],     # 18 the Secret Stair: 8 m up in four steps
		["secret_stair_d", 54, 50, 56, 54, DEEP, 6],
		["secret_stair_c", 56, 50, 58, 54, -6, 8],
		["secret_stair_b", 58, 50, 60, 54, -4, 8],
		["secret_stair_a", 60, 50, 62, 54, -2, 6],
		["secret_top", 62, 50, 66, 56, 0, 4],              #    its top: round into the way out
	],
}

## The Quiet Barrows (owner, Nov 25, F906): a medium Stonehold-stone barrow, rings of burial rooms round an old
## shaft, three levels (0, OLDER = -8, OLDEST = -16), each older than the one above; ghosts and spiders, the Barrow
## Keeper (a rune ghost) the boss. Straight stairs wind round the shaft: the Spiral Stair east from the First Ring, the
## Deep Stair back west under it. The way out: the Air Shaft's ladder from the King's Grave up to a ledge high in the
## Barrow Door's west wall; jump down onto the soft heap. Built by tools/dungeons/make_barrows.py
## (docs/design/zone1-dungeons/2026-11-25-barrows-decisions.md). `since = 20`: in every new world from layout 20 on.
const OLDER := -8.0
const OLDEST := -16.0
const BARROWS := {
	id = "barrows",
	name = "Quiet Graves",
	mouth = Vector2(40, 70),
	porch = Vector2(9, 6),  # F1314 (owner, Dec 10): a bigger hole for the carved stone arch round the door
	since = 20,
	mood = "tomb",
	torch_energy = 0.9,
	torch_range = 6.5,
	best = 140.0,
	chase_out = true,
	deadly = ["chasm"],
	no_raising = true,
	spaces = [
		["entry", 38, 62, 42, 70, 0, 3.5],                 # the way in
		["barrow_door", 36, 54, 44, 62, 0, 9],             # 1 the exit ledge's dark hole high in its west wall
		["exit_ledge", 30, 58, 36, 62, 6, 3.5],            #   the Air Shaft comes up here; jump down onto the soft heap
		["long_barrow", 38, 42, 42, 54, 0, 6],             # 2 the rolling boulder (6 high: its hole sits over the north end)
		["alcove_w", 36, 46, 38, 50, 0, 3],                #   the side alcoves (safe from the boulder)
		["alcove_e", 42, 46, 44, 50, 0, 3],
		["first_ring", 34, 30, 46, 42, 0, 5],              # 3 Drifting Shades; a chest
		["smith_door", 32, 34, 34, 38, 0, 3.5],
		["smith_barrow", 24, 32, 32, 40, 0, 4.5],          # 4 the loose stone (a buried chest)
		["hunter_door", 26, 28, 30, 32, 0, 3.5],
		["hunter_barrow", 24, 20, 32, 28, 0, 4.5],         # 5 spiders in the dark
		["spiral_a", 46, 34, 48, 38, -2, 6],               # 6 the Spiral Stair: 8 m down in four steps (falling stones)
		["spiral_b", 48, 34, 50, 38, -4, 8],
		["spiral_c", 50, 34, 52, 38, -6, 10],
		["spiral_foot", 52, 34, 56, 38, OLDER, 12],
		["second_ring", 56, 28, 68, 40, OLDER, 5],         # 7 Bearded Shades
		["twins_door", 60, 40, 64, 44, OLDER, 3.5],
		["twins", 58, 44, 66, 52, OLDER, 4.5],             # 8 two coffins, a chest; the cracked back wall
		["twins_vault", 60, 52, 64, 56, OLDER, 3],         # 9 behind the cracked wall
		["keepers_corridor", 60, 16, 64, 28, OLDER, 4],    # 10 bear jaws in the grave dust
		["shrine_door", 64, 20, 66, 24, OLDER, 3.5],
		["shrine", 66, 18, 74, 26, OLDER, 4.5],            # 13 the healing basin
		["keepers_barrow", 56, 4, 68, 16, OLDER, 5],       # 11 a big Warden and its pack
		["sunken_door", 54, 8, 56, 12, OLDER, 3.5],
		["sunken_barrow", 42, 4, 54, 16, OLDER, 5],        # 12 the spiked chest
		["deep_a", 54, 28, 56, 32, -10, 6],                # 14 the Deep Stair: 8 m down in four steps, back west
		["deep_b", 52, 28, 54, 32, -12, 8],
		["deep_c", 50, 28, 52, 32, -14, 10],
		["deep_foot", 46, 28, 50, 32, OLDEST, 12],
		["hall_of_bones", 34, 22, 46, 34, OLDEST, 6],      # 15 spiders and Drifting Shades, the dart plate
		["mourning_niche", 40, 20, 42, 22, OLDEST, 3],     # 18 behind the boulder (a chest)
		["bridge_door", 32, 26, 34, 30, OLDEST, 3.5],
		["ash_bridge", 18, 24, 32, 32, OLDEST, 6],         # 16 slabs over the chasm, swinging boulders, Wrathful Shades
		["chasm", 22, 24, 30, 32, OLDEST - 3.0, 3.5],        #    a 3 m trench of spikes you can see (falling in kills; owner, F908)
		["spear_gate", 18, 32, 22, 42, OLDEST, 4],         # 17 spear walls
		["kings_door", 18, 42, 22, 44, OLDEST, 3.5],
		["kings_barrow", 14, 44, 28, 56, OLDEST, 6],       # 19 the Barrow Keeper (the Barrow Key)
		["grave_gate", 28, 48, 30, 52, OLDEST, 3.5],       #    locked: the Barrow Key
		["kings_grave", 30, 48, 38, 56, OLDEST, 4.5],      # 21 the recipe stand, the big chest
		["air_shaft", 30, 56, 34, 60, OLDEST, 4],          # 20 the Air Shaft's foot
		["air_hole", 30, 58, 32, 60, OLDEST, 25],          #    its ladder up to the exit ledge (+6)
	],
}

## Brassgate Vault (owner, Nov 28, F975): a medium Stonehold-stone treasury, two levels: the toll halls at 0 and the
## mint at MINT = -8. Lost miners guard the toll halls, ghosts the mint; the Vault Captain (a big shielded miner)
## holds the Vault Key to the Strongroom. Two straight stairs: the Mint Stair down east off the Guard Corridor, the
## Back Stair up into the Inner Door. The way out: the Bolt-hole from the Strongroom ends behind the barred gate in
## the Brass Gate's west wall (a lever opens it). Built by tools/dungeons/make_brassgate.py
## (docs/design/zone1-dungeons/2026-11-28-brassgate-decisions.md). `since = 20`: in every new world from layout 20 on.
const MINT := -8.0
const BRASSGATE := {
	id = "brassgate",
	name = "Brass Vault",
	mouth = Vector2(40, 70),
	porch = Vector2(9, 6),  # F1314 (owner, Dec 10): a bigger hole for the carved stone arch round the door
	since = 20,
	mood = "tomb",
	torch_energy = 1.0,
	torch_range = 7.0,
	best = 140.0,
	chase_out = true,
	crushers_always = true,  # (the coin press stamps in its rhythm all the time: watch it and run)
	deadly = ["chute_pit"],
	no_raising = true,
	spaces = [
		["entry", 38, 62, 42, 70, 0, 3.5],                 # the way in
		["brass_gate", 36, 54, 44, 62, 0, 5],              # 1 the round door; the barred gate in its west wall (the way out)
		["bolt_hole", 22, 56, 36, 60, 0, 3.5],             # 20 the guards' escape tunnel from the Strongroom: the lever
		["toll_door", 38, 52, 42, 54, 0, 3.5],
		["toll_hall", 34, 40, 46, 52, 0, 6],               # 2 lost miners on guard, a chest
		["count_door", 46, 44, 48, 48, 0, 3.5],
		["counting_room", 48, 42, 56, 50, 0, 4.5],         # 3 old desks; the loose stone (a buried chest)
		["guard_corridor", 38, 28, 42, 40, 0, 4],          # 4 the tripwire
		["mint_a", 42, 32, 44, 36, -2, 6],                 # 9 the Mint Stair: 8 m down in four steps, east
		["mint_b", 44, 32, 46, 36, -4, 8],
		["mint_c", 46, 32, 48, 36, -6, 10],
		["mint_foot", 48, 32, 52, 36, MINT, 12],
		["weighing_hall", 34, 16, 46, 28, 0, 6],           # 5 big scales, the dart plate, lost miners
		["clerks_door", 46, 20, 48, 24, 0, 3.5],
		["clerks_rooms", 48, 18, 56, 26, 0, 4.5],          # 6 lost miners; the cracked east wall
		["clerks_hoard", 56, 20, 60, 24, 0, 3],            # 7 behind the cracked wall
		["inner_way", 32, 20, 34, 24, 0, 3.5],
		["inner_door", 24, 18, 32, 26, 0, 5],              # 8 the huge round door, its lock smashed: it stands open
		["swing_way", 22, 20, 24, 24, 0, 3.5],
		["swing_hall", 6, 20, 22, 24, 0, 6],               # 16 the swinging boulders (time the gaps, or shoot the chains)
		["boulder_niche", 4, 20, 6, 22, 0, 3],             # 18 behind the hidden boulder (a chest)
		["treasury_corridor", 8, 24, 12, 36, 0, 4],        # 17 two chests in the walls
		["vault_door", 8, 36, 12, 38, 0, 3.5],
		["vault_hall", 4, 38, 18, 50, 0, 6],               # 19 the Vault Captain and his guards (the Vault Key)
		["vault_lock", 14, 50, 18, 54, 0, 3.5],            #    the Strongroom's round door: locked (the Vault Key)
		["strongroom", 14, 54, 22, 62, 0, 4.5],            # 21 the recipe stand, the big chest
		["old_mint", 52, 28, 64, 40, MINT, 5],             # 10 cold furnaces, coin moulds; Drifting Shades
		["mint_work", 56, 24, 60, 28, MINT, 3.5],
		["workers_hall", 52, 12, 64, 24, MINT, 6],         # 11 the coin press (a crusher), Bearded Shades, a chest
		["coin_chute", 40, 14, 52, 18, MINT, 4],           # 12 where the coins slid down: push walls shove you into the chute
		["chute_pit", 44, 14, 50, 16, MINT - 4.0, 5],     #    (4 m down onto spikes: falling in kills)
		["captains_quarters", 32, 14, 40, 22, MINT, 5],    # 13 the bodyguard and his pack; the portcullis drops behind you
		["shrine_door", 34, 12, 38, 14, MINT, 3.5],
		["guard_shrine", 32, 2, 40, 12, MINT, 4.5],        # 14 the healing basin
		["shrine_way", 30, 6, 32, 10, MINT, 3.5],
		["back_foot", 26, 6, 30, 12, MINT, 12],            # 15 the Back Stair: 8 m up in four steps, north to south
		["back_c", 26, 12, 30, 14, -6, 10],
		["back_b", 26, 14, 30, 16, -4, 8],
		["back_a", 26, 16, 30, 18, -2, 6],
	],
}

## Hall of the Shieldbearers (owner, Nov 28, F977): a medium Stonehold-stone barracks, two levels: the barracks at 0 and
## the drill cellars at CELLAR = -8. Skeleton soldiers everywhere; Sergeant Halfhelm (a big shield-bash skeleton) holds
## the Armoury Key to the Captain's Armoury. Two straight stairs: the Cellar Stair down east off the Training Yard, the
## Back Stair up south into the Armoury Door hall. The Shield Bridge crosses a 10 m chasm (open both sides). The way out:
## the bolt-hole from the Captain's Armoury ends behind the barred gate in the Muster Gate's west wall (a lever opens it).
## Built by tools/dungeons/make_shieldbearers.py (docs/design/zone1-dungeons/2026-11-28-shieldbearers-decisions.md).
## `since = 28`: in every new world from layout 28 on (owner, Dec 7, F1177: all 12 in every world).
const CELLAR := -8.0
const SHIELDBEARERS := {
	id = "shieldbearers",
	name = "Shield Hall",
	mouth = Vector2(46, 70),
	porch = Vector2(9, 6),  # F1314 (owner, Dec 10): a bigger hole for the carved stone arch round the door
	since = 28,
	mood = "tomb",
	torch_energy = 1.0,
	torch_range = 7.0,
	best = 140.0,
	chase_out = true,
	deadly = ["practice_spikes", "chasm"],
	no_raising = true,
	spaces = [
		["entry", 44, 62, 48, 70, 0, 3.5],                 # the way in
		["muster_gate", 42, 54, 50, 62, 0, 5],             # 1 the round door; the barred gate in its west wall (the way out)
		["bolt_hole", 24, 58, 42, 62, 0, 3.5],             # 21 the soldiers' old way home from the Captain's Armoury: the lever
		["muster_door", 44, 52, 48, 54, 0, 3.5],
		["parade_ground", 40, 40, 52, 52, 0, 6],           # 2 Hollow Miners still drilling
		["sentry_door", 52, 44, 54, 48, 0, 3.5],
		["sentry_walk", 54, 40, 58, 52, 0, 4],             # 3 guards and a chest at its end
		["mess_door", 44, 38, 48, 40, 0, 3.5],
		["mess_hall", 40, 26, 52, 38, 0, 6],               # 4 long tables, Bone Rots, a chest
		["kitchen_door", 52, 30, 54, 34, 0, 3.5],
		["kitchens", 54, 28, 62, 36, 0, 4.5],              # 5 the loose stone (a buried chest)
		["row_door", 36, 30, 40, 34, 0, 3.5],
		["barracks_row", 24, 30, 34, 32, 0, 4],            # 6 spears stab out of the walls (F1221: 2 m narrow, spears both sides)
		["row_end", 34, 30, 36, 34, 0, 4],                 #    its east end, as wide as the row door
		["bunk_door", 28, 32, 32, 36, 0, 3.5],
		["bunk_rooms", 26, 36, 34, 44, 0, 4.5],            # 7 Bone Rots in the bunks; the cracked west wall
		["deserters_stash", 22, 38, 26, 42, 0, 3],         # 8 behind the cracked wall
		["yard_door", 28, 26, 32, 30, 0, 3.5],
		["training_yard", 24, 14, 36, 26, 0, 6],           # 9 bear jaws in the sand, Bone Rots
		["forced_door", 22, 16, 24, 20, 0, 3.5],
		["armoury_door", 14, 14, 22, 22, 0, 5],            # 10 the hall before the armoury (its door forced long ago)
		["armoury_way", 12, 16, 14, 20, 0, 3.5],
		["armoury", 4, 14, 12, 22, 0, 4.5],                # 17 racks of old shields; the hidden boulder (a spiked chest)
		["boulder_niche", 2, 18, 4, 20, 0, 3],             #    behind the hidden boulder
		["bridge_way", 6, 22, 10, 24, 0, 3.5],
		["shield_bridge", 4, 24, 12, 38, 0, 6],            # 18 slabs down the middle over the chasm, open both sides
		["chasm", 4, 26, 12, 36, -10, 10.5],               #    10 m down onto spikes (falling in kills)
		["banner_hall", 6, 38, 10, 50, 0, 4.5],            # 19 a quiet walk before the end
		["captain_door", 6, 50, 10, 52, 0, 3.5],
		["captains_hall", 2, 52, 14, 66, 0, 6],            # 20 Sergeant Halfhelm and two soldiers (the Armoury Key)
		["armoury_lock", 14, 58, 16, 62, 0, 3.5],          #    the Captain's Armoury's round door: locked (the Armoury Key)
		["captains_armoury", 16, 56, 24, 64, 0, 4.5],      # 21 the recipe stand, the big chest
		["cellar_a", 36, 14, 38, 18, -2, 6],               # 11 the Cellar Stair: 8 m down in four steps, east
		["cellar_b", 38, 14, 40, 18, -4, 8],
		["cellar_c", 40, 14, 42, 18, -6, 10],
		["cellar_foot", 42, 14, 46, 18, CELLAR, 12],
		["drill_cellar", 46, 10, 54, 18, CELLAR, 5],       # 12 the tripwire crossbow, soldiers
		["pit_door", 46, 8, 50, 10, CELLAR, 3.5],
		["practice_pit", 42, 0, 50, 8, CELLAR, 5],         # 13 old slabs over spikes in the middle: keep to the edge
		["practice_spikes", 44, 2, 48, 6, CELLAR - 4.0, 5],  #  (4 m down onto spikes: falling in kills)
		["quarters_door", 40, 2, 42, 6, CELLAR, 3.5],
		["sergeants_quarters", 32, 0, 40, 8, CELLAR, 5],   # 14 the bodyguard and his pack; the portcullis drops behind you
		["infirmary_door", 30, 2, 32, 6, CELLAR, 3.5],
		["infirmary", 22, 0, 30, 8, CELLAR, 4.5],          # 15 the healing basin
		["back_foot", 18, 2, 22, 8, CELLAR, 12],           # 16 the Back Stair: 8 m up in four steps, north to south (F1226: its foot
		                                                   #    opens into the Infirmary at floor level, z 2-6)
		["back_c", 18, 8, 22, 10, -6, 10],
		["back_b", 18, 10, 22, 12, -4, 8],
		["back_a", 18, 12, 22, 14, -2, 6],
	],
}

## The Vigil of Orrin Stonejaw (owner, Nov 28, F980): a medium bell temple of very old Hearthbrick (worn, crumbling, a
## little Stonehold stone here and there), three levels going UP: the halls at 0, the rune halls at RUNE = +8, the bell
## tower at BELL = +16 (only its top, Orrin's Vigil and Orrin's Rest, is newer brick). Skeletons and Rune Callers; the
## Bell-Ringer (a huge skeleton with a bell-hammer) holds the Rune Key to Orrin's Rest. Two straight stairs: the First
## Stair up west off the Hall of Pillars, the Tower Stair up south from the Rune Door hall. The Broken Bridge crosses a
## 10 m chasm (open both sides). The way out: the Pilgrims' Slide down from Orrin's Rest to a ledge 8 m up in the
## Pilgrims' Door's east wall; jump down. Built by tools/dungeons/make_orrin.py
## (docs/design/zone1-dungeons/2026-11-28-orrin-decisions.md). `since = 28`: in every new world from layout 28 on (owner, Dec 7, F1177).
const RUNE := 8.0
const BELL := 16.0
const ORRIN := {
	id = "orrin",
	name = "Orrin's Watch",
	mouth = Vector2(46, 70),
	porch = Vector2(9, 6),  # F1314 (owner, Dec 10): a bigger hole for the carved stone arch round the door
	since = 28,
	mood = "tomb",
	torch_energy = 0.9,
	torch_range = 6.5,
	best = 140.0,
	chase_out = true,
	deadly = ["echo_pit", "chasm"],
	no_raising = true,
	spaces = [
		["entry", 44, 62, 48, 70, 0, 3.5],                 # the way in
		["pilgrims_door", 40, 52, 52, 62, 0, 12],          # 1 the round door; the exit ledge's hole 8 m up its east wall
		["exit_ledge", 52, 54, 64, 58, RUNE, 3.5],         # 20 the Pilgrims' Slide comes out here: jump down onto the rags
		["slide_foot", 64, 54, 68, 64, RUNE, 6],           #    the slide's foot
		["pillar_door", 44, 50, 48, 52, 0, 3.5],
		["hall_of_pillars", 40, 38, 52, 50, 0, 6],         # 2 old brick pillars; Bone Rots; darts from the wall
		["robing_door", 52, 42, 54, 46, 0, 3.5],
		["robing_room", 54, 40, 62, 48, 0, 4.5],           # 3 the loose stone (a buried chest)
		["first_foot", 36, 40, 40, 44, 0, 6],              # 4 the First Stair: 8 m up in four steps, west (falling stones)
		["first_a", 34, 40, 36, 44, 0, 6],
		["first_b", 32, 40, 34, 44, 2, 6],
		["first_c", 30, 40, 32, 44, 4, 6],
		["first_d", 28, 40, 30, 44, 6, 6],
		["rune_gallery", 16, 36, 28, 48, RUNE, 6],         # 5 Rune Callers; a pressure plate shoots darts
		["cells_way", 20, 24, 24, 36, RUNE, 4],            # 8 the Acolytes' Cells corridor: Bone Rots
		["carvers_door", 24, 28, 26, 32, RUNE, 3.5],
		["carvers_workshop", 26, 22, 36, 32, RUNE, 5],     # 6 a chest; the cracked east wall
		["carvers_vault", 36, 24, 40, 28, RUNE, 3],        # 7 behind the cracked wall
		["echo_door", 20, 22, 24, 24, RUNE, 3.5],
		["hall_of_echoes", 14, 10, 26, 22, RUNE, 6],       # 9 the crumbling floor in the middle: keep to the edge
		["echo_pit", 16, 12, 24, 20, RUNE - 4.0, 5],       #    (4 m down onto spikes: falling in kills)
		["sanctum_door", 12, 14, 14, 18, RUNE, 3.5],
		["acolytes_sanctum", 4, 12, 12, 20, RUNE, 5],      # 10 the Rune Elder and his pack
		["shrine_door", 6, 10, 10, 12, RUNE, 3.5],
		["quiet_shrine", 4, 2, 12, 10, RUNE, 4.5],         # 11 the healing basin
		["rune_way", 6, 20, 10, 22, RUNE, 3.5],
		["rune_hall", 4, 22, 12, 30, RUNE, 5],             # 12 the Rune Door hall: a chest
		["tower_foot", 4, 30, 8, 34, RUNE, 6],             # 13 the Tower Stair: 8 m up in four steps, south
		["tower_a", 4, 34, 8, 36, RUNE, 6],
		["tower_b", 4, 36, 8, 38, RUNE + 2.0, 6],
		["tower_c", 4, 38, 8, 40, RUNE + 4.0, 6],
		["tower_d", 4, 40, 8, 42, RUNE + 6.0, 6],
		["bell_walk", 2, 42, 10, 50, BELL, 5],             # 14 Hollow Miners keep the bells
		["bridge_way", 6, 50, 10, 52, BELL, 3.5],
		["broken_bridge", 4, 52, 12, 68, BELL, 6],         # 15 slabs down the middle over the chasm, open both sides
		["chasm", 4, 54, 12, 64, BELL - 10.0, 10.5],       #    10 m down onto spikes (falling in kills)
		["loft_niche", 2, 64, 4, 66, BELL, 3],             # 17 the Bellringer's Loft: behind the hidden boulder
		["bell_run", 12, 64, 24, 68, BELL, 4],             # 16 spears stab out of the walls
		["bell_alcove", 16, 68, 20, 70, BELL, 3],          #    the side niche
		["belfry", 20, 64, 24, 68, BELL + 4.0, 4],         #    the dark shaft over its east end: the bell waits up there (F1039)
		["antechamber", 24, 62, 32, 70, BELL, 5],          # 18 a quiet room before the end
		["vigil_door", 32, 64, 34, 68, BELL, 3.5],
		["orrins_vigil", 34, 56, 46, 70, BELL, 8],         # 19 the Bell-Ringer (the Rune Key) and two Hollow Miners
		["rune_lock", 46, 60, 48, 64, BELL, 3.5],          #    Orrin's Rest's round door: locked (the Rune Key)
		["orrins_rest", 48, 58, 56, 66, BELL, 4.5],        # 21 the recipe stand, the big chest
		["slide_a", 56, 60, 58, 64, BELL - 2.0, 6],        # 20 the Pilgrims' Slide: 8 m down in four steps, east
		["slide_b", 58, 60, 60, 64, BELL - 4.0, 6],
		["slide_c", 60, 60, 62, 64, BELL - 6.0, 6],
		["slide_d", 62, 60, 64, 64, RUNE, 6],
	],
}

## Emberdeep Forge (owner, Nov 28, F982): a big old dwarf forge of sooty but solid Hearthbrick, three levels going DOWN:
## the halls at 0, the cooling halls at COOL = -10, the deep furnace at FURNACE = -20 (still glowing). Skeletons and Slag
## Throwers; the Forge Foreman (a huge skeleton smith) holds the Forge Key to the Forge Treasury. Two stairs: the Deep Stair
## down east past the Crucible Bridge (two flights, a landing at -10), the Back Stair up north from the cooling halls into
## the Great Door. The Coal Chute drops 10 m from the Coal Store onto the coal heap in the Coal Cellar (one way). The way
## out: the Ember Lift rises 20 m from beside the Forge Treasury to a room behind the barred gate in the Ember Gate (the
## lever opens it). Built by tools/dungeons/make_emberdeep.py
## (docs/design/zone1-dungeons/2026-11-28-emberdeep-decisions.md). `since = 28`: in every new world from layout 28 on (owner, Dec 7, F1177).
const COOL := -10.0
const FURNACE := -20.0
const EMBERDEEP := {
	id = "emberdeep",
	name = "Ember Deep",
	mouth = Vector2(38, 90),
	since = 28,
	porch = Vector2(12, 8),  # F1314 (owner, Dec 10): a 12 x 8 m hole for the brick front round the door
	mood = "tomb",
	torch_energy = 0.9,
	torch_range = 6.5,
	best = 140.0,
	chase_out = true,
	deadly = ["crucible_pit", "quench_channel"],
	bites = {"slag_trough": 25.0},  # (the hot slag the push wall shoves you into: 25 every 2 s, never deadly; F982, F1056 "much more")
	bite_say = "The hot slag burns!",
	no_raising = true,
	spaces = [
		["entry", 36, 82, 40, 90, 0, 3.5],                 # the way in
		["ember_gate", 34, 74, 42, 82, 0, 6],              # 1 the round brick door; the barred gate in the east wall
		["lift_top", 42, 74, 46, 78, 0, 3.5],              # 30 the lift comes up here, behind the barred gate (lever)
		["ash_door", 36, 72, 40, 74, 0, 3.5],
		["ash_hall", 30, 60, 46, 72, 0, 6],                # 2 grey ash; Bone Rots; a chest
		["coal_door", 46, 64, 48, 68, 0, 3.5],
		["coal_store", 48, 60, 56, 68, 0, 4.5],            # 9 coal heaps, bear jaws in the dust
		["coal_nook", 56, 62, 58, 66, 0, 3],               #   behind the hidden boulder: a chest
		["coal_chute", 52, 56, 56, 60, COOL, 14.5],        # 10 the shaft: drop 10 m onto the coal heap (open to the store and the cellar)
		["soot_corridor", 16, 64, 30, 68, 0, 4.5],         # 3 tipping braziers (step 2)
		["tool_hall", 0, 60, 16, 72, 0, 6],                # 4 tool racks; Hollow Miners; a chest
		["dorm_door", 2, 72, 6, 74, 0, 3.5],
		["dorm", 0, 74, 8, 82, 0, 4],                      # 7 Bone Rots in the bunks; the loose stone (buried chest)
		["hidden_smithy", 8, 74, 16, 82, 0, 4],            # 8 behind the dorm's cracked east wall: a little forge, the vault chest
		["bellows_walk", 0, 46, 4, 60, 0, 4.5],            # 5 the push wall (step 2) shoves you east into the trough
		["slag_trough", 4, 48, 6, 58, -1, 5.5],            #   1 m deep: hurts, never kills; steps out at either end
		["great_door", 0, 38, 12, 46, 0, 6],               # 6 the huge broken round door; the Back Stair comes up here
		["anvils_door", 4, 36, 8, 38, 0, 3.5],
		["hall_of_anvils", 0, 24, 16, 36, 0, 7],           # 20 rows of anvils: Hollow Miners + Bone Rots (the big fight)
		["ingot_ramp", 16, 26, 30, 30, 0, 4.5],            # 21 the rolling anvil (step 2)
		["ramp_alcove", 20, 30, 24, 34, 0, 3],             #   the safe side alcove
		["deep_alcove", 24, 18, 28, 26, 0, 3],             # 22 the alcove that goes deeper: a chest at the back
		["crucible_bridge", 30, 26, 44, 30, 0, 6],         # 23 the bridge over the pit (the swinging crucible: step 2)
		["crucible_pit", 32, 22, 42, 34, COOL, 16],        #   10 m down into glowing metal (falling in kills); open up to the bridge's ceiling
		["bridge_end", 44, 24, 48, 32, 0, 5],
		["deep_a", 48, 26, 50, 30, -2, 6],                 # 24 the Deep Stair: first flight, 10 m down east
		["deep_b", 50, 26, 52, 30, -4, 6],
		["deep_c", 52, 26, 54, 30, -6, 6],
		["deep_d", 54, 26, 56, 30, -8, 6],
		["deep_e", 56, 26, 58, 30, COOL, 6],
		["deep_landing", 58, 24, 62, 32, COOL, 6],
		["deep_f", 62, 26, 64, 30, COOL - 2.0, 6],         #    second flight, 10 m on down east
		["deep_g", 64, 26, 66, 30, COOL - 4.0, 6],
		["deep_h", 66, 26, 68, 30, COOL - 6.0, 6],
		["deep_i", 68, 26, 70, 30, COOL - 8.0, 6],
		["deep_j", 70, 26, 72, 30, FURNACE, 6],
		["deep_foot", 72, 24, 76, 32, FURNACE, 6],
		["coal_cellar", 52, 48, 60, 56, COOL, 5],          # 11 Bone Rots in the dark; the coal heap under the chute
		["cool_door", 50, 50, 52, 54, COOL, 3.5],
		["cooling_room", 42, 48, 50, 56, COOL, 7],         # 12 racks of blades; Slag Throwers on a ledge along the west wall
		["sort_door", 44, 46, 48, 48, COOL, 3.5],
		["ore_sorting", 42, 38, 50, 46, COOL, 4.5],        # 18 sorting tables, a chest, Bone Rots
		["collapsed_tunnel", 50, 40, 64, 44, COOL, 3.5],   # 19 the dart wall; a chest at the far end
		["rubble_way", 58, 32, 62, 40, COOL, 3.5],         #    F1246 (owner, Dec 8: no dead ends): on south to the Deep Stair's landing
		["hammer_row", 30, 50, 42, 54, COOL, 5],           # 13 swinging anvils (step 2)
		["quench_hall", 14, 44, 30, 56, COOL, 6],          # 14 the molten channel across the middle (beams + the plank bridge)
		["quench_channel", 20, 44, 24, 56, COOL - 2.0, 2.5], #    falling in kills (2.5 tall: 0.5 m up into the hall, or a paper-thin skin of rock is left where they meet: Dec 4)
		["office_door", 16, 56, 20, 58, COOL, 3.5],
		["foremans_office", 14, 58, 22, 66, COOL, 5],      # 15 the Forge Guard and his pack
		["rest_door", 12, 62, 14, 66, COOL, 3.5],
		["smelters_rest", 4, 60, 12, 68, COOL, 4.5],       # 16 the healing shrine
		["back_foot", 8, 56, 12, 60, COOL, 6],             # 17 the Back Stair: 10 m up north in five steps into the Great Door
		["back_a", 8, 54, 12, 56, COOL, 6],
		["back_b", 8, 52, 12, 54, -8, 6],
		["back_c", 8, 50, 12, 52, -6, 6],
		["back_d", 8, 48, 12, 50, -4, 6],
		["back_e", 8, 46, 12, 48, -2, 6],
		["gallery_door", 72, 32, 76, 34, FURNACE, 3.5],
		["furnace_gallery", 66, 34, 82, 46, FURNACE, 7],   # 25 cold furnaces, tipping braziers (step 2), Slag Throwers
		["slag_door", 72, 46, 76, 48, FURNACE, 3.5],
		["slag_pits", 66, 48, 82, 60, FURNACE, 6],         # 26 shallow pits of cold slag (not deadly); Bone Rots
		["study_door", 82, 52, 84, 56, FURNACE, 3.5],      #   opens with the secret lever
		["masters_study", 84, 50, 92, 58, FURNACE, 4.5],   # 27 the chest on the spike holes
		["shrine_door", 64, 52, 66, 56, FURNACE, 3.5],
		["anvil_shrine", 56, 50, 64, 58, FURNACE, 4.5],    # 28 the healing shrine before the last fight
		["heart_door", 68, 60, 72, 62, FURNACE, 3.5],      #   a round door (boss room rule)
		["heart_of_emberdeep", 60, 62, 76, 78, FURNACE, 9], # 29 the great furnace (south wall), 4 raised anvil blocks; the Foreman
		["forge_lock", 58, 72, 60, 76, FURNACE, 3.5],      #   the treasury's round door: locked (the Forge Key)
		["forge_treasury", 50, 70, 58, 78, FURNACE, 4.5],  # 31 the recipe stand, the big chest
		["lift_walk", 46, 74, 50, 78, FURNACE, 3.5],       # 30 to the Ember Lift
		["lift_shaft", 42, 74, 46, 78, FURNACE, 23.5],     #    the lift platform rises 20 m to lift_top
	],
}

## The Hammerfall Works (owner, Nov 28, F984): a giant old dwarf works of Hearthbrick, grand but wrecked, on three levels:
## the works at 0, the gear galleries at GEARS = +10, the undercroft and the Master's halls at UNDER = -10. Skeletons and
## smith ghosts. The Gearmaster (up the Gear Stair) holds the Gear Key, the Smeltwarden (down the Undercroft Stair) the
## Hammer Key; both keys open the two-lock gate north of the Great Anvil Hall, on to the Press Hall, the Bridge of Chains,
## the Ore Stair down and the Master of the Works. The treasury's portcullis lifts when he falls; the chain hoist rises
## 10 m to the barred gate in the Works Gate (the lever opens it). Built by tools/dungeons/make_hammerfall.py
## (docs/design/zone1-dungeons/2026-11-28-hammerfall-decisions.md). `since = 28`: in every new world from layout 28 on (owner, Dec 7, F1177).
const GEARS := 10.0
const UNDER := -10.0
const HAMMERFALL := {
	id = "hammerfall",
	name = "Hammer Works",
	mouth = Vector2(60, 104),
	since = 28,
	porch = Vector2(12, 8),  # F1314 (owner, Dec 10): a 12 x 8 m hole for the brick front round the door
	mood = "tomb",
	torch_energy = 0.9,
	torch_range = 6.5,
	best = 140.0,
	chase_out = true,
	deadly = ["chain_chasm", "molten_channel"],
	bites = {"gear_trough": 12.0,  # (its broken gear teeth: 12 every 2 s you walk in it, never deadly; DungeonBuild)
		"belt_pit_n": 25.0, "belt_pit_w": 25.0, "belt_pit_sw": 25.0, "belt_pit_se": 25.0, "belt_pit_e": 25.0},  # (F1082 spike pits)
	bite_say = {"gear_trough": "The broken gear teeth bite!", "belt_pit_n": "Spikes! Climb out!", "belt_pit_w": "Spikes! Climb out!",
		"belt_pit_sw": "Spikes! Climb out!", "belt_pit_se": "Spikes! Climb out!", "belt_pit_e": "Spikes! Climb out!"},
	no_raising = true,
	spaces = [
		["entry", 58, 96, 62, 104, 0, 3.5],                # the way in
		["works_gate", 52, 84, 68, 96, 0, 7],              # 1 round brick gate, a hammer carved over it; the barred gate in the west wall
		["hoist_top", 48, 84, 52, 88, 0, 3.5],             # 29 the hoist comes up here, behind the barred gate (lever)
		["yard_door", 58, 82, 62, 84, 0, 3.5],
		["yard", 52, 70, 68, 82, 0, 7],                    # 2 old carts and crates; Bone Rots; bear jaws
		["clerk_door", 50, 74, 52, 78, 0, 3.5],
		["clerks_office", 42, 72, 50, 80, 0, 4.5],         # 3 ledgers, a chest; the loose stone (buried chest)
		["tool_door", 68, 74, 70, 78, 0, 3.5],
		["toolroom", 70, 72, 78, 80, 0, 4.5],              # 4 tool racks; Hollow Miners; a chest
		["smithy_nook", 78, 74, 82, 78, 0, 3],             # 30 a tiny forge, a chest
		["gatehouse_tunnel", 58, 56, 62, 70, 0, 4.5],      # 5 the swinging anvil
		["great_anvil_hall", 48, 34, 72, 56, 0, 12],       # 6 the broken giant anvil in the middle; Hollow Miners, Slag Throwers on the anvil
		["gear_door", 46, 44, 48, 48, 0, 3.5],
		["gear_a", 44, 44, 46, 48, 0, 6],               # 7 the Gear Stair: 10 m up west in five steps
		["gear_b", 42, 44, 44, 48, 2, 6],
		["gear_c", 40, 44, 42, 48, 4, 6],
		["gear_d", 38, 44, 40, 48, 6, 6],
		["gear_e", 36, 44, 38, 48, 8, 6],
		["gear_landing", 32, 40, 36, 52, GEARS, 6],
		["gearworks", 20, 40, 32, 52, GEARS, 7],           # 8 broken giant gears; Bone Rots + Rune Callers
		["gear_walk", 24, 26, 26, 40, GEARS, 4.5],         #   one tile wide (F1081); push walls all along the west wall shove you into the trough
		["gear_trough", 26, 28, 28, 38, GEARS - 1, 5.5],   #   1 m deep, teeth of broken gears: hurts, never kills
		["belt_walk", 18, 14, 30, 26, GEARS, 6],           # 9 three spiked flails (F1082), spike pits round its edges
		["belt_pit_n", 18, 14, 30, 16, GEARS - 1, 7],     #   the spike pits: 1 m deep in the Belt Walk's floor, spikes bite
		["belt_pit_w", 18, 16, 20, 26, GEARS - 1, 7],     #   (never deadly); the doorways (south, east) stay clear
		["belt_pit_sw", 20, 24, 24, 26, GEARS - 1, 7],
		["belt_pit_se", 26, 24, 30, 26, GEARS - 1, 7],
		["belt_pit_e", 28, 20, 30, 24, GEARS - 1, 7],
		["loft_door", 30, 16, 32, 20, GEARS, 3.5],         #   a round door (boss room rule)
		["gearmasters_loft", 32, 10, 44, 22, GEARS, 7],    # 10 the Gearmaster: Gear Key
		["oil_door", 18, 44, 20, 48, GEARS, 3.5],
		["oil_store", 10, 42, 18, 50, GEARS, 4.5],         # 11 oil jars; Bone Rots; the cracked west wall
		["oil_vault", 6, 44, 10, 48, GEARS, 3],            # 12 the vault chest
		["under_door", 72, 44, 74, 48, 0, 3.5],
		["under_a", 74, 44, 76, 48, -2, 6],             # 13 the Undercroft Stair: 10 m down east
		["under_b", 76, 44, 78, 48, -4, 6],
		["under_c", 78, 44, 80, 48, -6, 6],
		["under_d", 80, 44, 82, 48, -8, 6],
		["under_e", 82, 44, 84, 48, UNDER, 6],
		["under_foot", 84, 40, 88, 52, UNDER, 6],
		["furnace_undercroft", 88, 36, 100, 52, UNDER, 7], # 14 cold furnaces; Drifting Shades; tipping braziers
		["rest_door", 92, 52, 96, 54, UNDER, 3.5],
		["rest_shrine", 90, 54, 98, 62, UNDER, 4.5],       # 18 the healing shrine
		["channel_door", 92, 34, 96, 36, UNDER, 3.5],
		["molten_hall", 86, 18, 102, 34, UNDER, 6],        # 15 the channel across the middle (beams + the plank bridge); Wrathful Shades on the far side
		["molten_channel", 86, 24, 102, 28, UNDER - 2.0, 2.5],  # falling in kills (2.5 tall: 0.5 m up into the hall, or a paper-thin skin of rock is left where they meet: Dec 4)
		["slag_door", 84, 18, 86, 22, UNDER, 3.5],
		["slag_cellar", 76, 14, 84, 24, UNDER, 4.5],       # 17 the tripwire crossbow; Bone Rots
		["slag_nook", 72, 16, 76, 20, UNDER, 3],           #   behind the hidden boulder: the chest on the spike holes
		["smelt_door", 102, 18, 104, 22, UNDER, 3.5],      #   a round door + the portcullis that drops behind you
		["smelters_hall", 104, 12, 120, 28, UNDER, 7],     # 16 the Smeltwarden + 2 Bearded Shades: Hammer Key
		["lock_gate", 58, 32, 62, 34, 0, 3.5],             #   the round gate with two locks (Gear Key + Hammer Key)
		["press_hall", 52, 18, 68, 32, 0, 8],              # 20 the great press across the middle (deadly when it comes down)
		["press_alcove", 68, 22, 72, 26, 0, 3],            # 23 the deep alcove: a chest at the back
		["prove_door", 50, 22, 52, 26, 0, 3.5],
		["proving_ground", 34, 16, 50, 32, 0, 7],          # 21 the big fight: a Forge Guard, Hollow Miners, Bone Rots, Slag Throwers
		["bridge_of_chains", 20, 22, 34, 26, 0, 6],        # 24 the bridge, pendulum blades
		["chain_chasm", 22, 20, 32, 28, UNDER, 16],        #   10 m down, open up to the bridge's ceiling (falling in kills); 10 m wide = no jumping it
		["bridge_end", 16, 20, 20, 28, 0, 5],
		["pattern_door", 16, 18, 20, 20, 0, 3.5],
		["pattern_room", 12, 6, 24, 18, 0, 5],             # 25 casting patterns; Rune Callers; a chest
		["ore_a", 16, 28, 20, 30, -2, 6],               # 22 the Ore Stair: 10 m down south (old rails, ceiling stones)
		["ore_b", 16, 30, 20, 32, -4, 6],
		["ore_c", 16, 32, 20, 34, -6, 6],
		["ore_d", 16, 34, 20, 36, -8, 6],
		["ore_e", 16, 36, 20, 38, UNDER, 6],
		["ore_foot", 14, 38, 22, 42, UNDER, 6],
		["antechamber", 10, 42, 26, 54, UNDER, 6],         # 26 Bone Rots in rows, 2 Drifting Shades
		["quiet_door", 8, 46, 10, 50, UNDER, 3.5],
		["quiet_forge", 0, 44, 8, 52, UNDER, 4.5],         # 27 the healing shrine before the last fight
		["master_door", 16, 54, 20, 56, UNDER, 3.5],       #   a round door (boss room rule)
		["masterwork_hall", 6, 56, 30, 78, UNDER, 10],     # 28 the Master of the Works; keep the middle clear
		["treasury_gate", 30, 70, 32, 74, UNDER, 3.5],     #   the portcullis: lifts when the Master falls
		["masterwork_treasury", 32, 68, 42, 78, UNDER, 4.5],  # 31 the recipe stand, the big chest
		["hoist_door", 36, 78, 40, 84, UNDER, 3.5],
		["hoist_walk", 36, 84, 48, 88, UNDER, 3.5],
		["hoist_shaft", 48, 84, 52, 88, UNDER, 13.5],      # 29 the hoist platform rises 10 m to hoist_top
	],
}

## Cinderhold Foundry (owner, Nov 30, F988): zone 1's grand finale, the Iron King's old foundry and throne hall, on
## three levels: the docks at 0, the crucible halls at CRUCIBLE = +10 over the great chasm, the King's halls at CROWN =
## +20. The front door is SEALED (an empty socket: the item that opens it comes from zone 1's progression; in the test
## world E opens it). The Crucible Captain holds the Foundry Key, the Watch Captain the Crown Key; both open the Throne
## Door. The treasury's portcullis lifts when the Iron King falls; the Ash Slide runs down from it to a ledge high in the
## Cinder Gate. Built by tools/dungeons/make_cinderhold.py (docs/design/zone1-dungeons/2026-11-30-cinderhold-decisions.md).
## `since = 28`: in every new world from layout 28 on (owner, Dec 7, F1177).
const CRUCIBLE := 10.0
const CROWN := 20.0
const CINDERHOLD := {
	id = "cinderhold",
	name = "Cinder Foundry",
	mouth = Vector2(60, 112),
	porch = Vector2(12, 8),  # F1292 (owner: a grand entrance): a 12 x 8 m hole through the rock for the foundry's front
	since = 28,
	mood = "tomb",
	torch_energy = 0.9,
	torch_range = 6.5,
	best = 160.0,
	chase_out = true,
	deadly = ["chasm", "casting_moulds"],
	no_raising = true,
	spaces = [
		["entry", 58, 104, 62, 112, 0, 3.5],               # the way in
		["cinder_gate", 52, 92, 68, 104, 0, 10],           # 1 the sealed round door (the socket); the soft heap under the ledge
		["exit_ledge", 68, 94, 72, 98, 6, 3.5],            # 28 the Ash Slide comes out here: jump down onto the soft heap
		["dock_door", 58, 90, 62, 92, 0, 3.5],
		["ore_dock", 50, 76, 70, 90, 0, 7],                # 2 dead ore carts; Bone Rots, 2 Guard statues
		["sort_door", 48, 80, 50, 84, 0, 3.5],
		["ore_sorters", 38, 78, 48, 88, 0, 5],             # 3 sorting tables; Hollow Miners
		["crib_door", 70, 84, 72, 88, 0, 3.5],
		["tool_crib", 72, 84, 78, 90, 0, 3],               # 4 a chest
		["cart_tunnel", 70, 76, 84, 80, 0, 4.5],           # 5 parked carts; Bone Rots
		["weigh_door", 76, 74, 80, 76, 0, 3.5],
		["weighmasters_room", 74, 66, 82, 74, 0, 4.5],     # 6 a chest; the loose stone (buried chest)
		["smelter_row", 84, 70, 100, 84, 0, 7],            # 7 smelters; tipping braziers; Slag Throwers + Bone Rots
		["slag_door", 100, 74, 102, 78, 0, 3.5],
		["slag_heap", 102, 72, 110, 82, 0, 5],             # 8 bear jaws in the slag; Hollow Miners
		["slag_nook", 110, 74, 114, 78, 0, 3],             #   behind the hidden boulder: a chest
		["ash_door", 94, 68, 98, 70, 0, 3.5],
		["ash_a", 94, 66, 98, 68, 0, 6],                   # 9 the Ash Stair: 10 m up north in five steps
		["ash_b", 94, 64, 98, 66, 2, 6],
		["ash_c", 94, 62, 98, 64, 4, 6],
		["ash_d", 94, 60, 98, 62, 6, 6],
		["ash_e", 94, 58, 98, 60, 8, 6],
		["ash_niche_w", 92, 62, 94, 64, 4.5, 3],           #   F1283: a niche each side halfway up: hide from the slag drums
		["ash_niche_e", 98, 62, 100, 64, 4.5, 3],
		["chasm_ledge", 76, 52, 100, 58, CRUCIBLE, 6],     # 10 open over the chasm (railing); 2 spear Guards
		["chasm", 30, 40, 90, 52, 2, 28],                  #   60 m long, 12 m wide (no jumping it); falling in kills (F1286: 8 m deep, was 20)
		["first_bridge", 78, 40, 82, 52, CRUCIBLE, 6],     # 11 the swinging crucible (step 2)
		["far_landing", 72, 30, 88, 40, CRUCIBLE, 6],      # 12 the hub; Bone Rots + a Guard
		["pattern_door", 78, 28, 82, 30, CRUCIBLE, 3.5],
		["pattern_store", 74, 18, 86, 28, CRUCIBLE, 5],    # 14 casting patterns; Rune Callers; a chest; the cracked east wall
		["pattern_vault", 86, 20, 90, 24, CRUCIBLE, 3],    # 15 the vault chest
		["west_door", 70, 32, 72, 36, CRUCIBLE, 3.5],
		["casting_floor", 50, 22, 70, 38, CRUCIBLE, 7],    # 17 the moulds, the iron walkway across; Slag Throwers
		["casting_moulds", 52, 24, 68, 36, CRUCIBLE - 2.0, 2.5],  # 2 m deep under the floor (the walkway across stays solid); falling in kills
		#   (2.5 tall: it reaches 0.5 m up into the Casting Floor. Two boxes that only touch leave a paper-thin skin of rock
		#   where they meet, and you stood on it over a broken lid: Dec 4)
		["rest_door", 58, 20, 62, 22, CRUCIBLE, 3.5],
		["rest_shrine", 56, 12, 64, 20, CRUCIBLE, 4.5],    # 13 the healing shrine
		["crucible_door", 48, 28, 50, 32, CRUCIBLE, 3.5],  #   a round door + the portcullis that drops behind you
		["crucible_hall", 32, 22, 48, 38, CRUCIBLE, 7],    # 16 the Crucible Captain + 2 Guards: Foundry Key
		["lift_door", 88, 32, 90, 36, CRUCIBLE, 3.5],
		["lift_gate", 90, 30, 98, 40, CRUCIBLE, 5],        # 18 the old lift gate; 2 Guards
		["lift_top", 98, 32, 102, 36, CROWN, 3.5],         #    (inside the shaft's top; listed first so it wins)
		["lift_shaft", 98, 32, 102, 36, CRUCIBLE, 13.5],   # 19 the lift rises 10 m to lift_top
		["upper_gantry", 82, 30, 98, 40, CROWN, 9],        # 21 railing on the chasm side; a walkway round the pit
		["gantry_pit", 88, 32, 96, 38, CROWN - 3.0, 3.5],  #    3 m down (owner, Dec 4): push walls shove you in, a ladder out.
		#   (3.5 tall: 0.5 m up into the gantry, no rock skin. Over the Lift Gate and the lift door (tops 15 and 13.5):
		#   2 m of rock under it; it keeps off the Far Landing (x < 88, top 16))
		["gantry_alcove", 78, 32, 82, 36, CROWN, 3],       # 20 the loose panel: a chest
		["bellows_door", 90, 28, 94, 30, CROWN, 3.5],
		["bellows_hall", 84, 14, 100, 28, CROWN, 7],       # 22 giant bellows; the spiked flail; Rune Callers + a Guard
		["coal_door", 100, 18, 102, 22, CROWN, 3.5],
		["coal_bunker", 102, 16, 110, 24, CROWN, 4.5],     # 23 the chest on spike holes
		["watch_door", 82, 18, 84, 22, CROWN, 3.5],        #   a round door (boss room rule)
		["captains_watch", 66, 12, 82, 28, CROWN, 7],      # 30 the Watch Captain + 2 Guards: Crown Key
		["chain_bridge", 84, 40, 88, 52, CROWN, 6],        # 24 the dropping section (step 2)
		["tapping_hall", 76, 52, 96, 68, CROWN, 7],        # 25 6 Guard statues in two rows + 2 Slag Throwers; tipping braziers
		["shrine_door", 96, 58, 98, 62, CROWN, 3.5],
		["ash_shrine", 98, 56, 106, 64, CROWN, 4.5],       # 26 the healing shrine before the King
		["throne_door", 82, 68, 86, 70, CROWN, 3.5],       #   the round door with two locks (Foundry Key + Crown Key)
		["throne_hall", 72, 70, 94, 92, CROWN, 12],        # 27 the Iron King; keep the middle clear
		["treasury_gate", 94, 80, 98, 84, CROWN, 3.5],     #   the portcullis: lifts when the King falls
		["foundry_treasury", 98, 76, 108, 90, CROWN, 4.5], # 29 the recipe stand, the big chest
		["slide_door", 98, 90, 102, 94, CROWN, 3.5],
		["slide_top", 98, 94, 102, 98, CROWN, 4],          # 28 the Ash Slide: 14 m down west in seven steps
		["slide_a", 96, 94, 98, 98, CROWN - 2.0, 6],
		["slide_b", 94, 94, 96, 98, CROWN - 4.0, 6],
		["slide_c", 92, 94, 94, 98, CROWN - 6.0, 6],
		["slide_d", 90, 94, 92, 98, CROWN - 8.0, 6],
		["slide_e", 88, 94, 90, 98, CROWN - 10.0, 6],
		["slide_f", 86, 94, 88, 98, CROWN - 12.0, 6],
		["slide_g", 84, 94, 86, 98, CROWN - 14.0, 6],
		["slide_run", 72, 94, 84, 98, 6, 4],               #    the slide's foot runs west to the ledge
	],
}

const MAPS := [MOSSGATE, LAMPWICK, PELL, MOSSPROP, HALD, BARROWS, BRASSGATE, SHIELDBEARERS, ORRIN, EMBERDEEP, HAMMERFALL, CINDERHOLD]


## One placed dungeon: where its mouth is in the world, which way it faces, and its boxes in world terms.
## entry_out = how far the way in runs on past the dungeon's face (through the cave wall, into the cave).
static func place(map: Dictionary, mouth_world: Vector3, turn: int, entry_out: float) -> Dictionary:
	var basis := Basis(Vector3.UP, turn * PI / 2.0)
	var mouth: Vector2 = map.mouth
	var boxes: Array = []  # [local min, local max] with the GAP and the entry's run-out added
	var lo := Vector3.ONE * 1e9
	var hi := -Vector3.ONE * 1e9
	for s in map.spaces:
		var mn := Vector3(float(s[1]) - GAP, float(s[5]), float(s[2]) - GAP)
		var mx := Vector3(float(s[3]) + GAP, float(s[5]) + float(s[6]), float(s[4]) + GAP)
		if s[0] == "entry":
			mx.z = mouth.y + FACE  # the corridor ends at the round door, in solid rock
		boxes.append([mn, mx])
		lo = lo.min(mn)
		hi = hi.max(mx)
	# The door hole: from just behind the door's frame out into the cave (always the last box).
	# (A map with a `porch` (Cinderhold, F1292) gets a big carved hole instead: its brick front stands in it.)
	var hole: Vector2 = map.get("porch", DOOR_HOLE)
	var hmn := Vector3(mouth.x - hole.x * 0.5, 0.0, mouth.y + FACE - 0.3)
	var hmx := Vector3(mouth.x + hole.x * 0.5, hole.y, mouth.y + entry_out)
	boxes.append([hmn, hmx])
	hi = hi.max(hmx)
	var rough_i := -1
	var pad := 0.0  # (a rough cave dimples out up to amp: its old dwarf stone shell goes out with it)
	if map.has("rough"):
		pad = float(map.rough.amp)
		for i in map.spaces.size():
			if map.spaces[i][0] == map.rough.space:
				rough_i = i
	lo -= Vector3.ONE * (SHELL + pad)
	hi += Vector3.ONE * (SHELL + pad)
	# The world box round it all (for quick "nowhere near" answers).
	var wlo := Vector3.ONE * 1e9
	var whi := -Vector3.ONE * 1e9
	for cx in [lo.x, hi.x]:
		for cy in [lo.y, hi.y]:
			for cz in [lo.z, hi.z]:
				var w := mouth_world + basis * (Vector3(cx, cy, cz) - Vector3(mouth.x, 0.0, mouth.y))
				wlo = wlo.min(w)
				whi = whi.max(w)
	return {map = map, id = String(map.id), mouth = mouth_world, turn = turn, basis = basis, inv = basis.inverse(),
		boxes = boxes, lo = lo, hi = hi, wlo = wlo, whi = whi, entry_out = entry_out, rough_i = rough_i}


## Where the round door stands, in the map's own z.
static func mouth_z(map: Dictionary) -> float:
	return (map.mouth as Vector2).y + FACE


## A spot in the world -> the dungeon's own metres.
static func to_local(d: Dictionary, p: Vector3) -> Vector3:
	var mouth: Vector2 = d.map.mouth
	return (d.inv as Basis) * (p - (d.mouth as Vector3)) + Vector3(mouth.x, 0.0, mouth.y)


## The dungeon's own metres -> the world.
static func to_world(d: Dictionary, local: Vector3) -> Vector3:
	var mouth: Vector2 = d.map.mouth
	return (d.mouth as Vector3) + (d.basis as Basis) * (local - Vector3(mouth.x, 0.0, mouth.y))


static func near_box(d: Dictionary, p: Vector3, margin: float) -> bool:
	var wlo: Vector3 = d.wlo
	var whi: Vector3 = d.whi
	return p.x > wlo.x - margin and p.x < whi.x + margin and p.y > wlo.y - margin and p.y < whi.y + margin \
		and p.z > wlo.z - margin and p.z < whi.z + margin


## How far inside the dungeon's air p is (positive = in a room, negative = in rock; like the Cave Maker's numbers).
## Far away: a big negative number.
static func sdf(d: Dictionary, p: Vector3) -> float:
	if not near_box(d, p, 0.0):
		return -1e9
	var q := to_local(d, p)
	var best := -1e9
	var ri: int = d.get("rough_i", -1)
	for i in d.boxes.size():
		var b: Array = d.boxes[i]
		best = maxf(best, _rough_in(q, b[0], b[1], d.map.rough) if i == ri else _box_in(q, b[0], b[1]))
	return best


## Is p on the dungeon's ground: in a room, in its walls, or within `margin` of them?
static func covers(d: Dictionary, p: Vector3, margin := 0.0) -> bool:
	return near_box(d, p, margin) and sdf(d, p) > -(SHELL + margin)


## The name of the space p is in ("" = none).
static func space_at(d: Dictionary, p: Vector3) -> String:
	if not near_box(d, p, 0.0):
		return ""
	var q := to_local(d, p)
	for i in d.boxes.size():
		if _box_in(q, d.boxes[i][0], d.boxes[i][1]) > 0.0:
			return String(d.map.spaces[i][0]) if i < d.map.spaces.size() else "entry"
	return ""


## The middle of a space's floor, in the world.
static func space_floor(d: Dictionary, space: String) -> Vector3:
	for s in d.map.spaces:
		if s[0] == space:
			return to_world(d, Vector3((float(s[1]) + float(s[3])) * 0.5, float(s[5]), (float(s[2]) + float(s[4])) * 0.5))
	return Vector3.INF


## A rough box (map.rough): like _box_in, but each wall and the roof moved in or out by rough_bump. Inside it is the
## distance to the nearest (moved) side; outside, how far past the furthest one (close enough for carving rock).
static func _rough_in(q: Vector3, mn: Vector3, mx: Vector3, r: Dictionary) -> float:
	var w := q.x - mn.x + rough_bump(r, 0, q.z, q.y, q)
	var e := mx.x - q.x + rough_bump(r, 1, q.z, q.y, q)
	var s := mx.z - q.z + rough_bump(r, 2, q.x, q.y, q)
	var c := mx.y - q.y + rough_bump(r, 3, q.x, q.z, q) * clampf((q.z - mn.z - 1.5) / 2.5, 0.0, 1.0)
	return minf(minf(minf(w, e), minf(s, q.z - mn.z)), minf(c, q.y - mn.y))


## How far wall `wall` (0 west, 1 east, 2 south, 3 the roof) is pushed out (+, a dimple) or in (-, a bulge) at its spot
## (a, b) along it: three waves of about 12, 8 and 4 m, up to amp. q (the map's metres) fades it out near built things
## (map.rough.keep). Same numbers on every computer (no dice): make_mossprop.py works it out the same way.
const ROUGH_PHASE := [[0.3, 2.1, 4.0], [1.7, 5.2, 0.9], [3.3, 0.6, 2.8], [5.0, 3.9, 1.4]]
static func rough_bump(r: Dictionary, wall: int, a: float, b: float, q: Vector3) -> float:
	var ph: Array = ROUGH_PHASE[wall]
	var v := (0.55 * sin(0.52 * a + 0.31 * b + float(ph[0])) + 0.30 * sin(0.23 * a - 0.83 * b + float(ph[1])) \
		+ 0.15 * sin(1.37 * a + 1.1 * b + float(ph[2]))) * float(r.amp)
	for k: Array in r.keep:
		if int(k[0]) == 1 and v >= 0.0:
			continue
		var out := Vector3(maxf(maxf(float(k[1]) - q.x, q.x - float(k[4])), 0.0),
			maxf(maxf(float(k[2]) - q.y, q.y - float(k[5])), 0.0), maxf(maxf(float(k[3]) - q.z, q.z - float(k[6])), 0.0))
		v *= clampf(out.length() / 1.5, 0.0, 1.0)
	return v


## Positive inside the box (how far to its nearest side), negative outside.
static func _box_in(q: Vector3, mn: Vector3, mx: Vector3) -> float:
	var c := (mn + mx) * 0.5
	var h := (mx - mn) * 0.5
	var e := Vector3(absf(q.x - c.x) - h.x, absf(q.y - c.y) - h.y, absf(q.z - c.z) - h.z)
	var outside := Vector3(maxf(e.x, 0.0), maxf(e.y, 0.0), maxf(e.z, 0.0)).length()
	var inside := minf(maxf(e.x, maxf(e.y, e.z)), 0.0)
	return -(outside + inside)


## Where a dungeon goes (the Cave Maker asks once, while making the world). Looks out of Mossy caverns 80-260 m from
## where you arrive (best near 150 m) for a cave wall with solid rock behind it, big enough for the whole map, kept
## away from built things, the start and the zone's border. Straight lines only (the 2 m grid): the dungeon faces
## one of the 4 ways. Returns place(...) or {} when nothing fits.
static func find_spot(maker: CaveMaker, map: Dictionary) -> Dictionary:
	var c0 := maker.cavern_spawn
	var tries: Array = []
	if maker.made_layout >= 20:
		tries = _tries_v20(maker, map)
	for i in (0 if maker.made_layout >= 20 else maker.rooms.size()):
		var rm: Dictionary = maker.rooms[i]
		if rm.get("biome", "mossy") != "mossy":
			continue
		var d := Vector2(rm.center.x - c0.x, rm.center.z - c0.z).length()
		if d < 80.0 or d > 260.0:
			continue
		for turn in 4:
			for side in [0.0, -10.0, 10.0]:
				tries.append([absf(d - float(map.get("best", 150.0))) + absf(side) * 0.3 + turn * 0.01, i, turn, side])
	tries.sort_custom(func(a, b): return a[0] < b[0])
	for t in tries:
		for back in ([0.0, 2.0, 4.0, 6.0, 8.0] if maker.made_layout >= 20 else [0.0, 2.0, 4.0]):  # (a slanted cave wall: set it deeper into the rock, see _try; layout 20's smaller caves curve more)
			_side_open = false
			var spot := _try(maker, map, maker.rooms[t[1]], int(t[2]), float(t[3]), back)
			if not spot.is_empty() and _clear_of_dungeons(maker, spot) and _clear_of_keeps(maker, spot, int(t[1])):
				spot.room = int(t[1])
				return spot
			if not _side_open and (maker.made_layout < 20 or why_not != "rock"):
				break  # (layout 20: rock broken into further in may be clear a little deeper too)
	return {}


## Layout 20 (owner, Nov 28, F969): Mossgate Hold (the first, the tutorial) in the first cavern's wall; every other
## dungeon in its own cave (the Cave Maker marks the cave `slot` = its place in MAPS), else in another dungeon cave
## no dungeon has yet. Earlier tries first.
static func _tries_v20(maker: CaveMaker, map: Dictionary) -> Array:
	var k := MAPS.find(map)
	var used := {}
	for o in maker.dungeons:
		used[int(o.get("room", -1))] = true
	var order: Array = []
	if k == 0:
		order.append(0)
	else:
		for i in maker.rooms.size():
			if maker.rooms[i].get("place", "") == "dungeon" and int(maker.rooms[i].get("slot", -1)) == k:
				order.append(i)
		for i in maker.rooms.size():  # (never a cave whose rock is kept for another built dungeon)
			if maker.rooms[i].get("place", "") == "dungeon" and i not in order and not used.has(i) \
					and not maker.rooms[i].has("dturn"):
				order.append(i)
	var tries: Array = []
	for n in order.size():
		var planned := int(maker.rooms[order[n]].get("dturn", -1)) if n == 0 else -1  # (its rock was kept that way)
		for turn in 4:
			for side in ([0.0, -5.0, 5.0, -10.0, 10.0, -15.0, 15.0, -20.0, 20.0] if turn == planned else [0.0, -10.0, 10.0]):
				tries.append([n * 100.0 + absf(side) * 0.3 + turn * 0.01 + (0.0 if turn == planned else 1.0), order[n], turn, side])
	return tries


## Layout 20: a dungeon in room ri stays out of the rock kept for every other built dungeon (Cave Maker dungeon_keep).
static func _clear_of_keeps(maker: CaveMaker, d: Dictionary, ri: int) -> bool:
	for o in maker.dungeon_keep:
		if int(o.room) == ri:
			continue
		var lo: Vector3 = o.lo
		var hi: Vector3 = o.hi
		if d.wlo.x < hi.x and d.whi.x > lo.x and d.wlo.y < hi.y and d.whi.y > lo.y and d.wlo.z < hi.z and d.whi.z > lo.z:
			return false
	return true


## Layout 20: the cave wall is rock for 6 m on (not a stone column or a lump on the cave's floor).
static func _solid_run(maker: CaveMaker, p: Vector3, out: Vector3) -> bool:
	for j in range(2, 7, 2):
		if maker._smooth_at(p - out * float(j)) >= 0.0:
			return false
	return true


## Is a new dungeon's ground (rooms and their stone) well clear of every dungeon placed before it (Lampwick and
## Mossgate never share rock)?
static func _clear_of_dungeons(maker: CaveMaker, d: Dictionary) -> bool:
	var gap := Vector3.ONE * (SHELL + 4.0)
	for o in maker.dungeons:
		var lo: Vector3 = o.wlo - gap
		var hi: Vector3 = o.whi + gap
		var dlo: Vector3 = d.wlo
		var dhi: Vector3 = d.whi
		if dlo.x < hi.x and dhi.x > lo.x and dlo.y < hi.y and dhi.y > lo.y and dlo.z < hi.z and dhi.z > lo.z:
			return false
	return true


static var _side_open := false  ## the last _try failed only because the cave is open beside the door
static var why_not := ""  ## why the last _try failed (for tests and checks)


static func _no(why: String) -> Dictionary:
	why_not = why
	return {}


## `back`: metres further into the rock than usual (when the cave wall runs at a slant to the dungeon).
static func _try(maker: CaveMaker, map: Dictionary, rm: Dictionary, turn: int, side: float, back := 0.0) -> Dictionary:
	var basis := Basis(Vector3.UP, turn * PI / 2.0)
	var out := basis * Vector3(0, 0, 1)  # from the dungeon toward the cave
	var across := basis * Vector3(1, 0, 0)
	var c: Vector3 = rm.center
	var fl := Vector3.INF
	var start := Vector3.INF
	# (layout 20: a lump or column in the cave's middle: start a few metres nearer or further from the wall)
	for shift in ([0.0, 4.0, -4.0, 8.0, -8.0] if maker.made_layout >= 20 else [0.0]):
		var at: Vector3 = c + across * side + out * float(shift)
		fl = maker.find_floor(at.x, at.z, c.y) if maker.made_layout >= 20 else maker.find_floor(c.x, c.z, c.y)
		if fl != Vector3.INF and maker._smooth_at(Vector3(at.x, fl.y + 1.5, at.z)) >= 1.0:
			start = Vector3(at.x, fl.y + 1.5, at.z)
			break
	if start == Vector3.INF:
		return _no("no floor")
	# Walk from the room's middle into the rock (away from `out`) until the wall.
	var wall := Vector3.INF
	for k in 70:
		var p := start - out * float(k)
		if maker._smooth_at(p) < 0.0 and (maker.made_layout < 20 or _solid_run(maker, p, out)):
			wall = p
			break
	if wall == Vector3.INF:
		return _no("no wall")
	# The cave floor just in front of the wall: the dungeon's floor is level with it.
	var front := wall + out * 2.5
	var ffl := maker.find_floor(front.x, front.z, front.y + 1.0)
	if ffl == Vector3.INF or absf(ffl.y - fl.y) > 3.0:
		return _no("front floor")
	# The round door 1-3 m inside the rock (the wall is found to 1 m, the mouth then snaps to the 2 m grid).
	var mouth := wall - out * (FACE + 2.0 + back)
	mouth = Vector3(roundf(mouth.x / 2.0) * 2.0, roundf(ffl.y), roundf(mouth.z / 2.0) * 2.0)  # on the 2 m grid
	var entry_out := FACE + 2.0 + back + 3.0  # through the wall and about 3 m into the cave
	var d := {}
	# Its end must come out in the cave's air, and its start must be in rock.
	# (layout 20's smaller caves have bumpy floors: air there and 2 m on is enough; over a bump the way in
	# reaches up to 6 m further into the cave, cutting through the bump)
	var tip_ok := false
	for more in ([0.0, 3.0, 6.0] if maker.made_layout >= 20 else [0.0]):
		d = place(map, mouth, turn, entry_out + more)
		var tip := to_world(d, Vector3(map.mouth.x, 1.5, map.mouth.y + entry_out + more - 0.5))
		if maker.made_layout >= 20:
			tip_ok = maker._smooth_at(tip) > 0.0 and maker._smooth_at(tip + out * 2.0) > 0.0
		else:
			tip_ok = maker._smooth_at(tip) >= 0.5
		if tip_ok:
			entry_out += more
			break
	if not tip_ok:
		return _no("tip in rock")
	# No small sealed room (a geode) or place may sit in its walls: they are smaller than the 3 m check below.
	for other in maker.rooms:
		var rr: Vector3 = other.radii
		if other != rm and covers(d, other.center, maxf(rr.x, maxf(rr.y, rr.z)) + 1.0):
			return _no("covers room")
	for p in maker.pois:
		if covers(d, p.pos, 2.0):
			return _no("covers place")
	# The cave floor in front of the door stays open: no stone column or rock bridge in the way (owner, Nov 19: a
	# column stood right in front of the door). Checked 0-12 m out from where the way in comes out, 4 m to each side.
	for k in range(0, 13, 2):
		for s in [-4.0, 0.0, 4.0]:
			var q := to_world(d, Vector3(map.mouth.x + s, 1.0, map.mouth.y + entry_out + float(k)))
			if maker._in_column(q, 1.0) or maker.on_bridge(q, 1.0):
				return _no("column in front")
			for p in maker.pois:  # (a row of old columns reaches 7.6 m from its middle)
				if Vector2(q.x - p.pos.x, q.z - p.pos.z).length() < 10.0 and absf(q.y - p.pos.y) < 8.0:
					return _no("place in front")
	# The way in stays in rock up to its door (no cave air beside it: you'd see in round the door's frame).
	var e: Array = map.spaces[0]
	var ez := mouth_z(map) - 6.0
	while ez <= mouth_z(map) - 0.5:
		for ex in [float(e[1]) - GAP - 0.3, float(e[3]) + GAP + 0.3]:
			for ey in [0.5, 2.5]:
				if maker._smooth_at(to_world(d, Vector3(ex, ey, ez))) > 0.0:
					_side_open = true
					return _no("side open")
		ez += 1.0
	# Layout 28 (F1177): right beside the frame too, with a little to spare (a tunnel passing 2-3 m away, blended with
	# the cave's wall, left the rock beside Pell's Dig's frame 5 cm short: test_door_frames_cover_their_holes).
	if maker.made_layout >= CaveMaker.ALL_DUNGEONS:
		for q in [Vector3(map.mouth.x - 2.6, 1.0, mouth_z(map) - 0.5), Vector3(map.mouth.x + 2.6, 1.0, mouth_z(map) - 0.5),
				Vector3(map.mouth.x - 2.6, 2.0, mouth_z(map) - 1.0), Vector3(map.mouth.x + 2.6, 2.0, mouth_z(map) - 1.0)]:
			if maker._smooth_at(to_world(d, q)) > -0.4:
				_side_open = true
				return _no("side open")
	# d.wlo/whi already include SHELL. Samples add 1 m plus 0.01 tolerance.
	var pad := Vector3.ONE * 1.1
	var near := maker.nearby_reservations(d.wlo - pad, d.whi + pad, 4.0)
	# Every room (and its stone round it) in solid rock, inside Mossy, off built ground and away from the start.
	for i in map.spaces.size():
		var s: Array = map.spaces[i]
		if s[0] == "entry":
			continue
		var mn: Vector3 = d.boxes[i][0] - Vector3.ONE * (SHELL + 1.0)
		var mx: Vector3 = d.boxes[i][1] + Vector3.ONE * (SHELL + 1.0)
		var x := mn.x
		while x <= mx.x + 0.01:
			var z := mn.z
			while z <= mx.z + 0.01:
				var y := mn.y
				while y <= mx.y + 0.01:
					var w := to_world(d, Vector3(x, y, z))
					if maker._smooth_at(w) > -0.5 or CaveMaker.biome_at(w) != "mossy" or maker._region_dist(w) < 4.0 \
							or maker.reserved_in(w, 4.0, near[0], near[1], near[2]) or maker._near_start(w):
						return _no("rock")
					y += 3.0
				z += 3.0
			x += 3.0
	return d
