## 2026-11-29: The Iron King's look, rounds 2 to 5 (F981)

**What we did**
- Fixed the owner's 5 notes on the Iron King (3D page https://claude.ai/artifact/B8ZDD82hujbbMChSYVT98b):
  - the warhammer is now very big
  - the shield is much bigger, hangs on his forearm by a grip bar and a strap, and sits 26 cm out from his fist
    (`iron_king_weapons.py` shield(): `BACK` 0.15 → 0.26)
  - he wears his own iron legs and sabatons now, not the bronze set painted dark
  - the cloak no longer pokes into the armour, and it has a bold new cloth picture: coarse twill, dark borders,
    a gold zigzag and diamonds, a crown-over-anvil sign, sewn patches, grime and scorch at the hem
  - new shoulder plates
- The owner's second look found 5 more things. All are fixed:
  - a huge spike on the cloak
  - the shield still sat in the middle of his hand
  - the toe plates floated in front of the boots
  - there were pale bits in the boots
  - the owner asked for a dwarf beside him to compare sizes. A plain dwarf now stands 2.3 m to his right on the page
    (`iron_king_show.gd` _save_3d), with a "Dwarf beside him" button.

**Mistakes and hurdles (mine)**
- **The cloak spike.** The thickening tool's "even thickness" option pushes a point very far out where the cloth
  folds back on itself.
  - Fix: the cloak gets its own plain thickening.
  - It also gets a check that stops the build if any point sticks out past the cloak's normal size.
- **A stale import.** My first re-export still showed the spike. Godot hadn't re-read the rebuilt model.
  - Fix: run `godot --headless --import` after every Blender rebuild, before exporting.
- **The toe plates were built along the foot bones.** Those bones reach about 19 cm past the real toes.
  - Making them smaller did nothing.
  - Fix: they're now built along the measured boot (from the instep to the real tip).
- **The pale bits were slits.** The boot's loose pieces got pushed apart when the boot was made fatter.
  - Fix: every point is pushed along the average direction of its neighbours within 1.5 cm, so the pieces move together.
  - Some of the pale colour was also the page's floor showing through gaps. The export also lost his ghost body paint.
  - Fix: the export now keeps that paint (`material_override`).
- **The bronze legs were still on.** Earlier code kept painting the bronze legs instead of using his own. Removed.
- **Small ones:**
  - a tab/space mismatch in an edit
  - a heredoc that broke on quotes
  - Blender isn't on PATH, so quiet_run.py couldn't start it (used its full path)
  - the page's text pieces must be cut at a multiple of 4 letters, or the browser can't decode them. One cut in
    the wrong place made the page fail to load, until I re-cut them.
  - the page's size measuring counted hidden meshes. It now measures only the King, not the dwarf.

**Round 4 (owner's third look: 4 more things)**
- **The shield wasn't tilted.** It now leans about 22 degrees round his forearm, top out (`iron_king.gd` `SHIELD_TILT`).
- **The cape sat too close.** It now stays at least 5 cm off his back (`iron_king_parts.py` back_y).
- **The empty pale space between his legs.** It was the page's floor showing through the gap under his armour skirt.
  - Fix: a dark quilted leather apron now hangs there.
- **The feet looked like black paws with bands.** The owner picked "one smooth iron toe cap" (multiple choice).
  - Each boot's front is now one rounded iron cap with a gold rim and 3 rivets.

**Mistakes and hurdles in round 4 (mine)**
- **The apron came out bright orange.** The game's paint shows a picture's own colours; it doesn't darken them with
  the colour I set.
  - Fix: I made its own picture already dark brown (`kingapron_col.png`).
- **Smoothing the toes let his ghost foot poke through** as pale cracks.
  - Fix: his body's feet are hidden, since they're inside the iron boots anyway.
- **The first one-piece toe cap was an open tube.** The boot's crumpled tip stuck out of the front. One single size
  for the whole cap would also have stood away from the narrow tip.
  - Fix: the cap is now measured in short windows along the boot, then carried past the tip and rounded shut like a dome.
- **My staged FEEDBACK line went missing** after a `git pull`.
  - Fix: I re-made it on top of the last saved version, changing only the F981 line.
- **The quick tests ran out of time** (15 min) while Blender was busy at the same time.
  - Fix: ran them again on their own.

**Round 5 (owner: cape not flowing, shield still wrong, textures missing underneath)**
- **Cape.** It looked only 25 cm up for the plates it hangs over, so it bent back in under the shoulder plates.
  - Fix: it now looks at everything above it, plus a little to each side, and flares out a bit toward the hem.
- **Shield, my mistake twice.**
  - Round 4 turned it round his forearm, the wrong axis: that only turns which way its face looks.
  - In round 5 the first try showed its face to the front, and the second tipped the top in.
  - Fix: the old side-facing turn is back, and a tip round the grip bar is added (top out about 26 degrees). Each try
    was checked in the browser.
- **The pale mint bits.** The page told me which mesh was under the mouse: his ghost body's bare legs (part of the
  torso mesh), whose ghost rim light shines pale green at a slant.
  - Fix: his clothes are dark padded leather now. The torso has a small shader: leather below the waist, the ghost
    above.
  - The 3D page's file can't keep a shader, so the page gets plain leather in its place (meta "page_look").
- My page checks used wrong click spots at first. The screenshot is 1.25x bigger than the page's own pixels.

**Left**
- The owner's OK on the look, then the fight brain (phases, hits, fire rings, fade, co-op).
