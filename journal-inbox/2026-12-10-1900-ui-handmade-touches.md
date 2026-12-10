## 2026-12-10: Handmade touches on the dark menus, plus the first chest screenshot

**What we did**
- The owner said the clean dark menus were "too simple" and asked why I hadn't shown a chest. Both were fair. They had picked "clean and dark" *with* small handmade touches, and I had shipped it without any.
- The owner picked "Dark + handmade touches". Now `UiKit._forged_panel()` draws one panel picture in code (once, then reused): soft slate grain, an uneven hand-forged iron rim, cut-off corners, a rivet in each corner, and a soft shadow just inside the rim.
- Panel titles now stand on a thin iron line instead of a box.
- In the chest window only "Take all" is orange; "Store same" is now a dark button.
- `menucheck` (the robot that photographs the bag, workbench, chest and build menu) now waits up to 5 minutes for the world instead of 90 s. On a busy Mac the cave took over 100 s to plan and the robot gave up.

**Mistakes and hurdles**
- I skipped the handmade touches the owner had chosen, and showed no chest.
- First try at the touches: the rim was 3 px and the rivets 2.6 px, too faint to see at game size. Round 2 doubled them (rim 5–7 px, rivets 4.5 px), and you can now see them.

**Left for later**: icons made from the 3D models; gold bits left on the pickup messages, the food/drink buttons and the vital gauges.
