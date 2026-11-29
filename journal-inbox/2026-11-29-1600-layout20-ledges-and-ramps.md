## Nov 29 – Ledges and ramps in the new zone 1 caves (layout 20)

**What we did:** two cave checks failed in the new zone 1 caves. They walk a pretend dwarf along every ledge path
(the trail down a tall cavern's wall) and every ramp (the slope down from a tunnel hole high in a wall) and count
spots where it doesn't fit.

- **Ledges:** 23 of 309 spots were too tight. They all sat where a big cavern opens into its "second part" (a joined
  side cavern). There is no wall there, so the groove was cut into thin air and had no floor. Fix: the ledge now
  tries winding the other way round. If both ways cross open air, that cavern gets an ordinary tunnel mouth
  instead of a high hole.
- **Ramps:** three problems.
  1. Small side rooms are too small for a long ramp made of two straight pieces, so it came out too steep. Fix:
     there the ramp spirals down in short pieces.
  2. Some ramps also ran through open air. Fix: try both directions, and a wall-hugging version, and keep the best.
  3. Ramps were round tubes only 1.9 m wide, and the rocky wall bumps (up to 2.2 m) closed some of them. Fix: ramps
     use the same calm groove as the ledges.

**Mistakes and hurdles (Claude's own):**
- My first ledge fix only flipped the direction. It changed nothing, because both directions crossed the same
  opening. A debug print showed it ("fwd 4, back 4"), so I added the "no high hole" fallback.
- The decisions doc says mineshafts have "their own dice, so nothing moves". That is not quite true. With mines on,
  some room props and the cliff count change (8 vs 15 cliffs). That's fine because old saves don't need to match.
- Pulling from GitHub failed twice. First a stale shared index (the list of files git is about to commit, which the
  chats share), fixed by resetting only my own paths. Then the King's Guard chat had pushed files that are still
  uncommitted here, so I left the pull for that chat to sort out.
- The ramp test now also counts a spot as fine when the dwarf can stand on a floor that has risen over the ramp's
  low end. That is real: the ramp simply meets the floor early.
