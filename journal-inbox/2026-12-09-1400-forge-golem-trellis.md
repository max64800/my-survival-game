## Dec 9: Forge Golem (F1305) — from hand-built to TRELLIS

**What we did**
- Many hand-built rounds of the Forge Golem (stones, lava cracks, shoulder plates). Each round fixed one thing and broke another.
  The owner said "we're going in circles" and picked a new method: TRELLIS, like the healing fountain.
- Wrote the third exception into `docs/art/MODEL-RULES.md` rule 1 (owner's choice).
- New `tools/asset_forge/builds/monster_forge_golem_trellis.py`: turns the TRELLIS golem to face front, sizes it to 3 m,
  lightens and warms the paint, makes the orange cracks and eyes glow, cuts it into body / head / arms / legs
  (each with its hinge), and puts a dark rock "ball joint" in each joint so no hole shows when a piece turns.
- The hand-built script moved to `journey/3d/trellis_golem/` as a record; its textures were deleted.

**Mistakes and hurdles**
- Hand-built rounds went in circles (shoulder plates looked glued on; arm plates made the arms worse). Lesson: after
  2–3 rounds that trade one fault for another, change the method instead of tweaking.
- TRELLIS.2 on Hugging Face changed: the old buttons were gone, and making a model now asks for 6 minutes of GPU,
  more than the free limit. Fixed by using the older TRELLIS v1 space, which still works for free.
- TRELLIS v1 "several pictures" mode failed with an unclear error; one front picture worked, so the back is a guess (plainer).
- When cutting the model into pieces the paint vanished (new pieces had no material). Fixed by giving each piece the material.
- The joint balls first showed as bright orange patches; made them near-black rock.

**Owner's verdict so far:** "better shape, but worse details" and worried it is hard to animate. Not in the game yet.
Next: sharpen the details (more triangles, thinner glow, darker grooves) and/or hand-build the arms for big swings.
