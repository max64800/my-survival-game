## Dec 11: Tomb of Hald play-test fixes (F1346-F1351)

**What the owner said:** after playing the Tomb of Hald, they found 8 things: statues with two faces, rock-fall sounds
still there, the Shield-Brother holding his shield inside his body, two ghosts stuck at a door, ghosts hitting from
too far, the status circles touching the health bar, a spider sitting on top of a wall, and a broken floor that
didn't look broken.

**What we did:**
- **Statues with two faces (F1346):** the statue is carved from a front picture and two side pictures. The side
  picture showed the King's face from the side, and that carved a second face onto his cheek. Now only the front
  picture carves the face and beard. This fixes every King statue.
- **Shield-Brother's shield (F1347):** pictures from 5 angles showed it. A ghost's robe is bulkier than a dwarf's
  body, so with his shield up its back half sat in his chest, and with it down his robe poked through it. It now
  sits 12 cm further out from his arm.
- **Ghosts stuck at a door (F1348):** ghosts now float through each other and through other creatures. Walking
  creatures still bump.
- **Ghosts hitting from too far (F1349):** their lunging blows had no reach limit of their own, so they landed
  2.2-2.4 m away. Now they must be within 0.7-1 m.
- **Spider on a wall (F1350):** spiders run up walls. Where a room has no ceiling, one could climb over the top and
  sit on the wall. In a dungeon a wall top no longer counts as floor: the spider lets go and drops back into its
  room. New test: `test_a_spider_never_sits_on_a_wall_top`.
- **Broken floor (F1351):** the Bridge of Oaths' two falling floors now use the "half gone, rubble" slab the owner
  picked for Shield Hall (F1223).
- **Rock sounds and the status circles:** both were already fixed (F1329, F1344). The owner's copy of the game was
  90 commits old, so the fixes weren't in it yet.

**Mistakes and hurdles:**
- **The owner played an old copy.** The shared folder was 90 commits behind because unsaved leftover work was
  blocking `git pull`. The owner said "save and push all the work". We saved it (207 files, checked for personal
  paths first), put a backup copy on GitHub, merged, and fixed the one clash in the feedback list by hand.
- **The first statue fix put a step in the helmet's brim.** The fix covered the whole head, including the helm.
  Limiting it to the face and beard fixed that.
- **The first shield push went the wrong way.** I pushed along what I thought was the shield's front, and it moved
  backwards. I measured instead of guessing, then flipped it. The next try (25 cm) made the shield float off his
  hand. 12 cm was right.
- **Some tests failed that I didn't cause.** I checked by running the Hald test with my changes undone: it failed
  the same way. The ghost mace test and some bat and spider tests fail too. They're listed for the owner as
  F1325 (bumped), F1359 and F1360.
- I worked in a separate copy of the code at first, but it had no game cache (8.7 GB), so tests couldn't run there.
  I moved the changes back to the main folder to test.
