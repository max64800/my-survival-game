## 2026-12-10 — Tomb of Hald spiders start under their ceilings (and every dungeon is checked)

**What we did**
- Picked from the to-do list with the owner (almost everything else was built and waiting for a play test, or claimed by another chat).
- Claude noticed on Dec 8: in the Tomb of Hald, 4 cave spiders started inside a stone ceiling or right under it, so they could
  end up above the tomb, shrieking through the roof (like the Quiet Graves spider, F1212). Owner said yes.
- Moved them down to 0.8 m under the ceiling (they drop on you from there), in `tools/dungeons/make_hald.py`, and re-made the map.
- Widened the F1212 check to all 12 dungeons. It found 2 more in Moss Gate (Guard Room spiders and a bat, only 0.4 m under
  a 4 m ceiling): lowered to 3.2 m in `make_mossgate.py`.
- Proved the check works: on the old Hald map it flags exactly the 4 spiders.

**Mistakes and hurdles**
- First scan script crashed: Moss Gate's creatures have no "floor" field (older map). The check now treats a missing floor as 0.
- Before editing the map scripts I re-ran them unchanged to make sure they rebuild today's map files exactly (the Quiet Graves
  fix had once rewritten a whole map file by accident). They did, so only the changed lines moved.
- Another chat changed `kd_kingdom_door.glb` meanwhile; left it alone (not this chat's).
- Two Hald tests fail (`test_the_tomb_is_dark`: brick dungeons keep their light; `test_hald_comes_round_his_tomb_to_you`: a prop
  without `foot`). They fail the same way without this change and are already in earlier journal entries (other chats' brick-dungeon work).
