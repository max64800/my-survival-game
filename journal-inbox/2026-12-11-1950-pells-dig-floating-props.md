## Dec 11: Pell's Dig play test notes + floating props (F1338-F1343)

**What we did**
- Logged 6 notes from the owner's Pell's Dig play test: F1338 floating bucket, F1339 wall decor off the wall,
  F1340 no parry while attacking, F1341 dull Pit Boss spin sound, F1342 his first spin can still be parried,
  F1343 🔁 (F616) skeleton miners' pickaxes and beards still blocky (to-do for later).
- Owner picked the floating props first. Fixed:
  - The bucket: the junk dice had dropped a metal bucket inside the ladder shaft's 2 m hole (no floor), so it hung in
    the air. make_pell.py now keeps junk off both shafts' mouths (place_junk's keep_off).
  - The wall boards: Pell's hut got a round corner (room_shapes), which moves the wall 27 cm into the room except
    right beside the doorway. The shaper then moved the bone board 27 cm out too, but it hung on the bit by the door,
    so it floated 29 cm off (and half over the door's hole). The pipe rack straddled both bits. Board moved to the
    moved-in wall, rack to the door bit.
  - New check tools/dungeons/hung_check.py: for every hung item in every dungeon, it looks straight back from its
    left, middle and right for a built wall and measures the gap. seat() pushes items back onto the wall;
    room_shapes.shape_plan now runs it for every maker. Seated in the saved files: a Lampwick shelf 51 cm off
    (also turned 3 degrees to lie flat), an Emberdeep chimney hood 26 cm off, ~20 boards 1-5 cm off.

**Hurdles and mistakes**
- The main folder had another chat's unsaved changes and was 72 commits behind, so `git pull` refused. I didn't
  touch their work: I made my own copy (a git worktree) from GitHub and worked there.
- That copy has no imported game files (8.7 GB), so I couldn't run Godot or the GDScript tests. The check is in
  Python instead (it reads the models' sizes straight from the .glb files). Not tried in the game yet.
- First checker run cried "no wall" everywhere in the brick dungeons: it only knew 4 wall pieces. Added the worn,
  collapsed, mossy and barred walls, and turned pieces (30-degree steps).
- False alarms on the 3 cm seams between old wall boards: the checker now also looks 4 cm to each side.
- 10 items hang on bare cave rock or above the walls' tops; the check can't see rock, so it lists them as
  "not checked" instead of failing.
