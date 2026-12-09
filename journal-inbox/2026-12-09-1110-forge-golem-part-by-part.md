## 2026-12-09 — Forge Golem round 2: built part by part (F1305)

**What we did**
- The owner looked at round 1 (one TRELLIS shape of the whole golem) and said: "better shape, but worse details", and
  worried it would be hard to animate. New method from the owner: make every part on its own ChatGPT sheet from 3 sides
  with as much detail as possible, then put the parts together like a toy kit.
- ChatGPT made 5 part sheets (`assets/concepts/creatures/new_enemies/forge_golem_parts/`): gauntlet up to the elbow,
  pauldron (shoulder shell), chest + back with a hole for the head, head, leg.
- TRELLIS turned one view of each sheet into a 3D part. Each part alone got far more detail than the whole golem did:
  riveted straps, the chain on the chest, glowing eyes, the inside of the shoulder shell.
- `tools/asset_forge/builds/monster_forge_golem_trellis.py` was rewritten to put the parts together: turn each to the
  front, size it like the concept, pull every part to the same stone colour, make only the hot lava cracks glow,
  mirror the gauntlet / pauldron / leg for the other side, and join them as moving pieces (body, head, 2 arms, 2 legs)
  with dark rock balls in the joints. Nothing has to be cut any more: every moving piece was made whole.
- MODEL-RULES rule 1 (third exception) and CREDITS now describe the part-by-part method.

**Mistakes and hurdles (and fixes)**
- The first fist sheets were wrong twice: Claude asked ChatGPT for "a fist", which drew a bare hand, then a glove that
  stopped at the wrist. The owner explained: a huge stone gauntlet that you put on, wide, reaching to the elbow.
  Fix: describe the whole forearm piece, not "a hand".
- The free online TRELLIS (Hugging Face) ran out of free GPU time after only one part (it said "try again in
  14½ hours"). Fix: the owner picked running TRELLIS on our own PC. The free Windows build trellis-stable-projectorz
  has a light "fp16" mode for 8 GB graphics cards. About 80 seconds a part, no daily limit.
- Claude's safety check would not let Claude start the downloaded installer itself. Fix: the owner double-clicked
  `run-fp16.bat` once.
- The local tool crashed on every picture ("UploadFile has no len()"): a bug in its file-upload path. Fix: send the
  picture as base64 text instead, the way its own app does.
- Assembly round 1: far too much glowed orange (the glow test also caught brown rust), the gauntlets came out upside
  down (Claude guessed "the wider end is the fist", but the cuff is wide too), and the joint balls looked black.
  Fixes: a stricter "only bright lava orange" test; tell the script which way the fist points in the raw part;
  brown joint balls.
- The hinges were in the wrong places: Blender had not updated where the parts were before the floor height was
  measured (stale matrix_world). Fix: measure from the part's own points + its position.
- The punch-pose picture didn't move anything: imported parts turn by "quaternion", so setting Euler angles did
  nothing. Fix: switch the parts to XYZ turning before posing.
- Squashing the gauntlets shorter showed their open cuff top, so that change was undone; only the bigger pauldrons stayed.
- Other chats renamed their sessions mid-way (messages had to be re-sent to the new names); `git pull --rebase`
  refused because of other chats' unsaved work, so `git pull --no-rebase` (never stash).

**Next**
- Owner looks at the compare picture. Then the fight code (haymakers, slam ring, punish window), sounds, and Ember Deep.
