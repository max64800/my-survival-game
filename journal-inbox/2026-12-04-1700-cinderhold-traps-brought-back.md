## 2026-12-04: Cinderhold Foundry: the star traps brought back from the parked branch, and one hidden floor (F988)

**What we did**
- Yesterday's star-trap work (swinging crucibles, mould lids, dropping chain bridge) was never committed. It sat on
  the parked branch `wip-dec3-leftovers`, mixed with two other chats' work. We took back only the Cinderhold files.
- The shared code files were not copied whole (main has newer code in them). The trap code in `mine_traps.gd` came
  over as a patch; the four Cinderhold bits of `dungeon_build.gd` were copied by hand. The branch's changes to
  `game_authority.gd` turned out to be the Kingdom Door chat's, not ours, so we left them alone.
- A new robot, `cindercheck`, opens Dungeon 12 and takes pictures of each trap going off.
  Run: `-- cindercheck dungeon12 claude=cinderhold_traps cindershots=<folder>` (add `lidonly` for just the moulds).

**Mistakes and hurdles (and fixes)**
- One check failed: "a bolt drops the chain bridge". The check was written before another chat (F755) made the host
  refuse bolts from a dwarf too far away. The test dwarf stood far off. Fix: he now stands back on the bridge first,
  like the other dungeons' checks.
- The robot's first pictures looked at the wrong things. The dungeon-test starter also reads `shots=` and runs its
  own photo tour, turning the dwarf while we took ours. Fix: our robot uses its own word, `cindershots=`. The
  creatures woke up and jumped the dwarf too, so the robot now clears creatures right before every picture.
- **The real find:** after a cracked lid broke, the robot found solid rock under it, 15 cm down. In the game you'd
  have landed on an invisible floor instead of falling into the mould. Why: the mould pit and the room above are
  two boxes that only touch at one height. Where two boxes just touch, the rock maker sees "0 m of open space" and
  leaves a paper-thin sheet of rock, like ice over a hole. Fix: the mould space now reaches 0.5 m up into the room.
  The old test missed it because it only asked about the dungeon's own floor pieces, not the rock. A new check now
  measures the rock where the two boxes meet.

**Not done yet:** the push wall and the falling Ash Stair half, then step 3: the Iron King.
