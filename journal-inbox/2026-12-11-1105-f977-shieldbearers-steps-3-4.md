# F977: Dungeon 8 (Hall of the Shieldbearers), steps 3 and 4 (Mac, Opus)

## What we did
- **Spinning spiked ball** on the Shield Bridge: we reused the flail trap that already exists (Hammerfall's), so it needed no new code.
  It spins around a post at (8, 31). New model `flail_scrape_ring` paints the clue: a pale circle scraped into the slabs where the ball sweeps.
  To get past, run in close behind the ball (inside its circle) or shoot its chain.
- **Murder holes** over the Muster Door: a new trap kind, `murder`, in `mine_traps.gd`. Two ceiling slabs with 4 holes each.
  Stand still under them for 0.6 s: they rattle and drop dust, then a volley of arrows falls (25 damage). Walking through is safe.
  Clue: the new `murder_hole_arrows` model, old snapped arrows on the floor. All three models are in `dungeon_forge_traps.py`.
- **Lived-in barracks** (step 4): 26 decor pieces in 13 rooms from the Shieldbearers' own set (guard bunks, helmet shelf, shield walls,
  spear and axe racks, banners, pennants, shield pell, a dummy, the captain's chair, armour stand, repair bench...).
- Tests: the new traps and their clues are in place, the murder holes stay quiet while you walk and hit you when you stand, the barracks have their decor.

## Mistakes and hurdles
- My first arrow-on-the-floor placement used the plan's random dice (`rng.choice`) for the turn. That shifted every random roll after it
  (the ceiling holes went from 9 to 14). Fix: a fixed turn from the cell number, so the rest of the dungeon stays the same.
- The two fake floor slabs sat in the lanes around the new ball's post. Moved both to the east side (still 6 fake floors).
- Decor took 4 tries: the placement checker flagged pieces on walk lines, by doorways, and touching rats, torches, traps or chests.
  The bunk rooms are full of rats and torches, so they got 2 bunks rather than 4; the Training Yard got 1 pell rather than 2.
- Another chat was running Godot tests on the Mac; I waited until it finished (one Godot at a time).
