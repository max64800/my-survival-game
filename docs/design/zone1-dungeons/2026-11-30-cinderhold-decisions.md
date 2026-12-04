# Cinderhold Foundry (dungeon #12, the grand finale): decisions

Owner, Nov 30, 2026 (PC, F988). The old room list is in `12-cinderhold-foundry.md` (Nov 20 draft); this file overrides
it where they differ. Lessons from #1-#11: read the "Lessons" part of `2026-11-24-hald-decisions.md` first (they all
still hold), and copy `tools/dungeons/make_hammerfall.py` (the newest make script: 3 levels, stairs of 5 steps, a
chasm, two-lock gate, treasury portcullis). #9-#12 are all brick (`00-missing-and-build-order.md`, "Materials of the last four").
Owner's words (Nov 30): "grand finale, big dungeon, can't open it unless you find something to open it, will figure out later".

| Decision | Choice | Why |
|---|---|---|
| Final boss | **The Iron King** (F981: moves done and OK'd, `src/combat/iron_king.gd`, brain `iron_king_brain.gd`, design `combat-and-monsters.md` 8.2). Cinderhold is his **throne hall**: the foundry where his army was cast. This is F741's lair: the zone 1 main boss now waits at the end of the last dungeon, and his drop (the Keeper's Heartstone → Keeper's Pickaxe → border rock to zone 2, `zone1-progression.md` steps 6-7) comes from here. The old draft's Cinder Warden is gone | owner |
| Look | **Still burning, royal** (owner): the only foundry in zone 1 that still works. Proud, mostly whole brick (`ruin_wall_worn` about 1 in 8, no collapsed tops, no fallen ceilings, a little soot near the fires). Molten metal glowing orange in moulds and channels, fires lit in braziers, the King's faded-red banners (his cloak's colour) on the big walls, King's Guard statues in wall niches. Green ghost glow only in the throne hall and from the guards. Unlike #10 (sooty, cold) and #11 (wrecked) | owner |
| Monsters | **King's Guards + skeletons** (owner). The King's Guards (`kings_guard_1`..`_4`, F985: statues that creak awake when you come close, Copper Scrap drop) are the main army: about 18 of them, many more than #10 and #11. Around them: Bone Rots (`tunnel_rat`), Hollow Miners (`lost_miner`), Slag Throwers (`slag_thrower`), Rune Callers (`rune_caller`). No ghosts except the King | owner |
| Shape | **Climb the chasm up** (owner, the old draft's idea): one giant chasm (60 m long, 12 m wide, its floor 10 m below the door, open 40 m high). You climb through 3 levels on both sides of it and cross it twice on brick bridges, the Iron King on top. From every bridge you see how far you've come | owner |
| The front lock | **The front door is sealed** (owner): a huge round brick door with an **empty socket** in the middle. Without the item: "Something is missing here." (no way round it, no digging: the dungeon sits in old dwarf stone). Once opened in a world, it stays open for everyone. **Opened by the King's Seal** (owner, Dec 3, F1130): any 3 seal pieces from stone or brick dungeon bosses join into it (`zone1-quest.md` "The king's pages"). Code spot: `DungeonKeys.SEALS` (`kings_seal`); in its test world a dev switch opens it | owner |
| Mini bosses | **Two King's Captains** (owner): two big King's Guards (about 1.3x), one on each wing of the crucible halls. **The Crucible Captain** (`kings_captain_1`, shield + mace) in the Crucible Hall, a portcullis drops behind you: holds the **Foundry Key** (`key_foundry`, already in `DungeonKeys`, its boss name changes from "The Cinder Warden"). **The Watch Captain** (`kings_captain_2`, great axe) in the Captain's Watch up on the gantries: holds the **Crown Key** (`key_crown`, new). Their own special moves: asked at build step 4 | owner |
| The throne door | **Two keys, two locks**, like #11's `lock_gate`: the round throne door has a Foundry lock and a Crown lock, each key opens its own lock and it stays open. The two captains sit on two branches from the Far Landing, so in co-op two friends can split up; alone you clear both | owner (two captains) |
| Star traps | **The old plan's three deadly ones** (owner): **swinging crucible** on the First Bridge (knocks you off into the chasm; time it or shoot its chain; shared with Emberdeep step 2), **molten moulds** on the Casting Floor (iron lids, the cracked ones glow and break under you; stay on the iron walkway), **dropping chain bridge** (a section drops when you step on its cracked plate; bait it, step back, wait for it to rise, run). All three are deadly | owner |
| Smaller traps | push wall off the Upper Gantry's raised walkway (3 m down to the hall floor: hurts, never kills; the gantry's chasm side has a railing), tipping braziers (Smelter Row, Tapping Hall), collapsing brick stairs (Ash Stair: one half folds into a slide back down, hurts), bear jaws (Slag Heap), spiked flail (Bellows Hall), portcullis ambush (Crucible Hall), trapped chest (Coal Bunker), loose floor stone + buried chest (Weighmaster's Room), cracked wall (Pattern Store → Pattern Vault), hidden boulder + chest (Slag Heap nook), loose panel + chest (Gantry Alcove). No ore carts (junk only, as in #11) | old plan |
| Way out | **The Ash Slide** (owner): from the Treasury a brick slide runs 26 m west and 14 m down to a high ledge in the Cinder Gate's east wall; jump down onto the soft heap and you're at the door. Reuse Orrin's Pilgrims' Slide and the Barrows/Orrin exit ledge + soft heap | owner |
| Treasury | A **portcullis** (`treasury_gate`) that starts down and lifts when the Iron King falls (#11's "starts shut" flag), so the loot can't be grabbed by running past him | Claude (as #11) |
| Levels | **0 (ore docks), +10 (crucible halls), +20 (top gantries + the throne hall)**, 10 m apart like #10 and #11: a room up to 7 m tall can sit under another with 3 m of rock. The chasm floor is at -10. The Throne Hall (12 m tall) has nothing above it. Stairs are 5 steps of 2 m; the old lift gate is a lift (Emberdeep's `_build_lift`) that rises 10 m | Claude |
| Recipe | **Two-handed Bronze Axe** (`axe_2h_bronze`, DungeonList) on the recipe stand: `scroll_cinderhold`. (The draft's copper weapon list is older; DungeonList wins) | DungeonList |
| 3D page | None: build in the game, then "go test it" | memory: artifact-before-building |
| Real worlds | `since = 99`: only its test world has it until the owner says it's done. It spreads about 84 x 100 m, goes **32 m UP** and 10 m down from its door (much taller than any other). The world-placing step must find or keep a big enough rock block; if it doesn't fit, **ask the owner before growing the zone** (memory: 12 dungeons, the 12th is the boss one) | Claude |

## The way through
The sealed **Cinder Gate** (the socket; the exit ledge high in its east wall, the soft heap below) -> the **Ore Dock**
(Ore Sorters west, Tool Crib south-east) -> the Cart Tunnel east (the Weighmaster's Room north of it) -> **Smelter
Row** (tipping braziers; the Slag Heap east, its hidden nook) -> up the **Ash Stair** (+10, collapsing half) -> the
**Chasm Ledge**, the first view of the chasm -> the **First Bridge** north over the chasm (swinging crucible) -> the
**Far Landing**, the hub (the Pattern Store north, the Pattern Vault behind its cracked wall), with two ways on:
- **West: the Casting Floor** (molten moulds, the iron walkway; the Rest Shrine north) -> the **Crucible Hall**
  (portcullis ambush): the Crucible Captain, **Foundry Key**. A dead end: back to the hub.
- **East: the Lift Gate** -> up the lift (+20) -> the **Upper Gantry** (push wall; the Gantry Alcove west) -> the
  **Bellows Hall** north (spiked flail; the Coal Bunker east) -> the **Captain's Watch** west: the Watch Captain,
  **Crown Key**. Back to the gantry.
- From the Upper Gantry the **Chain Bridge** runs south over the chasm (+20, the dropping section) -> the **Tapping
  Hall** (the King's honour guard in two rows of statues; tipping braziers; the Ash Shrine east) -> the two-lock
  **Throne Door** -> the **Throne Hall** (the Iron King) -> the Foundry Treasury behind its portcullis -> the Ash
  Slide down to the Cinder Gate.

## The map (2 m grid, map metres; DOCKS = 0, CRUCIBLE = +10, CROWN = +20)
Paste into `src/world/dungeon_map.gd` as `const CRUCIBLE := 10.0`, `const CROWN := 20.0`, `const CINDERHOLD := {...}`
(id `cinderhold`, mouth `Vector2(60, 112)`, since 99, `deadly = ["chasm", "casting_moulds"]`). North = smaller z.
Each line: `[name, x1, z1, x2, z2, floor, height]`.
```
["entry", 58, 104, 62, 112, 0, 3.5],               # the way in
["cinder_gate", 52, 92, 68, 104, 0, 10],           # 1 the sealed round door (the socket) in its south wall; the soft heap under the ledge
["exit_ledge", 68, 94, 72, 100, 6, 3.5],           # 28 the Ash Slide comes out here: jump down onto the soft heap
["dock_door", 58, 90, 62, 92, 0, 3.5],
["ore_dock", 50, 76, 70, 90, 0, 7],                # 2 dead ore carts on rails (junk); Bone Rots, 2 Guard statues
["sort_door", 48, 80, 50, 84, 0, 3.5],
["ore_sorters", 38, 78, 48, 88, 0, 5],             # 3 sorting tables; Hollow Miners
["crib_door", 70, 84, 72, 88, 0, 3.5],
["tool_crib", 72, 84, 78, 90, 0, 3],               # 4 a chest
["cart_tunnel", 70, 76, 84, 80, 0, 4.5],           # 5 parked carts; Bone Rots hide behind them
["weigh_door", 76, 74, 80, 76, 0, 3.5],
["weighmasters_room", 74, 66, 82, 74, 0, 4.5],     # 6 a chest; the loose stone (buried chest)
["smelter_row", 84, 70, 100, 84, 0, 7],            # 7 lit smelters; tipping braziers; Slag Throwers + Bone Rots
["slag_door", 100, 74, 102, 78, 0, 3.5],
["slag_heap", 102, 72, 110, 82, 0, 5],             # 8 bear jaws in the slag; Hollow Miners
["slag_nook", 110, 75, 114, 79, 0, 3],             #   behind the hidden boulder: a chest
["ash_door", 94, 68, 98, 70, 0, 3.5],
["ash_a" .. "ash_e"]: x 94-98 (4 wide, double), z 66-68 .. 58-60 (2 m each, going north), floors 2, 4, 6, 8, CRUCIBLE, height 6   # 9 the Ash Stair (collapsing half)
["chasm_ledge", 76, 52, 100, 58, CRUCIBLE, 6],     # 10 open over the chasm (railing); 2 spear Guards
["chasm", 30, 40, 90, 52, -10, 40],                #   the chasm: 60 m long, 12 m wide (no jumping it), falling in kills
["first_bridge", 78, 40, 82, 52, CRUCIBLE, 6],     # 11 the swinging crucible
["far_landing", 72, 30, 88, 40, CRUCIBLE, 6],      # 12 the hub; Bone Rots + a Guard
["pattern_door", 78, 28, 82, 30, CRUCIBLE, 3.5],
["pattern_store", 74, 18, 86, 28, CRUCIBLE, 5],    # 14 casting patterns; Rune Callers; a chest; the cracked east wall
["pattern_vault", 86, 21, 90, 25, CRUCIBLE, 3],    # 15 the vault chest
["west_door", 70, 33, 72, 37, CRUCIBLE, 3.5],
["casting_floor", 50, 22, 70, 38, CRUCIBLE, 7],    # 17 moulds under iron lids, the iron walkway across; Slag Throwers on the far side
["casting_moulds", 52, 24, 68, 36, CRUCIBLE - 2.0, 2.5],  #   under the lids (the make script leaves the 2 m walkway solid); falling in kills; 0.5 m into the room above (two boxes that only touch leave a skin of rock)
["rest_door", 58, 20, 62, 22, CRUCIBLE, 3.5],
["rest_shrine", 56, 12, 64, 20, CRUCIBLE, 4.5],    # 13 the healing shrine
["crucible_door", 48, 28, 50, 32, CRUCIBLE, 3.5],  #   a round door + the portcullis that drops behind you
["crucible_hall", 32, 22, 48, 38, CRUCIBLE, 7],    # 16 the Crucible Captain + 2 Guards: Foundry Key
["lift_door", 88, 33, 90, 37, CRUCIBLE, 3.5],
["lift_gate", 90, 30, 98, 40, CRUCIBLE, 5],        # 18 the old lift gate; 2 Guards
["lift_shaft", 98, 33, 102, 37, CRUCIBLE, 13.5],   # 19 the lift rises 10 m to the Upper Gantry
["upper_gantry", 82, 30, 98, 40, CROWN, 9],        # 21 a raised walkway 3 m up along the east wall (push wall); railing on the chasm side
["gantry_alcove", 78, 32, 82, 36, CROWN, 3],       # 20 the loose panel: a chest
["bellows_door", 90, 28, 94, 30, CROWN, 3.5],
["bellows_hall", 84, 14, 100, 28, CROWN, 7],       # 22 giant bellows; the spiked flail; Rune Callers + a Guard
["coal_door", 100, 18, 102, 22, CROWN, 3.5],
["coal_bunker", 102, 16, 110, 24, CROWN, 4.5],     # 23 the chest on spike holes
["watch_door", 82, 18, 84, 22, CROWN, 3.5],        #   a round door (boss room rule)
["captains_watch", 66, 12, 82, 28, CROWN, 7],      # 30 the Watch Captain + 2 Guards: Crown Key
["chain_bridge", 84, 40, 88, 52, CROWN, 6],        # 24 the dropping section (cracked plate)
["tapping_hall", 76, 52, 96, 68, CROWN, 7],        # 25 tapping spouts; 6 Guard statues in two rows + 2 Slag Throwers; tipping braziers
["shrine_door", 96, 58, 98, 62, CROWN, 3.5],
["ash_shrine", 98, 56, 106, 64, CROWN, 4.5],       # 26 the healing shrine before the King
["throne_door", 82, 68, 86, 70, CROWN, 3.5],       #   the round door with two locks (Foundry Key + Crown Key)
["throne_hall", 72, 70, 94, 92, CROWN, 12],        # 27 the Iron King; his throne at the north end; keep the middle clear (Shield Charge runs 8 m)
["treasury_gate", 94, 80, 98, 84, CROWN, 3.5],     #   the portcullis: lifts when the King falls
["foundry_treasury", 98, 76, 108, 90, CROWN, 4.5], # 29 the recipe stand, the big chest
["slide_door", 98, 90, 102, 94, CROWN, 3.5],
["slide_1" .. "slide_13"]: x 98-100 .. 74-76 (2 m each, going west), z 94-98, floors 19 .. 7 (1 m down each), height 4   # 28 the Ash Slide
```
Checked with a small script (68 spaces): no two spaces on the same level overlap, and every room over or under another
has at least 3 m of rock between (except the chasm, the two bridges, the moulds and the lift shaft, which open into
their rooms). The make script must still check the sides: the Casting Floor ends 2 m from the chasm, the slide runs
2 m beside the Throne Hall's south wall, and the Upper Gantry's south edge is open over the chasm (railing, except
where the Chain Bridge starts).

## Creatures (room: who)
ore_dock: 3 Bone Rots + 2 King's Guards · ore_sorters: 3 Hollow Miners · cart_tunnel: 2 Bone Rots · smelter_row: 2 Slag
Throwers + 2 Bone Rots · slag_heap: 2 Hollow Miners · chasm_ledge: 2 King's Guards (spear) · far_landing: 3 Bone Rots +
1 King's Guard · casting_floor: 2 Slag Throwers · pattern_store: 2 Rune Callers · crucible_hall: the Crucible Captain +
2 King's Guards · lift_gate: 2 King's Guards · upper_gantry: 2 Hollow Miners · bellows_hall: 2 Rune Callers + 1 King's
Guard · captains_watch: the Watch Captain + 2 King's Guards · tapping_hall: 6 King's Guards (statues in two rows) + 2
Slag Throwers · throne_hall: the Iron King alone. (18 King's Guards, mixed types 1-4.)

## Loot
As the Nov 20 draft: side chests (Rusty Scrap, gold, Bandages or Metal Bolts, sometimes cooked food), hidden chests
(gold, Copper Ingots, sometimes a rune or a gem), the captains drop their keys + gold, the Treasury: recipe stand
(`scroll_cinderhold`) + big chest (gold, sometimes an Old Blueprint, sometimes a gem). The Iron King drops the
**Keeper's Heartstone** (`zone1-progression.md` step 7). Everything refills 1 hour of play after it was taken (DungeonLoot).

## Build steps (each playable before the next)
1. **Rooms, the chasm, the Ash Stair, the lift, the Ash Slide way out, Guards + skeletons, reused traps, the sealed
   front door (dev switch in the test world), the two-lock throne door, the treasury portcullis, the recipe stand.**
   New `tools/dungeons/make_cinderhold.py` copied from `make_hammerfall.py`; tests `tests/test_cinderhold.gd` copied
   from `test_hammerfall.gd` (test world, plan, brick look, creatures in their rooms, the front door stays shut without
   the item, the throne door needs BOTH keys, reused traps fire, walk every stair, the lift, the slide lands on the
   ledge, only the chasm and the moulds kill). Stand-ins: the captains are big King's Guards with their normal moves;
   the Iron King with the F981 moves as far as his fight brain is done; the three star traps are plain deadly places.
   In the dev menu as **"Dungeon 12"**.
2. **The three star traps**: swinging crucible (reused from Emberdeep step 2 if built, else built here), molten moulds
   (iron lids, cracked ones glow and break), dropping chain bridge section (cracked plate, drops, rises again). Bolts
   cut every chain.
   **Done Dec 3:** 3 crucibles on a girder over the First Bridge; 40 lids (22 cracked, molten metal under them);
   the Chain Bridge's middle 4 m (MineTraps kind `drop_deck`: drop 0.6 s after the plate, hang 2.5 s, rise 3 s,
   rest 3 s; a bolt or hit baits it). Models: `tools/asset_forge/builds/dungeon_cinderhold_traps.py`. The push wall
   and the falling Ash Stair half (row 19) are not built yet.
   **Owner's choices for them (Dec 4):** (a) **Push wall: add a 3 m drop.** The gantry was built as one flat room, so
   sink part of it 3 m into a lower floor beside a walkway along the east wall; the push wall (reuse MineTraps kind
   `push`, `trap_push_wall_brick.glb`) shoves you down: hurts, never kills; a short stair back up. Watch the rock
   between it and the crucible-level rooms below (far_landing x 72-88 tops out at 16 m). (b) **Ash Stair: one half
   folds into a slide.** Halfway up, the steps of one half (2 m wide) fold flat with a crunch and you slide back to the
   bottom (a little damage); the other half is safe; the steps fold back up after a few seconds. Needs its own model
   (hand-built, workbench style) and a new MineTraps kind.
   **Done Dec 4:** (a) the Gantry Pit (space `gantry_pit`, x 88-96, z 32-38, floor at crown - 3 m) with a ladder on its
   west wall instead of a stair; 4 push walls on its edges (north, east, south). (b) MineTraps kind `ash_fold`
   (`trap_ash_fold.glb`: 20 hinged iron treads on the east half, x 96-98): the middle of the stair sets it off, the
   treads fold flat in 0.2 s, you take 6 damage and slide down (`Dwarf.slide_down` ramp mode), up again after 4 s.
3. **The Iron King as the real boss** in the Throne Hall (F981: phases, hits, fire rings, fade-and-rush, co-op health),
   his throne, the Heartstone drop, and the treasury portcullis lifting when he falls.
   **Done Dec 4 (owner's choices):** he sits on his iron throne (`dungeon/iron_throne.glb`, tools/asset_forge/builds/
   iron_throne.py: spiky iron back like his crown, red cushion, 3 brick steps, 2 braziers) like a statue; within 12 m
   he creaks awake, the braziers flare green, he stands and walks down the steps (IronKingRig), then fights with his
   own brain (IronKingBrain via Monster._king_think / MonsterManager.king_order: his weapon's real hit box hurts,
   phase-3 fire rings burn, moves landing outside the hall come back on the other side of you). +60% health per
   extra player and as much harder to stun. Beaten: he staggers and breaks into ghost dots; the Keeper's Heartstone
   falls on the floor (Anvil: Copper Pickaxe + Heartstone = Keeper's Pickaxe); the portcullis lifts. Checks:
   tests/test_iron_king_fight.gd; robot pictures `cindercheck kingonly`.
4. **The two King's Captains**: their own look (bigger, a captain's crest or cloak) and one special move each (ask the owner).
   **Owner's choices (Dec 4):** the Crucible Captain: a long deep-red royal cape + a tall iron fan crest on his helmet;
   special move **Shield Charge** (crouches behind his shield, runs straight at you; a hit knocks you flat; dodge and he
   crashes into the wall, dazed: your chance). The Watch Captain: a long dark blue-black cape + a helmet with two big
   iron horns sweeping back; special move **Leap Slam** (from far away he jumps high and lands axe-first where you
   stood, a shockwave knocks you down; his shadow grows on the floor first: roll away).
   **Done Dec 4:** armour 5 and 6 (`kings_guard.py guard=5|6`, KingsGuard `look`), the Shield Charge (`wall_crash`:
   Monster._crash_into_wall, MonsterManager.wall_crash, KingsGuardRig "charge"), the Leap Slam (the Hammerfall leap,
   `leap_high` 2.2 m, no stones, 2 s stuck). Checks: tests/test_kings_captains.gd; robot pictures `cindercheck captainsonly`.
5. **Still-burning royal look**: glowing moulds and channels, lit smelters and braziers, the King's banners, Guard
   statues in niches, junk on both sides (junk.py / decor.py).
6. **Later (owner): the front door's key item** and where you find it; then real worlds (`since`) + the rock check
   (ask before growing the zone).
