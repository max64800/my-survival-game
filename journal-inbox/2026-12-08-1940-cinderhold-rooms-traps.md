## Dec 8 — Cinderhold (dungeon 12), 1st play test: rooms and traps half

Two chats split the owner's 1st Cinderhold play test. This chat did the rooms and traps (F1280-F1286, F1290-F1293,
F1295, F1296, plus Cinderhold's part of F1304). The other chat did the Iron King, the guards and the player.

**What we did**
- **Group A** (F1281, F1282, F1284, F1285, F1286, F1291):
  - The buried chest moved onto brick.
  - The lonely trap chest on its platform became a brick spike chest among slag heaps. Both spike chests now go off when you open them.
  - The swinging crucibles swing faster (owner's pick).
  - The breaking mould lids are dark rusty iron with a lava glow (owner: "the black one").
  - The chasm is 8 m deep instead of 28, with spikes all over (owner's pick).
- **Group B** (F1283, F1290):
  - The Ash Stair no longer folds into a slide. Instead a burning slag drum rolls down it every 10 s, faster and faster (owner's pick); you hide in a niche halfway up.
  - The Bellows Hall got three flails, timed one after another.
- **Group C** (F1292, F1295, F1296, F1304 for Cinderhold):
  - The front door got a big carved porch with a tall brick front: two stone Kings, burning braziers, tall banners, an iron girder.
    - To fit, a dungeon map can now ask for a bigger hole (`porch`), and the cave keeps its floor clear further out.
  - The Cinder Gate hall inside got stone Kings each side of the sealed door, fires and a big anvil banner.
  - Four burning braziers stand round the Iron King's throne. Real fire comes from a new "fires" list in the dungeon plan: it makes the campfire's flame plus a warm light.
  - Four rooms got new shapes with the shared shapes.py helper (rounder corners). The F1304 chat was told.
- **Group D** (F1293, F1280):
  - The dungeon 12 test start packs a full bronze set in the bag.
  - Moss now grows in damp patches, so mossy walls stand together. About 1 brick wall in 3 is mossy (was 1 in 6), in all four brick dungeons.
- New robot photo mode `cindercheck roomsonly` (front, gate hall, crucible hall, throne).

**Mistakes and hurdles**
- **Group A's commit went wrong at first.** I commit from a separate index (a private list of what goes into the commit) so other chats' unsaved work stays out. Afterwards the main index still showed my files as changed. Fix: `git reset` on just the committed files.
- **The charcoal paint looked pale grey in the game,** not black. The lids had to be made darker and rustier, with a glow.
- **The slag drum knocked over the test guard** and **rolled on into Smelter Row.** Both were fixed: the drum now smashes in the Ash Door at the foot of the stair, so Smelter Row stays safe.
- **The shapes test said walls were missing.** The moss and window walls (`wall_mossy`, `wall_barred`) weren't on its list of wall kinds. Added them.
- **First props were 0.25 m too low** (I used the floor's base, not its top). Fixed to the floor tops.
- **The first gate-hall photo showed the wrong room:** the sealed door is the hall's front, so the camera was outside it. Moved the camera inside.
- **The brazier flames were too small** at first. Made them bigger (0.8 × the brazier size).
- **Hammer Works' plan has hand edits.** Rebuilding it from its script would have changed 1,861 other pieces and props. So I put it back and re-rolled only its walls inside the JSON file. Its script and plan are out of step, which is worth fixing one day.
- `test_jump_the_rolling_gear` (Hammer Works boss) fails. It was already a known problem and has nothing to do with this work.
- Shared files (dungeon_build.gd, FEEDBACK.md, test_dungeon_shapes.gd) held other chats' unsaved lines. Only my own lines were committed each time, from a separate index (never git stash).
