## 2026-11-30 — King's Guard round 6 (F985): measured every hold, found the page's own fault

**What we did**
- **Guard 1:** his whole left shoulder plate is gone (it poked through his shield). The rebuild drops every left
  shoulder lame and its rivets, plus the arm-side bits of the breastplate (`kings_guard.py`, `drop_islands`).
- **Page:** a **Stop** button freezes the move where it is ("Go on" starts it again). Picking another move or guard
  starts it playing. Guard 3's move names now match his moves (one chop + the spin).
- **Guard 2:** no more 0.35 s pause and no ease back to his ready pose between combo hits. The next hit starts when
  97% of the last one has played, so hit 2 starts from where hit 1 ends. His neck: the top of the dwarf's torso was
  squeezed thin but left tall, so it stood up under his skull like a pale spike. Now it is also pressed down to 30%
  of its height and painted darker: a short dark stub.
- **Guard 3:** his axe sat 7–14 cm inside his breastplate. His axe's keep-out guard now also counts his breastplate
  (not his helmet, shoulders or cape: round 4 showed those push his hands behind him). His dried-thin arm no longer
  pulls in the points of his hand.
- **Guards 3 and 4, "the hand floats off the handle":** see the big find below.
- A new measuring tool, `src/debug/kings_guard_probe.gd` (`guardprobe=1`). For each move it measures how far his
  fist is from the handle, how tilted the handle is in the fist, and how deep the weapon goes into his skin or plate.
  A small Blender script measured the same thing on the page's file.

**Mistakes and hurdles**
- **The big find: the game was right, the page was wrong.** In the game, the spear and axe sat in the fist
  (2 mm off, 0° tilt) in every frame. On the page, the same spear was 6–7 cm off his fist in the thrusts, and guard 3's
  right hand was 7 cm off his axe handle. The page file pinned the weapon to his hand bone. Blender, which packs the
  page file, pins things to the *far end* of a bone, so when his hand bone stretched, the weapon slid away. Fix: the
  page file now stores each held weapon's real place in the world for every frame, not pinned to a bone. Lesson:
  when the page and the game disagree, measure both before changing the hold.
- **My first page measurement was wrong too.** In Blender 5 one move holds a track for the body AND a track for the
  weapon (two "slots"). I only switched the body's track, so the weapon played the wrong move and I saw fake gaps.
  Fixed by setting the weapon's slot too.
- **The first measuring run took 15+ minutes:** it bent all 500,000 armour points every frame and checked every
  weapon point against every body point. Killed it. The rewrite picks the points once, sorts them into 6 cm boxes,
  and only measures every 4th frame. Now it takes a few minutes.
- A text replace missed one line (wrong number of tabs), so a list was shorter than the loop that read it and the
  run printed hundreds of "out of bounds" errors. I fixed the tabs and ran it again.
- I guessed guard 3's floating hand came from his dried-thin arm squeezing his hand. Fixing that changed nothing in
  the numbers. The real cause was the page fault above. I kept the fix anyway, because it is still right.
- The live page had newer move names than my local copy, so I rebuilt my copy from the live page before adding the
  Stop button.
- **Guard 3's "axe 11 cm inside his plate" was a false number.** Counting his breastplate in the keep-out changed
  almost nothing, so I also printed how far the keep-out pushed the handle: only 6 mm in Idle, so the handle was
  already clear. The probe's inside/outside test looks at the single nearest plate point and its facing; near the
  plate's edges the nearest point is often on the plate's *inner* side, which faces into his body, so a point in front
  of the plate reads as "inside". The game's own mid-move pictures showed the axe in front of him in Idle, the chop
  and the spin. Lesson: check a surprising number with a picture before building more on it.
