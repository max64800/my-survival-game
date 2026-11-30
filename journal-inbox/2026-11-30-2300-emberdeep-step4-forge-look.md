## Nov 30 — Emberdeep step 4: the forge look (F982)

**What we did**
- A new brick push wall (`trap_push_wall_brick`, built in Blender by `tools/asset_forge/builds/dungeon_orrin.py`). It is the real Hearthbrick wall with a 1.4 m block cut out of its own bricks. The only clue is a thin dark gap around the block. Behind it is a sooty brick core 2 m deep. Its opening is the same size as the stone one, so the game shoves it the same way. The 2 push walls in the Bellows Walk now use it. It passed the model checks.
- 62 forge decor pieces (31 kinds from the Emberdeep set) in 18 rooms, placed by the `DECOR` list in `make_emberdeep.py`:
  - 6 cold hearths, each with its copper hood on top: 2 in the Hall of Anvils (with troughs and coal buckets), 1 in the Hidden Smithy, 2 in the Furnace Gallery, and a hood on the great furnace in the Heart;
  - 4 anvils with dropped blades;
  - tong, hammer and blade racks, the whetstone table with a file board, a grinding wheel, ingot cabinets, coal bunkers and the master's display.
- New test `test_the_forge_look`. All 26 Emberdeep checks pass.

**Mistakes and hurdles**
- In Blender, the save step crashed ("object has been removed"). I joined the frame pieces first, which deleted them, then tried to look up the block pieces. Fix: make both lists before joining anything.
- The block's dark core came out pale, because I had tagged it as mortar. Fix: tag it as dark brick.
- I ran the model checker with plain Python. It only works inside Blender.
- The first decor try broke the placement rules 22 times. Pieces landed on walk lines, touched wall torches, crowded chests and doors, and sat on two skeletons in the Hall of Anvils. It took 4 rounds of moving pieces before everything passed.
- My new test first wanted each hood exactly on its hearth. But both stand with their backs to the wall, and the hood is shallower, so it sits 18 cm further back. I loosened the test, then my sed edit missed because of a backslash at the end of the line. Fix: a small Python edit.
- I printed only the last 40 lines of the full test run, so the first failure names were cut off. 27 checks failed. Every one I could still see was already on the known list from other chats. So I re-ran the dungeon tests one by one: decor, junk, keys, variety and the King's Guard all pass, and Pell has only its known dart plate failure. Next time I'll save the whole output to a file.

**Left**
- Soot and ash patches on the floors still need a floor model. For now the floors only have coal heaps and slag junk.
- Hammerfall (F984) still uses the stone push wall.
- The owner still needs to play test this.
