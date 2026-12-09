## Dec 9: the Forge Golem's slam gets the 3D page's floor effects (F1311)

**What the owner asked:** the golem's ground slam in the game looked very different from his 3D page. A first check
showed his body moves exactly like the page; what was missing were the page's floor effects. The owner picked: add them.

**What we did**
- A new effects file, `src/combat/golem_slam_fx.gd`, copies the page's effects into the game:
  - **Glowing cracks** racing out under his fists. They are "decals": pictures laid onto the floor like a sticker, so
    they follow bumps and steps. The crack pictures are drawn once by a small script (`tools/art/make_golem_cracks.py`),
    the same way the page draws them: a dark copy (the split floor) and a glowing copy (the fire underneath). 3 looks.
  - **16 floor slabs** shoved up in a wave going out from his fists, tipped outward, then sinking back.
  - **Hot flying rocks** (some still glowing), sparks, rolling dust and a quick orange flash of light.
  - **6 quake zones** round him (owner, round 6: "multiple zones, not just one"): each one cracks and glows, pulsing
    faster (get off!), then bursts with rock spikes, one after another.
- A burst hurts a dwarf standing in it (22 damage; a shield doesn't help, a roll does). Co-op: every computer plays the
  effects, and each one checks only its own dwarf, like the shock rings. The zones are placed with a "seed" (a starting
  number for the dice) made from the golem and his spot, so every computer puts them in the same places.
- His body is kept off the crack pictures (otherwise the cracks would be painted on his legs too).
- The picture robot (`golemshots=`) now plays the effects too, and `golemhigh` looks straight down at the floor.
- New test: `test_the_slam_cracks_the_floor_and_quake_zones_burst` (cracks and slabs appear, zones the same on every
  computer, a zone glows first and then bursts once, only a dwarf inside it is caught).

**Mistakes and hurdles**
- My first robot pictures looked at the slam from the front and from a slant: the golem's own body hid the big crack.
  A camera looking straight down showed it.
- The Monster Arena's floor is a bright, self-lit white, so the dark part of the cracks hardly shows there (only the glow).
  On a real cave floor it will. Not changed.
- My new test first crashed: every test in that file has to build its own little world first (`await _setup()`), and I
  forgot it.
- I first removed the "wave" mark from the zone's hit, then saw that mark is what makes a hit go through shields. A burst
  from the floor shouldn't be blockable, so I put it back.
- The game log showed `Parameter "material" is null` many times again. The journal already has it twice from older robot
  runs (cause unknown), so it isn't from this change.
- Other chats had unsaved lines in FEEDBACK.md; I committed only my own F1311 line.

**Left open**
- The owner's play test of F1311.
