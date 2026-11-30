## Nov 30: The Quiet Barrows finished (F906 steps 2-4)

**What we did**
- **Step 2, the Barrow Keeper's rune bolts:** the final boss ghost now throws glowing rune bolts that really fly through the air.
- **Found on the way:** monsters' warning sound before big attacks had stopped playing (since Nov 17). One line sat after a `return`, so it never ran. The owner said "fix it" and it's fixed.
- **Step 3, the rolling boulder:** a big carved stone ball waits in a round hole high in the north wall of the Long Barrow.
  - Step on the loose grooved stone and it rumbles, rolls down and comes down the room. Jump into a side alcove to stay safe.
  - The game's mine-cart trap code moves it. A cart slides; the ball also turns as it goes.
  - The soft earth heap (moss, roots, old sacks) sits under the high exit ledge, so jumping down never hurts.
  - 5 new models: the ball, the hole, two groove tiles and the heap.
- **Step 4, "older each floor":**
  - Level 2: tree roots push out of a crack in the wall and crawl down onto the floor.
  - Level 3: earth spills in through broken walls, and there are deep fluffy moss beds with tiny mushrooms.
  - 3 new models. You walk through the moss like grass.

**Mistakes and hurdles (and fixes)**
- **The boulder's hole didn't fit.** The Long Barrow was 4.5 m high, too low for a hole above a 2.4 m ball. Fix: the room is 6 m high now.
- **Making the room taller broke a ghost test somewhere else.** The dungeon maker "rolls dice" for every wall: worn, broken or whole. The taller room added a third row of walls, and those used up dice too.
  - Every later roll in the whole dungeon then came out different, so broken walls and junk moved everywhere.
  - A new pile of junk blocked a ghost from following you up the spiral stair.
  - Fix: the new wall row gets its own dice. Junk is no longer moved out of the boulder's path while it's being placed; it's simply taken away afterwards.
  - Now nothing outside the Long Barrow moved. Lesson: in a dice-rolled maker, new things must never use the shared dice.
- **Model check problems (my own):**
  - "Shimmer" means two surfaces in the same spot, which flicker.
    - The hole's keystone back lay exactly on the stones beside it. Fix: moved it 8 mm forward.
    - One groove tile had two dark plates on top of each other. Fix: removed one.
    - Root pieces that run almost straight overlapped face on face at each bend. Fix: every other piece is a little thinner.
  - "Floating" means a part that doesn't touch the rest.
    - The heap's roots were buried inside it. Fix: arching roots whose middles sit on the surface.
    - Two fallen stones and one mushroom didn't touch anything. Fix: moved them in.
- **Look problems in the previews (2 rounds):**
  - The first earth spill looked like a big ball. Fix: 3 lumps, high at the wall, running out low.
  - The first roots looked like spider legs. Fix: 3 thick wandering roots that split at the floor.
  - They may still look a bit like bamboo; the owner will judge them in the game.
- **Moss colour:** tinted soil looked brown, so the moss uses green-tinted straw instead.
- **Placing the roots:** the placement check refused spots on walk lines and doorways, and next to the healing fountain and lamps. Second Ring is full of doors, so it has no roots.
- **Not mine, still failing:** the ghost mace test (another chat has unsaved ghost changes) and 2 bat tests in `test_monsters`.

**Files:** `tools/asset_forge/builds/dungeon_barrows.py` (8 models), `tools/dungeons/make_barrows.py`, `src/world/mine_traps.gd` (the boulder), `src/world/dungeon_map.gd`, `src/world/dungeon_build.gd`, `tests/test_barrows.gd` (17 checks).
