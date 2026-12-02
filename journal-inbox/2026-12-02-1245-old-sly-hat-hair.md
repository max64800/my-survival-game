## Dec 2: Old Sly's braids out of his back (F1042), and the blond dwarf's beard (F1075)

- The owner's picture showed two long grey bars sticking out of Old Sly's back. He was wearing a helmet.
- The real cause: when a helmet goes on, the game hides his head and shows a "hat hair" head instead (the same head
  with the hair squeezed in so the helmet fits). Every armour file had only ONE hat hair: face 1's. So Old Sly, the
  top-knot dwarf and the blond dwarf all wore face 1's beard under a helmet, painted with their own colours. Face 1's
  braids hang from bones ("handles" that move them) that the other faces don't have. With no handle, those braids
  stretched out behind him: the grey bars. The blond dwarf's beard poking out of his back (F1075) was the same thing.
- Fix: each face now gets its own hat hair, made from its own head and bones. The two armour build scripts got a
  `face=<face>` option that builds only the hat hair (3 s for the leather cap, 19 s for a plate helmet):
  `dwarf_armor.py face=` (one file per face; every cap squeezes the hair the same way) and
  `copper_plate_armor.py face= metal=copper|bronze` (tucked under that helmet and plates, like face 1's).
  9 new files in `assets/characters/dwarf/hathair/`. The game picks the face's own file (`DwarfRig._face_hat_hair`).
- The armour pieces also listed face 1's hair bones (unused), which filled the log with "no bone by that name"
  errors on the other faces. Those now go on the head bone quietly.
- New picture tool: `tools/asset_forge/dwarf_braid_shots.gd` photographs one face from 4 sides at the same moment, in
  standing, running, sword, mining and rolling, with `wear=` for armour.
- Test: the armour test now runs every face with every set and checks the hat hair's bones are all on his skeleton.

**Mistakes and hurdles**
- The handoff said the braids poke through his body, and pointed at the braid model and the swing code. Pictures of
  the bare dwarf looked fine, and the clip check was all beard noise (as warned). Looking at the owner's own screenshot
  showed the helmet, and a picture of Old Sly in armour showed the bars at once. Lesson: look at the owner's picture first.
- My first face-only build stopped Blender with `quit_blender()`, which doesn't stop the script right away: the rest
  ran and crashed on a deleted object (the file was already saved). `sys.exit(0)` stops it cleanly.
- My first try also deleted the new hat hair by accident: the squeeze step adds it to the list of body parts that get
  removed before saving. Taking it out of that list first fixed it.
