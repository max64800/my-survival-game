## Dec 4, 2026: Small Root Trees: caves only (F1143 done)

**What we did**
- The owner looked at the pictures: the cave trees are good, but the ones in dungeon halls looked like wooden pillars.
- First try at fixing the halls: the hall trees were never slimmer than 3.6 m, and the walk past them only had to miss
  their root feet. Thick trees then fit in some halls (Moss Gate got a 3.8 m one).
- But even at 3.8 m it still looked like a thick pillar. In a hall the floor is flat planks, so the root feet are hidden
  under it. The owner chose "caves only": the dungeon hall trees and all their code are gone.
- The cave trees stay exactly as they were (same spots, same numbers), so nothing in saves changes.
- F1143 moved to FEEDBACK-done.md.

**Mistakes and hurdles**
- The robot's camera picked a spot outside the hall and took the picture through a round doorway. Fix: a dungeon
  tree's camera had to stand inside the tree's own hall. (Gone now with the hall trees.)
- The session restarted twice in the middle of long jobs (the full test run and a picture run). One picture game was
  left running with nobody watching it. Fix: listed the Godots, closed my leftover one, and ran the jobs again.
- Lesson: a model stretched floor to ceiling only looks like a tree when its roots can show. On rough cave floors they
  do; on a flat dungeon floor they're hidden, and it's just a trunk.
