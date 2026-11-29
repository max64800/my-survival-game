# Wayfinding parts 2-4 and way sounds (F970, F794)

**What we did**
- Part 2: wooden wayposts where the old path splits (16 per world on seeds 42 and 7). Each way gets one arm. The arm carries a burnt-in symbol, in the beacon colour, for the nearest place you haven't found that way. The arm goes blank once everything that way is found.
- Part 3: a compass strip at the top of the screen. It shows N/E/S/W (N in red) and your bed (or the world start if you have no bed). Places near you that you haven't found show as hollow, softly glowing symbols. Found places show as filled symbols from further away. When you find a place, its name comes up big in the middle ("Dungeon found / Lampwick Drift"). Places on another floor get a tiny up or down arrow. Each place now has a name (ruins are named by the nearest ruin spot, dungeons by their own name).
- Part 4: the map (M) now draws the old path as a dirt line on the parts you've explored. Places show once their spot is on your map: hollow means not found, filled means found. Pointing at a place shows its name.
- F794: within 28 m of a pool you hear a drip from the water. Within 45 m of a dungeon door you hear a deep growl from the door. Both are sounds the owner had already picked in earlier rounds, so nothing new was downloaded.

**Mistakes and hurdles**
- My first waypost web was built from the drawn path dots. It broke into 187 separate pieces. Fix: build it from the old path's roads, and join loose ends that have open air between them. That gives 2 pieces.
- Some arms pointed where no dirt was drawn. Fix: a split is skipped unless every way has drawn path (or a ruin floor) 6 m out.
- The compass first showed up in the top-left corner, because I placed it before its parent had a size. Fix: set its anchors and offsets directly.
- The compass hid under the orange CLAUDE TEST banner in test runs. Fix: it moves down 34 px when the banner is on.
- The big place name "didn't show" in the robot's picture. Debug prints showed it was there and visible. The picture was simply taken about 4 s after the find, when the name was already fading out. Fix: the robot now waits for the find and takes the picture 1.2 s later.
- Another chat swept my part 2 commit away while undoing its own mistake, then put it back. I checked that every file came back unchanged, and from then on I reset my private commit list to the latest commit before each commit.
- After committing with my private list, the shared list (git's "index") still showed my new files as "to be deleted". Another chat's commit could have deleted them. Fix: I reset only my own files in the shared list.
- hud.gd and FEEDBACK.md hold other chats' unsaved work. I committed a copy of the latest committed file plus only my lines.
- Not mine, still open: `test_sfx` fails on a missing `hit_sword` sound used by the Iron King code (F981 chat).
