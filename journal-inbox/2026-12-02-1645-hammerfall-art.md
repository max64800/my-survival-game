## Dec 2: Hammerfall art round (F1077, F1079, F1081, F1082, F1099, F1101, F1106, F1107, F1111, F1112)

**What we did**
- The art half of the Hammerfall 2nd-round play test, all ten items:
  - **F1082 morning star room:** the owner picked (multiple choice) 3 flails in a zig-zag, spikes on the post, and a hit
    that throws you far into spike pits. No floor circle any more; spiked iron collars touch the trunk; new spike pits
    along the outer edges (`belt_pit_*` spaces in `dungeon_map.gd`) that hurt, each with its own message (`bite_say`).
  - **F1077 swinging anvil:** a real smith's anvil (horn, heel, waist, steel face), 1.35x size, in a forged cradle.
  - **F1079 giant anvil ("still very Roblox"):** rebuilt from lofted, curved shapes instead of boxes: waisted body,
    flared foot, steel face, curving horn, ragged broken ends with iron shards, a fallen chunk and a rubble step.
  - **F1081 gear teeth:** knife-edge pointed teeth (some chipped) with a new rust texture (`derive_tex_rust.py`, made
    from our iron textures, logged in CREDITS.md); the blocky stones are now 12 smooth round boulders.
  - **F1099 ember spill ("a puddle of junk"):** a heap of real coal lumps, glowing cracked chunks, scattered coals and
    charred wood, white-hot in the middle fading dark at the edges. The game's own dropped coals (`slag_embers.gd`) got
    the same look.
  - **F1101 drawbridge spikes:** they were there all along, 16 of them, but in a floorless, unlit trench 2 m down, so
    nobody could see them. Molten metal now fills the bottom and 3 lamps light it.
  - **F1106 King's Guard death:** he goes limp like a knocked-down dwarf (the dwarf ragdoll, `DwarfRagdoll.for_dead`),
    crumples with a clank and dust, lies still 3 s, then the stone creeps over him for 16 s.
  - **F1107 Bone Rots:** glowing green slime on both sides of their shovel blades, with drips.
  - **F1111 enemy health bars:** a new `EnemyBar` (one shader-drawn quad): a small copy of the boss bar, with an iron
    frame, pointed ends, rivets, a bronze rim (gold for a pack leader), a blood-red fill with a sheen and quarter
    notches. The part a hit takes turns pale, then drains away.
  - **F1112 Master's shock rings:** each ring bursts up jagged dark stone slabs that tilt outward, hold, and sink.
- Tests passed: `test_hammerfall` (full, 39 checks), `test_hammerfall_bosses`, `test_kings_guard`, `test_dungeon_keys`,
  `test_ragdoll`, `test_emberdeep`, `test_cinderhold`. `test_hald` has 1 old failure that isn't from this work:
  `test_the_tomb_is_dark` says Emberdeep, Hammerfall and Cinderhold must have no mood, but an earlier commit gave
  them the "tomb" mood. Left for the owner to decide.

**Mistakes and hurdles**
- **The ember spill's real cause:** every brazier's spread is at least 2.5 m, and the game stretched the spill model
  2.5x in width only. That squashed the coals and the ash disc into a flat brown patch. The fix is to build the spill
  full size and stop stretching it.
- **The giant anvil floated:** the crack shards sat 2-4 cm off the break face. They're now centred on the break.
- **Rust texture changed every run:** I seeded it with Python's `hash()`, which is random per run. It now uses a
  fixed seed.
- **Gear teeth and stone slabs were inside-out at first:** wrong corner order (winding) on the faces. Fixed.
- **The King's Guard test said he was still standing** although his body pieces lay on the floor. Godot puts the bones
  back to the animation's pose after each frame's ragdoll step, so code reading the bones from outside sees him
  upright. That also meant his stone collision box would have been a standing box. Fixed: `Statue._hips` and
  `Statue.bone_box` now read the ragdoll's pieces.
- **The molten tiles' random turns:** using the dungeon's shared dice would have moved every later piece (that
  happened before). The tiles use their own dice, and the blueprint diff showed only 16 new tiles + 3 lamps.
- **Tests waited** at first because RAM was at 88%. Later it was 79%.
- **The first run of three other dungeons' tests failed 23 checks** (doors, signposts too). Another chat was editing
  `game_authority.gd` at that moment. A re-run passed.
- The Bone Rot model check shows a FLOAT and a SHIMMER on the bones/beard. The old model had the same ones, so they
  aren't from the slime.
