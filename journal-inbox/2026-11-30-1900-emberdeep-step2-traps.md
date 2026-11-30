## 2026-11-30: Emberdeep Forge step 2, the forge traps (F982)

**What we did:** Dungeon 10 got its forge traps. There are six new hand-built models in
`tools/asset_forge/builds/dungeon_forge_traps.py`:
- a low tipping brazier
- a swinging crucible full of glowing metal
- a rolling anvil on a wooden trolley
- wheel ruts (the clue for the anvil)
- a molten metal pool
- a hot slag bed

`make_emberdeep.py` places them, along with these reused traps:
- 3 swinging anvils on Hammer Row
- 2 push walls in the Bellows Walk
- the chain plank over the Quench channel
- 2 tipping braziers in the Furnace Gallery

The Bellows Walk trough now burns (12 damage every 2 seconds, never kills). It works through the map's `bites`, and the
message is now set per dungeon (`bite_say`). The Crucible Pit spikes became glowing metal. There are 9 new tests in
`tests/test_emberdeep.gd`.

## Mistakes and hurdles, and how each was fixed
- **Shimmer on the crucible's handle:** the straps and the bar shared faces. I made the straps a little thinner (0.055 deep).
- **Floating bits in the slag bed:** the small coal pieces floated between the lumps. I put the glowing bits into each lump's top instead.
- **Slag got a stone texture:** the painter gives anything called "stone" a stone pattern, so the slag lumps are now called "slag".
- **The far Hammer Row anvil swung out through the doorway** into the Cooling Room. The test caught it. I moved the
  three anvils west and closer together, and made them only a little out of step (0.4 s apart), so they never clash.
- **The plank test failed, in Hammerfall too:** the plank takes 0.8 s to fall, but the test checked a split second
  later. The game was fine. Both tests now wait for the fall.
- **Another chat was editing the same plan file** (the King's Guards). We agreed by message: it saved its guard lines
  first, then I synced without `git stash`. I merged file by file, kept everyone's unsaved work, and then moved to the new
  commit.
- **A Python edit through a bash heredoc broke twice** (quotes, and a `\n` written as text). I fixed it with the editor tool.
- **No ChatGPT picture tool in this chat,** so the trap models were built by hand without a reference picture.
- **The push walls reuse the stone one** (as in Hammerfall). A brick-look push wall can come with step 4's look.

**Left for step 2b:** the Slag Thrower's throw, the Foreman's Molten Pour, the Master's Study secret lever.
