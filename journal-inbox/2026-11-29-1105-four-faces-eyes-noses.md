# Nov 29: four dwarf faces, own eyes and noses (F737 face 4, round 2)

**What we did**
- The owner's notes on the blond dwarf: a black neck at the back, black marks in the beard by the nose (like the old one had),
  the two braid ends stuck together, and "every dwarf has exactly the same eyes and nose".
- Every face now has its own eye colour (`iris=` in `FACES`, `dwarf_head.py`): 1 brown (unchanged), 2 steel grey, 3 green, 4 blue.
- Every face now has its own nose (`nose_c`, `nose_bridge`, `nose_tip`, `nose_hump`): 1 big round (unchanged), 2 wide flattened
  fighter's nose with a broken bump, 3 long thin nose with a hump and a hooked tip, 4 small upturned button nose.
- Blond: lighter neck at the back (`nape_light`), braid ends fan apart (`braid_spread`), the striped slab under the moustache gone.
- Rebuilt faces 2, 3 and 4, and made one 3D page with all four dwarfs and an "All four" side-by-side button
  (https://claude.ai/artifact/WBE3SUzmjqxFhmmp8yrJ36).

**Mistakes and hurdles**
- I first thought the dark marks were the cut ends of the moustache locks meeting under the smaller nose, and moved the lock
  starts past the middle. The test build still showed them. The real cause: the same thing as on face 3 (hair being dragged onto
  the inside wall of the shirt's neck hole, many points squashed onto one line = a striped slab). That fix was only switched on for
  dwarfs with a back braid, and the blond has none. Now `skip_neck_wall=True` turns it on for him.
  Lesson: when a face shows a problem an older face had, look up how it was fixed and check that the fix covers the new face.
- A full-folder `find` on OneDrive took over 2 minutes; I stopped it and made the skeleton file fresh with `dwarf_skeleton_dump.gd`.
- Four dwarfs are ~72 MB of page data, more than one publish takes (64 MB), so the page went up in two publishes.
- I couldn't check the page in the browser myself (the browser tool didn't connect, and a local web server was blocked).
