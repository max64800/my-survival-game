# Dec 10: Soot Moth round 2: more wing joints, Bat-style dash, poison, ember trail (F1317)

**What the owner said:** the wing flaps are great but need more bones. The swoop should work like the Bat's: dash
straight through you, with both claws reaching to the very front. Every attack should burn and poison. Drop the grab and
keep only the swoop. Embers should trail behind the moth when it flies.

**What we did**
- Wings went from 4 joints to 6 each (wing, web_in, web_mid, web_out, web_tip, web_end). The same cutter slices each wing
  at five lines now. The page bends each joint a little later than the one before, so a wave runs out along the wing.
- Swoop: the moth now flies a straight line at chest height through the dwarf. It carries on past him, climbs, banks
  round and flies home. The hit lands at the exact moment it passes through him: orange sparks, green poison puffs, and
  "Burned and poisoned!".
- Both claws now stretch forward along the flight line during the dash.
- The Grab button and move are gone.
- When it flies, embers stream from behind its body. A few drift off when it hovers, and a big stream comes off it in the dash.
- In the game, the Ember Dive now also gives 50 poison, so 2 dives poison you. The test checks it and passes (7 checks).
  The game still uses the old moth model until the owner says OK.

**Mistakes and hurdles**
- The first claw reach still pointed mostly down (only 0.56 along the flight line). Stretching the reach further fixed
  it (0.99, almost straight ahead).
- The safety check blocked my local page server once because I started it together with other commands. Started on its
  own, it was fine.
- monsters.gd had another chat's unsaved changes in it, so I committed only my one change in that file. The same went
  for my FEEDBACK.md line.
