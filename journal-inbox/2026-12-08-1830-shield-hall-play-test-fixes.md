## 2026-12-08: Shield Hall play test fixes (F1219-F1228)

The owner played Shield Hall (dungeon 8) and sent 10 notes. We fixed 8 and started 1. The other 1 needs new 3D models.

**What we did**
- **F1219, Bone Rots poison with every hit** (was every 3rd hit). Their chop now adds a full poison stack.
- **F1220, many more Bone Rots in Shield Hall:** 34 instead of 12, spread over 8 rooms.
- **F1221, the spear hallway (half done).** Barracks Row is now 2 m wide (one floor tile). It has 9 spear walls: both sides of every stretch, plus one at the dead end. They stab in a "wave" down the row, so you walk in the gaps. Still to do in a model chat: a stone spear wall (the current one is wood) and floor spikes that keep popping up.
- **F1222, falling in the spike pit always kills.** The owner chose this. The pit's kill zone now reaches 1.9 m up from the bottom. Before it was 1.2 m, so landing on the spike tips left you at 1 HP.
- **F1224, a mini boss stuck at a round door.** Halfhelm and the Shield Guard now wait in their own rooms. We reused the `keeps_room` switch the Brassgate chat had just made for its Vault Guard.
- **F1225 and F1226, a door high up in the wall, and a back way into the healing room.** The back stair's last step stood next to the Infirmary. Its doorway was built at the top of that step, 2 m above the floor. Now the stair's bottom is longer, and the doorway sits on the floor beside the step. The owner chose to keep this as an "open loop" you can walk both ways.
- **F1227, the boss's spin missed the short dwarf.** Halfhelm is 2.35 m tall, so his spinning weapon passed over a dwarf's head. Now a tall creature's spin also checks lower down, by up to 1 m.
- **F1228, "he should fall when stunned."** A real stun already makes him fall (F1205, the same day). The small stars the owner saw were only the "nearly stunned" warning. The owner chose a different look for it, so the warning is now 3 pale-blue sweat drops. Stars now always mean a real stun and a fall.

**Mistakes and hurdles**
- **Claude's mistake in a new test:** `var n := ...filter(...).size()` would not compile. Godot can't guess the type through `filter` on a loaded plan. Fixed by writing the type: `var n: int = (... as Array).filter(...)`.
- **Junk landed in the kitchen's doorway path.** Taking the spear hallway out of the junk list changed the random order, and a crate landed on the way in. Looking deeper, we found an old bug in the shared junk helper (`tools/dungeons/junk.py`, `walk_lines`). When it looks around a door on a room's west or north wall, it also finds the room by looking *along* the wall. So a one-door room got 3 copies of its door and no walk path to its middle. Before, junk only stayed clear by luck. Fix: count each door once per room. Other dungeons get the fix the next time they are rebuilt. The hallway's junk list went back in (so the random order stays the same) and its junk is now dropped after it is placed.
- **Test failures that are not ours:**
  - 2 Brassgate junk checks come from the Brassgate chat's unfinished rebuild.
  - 2 monster tests fail: spiders in the first cave, and bats waking to a light. Neither is touched by these changes.

**Left for a new chat (model work):** a stone spear-wall model, a floor-spike trap that fires again and again (for F1221), and a much more broken fake-floor model (F1223, which goes with F1231 Orrin's floors).
