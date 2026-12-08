## Dec 9: Chain Warden chain fixes + a 3D page where you play his moves (F1305)

**What we did**
- The owner watched the first Chain Warden clips and said three things: the chain swings around even when he is just
  standing, there is no chain wrapped round his arm, and when he drags you the chain is still floppy.
- Fixed all three in the game (commit e63d2695): when idle the chain hangs calm and heavy from his fist, a few loops
  coil round his right forearm, and while he drags you the chain is pulled straight and tight.
- Built a 3D page where the owner plays each move themselves (Standing, both sweeps, hook throw caught, hook throw
  dodged): pause, scrub, slow motion, camera buttons, show/hide the dwarf. The moves are recorded straight from the
  game by `tools/asset_forge/chain_warden_bake.gd`, so the page shows the real model doing the real moves.

**Mistakes and hurdles**
- **Videos instead of a page.** The owner asked to see the moves; Claude made video clips. The owner wanted to play
  them themselves. Fix: a real 3D page with buttons.
- **Chain lying on the floor / swinging when idle.** The chain's rope maths kept moving at rest. Fix: an idle mode
  that settles it into a calm hang, plus coils round the forearm.
- **Indentation slips** while editing GDScript (tabs vs spaces); caught by the parser and fixed.
- **npx was blocked** by the safety check when trying a three.js tool; didn't retry, wrote the page by hand.
- **Page crashed on load** ("used before it was declared"): loading started before a variable existed. Fix: start
  loading at the very end of the script.
- **"His head is in his stomach, the chain isn't attached."** The big one. Several tries (bind poses, bone order)
  didn't help. Real cause: the recorder read the bones *before* Godot's skeleton helpers (the ones that bend the arm
  to hold the chain, etc.) had run, so it saved a half-finished pose. Fix: listen for the skeleton's "I'm done
  updating" signal (`skeleton_updated`) and record the bones right then. After that the body, chain, coil and tight
  drag all looked right.
- **The page host refused .glb files.** Renaming isn't allowed; the models were turned into text-style model files
  (.gltf.json) and the motion into base64 text, which the host does serve.

**Lesson:** when recording bones from Godot, catch them in `skeleton_updated`, or IK/modifier poses are lost.
