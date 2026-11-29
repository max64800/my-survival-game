## 2026-11-29 — The Iron King's moves in a 3D page you can turn (F981)

**What we did:** The owner wanted to *see* the King's new attacks. First a picture page, then a video page with a
button for each attack. The owner said: "Again, you're showing me videos. I want to turn him around in 3D, like the
dwarf pages." So Claude built a recorder, `src/debug/iron_king_anim_export.gd`. It runs inside the real game
(start words `ironking ironanim=<folder>`, run with `--fixed-fps 30`). It plays every attack and phase change once
and writes down each frame:
- every bone
- every hard piece (hammer, shield, axe, broken halves)
- what is shown or hidden
- the 3 glow lights

Then it saves one 3D file with 10 animations. The page plays them with buttons, slow motion, a timeline you can drag,
and camera views. It draws the floor warning shapes and fire rings from the game's own numbers.

**Mistakes and hurdles:**
- **Videos first, when the owner wanted 3D.** The owner had asked to "see the animations", and the dwarf pages
  already had 3D. Claude should have offered the 3D page right away.
- **Video colour format (Claude):** the first clips used a colour setting that some browsers won't play. Claude
  re-made them in the normal one.
- **47 MB file:** the first 3D file held 28 pieces that never show. Claude now leaves them out, which brought it to 34 MB.
- **A download tool was blocked:** Claude tried to download a 3D packing tool (npx). The safety check said no, so a
  small Python script cut the file into parts instead.
- **He was lying in the air (Claude):** in the first 3D page the King floated about 1 m up with squashed legs, and
  looked tipped over. Cause: Godot fixes some bones *after* the normal pose (feet planting and other fixes). The
  recorder read the bones before those fixes. The dwarf recorder already waits for the skeleton's "done updating"
  signal (`skeleton_updated`), and the King's recorder now does the same. Claude found it by doing the bone maths
  by hand in Python: the file stood upright, but the feet were at 0.94 m.
- **Wrong page on screen (Claude):** another chat's web server was already using port 8765, so Claude's test
  picture showed that chat's dwarf face page. Claude switched to a free port.
- **The page host only serves text and pictures:** `.gltf` and `.bin` files were refused. The 3D description is now
  `king.json`, and the shapes are 4 text parts (base64) that the page turns back into data.
- **Pale floor:** three.js read the dark floor colour as a "raw light" number, so it looked almost white. Fixed by
  converting the colour first.

**Known gaps in the page:** the broken shield halves show as whole shields, because the game's cut shader can't go
into the file. The ghost mist and the weapon trail are missing too.
