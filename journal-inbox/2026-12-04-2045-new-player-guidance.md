## Dec 4: New player guidance, F103 part 1 (goal line + hover notes)

- **What we did:** the owner's old notes F103 ("don't know how to progress": couldn't find how to make a sword) and
  F108 ("don't know where to dig next"). First checked what already existed: a lot of F103 was built on Nov 15
  (a "Next steps" list, faded recipes, "where to get it" lines), but two parts were taken out later by the owner's
  own choices: the list went in the screen clean-up (F870, "too much text"), and the yellow "where to get it" lines
  went in F179. So the stone sword showed **rope** in red, with nothing saying rope comes from fiber.
- The owner picked (multiple choice): hover notes for ingredients, one small goal line, F103 first.
- **Built:** `GoalLine` (src/ui/goal_line.gd), one short line under the compass: Stone Pickaxe, Workbench, Rope,
  Stone Sword, Shield, Campfire, with what's still missing ("need 1 Rope"). A green tick when a step is done, gone
  for good after the last; hidden in boss fights and when "Hints and cards" is off. And `Recipes.where_from(item)`:
  pointing at an ingredient in the crafting window shows where it comes from, one step down (rope, then fiber).
- **Hurdle:** the new test (every everyday ingredient has a hover note) found 11 things with no note (glowcap,
  bellcap, ember morel, red crystal, water bucket...). Added gather lines for the ones you can find in the world; the
  test skips ingredients the recipe only shows once you've held them (marble, silver ore...).
- **Hurdle:** the photo robot (new `guidecheck`) couldn't place a Workbench in front of the dwarf on seed 42 (no
  floor found there), so it now sets one down beside the dwarf directly. Moving the mouse from the robot doesn't
  bring up hover notes in a game window, so the note itself waits for the owner's play test.
- **Mistake (Claude's):** the first robot run named the wrong step in the green tick when several steps finished at
  once (it named the first, not the last). Fixed.
- **Mistake (Claude's):** ran the whole test suite but kept only its last 30 lines, so only 3 of the 29 failures
  showed. Re-ran the tests near my change instead: two failures (test_no_free_shield, the creature count in
  test_item_sources) are in code this chat didn't touch (other chats are working on monsters right now).
- **F108:** the caves are now all joined by open tunnels, so the owner chose "secret tunnels with loot" (cracked
  walls with glowing cracks and moss, a short tunnel to a small hidden cave with a chest or ore). Next chat.
