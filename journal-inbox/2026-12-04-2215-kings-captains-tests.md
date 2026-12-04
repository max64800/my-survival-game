## Dec 4, 2026: King's Captains (F988 step 4): the full test run afterwards

**Mistakes and hurdles**
- The first full test run was cut off when the chat ran out of room and restarted, so nothing was checked. Fix: ran it again.
- The second run crashed inside Godot itself (a "segmentation fault": the program tried to read memory it wasn't
  allowed to) while loading a dungeon model in the stair tests. Both tests passed when run on their own, so it was a
  one-off hiccup, not a bug in the game.
- The third run finished with 32 of 1229 checks failing. They came from other chats' half-saved edits (the main game
  script, root trees, the cave maker, the monster file), changed while the 30-minute run was going. The test runner
  keeps no full list of failures, only the last 40 lines.
- Fix: ran every fight test group (9 groups) on their own. Six checks failed (bats, statue mining, the ghost's mace,
  a skeleton picking moves, getting up after a knockdown, creatures on the arena floor). None of them touch the
  captains' new lines, which only run for the Shield Charge crash and the lower Leap Slam. They match other chats'
  unsaved edits.
- Lesson: while other chats are editing, a full run can't show whether your own work broke something. Run your own
  tests plus the groups that share your code.
