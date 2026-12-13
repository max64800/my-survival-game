## Dec 13 (PC): the Lost Miner rebuilt bone by bone, rounds 1 to 3 (F1362, not in the game yet)

**What we did**
- New file `tools/asset_forge/builds/skeleton_body.py`. It builds the Lost Miner's whole body by script, bone by bone, on the same KayKit skeleton, so he keeps his 24 moves. The parts:
  - a skull, a jaw and teeth;
  - the spine, ribs and pelvis;
  - arm, leg and finger bones;
  - a cloak, a skirt, a belt with a pouch, a chest strap, forearm wraps, boots and a helmet with a lamp.
  - `kaykit_miners.py` uses it when a creature has `new_body=True`. Only the Lost Miner has it for now.
- A 3D review page: https://claude.ai/artifact/KPS7RPb3emaSHmHsxX9877.
- Round 2, after the owner's notes ("way too thin, very few details, the face is a sphere with two spheres, beard further up"):
  - every bone about 1.8× thicker, with knobbly joints and big fists;
  - a real skull face: heavy angry brow ridges, deep square eye holes with a small light far inside, cheekbones, an upside-down heart nose hole and big square teeth;
  - a squarer skull shape;
  - the helmet sits down on the brow;
  - the moustache starts right under the nose.
- Round 3:
  - ivory bones (the owner picked "ivory with frost on top"; `bone_frost/rime/ghost` in kaykit_miners.py);
  - dark cracks on the skull and bones;
  - rivets on the belt and the strap;
  - a braid in the beard.

**Mistakes and hurdles**
- The cloak loop crashed (IndexError on the shoulder rows). We split it into shoulder rows plus hanging rows.
- Round 1 problems and fixes:
  - the cloak stood out like a turtle shell: it now narrows as it hangs;
  - the beard floated in front of a small skull: the skull is bigger and further forward;
  - the left hand looked like a hook: less curl;
  - the arm wraps looked like springs: tighter turns;
  - the eye holes were jagged black steps: they are now smooth black eggs.
- Only one eye hole showed. Angles past half a turn never matched the left eye, so the angle is now wrapped first.
- Shimmer (flickering surfaces) at the boot soles and the helmet band. Fixed by sinking the edges inside.
- The chrome-devtools tool would not connect, so the page was checked with headless Chrome screenshots.
- The owner couldn't see the 3D models on the page (about 3 MB each load slowly), so still pictures went on top.
- Round 2's first try still read as "a ball under a hat": lots of round forehead showed. Lowering the helmet onto the brow helped most.
- The left hand curled round nothing still looks like a hook. The beard braid came out as a thin zigzag. Both still to fix.
- FEEDBACK.md had another chat's unsaved edits, so only my F1362 line was committed (staged from HEAD plus my line).

**Owner's round 3 list (still to do; next chat):**
- body and gear: chunkier arms; better hands; the left hand holds a lantern; no sticking-out wrap tails; the head; the helmet; the clothes; boots with holes;
- pose: arms close to the body;
- colours: darker, less blue;
- eyes: bring back the old in-game eyes with dark splats;
- learn from the Golem, Chain Warden and Moth builds;
- attack: a bigger swing, diagonal from top-left to top-right at the head.
