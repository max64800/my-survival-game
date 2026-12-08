## Dec 8 (PC): Hald's room fake floors gone (F1207), no poison bubbles on dwarves (F1208), whirl legs (F1210)

**What we did**
- **F1207, Tomb of Hald.** The owner found a spike trap "too cheap, so hard to see". The owner picked: remove the two fake
  floors in the rooms (Hall of Candles, Hall of Names) and their spike pits. The two cracked slabs on the Bridge of Oaths stay.
  Changed `make_hald.py` and `dungeon_map.gd`, rebuilt the tomb's blueprint, updated `test_hald`.
- **F1208, poison bubbles.** A poisoned dwarf (you or a co-op friend) no longer shows green bubbles. The green screen edges
  still show it. Creatures keep their bubbles. Fire and frost still show on dwarves. (`MonsterManager.dwarf_looks`)
- **F1210, two-handed hammer whirl.** The whirl clip turns the whole body, hips and legs too. But while walking, the code lets
  the legs keep the walk, so only the top half spun. Now during the whirl the legs always take the whirl's turns
  (`dwarf_fist.gd _great_hold`). New test `test_whirl_turns_the_legs_too`.
- **F1209** (running with tools and the hammer looks wrong) added to the to-do list, not started.

**Mistakes and hurdles**
- "A trap with spikes in one of the rooms" could have meant 4 different traps, so I asked the owner which one.
- My first try at adding the new test looked for a spot in the file that wasn't there exactly, so the script stopped. I added the test at the end instead.
- I wrote a temp file to `/tmp` from Python on Windows; Python couldn't find it. Used the scratchpad folder instead.
- `monster_manager.gd` also held another chat's unsaved changes, so I committed only my own part of it.
- `test_the_tomb_is_dark` fails on "emberdeep/hammerfall/cinderhold keeps its light". Those dungeons got their own light
  settings from other work. That's not from this change; I left it.
